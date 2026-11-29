import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/app/router/routes.dart';
import 'package:tyre_pulse/core/permissions/access_resolver.dart';
import 'package:tyre_pulse/core/permissions/roles.dart';
import 'package:tyre_pulse/core/workspace/workspace_context.dart';
import 'package:tyre_pulse/core/workspace/workspace_providers.dart';
import 'package:tyre_pulse/core/workspace/workspace_scope.dart';
import 'package:tyre_pulse/features/approvals/checklist_approvals_providers.dart';
import 'package:tyre_pulse/features/approvals/data/checklist_approval_item.dart';
import 'package:tyre_pulse/features/approvals/data/checklist_approval_repository.dart';
import 'package:tyre_pulse/features/approvals/data/checklist_approval_template_info.dart';
import 'package:tyre_pulse/features/approvals/presentation/checklist_approval_review_screen.dart';
import 'package:tyre_pulse/features/profile/data/saved_signature_repository.dart';
import 'package:tyre_pulse/features/profile/profile_providers.dart';

import 'shot_harness.dart';

const WorkspaceContext _reviewer = WorkspaceContext(
  userId: 'reviewer-1',
  role: UserRole.known(RoleId.admin, rawValue: 'Admin'),
  effectivePermissions: AccessState(
    role: UserRole.known(RoleId.admin, rawValue: 'Admin'),
  ),
  countryScope: CountryScope.none,
  siteScope: SiteScope.none,
  tenantId: 'org-1',
  companyId: 'org-1',
  activeCountry: 'UAE',
  fullName: 'Vinay Kumar',
);

final Map<String, Object?> _templateRow = <String, Object?>{
  'id': 'tpl-1',
  'require_area_manager': true,
  'fields': <Object?>[
    <String, Object?>{'id': 's1', 'type': 'section', 'label': 'Safety'},
    <String, Object?>{
      'id': 'interlock',
      'type': 'select',
      'label': 'Boom safety interlocks',
      'options_ref': 'legend',
      'required': true,
    },
    <String, Object?>{
      'id': 'horn',
      'type': 'select',
      'label': 'Horn',
      'options_ref': 'legend',
      'required': true,
    },
    <String, Object?>{
      'id': 'lamp',
      'type': 'select',
      'label': 'Beacon lamp',
      'options_ref': 'legend',
    },
    <String, Object?>{'id': 's2', 'type': 'section', 'label': 'Sign-off'},
    <String, Object?>{'id': 'operator', 'type': 'text', 'label': 'Operator'},
  ],
  'option_sets': <String, Object?>{
    'legend': <String, Object?>{
      'options': <String>['OK', 'Fault', 'N/A'],
      'meta': <Object?>[
        <String, Object?>{'value': 'OK', 'icon': 'ok'},
        <String, Object?>{'value': 'Fault', 'icon': 'fault'},
        <String, Object?>{'value': 'N/A', 'icon': 'na'},
      ],
      'blocking': <String>['Fault'],
    },
  },
};

ChecklistApprovalItem _item() => ChecklistApprovalItem.fromRow(
      <String, Object?>{
        'id': 'sub-1',
        'template_id': 'tpl-1',
        'template_name': 'Daily Plant & Vehicle Checklist',
        'asset_no': 'CP-045',
        'site': 'Dubai Industrial City',
        'submitted_at': '2026-08-28T10:18:00Z',
        'printed_name': 'Ibrahim Noor',
        'signature_data': 'data:image/png;base64,AAAA',
        'approval_status': 'pending',
        'document_no': 'DVC-2026-0819',
        'score_pct': 89,
        'answers': <String, Object?>{
          'interlock': 'Fault',
          'horn': 'OK',
          'lamp': 'N/A',
          'operator': 'Ibrahim',
        },
        'notes': <String, Object?>{'interlock': 'Warning stays active'},
        'photos': <String, Object?>{
          'interlock': <String>['a.jpg', 'b.jpg'],
        },
      },
    );

final class _Repo implements ChecklistApprovalRepository {
  @override
  Future<ChecklistApprovalItem?> byId(String id) async => _item();

  @override
  Future<ChecklistApprovalTemplateInfo?> templateInfo(String id) async =>
      ChecklistApprovalTemplateInfo.fromRow(_templateRow);

  @override
  Future<String?> currentUserDisplayName(String userId) async => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}


void main() {
  setUpAll(loadShotFonts);
  testWidgets('checklist approval review', (WidgetTester tester) async {
    if (!shotsEnabled) return;
    await shoot(
      tester,
      name: 'approvals_checklist_review',
      size: const Size(390, 2200),
      overrides: <Override>[
        workspaceContextProvider.overrideWithValue(_reviewer),
        checklistApprovalRepositoryProvider.overrideWithValue(_Repo()),
        mySavedSignatureProvider
            .overrideWith((Ref ref) async => null as SavedSignature?),
      ],
      home: () => const ChecklistApprovalReviewScreen(
        route: ChecklistApprovalReviewRoute(
          submissionId: SubmissionId('sub-1'),
        ),
      ),
    );
  });
}
