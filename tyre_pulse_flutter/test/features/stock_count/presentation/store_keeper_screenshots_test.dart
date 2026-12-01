// Review screenshots of the Store Keeper screens (Stock Count offline,
// Home pending sync, the Store item card, the Add part number sheet) at
// 360x800, English light and Arabic dark. Not a golden: nothing is compared.
// Runs only when asked, because it needs real host fonts:
//
//   TP_STORE_SHOTS=/abs/out/dir flutter test \
//     test/features/stock_count/presentation/store_keeper_screenshots_test.dart
//
// Text font: macOS "Arial Unicode" (Latin + Arabic) or TP_SCREENSHOT_FONT,
// registered as Roboto; Material Icons from the Flutter SDK.
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/app/localization/tp_localizations.dart';
import 'package:tyre_pulse/app/router/routes.dart';
import 'package:tyre_pulse/app/theme/tp_theme.dart';
import 'package:tyre_pulse/core/auth/auth_providers.dart';
import 'package:tyre_pulse/core/database/app_database_provider.dart';
import 'package:tyre_pulse/core/design_system/design_system.dart';
import 'package:tyre_pulse/core/errors/app_error.dart';
import 'package:tyre_pulse/core/network/supabase_error_mapper.dart';
import 'package:tyre_pulse/core/permissions/access_resolver.dart';
import 'package:tyre_pulse/core/permissions/permission_providers.dart';
import 'package:tyre_pulse/core/permissions/roles.dart';
import 'package:tyre_pulse/core/storage/secure_key_value_store.dart';
import 'package:tyre_pulse/core/storage/secure_read.dart';
import 'package:tyre_pulse/core/storage/storage_providers.dart';
import 'package:tyre_pulse/core/workspace/workspace_context.dart';
import 'package:tyre_pulse/core/workspace/workspace_providers.dart';
import 'package:tyre_pulse/core/workspace/workspace_scope.dart';
import 'package:tyre_pulse/features/alerts/alerts_providers.dart';
import 'package:tyre_pulse/features/alerts/domain/tyre_alert.dart';
import 'package:tyre_pulse/features/home/domain/home_work.dart';
import 'package:tyre_pulse/features/home/home_providers.dart';
import 'package:tyre_pulse/features/home/presentation/home_screen.dart';
import 'package:tyre_pulse/features/inspections/domain/inspection_draft_summary.dart';
import 'package:tyre_pulse/features/inventory/data/physical_capture_outbox.dart';
import 'package:tyre_pulse/features/inventory/data/physical_inventory_repository.dart';
import 'package:tyre_pulse/features/inventory/domain/physical_capture.dart';
import 'package:tyre_pulse/features/inventory/inventory_providers.dart';
import 'package:tyre_pulse/features/inventory/physical_inventory_providers.dart';
import 'package:tyre_pulse/features/my_work/data/my_work_loader.dart';
import 'package:tyre_pulse/features/my_work/domain/my_work_item.dart';
import 'package:tyre_pulse/features/my_work/my_work_providers.dart';
import 'package:tyre_pulse/features/notifications/notifications_providers.dart';
import 'package:tyre_pulse/features/stock_count/data/stock_count_recorder.dart';
import 'package:tyre_pulse/features/stock_count/data/stock_history_repository.dart';
import 'package:tyre_pulse/features/stock_count/data/store_item_repository.dart';
import 'package:tyre_pulse/features/stock_count/domain/stock_item.dart';
import 'package:tyre_pulse/features/stock_count/domain/stock_movement.dart';
import 'package:tyre_pulse/features/stock_count/domain/store_item_card.dart';
import 'package:tyre_pulse/features/stock_count/presentation/stock_count_copy.dart';
import 'package:tyre_pulse/features/stock_count/presentation/stock_count_screen.dart';
import 'package:tyre_pulse/features/stock_count/stock_count_providers.dart';
import 'package:tyre_pulse/features/stock_count/store_item_providers.dart';

import '../../../core/database/database_test_support.dart';

const AccessState _keeper =
    AccessState(role: UserRole.known(RoleId.storeKeeper));

