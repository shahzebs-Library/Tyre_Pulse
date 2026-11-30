/// Orchestrates one handover submission: durably queue it FIRST, then try to
/// deliver it, and only ever delete a local photo once delivery is CONFIRMED.
///
/// # The commit-then-attempt order
///
/// [submitNow] always writes a [QueuedHandover] to [HandoverSubmissionQueue]
/// BEFORE attempting anything over the network - the atomically-written queue
/// file is the durable commit point. Trying online-first and queueing only on
/// catch leaves a window where a process kill between a slow request and its
/// catch block loses the submission with no trace. Mirrors
/// `inspection_sync_engine.dart`.
///
/// # Photos never block the record
///
/// Every attempt uploads what it can; a photo that fails keeps its local path
/// and the ROW is still written with the photos that did upload, so the
/// drivers can sign and the supervisor sees the handover. The entry then stays
/// in the queue (marked [QueuedHandover.recordSyncedAt]) only to finish the
/// photos, which a later attempt attaches to the same row by `client_uuid`.
///
/// # Photos are re-read from the QUEUED ENTRY every attempt
///
/// A handover's photos (general and per-damage-marker) are carried as local
/// paths inside the queued entry's own JSON. Every attempt uploads the still-
/// local ones, swaps each for a durable `tp-storage://` reference, and only
/// deletes the local files once the server row is confirmed. An upload that
/// fails keeps its local path so the next attempt retries exactly that photo.
library;

import 'dart:io';

import 'package:tyre_pulse/core/database/database_constants.dart'
    show uploadConcurrency;
import 'package:tyre_pulse/core/errors/app_error.dart';
import 'package:tyre_pulse/core/network/supabase_error_mapper.dart';
import 'package:tyre_pulse/features/handover/data/handover_photo_uploader.dart';
import 'package:tyre_pulse/features/handover/data/handover_remote_repository.dart';
import 'package:tyre_pulse/features/handover/data/handover_submission_queue.dart';
import 'package:tyre_pulse/features/handover/domain/handover_damage_marker.dart';
import 'package:tyre_pulse/features/handover/domain/handover_inspection.dart';
import 'package:tyre_pulse/features/handover/domain/handover_payload.dart';
import 'package:tyre_pulse/features/handover/domain/queued_handover.dart';

/// What [HandoverSyncEngine.submitNow] actually did. Not a boolean: "delivered
/// now" and "safely queued for later" are both successful outcomes from the
/// field - the work is saved either way - and only
/// [HandoverSubmitOutcome.queuedWithWarning] is something to tell the user
/// about, because it means the server refused the write for a reason retrying
/// unchanged will not fix.
enum HandoverSubmitOutcome {
  /// Reached the server immediately. Local photos have been discarded.
  deliveredNow,

  /// Could not be delivered immediately (most likely offline) but is safely
  /// durable in the on-device queue and will be retried.
  queued,

  /// Delivery was attempted, the device WAS online, and the server gave a
  /// definitive, non-retryable refusal. Still queued - never discard work -
  /// but the user should see why.
  queuedWithWarning,
}

class HandoverSubmitResult {
  const HandoverSubmitResult({
    required this.outcome,
    required this.clientUuid,
    this.warning,
    this.photosWaiting = 0,
  });

  final HandoverSubmitOutcome outcome;
  final String clientUuid;
  final AppError? warning;

  /// Photos still on this device after this attempt. The record itself may
  /// already be on the server ([HandoverSubmitOutcome.deliveredNow]).
  final int photosWaiting;
}

/// Summary of one [HandoverSyncEngine.flushQueue] pass.
class HandoverFlushSummary {
  const HandoverFlushSummary({
    this.attempted = 0,
    this.delivered = 0,
    this.stillPending = 0,
  });

  final int attempted;
  final int delivered;
  final int stillPending;
}

final class HandoverSyncEngine {
  HandoverSyncEngine({
    required HandoverSubmissionQueue queue,
    required HandoverRemoteRepository remote,
    required HandoverPhotoUploader photoUploader,
  })  : _queue = queue,
        _remote = remote,
        _photoUploader = photoUploader;

  final HandoverSubmissionQueue _queue;
  final HandoverRemoteRepository _remote;
  final HandoverPhotoUploader _photoUploader;

  /// Entries being delivered right now. A flush triggered by the network
  /// coming back while a submit is still running must not upload the same
  /// photos twice.
  final Set<String> _inFlight = <String>{};

