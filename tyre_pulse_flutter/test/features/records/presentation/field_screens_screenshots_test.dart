// Review screenshots of the field screens (tyre records, inspections, my
// plans, serial search, tyre detail, take action, meter log, washing, wash
// history) at 360x800, English light and Arabic dark. Not a golden: nothing
// is compared. Runs only when asked, because it needs real host fonts:
//
//   TP_FIELD_SHOTS=/abs/out/dir TP_SHOT_TAG=after flutter test \
//     test/features/records/presentation/field_screens_screenshots_test.dart
//
// Text font: macOS "Arial Unicode" (Latin + Arabic) or TP_SCREENSHOT_FONT,
// registered as Roboto; Material Icons from the Flutter SDK.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tyre_pulse/app/localization/tp_localizations.dart';
import 'package:tyre_pulse/app/router/routes.dart';
import 'package:tyre_pulse/app/theme/tp_theme.dart';
import 'package:tyre_pulse/core/permissions/access_resolver.dart';
import 'package:tyre_pulse/core/permissions/permission_providers.dart';
import 'package:tyre_pulse/core/permissions/roles.dart';
import 'package:tyre_pulse/core/workspace/workspace_context.dart';
import 'package:tyre_pulse/core/workspace/workspace_providers.dart';
import 'package:tyre_pulse/core/workspace/workspace_scope.dart';
import 'package:tyre_pulse/features/assets/data/vehicle_fleet_repository.dart';
import 'package:tyre_pulse/features/assets/presentation/vehicle_fleet_providers.dart';
import 'package:tyre_pulse/features/inspections/data/inspection_draft_repository.dart';
import 'package:tyre_pulse/features/inspections/data/inspection_plan_repository.dart';
import 'package:tyre_pulse/features/inspections/data/inspection_remote_repository.dart';
import 'package:tyre_pulse/features/inspections/data/inspection_submission_queue.dart';
import 'package:tyre_pulse/features/inspections/domain/inspection_draft_summary.dart';
import 'package:tyre_pulse/features/inspections/domain/inspection_plan.dart';
import 'package:tyre_pulse/features/inspections/domain/inspection_record.dart';
import 'package:tyre_pulse/features/inspections/domain/queued_inspection.dart';
import 'package:tyre_pulse/features/inspections/inspections_providers.dart';
import 'package:tyre_pulse/features/inspections/presentation/inspection_detail_screen.dart';
import 'package:tyre_pulse/features/inspections/presentation/inspection_history_screen.dart';
import 'package:tyre_pulse/features/inspections/presentation/my_plans_screen.dart';
import 'package:tyre_pulse/features/meter_logs/data/meter_log_repository.dart';
import 'package:tyre_pulse/features/meter_logs/data/meter_reading.dart';
import 'package:tyre_pulse/features/meter_logs/meter_logs_providers.dart';
import 'package:tyre_pulse/features/meter_logs/presentation/meter_log_screen.dart';
import 'package:tyre_pulse/features/records/domain/models/tyre_record.dart';
import 'package:tyre_pulse/features/records/presentation/tyre_records_list_screen.dart';
import 'package:tyre_pulse/features/records/records_providers.dart';
import 'package:tyre_pulse/features/tyre_diagram/presentation/tyre_detail_screen.dart';
import 'package:tyre_pulse/features/tyre_diagram/presentation/tyre_take_action_screen.dart';
import 'package:tyre_pulse/features/tyres/data/tyre_lookup_repository.dart';
import 'package:tyre_pulse/features/tyres/domain/tyre_lookup_record.dart';
import 'package:tyre_pulse/features/tyres/domain/tyre_scrap_mark.dart';
import 'package:tyre_pulse/features/tyres/presentation/serial_search_deps.dart';
import 'package:tyre_pulse/features/tyres/presentation/serial_search_screen.dart';
import 'package:tyre_pulse/features/washing/data/wash_record.dart';
import 'package:tyre_pulse/features/washing/data/wash_repository.dart';
import 'package:tyre_pulse/features/washing/presentation/wash_history_screen.dart';
import 'package:tyre_pulse/features/washing/presentation/washing_screen.dart';
import 'package:tyre_pulse/features/washing/washing_providers.dart';

import '../records_test_support.dart';

const AccessState _admin = AccessState(role: UserRole.known(RoleId.admin));

