// ignore_for_file: unused_element_parameter
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/app/router/routes.dart';
import 'package:tyre_pulse/core/permissions/access_resolver.dart';
import 'package:tyre_pulse/core/permissions/roles.dart';
import 'package:tyre_pulse/core/workspace/workspace_context.dart';
import 'package:tyre_pulse/core/workspace/workspace_providers.dart';
import 'package:tyre_pulse/core/workspace/workspace_scope.dart';
import 'package:tyre_pulse/features/assets/data/vehicle_fleet_repository.dart';
import 'package:tyre_pulse/features/assets/presentation/vehicle_fleet_providers.dart';
import 'package:tyre_pulse/features/extras/data/fleet_ai_repository.dart';
import 'package:tyre_pulse/features/extras/data/repair_request_repository.dart';
import 'package:tyre_pulse/features/extras/domain/fleet_ai.dart';
import 'package:tyre_pulse/features/extras/extras_providers.dart';
import 'package:tyre_pulse/features/extras/presentation/fleet_ai_screen.dart';
import 'package:tyre_pulse/features/extras/presentation/repair_request_screen.dart';

import 'shot_harness.dart';

const WorkspaceContext _workspace = WorkspaceContext(
  userId: 'user-1',
  role: UserRole.known(RoleId.admin),
  effectivePermissions: AccessState(role: UserRole.known(RoleId.admin)),
  countryScope: CountryScope.none,
  siteScope: SiteScope.none,
  activeCountry: 'KSA',
  fullName: 'Field Driver',
  legacySite: 'NHC',
);

class _FakeAi implements FleetAiRepository {
  _FakeAi({required this.snapshot, this.answer, this.failure});

  final FleetAiSnapshot snapshot;
  final String? answer;
  final FleetAiFailureKind? failure;
  final List<List<Map<String, String>>> asked = <List<Map<String, String>>>[];

  @override
  Future<FleetAiSnapshot> loadSnapshot({
    String? country,
    DateTime? now,
  }) async =>
      snapshot;

  @override
  Future<String> ask({
    required String system,
    required List<Map<String, String>> messages,
  }) async {
    asked.add(messages);
    if (failure != null) throw FleetAiFailure(failure!);
    return answer!;
  }
}

class _FakeRepair implements RepairRequestRepository {
  final List<Map<String, Object?>> rows = <Map<String, Object?>>[];

  @override
  Future<RepairRequestReceipt> submit(Map<String, Object?> row) async {
    rows.add(row);
    return const RepairRequestReceipt(id: 'r1', rfrNo: 'GC/RFR/0001/0926');
  }
}

class _FakeFleetSource implements VehicleFleetSource {
  @override
  Future<Map<String, dynamic>?> fetchByAssetNo({
    required String assetNo,
    required String? country,
    String? organisationId,
  }) async =>
      <String, dynamic>{
        'id': 'v1',
        'asset_no': assetNo,
        'vehicle_type': 'TR-MIXER',
        'site': 'DIRIYAH-G1',
        'registration_no': '1234 ABC',
      };

  @override
  Future<List<Map<String, dynamic>>> fetchPage({
    required int from,
    required int to,
    required String? country,
  }) async =>
      const <Map<String, dynamic>>[];
}

void main() {
  setUpAll(loadShotFonts);
  testWidgets('fleet ai', (WidgetTester tester) async {
    if (!shotsEnabled) return;
    await shoot(
      tester,
      name: 'extras_fleet_ai',
      overrides: <Override>[
        workspaceContextProvider.overrideWithValue(_workspace),
        fleetAiRepositoryProvider.overrideWithValue(
          _FakeAi(
            snapshot: const FleetAiSnapshot(vehicles: 10, criticalTyres: 2),
            answer: 'ok',
          ),
        ),
      ],
      home: () => const FleetAiScreen(route: FleetAiRoute()),
    );
  });
  testWidgets('repair request', (WidgetTester tester) async {
    if (!shotsEnabled) return;
    await shoot(
      tester,
      name: 'extras_repair_request',
      size: const Size(390, 1500),
      overrides: <Override>[
        workspaceContextProvider.overrideWithValue(_workspace),
        repairRequestRepositoryProvider.overrideWithValue(_FakeRepair()),
        vehicleFleetRepositoryProvider.overrideWithValue(
          VehicleFleetRepository(_FakeFleetSource()),
        ),
      ],
      home: () => const RepairRequestScreen(
        route: RepairRequestRoute(assetNo: AssetNo('TM514')),
      ),
    );
  });
}
