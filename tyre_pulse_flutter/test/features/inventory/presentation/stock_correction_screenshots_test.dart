// Writes review screenshots of "Correct stock here" (item across locations,
// the correction screen with a photo, the approver's review) in English
// light and Arabic dark. Not a golden: nothing is compared. Runs only when
// asked, because it needs a host font:
//
//   TP_CORR_SHOTS=/abs/out/dir flutter test \
//     test/features/inventory/presentation/stock_correction_screenshots_test.dart
//
// ignore_for_file: only_throw_errors
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/app/localization/tp_localizations.dart';
import 'package:tyre_pulse/app/theme/tp_theme.dart';
import 'package:tyre_pulse/core/permissions/access_resolver.dart';
import 'package:tyre_pulse/core/permissions/permission_providers.dart';
import 'package:tyre_pulse/core/permissions/roles.dart';
import 'package:tyre_pulse/core/storage/secure_key_value_store.dart';
import 'package:tyre_pulse/core/storage/secure_read.dart';
import 'package:tyre_pulse/core/storage/storage_providers.dart';
import 'package:tyre_pulse/core/workspace/workspace_context.dart';
import 'package:tyre_pulse/core/workspace/workspace_providers.dart';
import 'package:tyre_pulse/core/workspace/workspace_scope.dart';
import 'package:tyre_pulse/features/inventory/data/entry_correction_repository.dart';
import 'package:tyre_pulse/features/inventory/data/physical_capture_outbox.dart'
    show PhotoMissing;
import 'package:tyre_pulse/features/inventory/data/stock_correction_outbox.dart';
import 'package:tyre_pulse/features/inventory/domain/stock_correction.dart';
import 'package:tyre_pulse/features/inventory/inventory_providers.dart';
import 'package:tyre_pulse/features/inventory/presentation/entry_correction_sheet.dart';
import 'package:tyre_pulse/features/inventory/presentation/stock_correction_review_screen.dart';
import 'package:tyre_pulse/features/stock_count/data/stock_history_repository.dart';
import 'package:tyre_pulse/features/stock_count/data/store_item_repository.dart';
import 'package:tyre_pulse/features/stock_count/domain/stock_incoming.dart';
import 'package:tyre_pulse/features/stock_count/domain/stock_item.dart';
import 'package:tyre_pulse/features/stock_count/domain/stock_movement.dart';
import 'package:tyre_pulse/features/stock_count/domain/store_item_card.dart';
import 'package:tyre_pulse/features/stock_count/presentation/store_item_screen.dart';
import 'package:tyre_pulse/features/stock_count/stock_count_providers.dart';
import 'package:tyre_pulse/features/stock_count/store_item_providers.dart';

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

const StockItem _line = StockItem(
  id: 's1',
  site: 'DEMO YARD',
  description: 'DEMO Oil filter',
  quantity: 10,
  country: 'KSA',
  itemId: 'item-1',
  locationCode: 'A-01',
  itemCode: 'DEMO-F-001',
  uom: 'EA',
);

final StoreItemCard _card = StoreItemCard(
  stockId: 's1',
  name: 'DEMO Oil filter',
  itemId: 'item-1',
  itemCode: 'DEMO-F-001',
  uom: 'EA',
  bins: <StoreItemBin>[
    StoreItemBin(
      stockId: 's1',
      quantity: 10,
      reserved: 1,
      site: 'DEMO YARD',
      locationCode: 'A-01',
      condition: 'new',
      itemId: 'item-1',
      locationId: 'bin-a',
      storeName: 'Main store',
      path: const <String>['WH-1', 'R-03', 'A-01'],
      lastCounted: DateTime(2026, 11, 2),
      lastMoved: DateTime(2026, 11, 25),
    ),
    StoreItemBin(
      stockId: 's2',
      quantity: 6,
      site: 'DEMO YARD',
      locationCode: 'B-07',
      condition: 'new',
      itemId: 'item-1',
      locationId: 'bin-b',
      storeName: 'Main store',
      path: const <String>['WH-1', 'R-05', 'B-07'],
      lastMoved: DateTime(2026, 11, 20),
    ),
    StoreItemBin(
      stockId: 's3',
      quantity: 4,
      site: 'DEMO PLANT',
      locationCode: 'P-02',
      condition: 'new',
      itemId: 'item-1',
      locationId: 'bin-c',
      storeName: 'Plant store',
      path: const <String>['WH-2', 'P-02'],
      lastCounted: DateTime(2026, 10, 30),
    ),
  ],
);

