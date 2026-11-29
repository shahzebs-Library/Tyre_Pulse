/// Reads what is coming for one stock item: open purchase order lines with
/// the order's expected delivery date, and transfers on the way.
///
/// Read only, through RLS: an order or transfer outside the person's
/// country / site scope is simply not returned (an embed the person cannot
/// read comes back empty and the line is left out). No price is read.
library;

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tyre_pulse/core/network/supabase_gateway.dart';
import 'package:tyre_pulse/features/stock_count/domain/stock_incoming.dart';

abstract interface class StockIncomingRepository {
  Future<StockIncoming> incoming(String itemId);
}

final class SupabaseStockIncomingRepository
    with SupabaseGateway
    implements StockIncomingRepository {
  SupabaseStockIncomingRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<StockIncoming> incoming(String itemId) => guard<StockIncoming>(
        () async {
          final List<List<Map<String, dynamic>>> rows =
              await Future.wait(<Future<List<Map<String, dynamic>>>>[
            _client
                .from('purchase_order_lines')
                .select(
                  'id,qty_ordered,qty_accepted,status,'
                  'po:purchase_orders(po_number,status,order_date,'
                  'expected_delivery,site,supplier_name,vendor_name)',
                )
                .eq('item_id', itemId)
                .not('status', 'in', '(received,closed,cancelled)')
                .order('id')
                .limit(50),
            _client
                .from('stock_transfer_lines')
                .select(
                  'id,qty_dispatched,qty_received,qty_returned,'
                  'transfer:stock_transfers(ref,status,site,to_site,'
                  'dispatched_at)',
                )
                .eq('item_id', itemId)
                .order('id')
                .limit(50),
          ]);
          return StockIncoming.fromRows(
            orderRows: <Map<String, Object?>>[
              for (final Map<String, dynamic> r in rows[0])
                Map<String, Object?>.from(r),
            ],
            transferRows: <Map<String, Object?>>[
              for (final Map<String, dynamic> r in rows[1])
                Map<String, Object?>.from(r),
            ],
          );
        },
        timeout: const Duration(seconds: 15),
      );
}
