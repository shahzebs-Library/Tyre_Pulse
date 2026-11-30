// "Correct stock here": the request rules, the offline outbox (one client id,
// photos first, kept until the server confirms), the screen a Store Keeper
// fills in, and the approver's card (never the requester's own).
// Fakes throw SupabaseFailure (a value type, as the real gateway does).
// ignore_for_file: only_throw_errors

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/app/localization/tp_localizations.dart';
import 'package:tyre_pulse/core/design_system/design_system.dart';
import 'package:tyre_pulse/core/errors/app_error.dart';
import 'package:tyre_pulse/core/network/supabase_error_mapper.dart';
import 'package:tyre_pulse/core/permissions/access_resolver.dart';
import 'package:tyre_pulse/core/permissions/roles.dart';
import 'package:tyre_pulse/core/storage/secure_key_value_store.dart';
import 'package:tyre_pulse/core/storage/secure_read.dart';
import 'package:tyre_pulse/core/workspace/workspace_context.dart';
import 'package:tyre_pulse/core/workspace/workspace_providers.dart';
import 'package:tyre_pulse/core/workspace/workspace_scope.dart';
import 'package:tyre_pulse/features/inventory/data/entry_correction_repository.dart';
import 'package:tyre_pulse/features/inventory/data/physical_capture_outbox.dart'
    show PhotoBytes, PhotoMissing;
import 'package:tyre_pulse/features/inventory/data/stock_correction_outbox.dart';
import 'package:tyre_pulse/features/inventory/domain/stock_correction.dart';
import 'package:tyre_pulse/features/inventory/inventory_providers.dart';
import 'package:tyre_pulse/features/inventory/presentation/entry_correction_sheet.dart';
import 'package:tyre_pulse/features/inventory/presentation/inventory_copy.dart';
import 'package:tyre_pulse/features/inventory/presentation/stock_correction_review_screen.dart';
import 'package:tyre_pulse/features/stock_count/domain/store_item_card.dart';
import 'package:tyre_pulse/l10n/generated/app_localizations.dart'
    show lookupAppLocalizations;

final class MemStore extends SecureKeyValueStore {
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

SupabaseFailure failure(SupabaseFailureCause cause, [String msg = 'refused']) =>
    SupabaseFailure(
      error: AppError(kind: AppErrorKind.server, message: msg),
      cause: cause,
      rawMessage: msg,
    );

final class FakeRepo implements EntryCorrectionRepository {
  final List<Map<String, Object?>> requests = <Map<String, Object?>>[];
  final List<String> uploads = <String>[];
  final List<Map<String, Object?>> decisions = <Map<String, Object?>>[];
  Object? requestError;
  Object? decideError;
  List<StockCorrectionRequest> rows = const <StockCorrectionRequest>[];

  @override
  Future<EntryCorrectionOutcome> request(Map<String, Object?> payload) async {
    if (requestError != null) throw requestError!;
    final bool replay = requests.any(
      (Map<String, Object?> r) => r['client_uuid'] == payload['client_uuid'],
    );
    requests.add(payload);
    return EntryCorrectionOutcome(
      id: 'req-1',
      status: 'submitted',
      replayed: replay,
    );
  }

  @override
  Future<void> decide({
    required String id,
    required bool approve,
    String? note,
  }) async {
    if (decideError != null) throw decideError!;
    decisions
        .add(<String, Object?>{'id': id, 'approve': approve, 'note': note});
  }

  @override
  Future<void> cancel(String id) async {}

  @override
  Future<List<StockCorrectionRequest>> list({
    String? itemId,
    String? status,
  }) async =>
      rows;

  @override
  Future<void> uploadPhoto(String path, Uint8List bytes) async =>
      uploads.add(path);

