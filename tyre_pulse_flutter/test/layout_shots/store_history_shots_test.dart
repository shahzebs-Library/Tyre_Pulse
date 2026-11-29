import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/core/workspace/workspace_providers.dart';
import 'package:tyre_pulse/features/stock_count/data/stock_history_repository.dart';
import 'package:tyre_pulse/features/stock_count/domain/stock_item.dart';
import 'package:tyre_pulse/features/stock_count/domain/stock_movement.dart';
import 'package:tyre_pulse/features/stock_count/presentation/stock_movement_pager.dart';
import 'package:tyre_pulse/features/stock_count/presentation/store_history_screen.dart';
import 'package:tyre_pulse/features/stock_count/stock_count_providers.dart';

import 'shot_harness.dart';

final class _FakeRepo implements StockHistoryRepository {
  _FakeRepo(this.rows);
  final List<StockMovement> rows;
  final List<StockHistoryQuery> queries = <StockHistoryQuery>[];
  final List<int> posted = <int>[];

  @override
  Future<List<StockMovement>> page(
    StockHistoryQuery query, {
    required int offset,
    required int limit,
  }) async {
    queries.add(query);
    final Iterable<StockMovement> matching = rows.where(
      (StockMovement m) =>
          query.type == MovementTypeFilter.all ||
          (movementTypesFor(query.type) ?? const <String>[]).contains(m.type),
    );
    return matching.skip(offset).take(limit).toList();
  }

  @override
  Future<MovementSummary> summary(StockHistoryQuery query) async =>
      summarizeMovements(rows);

  @override
  Future<StockPostResult> post({
    required StockItem item,
    required StockPostType type,
    required int quantity,
    String? reference,
    String? reason,
  }) async {
    posted.add(quantity);
    return StockPostResult(after: item.quantity + quantity);
  }
}

const StockItem _item = StockItem(
  id: 's1',
  site: 'NHC',
  description: '315/80R22.5 TRIANGLE',
  quantity: 13,
  minimum: 4,
  critical: 2,
);

List<StockMovement> _rows() => <StockMovement>[
      StockMovement(
        id: 'm1',
        stockId: 's1',
        type: 'receipt',
        change: 5,
        reference: 'GRN-9',
        actorName: 'Wasim',
        at: DateTime(2026, 11, 20),
      ),
      StockMovement(
        id: 'm2',
        stockId: 's1',
        type: 'issue',
        change: -2,
        reference: 'JC-4',
        at: DateTime(2026, 11, 10),
      ),
      StockMovement(
        id: 'm3',
        stockId: 's1',
        type: 'opening',
        change: 10,
        after: 10,
        at: DateTime(2026, 11, 1),
      ),
    ];

List<Override> _overrides(_FakeRepo repo) => <Override>[
      stockHistoryRepositoryProvider.overrideWithValue(repo),
      activeCountryProvider.overrideWithValue(null),
      stockItemsProvider
          .overrideWith((Ref ref) async => const <StockItem>[_item]),
    ];

void main() {
  setUpAll(loadShotFonts);
  testWidgets('store history', (WidgetTester tester) async {
    if (!shotsEnabled) return;
    await shoot(
      tester,
      name: 'stock_store_history',
      overrides: _overrides(_FakeRepo(_rows())),
      home: () => const StoreHistoryScreen(),
    );
  });
}
