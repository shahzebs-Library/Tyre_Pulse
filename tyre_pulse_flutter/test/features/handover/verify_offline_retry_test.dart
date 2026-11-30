// Independent verification (2026-11-29): a handover submitted offline keeps
// ONE client_uuid across every retry, including after the app restarts (a new
// engine over the same on-disk queue). Uses the REAL file queue.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/features/handover/data/handover_photo_uploader.dart';
import 'package:tyre_pulse/features/handover/data/handover_remote_repository.dart';
import 'package:tyre_pulse/features/handover/data/handover_submission_queue.dart';
import 'package:tyre_pulse/features/handover/data/handover_sync_engine.dart';
import 'package:tyre_pulse/features/handover/domain/handover_inspection.dart';
import 'package:tyre_pulse/features/handover/domain/handover_payload.dart';

final class _Remote implements HandoverRemoteRepository {
  _Remote(this.failures);
  int failures;
  final List<String> uuids = <String>[];
  final List<Map<String, Object?>> rows = <Map<String, Object?>>[];

  @override
  Future<void> upsertHandover({
    required HandoverPayload payload,
    required String clientUuid,
  }) async {
    uuids.add(clientUuid);
    if (failures > 0) {
      failures--;
      throw const SocketException('Failed host lookup');
    }
    rows.add(<String, Object?>{...payload.toRow(), 'client_uuid': clientUuid});
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _NoPhotos implements HandoverPhotoUploader {
  @override
  Future<String> upload({
    required String localPath,
    required String handoverId,
    String slot = 'photo',
  }) async =>
      throw UnimplementedError();
}

void main() {
  test('offline submit, retries and an app restart keep one client_uuid',
      () async {
    final Directory dir = Directory.systemTemp.createTempSync('ho_queue');
    addTearDown(() => dir.deleteSync(recursive: true));
    const HandoverPayload payload = HandoverPayload(
      assetNo: 'DEMO-TM01',
      handoverType: HandoverType.shiftChange,
      shift: HandoverShift.night,
      toDriver: 'Ali Incoming',
      fromDriver: 'Omar Outgoing',
      conditionRating: HandoverConditionRating.good,
      approvalStatus: 'draft',
      site: 'DEMO YARD',
      fitToDrive: true,
    );
    final _Remote remote = _Remote(2);
    HandoverSyncEngine engine() => HandoverSyncEngine(
          queue: FileHandoverSubmissionQueue(overrideDirectory: dir),
          remote: remote,
          photoUploader: _NoPhotos(),
        );

    final HandoverSubmitResult first = await engine().submitNow(
      payload: payload,
      clientUuid: '0a0a0a0a-1111-4222-8333-444444444444',
    );
    expect(first.outcome, HandoverSubmitOutcome.queued);
    // The driver taps submit again on the same draft: same key.
    final HandoverSubmitResult again = await engine().submitNow(
      payload: payload,
      clientUuid: '0a0a0a0a-1111-4222-8333-444444444444',
    );
    expect(again.outcome, HandoverSubmitOutcome.queued);
    // App restart: a brand-new engine reading the same folder.
    final HandoverFlushSummary flushed = await engine().flushQueue();
    expect(flushed.delivered, 1);
    expect(remote.uuids, <String>[
      '0a0a0a0a-1111-4222-8333-444444444444',
      '0a0a0a0a-1111-4222-8333-444444444444',
      '0a0a0a0a-1111-4222-8333-444444444444',
    ]);
    expect(remote.rows, hasLength(1));
    expect(
      await FileHandoverSubmissionQueue(overrideDirectory: dir).pendingCount(),
      0,
    );
  });
}