const WorkspaceContext _ws = WorkspaceContext(
  userId: 'user-1',
  role: UserRole.known(RoleId.storeKeeper),
  effectivePermissions: _keeper,
  countryScope: CountryScope.none,
  siteScope: SiteScope.none,
  companyId: 'org-1',
  tenantId: 'org-1',
  activeCountry: 'KSA',
  legacySite: 'DEMO YARD',
  fullName: 'Store Keeper',
);

const WorkspaceContext _wsAllCountries = WorkspaceContext(
  userId: 'user-1',
  role: UserRole.known(RoleId.storeKeeper),
  effectivePermissions: _keeper,
  countryScope: CountryScope.none,
  siteScope: SiteScope.none,
  companyId: 'org-1',
  tenantId: 'org-1',
  activeCountry: 'All',
  legacySite: 'DEMO YARD',
  fullName: 'Store Keeper',
);

const StockItem _filter = StockItem(
  id: 'line-a',
  site: 'DEMO YARD',
  description: 'Oil filter element',
  quantity: 6,
  minimum: 2,
  country: 'KSA',
  itemId: 'item-1',
  locationCode: 'A-01',
  itemCode: 'GC-OF-1',
  uom: 'EA',
  condition: 'new',
  ownership: 'owned',
);
const StockItem _valve = StockItem(
  id: 'line-b',
  site: 'DEMO YARD',
  description: 'Tyre valve cap',
  quantity: 1,
  minimum: 5,
  country: 'KSA',
  itemId: 'item-2',
  locationCode: 'B-07',
  itemCode: 'GC-VC-2',
  uom: 'EA',
  condition: 'new',
  ownership: 'owned',
);
const StockItem _tyre = StockItem(
  id: 'line-c',
  site: 'DEMO YARD',
  description: '315/80R22.5 drive tyre',
  quantity: 14,
  minimum: 4,
  country: 'KSA',
  itemId: 'item-3',
  locationCode: 'T-02',
  itemCode: 'GC-TY-3',
  uom: 'EA',
  condition: 'new',
  ownership: 'owned',
);
const List<StockItem> _rows = <StockItem>[_filter, _valve, _tyre];

const String _photoRef =
    'tp-storage://tyre-photos/physical_inventory/org-1/material/p1.jpg';
const String _photoRef2 =
    'tp-storage://tyre-photos/physical_inventory/org-1/material/p2.jpg';

const StoreItemCard _card = StoreItemCard(
  stockId: 'line-a',
  name: 'Oil filter element',
  itemId: 'item-1',
  itemCode: 'GC-OF-1',
  uom: 'EA',
  catalogue: StoreCatalogueEntry(
    id: 'can-1',
    description: 'Oil filter element',
    status: 'active',
    companySku: 'GC-OF-1',
    brand: 'Mann',
    category: 'Filters',
  ),
  bins: <StoreItemBin>[
    StoreItemBin(
      stockId: 'line-a',
      quantity: 6,
      reserved: 1,
      site: 'DEMO YARD',
      locationCode: 'A-01',
      condition: 'new',
    ),
    StoreItemBin(
      stockId: 'line-d',
      quantity: 4,
      site: 'DEMO YARD',
      locationCode: 'B-07',
      condition: 'new',
    ),
  ],
  partNumbers: <StorePartNumber>[
    StorePartNumber(
      id: 'v1',
      status: 'active',
      brand: 'Mann',
      manufacturer: 'Mann+Hummel',
      partNumber: 'W 950/26',
    ),
    StorePartNumber(
      id: 'v2',
      status: 'proposed',
      brand: 'Bosch',
      partNumber: '0 451 103 336',
    ),
  ],
  references: <StoreItemReference>[
    StoreItemReference(type: 'barcode', value: '6291041500213', verified: true),
    StoreItemReference(type: 'oem', value: '60265434'),
  ],
  photos: <String>[_photoRef, _photoRef2],
);

