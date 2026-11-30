// image_picker's platform file type is all the fake picker needs.
// ignore_for_file: depend_on_referenced_packages
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tyre_pulse/app/localization/tp_localizations.dart';
import 'package:tyre_pulse/core/design_system/design_system.dart';
import 'package:tyre_pulse/core/permissions/access_resolver.dart';
import 'package:tyre_pulse/core/permissions/roles.dart';
import 'package:tyre_pulse/core/workspace/workspace_context.dart';
import 'package:tyre_pulse/core/workspace/workspace_providers.dart';
import 'package:tyre_pulse/core/workspace/workspace_scope.dart';
import 'package:tyre_pulse/features/inventory/data/count_photo_capture.dart';
import 'package:tyre_pulse/features/inventory/data/outbox_lock.dart';
import 'package:tyre_pulse/features/inventory/data/physical_capture_outbox.dart';
import 'package:tyre_pulse/features/inventory/data/physical_inventory_repository.dart';
import 'package:tyre_pulse/features/inventory/domain/physical_capture.dart';
import 'package:tyre_pulse/features/inventory/inventory_providers.dart';
import 'package:tyre_pulse/features/inventory/physical_inventory_providers.dart';
import 'package:tyre_pulse/features/inventory/presentation/physical_inventory_screen.dart';
import 'package:tyre_pulse/features/stock_count/store_item_providers.dart';

import '../../../core/auth/auth_test_support.dart' show FakeSecureStore;

const InventoryPlace _store = InventoryPlace(
  id: 'wh-a',
  site: 'DEMO YARD',
  code: 'DEMO-WH-A',
  locationType: 'warehouse',
  country: 'KSA',
);

final class _Repo implements PhysicalInventoryRepository {
  final Map<String, Completer<List<MaterialPick>>> held =
      <String, Completer<List<MaterialPick>>>{};

  @override
  Future<List<InventoryPlace>> stores() async => const <InventoryPlace>[_store];

  @override
  Future<InventoryPlace?> placeById(String id) async => null;

  @override
  Future<PhysicalSession> startSession({
    required String idempotencyKey,
    required String country,
    required String site,
    String? locationId,
  }) async =>
      PhysicalSession(
        id: 's1',
        reference: 'PI-1',
        site: site,
        status: 'open',
        country: country,
        locationId: locationId,
      );

  @override
  Future<List<PhysicalSession>> openSessions() async =>
      const <PhysicalSession>[];

  @override
  Future<List<MaterialPick>> search(String query) => held[query]!.future;

  @override
  Future<Map<String, Object?>> capture(Map<String, Object?> payload) =>
      throw UnimplementedError();

  @override
  Future<void> upload(String path, Uint8List bytes) =>
      throw UnimplementedError();

  @override
  Future<void> attachPhoto(Map<String, Object?> payload) =>
      throw UnimplementedError();
}

/// Holds the save until the test releases it.
final class _GatedLock implements OutboxLock {
  final Completer<void> gate = Completer<void>();

  @override
  Future<T> run<T>(Future<T> Function() body) async {
    await gate.future;
    return body();
  }
}

