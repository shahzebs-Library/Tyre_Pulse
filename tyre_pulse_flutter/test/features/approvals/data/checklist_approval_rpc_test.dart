// http is a transitive dependency of supabase_flutter; the test fakes the
// HTTP edge so the real repository code runs unchanged.
// ignore_for_file: depend_on_referenced_packages
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tyre_pulse/core/network/supabase_error_mapper.dart';
import 'package:tyre_pulse/features/approvals/data/checklist_approval_repository.dart';
import 'package:tyre_pulse/features/approvals/data/queued_checklist_approval_decision.dart';
import 'package:tyre_pulse/features/approvals/domain/checklist_approval.dart';

/// A checklist decision is saved through `decide_checklist_approval`, never a
/// direct table update (RLS refused a Director closing the final rung).
QueuedChecklistApprovalDecision _decision({
  bool approved = true,
  String? note,
}) =>
    QueuedChecklistApprovalDecision(
      id: 'local-1',
      submissionId: '11111111-1111-1111-1111-111111111111',
      stage: ApprovalStage.areaManager,
      priorApprovalStatus: 'pending_area_manager',
      targetStatus: approved ? 'approved' : 'rejected',
      approved: approved,
      decidedAt: DateTime.utc(2026, 11, 29, 9),
      approverName: 'Director One',
      approverSignature: 'data:image/png;base64,AAA',
      approverId: 'user-1',
      reviewNote: note,
    );

({SupabaseClient client, List<http.Request> calls}) _client(
  int status,
  Object body,
) {
  final List<http.Request> calls = <http.Request>[];
  final SupabaseClient client = SupabaseClient(
    'http://qa.local',
    'anon-key',
    httpClient: MockClient((http.Request r) async {
      calls.add(r);
      return http.Response(
        jsonEncode(body),
        status,
        headers: <String, String>{'content-type': 'application/json'},
        request: r,
      );
    }),
  );
  return (client: client, calls: calls);
}

void main() {
  test('approve calls the RPC with the signature and no table PATCH', () async {
    final c = _client(200, <String, Object?>{'ok': true, 'status': 'approved'});
    final ChecklistApprovalApplyResult result =
        await SupabaseChecklistApprovalRepository(c.client)
            .applyDecision(_decision(note: 'ignored on approve'));

    expect(result, ChecklistApprovalApplyResult.applied);
    final http.Request call = c.calls.single;
    expect(call.method, 'POST');
    expect(call.url.path, '/rest/v1/rpc/decide_checklist_approval');
    expect(jsonDecode(call.body), <String, Object?>{
      'p_submission_id': '11111111-1111-1111-1111-111111111111',
      'p_decision': 'approved',
      'p_note': null,
      'p_signature': 'data:image/png;base64,AAA',
    });
  });

  test('reject sends the note', () async {
    final c = _client(200, <String, Object?>{'ok': true});
    await SupabaseChecklistApprovalRepository(c.client)
        .applyDecision(_decision(approved: false, note: ' Fix tyre 3 '));
    final Map<String, dynamic> body =
        jsonDecode(c.calls.single.body) as Map<String, dynamic>;
    expect(body['p_decision'], 'rejected');
    expect(body['p_note'], 'Fix tyre 3');
  });

  test('"already decided" refusals are conflicts, nothing else is', () async {
    for (final String message in <String>[
      'This checklist was already approved by Ali.',
      'This checklist was decided by someone else while you were looking at it.',
    ]) {
      final c = _client(400, <String, Object?>{
        'code': 'P0001',
        'message': message,
      });
      expect(
        await SupabaseChecklistApprovalRepository(c.client)
            .applyDecision(_decision()),
        ChecklistApprovalApplyResult.conflict,
      );
    }

    final c = _client(400, <String, Object?>{
      'code': 'P0001',
      'message': 'Only an area manager can give final approval on this '
          'checklist.',
    });
    await expectLater(
      SupabaseChecklistApprovalRepository(c.client).applyDecision(_decision()),
      throwsA(isA<SupabaseFailure>()),
    );
  });
}
