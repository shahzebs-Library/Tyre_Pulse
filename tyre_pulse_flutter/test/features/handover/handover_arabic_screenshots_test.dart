// Arabic render proof: the real NewHandoverScreen, error state, EN light and
// AR dark. Writes PNGs to TP_AR_SHOTS; skipped when that is not set.
// (Fakes copied from verify_wizard_flow_test.dart.) Only the network edge is faked: the remote
// repository (records the exact row `_upsertByClientUuid` would send),
// the photo uploader and the image picker. Writes the captured rows to
// VERIFY_OUT so they can be replayed against the live database.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tyre_pulse/app/localization/tp_localizations.dart';
import 'package:tyre_pulse/app/router/routes.dart';
import 'package:tyre_pulse/app/theme/tp_theme.dart';
import 'package:tyre_pulse/core/permissions/access_resolver.dart';
import 'package:tyre_pulse/core/permissions/roles.dart';
import 'package:tyre_pulse/core/workspace/workspace_context.dart';
import 'package:tyre_pulse/core/workspace/workspace_providers.dart';
import 'package:tyre_pulse/core/workspace/workspace_scope.dart';
import 'package:tyre_pulse/features/assets/data/vehicle_fleet_repository.dart';
import 'package:tyre_pulse/features/assets/domain/vehicle_asset.dart';
import 'package:tyre_pulse/features/assets/presentation/vehicle_fleet_providers.dart';
import 'package:tyre_pulse/features/handover/data/handover_draft_store.dart';
import 'package:tyre_pulse/features/handover/data/handover_photo_capture.dart';
import 'package:tyre_pulse/features/handover/data/handover_photo_uploader.dart';
import 'package:tyre_pulse/features/handover/data/handover_remote_repository.dart';
import 'package:tyre_pulse/features/handover/data/handover_submission_queue.dart';
import 'package:tyre_pulse/features/handover/domain/handover_damage_marker.dart';
import 'package:tyre_pulse/features/handover/domain/handover_draft.dart';
import 'package:tyre_pulse/features/handover/domain/handover_inspection.dart';
import 'package:tyre_pulse/features/handover/domain/handover_payload.dart';
import 'package:tyre_pulse/features/handover/domain/handover_record.dart';
import 'package:tyre_pulse/features/handover/domain/queued_handover.dart';
import 'package:tyre_pulse/features/handover/handover_providers.dart';
import 'package:tyre_pulse/features/handover/presentation/new_handover_screen.dart';

const String _mgr = 'c2f9a806-1d9c-4c3a-9a38-0bd7fefb087e';

const WorkspaceContext _workspace = WorkspaceContext(
  userId: _mgr,
  role: UserRole.known(RoleId.manager),
  effectivePermissions: AccessState(role: UserRole.known(RoleId.manager)),
  countryScope: CountryScope.none,
  siteScope: SiteScope.none,
  activeCountry: 'KSA',
  fullName: 'Demo Manager',
);

final class _Remote implements HandoverRemoteRepository {
  final List<Map<String, Object?>> rows = <Map<String, Object?>>[];
  final List<Map<String, Object?>> attaches = <Map<String, Object?>>[];
  bool offline = false;

  @override
  Future<void> upsertHandover({
    required HandoverPayload payload,
    required String clientUuid,
  }) async {
    // Exactly what SupabaseHandoverRemoteRepository._upsertByClientUuid
    // hands to PostgREST (upsert, on_conflict=client_uuid, ignore dupes).
    rows.add(<String, Object?>{...payload.toRow(), 'client_uuid': clientUuid});
    if (offline) throw const SocketException('offline');
  }

  @override
  Future<void> attachPhotos({
    required String clientUuid,
    required List<String> photos,
    required List<HandoverDamageMarker> damages,
    required List<HandoverCheckEntry> checklist,
  }) async =>
      attaches
          .add(<String, Object?>{'client_uuid': clientUuid, 'photos': photos});

  @override
  Future<List<HandoverDriverOption>> listDrivers({String? country}) async =>
      const <HandoverDriverOption>[];

  @override
  Future<List<String>> listSites({String? country}) async =>
      const <String>['DEMO YARD', 'DEMO PLANT'];

  @override
  Future<HandoverOpenIssuesResult> openIssues(String assetNo) async =>
      const HandoverOpenIssuesResult(HandoverOpenIssuesStatus.loaded);

  @override
  Future<HandoverRecord?> byClientUuid(String clientUuid) async => null;

  @override
  Future<double?> latestEngineHours(String assetNo, {String? country}) async =>
      null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _Drafts implements HandoverDraftStore {
  @override
  Future<void> clear(String userKey) async {}
  @override
  Future<HandoverDraft?> read(String userKey) async => null;
  @override
  Future<void> save(String userKey, HandoverDraft draft) async {}
}

final class _Queue implements HandoverSubmissionQueue {
  final Map<String, QueuedHandover> items = <String, QueuedHandover>{};
  final List<String> enqueuedIds = <String>[];
  @override
  Future<void> enqueue(QueuedHandover item) async {
    enqueuedIds.add(item.id);
    items[item.id] = item;
  }