const WorkspaceContext _ws = WorkspaceContext(
  userId: 'user-1',
  role: UserRole.known(RoleId.admin),
  effectivePermissions: _admin,
  countryScope: CountryScope.none,
  siteScope: SiteScope.none,
  companyId: 'org-1',
  tenantId: 'org-1',
  activeCountry: 'KSA',
  legacySite: 'NHC',
  fullName: 'Ahmed Saleh',
);

String _day(int ago) {
  final DateTime d = DateTime.now().subtract(Duration(days: ago));
  return '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}

String? _textFont() {
  final String? env = Platform.environment['TP_SCREENSHOT_FONT'];
  if (env != null && File(env).existsSync()) return env;
  const String mac = '/System/Library/Fonts/Supplemental/Arial Unicode.ttf';
  return File(mac).existsSync() ? mac : null;
}

Future<void> _load(String family, String path) async {
  final ByteData bytes =
      ByteData.view(Uint8List.fromList(File(path).readAsBytesSync()).buffer);
  await (FontLoader(family)..addFont(Future<ByteData>.value(bytes))).load();
}

// --- fakes --------------------------------------------------------------

final class _Drafts implements InspectionDraftRepository {
  @override
  Future<List<InspectionDraftSummary>> draftsForUser(String userId) async =>
      <InspectionDraftSummary>[
        InspectionDraftSummary(
          draftKey: 'd1',
          assetNo: 'TM514',
          filled: 8,
          total: 13,
          updatedAt: DateTime.now(),
          site: 'NHC',
        ),
      ];
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

final class _Queue implements InspectionSubmissionQueue {
  @override
  Future<InspectionQueueReadResult> list() async =>
      const InspectionQueueReadResult.ok(<QueuedInspection>[]);
  @override
  Future<QueuedInspection?> byId(String id) async => null;
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

InspectionRecord _record(String id, String asset, String day, String? appr) =>
    InspectionRecord.fromRow(<String, Object?>{
      'id': id,
      'asset_no': asset,
      'site': 'NHC',
      'vehicle_type': 'TR-MIXER',
      'inspector': 'Ahmed Saleh',
      'inspection_date': day,
      'status': 'Done',
      'approval_status': appr,
      'odometer_km': 128450,
      'hour_meter': 5120.5,
      'tyre_conditions': const <String, Object?>{
        'LHF1': <String, Object?>{
          'condition': 'Good',
          'tread_depth': 11,
          'pressure_psi': 120,
          'checked': true,
        },
      },
    });

final class _Remote implements InspectionRemoteRepository {
  @override
  Future<InspectionRecord?> byId(String id) async =>
      _record(id, 'TM514', _day(1), 'pending_approval');
  @override
  Future<List<InspectionRecord>> myInspections({
    required String createdBy,
    int limit = 50,
  }) async =>
      <InspectionRecord>[
        _record('r1', 'TM514', _day(1), 'pending_approval'),
        _record('r2', 'MP090', _day(3), 'approved'),
        _record('r3', 'TM402', _day(6), 'rejected'),
        _record('r4', 'PL077', _day(9), null),
      ];
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

final class _Lookup implements TyreLookupRepository {
  @override
  Future<TyreLookupRecord?> lookupBySerial(String rawSerial) async =>
      const TyreLookupRecord(
        id: 't1',
        brand: 'Bridgestone',
        size: '315/80R22.5',
        tyrePosition: 'LHF1',
        assetNo: 'TM514',
        site: 'NHC',
        treadDepth: '11',
      );
  @override
  Future<ScrapMark?> getScrapMark(String rawSerial) async => null;
  @override
  Future<bool> canScrap() async => true;
  @override
  Future<bool> canUnscrap() async => true;
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

final class _Meter implements MeterLogRepository {
  @override
  Future<LastOdometerReading?> getLastOdometer(String assetNo) async => null;
  @override
  Future<LastOdometerReading?> readLastOdometer(String assetNo) async => null;
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

final class _Fleet implements VehicleFleetSource {
  @override
  Future<Map<String, dynamic>?> fetchByAssetNo({
    required String assetNo,
    required String? country,
    String? organisationId,
  }) async =>
      null;
  @override
  Future<List<Map<String, dynamic>>> fetchPage({
    required int from,
    required int to,
    required String? country,
  }) async =>
      const <Map<String, dynamic>>[];
}

final class _Wash implements WashRepository {
  @override
  Future<String?> currentUserDisplayName(String userId) async => 'Ahmed Saleh';
  @override
  Future<List<WashRecord>> listRecentWashes({int limit = 200}) async =>
      <WashRecord>[
        WashRecord.fromRow(<String, dynamic>{
          'id': 'a',
          'asset_no': 'TM514',
          'wash_date': _day(0),
          'wash_time': '07:40',
          'wash_type': 'Full',
          'site': 'NHC',
          'created_by': 'user-1',
          'entry_name': 'Ahmed Saleh',
          'photos': <String>['p1', 'p2'],
        }),
        WashRecord.fromRow(<String, dynamic>{
          'id': 'b',
          'asset_no': 'TM514',
          'wash_date': _day(4),
          'wash_type': 'Exterior',
          'site': 'NHC',
          'entry_name': 'Omar Ali',
        }),
        WashRecord.fromRow(<String, dynamic>{
          'id': 'c',
          'asset_no': 'MP090',
          'wash_date': _day(12),
          'wash_type': 'Full',
          'site': 'RIY-MET',
        }),
      ];
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

List<TyreRecord> _tyres() => <TyreRecord>[
      buildTyreRecord(
        id: '1',
        assetNo: 'TM514',
        serialNo: 'YMA55312',
        brand: 'Bridgestone',
        size: '315/80R22.5',
        site: 'NHC',
        tyrePosition: 'LHF1',
        issueDate: '2026-03-04',
        kmAtFitment: 98000,
        totalKm: 30450,
        status: 'Installed',
      ),
      buildTyreRecord(
        id: '2',
        assetNo: 'MP090',
        serialNo: 'K507B403590',
        brand: 'Triangle',
        size: '385/65R22.5',
        site: 'RIY-MET',
        tyrePosition: 'RHR1-O',
        issueDate: '2025-11-20',
        riskLevel: 'High',
        status: 'Installed',
      ),
      buildTyreRecord(
        id: '3',
        assetNo: 'TM402',
        serialNo: 'EP0604207',
        brand: 'Longmarch',
        size: '315/80R22.5',
        site: 'NHC',
        issueDate: '2025-06-02',
        status: 'Removed',
      ),
    ];

InspectionPlanPage _plans() {
  final DateTime now = DateTime.now().toUtc();
  final DateTime today = DateTime.utc(now.year, now.month, now.day);
  return InspectionPlanPage(
    truncated: false,
    plans: <InspectionPlan>[
      InspectionPlan(
        id: 'p1',
        assetNo: 'TM514',
        scheduledDate: today.subtract(const Duration(days: 2)),
        state: InspectionPlanState.missed,
        site: 'NHC',
        vehicleType: 'TR-MIXER',
        daysLate: 2,
      ),
      InspectionPlan(
        id: 'p2',
        assetNo: 'MP090',
        scheduledDate: today,
        state: InspectionPlanState.due,
        site: 'NHC',
        vehicleType: 'PUMPS',
        inspectionTime: '09:00',
      ),
      InspectionPlan(
        id: 'p3',
        assetNo: 'TM402',
        scheduledDate: today,
        state: InspectionPlanState.done,
        site: 'NHC',
        matchedDate: today,
      ),
      InspectionPlan(
        id: 'p4',
        assetNo: 'PL077',
        scheduledDate: today.add(const Duration(days: 1)),
        state: InspectionPlanState.upcoming,
        site: 'RIY-MET',
      ),
      InspectionPlan(
        id: 'p5',
        assetNo: 'TM611',
        scheduledDate: today.add(const Duration(days: 1)),
        state: InspectionPlanState.upcoming,
        site: 'RIY-MET',
      ),
    ],
  );
}

void main() {
  final String? out = Platform.environment['TP_FIELD_SHOTS'];
  final String tag = Platform.environment['TP_SHOT_TAG'] ?? 'after';
  final bool enabled = out != null && out.isNotEmpty && _textFont() != null;

  setUpAll(() async {
    if (!enabled) return;
    final String root = Platform.environment['FLUTTER_ROOT'] ?? '';
    await _load('Roboto', _textFont()!);
    await _load(
      'MaterialIcons',
      '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    );
  });

  Future<void> save(WidgetTester tester, GlobalKey shot, String name) async {
    final RenderRepaintBoundary b =
        shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final ui.Image image = await b.toImage(pixelRatio: 2);
      final ByteData? png =
          await image.toByteData(format: ui.ImageByteFormat.png);
      Directory(out!).createSync(recursive: true);
      File('$out/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
  }

  Future<void> settle(WidgetTester tester) async {
    for (int i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  final List<(String, Brightness, Locale)> variants =
      <(String, Brightness, Locale)>[
    ('en_light', Brightness.light, const Locale('en')),
    ('ar_dark', Brightness.dark, const Locale('ar')),
  ];

  final List<Override> common = <Override>[
    accessStateProvider.overrideWithValue(_admin),
    workspaceContextProvider.overrideWithValue(_ws),
    activeCountryProvider.overrideWithValue('KSA'),
    tyreRecordsRepositoryProvider
        .overrideWithValue(FakeTyreRecordsRepository(dataset: _tyres())),
    inspectionSyncEngineProvider.overrideWith(
      (Ref ref) => throw StateError('offline'),
    ),
    inspectionDraftRepositoryProvider.overrideWithValue(_Drafts()),
    inspectionSubmissionQueueProvider.overrideWithValue(_Queue()),
    inspectionRemoteRepositoryProvider.overrideWithValue(_Remote()),
    myInspectionPlansProvider.overrideWith((Ref ref) async => _plans()),
    tyreLookupRepositoryProvider.overrideWithValue(_Lookup()),
    meterLogRepositoryProvider.overrideWithValue(_Meter()),
    vehicleFleetRepositoryProvider
        .overrideWithValue(VehicleFleetRepository(_Fleet())),
    washRepositoryProvider.overrideWithValue(_Wash()),
    washOnlineCheckProvider.overrideWithValue(() async => true),
  ];

  // (file name, screen, scroll after first shot)
  final List<(String, Widget Function())> screens =
      <(String, Widget Function())>[
    ('records', () => const TyreRecordsListScreen(backFallback: '/home')),
    ('inspection_history', () => const InspectionHistoryScreen()),
    ('my_plans', () => const MyPlansScreen()),
    (
      'inspection_detail',
      () => const InspectionDetailScreen(
            route: InspectionDetailRoute(inspectionId: InspectionId('r1')),
          ),
    ),
    (
      'serial_search',
      () => const SerialSearchScreen(
            route: SerialSearchRoute(tyreSerial: TyreSerial('YMA55312')),
          ),
    ),
    (
      'tyre_detail',
      () => const TyreDetailScreen(
            positionCode: 'LHF1',
            vehicleType: 'TR-MIXER',
            entry: <String, Object?>{
              'condition': 'Good',
              'tread_depth': 11,
              'pressure_psi': 120,
              'serial_number': 'YMA55312',
              'checked': true,
            },
            assetNo: 'TM514',
            siteName: 'NHC',
          ),
    ),
    (
      'take_action',
      () => const TyreTakeActionScreen(
            positionCode: 'LHF1',
            assetNo: 'TM514',
            siteName: 'NHC',
            tyreSerial: 'YMA55312',
          ),
    ),
    ('meter_log', () => const MeterLogScreen(route: MeterLogRoute())),
    ('washing', () => const WashingScreen(route: WashingRoute())),
    ('wash_history', () => const WashHistoryScreen()),
  ];

  for (final (String name, Widget Function() build) in screens) {
    for (final (String v, Brightness b, Locale l) in variants) {
      testWidgets('$name $v', skip: !enabled, (WidgetTester tester) async {
        tester.view
          ..physicalSize = const Size(360, 800)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final ProviderContainer c = ProviderContainer(overrides: common);
        addTearDown(c.dispose);
        final GoRouter router = GoRouter(
          routes: <RouteBase>[
            GoRoute(path: '/', builder: (_, __) => build()),
          ],
        );
        final GlobalKey shot = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: shot,
            child: UncontrolledProviderScope(
              container: c,
              child: MaterialApp.router(
                debugShowCheckedModeBanner: false,
                routerConfig: router,
                locale: l,
                theme: b == Brightness.dark ? TpTheme.dark : TpTheme.light,
                localizationsDelegates: TpLocalizations.delegates,
                supportedLocales: TpLocalizations.supportedLocales,
              ),
            ),
          ),
        );
        await settle(tester);
        await save(tester, shot, '${name}_${tag}_$v');
        final Finder list = find.byType(Scrollable);
        if (list.evaluate().isNotEmpty) {
          await tester.drag(list.first, const Offset(0, -500));
          await settle(tester);
          await save(tester, shot, '${name}_${tag}_${v}_2');
        }
      });
    }
  }
}
