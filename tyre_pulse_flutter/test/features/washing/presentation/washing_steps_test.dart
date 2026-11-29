import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/app/localization/tp_direction.dart';
import 'package:tyre_pulse/app/localization/tp_localizations.dart';
import 'package:tyre_pulse/app/router/routes.dart';
import 'package:tyre_pulse/app/theme/tp_theme.dart';
import 'package:tyre_pulse/core/design_system/design_system.dart';
import 'package:tyre_pulse/core/permissions/access_resolver.dart';
import 'package:tyre_pulse/core/permissions/roles.dart';
import 'package:tyre_pulse/core/workspace/workspace_context.dart';
import 'package:tyre_pulse/core/workspace/workspace_providers.dart';
import 'package:tyre_pulse/core/workspace/workspace_scope.dart';
import 'package:tyre_pulse/features/assets/data/vehicle_fleet_repository.dart';
import 'package:tyre_pulse/features/assets/presentation/vehicle_fleet_providers.dart';
import 'package:tyre_pulse/features/inspections/domain/inspection_gps_fix.dart';
import 'package:tyre_pulse/features/washing/data/wash_photo_capture.dart';
import 'package:tyre_pulse/features/washing/data/wash_record.dart';
import 'package:tyre_pulse/features/washing/data/wash_repository.dart';
import 'package:tyre_pulse/features/washing/presentation/wash_history_screen.dart';
import 'package:tyre_pulse/features/washing/presentation/washing_screen.dart';
import 'package:tyre_pulse/features/washing/washing_providers.dart';

const WorkspaceContext _workspace = WorkspaceContext(
  userId: 'user-1',
  role: UserRole.known(RoleId.admin),
  effectivePermissions: AccessState(role: UserRole.known(RoleId.admin)),
  countryScope: CountryScope.none,
  siteScope: SiteScope.none,
  activeCountry: 'KSA',
  fullName: 'Field Driver',
);

String _daysAgo(int days) {
  final DateTime d = DateTime.now().subtract(Duration(days: days));
  return '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}

final class _Repo implements WashRepository {
  _Repo({this.history = const <WashRecord>[], this.failHistory = false});

  final List<String> verified = <String>[];

  @override
  Future<void> verifyWash(String washId, {String? note}) async =>
      verified.add(washId);

  final List<WashRecord> history;
  final bool failHistory;
  final List<SubmitWashInput> submitted = <SubmitWashInput>[];

  @override
  Future<String?> currentUserDisplayName(String userId) async => 'Ahmed Saleh';

  @override
  Future<List<WashRecord>> listRecentWashes({int limit = 200}) async {
    if (failHistory) throw StateError('offline');
    return history;
  }

  @override
  Future<Set<String>> submitWash({
    required WorkspaceContext workspace,
    required SubmitWashInput input,
  }) async {
    submitted.add(input);
    return const <String>{};
  }
}

class _Camera implements WashPhotoCapture {
  final List<WashPhotoSource> sources = <WashPhotoSource>[];
  int _n = 0;

  @override
  Future<CapturedWashPhoto?> captureAndStore({
    required String sessionKey,
    required int orderIndex,
    required WashPhotoSource source,
  }) async {
    sources.add(source);
    _n++;
    return CapturedWashPhoto(
      localPath: '/no/such/wash_$_n.jpg',
      capturedAt: DateTime.utc(2026, 11, 27, 6, _n),
    );
  }
}

class _Fleet implements VehicleFleetSource {
  _Fleet([this.vehicleType = 'TR-MIXER']);

  final String vehicleType;

  @override
  Future<Map<String, dynamic>?> fetchByAssetNo({
    required String assetNo,
    required String? country,
    String? organisationId,
  }) async =>
      <String, dynamic>{
        'id': 'v1',
        'asset_no': assetNo,
        'vehicle_type': vehicleType,
        'site': 'DIRIYAH-G1',
      };

  @override
  Future<List<Map<String, dynamic>>> fetchPage({
    required int from,
    required int to,
    required String? country,
  }) async =>
      const <Map<String, dynamic>>[];
}

Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  required _Repo repo,
  Size size = const Size(420, 900),
  String locale = 'en',
  bool dark = false,
  double textScale = 1,
  bool? online = false,
  String vehicleType = 'TR-MIXER',
  _Camera? camera,
  InspectionGpsFix? gps,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        workspaceContextProvider.overrideWithValue(_workspace),
        washRepositoryProvider.overrideWithValue(repo),
        washOnlineCheckProvider.overrideWithValue(() async => online),
        washPhotoCaptureProvider.overrideWithValue(camera ?? _Camera()),
        washLocateProvider.overrideWithValue(() async => gps),
        vehicleFleetRepositoryProvider.overrideWithValue(
          VehicleFleetRepository(_Fleet(vehicleType)),
        ),
      ],
      child: MaterialApp(
        theme: dark ? TpTheme.dark : TpTheme.light,
        locale: Locale(locale),
        supportedLocales: TpLocalizations.supportedLocales,
        localizationsDelegates: TpLocalizations.delegates,
        builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
          ),
          child: child!,
        ),
        home: home,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Brings [finder] into the lazily built list, scrolling up or down.
