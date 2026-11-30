import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/app/router/routes.dart';
import 'package:tyre_pulse/features/approvals/checklist_approvals_providers.dart';
import 'package:tyre_pulse/features/approvals/data/checklist_approval_decision_queue.dart';
import 'package:tyre_pulse/features/approvals/data/checklist_approval_item.dart';
import 'package:tyre_pulse/features/approvals/data/checklist_approval_repository.dart';
import 'package:tyre_pulse/features/approvals/data/checklist_approval_template_info.dart';
import 'package:tyre_pulse/features/approvals/data/inspection_approval_item.dart';
import 'package:tyre_pulse/features/approvals/data/inspection_approval_repository.dart';
import 'package:tyre_pulse/features/approvals/data/queued_checklist_approval_decision.dart';
import 'package:tyre_pulse/features/approvals/inspection_approvals_providers.dart';
import 'package:tyre_pulse/features/approvals/presentation/checklist_approvals_queue_screen.dart';
import 'package:tyre_pulse/features/approvals/presentation/inspection_approvals_queue_screen.dart';

import 'shot_harness.dart';

String _ago(int h) =>
    DateTime.now().subtract(Duration(hours: h)).toUtc().toIso8601String();

final List<InspectionApprovalItem> _inspections = <InspectionApprovalItem>[
  InspectionApprovalItem(
    id: 'i1',
    assetNo: 'TM514',
    vehicleType: 'TR-MIXER',
    site: 'NHC',
    inspector: 'Ijaz Ali',
    createdAt: _ago(1),
    approvalStatus: 'pending_approval',
    inspectorSignature: 'data:image/png;base64,x',
  ),
  InspectionApprovalItem(
    id: 'i2',
    assetNo: 'MP083',
    vehicleType: 'PUMPS',
    site: 'DIRIYAH-G1',
    inspector: 'Waseem Khan',
    createdAt: _ago(3),
    approvalStatus: 'pending_approval',
  ),
  InspectionApprovalItem(
    id: 'i3',
    assetNo: 'WL207',
    vehicleType: 'WHEEL LOADER',
    site: 'AMAALA',
    inspector: 'Ahmed Saleh',
    createdAt: _ago(28),
    approvalStatus: 'pending_approval',
  ),
];

final class _Insp implements InspectionApprovalRepository {
  @override
  Future<InspectionApprovalItem?> byId(String id) async => null;
  @override
  Future<String?> currentUserDisplayName(String userId) async => null;
  @override
  Future<void> decide(InspectionApprovalDecision input) async {}
  @override
  Future<List<InspectionApprovalItem>> listPending({String? country}) async =>
      _inspections;
  @override
  Future<List<InspectionApprovalItem>> listByStatus(
    String status, {
    String? country,
  }) async =>
      _inspections;
}

final List<ChecklistApprovalItem> _checklists = <ChecklistApprovalItem>[
  ChecklistApprovalItem(
    id: 'c1',
    templateName: 'Workshop Daily Checklist',
    site: 'NHC',
    assetNo: 'TM514',
    documentNo: 'WDC-TM514-2026-0012',
    submittedAt: _ago(2),
    approvalStatus: 'pending',
  ),
  ChecklistApprovalItem(
    id: 'c2',
    templateName: 'Fleet Transit Mixer Checklist',
    site: 'DIRIYAH-G1',
    assetNo: 'TM402',
    documentNo: 'FTM-TM402-2026-0004',
    submittedAt: _ago(30),
    approvalStatus: 'pending_area_manager',
  ),
];

final class _Chk implements ChecklistApprovalRepository {
  @override
  Future<List<ChecklistApprovalItem>> listPending({String? country}) async =>
      _checklists;
  @override
  Future<Map<String, ChecklistApprovalTemplateInfo>> templateInfoBatch(
    Iterable<String> ids,
  ) async =>
      const <String, ChecklistApprovalTemplateInfo>{};
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

final class _Queue implements ChecklistApprovalDecisionQueue {
  @override
  Future<ChecklistApprovalQueueReadResult> list() async =>
      const ChecklistApprovalQueueReadResult.ok(
        <QueuedChecklistApprovalDecision>[],
      );
  @override
  Future<int> pendingCount() async => 0;
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

void main() {
  setUpAll(loadShotFonts);

  testWidgets('approvals queues', (WidgetTester tester) async {
    if (!shotsEnabled) return;
    final List<Override> o = <Override>[
      inspectionApprovalCanSignProvider.overrideWithValue(true),
      inspectionApprovalRepositoryProvider.overrideWithValue(_Insp()),
      checklistApprovalRepositoryProvider.overrideWithValue(_Chk()),
      checklistApprovalDecisionQueueProvider.overrideWithValue(_Queue()),
    ];
    await shoot(
      tester,
      name: 'approvals_inspections',
      overrides: o,
      home: () => const InspectionApprovalsQueueScreen(
        route: InspectionApprovalsRoute(),
      ),
    );
    await shoot(
      tester,
      name: 'approvals_checklists',
      overrides: o,
      home: () => const ChecklistApprovalsQueueScreen(
        route: ChecklistApprovalsRoute(),
      ),
    );
  });
}
