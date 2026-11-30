// http is a transitive dependency of supabase_flutter; the test fakes the
// HTTP edge so the real repository code runs unchanged.
// ignore_for_file: depend_on_referenced_packages
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tyre_pulse/features/inventory/data/physical_inventory_repository.dart';
import 'package:tyre_pulse/features/inventory/domain/physical_capture.dart';

({SupabaseClient client, List<http.Request> calls}) _client({
  required Object results,
  int specsStatus = 200,
  Object specs = const <Object?>[],
}) {
  final List<http.Request> calls = <http.Request>[];
  final SupabaseClient client = SupabaseClient(
    'http://qa.local',
    'anon-key',
    httpClient: MockClient((http.Request r) async {
      calls.add(r);
      final bool rpc = r.url.path.endsWith('/rpc/inv_material_search');
      return http.Response(
        jsonEncode(rpc ? <String, Object?>{'results': results} : specs),
        rpc ? 200 : specsStatus,
        headers: <String, String>{'content-type': 'application/json'},
        request: r,
      );
    }),
  );
  return (client: client, calls: calls);
}

const List<Object?> _two = <Object?>[
  <String, Object?>{
    'canonical_id': 'c1',
    'description': 'Seal',
    'status': 'active',
  },
  <String, Object?>{
    'canonical_id': 'c2',
    'description': 'Hose',
    'status': 'active',
  },
];

void main() {
  test('reads specs once, only for the materials found', () async {
    final c = _client(
      results: _two,
      specs: <Object?>[
        <String, Object?>{
          'id': 'c1',
          'specs': <String, Object?>{
            'fits_vehicle': 'SANY',
            'requested_locations': <Object?>['Metro'],
          },
        },
        <String, Object?>{'id': 'c2', 'specs': <String, Object?>{}},
      ],
    );
    final List<MaterialPick> picks =
        await SupabasePhysicalInventoryRepository(c.client).search('seal');
    expect(picks.any((MaterialPick p) => p.useUnread), isFalse);
    expect(picks.first.use.fitsVehicle, 'SANY');
    expect(picks.first.use.neededAt, <String>['Metro']);
    expect(picks.last.use.fitsVehicle, isNull);
    expect(c.calls, hasLength(2));
    final http.Request read = c.calls.last;
    expect(read.method, 'GET');
    expect(read.url.path, '/rest/v1/material_canonical');
    expect(read.url.queryParameters['select'], 'id,specs');
    expect(read.url.queryParameters['id'], 'in.("c1","c2")');
    expect(read.url.queryParameters['limit'], '2');
  });

  test('a failed specs read keeps the results and marks them', () async {
    final c = _client(
      results: _two,
      specsStatus: 403,
      specs: <String, Object?>{'code': '42501', 'message': 'denied'},
    );
    final List<MaterialPick> picks =
        await SupabasePhysicalInventoryRepository(c.client).search('seal');
    expect(picks.map((MaterialPick p) => p.label), <String>['Seal', 'Hose']);
    expect(picks.every((MaterialPick p) => p.useUnread), isTrue);
  });

  test('a material the read does not return is marked unread', () async {
    final c = _client(
      results: _two,
      specs: <Object?>[
        <String, Object?>{'id': 'c1', 'specs': <String, Object?>{}},
      ],
    );
    final List<MaterialPick> picks =
        await SupabasePhysicalInventoryRepository(c.client).search('seal');
    expect(picks.map((MaterialPick p) => p.useUnread), <bool>[false, true]);
  });

  test('no results means no second read', () async {
    final c = _client(results: const <Object?>[]);
    expect(
      await SupabasePhysicalInventoryRepository(c.client).search('zzz'),
      isEmpty,
    );
    expect(c.calls, hasLength(1));
  });
}