final class _Repo implements StoreItemRepository {
  @override
  Future<StoreItemCard> card(StockItem item) async => _card;
  @override
  Future<List<String>> brands() async =>
      <String>['Bosch', 'Donaldson', 'Fleetguard', 'Mann', 'Sakura'];
  @override
  Future<StoreItemPermissions> permissions() async =>
      const StoreItemPermissions(canPropose: true, canTransfer: true);
  @override
  Future<Map<String, StockItemFace>> faces(List<String> itemIds) async =>
      const <String, StockItemFace>{
        'item-1': StockItemFace(
          photo: _photoRef,
          brand: 'Mann',
          partNumber: 'W 950/26',
          partBrand: 'Mann',
          classification: 'genuine',
        ),
        'item-2': StockItemFace(
          brand: 'Sakura',
          partNumber: 'VC-8R',
          partBrand: 'Sakura',
          classification: 'aftermarket',
        ),
        'item-3': StockItemFace(brand: 'Triangle'),
      };
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

final class _History implements StockHistoryRepository {
  @override
  Future<List<StockMovement>> page(
    StockHistoryQuery query, {
    required int offset,
    required int limit,
  }) async =>
      offset > 0
          ? const <StockMovement>[]
          : <StockMovement>[
              StockMovement(
                id: 'm1',
                type: 'issue',
                change: -2,
                before: 8,
                after: 6,
                reference: 'JC-4521',
                at: DateTime(2026, 11, 26, 14, 10),
                actorName: 'Store Keeper',
              ),
              StockMovement(
                id: 'm2',
                type: 'receipt',
                change: 10,
                before: -2 + 0,
                after: 8,
                reference: 'GRN-118',
                at: DateTime(2026, 11, 20, 9, 30),
                actorName: 'Store Keeper',
              ),
            ];
  @override
  Future<MovementSummary> summary(StockHistoryQuery query) async =>
      summarizeMovements(const <StockMovement>[]);
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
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

/// A drawn "photo" of a cylindrical filter, served by a local HTTP server.
Future<Uint8List> _photo(Color body) async {
  final ui.PictureRecorder rec = ui.PictureRecorder();
  final Canvas c = Canvas(rec);
  const Size s = Size(640, 480);
  c.drawRect(Offset.zero & s, Paint()..color = const Color(0xFFE7E2D6));
  const Rect can = Rect.fromLTWH(230, 90, 180, 300);
  c.drawRRect(
    RRect.fromRectAndRadius(can, const Radius.circular(24)),
    Paint()..color = body,
  );
  c.drawRect(
    const Rect.fromLTWH(230, 200, 180, 70),
    Paint()..color = const Color(0xFFF4F1EA),
  );
  c.drawOval(
    const Rect.fromLTWH(230, 70, 180, 44),
    Paint()..color = const Color(0xFF3A3A3A),
  );
  final ui.Image img =
      await rec.endRecording().toImage(s.width.toInt(), s.height.toInt());
  final ByteData? png = await img.toByteData(format: ui.ImageByteFormat.png);
  return png!.buffer.asUint8List();
}

final class _ShotStore extends SecureKeyValueStore {
  final Map<String, String> values = <String, String>{};

  @override
  int get readFailureCount => 0;

  @override
  Future<SecureRead> read(String key) async {
    final String? v = values[key];
    return v == null ? const SecureRead.absent() : SecureRead.ok(v);
  }

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);
}

final class _ShotInv implements PhysicalInventoryRepository {
  _ShotInv({this.captureError});

  /// Thrown instead of accepting a capture: offline or a server refusal.
  final Exception? captureError;
  final List<Map<String, Object?>> captures = <Map<String, Object?>>[];

  @override
  Future<List<PhysicalSession>> openSessions() async => const <PhysicalSession>[
        PhysicalSession(
          id: 'session-1',
          reference: 'PI-1',
          site: 'DEMO YARD',
          status: 'open',
          country: 'KSA',
        ),
      ];

  @override
  Future<PhysicalSession> startSession({
    required String idempotencyKey,
    required String country,
    required String site,
    String? locationId,
  }) async =>
      throw StateError('a session is already open');

