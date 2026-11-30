import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/features/inventory/data/job_card_issue_repository.dart';
import 'package:tyre_pulse/features/inventory/domain/job_card_issue.dart';
import 'package:tyre_pulse/features/inventory/inventory_providers.dart';
import 'package:tyre_pulse/features/inventory/presentation/job_card_issue_screen.dart';
import 'package:tyre_pulse/features/stock_count/domain/stock_item.dart';

import 'shot_harness.dart';

final class _Repo implements JobCardIssueRepository {
  @override
  Future<JobCardRef?> findJobCard(String number) async => const JobCardRef(
        workOrderNo: 'GCKR/JC/1/0826',
        assetNo: 'TM514',
        status: 'Open',
      );
  @override
  Future<List<JobCardReservation>> openReservations({
    required String jobCard,
    required String stockId,
  }) async =>
      const <JobCardReservation>[];
  @override
  Future<JobCardMoveOutcome> post(
    JobCardMoveDraft draft, {
    required String idempotencyKey,
  }) async =>
      const JobCardMovePosted(movementId: 'm');
}

const StockItem _line = StockItem(
  id: 'stock-1',
  site: 'NHC',
  description: 'Oil filter',
  quantity: 4,
  reserved: 1,
);

void main() {
  setUpAll(loadShotFonts);
  testWidgets('job card issue', (WidgetTester tester) async {
    if (!shotsEnabled) return;
    await shoot(
      tester,
      name: 'inventory_jobcard',
      overrides: <Override>[
        jobCardIssueRepositoryProvider.overrideWithValue(_Repo()),
        inventoryIdFactoryProvider.overrideWithValue(() => 'k'),
      ],
      home: () =>
          const JobCardIssueScreen(item: _line, move: JobCardMove.issue),
      interact: (WidgetTester t) async {
        await t.enterText(
          find.byKey(const Key('inventory.jc.jobCard')),
          'GCKR/JC/1/0826',
        );
        await t.tap(find.byKey(const Key('inventory.jc.check')));
      },
    );
  });
}
