import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/features/inventory/domain/material_use.dart';
import 'package:tyre_pulse/features/inventory/domain/physical_capture.dart';
import 'package:tyre_pulse/features/stock_count/domain/store_item_card.dart';

void main() {
  test('reads the vehicle and the sites from specs', () {
    final MaterialUse use = MaterialUse.fromSpecs(const <String, Object?>{
      'fits_vehicle': '  Transit mixer, 3rd generation; Mobile concrete pump ',
      'requested_locations': <Object?>['DG2 Diriyah', ' Metro ', 'metro'],
    });
    expect(
      use.fitsVehicle,
      'Transit mixer, 3rd generation; Mobile concrete pump',
    );
    expect(use.neededAt, <String>['DG2 Diriyah', 'Metro']);
    expect(
      use.fitsVehicleDisplay,
      '\u2068Transit mixer, 3rd generation; Mobile concrete pump\u2069',
    );
    expect(
      use.neededAtDisplay,
      '\u2068DG2\u00A0Diriyah\u2069\u00A0· \u2068Metro\u2069',
    );
  });

  test('a long site name can still wrap', () {
    const String long = 'DEMO Northern Region Central Workshop Store';
    expect(
      const MaterialUse(neededAt: <String>[long]).neededAtDisplay,
      '\u2068$long\u2069',
    );
  });

  test('older rows with only fits_vehicle have no sites', () {
    final MaterialUse use =
        MaterialUse.fromSpecs(const <String, Object?>{'fits_vehicle': 'SANY'});
    expect(use.fitsVehicle, 'SANY');
    expect(use.neededAt, isEmpty);
    expect(use.neededAtDisplay, isNull);
  });

  test('nothing is stated for missing, blank or malformed values', () {
    for (final Object? specs in <Object?>[
      null,
      'text',
      <Object?>[],
      <String, Object?>{},
      <String, Object?>{'fits_vehicle': null, 'requested_locations': null},
      <String, Object?>{
        'fits_vehicle': '  ',
        'requested_locations': <Object?>[],
      },
      <String, Object?>{
        'fits_vehicle': 'null',
        'requested_locations': <Object?>['', null, 7, 'null'],
      },
      <String, Object?>{
        'fits_vehicle': <Object?>['SANY'],
        'requested_locations': 'Metro',
      },
    ]) {
      final MaterialUse use = MaterialUse.fromSpecs(specs);
      expect(use.fitsVehicleDisplay, isNull, reason: '$specs');
      expect(use.neededAtDisplay, isNull, reason: '$specs');
    }
  });

  test('a catalogue entry carries the use from its specs', () {
    final StoreCatalogueEntry entry =
        StoreCatalogueEntry.fromJson(const <String, Object?>{
      'id': 'c1',
      'description': 'Seal',
      'status': 'active',
      'specs': <String, dynamic>{'fits_vehicle': 'SANY'},
    });
    expect(entry.use.fitsVehicle, 'SANY');
    expect(
      StoreCatalogueEntry.fromJson(const <String, Object?>{'id': 'c2'})
          .use
          .fitsVehicle,
      isNull,
    );
  });

  test('search picks take the use of their material', () {
    const List<MaterialPick> picks = <MaterialPick>[
      MaterialPick(
        canonicalId: 'c1',
        variantId: 'v1',
        classification: 'genuine',
        label: 'Seal / Sany 1',
      ),
      MaterialPick(canonicalId: 'c1', label: 'Seal'),
      MaterialPick(canonicalId: 'c2', label: 'Hose'),
    ];
    final List<MaterialPick> out =
        MaterialPick.withUse(picks, <Map<String, Object?>>[
      <String, Object?>{
        'id': 'c1',
        'specs': <String, Object?>{'fits_vehicle': 'SANY'},
      },
    ]);
    expect(
      out.map((MaterialPick p) => p.use.fitsVehicle),
      <String?>['SANY', 'SANY', null],
    );
    expect(out.first.variantId, 'v1');
    expect(out.first.classification, 'genuine');
    expect(out.first.label, 'Seal / Sany 1');
    // c2 had no row back: unread, which is not the same as "not stated".
    expect(
      out.map((MaterialPick p) => p.useUnread),
      <bool>[false, false, true],
    );

    final List<MaterialPick> unread = MaterialPick.withUse(picks, null);
    expect(unread.every((MaterialPick p) => p.useUnread), isTrue);
    expect(unread.map((MaterialPick p) => p.label), picks.map((e) => e.label));
  });
}
