/// Riverpod wiring for the handover feature.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tyre_pulse/core/network/supabase_client_provider.dart';
import 'package:tyre_pulse/core/workspace/workspace_context.dart';
import 'package:tyre_pulse/core/workspace/workspace_providers.dart';
import 'package:tyre_pulse/features/handover/data/handover_draft_store.dart';
import 'package:tyre_pulse/features/handover/data/handover_photo_capture.dart';
import 'package:tyre_pulse/features/handover/data/handover_photo_uploader.dart';
import 'package:tyre_pulse/features/handover/data/handover_remote_repository.dart';
import 'package:tyre_pulse/features/handover/data/handover_submission_queue.dart';
import 'package:tyre_pulse/features/handover/data/handover_sync_engine.dart';
import 'package:tyre_pulse/features/handover/domain/handover_record.dart';
import 'package:tyre_pulse/features/handover/domain/queued_handover.dart';

final Provider<HandoverRemoteRepository> handoverRemoteRepositoryProvider =
    Provider<HandoverRemoteRepository>(
  (ref) => SupabaseHandoverRemoteRepository(ref.watch(supabaseClientProvider)),
);

final Provider<HandoverPhotoUploader> handoverPhotoUploaderProvider =
    Provider<HandoverPhotoUploader>(
  (ref) => SupabaseHandoverPhotoUploader(ref.watch(supabaseClientProvider)),
);

final Provider<HandoverPhotoCapture> handoverPhotoCaptureProvider =
    Provider<HandoverPhotoCapture>((ref) => HandoverPhotoCapture());

final Provider<HandoverDraftStore> handoverDraftStoreProvider =
    Provider<HandoverDraftStore>((ref) => FileHandoverDraftStore());

/// Real by default - `path_provider` resolves the app documents directory the
/// same way on every real device, so no override is needed to use it for real.
final Provider<HandoverSubmissionQueue> handoverSubmissionQueueProvider =
    Provider<HandoverSubmissionQueue>(
  (ref) => FileHandoverSubmissionQueue(),
);

final Provider<HandoverSyncEngine> handoverSyncEngineProvider =
    Provider<HandoverSyncEngine>(
  (ref) => HandoverSyncEngine(
    queue: ref.watch(handoverSubmissionQueueProvider),
    remote: ref.watch(handoverRemoteRepositoryProvider),
    photoUploader: ref.watch(handoverPhotoUploaderProvider),
  ),
);

/// Live count of not-yet-synced queued handovers, for a badge. Refreshed by
/// whoever calls [ref.invalidate] after a queue mutation - the same
/// polling-over-watching choice the inspection queue count makes.
final FutureProvider<int> handoverPendingCountProvider = FutureProvider<int>(
  (ref) => ref.watch(handoverSubmissionQueueProvider).pendingCount(),
);

/// The signed-in person's own submitted handovers.
///
/// Returns an EMPTY list - not an error - when there is no session yet, so the
/// history screen shows "nothing yet" during sign-in rather than a failure.
final FutureProvider<List<HandoverRecord>> myHandoversProvider =
    FutureProvider<List<HandoverRecord>>((ref) async {
  final WorkspaceContext? context = ref.watch(workspaceContextProvider);
  final String userId = context?.userId ?? '';
  if (userId.isEmpty) return const <HandoverRecord>[];
  return ref
      .watch(handoverRemoteRepositoryProvider)
      .myHandovers(createdBy: userId);
});

/// Handovers awaiting a sign-off, for the signer queue.
final FutureProvider<List<HandoverRecord>> pendingHandoversProvider =
    FutureProvider<List<HandoverRecord>>((ref) async {
  final WorkspaceContext? context = ref.watch(workspaceContextProvider);
  if (context == null) return const <HandoverRecord>[];
  return ref
      .watch(handoverRemoteRepositoryProvider)
      .pendingHandovers(country: context.activeCountry);
});

/// What the on-device queue is still holding, split so the screen can say
/// "1 handover waiting to send" apart from "3 photos waiting to upload" (a
/// record whose row is already on the server but whose photos are not).
final class HandoverQueueSummary {
  const HandoverQueueSummary({
    this.recordsWaiting = 0,
    this.photosWaiting = 0,
    this.readable = true,
    this.refused = const <HandoverRefusedPhotos>[],
  });

  final int recordsWaiting;
  final int photosWaiting;

  /// Handovers whose late photos the server refused (one line each).
  final List<HandoverRefusedPhotos> refused;

  /// False when the queue folder could not be read at all.
  final bool readable;

  bool get isEmpty =>
      recordsWaiting == 0 && photosWaiting == 0 && refused.isEmpty;
}

/// One handover whose photos the server refused: its asset and how many.
final class HandoverRefusedPhotos {
  const HandoverRefusedPhotos({required this.assetNo, required this.count});
  final String assetNo;
  final int count;
}

final FutureProvider<HandoverQueueSummary> handoverQueueSummaryProvider =
    FutureProvider<HandoverQueueSummary>((ref) async {
  final HandoverQueueReadResult read =
      await ref.watch(handoverSubmissionQueueProvider).list();
  if (!read.isReadable) {
    return const HandoverQueueSummary(readable: false);
  }
  int records = 0;
  int photos = 0;
  final List<HandoverRefusedPhotos> refused = <HandoverRefusedPhotos>[];
  for (final QueuedHandover q in read.items) {
    if (q.status == HandoverQueueStatus.synced) continue;
    if (!q.isRecordSynced) records++;
    if (q.isRecordSynced && q.photosRefused && q.photosNotOnServer > 0) {
      refused.add(
        HandoverRefusedPhotos(
          assetNo: q.payload.assetNo,
          count: q.photosNotOnServer,
        ),
      );
    } else {
      photos += q.photosNotOnServer;
    }
  }
  return HandoverQueueSummary(
    recordsWaiting: records,
    photosWaiting: photos,
    refused: refused,
  );
});