  @override
  Future<num?> currentQty(String stockId) async => 10;
}

const StockCorrectionDraft draft = StockCorrectionDraft(
  source: StockCorrectionSource.location,
  stockId: 's1',
  itemId: 'item-1',
  locationId: 'bin-a',
  currentQty: 10,
  proposedQty: 7,
  reason: StockCorrectionReason.miscounted,
);

StockCorrectionOutbox outbox(
  MemStore store, {
  Set<String> missing = const {},
}) =>
    StockCorrectionOutbox(
      store,
      readBytes: (String p) async => missing.contains(p)
          ? const PhotoMissing()
          : PhotoBytes(Uint8List.fromList(<int>[1, 2, 3])),
      deleteFile: (_) async {},
    );

PendingStockCorrection pending({List<String> photos = const <String>['p1']}) =>
    PendingStockCorrection(
      clientUuid: 'cu-1',
      userId: 'user-1',
      draft: draft,
      subject: 'Oil filter · A-01',
      localPhotos: photos,
      createdAt: DateTime(2026, 11, 29),
    );

const WorkspaceContext keeper = WorkspaceContext(
  userId: 'user-1',
  role: UserRole.known(RoleId.storeKeeper),
  effectivePermissions: AccessState(role: UserRole.known(RoleId.storeKeeper)),
  countryScope: CountryScope.none,
  siteScope: SiteScope.none,
  tenantId: 'org-1',
  activeCountry: 'KSA',
);

void main() {
  group('rules', () {
    test('a correction needs a quantity, a photo and a reason note for Other',
        () {
      expect(draft.validate(photoCount: 1), isNull);
      expect(draft.validate(photoCount: 0), 'corr_photoRequired');
      expect(draft.validate(photoCount: 7), 'corr_photoTooMany');
      expect(draft.difference, -3);
      const StockCorrectionDraft same = StockCorrectionDraft(
        source: StockCorrectionSource.location,
        stockId: 's1',
        currentQty: 10,
        proposedQty: 10,
        reason: StockCorrectionReason.miscounted,
      );
      expect(same.validate(photoCount: 1), 'corr_noChange');
      const StockCorrectionDraft other = StockCorrectionDraft(
        source: StockCorrectionSource.location,
        stockId: 's1',
        currentQty: 10,
        proposedQty: 8,
        reason: StockCorrectionReason.other,
        note: 'x',
      );
      expect(other.validate(photoCount: 1), 'corr_reasonRequired');
      const StockCorrectionDraft badMove = StockCorrectionDraft(
        source: StockCorrectionSource.location,
        stockId: 's1',
        locationId: 'bin-a',
        currentQty: 10,
        proposedQty: 8,
        reason: StockCorrectionReason.foundElsewhere,
        moveToLocationId: 'bin-b',
        moveQty: 0,
        moveCurrentQty: 4,
      );
      expect(badMove.validate(photoCount: 1), 'corr_moveQtyInvalid');
    });

    test('a blind count line hides the system quantity and may equal it', () {
      const StockCorrectionDraft blind = StockCorrectionDraft(
        source: StockCorrectionSource.countLine,
        sourceClientUuid: 'line-cu',
        proposedQty: 4,
        reason: StockCorrectionReason.miscounted,
      );
      expect(blind.validate(photoCount: 1), isNull);
      expect(blind.difference, isNull);
      final Map<String, Object?> p = blind.toPayload('cu', <String>['a']);
      expect(p.containsKey('current_qty'), isFalse);
      expect(p['source_kind'], 'count_line');
      expect(p['source_client_uuid'], 'line-cu');
    });

    test('payload carries the exact photo paths and the move', () {
      const StockCorrectionDraft move = StockCorrectionDraft(
        source: StockCorrectionSource.location,
        stockId: 's1',
        locationId: 'bin-a',
        currentQty: 4,
        proposedQty: 2,
        reason: StockCorrectionReason.foundElsewhere,
        moveToLocationId: 'bin-b',
        moveQty: 2,
        moveCurrentQty: 6,
      );
      final Map<String, Object?> p = move.toPayload(
        'cu-9',
        <String>[stockCorrectionPhotoPath('org', 'cu-9', 1)],
      );
      expect(p['photos'], <String>['org/stock_corrections/cu-9/1.jpg']);
      expect(p['move_to_location_id'], 'bin-b');
      expect(p['move_current_qty'], 6);
      expect(
        StockCorrectionDraft.fromJson(move.toJson()).toJson(),
        move.toJson(),
      );
      expect(formatCorrectionDifference(-2), '-2');
      expect(formatCorrectionDifference(3), '+3');
      expect(parseCorrectionQty('2,5'), 2.5);
      expect(parseCorrectionQty(''), isNull);
    });

    test('server refusals map to plain sentences', () {
      expect(
        entryCorrectionFailureKey(
          failure(
            SupabaseFailureCause.unknown,
            'Stock changed since this request, ask for a recount.',
          ),
        ),
        'corr_stale',
      );
      expect(
        entryCorrectionFailureKey(
          failure(
            SupabaseFailureCause.forbidden,
            'You cannot decide your own correction request.',
          ),
        ),
        'corr_ownRequest',
      );
      expect(
        entryCorrectionFailureKey(failure(SupabaseFailureCause.offline)),
        'corr_offline',
      );
      expect(
        entryCorrectionFailureKey(failure(SupabaseFailureCause.schemaMismatch)),
        'corr_notSetUp',
      );
    });

    test('the location chain reads store to bin and survives a loop', () {
      final Map<String, Map<String, Object?>> byId =
          <String, Map<String, Object?>>{
        'bin': <String, Object?>{'code': 'B-07', 'parent_id': 'shelf'},
        'shelf': <String, Object?>{'code': 'S-2', 'parent_id': 'wh'},
        'wh': <String, Object?>{'code': 'WH-1', 'name': 'Main store'},
      };
      final (String? store, List<String> path) = locationChain('bin', byId);
      expect(store, 'Main store');
      expect(path, <String>['WH-1', 'S-2', 'B-07']);
      byId['wh']!['parent_id'] = 'bin';
      expect(locationChain('bin', byId).$2.length, 3);
      expect(locationChain(null, byId).$2, isEmpty);
    });

    test('only an approver who is not the requester may decide', () {
      StockCorrectionRequest r({
        bool mine = false,
        String status = 'submitted',
      }) =>
          StockCorrectionRequest.fromJson(<String, Object?>{
            'id': 'r',
            'status': status,
            'current_qty': 10,
            'proposed_qty': 7,
            'mine': mine,
          });
      expect(r().decidableBy(canApprove: true), isTrue);
      expect(r(mine: true).decidableBy(canApprove: true), isFalse);
      expect(r().decidableBy(canApprove: false), isFalse);
      expect(r(status: 'approved').decidableBy(canApprove: true), isFalse);
    });
  });

  group('outbox', () {
    test('uploads photos, sends once with the same client id, then clears',
        () async {
      final MemStore store = MemStore();
      final StockCorrectionOutbox box = outbox(store);
      final FakeRepo repo = FakeRepo();
      await box.add(pending(photos: <String>['p1', 'p2']));
      await box.add(pending(photos: <String>['p1', 'p2']));
      expect(await box.pending('user-1'), hasLength(1));
      final StockCorrectionFlushResult r =
          await box.flush(userId: 'user-1', orgId: 'org-1', repository: repo);
      expect(r.sent, 1);
      expect(repo.uploads, <String>[
        'org-1/stock_corrections/cu-1/1.jpg',
        'org-1/stock_corrections/cu-1/2.jpg',
      ]);
      expect(repo.requests.single['client_uuid'], 'cu-1');
      expect(repo.requests.single['photos'], hasLength(2));
      expect(await box.pending('user-1'), isEmpty);
      // Another user's slot is never read.
      expect(await box.pending('user-2'), isEmpty);
    });

    test('offline keeps the request; a later flush sends it', () async {
      final MemStore store = MemStore();
      final StockCorrectionOutbox box = outbox(store);
      final FakeRepo repo = FakeRepo()
        ..requestError = failure(SupabaseFailureCause.offline);
      await box.add(pending());
      final StockCorrectionFlushResult r1 =
          await box.flush(userId: 'user-1', orgId: 'org-1', repository: repo);
      expect(r1.stoppedOffline, isTrue);
      expect(r1.remaining, 1);
      repo.requestError = null;
      final StockCorrectionFlushResult r2 =
          await box.flush(userId: 'user-1', orgId: 'org-1', repository: repo);
      expect(r2.sent, 1);
      // The photo uploaded in the first attempt is not uploaded again.
      expect(repo.uploads, hasLength(1));
    });

    test('a refusal is kept with its reason until dismissed', () async {
      final MemStore store = MemStore();
      final StockCorrectionOutbox box = outbox(store);
      final FakeRepo repo = FakeRepo()
        ..requestError = failure(
          SupabaseFailureCause.unknown,
          'A correction request is already open for this location.',
        );
      await box.add(pending());
      final StockCorrectionFlushResult r =
          await box.flush(userId: 'user-1', orgId: 'org-1', repository: repo);
      expect(r.refused, 1);
      final List<PendingStockCorrection> left = await box.pending('user-1');
      expect(left.single.lastError, 'corr_alreadyOpen');
      // A refused one is not retried on its own.
      await box.flush(userId: 'user-1', orgId: 'org-1', repository: repo);
      expect(repo.requests, isEmpty);
      expect(await box.dismissRefused('user-1', 'cu-1'), isTrue);
      expect(await box.pending('user-1'), isEmpty);
    });

    test('a photo file removed from the phone is flagged, never faked',
        () async {
      final MemStore store = MemStore();
      final StockCorrectionOutbox box = outbox(store, missing: <String>{'p1'});
      final FakeRepo repo = FakeRepo();
      await box.add(pending());
      await box.flush(userId: 'user-1', orgId: 'org-1', repository: repo);
      expect(repo.requests, isEmpty);
      expect(
        (await box.pending('user-1')).single.lastError,
        'corr_photoLost',
      );
    });
  });

  group('screens', () {
    setUp(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        const MethodChannel('dev.fluttercommunity.plus/connectivity'),
        (MethodCall call) async => <String>['wifi'],
      );
    });

    List<Override> overrides(
      FakeRepo repo,
      MemStore store, {
      bool online = true,
    }) =>
        <Override>[
          // Typing tests use the system keyboard; the pad has its own tests.
          numberInputModeStoreProvider.overrideWithValue(
            InMemoryNumberInputModeStore(TpNumberInputMode.keyboard),
          ),
          entryCorrectionRepositoryProvider.overrideWithValue(repo),
          stockCorrectionOutboxProvider.overrideWithValue(outbox(store)),
          inventoryOnlineCheckProvider.overrideWithValue(() async => online),
          inventoryIdFactoryProvider.overrideWithValue(() => 'cu-test'),
          workspaceContextProvider.overrideWithValue(keeper),
        ];

    Widget app(List<Override> o, Widget home) => ProviderScope(
          overrides: o,
          child: MaterialApp(
            localizationsDelegates: TpLocalizations.delegates,
            supportedLocales: TpLocalizations.supportedLocales,
            home: home,
          ),
        );

    Future<void> tall(WidgetTester tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(320, 2000);
      addTearDown(tester.view.reset);
    }

    CorrectStockScreen screen() => CorrectStockScreen(
          subject: 'DEMO Oil filter',
          locationLabel: 'DEMO YARD / WH-1 / A-01',
          stockId: 's1',
          itemId: 'item-1',
          locationId: 'bin-a',
          currentQty: 10,
          others: const <CorrectionOtherLocation>[
            CorrectionOtherLocation(
              locationId: 'bin-b',
              label: 'DEMO YARD / B-07',
              quantity: 4,
            ),
          ],
          pickPhoto: (int n) async => 'test:photo$n',
        );

    testWidgets('needs a photo, shows the difference, sends when online',
        (WidgetTester tester) async {
      await tall(tester);
      final FakeRepo repo = FakeRepo();
      final MemStore store = MemStore();
      await tester.pumpWidget(app(overrides(repo, store), screen()));
      await tester.pumpAndSettle();
      expect(find.text('10'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('inventory.corr.qty')), '7');
      await tester.pumpAndSettle();
      expect(find.text('-3'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('inventory.corr.send')));
      await tester.tap(find.byKey(const Key('inventory.corr.send')));
      await tester.pumpAndSettle();
      expect(find.text('Take at least one photo.'), findsOneWidget);
      expect(repo.requests, isEmpty);

      await tester.ensureVisible(
        find.byKey(const Key('inventory.corr.addPhoto')),
      );
      await tester.tap(find.byKey(const Key('inventory.corr.addPhoto')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('inventory.corr.photo.0')), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('inventory.corr.send')));
      await tester.tap(find.byKey(const Key('inventory.corr.send')));
      await tester.pumpAndSettle();
      expect(repo.requests.single['proposed_qty'], 7);
      expect(repo.requests.single['current_qty'], 10);
      expect(repo.requests.single['client_uuid'], 'cu-test');
      expect(
        repo.uploads.single,
        'org-1/stock_corrections/cu-test/1.jpg',
      );
    });

