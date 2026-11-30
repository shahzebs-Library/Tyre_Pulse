// Independent verification (2026-11-29): drives the real NewHandoverScreen
// step by step to submit. Only the network edge is faked: the remote
// repository (records the exact row `_upsertByClientUuid` would send),
// the photo uploader and the image picker. Writes the captured rows to
// VERIFY_OUT so they can be replayed against the live database.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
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
final String _out =
    Platform.environment['VERIFY_OUT'] ?? Directory.systemTemp.path;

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

class _Scenario {
  const _Scenario(
    this.name,
    this.asset,
    this.type,
    this.vehicleType, {
    this.shift,
    this.toSite,
    this.defect = false,
    this.fit = true,
  });
  final String name;
  final String asset;
  final String type;
  final String vehicleType;
  final String? shift;
  final String? toSite;
  final bool defect;
  final bool fit;
}

void main() {
  late Directory docs;
  late String photoPath;

  setUpAll(() {
    docs = Directory.systemTemp.createTempSync('handover_verify');
    photoPath = '${docs.path}/source.jpg';
    File(photoPath).writeAsBytesSync(List<int>.filled(64, 7));
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (MethodCall call) async => docs.path,
    );
  });

  for (final _Scenario s in const <_Scenario>[
    _Scenario(
      'A',
      'DEMO-TM01',
      'shift_change',
      'TR-MIXER',
      shift: 'night',
      defect: true,
      fit: false,
    ),
    _Scenario(
      'B',
      'DEMO-PL01',
      'site_transfer',
      'PICKUP',
      toSite: 'DEMO PLANT',
    ),
  ]) {
    testWidgets('phone wizard ${s.name}: ${s.type} to submit',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(480, 9000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final _Remote remote = _Remote();
      final _Queue queue = _Queue();
      final _Uploader uploader = _Uploader();
      final List<String> dialogs = <String>[];
      final GoRouter router = GoRouter(
        routes: <RouteBase>[
          GoRoute(
            path: '/',
            builder: (_, __) => NewHandoverScreen(
              route: NewHandoverRoute(assetNo: AssetNo(s.asset)),
            ),
          ),
        ],
        errorBuilder: (_, GoRouterState st) =>
            Scaffold(body: Text('ROUTED ${st.uri}')),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            workspaceContextProvider.overrideWithValue(_workspace),
            handoverRemoteRepositoryProvider.overrideWithValue(remote),
            handoverSubmissionQueueProvider.overrideWithValue(queue),
            handoverPhotoUploaderProvider.overrideWithValue(uploader),
            handoverDraftStoreProvider.overrideWithValue(_Drafts()),
            handoverPhotoCaptureProvider.overrideWithValue(
              HandoverPhotoCapture(picker: _Picker(photoPath)),
            ),
            vehicleFleetRepositoryProvider
                .overrideWithValue(VehicleFleetRepository(_Fleet())),
            vehicleFleetListProvider.overrideWith(
              (Ref ref) async => VehicleFleetListLoaded(
                assets: <VehicleAsset>[
                  VehicleAsset.fromRow(<String, dynamic>{
                    'id': 'v-${s.asset}',
                    'asset_no': s.asset,
                    'vehicle_type': s.vehicleType,
                    'site': 'DEMO YARD',
                    'country': 'KSA',
                    'current_km': s.asset == 'DEMO-TM01' ? 84990 : 121230,
                  }),
                ],
                truncated: false,
              ),
            ),
          ],
          child: MaterialApp.router(
            theme: TpTheme.light,
            locale: const Locale('en'),
            supportedLocales: TpLocalizations.supportedLocales,
            localizationsDelegates: TpLocalizations.delegates,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      Future<void> tapText(Finder scope, String text) async {
        final Finder f = find.descendant(of: scope, matching: find.text(text));
        await tester.ensureVisible(f.first);
        await tester.tap(f.first);
        await tester.pumpAndSettle();
      }

      Future<String?> next() async {
        await tester.tap(find.byKey(const Key('handover.next')));
        await tester.pumpAndSettle();
        final Finder dialog = find.byType(AlertDialog);
        if (dialog.evaluate().isEmpty) return null;
        final String msg = tester
            .widget<Text>(
              find.descendant(of: dialog, matching: find.byType(Text)).at(1),
            )
            .data!;
        dialogs.add(msg);
        await tester.tap(
          find.descendant(of: dialog, matching: find.byType(InkWell)).last,
        );
        await tester.pumpAndSettle();
        return msg;
      }

      // 1. vehicle, type, people, to-site
      await tester.tap(find.byKey(Key('handover.type.${s.type}')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(0), 'Omar Outgoing');
      await tester.enterText(find.byType(TextField).at(1), 'Ali Incoming');
      await tester.pumpAndSettle();
      if (s.shift != null) {
        await next(); // records the "choose shift" refusal
        await tapText(
          find.byKey(const Key('handover.shift')),
          s.shift == 'night' ? 'Night' : 'Day',
        );
      }
      if (s.toSite != null) {
        await next(); // records the "choose to-site" refusal
        await tester.enterText(
          find.descendant(
            of: find.byKey(const Key('handover.toSite')),
            matching: find.byType(TextField),
          ),
          'demo yard',
        );
        await next(); // records "must be different"
        await tester.enterText(
          find.descendant(
            of: find.byKey(const Key('handover.toSite')),
            matching: find.byType(TextField),
          ),
          s.toSite!,
        );
        await tester.pumpAndSettle();
      }
      expect(await next(), isNull, reason: 'vehicle step: $dialogs');
      // 2. previous
      expect(await next(), isNull, reason: 'previous step: $dialogs');
      // 3. meters
      final Finder fields = find.byType(TextField);
      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('handover.odometer')),
          matching: find.byType(TextField),
        ),
        s.asset == 'DEMO-TM01' ? '85120' : '121400',
      );
      await tester.enterText(fields.at(1), '4321.5');
      await tester.enterText(fields.at(2), '62');
      await tester.enterText(fields.at(3), '140');
      await tester.pumpAndSettle();
      await next(); // AdBlue out of range
      await tester.enterText(fields.at(3), '40');
      await tester.pumpAndSettle();
      expect(await next(), isNull, reason: 'meters: $dialogs');
      // 4. checklist
      for (final HandoverCheckItem i in HandoverCheckItem.values) {
        final Finder row = find.byKey(Key('handover.check.${i.key}'));
        if (row.evaluate().isEmpty) continue;
        await tapText(
          row,
          s.defect && i == HandoverCheckItem.tyresWheelNuts ? 'Defect' : 'OK',
        );
      }
      if (s.defect) {
        await next(); // defect needs photo/note
        await tester.runAsync(() async {
          await tester.tap(find.text('Add photo').first);
          await Future<void>.delayed(const Duration(milliseconds: 600));
        });
        await tester.pumpAndSettle();
        await next(); // still needs a note
        await tester.enterText(
          find.byKey(const Key('handover.check.tyres_wheel_nuts.note')),
          'Front left tyre bulge on sidewall',
        );
        await tester.pumpAndSettle();
      }
      expect(await next(), isNull, reason: 'checklist: $dialogs');
      // 5. equipment
      for (final String k in <String>[
        'fire_extinguisher',
        'first_aid_kit',
        'warning_triangle',
        'jack',
        'spare_tyre',
        'wheel_spanner',
        'fuel_card',
        'radio_tablet',
      ]) {
        await tapText(
          find.byKey(Key('handover.equipment.$k')),
          k == 'first_aid_kit' ? 'Missing' : 'Present',
        );
      }
      await next(); // keys count
      for (int n = 0; n < 2; n++) {
        await tester.tap(find.byKey(const Key('handover.equipment.keys.plus')));
        await tester.pumpAndSettle();
      }
      expect(await next(), isNull, reason: 'equipment: $dialogs');
      // 6. documents
      for (final String k in <String>[
        'registration',
        'insurance',
        'operating_card',
        'driver_card',
      ]) {
        final Finder doc = find.byKey(Key('handover.document.$k'));
        final List<Text> labels = tester
            .widgetList<Text>(
              find.descendant(of: doc, matching: find.byType(Text)),
            )
            .toList();
        await tapText(doc, labels[k == 'driver_card' ? 1 : 0].data!);
      }
      expect(await next(), isNull, reason: 'documents: $dialogs');
      // 7. damage
      expect(await next(), isNull, reason: 'damage: $dialogs');
      // 8. outcome
      await tapText(
        find.byKey(const Key('handover.fit')),
        s.fit ? 'Fit to drive' : 'Unfit to drive',
      );
      final Finder segs = find.byWidgetPredicate(
        (Widget w) => w.runtimeType.toString().startsWith('HandoverChoice<'),
      );
      // condition = 2nd choice row, first option; cleanliness = 3rd row, first option
      for (final int idx in <int>[1, 2]) {
        final Finder t = find
            .descendant(of: segs.at(idx), matching: find.byType(Text))
            .first;
        await tester.ensureVisible(t);
        await tester.tap(t);
        await tester.pumpAndSettle();
      }
      if (!s.fit) await next(); // unfit needs a note
      await tester.enterText(
        find.byType(TextField).last,
        s.fit
            ? 'All good.'
            : 'Not fit: tyre bulge, do not drive until replaced.',
      );
      await tester.pumpAndSettle();
      expect(await next(), isNull, reason: 'outcome: $dialogs');
      // 9. signatures (information only on the phone wizard)
      expect(await next(), isNull, reason: 'signatures: $dialogs');
      // 10. review -> submit
      await tester.runAsync(() async {
        await tester.tap(find.byKey(const Key('handover.submit')));
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      for (int i = 0; i < 30; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
      final Finder done = find.byType(AlertDialog);
      final String doneMsg = done.evaluate().isEmpty
          ? '(no dialog)'
          : tester
              .widgetList<Text>(
                find.descendant(of: done, matching: find.byType(Text)),
              )
              .map((Text t) => t.data)
              .join(' | ');

      expect(remote.rows, hasLength(1), reason: dialogs.join('\n'));
      final Map<String, Object?> row = remote.rows.single;
      File('$_out/flutter-handover-${s.name}.json').writeAsStringSync(
        const JsonEncoder.withIndent(' ').convert(<String, Object?>{
          'row': row,
          'validation_dialogs': dialogs,
          'after_submit': doneMsg,
          'uploads': uploader.uploaded.length,
          'queue_ids': queue.enqueuedIds,
        }),
      );
      expect(row['handover_type'], s.type);
      expect(row['approval_status'], 'draft');
      if (s.defect) {
        final List<Object?> defects = row['defects']! as List<Object?>;
        expect(defects, hasLength(1));
        expect(
          (defects.single! as Map<String, Object?>)['photo'],
          startsWith('tp-storage://'),
        );
      }
      expect(row['fit_to_drive'], s.fit);
      if (s.toSite != null) expect(row['to_site'], s.toSite);
      // Same handover queued once under ONE client_uuid.
      expect(
        queue.enqueuedIds.toSet(),
        <String>{row['client_uuid']! as String},
      );
    });
  }
}
