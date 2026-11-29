// Row maps in the incoming tests are built with a helper, so not const.
// ignore_for_file: prefer_const_literals_to_create_immutables

import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/features/inventory/data/entry_correction_repository.dart';
import 'package:tyre_pulse/features/stock_count/data/stock_code_lookup.dart';
import 'package:tyre_pulse/features/stock_count/domain/stock_incoming.dart';
import 'package:tyre_pulse/features/stock_count/domain/stock_item.dart';
import 'package:tyre_pulse/features/stock_count/domain/stock_movement.dart';
import 'package:tyre_pulse/features/stock_count/presentation/stock_movement_widgets.dart';

void main() {
  group('stock search', () {
    const StockItem row = StockItem(
      id: 's1',
      itemId: 'i1',
      locationId: 'l1',
      description: 'Tyre Bridgestone',
      tyreSize: '315/80 R22.5',
      barcode: '6901234567890',
    );

    test('matches a tyre size typed without spaces or slashes', () {
      expect(stockRowMatchesSearch(row, '31580r225'), isTrue);
      expect(stockRowMatchesSearch(row, '315/80R22.5'), isTrue);
      expect(stockRowMatchesSearch(row, '385/65'), isFalse);
    });

    test('matches the ERP barcode', () {
      expect(stockRowMatchesSearch(row, '6901234567890'), isTrue);
    });

    test('a serial matches only through the server lookup, at its bin', () {
      expect(stockRowMatchesSearch(row, 'ABC12345'), isFalse);
      const StockCodeMatch serialHere =
          StockCodeMatch(itemAtLocation: <String>{'i1|l1'});
      const StockCodeMatch serialElsewhere =
          StockCodeMatch(itemAtLocation: <String>{'i1|l2'});
      expect(
        stockRowMatchesSearch(row, 'ABC12345', codeMatch: serialHere),
        isTrue,
      );
      expect(
        stockRowMatchesSearch(row, 'ABC12345', codeMatch: serialElsewhere),
        isFalse,
      );
      const StockCodeMatch alias = StockCodeMatch(itemIds: <String>{'i1'});
      expect(stockRowMatchesSearch(row, 'OEM-9', codeMatch: alias), isTrue);
    });

    test('LIKE wildcards in a code match only themselves', () {
      expect(escapeLikeExact('A_1%'), r'A\_1\%');
    });
  });

  group('incoming', () {
    Map<String, Object?> po(String status, {String? expected}) =>
        <String, Object?>{
          'po_number': 'PO-1',
          'status': status,
          'order_date': '2026-11-01',
          'expected_delivery': expected,
        };

    test('open PO lines count what is still to arrive, soonest first', () {
      final StockIncoming inc = StockIncoming.fromRows(
        orderRows: <Map<String, Object?>>[
          <String, Object?>{
            'id': 'a',
            'qty_ordered': 10,
            'qty_accepted': 4,
            'status': 'partial',
            'po': po('Ordered', expected: '2026-12-10'),
          },
          <String, Object?>{
            'id': 'b',
            'qty_ordered': 5,
            'qty_accepted': 0,
            'status': 'open',
            'po': po('Approved', expected: '2026-12-02'),
          },
          <String, Object?>{
            'id': 'c',
            'qty_ordered': 3,
            'qty_accepted': 0,
            'status': 'open',
            'po': po('Approved'),
          },
          // Draft PO: not on order yet.
          <String, Object?>{
            'id': 'd',
            'qty_ordered': 9,
            'qty_accepted': 0,
            'status': 'open',
            'po': po('Draft', expected: '2026-12-01'),
          },
          // PO hidden by RLS: embed null.
          <String, Object?>{'id': 'e', 'qty_ordered': 9, 'status': 'open'},
        ],
        transferRows: const <Map<String, Object?>>[],
      );
      expect(inc.orders.map((IncomingOrderLine o) => o.lineId), <String>[
        'b',
        'a',
        'c',
      ]);
      expect(inc.onOrder, 6 + 5 + 3);
      expect(inc.nextExpected, DateTime(2026, 12, 2));
      expect(inc.orders.last.expectedDate, isNull);
      expect(inc.orders.first.overdue(DateTime(2026, 12, 3)), isTrue);
    });

    test('transfers count what is still on the way', () {
      final StockIncoming inc = StockIncoming.fromRows(
        orderRows: const <Map<String, Object?>>[],
        transferRows: <Map<String, Object?>>[
          <String, Object?>{
            'id': 't1',
            'qty_dispatched': 8,
            'qty_received': 3,
            'qty_returned': 1,
            'transfer': <String, Object?>{
              'status': 'partially_received',
              'dispatched_at': '2026-11-20T08:00:00Z',
            },
          },
          <String, Object?>{
            'id': 't2',
            'qty_dispatched': 2,
            'qty_received': 2,
            'transfer': <String, Object?>{'status': 'completed'},
          },
        ],
      );
      expect(inc.transfers, hasLength(1));
      expect(inc.onTheWay, 4);
      expect(inc.isEmpty, isFalse);
    });
  });

  group('entry correction', () {
    test('needs a reason, a sane quantity and a target', () {
      const EntryCorrectionDraft ok = EntryCorrectionDraft(
        target: EntryCorrectionTarget.countLine,
        targetClientUuid: 'cu-1',
        reason: 'Counted the wrong bin',
        proposedQty: 3,
      );
      expect(ok.validate(), isNull);
      expect(ok.toPayload('k')['target_client_uuid'], 'cu-1');
      expect(ok.toPayload('k')['target_kind'], 'count_line');
      expect(
        const EntryCorrectionDraft(
          target: EntryCorrectionTarget.countLine,
          targetClientUuid: 'cu',
          reason: 'x',
        ).validate(),
        'corr_reasonRequired',
      );
      expect(
        const EntryCorrectionDraft(
          target: EntryCorrectionTarget.stockMovement,
          targetId: 'm',
          reason: 'Wrong item',
          proposedQty: -1,
        ).validate(),
        'corr_qtyInvalid',
      );
    });

    test('only the person who recorded a movement may ask', () {
      StockMovement m(String? actor, String type) =>
          StockMovement.fromRow(<String, dynamic>{
            'id': 'm1',
            'movement_type': type,
            'qty_change': -2,
            'actor_id': actor,
          });
      expect(canRequestMovementCorrection(m('u1', 'issue'), 'u1'), isTrue);
      expect(canRequestMovementCorrection(m('u2', 'issue'), 'u1'), isFalse);
      expect(canRequestMovementCorrection(m('u1', 'reversal'), 'u1'), isFalse);
      expect(canRequestMovementCorrection(m('u1', 'issue'), null), isFalse);
    });
  });
}
