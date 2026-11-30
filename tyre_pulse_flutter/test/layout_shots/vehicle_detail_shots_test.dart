// ignore_for_file: unused_element_parameter
/// Renders [VehicleDetailScreen] behind a real [MaterialApp], driving both
/// the outer [TpModuleGuard]'s decision (via [moduleAccessResolverProvider])
/// and the inner seven-state mapping (via [vehicleDetailProvider]).
///
/// [canAccessModuleProvider] must be overridden in EVERY test that reaches
/// `_DetailView`: it is watched unconditionally by that widget to decide
/// whether the report-issue and work-order actions are enabled, and its real dependency chain -
/// `moduleAccessProvider` -> `accessStateProvider` - throws
/// `UnimplementedError` by default (`permission_providers.dart`'s own doc:
/// "Override it at the composition root ... It throws rather than
/// returning a permissive default"). Overriding the family member directly
/// bypasses that whole chain, which is the correct scope for a test of
/// THIS screen rather than of the permission resolver.
///
/// Like `vehicles_list_screen_test.dart`, a plain [MaterialApp] is enough:
/// this screen's [TpScaffold] carries no `backFallback` at all (see the
/// screen's own library comment for why). The action buttons are asserted for
/// presence but not tapped; their route and sheet behavior are tested by the
/// features that own those flows.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// `Override` is deliberately not exported by the main flutter_riverpod
// barrel in Riverpod 3.x (it carries a `@publicInMisc` marker in the
// package's own source) - `misc.dart` is the sanctioned escape hatch for
// naming it explicitly, which this file's helper signatures below do.
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/app/router/route_access.dart';
import 'package:tyre_pulse/core/design_system/design_system.dart';
import 'package:tyre_pulse/core/permissions/module_registry.dart';
import 'package:tyre_pulse/core/permissions/permission_providers.dart';
import 'package:tyre_pulse/features/assets/data/asset_360_repository.dart';
import 'package:tyre_pulse/features/assets/data/asset_insights_repository.dart';
import 'package:tyre_pulse/features/assets/data/vehicle_fleet_repository.dart';
import 'package:tyre_pulse/features/assets/domain/asset_financials.dart';
import 'package:tyre_pulse/features/assets/domain/asset_timeline.dart';
import 'package:tyre_pulse/features/assets/domain/vehicle_asset.dart';
import 'package:tyre_pulse/features/assets/presentation/asset_insights_providers.dart';
import 'package:tyre_pulse/features/assets/presentation/vehicle_detail_screen.dart';
import 'package:tyre_pulse/features/assets/presentation/vehicle_fleet_providers.dart';
import 'shot_harness.dart';

const String _assetNo = 'TM514';

/// A real-shaped fake of the Vehicle 360 reads: one inspection today and one
/// grid line today, so the Timeline and Costs tabs render loaded content.
class _FakeInsightsSource implements AssetInsightsSource {
  _FakeInsightsSource() : truncated = false;

  static String get _today => AssetCostPeriod.isoDay(DateTime.now());

  /// Simulates the grid read stopping at its row cap.
  final bool truncated;

  /// Every timeline source actually queried, in order.
  final List<AssetTimelineFilter> queried = <AssetTimelineFilter>[];