    testWidgets('offline: saved on the phone, nothing sent',
        (WidgetTester tester) async {
      await tall(tester);
      final FakeRepo repo = FakeRepo();
      final MemStore store = MemStore();
      await tester.pumpWidget(
        app(overrides(repo, store, online: false), screen()),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('inventory.corr.qty')), '7');
      await tester.ensureVisible(
        find.byKey(const Key('inventory.corr.addPhoto')),
      );
      await tester.tap(find.byKey(const Key('inventory.corr.addPhoto')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('inventory.corr.send')));
      await tester.tap(find.byKey(const Key('inventory.corr.send')));
      await tester.pumpAndSettle();
      expect(repo.requests, isEmpty);
      expect(
        await outbox(store).pending('user-1'),
        hasLength(1),
      );
    });

    testWidgets('review list: the item search filters the loaded requests',
        (WidgetTester tester) async {
      await tall(tester);
      StockCorrectionRequest request(String id, String code, bool mine) =>
          StockCorrectionRequest.fromJson(<String, Object?>{
            'id': id,
            'status': 'submitted',
            'item_code': code,
            'item_name': 'DEMO item $id',
            'current_qty': 4,
            'proposed_qty': 2,
            'mine': mine,
          });
      final FakeRepo repo = FakeRepo()
        ..rows = <StockCorrectionRequest>[
          request('r1', '003105-O', false),
          request('r2', '412200-A', false),
        ];
      await tester.pumpWidget(
        app(overrides(repo, MemStore()), const StockCorrectionReviewScreen()),
      );
      await tester.pumpAndSettle();
      Finder card(String id) => find.byKey(Key('inventory.corr.card.$id'));
      expect(card('r1'), findsOneWidget);
      expect(card('r2'), findsOneWidget);

      final Finder search =
          find.byKey(const Key('inventory.corrReview.search'));
      // It also matches names, sites and locations: the keyboard comes first.
      expect(tester.widget<TpSearchField>(search).pad, TpSearchPad.mixed);
      Future<void> type(String text) async {
        tester.widget<TpSearchField>(search).controller!.value =
            TextEditingValue(text: text);
        tester.widget<TpSearchField>(search).onChanged!(text);
        await tester.pumpAndSettle();
      }

      await type('0031');
      expect(card('r1'), findsOneWidget);
      expect(card('r2'), findsNothing);

      await type('zzz');
      expect(card('r1'), findsNothing);
      expect(
        find.byKey(const Key('inventory.corrReview.noMatch')),
        findsOneWidget,
      );

      await type('');
      expect(card('r1'), findsOneWidget);
      expect(card('r2'), findsOneWidget);
    });

    testWidgets('approver card: approve, reject needs a note, own is hidden',
        (WidgetTester tester) async {
      await tall(tester);
      final FakeRepo repo = FakeRepo()
        ..rows = <StockCorrectionRequest>[
          StockCorrectionRequest.fromJson(const <String, Object?>{
            'id': 'r1',
            'status': 'submitted',
            'item_name': 'DEMO Oil filter',
            'site': 'DEMO YARD',
            'location_code': 'A-01',
            'current_qty': 10,
            'proposed_qty': 7,
            'reason_code': 'miscounted',
            'requested_by_name': 'Store Keeper A',
            'mine': false,
          }),
          StockCorrectionRequest.fromJson(const <String, Object?>{
            'id': 'r2',
            'status': 'submitted',
            'item_name': 'DEMO Oil filter',
            'current_qty': 4,
            'proposed_qty': 2,
            'mine': true,
          }),
        ];
      await tester.pumpWidget(
        app(overrides(repo, MemStore()), const StockCorrectionReviewScreen()),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('inventory.corr.approve.r1')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('inventory.corr.approve.r2')), findsNothing);

      await tester.tap(find.byKey(const Key('inventory.corr.reject.r1')));
      await tester.pumpAndSettle();
      final FilledButton confirm = tester.widget<FilledButton>(
        find.byKey(const Key('inventory.corr.rejectConfirm')),
      );
      expect(confirm.onPressed, isNull);
      await tester.enterText(
        find.byKey(const Key('inventory.corr.rejectNote')),
        'Wrong bin',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('inventory.corr.rejectConfirm')));
      await tester.pumpAndSettle();
      expect(repo.decisions.single, <String, Object?>{
        'id': 'r1',
        'approve': false,
        'note': 'Wrong bin',
      });

      repo.decideError = failure(
        SupabaseFailureCause.unknown,
        'Stock changed since this request, ask for a recount.',
      );
      await tester.tap(find.byKey(const Key('inventory.corr.approve.r1')));
      await tester.pumpAndSettle();
      expect(
        find.text('Stock changed since this request. Ask for a recount.'),
        findsOneWidget,
      );
    });

    test('every new copy key exists in en, ar and ur', () {
      // Spot check: the screens must never show a raw key.
      final InventoryCopy en = InventoryCopy.parse(
        lookupAppLocalizations(const Locale('en')).inventoryCopyCatalog,
      );
      for (final String k in <String>[
        'corr_action',
        'corr_stale',
        'corr_r_found_elsewhere',
        'corr_s_submitted',
        'corr_lastCounted',
        'retry',
      ]) {
        expect(en(k), isNot(k));
        for (final String l in <String>['ar', 'ur']) {
          final InventoryCopy c = InventoryCopy.parse(
            lookupAppLocalizations(Locale(l)).inventoryCopyCatalog,
          );
          expect(c(k), isNot(k), reason: '$l $k');
        }
      }
    });
  });

  test('a bin from a stock row reads qty_on_hand and the last movement', () {
    final StoreItemBin b = StoreItemBin.fromJson(const <String, Object?>{
      'id': 's1',
      'qty_on_hand': 7,
      'stock_qty': 9,
      'item_id': 'i',
      'location_id': 'l',
      'last_counted_at': '2026-11-01T00:00:00Z',
      'last_receipt_at': '2026-11-10T00:00:00Z',
      'last_issue_at': '2026-11-20T00:00:00Z',
    });
    expect(b.quantity, 7);
    expect(b.lastMoved, DateTime.parse('2026-11-20T00:00:00Z'));
    expect(b.withPath(path: <String>['WH-1', 'B-07']).pathLabel, 'WH-1 / B-07');
  });
}
