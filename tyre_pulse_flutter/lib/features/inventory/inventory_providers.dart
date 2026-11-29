library;

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show FutureProviderFamily;
import 'package:tyre_pulse/core/database/app_database.dart';
import 'package:tyre_pulse/core/database/app_database_provider.dart';
import 'package:tyre_pulse/core/network/supabase_client_provider.dart';
import 'package:tyre_pulse/core/storage/secure_key_value_store.dart';
import 'package:tyre_pulse/core/storage/storage_providers.dart';
import 'package:tyre_pulse/core/sync/queued_command_repository.dart';
import 'package:tyre_pulse/features/inventory/data/count_draft_store.dart';
import 'package:tyre_pulse/features/inventory/data/count_finisher.dart';
import 'package:tyre_pulse/features/inventory/data/count_photo_capture.dart';
import 'package:tyre_pulse/features/inventory/data/count_submitter.dart';
import 'package:tyre_pulse/features/inventory/data/entry_correction_repository.dart';
import 'package:tyre_pulse/features/inventory/data/inventory_audit_repository.dart';
import 'package:tyre_pulse/features/inventory/data/inventory_transfer_repository.dart';
import 'package:tyre_pulse/features/inventory/data/job_card_issue_repository.dart';
import 'package:tyre_pulse/features/inventory/data/physical_outbox_runner.dart';
import 'package:tyre_pulse/features/inventory/data/stock_correction_outbox.dart';
import 'package:tyre_pulse/features/inventory/data/store_receipt_repository.dart';
import 'package:tyre_pulse/features/inventory/domain/count_models.dart';
import 'package:tyre_pulse/features/inventory/domain/stock_correction.dart';
import 'package:tyre_pulse/features/inventory/domain/store_receipt.dart';
import 'package:tyre_pulse/features/inventory/domain/transfer_models.dart';
import 'package:uuid/uuid.dart';

/// The offline queue for INVENTORY_COUNT_LINE (per feature, like washing).
final Provider<QueuedCommandRepository>
    inventoryQueuedCommandRepositoryProvider =
    Provider<QueuedCommandRepository>((Ref ref) {
  final AppDatabase db = ref.watch(appDatabaseProvider);
  return QueuedCommandRepository(db.queueDao);
});

/// True when a count line (by client_uuid) is already in the offline queue.
final Provider<Future<bool> Function(String)> inventoryLineQueuedProvider =
    Provider<Future<bool> Function(String)>((Ref ref) {
  final AppDatabase db = ref.watch(appDatabaseProvider);
  return (String key) async =>
      await db.queueDao.commandByIdempotencyKey(key) != null;
});

final Provider<InventoryAuditRepository> inventoryAuditRepositoryProvider =
    Provider<InventoryAuditRepository>(
  (Ref ref) => SupabaseInventoryAuditRepository(
    ref.watch(supabaseClientProvider),
  ),
);

final Provider<InventoryTransferRepository>
    inventoryTransferRepositoryProvider = Provider<InventoryTransferRepository>(
  (Ref ref) => SupabaseInventoryTransferRepository(
    ref.watch(supabaseClientProvider),
  ),
);

/// "Correct stock here": requests, decisions and the item's correction list.
final Provider<EntryCorrectionRepository> entryCorrectionRepositoryProvider =
    Provider<EntryCorrectionRepository>(
  (Ref ref) => SupabaseEntryCorrectionRepository(
    ref.watch(supabaseClientProvider),
  ),
);

/// Correction requests saved on this phone until the server confirms them.
final Provider<StockCorrectionOutbox> stockCorrectionOutboxProvider =
    Provider<StockCorrectionOutbox>(
  (Ref ref) => StockCorrectionOutbox(
    ref.watch(secureStoreProvider),
    readBytes: readPhysicalPhotoFile,
    deleteFile: (String p) => CountPhotoCapture.discardUploaded(<String>[p]),
    lock: stockCorrectionOutboxDeviceLock,
  ),
);

/// The correction requests of one item (its correction history).
final itemCorrectionsProvider =
    FutureProvider.autoDispose.family<List<StockCorrectionRequest>, String>(
  (Ref ref, String itemId) =>
      ref.watch(entryCorrectionRepositoryProvider).list(itemId: itemId),
);

/// Open requests the signed-in person may read (the approver's queue).
final openCorrectionsProvider =
    FutureProvider.autoDispose<List<StockCorrectionRequest>>(
  (Ref ref) =>
      ref.watch(entryCorrectionRepositoryProvider).list(status: 'submitted'),
);

/// Issue to / return from a job card (online, ledger RPCs only).
final Provider<JobCardIssueRepository> jobCardIssueRepositoryProvider =
    Provider<JobCardIssueRepository>(
  (Ref ref) => SupabaseJobCardIssueRepository(
    ref.watch(supabaseClientProvider),
  ),
);

