import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/features/assets/data/fleet_signals_repository.dart';
import 'package:tyre_pulse/features/assets/data/vehicle_fleet_repository.dart';
import 'package:tyre_pulse/features/assets/domain/fleet_signals.dart';
import 'package:tyre_pulse/features/assets/domain/vehicle_asset.dart';
import 'package:tyre_pulse/features/assets/presentation/vehicle_fleet_providers.dart';
import 'package:tyre_pulse/features/assets/presentation/vehicles_list_screen.dart';

import 'shot_harness.dart';

void main() {
  setUpAll(loadShotFonts);

  testWidgets('vehicles list', (WidgetTester tester) async {
    if (!shotsEnabled) return;
    final FleetSignals signals = FleetSignals.fromRows(
      pmRows: const <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 'p1',
          'asset_no': 'CP-045',
          'status': 'active',
          'meter_source': 'odometer',
          'next_due_meter': 68740,
        },
      ],
      actionRows: const <Map<String, dynamic>>[
        <String, dynamic>{'id': 'a1', 'asset_no': 'CP-045', 'status': 'open'},
      ],
    );
    const VehicleFleetListLoaded register = VehicleFleetListLoaded(
      assets: <VehicleAsset>[
        VehicleAsset(
          id: 'pump',
          assetNo: 'CP-045',
          make: 'SANY',
          model: 'SYG5360THB',
          vehicleType: 'Concrete Pump',
          site: 'NHC',
          status: 'Active',
          currentKm: 68420,
        ),
        VehicleAsset(
          id: 'tm',
          assetNo: 'TM514',
          make: 'Sany',
          vehicleType: 'TR-MIXER',
          site: 'DIRIYAH-G1',
          status: 'Active',
          currentKm: 112300,
        ),
        VehicleAsset(
          id: 'bus',
          assetNo: 'BUS-062',
          vehicleType: 'BUS',
          site: 'NHC',
          status: 'Active',
        ),
        VehicleAsset(
          id: 'gen',
          assetNo: 'GEN-021',
          vehicleType: 'GENERATOR',
          site: 'AMAALA',
          status: 'Inactive',
        ),
      ],
      truncated: false,
    );
    final List<Override> o = <Override>[
      vehicleFleetListProvider.overrideWith((Ref ref) async => register),
      fleetSignalsProvider
          .overrideWith((Ref ref) async => FleetSignalsLoaded(signals)),
    ];
    await shoot(
      tester,
      name: 'assets_vehicles',
      overrides: o,
      home: () => const VehiclesListScreen(),
    );
  });
}