  @override
  Future<HandoverQueueReadResult> list() async =>
      HandoverQueueReadResult.ok(items.values.toList());
  @override
  Future<QueuedHandover?> byId(String id) async => items[id];
  @override
  Future<void> markSynced(String id, DateTime at) async {}
  @override
  Future<void> markFailed(String id, {required String error}) async {
    final QueuedHandover? c = items[id];
    if (c != null) {
      items[id] = c.copyWith(status: HandoverQueueStatus.failed, error: error);
    }
  }

  @override
  Future<void> remove(String id) async => items.remove(id);
  @override
  Future<int> pendingCount() async => items.length;
}

final class _Uploader implements HandoverPhotoUploader {
  final List<String> uploaded = <String>[];
  @override
  Future<String> upload({
    required String localPath,
    required String handoverId,
    String slot = 'photo',
  }) async {
    uploaded.add(localPath);
    return 'tp-storage://tyre-photos/modules/handover/c2f9a806/${slot}_${uploaded.length}.jpg';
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
      XFile(path, name: 'defect.jpg');
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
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

void main() {
  final String? out = Platform.environment['TP_AR_SHOTS'];
  final bool enabled = out != null && out.isNotEmpty && _textFont() != null;
  late Directory docs;

  setUpAll(() async {
    docs = Directory.systemTemp.createTempSync('handover_ar');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (MethodCall call) async => docs.path,
    );
    if (!enabled) return;
    final String root = Platform.environment['FLUTTER_ROOT'] ?? '';
    await _load('Roboto', _textFont()!);
    await _load(
      'MaterialIcons',
      '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    );
  });

  for (final (String lang, bool dark) in <(String, bool)>[
    ('en', false),
    ('ar', true),
  ]) {
    testWidgets('handover wizard error state $lang',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(780, 1688);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final GlobalKey shot = GlobalKey();
      final GoRouter router = GoRouter(
        routes: <RouteBase>[
          GoRoute(
            path: '/',
            builder: (_, __) => const NewHandoverScreen(
              route: NewHandoverRoute(assetNo: AssetNo('TM514')),
            ),
          ),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            workspaceContextProvider.overrideWithValue(_workspace),
            handoverRemoteRepositoryProvider.overrideWithValue(_Remote()),
            handoverSubmissionQueueProvider.overrideWithValue(_Queue()),
            handoverPhotoUploaderProvider.overrideWithValue(_Uploader()),
            handoverDraftStoreProvider.overrideWithValue(_Drafts()),
            handoverPhotoCaptureProvider.overrideWithValue(
              HandoverPhotoCapture(picker: _Picker('/none')),
            ),
            vehicleFleetRepositoryProvider
                .overrideWithValue(VehicleFleetRepository(_Fleet())),
            vehicleFleetListProvider.overrideWith(
              (Ref ref) async => VehicleFleetListLoaded(
                assets: <VehicleAsset>[
                  VehicleAsset.fromRow(<String, dynamic>{
                    'id': 'v-TM514',
                    'asset_no': 'TM514',
                    'vehicle_type': 'TR-MIXER',
                    'site': 'NHC',
                    'country': 'KSA',
                    'current_km': 84990,
                  }),
                ],
                truncated: false,
              ),
            ),
          ],
          child: MaterialApp.router(
            debugShowCheckedModeBanner: false,
            theme: dark ? TpTheme.dark : TpTheme.light,
            locale: Locale(lang),
            supportedLocales: TpLocalizations.supportedLocales,
            localizationsDelegates: TpLocalizations.delegates,
            routerConfig: router,
            builder: (BuildContext context, Widget? child) =>
                RepaintBoundary(key: shot, child: child),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('handover.type.shift_change')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('handover.next')));
      await tester.pumpAndSettle();
      final Finder dialog = find.byType(AlertDialog);
      expect(dialog, findsOneWidget);
      final String message = tester
          .widgetList<Text>(
            find.descendant(of: dialog, matching: find.byType(Text)),
          )
          .map((Text t) => t.data ?? '')
          .join(' ');
      if (lang == 'ar') {
        // Every line in the dialog is Arabic (no Latin words).
        expect(
          RegExp(r'[A-Za-z]{3,}').hasMatch(message),
          isFalse,
          reason: message,
        );
      }
      if (!enabled) return;
      final RenderRepaintBoundary b =
          shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final ui.Image image = await b.toImage(pixelRatio: 2);
        final ByteData? png =
            await image.toByteData(format: ui.ImageByteFormat.png);
        Directory(out).createSync(recursive: true);
        File('$out/30_flutter-handover-error__$lang-${dark ? 'dark' : 'light'}.png')
            .writeAsBytesSync(png!.buffer.asUint8List());
      });
    });
  }
}