final List<StockCorrectionRequest> _requests = <StockCorrectionRequest>[
  StockCorrectionRequest.fromJson(const <String, Object?>{
    'id': 'r1',
    'status': 'submitted',
    'item_name': 'DEMO Oil filter',
    'item_code': 'DEMO-F-001',
    'site': 'DEMO YARD',
    'location_code': 'A-01',
    'location_name': 'Rack 03 bin 01',
    'current_qty': 10,
    'proposed_qty': 7,
    'reason_code': 'miscounted',
    'reason': 'Counted 7 on the shelf',
    'photos': <String>['org-1/stock_corrections/c1/1.jpg'],
    'requested_by_name': 'Store Keeper A',
    'requested_at': '2026-11-29T08:10:00Z',
    'mine': false,
  }),
  StockCorrectionRequest.fromJson(const <String, Object?>{
    'id': 'r2',
    'status': 'submitted',
    'item_name': 'DEMO Oil filter',
    'item_code': 'DEMO-F-001',
    'site': 'DEMO PLANT',
    'location_code': 'P-02',
    'current_qty': 4,
    'proposed_qty': 2,
    'move_qty': 2,
    'move_to_code': 'B-07',
    'move_to_name': 'Rack 05 bin 07',
    'reason_code': 'found_elsewhere',
    'photos': <String>[
      'org-1/stock_corrections/c2/1.jpg',
      'org-1/stock_corrections/c2/2.jpg',
    ],
    'requested_by_name': 'Store Keeper B',
    'requested_at': '2026-11-29T09:40:00Z',
    'mine': false,
  }),
];