  /// Queues [payload] and attempts to deliver it once, immediately. Never
  /// throws - every failure resolves to [HandoverSubmitOutcome.queued] or
  /// [HandoverSubmitOutcome.queuedWithWarning], because a submit must never
  /// leave the user with nothing to show for a completed handover.
  Future<HandoverSubmitResult> submitNow({
    required HandoverPayload payload,
    required String clientUuid,
  }) async {
    // A submitted handover enters the supervisor queue (the server default,
    // stated explicitly so a reader of the queue file knows its intent).
    final HandoverPayload submitted = payload.approvalStatus == null
        ? payload.copyWith(approvalStatus: 'pending_supervisor')
        : payload;
    final QueuedHandover item = QueuedHandover(
      id: clientUuid,
      payload: submitted,
      createdAt: DateTime.now().toUtc(),
    );

    // Durable commit point FIRST. A resubmit of the same draft (same
    // client_uuid) keeps what an earlier attempt already achieved.
    final QueuedHandover? existing = await _queue.byId(clientUuid);
    final QueuedHandover toSend = existing ?? item;
    if (existing == null) await _queue.enqueue(item);
    return _guarded(toSend);
  }

  /// Retries every queue entry that has not yet synced. Called right after
  /// [submitNow] queues something (in case connectivity returned), and when the
  /// history screen opens.
  Future<HandoverFlushSummary> flushQueue() async {
    final HandoverQueueReadResult read = await _queue.list();
    if (!read.isReadable) {
      // Refuse rather than guess - an unreadable store is not "nothing queued".
      return const HandoverFlushSummary();
    }
    int attempted = 0;
    int delivered = 0;
    for (final QueuedHandover item in read.items) {
      if (item.status == HandoverQueueStatus.synced) continue;
      attempted++;
      final HandoverSubmitResult result = await _guarded(item);
      if (result.outcome == HandoverSubmitOutcome.deliveredNow) {
        delivered++;
      }
    }
    return HandoverFlushSummary(
      attempted: attempted,
      delivered: delivered,
      stillPending: attempted - delivered,
    );
  }

  Future<HandoverSubmitResult> _guarded(QueuedHandover item) async {
    if (!_inFlight.add(item.id)) {
      return HandoverSubmitResult(
        outcome: item.isRecordSynced
            ? HandoverSubmitOutcome.deliveredNow
            : HandoverSubmitOutcome.queued,
        clientUuid: item.id,
        photosWaiting: item.photosNotOnServer,
      );
    }
    try {
      return await _attemptDelivery(item);
    } finally {
      _inFlight.remove(item.id);
    }
  }

  Future<HandoverSubmitResult> _attemptDelivery(QueuedHandover item) async {
    // Upload what we can. A failed photo keeps its local path; it never stops
    // the record from being written.
    final _ResolvedPhotos resolved = await _uploadOutstandingPhotos(item);
    final HandoverPayload resolvedPayload = item.payload.copyWith(
      photos: resolved.photos,
      damages: resolved.damages,
      checklist: resolved.checklist,
    );
    // Persist the references that did upload, so a later attempt never
    // uploads the same file twice.
    QueuedHandover current = item.copyWith(payload: resolvedPayload);
    if (resolved.uploadedLocalPaths.isNotEmpty) {
      await _queue.enqueue(current);
    }

    try {
      if (!current.isRecordSynced) {
        await _remote.upsertHandover(
          payload: resolvedPayload,
          clientUuid: item.id,
        );
        current = current.copyWith(
          recordSyncedAt: DateTime.now().toUtc(),
          status: HandoverQueueStatus.pending,
          clearError: true,
        );
        await _queue.enqueue(current);
      } else if (resolved.uploadedLocalPaths.isNotEmpty ||
          current.unattachedPhotos > 0) {
        // Note what still needs linking BEFORE the call, so a refusal is
        // retried on the next pass instead of being dropped.
        current = current.copyWith(
          unattachedPhotos:
              current.unattachedPhotos + resolved.uploadedLocalPaths.length,
        );
        await _queue.enqueue(current);
        await _remote.attachPhotos(
          clientUuid: item.id,
          photos: resolvedPayload.photos,
          damages: resolvedPayload.damages,
          checklist: resolvedPayload.checklist,
        );
        current = current.copyWith(
          unattachedPhotos: 0,
          photosRefused: false,
          clearError: true,
        );
        await _queue.enqueue(current);
      }

      // The uploaded files are durably represented on the server row now.
      await _deleteFilesBestEffort(resolved.uploadedLocalPaths);

      final int waiting = current.photosNotOnServer;
      if (waiting == 0) {
        await _queue.markSynced(item.id, DateTime.now().toUtc());
        await _queue.remove(item.id);
      }
      return HandoverSubmitResult(
        outcome: HandoverSubmitOutcome.deliveredNow,
        clientUuid: item.id,
        photosWaiting: waiting,
      );
    } on Object catch (error) {
      final SupabaseFailure failure =
          error is SupabaseFailure ? error : classifySupabaseError(error);
      final AppError appError = failure.error;

      await _queue.markFailed(item.id, error: appError.message);

      final bool isNetworkFailure = appError.kind == AppErrorKind.network;
      // The row is already on the server, so this was the late photos being
      // refused. Keep them and flag the handover so the screen names it.
      if (current.isRecordSynced && !isNetworkFailure) {
        final QueuedHandover? failed = await _queue.byId(item.id);
        if (failed != null) {
          await _queue.enqueue(failed.copyWith(photosRefused: true));
        }
      }
      return HandoverSubmitResult(
        outcome: current.isRecordSynced
            ? HandoverSubmitOutcome.deliveredNow
            : (isNetworkFailure
                ? HandoverSubmitOutcome.queued
                : HandoverSubmitOutcome.queuedWithWarning),
        clientUuid: item.id,
        warning: isNetworkFailure ? null : appError,
        photosWaiting: current.photosNotOnServer,
      );
    }
  }

