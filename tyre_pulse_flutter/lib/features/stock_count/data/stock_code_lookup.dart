/// Turns a typed or scanned code into the stock items it names: a tyre
/// serial (`tyre_items`), a barcode or another number (`material_aliases`,
/// `material_master.barcode`).
///
/// Read only, through RLS (org, country, site; `tyre_items` also hides a
/// tyre whose bin is being blind counted). The match is exact apart from
/// letter case: a serial search never lists every tyre whose serial merely
/// contains the same digits.
library;

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tyre_pulse/core/network/supabase_gateway.dart';
import 'package:tyre_pulse/features/stock_count/domain/stock_item.dart';

abstract interface class StockCodeLookup {
  Future<StockCodeMatch> match(String code);
}

/// Escapes the LIKE wildcards so a code containing `%` or `_` matches only
/// itself. Pure, for tests.
String escapeLikeExact(String value) =>
    value.replaceAll(r'\', r'\\').replaceAll('%', r'\%').replaceAll('_', r'\_');

final class SupabaseStockCodeLookup
    with SupabaseGateway
    implements StockCodeLookup {
  SupabaseStockCodeLookup(this._client);

  final SupabaseClient _client;

  Future<List<Map<String, dynamic>>> _safe(
    Future<List<Map<String, dynamic>>> Function() read,
  ) async {
    try {
      return await read();
    } on PostgrestException {
      // One source the person cannot read must not hide the others.
      return const <Map<String, dynamic>>[];
    }
  }

  @override
  Future<StockCodeMatch> match(String code) => guard<StockCodeMatch>(
        () async {
          final String c = code.trim();
          if (c.length < 3) return const StockCodeMatch();
          final String like = escapeLikeExact(c);
          final List<List<Map<String, dynamic>>> first =
              await Future.wait(<Future<List<Map<String, dynamic>>>>[
            _safe(
              () => _client
                  .from('tyre_items')
                  .select('item_id,location_id')
                  .ilike('serial', like)
                  .limit(20),
            ),
            _safe(
              () => _client
                  .from('material_aliases')
                  .select('item_id,canonical_id')
                  .ilike('value', like)
                  .limit(20),
            ),
            _safe(
              () => _client
                  .from('material_master')
                  .select('id')
                  .ilike('barcode', like)
                  .limit(20),
            ),
          ]);
          final Set<String> items = <String>{};
          final Set<String> pairs = <String>{};
          for (final Map<String, dynamic> r in first[0]) {
            final String? item = r['item_id'] as String?;
            if (item == null) continue;
            pairs.add('$item|${r['location_id'] ?? ''}');
          }
          final Set<String> canonicals = <String>{};
          for (final Map<String, dynamic> r in first[1]) {
            final String? item = r['item_id'] as String?;
            if (item != null) items.add(item);
            final String? can = r['canonical_id'] as String?;
            if (can != null) canonicals.add(can);
          }
          for (final Map<String, dynamic> r in first[2]) {
            final String? id = r['id'] as String?;
            if (id != null) items.add(id);
          }
          if (canonicals.isNotEmpty) {
            final List<Map<String, dynamic>> linked = await _safe(
              () => _client
                  .from('material_canonical_items')
                  .select('item_id')
                  .inFilter('canonical_id', canonicals.toList())
                  .limit(100),
            );
            for (final Map<String, dynamic> r in linked) {
              final String? item = r['item_id'] as String?;
              if (item != null) items.add(item);
            }
          }
          return StockCodeMatch(itemIds: items, itemAtLocation: pairs);
        },
        timeout: const Duration(seconds: 15),
      );
}