  @override
  Future<PagedRows<Map<String, dynamic>>> costLines(
    AssetScope scope, {
    required String fromIso,
    required String toIso,
  }) async =>
      PagedRows<Map<String, dynamic>>(
        truncated: truncated,
        rows: <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 'l1',
            'event_date': _today,
            'currency': 'SAR',
            'spare_cost': 1200,
            'oil_cost': 0,
            'tyre_cost': 0,
            'work_order_no': 'GCKR/JC/0001',
            'item_description': 'Filter',
          },
        ],
      );

  @override
  Future<PagedRows<Map<String, dynamic>>> jobCards(
    AssetScope scope, {
    required String fromIso,
    required String toIso,
  }) async =>
      const PagedRows<Map<String, dynamic>>(
        rows: <Map<String, dynamic>>[],
        truncated: false,
      );

  @override
  Future<List<Map<String, dynamic>>> meterReadings(
    AssetScope scope, {
    required bool engineHours,
    required String fromIso,
    required String toIso,
  }) async =>
      const <Map<String, dynamic>>[];

  @override
  Future<List<Map<String, dynamic>>> timelineRows(
    AssetScope scope,
    AssetTimelineFilter source, {
    required String fromIso,
  }) async {
    queried.add(source);
    return switch (source) {
      AssetTimelineFilter.inspections => <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 'i1',
            'inspection_date': _today,
            'inspector': 'A. Rahman',
            'approval_status': 'approved',
          },
        ],
      AssetTimelineFilter.accidents => <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 'acc1',
            'incident_date': _today,
            'reference_no': 'ACC-2026-0001',
            'status': 'reported',
          },
        ],
      _ => const <Map<String, dynamic>>[],
    };
  }
}

/// A real-shaped fake of the Vehicle 360 header reads. Defaults: nothing
/// recorded, so the header shows no hours, no alert strip and the Documents
/// tab its empty state.
class _Fake360Source implements Asset360Source {
  _Fake360Source({
    this.engineHours,
    this.pmRows = const <Map<String, dynamic>>[],
    this.actionRows = const <Map<String, dynamic>>[],
    this.documentRow,
  });

  final num? engineHours;
  final List<Map<String, dynamic>> pmRows;
  final List<Map<String, dynamic>> actionRows;
  final Map<String, dynamic>? documentRow;
  int pmReads = 0;
  int actionReads = 0;

  @override
  Future<Map<String, dynamic>?> latestEngineHours(AssetScope scope) async =>
      engineHours == null
          ? null
          : <String, dynamic>{
              'id': 'h1',
              'reading_date': '2026-09-01',
              'engine_hours': engineHours,
            };

  @override
  Future<List<Map<String, dynamic>>> pmPlans(AssetScope scope) async {
    pmReads++;
    return pmRows;
  }

  @override
  Future<List<Map<String, dynamic>>> tyreActions(AssetScope scope) async {
    actionReads++;
    return actionRows;
  }

  @override
  Future<Map<String, dynamic>?> documents(String fleetRowId) async =>
      documentRow;
}

Override _resolved(VehicleDetailOutcome outcome, {String assetNo = _assetNo}) =>
    vehicleDetailProvider(assetNo).overrideWith((Ref ref) async => outcome);

void main() {
  setUpAll(loadShotFonts);
  testWidgets('vehicle detail', (WidgetTester tester) async {
    if (!shotsEnabled) return;
    const VehicleAsset asset = VehicleAsset(
      id: 'v1',
      assetNo: 'TM4271',
      fleetNumber: 'MIX-4271',
      vehicleType: 'TR-MIXER',
      site: 'Qiddiya G2',
      status: 'Active',
      currentKm: 88421,
    );
    await shoot(
      tester,
      name: 'assets_vehicle_detail',
      size: const Size(390, 1700),
      overrides: <Override>[
        for (final ModuleKey k in <ModuleKey>[
          ModuleKey.reportIssue,
          ModuleKey.workorders,
          ModuleKey.accidents,
          ModuleKey.washing,
          ModuleKey.vehicles,
          ModuleKey.pm,
          ModuleKey.tasks,
          ModuleKey.inspect,
        ])
          canAccessModuleProvider(k).overrideWith((Ref ref) => true),
        assetInsightsSourceProvider
            .overrideWith((Ref ref) => _FakeInsightsSource()),
        asset360SourceProvider.overrideWith((Ref ref) => _Fake360Source()),
        vehicleInspectionDraftProvider('TM4271')
            .overrideWith((Ref ref) async => null),
        _resolved(const VehicleDetailLoaded(asset), assetNo: 'TM4271'),
      ],
      home: () => const VehicleDetailScreen(assetNo: 'TM4271'),
    );
  });
}
