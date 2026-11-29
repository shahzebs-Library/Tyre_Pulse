import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/app/router/routes.dart';
import 'package:tyre_pulse/features/approvals/data/inspection_approval_item.dart';
import 'package:tyre_pulse/features/approvals/data/inspection_approval_repository.dart';
import 'package:tyre_pulse/features/approvals/inspection_approvals_providers.dart';
import 'package:tyre_pulse/features/approvals/presentation/inspection_approval_review_screen.dart';

import 'shot_harness.dart';

const List<String> _pumpPositions = <String>[
  'F1L',
  'F1R',
  'F2L',
  'F2R',
  'F3L',
  'F3R',
  'R1Lo',
  'R1Li',
  'R1Ri',
  'R1Ro',
  'R2Lo',
  'R2Li',
  'R2Ri',
  'R2Ro',
];

Map<String, Object?> _reading(
  String position, {
  String condition = 'Good',
  num pressure = 110,
}) =>
    <String, Object?>{
      'position': position,
      'checked': true,
      'condition': condition,
      'pressure_psi': pressure,
      'tread_depth_mm': 12,
    };

InspectionApprovalItem _pendingPumpInspection({
  String vehicleType = 'Concrete pump',
}) {
  return InspectionApprovalItem(
    id: 'inspection-pump-1',
    assetNo: 'MP083',
    vehicleType: vehicleType,
    site: 'Site A',
    inspector: 'Inspector',
    createdAt: '2026-08-28T09:00:00.000Z',
    approvalStatus: 'pending_approval',
    tyreConditions: <String, Object?>{
      for (final String position in _pumpPositions)
        position: _reading(
          position,
          condition: switch (position) {
            'R1Li' => 'Flat',
            'R1Ri' => 'Puncture',
            'R1Ro' => 'Worn',
            _ => 'Good',
          },
          pressure: switch (position) {
            'R1Li' || 'R1Ri' => 0,
            'R1Ro' => 92,
            _ => 110,
          },
        ),
    },
  );
}

void main() {
  setUpAll(loadShotFonts);
  testWidgets('inspection approval review', (WidgetTester tester) async {
    if (!shotsEnabled) return;
    await shoot(
      tester,
      name: 'approvals_inspection_review',
      size: const Size(390, 2600),
      overrides: <Override>[
        inspectionApprovalCanSignProvider.overrideWithValue(true),
        inspectionApprovalRepositoryProvider.overrideWithValue(
          _FakeInspectionApprovalRepository(_pendingPumpInspection()),
        ),
      ],
      home: () => const InspectionApprovalReviewScreen(
        route: InspectionApprovalReviewRoute(
          inspectionId: InspectionId('inspection-pump-1'),
        ),
      ),
    );
  });
}

final class _FakeInspectionApprovalRepository
    implements InspectionApprovalRepository {
  _FakeInspectionApprovalRepository(this.item);

  final InspectionApprovalItem item;

  @override
  Future<InspectionApprovalItem?> byId(String id) async =>
      id == item.id ? item : null;

  @override
  Future<String?> currentUserDisplayName(String userId) async => null;

  @override
  Future<void> decide(InspectionApprovalDecision input) async {}

  @override
  Future<List<InspectionApprovalItem>> listPending({String? country}) async =>
      <InspectionApprovalItem>[item];

  @override
  Future<List<InspectionApprovalItem>> listByStatus(
    String status, {
    String? country,
  }) async =>
      const <InspectionApprovalItem>[];
}
