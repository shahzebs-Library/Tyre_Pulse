// The brand picker's list: every distinct brand of a column, read page by
// page after the last value seen. The old read took the first 1,000 sorted
// ROWS, which on a large register held only the first few brands.
import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/features/stock_count/data/store_item_repository.dart';

/// A sorted column like `material_master.brand`: many rows per brand.
List<String?> _column() => <String?>[
      for (final String b in <String>['Bosch', 'Donaldson', 'Mann', 'Sakura'])
        for (int i = 0; i < 2500; i++) b,
    ];

/// What the server answers for `.gt(column, after).order(column).limit(n)`.
Future<List<String?>> Function(String) _server(
  List<String?> column,
  int limit,
  List<String> asked,
) =>
    (String after) async {
      asked.add(after);
      return column
          .where((String? v) => v != null && v.compareTo(after) > 0)
          .take(limit)
          .toList();
    };

void main() {
  test('finds every brand past the first page of duplicates', () async {
    final List<String> asked = <String>[];
    final List<String> brands = await pageDistinctValues(
      _server(_column(), 1000, asked),
    );
    expect(brands, <String>['Bosch', 'Donaldson', 'Mann', 'Sakura']);
    // One page per brand here (each holds 2,500 rows), never a page per row.
    expect(asked, <String>['', 'Bosch', 'Donaldson', 'Mann', 'Sakura']);
  });

  test('a short page ends the read; nulls and blanks are skipped', () async {
    final List<String> asked = <String>[];
    final List<String> brands = await pageDistinctValues(
      _server(<String?>[null, ' ', 'Bosch', 'Bosch', 'Mann'], 1000, asked),
      pageSize: 1000,
    );
    expect(brands, <String>['Bosch', 'Mann']);
    expect(asked, hasLength(1));
  });

  test('a source that never advances cannot loop', () async {
    int calls = 0;
    final List<String> brands = await pageDistinctValues(
      (String after) async {
        calls++;
        return List<String?>.filled(10, 'Same');
      },
      pageSize: 10,
    );
    expect(brands, <String>['Same']);
    expect(calls, 2);
  });

  test('stops after maxPages', () async {
    int calls = 0;
    await pageDistinctValues(
      (String after) async {
        calls++;
        return <String?>['$after+', '$after+'];
      },
      pageSize: 2,
      maxPages: 5,
    );
    expect(calls, 5);
  });
}