final class _Repo implements StoreItemRepository {
  @override
  Future<StoreItemCard> card(StockItem item) async => _card;
  @override
  Future<StoreItemPermissions> permissions() async =>
      const StoreItemPermissions(canPropose: true, canTransfer: true);
  @override
  Future<Map<String, StockItemFace>> faces(List<String> itemIds) async =>
      const <String, StockItemFace>{};
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

final class _History implements StockHistoryRepository {
  @override
  Future<List<StockMovement>> page(
    StockHistoryQuery query, {
    required int offset,
    required int limit,
  }) async =>
      const <StockMovement>[];
  @override
  Future<MovementSummary> summary(StockHistoryQuery query) async =>
      summarizeMovements(const <StockMovement>[]);
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

final class _Corr implements EntryCorrectionRepository {
  @override
  Future<List<StockCorrectionRequest>> list({
    String? itemId,
    String? status,
  }) async =>
      itemId == null
          ? _requests
          : <StockCorrectionRequest>[
              StockCorrectionRequest.fromJson(const <String, Object?>{
                'id': 'r0',
                'status': 'approved',
                'item_name': 'DEMO Oil filter',
                'site': 'DEMO YARD',
                'location_code': 'B-07',
                'current_qty': 5,
                'proposed_qty': 6,
                'reason_code': 'entry_error',
                'requested_by_name': 'Store Keeper',
                'requested_at': '2026-11-21T10:00:00Z',
                'decided_by_name': 'Admin',
                'decided_at': '2026-11-21T12:00:00Z',
                'mine': true,
              }),
            ];
  @override
  Future<num?> currentQty(String stockId) async => 10;
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

final class _Store extends SecureKeyValueStore {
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

Future<Uint8List> _photo(Color body) async {
  final ui.PictureRecorder rec = ui.PictureRecorder();
  final Canvas c = Canvas(rec);
  const Size s = Size(640, 480);
  c.drawRect(Offset.zero & s, Paint()..color = const Color(0xFFE7E2D6));
  for (int i = 0; i < 3; i++) {
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(120.0 + i * 150, 110, 110, 260),
        const Radius.circular(18),
      ),
      Paint()..color = body,
    );
  }
  c.drawRect(
    const Rect.fromLTWH(0, 380, 640, 30),
    Paint()..color = const Color(0xFF8A7A5A),
  );
  final ui.Image img =
      await rec.endRecording().toImage(s.width.toInt(), s.height.toInt());
  final ByteData? png = await img.toByteData(format: ui.ImageByteFormat.png);
  return png!.buffer.asUint8List();
}

void main() {
  final String? out = Platform.environment['TP_CORR_SHOTS'];
  final bool enabled = out != null && out.isNotEmpty && _textFont() != null;
  HttpServer? server;
  final Map<String, Uint8List> images = <String, Uint8List>{};
  String? localPhoto;

  setUpAll(() async {
    if (!enabled) return;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      ..setMockMethodCallHandler(
        const MethodChannel('dev.fluttercommunity.plus/connectivity'),
        (MethodCall call) async => <String>['wifi'],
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
      images['1'] = await _photo(const Color(0xFF2F6FB0));
      images['2'] = await _photo(const Color(0xFFC8962A));
      final File f = File('${Directory.systemTemp.path}/corr_shot_photo.png')
        ..writeAsBytesSync(images['1']!);
      localPhoto = f.path;
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server!.listen((HttpRequest r) {
        final String key = r.uri.pathSegments.last;
        r.response.persistentConnection = false;
        r.response.headers.contentType = ContentType('image', 'png');
        r.response.add(images[key] ?? images['1']!);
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

  List<Override> common(String base) => <Override>[
        accessStateProvider.overrideWithValue(_keeper),
        workspaceContextProvider.overrideWithValue(_ws),
        activeCountryProvider.overrideWithValue('KSA'),
        storeItemRepositoryProvider.overrideWithValue(_Repo()),
        storeItemPermissionsProvider.overrideWith(
          (Ref ref) async => const StoreItemPermissions(
            canPropose: true,
            canTransfer: true,
            canApproveCorrections: true,
          ),
        ),
        stockHistoryRepositoryProvider.overrideWithValue(_History()),
        stockIncomingProvider
            .overrideWith((Ref ref, String id) async => const StockIncoming()),
        entryCorrectionRepositoryProvider.overrideWithValue(_Corr()),
        secureStoreProvider.overrideWithValue(_Store()),
        stockCorrectionOutboxProvider.overrideWithValue(
          StockCorrectionOutbox(
            _Store(),
            readBytes: (String p) async => const PhotoMissing(),
          ),
        ),
        inventoryIdFactoryProvider.overrideWithValue(() => 'shot-id'),
        privateStorageImageUrlProvider.overrideWith(
          (Ref ref, String reference) async =>
              '$base/${reference.split('/').last.replaceAll('.jpg', '')}',
        ),
      ];

  final List<(String, Brightness, Locale)> variants =
      <(String, Brightness, Locale)>[
    ('en-light', Brightness.light, const Locale('en')),
    ('ar-dark', Brightness.dark, const Locale('ar')),
  ];

  Widget wrap(
    GlobalKey shot,
    List<Override> o,
    Brightness b,
    Locale l,
    Widget home,
  ) =>
      RepaintBoundary(
        key: shot,
        child: ProviderScope(
          overrides: o,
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

  void phone(WidgetTester tester, {double height = 800}) {
    HttpOverrides.global = null;
    tester.view
      ..physicalSize = Size(320, height)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  for (final (String tag, Brightness b, Locale l) in variants) {
    testWidgets('item across locations $tag', skip: !enabled,
        (WidgetTester tester) async {
      phone(tester, height: 1500);
      final String base = await serve(tester);
      final GlobalKey shot = GlobalKey();
      await tester.pumpWidget(
        wrap(shot, common(base), b, l, const StoreItemScreen(item: _line)),
      );
      await settle(tester);
      final Finder bins = find.byKey(const Key('storeItem.bins'));
      await tester.scrollUntilVisible(
        bins,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.drag(find.byType(Scrollable).first, const Offset(0, 120));
      await settle(tester);
      await save(tester, shot, 'c1_item_locations__$tag');
    });

    testWidgets('correct stock here $tag', skip: !enabled,
        (WidgetTester tester) async {
      phone(tester, height: 1250);
      final String base = await serve(tester);
      final GlobalKey shot = GlobalKey();
      await tester.pumpWidget(
        wrap(
          shot,
          common(base),
          b,
          l,
          CorrectStockScreen(
            subject: 'DEMO Oil filter',
            locationLabel: 'DEMO YARD / WH-1 / R-03 / A-01',
            stockId: 's1',
            itemId: 'item-1',
            locationId: 'bin-a',
            currentQty: 10,
            others: const <CorrectionOtherLocation>[
              CorrectionOtherLocation(
                locationId: 'bin-b',
                label: 'DEMO YARD / WH-1 / R-05 / B-07',
                quantity: 6,
              ),
            ],
            pickPhoto: (int n) async => localPhoto,
          ),
        ),
      );
      await settle(tester);
      await tester.enterText(find.byKey(const Key('inventory.corr.qty')), '7');
      await tester.tap(
        find.byKey(const Key('inventory.corr.reason.found_elsewhere')),
      );
      await settle(tester);
      await tester.ensureVisible(
        find.byKey(const Key('inventory.corr.addPhoto')),
      );
      await tester.tap(find.byKey(const Key('inventory.corr.addPhoto')));
      await settle(tester);
      await tester
          .ensureVisible(find.byKey(const Key('inventory.corr.moveTo')));
      await tester.tap(find.byKey(const Key('inventory.corr.moveTo')));
      await settle(tester);
      await tester.tap(find.textContaining('B-07').last);
      await settle(tester);
      await tester.enterText(
        find.byKey(const Key('inventory.corr.moveQty')),
        '3',
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await settle(tester);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, 2000));
      await settle(tester);
      await save(tester, shot, 'c1_correct_here__$tag');
    });

    testWidgets('approver review $tag', skip: !enabled,
        (WidgetTester tester) async {
      phone(tester, height: 1100);
      final String base = await serve(tester);
      final GlobalKey shot = GlobalKey();
      await tester.pumpWidget(
        wrap(shot, common(base), b, l, const StockCorrectionReviewScreen()),
      );
      await settle(tester);
      await settle(tester);
      await save(tester, shot, 'c1_approver_review__$tag');
    });
  }
}