  @override
  Future<Map<String, Object?>> capture(Map<String, Object?> payload) async {
    final Exception? error = captureError;
    if (error != null) throw error;
    captures.add(payload);
    return <String, Object?>{'id': 'srv-${payload['client_uuid']}'};
  }

  @override
  Future<List<InventoryPlace>> stores() async => const <InventoryPlace>[];

  @override
  Future<InventoryPlace?> placeById(String id) async => null;

  @override
  Future<List<MaterialPick>> search(String query) async =>
      const <MaterialPick>[];

  @override
  Future<void> upload(String path, Uint8List bytes) async {}

  @override
  Future<void> attachPhoto(Map<String, Object?> payload) async {}
}

void main() {
  final String? out = Platform.environment['TP_STORE_SHOTS'];
  final bool enabled = out != null && out.isNotEmpty && _textFont() != null;
  HttpServer? server;
  final Map<String, Uint8List> images = <String, Uint8List>{};

  setUpAll(() async {
    if (!enabled) return;
    final TestDefaultBinaryMessenger messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger
      ..setMockMethodCallHandler(
        const MethodChannel('dev.fluttercommunity.plus/connectivity'),
        (MethodCall call) async => <String>['none'],
      )
      ..setMockMethodCallHandler(
        const MethodChannel('dev.fluttercommunity.plus/connectivity_status'),
        (MethodCall call) async => null,
      );
    final String root = Platform.environment['FLUTTER_ROOT'] ?? '';
    await _load('Roboto', _textFont()!);
    await _load(
      'MaterialIcons',
      '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    );
  });

  tearDownAll(() async => server?.close(force: true));

  Future<String> serve(WidgetTester tester) async {
    await tester.runAsync(() async {
      if (server != null) return;
      images['p1'] = await _photo(const Color(0xFF2F6FB0));
      images['p2'] = await _photo(const Color(0xFFC8962A));
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server!.listen((HttpRequest r) {
        final String key = r.uri.pathSegments.last;
        r.response.persistentConnection = false;
        r.response.headers.contentType = ContentType('image', 'png');
        r.response.add(images[key] ?? images['p1']!);
        r.response.close();
      });
    });
    return 'http://127.0.0.1:${server!.port}';
  }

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
        () => Future<void>.delayed(const Duration(milliseconds: 150)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  List<Override> common(
    String base, {
    WorkspaceContext workspace = _ws,
    Exception? captureError,
  }) =>
      <Override>[
        accessStateProvider.overrideWithValue(_keeper),
        workspaceContextProvider.overrideWithValue(workspace),
        activeCountryProvider.overrideWithValue(workspace.activeCountry),
        storeItemRepositoryProvider.overrideWithValue(_Repo()),
        storeItemPermissionsProvider.overrideWith(
          (Ref ref) async =>
              const StoreItemPermissions(canPropose: true, canTransfer: true),
        ),
        stockHistoryRepositoryProvider.overrideWithValue(_History()),
        inventoryDeviceIdProvider.overrideWith((Ref ref) async => 'device-1'),
        stockCountRecorderProvider.overrideWith((Ref ref) {
          final _ShotStore store = _ShotStore();
          int n = 0;
          return StockCountRecorder(
            repository: _ShotInv(captureError: captureError),
            outbox: PhysicalCaptureOutbox(
              store,
              readBytes: (String p) async => const PhotoMissing(),
            ),
            store: store,
            newId: () => 'shot-${n++}',
          );
        }),
        privateStorageImageUrlProvider.overrideWith(
          (Ref ref, String reference) async =>
              '$base/${reference.split('/').last.replaceAll('.jpg', '')}',
        ),
      ];

  final List<(String, Brightness, Locale)> variants =
      <(String, Brightness, Locale)>[
    ('en_light', Brightness.light, const Locale('en')),
    ('ar_dark', Brightness.dark, const Locale('ar')),
  ];

  Widget wrap(
    GlobalKey shot,
    ProviderContainer c,
    Brightness b,
    Locale l,
    Widget home,
  ) =>
      RepaintBoundary(
        key: shot,
        child: UncontrolledProviderScope(
          container: c,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: l,
            theme: b == Brightness.dark ? TpTheme.dark : TpTheme.light,
            localizationsDelegates: TpLocalizations.delegates,
            supportedLocales: TpLocalizations.supportedLocales,
            home: home,
          ),
        ),
      );

  void phone(WidgetTester tester) {
    // Real HTTP for the local photo server (the test binding mocks it).
    HttpOverrides.global = null;
    tester.view
      ..physicalSize = const Size(360, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  for (final (String tag, Brightness b, Locale l) in variants) {
    testWidgets('stock count offline $tag', skip: !enabled,
        (WidgetTester tester) async {
      phone(tester);
      final String base = await serve(tester);
      final ProviderContainer c = ProviderContainer(
        overrides: <Override>[
          ...common(base),
          stockItemsProvider.overrideWith(
            (Ref ref) async => throw const SupabaseFailure(
              error: AppError(
                kind: AppErrorKind.network,
                message: 'No connection.',
              ),
              cause: SupabaseFailureCause.offline,
            ),
          ),
        ],
      );
      addTearDown(c.dispose);
      c.read(lastStockItemsProvider.notifier).remember('KSA', _rows);
      final GlobalKey shot = GlobalKey();
      await tester.pumpWidget(
        wrap(shot, c, b, l, const StockCountScreen(route: StockCountRoute())),
      );
      await settle(tester);
      expect(find.byKey(const Key('stock.banner.offline')), findsOneWidget);
      await save(tester, shot, '01_stock_count_offline_$tag');
      // Long-press "Matches" on the first line: counted, with Undo.
      await tester.longPress(find.byKey(const Key('stock.item.line-a')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await save(tester, shot, '05_long_press_matches_$tag');
      await tester.tap(find.byKey(const Key('stock.quick.undo')));
      await settle(tester);
      tester
          .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
          .clearSnackBars();
      await settle(tester);
      // The same list at 2x text: a line may wrap to two lines, never more.
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 800),
            textScaler: TextScaler.linear(2),
          ),
          child: wrap(
            shot,
            c,
            b,
            l,
            const StockCountScreen(route: StockCountRoute()),
          ),
        ),
      );
      await settle(tester);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -700));
      await settle(tester);
      await save(tester, shot, '01b_stock_count_text2x_$tag');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('home pending sync $tag', skip: !enabled,
        (WidgetTester tester) async {
      phone(tester);
      final db = newMemoryDatabase();
      addTearDown(db.close);
      final DateTime now = DateTime(2026, 11, 27, 9, 30);
      final ProviderContainer c = ProviderContainer(
        overrides: <Override>[
          ...common('http://127.0.0.1:1'),
          accessLoadFailedProvider.overrideWithValue(false),
          retryAccessLoadProvider.overrideWithValue(null),
          appDatabaseProvider.overrideWithValue(db),
          unreadNotificationsCountProvider
              .overrideWithValue(const AsyncData<int>(0)),
          homeHeaderClockProvider.overrideWithValue(() => now),
          // The real Home count: 0 queued commands + 2 counts in the outbox.
          physicalOutboxPendingCountProvider
              .overrideWith((Ref ref) => Stream<int>.value(2)),
          homeLatestInspectionDraftProvider.overrideWith(
            (Ref ref) => Stream<InspectionDraftSummary?>.value(null),
          ),
          tyreAlertsProvider
              .overrideWith((Ref ref) async => const <TyreAlert>[]),
          homePendingInspectionApprovalsProvider.overrideWith(
            (Ref ref) async => const HomePendingApprovals(count: 0),
          ),
          myWorkClockProvider.overrideWithValue(() => now),
          myWorkSnapshotProvider.overrideWith(
            (Ref ref) async =>
                MyWorkSnapshot(items: const <MyWorkItem>[], loadedAt: now),
          ),
          stockItemsProvider.overrideWith((Ref ref) async => _rows),
          homeRecentAssetsProvider
              .overrideWith((Ref ref) async => const <HomeRecentAsset>[]),
        ],
      );
      addTearDown(c.dispose);
      final GlobalKey shot = GlobalKey();
      await tester.pumpWidget(
        wrap(shot, c, b, l, const HomeScreen(route: HomeRoute())),
      );
      await settle(tester);
      expect(await c.read(homePendingSyncCountProvider.future), 2);
      final Finder sync = find.text(
        l.languageCode == 'en' ? 'Pending sync' : '__none__',
      );
      if (sync.evaluate().isNotEmpty) {
        await tester.ensureVisible(sync.first);
        await settle(tester);
      } else {
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
        await settle(tester);
      }
      await save(tester, shot, '02_home_pending_sync_$tag');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('store item $tag', skip: !enabled, (WidgetTester tester) async {
      phone(tester);
      final String base = await serve(tester);
      final ProviderContainer c = ProviderContainer(
        overrides: <Override>[
          ...common(base),
          stockItemsProvider.overrideWith((Ref ref) async => _rows),
        ],
      );
      addTearDown(c.dispose);
      final GlobalKey shot = GlobalKey();
      // Opened from the Stock Count list, so the count actions are on it.
      await tester.pumpWidget(
        wrap(shot, c, b, l, const StockCountScreen(route: StockCountRoute())),
      );
      await settle(tester);
      await tester.tap(find.byKey(const Key('stock.item.line-a')));
      await settle(tester);
      await save(tester, shot, '03a_store_item_top_$tag');
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -560));
      await settle(tester);
      await save(tester, shot, '03b_store_item_parts_$tag');
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -900));
      await settle(tester);
      await save(tester, shot, '03c_store_item_movements_$tag');

      await tester.ensureVisible(
        find.byKey(const Key('storeItem.addPartNumber')),
      );
      await settle(tester);
      await tester.tap(find.byKey(const Key('storeItem.addPartNumber')));
      await settle(tester);
      await save(tester, shot, '04a_add_part_number_$tag');
      await tester.enterText(
        find.byKey(const Key('storeItem.field.brand')),
        'Fle',
      );
      await settle(tester);
      await save(tester, shot, '04b_add_part_number_brand_search_$tag');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('stock brand $tag', skip: !enabled,
        (WidgetTester tester) async {
      phone(tester);
      final String base = await serve(tester);
      // A line with no ERP item has no brand on record: the row says so.
      const StockItem seal = StockItem(
        id: 'line-e',
        site: 'DEMO YARD',
        description: 'Hub seal kit',
        quantity: 3,
        minimum: 1,
        country: 'KSA',
        locationCode: 'C-04',
        itemCode: 'GC-SK-5',
        uom: 'EA',
      );
      final ProviderContainer c = ProviderContainer(
        overrides: <Override>[
          ...common(base),
          stockItemsProvider.overrideWith(
            (Ref ref) async => <StockItem>[..._rows, seal],
          ),
        ],
      );
      addTearDown(c.dispose);
      final GlobalKey shot = GlobalKey();
      await tester.pumpWidget(
        wrap(shot, c, b, l, const StockCountScreen(route: StockCountRoute())),
      );
      await settle(tester);
      await save(tester, shot, '10_stock_list_brand_genuine_$tag');
      // The card: brand on the shelf with Change brand, then the picker.
      await tester.tap(find.byKey(const Key('stock.item.line-c')));
      await settle(tester);
      await save(tester, shot, '11_card_brand_row_$tag');
      await tester.tap(find.byKey(const Key('stock.panel.changeBrand.line-c')));
      await settle(tester);
      await save(tester, shot, '12_brand_picker_$tag');
      // Add new brand: a name not in the list, typed and selected.
      await tester.tap(find.byKey(const Key('stock.brandDialog.addBrand')));
      await settle(tester);
      await tester.enterText(
        find.byKey(const Key('stock.brandDialog.addBrand.field')),
        'Hengst',
      );
      await settle(tester);
      await save(tester, shot, '12b_add_brand_dialog_$tag');
      await tester
          .tap(find.byKey(const Key('stock.brandDialog.addBrand.confirm')));
      await settle(tester);
      await save(tester, shot, '12c_brand_added_$tag');
      await tester.tap(find.byKey(const Key('stock.brandDialog.brand.Mann')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('stock.brandDialog.use')));
      await settle(tester);
      await save(tester, shot, '13_card_brand_stated_$tag');
      // Doesn't match: the count dialog with genuine yes / no / not sure and
      // the brand prefilled.
      await tester
          .ensureVisible(find.byKey(const Key('stock.notMatch.line-c')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('stock.notMatch.line-c')));
      await settle(tester);
      await tester.enterText(find.byKey(const Key('stock.quantity')), '13');
      FocusManager.instance.primaryFocus?.unfocus();
      await settle(tester);
      await save(tester, shot, '14_count_dialog_top_$tag');
      await tester.ensureVisible(
        find.byKey(const Key('stock.dialog.field.brand')),
      );
      await settle(tester);
      await save(tester, shot, '15_count_dialog_brand_$tag');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });

    // The five Add stock messages, as the real dialog and snackbar show them.
    final List<(String, String, WorkspaceContext, Exception?)> addCases =
        <(String, String, WorkspaceContext, Exception?)>[
      ('21_add_stock_no_country', 'addNoCountry', _wsAllCountries, null),
      ('22_add_stock_recorded', 'addRecorded', _ws, null),
      (
        '23_add_stock_saved_on_phone',
        'addSavedOnPhone',
        _ws,
        const SupabaseFailure(
          error: AppError(
            kind: AppErrorKind.network,
            message: 'No connection.',
          ),
          cause: SupabaseFailureCause.offline,
        ),
      ),
      (
        '24_add_stock_refused',
        'addRefused',
        _ws,
        const SupabaseFailure(
          error: AppError(
            kind: AppErrorKind.validation,
            message: 'DEMO server reason.',
          ),
          cause: SupabaseFailureCause.serverRaise,
        ),
      ),
    ];
    for (final (
          String name,
          String key,
          WorkspaceContext workspace,
          Exception? error,
        ) in addCases) {
      testWidgets('add stock $key $tag', skip: !enabled,
          (WidgetTester tester) async {
        phone(tester);
        final String base = await serve(tester);
        final ProviderContainer c = ProviderContainer(
          overrides: <Override>[
            ...common(base, workspace: workspace, captureError: error),
            numberInputModeStoreProvider.overrideWithValue(
              InMemoryNumberInputModeStore(TpNumberInputMode.keyboard),
            ),
            stockItemsProvider.overrideWith((Ref ref) async => _rows),
          ],
        );
        addTearDown(c.dispose);
        final GlobalKey shot = GlobalKey();
        await tester.pumpWidget(
          wrap(shot, c, b, l, const StockCountScreen(route: StockCountRoute())),
        );
        await settle(tester);
        await tester.tap(find.byKey(const Key('stock.more')));
        await settle(tester);
        await tester.tap(find.byKey(const Key('stock.add')));
        await settle(tester);
        final StockCountCopy copy = StockCountCopy.of(
          tester.element(find.byKey(const Key('stock.add.note'))),
        );
        expect(find.text(copy('addNote')), findsOneWidget);
        if (key == 'addRecorded') {
          await save(tester, shot, '20_add_stock_note_$tag');
        }
        await tester.enterText(
          find.byKey(const Key('stock.add.size')),
          '12R22.5',
        );
        await tester.enterText(
          find.byKey(const Key('stock.add.site')),
          'DEMO YARD',
        );
        await tester.enterText(
          find.byKey(const Key('stock.add.quantity')),
          '4',
        );
        FocusManager.instance.primaryFocus?.unfocus();
        await settle(tester);
        await tester.ensureVisible(find.byKey(const Key('stock.add.save')));
        await tester.tap(find.byKey(const Key('stock.add.save')));
        await settle(tester);
        expect(tester.takeException(), isNull);
        expect(find.textContaining(copy(key)), findsOneWidget);
        if (key == 'addNoCountry') {
          await tester.ensureVisible(find.textContaining(copy(key)));
          await settle(tester);
        }
        await save(tester, shot, '${name}_$tag');
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 5));
      });
    }
  }
}