final class _Picker implements ImagePicker {
  _Picker(this.path);
  final String path;

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async =>
      XFile(path);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _submit(WidgetTester tester, String query) async {
  final Finder scan = find.byKey(const Key('inventory.scan.field')).first;
  await tester.enterText(scan, query);
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pump();
}

String _qty(WidgetTester tester) => tester
    .widget<TpNumberField>(find.byKey(const Key('pi.qty')))
    .controller!
    .text;

void main() {
  testWidgets('nothing of the next item is taken while a capture saves',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final Directory docs = Directory.systemTemp.createTempSync('pi_save');
    addTearDown(() => docs.deleteSync(recursive: true));
    // A 1x1 PNG stands in for the camera photo.
    final File shot = File('${docs.path}/shot.png')
      ..writeAsBytesSync(const <int>[
        137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72, 68, 82, 0, 0, //
        0, 1, 0, 0, 0, 1, 8, 6, 0, 0, 0, 31, 21, 196, 137, 0, 0, 0, 13, 73,
        68, 65, 84, 120, 156, 99, 96, 0, 0, 0, 2, 0, 1, 229, 39, 222, 252, 0,
        0, 0, 0, 73, 69, 78, 68, 174, 66, 96, 130,
      ]);
    // Answer the camera's folder and "online" without the device plugins.
    tester.binding.defaultBinaryMessenger
      ..setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (MethodCall call) async => docs.path,
      )
      ..setMockMethodCallHandler(
        const MethodChannel('dev.fluttercommunity.plus/connectivity'),
        (MethodCall call) async => <String>['wifi'],
      )
      ..setMockMethodCallHandler(
        const MethodChannel('dev.fluttercommunity.plus/connectivity_status'),
        (MethodCall call) async => null,
      );

    final _Repo repo = _Repo();
    final _GatedLock lock = _GatedLock();
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          // No company id: nothing is sent, the capture stays on the phone.
          workspaceContextProvider.overrideWithValue(
            const WorkspaceContext(
              userId: 'user-1',
              role: UserRole.known(RoleId.storeKeeper),
              effectivePermissions:
                  AccessState(role: UserRole.known(RoleId.storeKeeper)),
              countryScope: CountryScope.none,
              siteScope: SiteScope.none,
            ),
          ),
          physicalInventoryRepositoryProvider.overrideWithValue(repo),
          openPhysicalSessionsProvider
              .overrideWith((Ref ref) async => const <PhysicalSession>[]),
          storeBrandsProvider.overrideWith((Ref ref) async => <String>[]),
          countPhotoCaptureProvider.overrideWithValue(
            CountPhotoCapture(picker: _Picker(shot.path)),
          ),
          physicalCaptureOutboxProvider.overrideWithValue(
            PhysicalCaptureOutbox(
              FakeSecureStore(),
              readBytes: (String path) async => const PhotoMissing(),
              lock: lock,
            ),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: TpLocalizations.delegates,
          supportedLocales: TpLocalizations.supportedLocales,
          home: PhysicalInventoryScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pi.store.wh-a')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pi.start')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('pi.qty')), '2');
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('pi.photo.item')));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pi.save')));
    await tester.pump();
    expect(
      tester.widget<TpButton>(find.byKey(const Key('pi.save'))).isBusy,
      isTrue,
    );

    // While the save is held: no scan, no typing, no taps.
    final Completer<List<MaterialPick>> next = Completer<List<MaterialPick>>();
    repo.held['next'] = next;
    await _submit(tester, 'next');
    await tester.enterText(find.byKey(const Key('pi.remarks')), 'next item');
    await tester.tap(
      find.byKey(const Key('pi.qty.plus')),
      warnIfMissed: false,
    );
    await tester.tap(find.byKey(const Key('pi.leave')), warnIfMissed: false);
    await tester.pump();
    expect(find.byKey(const Key('pi.searching')), findsNothing);
    expect(find.text('next item'), findsNothing);
    expect(_qty(tester), '2');
    expect(find.byKey(const Key('pi.save')), findsOneWidget);

    lock.gate.complete();
    for (int i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Saved. Ready for the next item.'), findsOneWidget);
    expect(_qty(tester), isEmpty);

    // The form takes the next item again.
    await tester.tap(find.byKey(const Key('pi.qty.plus')));
    await tester.pump();
    expect(_qty(tester), '1');
    await _submit(tester, 'next');
    expect(find.byKey(const Key('pi.searching')), findsOneWidget);
    next.complete(const <MaterialPick>[
      MaterialPick(canonicalId: 'c1', label: 'DEMO Next item'),
    ]);
    await tester.pumpAndSettle();
    expect(find.text('DEMO Next item'), findsOneWidget);
  });
}