/// Goods received on the phone against an open PO line (online, recorded
/// for a second person's approval; never a direct stock write).
final Provider<StoreReceiptRepository> storeReceiptRepositoryProvider =
    Provider<StoreReceiptRepository>(
  (Ref ref) => SupabaseStoreReceiptRepository(
    ref.watch(supabaseClientProvider),
  ),
);

/// Open PO lines, receiving locations and the keeper's own recent receipts.
final storeReceiptBoardProvider = FutureProvider.autoDispose<StoreReceiptBoard>(
  (Ref ref) => ref.watch(storeReceiptRepositoryProvider).board(),
);

/// One request key per purchase-order line draft. It survives leaving and
/// reopening the form and editing it, and is dropped only once the server has
/// confirmed the receipt, so a retry after a lost answer never records twice.
final class StoreReceiptKeys extends Notifier<Map<String, String>> {
  @override
  Map<String, String> build() => <String, String>{};

  /// The key for [poLineId], minting one with [mint] the first time.
  String keyFor(String poLineId, String Function() mint) {
    final String? have = state[poLineId];
    if (have != null) return have;
    final String key = mint();
    state = <String, String>{...state, poLineId: key};
    return key;
  }

  /// The server confirmed (or answered with the stored receipt): the next
  /// delivery on this line is a new request.
  void confirmed(String poLineId) {
    state = <String, String>{...state}..remove(poLineId);
  }
}

final NotifierProvider<StoreReceiptKeys, Map<String, String>>
    storeReceiptKeysProvider =
    NotifierProvider<StoreReceiptKeys, Map<String, String>>(
  StoreReceiptKeys.new,
);

final Provider<CountDraftStore> countDraftStoreProvider =
    Provider<CountDraftStore>(
  (Ref ref) => CountDraftStore(ref.watch(secureStoreProvider)),
);

final Provider<CountPhotoCapture> countPhotoCaptureProvider =
    Provider<CountPhotoCapture>((Ref ref) => CountPhotoCapture());

final Provider<CountSubmitter> countSubmitterProvider =
    Provider<CountSubmitter>(
  (Ref ref) => CountSubmitter(
    repository: ref.watch(inventoryAuditRepositoryProvider),
    drafts: ref.watch(countDraftStoreProvider),
    discardPhotos: CountPhotoCapture.discardUploaded,
  ),
);

/// True when the device reports any network. Overridden in tests.
final Provider<Future<bool> Function()> inventoryOnlineCheckProvider =
    Provider<Future<bool> Function()>(
  (Ref ref) => () async {
    final List<ConnectivityResult> results =
        await Connectivity().checkConnectivity();
    return results.any((ConnectivityResult r) => r != ConnectivityResult.none);
  },
);

final Provider<CountFinisher> countFinisherProvider = Provider<CountFinisher>(
  (Ref ref) => CountFinisher(
    repository: ref.watch(inventoryAuditRepositoryProvider),
    isOnline: ref.watch(inventoryOnlineCheckProvider),
  ),
);

/// Mints client ids for count lines and idempotency keys.
final Provider<String Function()> inventoryIdFactoryProvider =
    Provider<String Function()>((Ref ref) => () => const Uuid().v4());

/// A stable per-install id sent with every count submission so the server
/// (and an investigator) can tell which handset recorded a line. Stored in
/// the encrypted store; minted once.
final FutureProvider<String> inventoryDeviceIdProvider =
    FutureProvider<String>((Ref ref) async {
  final SecureKeyValueStore store = ref.watch(secureStoreProvider);
  const String slot = inventoryDeviceIdSlot;
  final read = await store.read(slot);
  if (read.isOk && (read.value ?? '').isNotEmpty) return read.value!;
  final String id = ref.read(inventoryIdFactoryProvider)();
  if (!read.failed) {
    try {
      await store.write(slot, id);
    } on Object {
      // A device id that could not be saved still identifies this session.
    }
  }
  return id;
});

final FutureProvider<List<InventoryAuditSummary>> myInventoryAuditsProvider =
    FutureProvider<List<InventoryAuditSummary>>(
  (Ref ref) => ref.watch(inventoryAuditRepositoryProvider).myAudits(),
);

final FutureProviderFamily<AuditCounterView, String> auditCounterViewProvider =
    FutureProvider.family<AuditCounterView, String>(
  (Ref ref, String auditId) =>
      ref.watch(inventoryAuditRepositoryProvider).counterView(auditId),
);

final FutureProvider<List<StockTransfer>> stockTransfersProvider =
    FutureProvider<List<StockTransfer>>(
  (Ref ref) => ref.watch(inventoryTransferRepositoryProvider).list(),
);