  /// Uploads every still-local photo - the general ones, each damage
  /// marker's and each walk-around defect's - [uploadConcurrency] at a time
  /// (never an unbounded fan-out: that is a documented out-of-memory crash on
  /// the low-end handsets this fleet uses). A photo whose upload fails keeps
  /// its LOCAL path so the next attempt retries exactly it; it does not fail
  /// the attempt.
  Future<_ResolvedPhotos> _uploadOutstandingPhotos(QueuedHandover item) async {
    final List<String> uploadedLocalPaths = <String>[];

    Future<String?> tryUpload(String localPath, String slot) async {
      try {
        final String ref = await _photoUploader.upload(
          localPath: localPath,
          handoverId: item.id,
          slot: slot,
        );
        uploadedLocalPaths.add(localPath);
        return ref;
      } on Object {
        return null;
      }
    }

    Future<void> inBatches(List<Future<void> Function()> jobs) async {
      for (int i = 0; i < jobs.length; i += uploadConcurrency) {
        final int end = i + uploadConcurrency > jobs.length
            ? jobs.length
            : i + uploadConcurrency;
        await Future.wait(<Future<void>>[
          for (final Future<void> Function() job in jobs.sublist(i, end)) job(),
        ]);
      }
    }

    final List<String> general = List<String>.of(item.payload.photos);
    final List<HandoverDamageMarker> markers =
        List<HandoverDamageMarker>.of(item.payload.damages);
    final List<HandoverCheckEntry> checks =
        List<HandoverCheckEntry>.of(item.payload.checklist);

    await inBatches(<Future<void> Function()>[
      for (int i = 0; i < general.length; i++)
        if (_isLocalPhoto(general[i]))
          () async {
            final String? ref = await tryUpload(general[i], 'photo');
            if (ref != null) general[i] = ref;
          },
      for (int i = 0; i < markers.length; i++)
        if (markers[i].photoLocalPath != null && markers[i].photoUrl == null)
          () async {
            final HandoverDamageMarker m = markers[i];
            final String? ref =
                await tryUpload(m.photoLocalPath!, 'damage_${m.view.key}');
            if (ref != null) {
              markers[i] = m.copyWith(photoUrl: ref, clearPhotoLocalPath: true);
            }
          },
      for (int i = 0; i < checks.length; i++)
        if (checks[i].photoLocalPath != null && checks[i].photoUrl == null)
          () async {
            final HandoverCheckEntry e = checks[i];
            final String? ref =
                await tryUpload(e.photoLocalPath!, 'check_${e.item.key}');
            if (ref != null) {
              checks[i] = e.copyWith(photoUrl: ref, clearPhotoLocalPath: true);
            }
          },
    ]);

    return _ResolvedPhotos(
      photos: general,
      damages: markers,
      checklist: checks,
      uploadedLocalPaths: uploadedLocalPaths,
    );
  }

  /// Best-effort and silent: the server row has already committed by the time
  /// this runs, so a file that cannot be removed is orphaned either way, and
  /// one missing file must not abort the cleanup of the rest.
  Future<void> _deleteFilesBestEffort(List<String> paths) async {
    for (final String path in paths) {
      try {
        final File file = File(path);
        if (file.existsSync()) {
          await file.delete();
        }
      } on Object {
        continue;
      }
    }
  }
}

/// A photo reference is "local" (needs uploading) when it is a filesystem path
/// - i.e. not already a durable `tp-storage://` reference and not a `data:` or
/// `http(s)` URL.
bool _isLocalPhoto(String reference) {
  final String lower = reference.trim().toLowerCase();
  if (lower.isEmpty) return false;
  return !lower.startsWith('tp-storage://') &&
      !lower.startsWith('data:') &&
      !lower.startsWith('http://') &&
      !lower.startsWith('https://');
}

class _ResolvedPhotos {
  const _ResolvedPhotos({
    required this.photos,
    required this.damages,
    required this.checklist,
    required this.uploadedLocalPaths,
  });

  final List<String> photos;
  final List<HandoverDamageMarker> damages;
  final List<HandoverCheckEntry> checklist;
  final List<String> uploadedLocalPaths;
}
