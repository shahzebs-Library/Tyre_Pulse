import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/features/stock_count/data/stock_count_repository.dart';

/// docs/inventory/05 finding 4: the stock list was one `.limit(1000)` read,
/// which PostgREST caps at 1000 rows whatever the limit says.
void main() {
  List<Map<String, dynamic>> rows(int n) => <Map<String, dynamic>>[
        for (int i = 0; i < n; i++) <String, dynamic>{'id': '$i'},
      ];

  test('reads past 1000 rows until a short page', () async {
    final List<(int, int)> asked = <(int, int)>[];
    final List<Map<String, dynamic>> all = await fetchStockPages(
      (int from, int to) async {
        asked.add((from, to));
        const int total = 2350;
        final int end = to + 1 > total ? total : to + 1;
        return from >= total ? <Map<String, dynamic>>[] : rows(end - from);
      },
    );
    expect(all, hasLength(2350));
    // Rows arrive in order, each exactly once.
    expect(
      all.map((Map<String, dynamic> r) => r['id']),
      <String>[
        for (int i = 0; i < 1000; i++) '$i',
        for (int i = 0; i < 1000; i++) '$i',
        for (int i = 0; i < 350; i++) '$i',
      ],
    );
    // The first page alone, then the rest in one parallel window.
    expect(asked.first, (0, 999));
    expect(
      asked.toSet(),
      containsAll(<(int, int)>[(1000, 1999), (2000, 2999)]),
    );
  });

  test('an exact multiple of the page size ends on the empty page', () async {
    int calls = 0;
    final List<Map<String, dynamic>> all = await fetchStockPages(
      (int from, int to) async {
        calls++;
        return from >= 2000 ? <Map<String, dynamic>>[] : rows(1000);
      },
    );
    expect(all, hasLength(2000));
    // One page, then a window of four (the third is the empty one).
    expect(calls, 5);
  });

  test('a short first page is the only read', () async {
    int calls = 0;
    final List<Map<String, dynamic>> all = await fetchStockPages(
      (int from, int to) async {
        calls++;
        return rows(12);
      },
    );
    expect(all, hasLength(12));
    expect(calls, 1);
  });

  test('pages after the first short one are dropped', () async {
    final List<Map<String, dynamic>> all = await fetchStockPages(
      (int from, int to) async => from == 10 ? rows(3) : rows(10),
      pageSize: 10,
      parallel: 4,
    );
    expect(all, hasLength(13));
  });

  test('hitting the safety ceiling throws instead of truncating', () async {
    await expectLater(
      fetchStockPages(
        (int from, int to) async => rows(10),
        pageSize: 10,
        maxRows: 30,
      ),
      throwsStateError,
    );
  });

  test('a failure on a page after the short page does not fail the load',
      () async {
    // Pages start at 10, 20, 30, 40 in one batch; 20 is short, 30 fails.
    final List<Map<String, dynamic>> all = await fetchStockPages(
      (int from, int to) async {
        if (from == 30) throw StateError('speculative page failed');
        return from == 20 ? rows(4) : rows(10);
      },
      pageSize: 10,
      parallel: 4,
    );
    expect(all, hasLength(24));
  });

  test('the first failure in page order is the one rethrown', () async {
    await expectLater(
      fetchStockPages(
        (int from, int to) async {
          if (from == 0) return rows(10);
          if (from == 10) {
            // Page order first, but it finishes LAST.
            await Future<void>.delayed(const Duration(milliseconds: 30));
            throw StateError('page-10');
          }
          if (from == 20) throw StateError('page-20');
          return rows(10);
        },
        pageSize: 10,
        parallel: 4,
      ),
      throwsA(
        isA<StateError>().having(
          (StateError e) => e.message,
          'message',
          'page-10',
        ),
      ),
    );
  });
}
