/// The roles [canDecide] offers must match what `decide_checklist_approval`
/// (live definition read 2026-11-29) actually admits, or the app offers an
/// Approve button the server refuses.
///
/// Server rules = the RPC gate (`checklist_is_supervisor()` OR
/// `checklist_is_area_manager()`) AND the `guard_checklist_approval_stages`
/// trigger it fires: a single-stage approval and ANY rejection need a
/// supervisor role; a two-stage close needs an area manager (who may close
/// straight from the supervisor step).
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/features/approvals/domain/checklist_approval.dart';

const List<String> _supervisorSql = <String>[
  'Admin',
  'Maintenance Supervisor',
  'Workshop Supervisor',
  'PMV Manager',
  'Workshop Area Manager',
  'Workshop Maintenance Area Manager',
  'Tyre Data Collector',
];
const List<String> _areaManagerSql = <String>[
  'Admin',
  'Director',
  'PMV Manager',
  'Workshop Area Manager',
  'Workshop Maintenance Area Manager',
];

const ApprovalTemplateLike _one =
    ApprovalTemplateLike(requireAreaManager: false);
const ApprovalTemplateLike _two =
    ApprovalTemplateLike(requireAreaManager: true);
const ApprovalSubmissionLike _pending =
    ApprovalSubmissionLike(approvalStatus: 'pending');
const ApprovalSubmissionLike _pendingAm =
    ApprovalSubmissionLike(approvalStatus: 'pending_area_manager');

bool _serverApproves(
  String role,
  ApprovalTemplateLike t,
  ApprovalSubmissionLike s,
) {
  final bool sup = _supervisorSql.contains(role);
  final bool am = _areaManagerSql.contains(role);
  final bool twoStage = t.requireAreaManager ?? false;
  if (!twoStage) return sup;
  // Two-stage: a supervisor passes pending on; an area manager closes.
  if (s.approvalStatus == 'pending') return sup || am;
  return am;
}

bool _serverRejects(String role) => _supervisorSql.contains(role);

void main() {
  test('role lists mirror the live SQL helpers', () {
    expect(kApprovalSupervisorRoles, _supervisorSql);
    expect(kApprovalAreaManagerRoles, _areaManagerSql);
  });

  final List<String> roles = <String>[
    ..._supervisorSql,
    'Director',
    'Manager',
    'Fleet Supervisor',
    'Tyre Man',
    'Reporter',
  ];
  for (final (String, ApprovalTemplateLike, ApprovalSubmissionLike) c
      in <(String, ApprovalTemplateLike, ApprovalSubmissionLike)>[
    ('single-stage pending', _one, _pending),
    ('two-stage pending', _two, _pending),
    ('two-stage pending_area_manager', _two, _pendingAm),
  ]) {
    test('${c.$1}: canDecide/canReturn match the server for every role', () {
      for (final String role in roles) {
        expect(
          canDecide(c.$2, c.$3, role),
          _serverApproves(role, c.$2, c.$3),
          reason: '$role approve',
        );
        expect(
          canReturn(c.$2, c.$3, role),
          _serverRejects(role),
          reason: '$role return',
        );
      }
    });
  }

  test('a Director closes the two-stage rung but may not return it', () {
    expect(canDecide(_two, _pendingAm, 'Director'), isTrue);
    expect(canReturn(_two, _pendingAm, 'Director'), isFalse);
    expect(canDecide(_one, _pending, 'Director'), isFalse);
  });
}