Future<void> _reveal(WidgetTester tester, Finder finder) async {
  final Finder list = find.byType(Scrollable).first;
  for (final double step in <double>[-300, 300]) {
    if (finder.evaluate().isNotEmpty) break;
    try {
      await tester.scrollUntilVisible(
        finder,
        step,
        scrollable: list,
        maxScrolls: 40,
      );
    } on StateError {
      // Not in that direction; try the other.
    }
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

Future<void> _tapKey(WidgetTester tester, Key key) async {
  await _reveal(tester, find.byKey(key));
  await tester.tap(find.byKey(key));
  await tester.pumpAndSettle();
}

Future<void> _enterAsset(WidgetTester tester, String asset) async {
  await tester.enterText(find.byType(TextField).first, asset);
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pumpAndSettle();
}

Future<void> _pickType(WidgetTester tester, String type) =>
    _tapKey(tester, WashingScreenKeys.typeOption(type));

Future<void> _addPhoto(WidgetTester tester, Key slot) async {
  final Finder add = find.descendant(
    of: find.byKey(slot),
    matching: find.byIcon(Icons.add_a_photo_outlined),
  );
  await _reveal(tester, add);
  await tester.tap(add);
  await tester.pumpAndSettle();
}

String _saveLabel(WidgetTester tester) {
  final TpButton button =
      tester.widget<TpButton>(find.byKey(WashingScreenKeys.save));
  return button.label;
}

void main() {
  testWidgets('shows four numbered steps and who is logging it once',
      (WidgetTester tester) async {
    await _pump(
      tester,
      const WashingScreen(route: WashingRoute()),
      repo: _Repo(),
      size: const Size(420, 4000),
    );

    expect(find.text('0 of 4 steps done'), findsOneWidget);
    expect(find.textContaining('Logged by Ahmed Saleh'), findsOneWidget);
    expect(find.textContaining('Entered by'), findsNothing);
    for (final String title in <String>[
      'Vehicle',
      'Wash type',
      'Photos',
      'Review and save',
    ]) {
      expect(find.textContaining(title), findsWidgets, reason: title);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('save button names what is missing and does not submit',
      (WidgetTester tester) async {
    final _Repo repo = _Repo();
    await _pump(tester, const WashingScreen(route: WashingRoute()), repo: repo);

    expect(_saveLabel(tester), 'Pick a vehicle');
    await tester.tap(find.byKey(WashingScreenKeys.save));
    await tester.pumpAndSettle();
    expect(repo.submitted, isEmpty);

    await _enterAsset(tester, 'TM514');
    expect(_saveLabel(tester), 'Choose a wash type');

    await _pickType(tester, 'Full');
    expect(find.text('Recorded as Full'), findsOneWidget);
    // The type alone is not enough: the audit needs before AND after photos.
    expect(_saveLabel(tester), 'Take before and after photos');
    await _addPhoto(tester, WashingScreenKeys.beforePhotos);
    expect(_saveLabel(tester), 'Take before and after photos');
    await _addPhoto(tester, WashingScreenKeys.afterPhotos);
    expect(_saveLabel(tester), 'Save Wash');
    expect(repo.submitted, isEmpty);
  });

  testWidgets('a wash is the whole vehicle: no sides, parts or extra fields',
      (WidgetTester tester) async {
    await _pump(
      tester,
      const WashingScreen(route: WashingRoute()),
      repo: _Repo(),
      size: const Size(420, 4000),
    );
    await _enterAsset(tester, 'TM514');
    // Only the two recorded wash types are offered.
    expect(find.byKey(WashingScreenKeys.typeOption('Exterior')), findsOne);
    expect(find.byKey(WashingScreenKeys.typeOption('Full')), findsOne);
    expect(find.byKey(WashingScreenKeys.typeOption('Steam')), findsNothing);
    for (final String gone in <String>[
      'Wash bay',
      'Odometer',
      'In progress',
      'Waterless',
      'Front',
      'Engine bay',
    ]) {
      expect(find.textContaining(gone), findsNothing, reason: gone);
    }
    expect(find.byType(SwitchListTile), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('saves the type and stamped photo evidence',
      (WidgetTester tester) async {
    final _Repo repo = _Repo();
    final _Camera camera = _Camera();
    await _pump(
      tester,
      const WashingScreen(route: WashingRoute()),
      repo: repo,
      camera: camera,
      gps: InspectionGpsFix(
        latitude: 24.7136123,
        longitude: 46.6753456,
        accuracyMeters: 8.4,
        capturedAt: DateTime.utc(2026, 11, 27, 6),
      ),
    );

    await _enterAsset(tester, 'TM514');
    await _pickType(tester, 'Exterior');
    await _addPhoto(tester, WashingScreenKeys.beforePhotos);
    await _addPhoto(tester, WashingScreenKeys.afterPhotos);
    // Camera only: no gallery choice is ever offered.
    expect(camera.sources, <WashPhotoSource>[
      WashPhotoSource.camera,
      WashPhotoSource.camera,
    ]);
    expect(find.text('Gallery'), findsNothing);
    expect(find.textContaining('24.71361, 46.67535'), findsNWidgets(2));
    await tester.tap(find.byKey(WashingScreenKeys.save));
    await tester.pumpAndSettle();

    final SubmitWashInput input = repo.submitted.single;
    expect(input.assetNo, 'TM514');
    expect(input.washType, 'Exterior');
    // Who and where come from the session and the vehicle record.
    expect(input.site, 'DIRIYAH-G1');
    expect(input.washedBy, 'Ahmed Saleh');
    expect(input.vehicleType, 'TR-MIXER');
    // After photos are taken, so the wash is done when it is logged.
    expect(input.status, kWashLoggedStatus);
    expect(input.bay, isNull);
    expect(input.odometerKm, isNull);
    expect(input.photoLocalPaths, <String>[
      '/no/such/wash_1.jpg',
      '/no/such/wash_2.jpg',
    ]);
    final Map<String, dynamic> details = input.washDetails!;
    expect(details['version'], 1);
    expect(details['chemical_status'], 'not_recorded');
    expect(details['chemicals'], isEmpty);
    expect(details['checklist'], isEmpty);
    expect(details.containsKey('areas'), isFalse);
    expect(details.containsKey('views'), isFalse);
    expect(details['photo_evidence'], <Map<String, Object?>>[
      <String, Object?>{
        'index': 0,
        'stage': 'before',
        'taken_at': '2026-11-27T06:01:00.000Z',
        'lat': 24.713612,
        'lng': 46.675346,
        'accuracy_m': 8,
      },
      <String, Object?>{
        'index': 1,
        'stage': 'after',
        'taken_at': '2026-11-27T06:02:00.000Z',
        'lat': 24.713612,
        'lng': 46.675346,
        'accuracy_m': 8,
      },
    ]);

    expect(find.byKey(WashingScreenKeys.savedSheet), findsOneWidget);
    expect(find.text('Wash saved'), findsOneWidget);
    expect(find.textContaining('You are offline'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a photo with no GPS is kept and says so',
      (WidgetTester tester) async {
    final _Repo repo = _Repo();
    await _pump(tester, const WashingScreen(route: WashingRoute()), repo: repo);
    await _enterAsset(tester, 'TM514');
    await _addPhoto(tester, WashingScreenKeys.beforePhotos);
    expect(find.textContaining('No GPS'), findsOneWidget);
  });

  testWidgets('site is read-only and taken from the vehicle record',
      (WidgetTester tester) async {
    await _pump(
      tester,
      const WashingScreen(route: WashingRoute()),
      repo: _Repo(),
    );
    await _enterAsset(tester, 'TM514');
    expect(find.byKey(WashingScreenKeys.site), findsOneWidget);
    expect(find.textContaining('Site: DIRIYAH-G1'), findsOneWidget);
    // Only the asset field is a text input in step 1.
    expect(
      find.descendant(
        of: find.byKey(WashingScreenKeys.site),
        matching: find.byType(TextField),
      ),
      findsNothing,
    );
  });

  testWidgets('vehicle card shows last wash and overdue from history',
      (WidgetTester tester) async {
    final _Repo repo = _Repo(
      history: <WashRecord>[
        WashRecord.fromRow(<String, dynamic>{
          'id': 'w1',
          'asset_no': 'TM514',
          'wash_date': _daysAgo(10),
          'wash_type': 'Steam',
        }),
        WashRecord.fromRow(<String, dynamic>{
          'id': 'w0',
          'asset_no': 'TM514',
          'wash_date': _daysAgo(30),
          'wash_type': 'Exterior',
        }),
      ],
    );
    await _pump(tester, const WashingScreen(route: WashingRoute()), repo: repo);
    await _enterAsset(tester, 'TM514');

    expect(find.byKey(WashingScreenKeys.vehicleStatus), findsOneWidget);
    expect(find.text('Last wash ${_daysAgo(10)}'), findsOneWidget);
    expect(find.text('10 days ago'), findsOneWidget);
    expect(find.text('3 days overdue'), findsOneWidget);
  });

  testWidgets('a vehicle with no history says so', (WidgetTester tester) async {
    await _pump(
      tester,
      const WashingScreen(route: WashingRoute()),
      repo: _Repo(),
    );
    await _enterAsset(tester, 'TM514');
    expect(find.text('No wash recorded yet'), findsOneWidget);
  });

  testWidgets('history that cannot load is not shown as never washed',
      (WidgetTester tester) async {
    await _pump(
      tester,
      const WashingScreen(route: WashingRoute()),
      repo: _Repo(failHistory: true),
    );
    await _enterAsset(tester, 'TM514');
    expect(find.text('Wash history could not be checked'), findsOneWidget);
    expect(find.text('No wash recorded yet'), findsNothing);
  });

  testWidgets('chemicals can be recorded and are summarised',
      (WidgetTester tester) async {
    await _pump(
      tester,
      const WashingScreen(route: WashingRoute()),
      repo: _Repo(),
      size: const Size(420, 4000),
    );
    expect(find.text('0 of 5 checked'), findsNothing);
    await _tapKey(tester, const ValueKey<String>('washing.chemical.none'));
    expect(find.text('No chemical used'), findsWidgets);
  });

  for (final String lang in <String>['en', 'ar', 'ur']) {
    for (final bool dark in <bool>[false, true]) {
      testWidgets(
          '360dp, text x2, $lang, ${dark ? 'dark' : 'light'}: '
          'no overflow', (WidgetTester tester) async {
        await _pump(
          tester,
          const WashingScreen(route: WashingRoute()),
          repo: _Repo(),
          size: const Size(360, 780),
          locale: lang,
          dark: dark,
          textScale: 2,
        );
        await _enterAsset(tester, 'TM514');
        final Finder scroll = find.byType(Scrollable).first;
        for (int i = 0; i < 30; i++) {
          await tester.drag(scroll, const Offset(0, -500));
          await tester.pump();
        }
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }

  group('history', () {
    final DateTime now = DateTime(2026, 11, 20, 10);
    List<WashRecord> rows() => <WashRecord>[
          WashRecord.fromRow(<String, dynamic>{
            'id': 'a',
            'asset_no': 'TM514',
            'wash_date': '2026-11-19',
            'wash_type': 'Interior',
            'site': 'NHC',
            'entry_name': 'Ahmed Saleh',
            'photos': <String>['p1', 'p2'],
          }),
          WashRecord.fromRow(<String, dynamic>{
            'id': 'b',
            'asset_no': 'TM514',
            'wash_date': '2026-11-05',
            'wash_type': 'Full',
          }),
          WashRecord.fromRow(<String, dynamic>{
            'id': 'c',
            'asset_no': 'MP090',
            'wash_date': '2026-10-01',
            'wash_type': 'Exterior',
          }),
        ];

    testWidgets('stats come from the rows', (WidgetTester tester) async {
      await _pump(
        tester,
        WashHistoryScreen(now: now),
        repo: _Repo(history: rows()),
      );
      expect(find.byKey(WashHistoryKeys.stats), findsOneWidget);
      // 7 days: only the 19th. This month: 19th and 5th. Top asset TM514.
      // One summary strip (layout pass 2026-11-29): each count with its
      // label on one line.
      expect(find.text('1 Last 7 days'), findsOneWidget);
      expect(find.text('2 This month'), findsOneWidget);
      expect(find.text('Most washed this month · 2 washes'), findsOneWidget);
      expect(find.text('3 washes'), findsOneWidget);
      expect(find.text('2 photos'), findsOneWidget);
    });

    testWidgets('type, date and search filters narrow the list',
        (WidgetTester tester) async {
      await _pump(
        tester,
        WashHistoryScreen(now: now),
        repo: _Repo(history: rows()),
      );
      await _tapKey(tester, WashHistoryKeys.typeFilter('Interior'));
      expect(find.text('1 wash'), findsOneWidget);

      await _tapKey(tester, WashHistoryKeys.typeFilter(null));
      await _tapKey(tester, WashHistoryKeys.range('30'));
      expect(find.text('2 washes'), findsOneWidget);

      await _tapKey(tester, WashHistoryKeys.range('all'));
      await tester.enterText(find.byKey(WashHistoryKeys.search), 'mp09');
      await tester.pumpAndSettle();
      expect(find.text('1 wash'), findsOneWidget);
      // Asset codes are isolated left-to-right so they read correctly in
      // Arabic (layout pass 2026-11-29).
      expect(find.text(TpDirection.isolateLtr('MP090')), findsOneWidget);

      await tester.enterText(find.byKey(WashHistoryKeys.search), 'zzz');
      await tester.pumpAndSettle();
      expect(find.text('No washes match these filters'), findsOneWidget);
      await tester.tap(find.text('Clear filters'));
      await tester.pumpAndSettle();
      expect(find.text('3 washes'), findsOneWidget);
    });

    testWidgets('error state offers retry', (WidgetTester tester) async {
      await _pump(
        tester,
        WashHistoryScreen(now: now),
        repo: _Repo(failHistory: true),
      );
      expect(find.text('Try again'), findsOneWidget);
    });

    testWidgets('empty history', (WidgetTester tester) async {
      await _pump(tester, WashHistoryScreen(now: now), repo: _Repo());
      expect(find.byKey(WashHistoryKeys.stats), findsNothing);
    });

    for (final String lang in <String>['en', 'ar', 'ur']) {
      testWidgets('360dp text x2 dark $lang history has no overflow',
          (WidgetTester tester) async {
        await _pump(
          tester,
          WashHistoryScreen(now: now),
          repo: _Repo(history: rows()),
          size: const Size(360, 780),
          locale: lang,
          dark: true,
          textScale: 2,
        );
        expect(tester.takeException(), isNull);
      });
    }
  });
}
