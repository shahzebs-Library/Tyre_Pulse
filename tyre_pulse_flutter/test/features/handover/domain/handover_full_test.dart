import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;
import 'package:tyre_pulse/features/handover/data/handover_photo_uploader.dart';
import 'package:tyre_pulse/features/handover/data/handover_remote_repository.dart';
import 'package:tyre_pulse/features/handover/data/handover_submission_queue.dart';
import 'package:tyre_pulse/features/handover/data/handover_sync_engine.dart';
import 'package:tyre_pulse/features/handover/domain/handover_damage_marker.dart';
import 'package:tyre_pulse/features/handover/domain/handover_draft.dart';
import 'package:tyre_pulse/features/handover/domain/handover_inspection.dart';
import 'package:tyre_pulse/features/handover/domain/handover_payload.dart';
import 'package:tyre_pulse/features/handover/domain/queued_handover.dart';

HandoverPayload _payload({
  HandoverType type = HandoverType.shiftChange,
  HandoverShift? shift = HandoverShift.night,
  bool? fit = true,
  String? toSite,
  List<HandoverCheckEntry> checklist = const <HandoverCheckEntry>[],
  String? previous,
  bool reviewed = false,
  List<String> photos = const <String>[],
}) =>
    HandoverPayload(
      assetNo: 'TM514',
      handoverType: type,
      fromDriver: 'Day driver',
      toDriver: 'Night driver',
      conditionRating: HandoverConditionRating.good,
      shift: shift,
      fitToDrive: fit,
      toSite: toSite,
      checklist: checklist,
      previousHandoverId: previous,
      openIssuesReviewed: reviewed,
      photos: photos,
      approvalStatus: 'draft',
      adbluePct: 55,
      handoverAt: DateTime.utc(2026, 11, 28, 18),
      createdBy: 'user-1',
      equipment: <HandoverEquipmentEntry>[
        const HandoverEquipmentEntry(
          item: HandoverEquipmentItem.fireExtinguisher,
          present: true,
          expiry: '2027-03-01',
        ),
        const HandoverEquipmentEntry(
          item: HandoverEquipmentItem.keys,
          present: true,
          count: 2,
        ),
        for (final HandoverEquipmentItem i in HandoverEquipmentItem.values)
          if (!i.isCounted && !i.hasExpiry)
            HandoverEquipmentEntry(item: i, present: true),
      ],
      documents: <HandoverDocumentEntry>[
        for (final HandoverDocumentItem i in HandoverDocumentItem.values)
          HandoverDocumentEntry(item: i, carried: true),
      ],
    );

void main() {
  group('handover types', () {
    test('keys match the server CHECK and fold to the legacy values', () {
      expect(
        HandoverType.values.map((HandoverType t) => t.key),
        <String>[
          'checkout',
          'checkin',
          'shift_change',
          'reassignment',
          'to_workshop',
          'from_workshop',
          'site_transfer',
          'yard_in',
          'yard_out',
        ],
      );
      expect(HandoverType.offered, hasLength(7));
      expect(HandoverType.offered.any((HandoverType t) => t.isLegacy), false);
      expect(HandoverType.yardIn.legacyKey, 'checkin');
      expect(HandoverType.shiftChange.legacyKey, 'checkout');
      expect(HandoverType.fromKey('SITE_TRANSFER'), HandoverType.siteTransfer);
    });
  });

  group('walk-around checklist by vehicle class', () {
    test('class comes from the fleet vehicle type', () {
      expect(handoverVehicleClassFor('TR-MIXER'), HandoverVehicleClass.mixer);
      expect(handoverVehicleClassFor('PUMPS'), HandoverVehicleClass.pump);
      expect(handoverVehicleClassFor('Boom pump'), HandoverVehicleClass.pump);
      expect(handoverVehicleClassFor('SPIDER'), HandoverVehicleClass.pump);
      expect(handoverVehicleClassFor('Line pump'), HandoverVehicleClass.pump);
      expect(handoverVehicleClassFor('PICKUP'), HandoverVehicleClass.general);
      expect(handoverVehicleClassFor(null), HandoverVehicleClass.general);
      // The asset prefix decides when the type says nothing.
      expect(handoverVehicleClassFor('', 'TM514'), HandoverVehicleClass.mixer);
      expect(handoverVehicleClassFor(null, 'MP-12'), HandoverVehicleClass.pump);
      expect(
        handoverVehicleClassFor(null, 'TMX1'),
        HandoverVehicleClass.general,
      );
    });

    test('common items first, then the class-only items', () {
      final List<HandoverCheckItem> common =
          handoverChecklistFor(HandoverVehicleClass.general);
      final List<HandoverCheckItem> mixer =
          handoverChecklistFor(HandoverVehicleClass.mixer);
      final List<HandoverCheckItem> pump =
          handoverChecklistFor(HandoverVehicleClass.pump);
      expect(common, hasLength(10));
      expect(common.first, HandoverCheckItem.tyresWheelNuts);
      expect(mixer.sublist(0, 10), common);
      expect(mixer.sublist(10), <HandoverCheckItem>[
        HandoverCheckItem.drum,
        HandoverCheckItem.chutePins,
        HandoverCheckItem.travelLatch,
        HandoverCheckItem.waterTankPump,
        HandoverCheckItem.hydraulicsPto,
      ]);
      expect(pump.sublist(10), <HandoverCheckItem>[
        HandoverCheckItem.boom,
        HandoverCheckItem.outriggers,
        HandoverCheckItem.hosesClamps,
        HandoverCheckItem.remote,
      ]);
      expect(common, isNot(contains(HandoverCheckItem.drum)));
    });
  });

  group('payload toRow', () {
    test('carries every full-handover column the server expects', () {
      final Map<String, Object?> row = _payload(
        type: HandoverType.siteTransfer,
        toSite: ' jeddah ',
        previous: 'prev-1',
        reviewed: true,
        checklist: const <HandoverCheckEntry>[
          HandoverCheckEntry(
            item: HandoverCheckItem.lights,
            result: HandoverCheckResult.defect,
            note: ' left indicator out ',
            photoUrl: 'tp-storage://handover/a.jpg',
          ),
          HandoverCheckEntry(
            item: HandoverCheckItem.horn,
            result: HandoverCheckResult.ok,
            photoLocalPath: '/local/never.jpg',
          ),
        ],
        photos: <String>['tp-storage://handover/p.jpg', '/local/x.jpg'],
      ).toRow();
      for (final String key in HandoverPayload.fullHandoverKeys) {
        expect(row.containsKey(key), isTrue, reason: key);
      }
      expect(row['handover_type'], 'site_transfer');
      expect(row['shift'], 'night');
      expect(row['adblue_pct'], 55);
      expect(row['to_site'], 'JEDDAH');
      expect(row['fit_to_drive'], isTrue);
      expect(row['open_issues_reviewed'], isTrue);
      expect(row['previous_handover_id'], 'prev-1');
      // The web shape (src/lib/handoverChecklist.js).
      expect(row['checklist'], <Map<String, Object?>>[
        <String, Object?>{
          'key': 'lights_indicators',
          'item': 'Lights and indicators',
          'result': 'defect',
          'note': 'left indicator out',
          'photo': 'tp-storage://handover/a.jpg',
        },
        <String, Object?>{
          'key': 'horn',
          'item': 'Horn',
          'result': 'ok',
          'note': null,
          'photo': null,
        },
      ]);
      expect(row['defects'], <Map<String, Object?>>[
        <String, Object?>{
          'key': 'lights_indicators',
          'item': 'Lights and indicators',
          'note': 'left indicator out',
          'photo': 'tp-storage://handover/a.jpg',
          'source': 'checklist',
        },
      ]);
      expect(
          (row['equipment']! as List<Object?>).take(2), <Map<String, Object?>>[
        <String, Object?>{
          'key': 'fire_extinguisher',
          'item': 'Fire extinguisher',
          'present': true,
          'count': null,
          'expiry': '2027-03-01',
        },
        <String, Object?>{
          'key': 'keys',
          'item': 'Keys',
          'present': true,
          'count': 2,
          'expiry': null,
        },
      ]);
      expect((row['documents']! as List<Object?>).first, <String, Object?>{
        'key': 'registration',
        'item': 'Registration (Istimara)',
        'present': true,
      });
      // A local path never reaches the server row.
      expect(row['photos'], <String>['tp-storage://handover/p.jpg']);
      expect(row.containsKey('receiver_decision'), isFalse);
    });

    test('legacy row strips the new columns and keeps the facts in notes', () {
      final Map<String, Object?> legacy = HandoverPayload.legacyRow(
        _payload(
          fit: false,
          checklist: const <HandoverCheckEntry>[
            HandoverCheckEntry(
              item: HandoverCheckItem.brakesAir,
              result: HandoverCheckResult.defect,
              note: 'air leak',
            ),
          ],
        ).toRow(),
      );
      for (final String key in HandoverPayload.fullHandoverKeys) {
        expect(legacy.containsKey(key), isFalse, reason: key);
      }
      expect(legacy['handover_type'], 'checkout');
      final String notes = '${legacy['notes']}';
      expect(notes, contains('Handover type: Shift change'));
      expect(notes, contains('Shift: Night'));
      expect(notes, contains('AdBlue: 55%'));
      expect(notes, contains('Fit to drive: NO'));
      expect(notes, contains('Checklist: 0 OK, 1 defect, 0 not applicable'));
      expect(notes, contains('Defect: Brakes and air leaks (air leak)'));
      expect(notes, contains('Keys handed over: 2'));
      // Workshop drop-off and yard-in are check-ins on the old server.
      expect(
        HandoverPayload.legacyRow(
          _payload(type: HandoverType.toWorkshop).toRow(),
        )['handover_type'],
        'checkin',
      );
    });
  });

  group('validation', () {
    test('a complete shift change is ready', () {
      expect(validateHandoverForSubmit(_payload()), isEmpty);
    });

    test('unfit needs a note', () {
      expect(
        validateHandoverForSubmit(_payload(fit: false)),
        contains(HandoverSubmitIssue.unfitNeedsNote),
      );
    });

    test('lower odometer is refused, a 2000 km jump only warns', () {
      expect(
        validateHandoverMeters(
          odometerText: '11999',
          hourMeterText: '',
          fuelText: '',
          adblueText: '',
          previousOdometer: 12000,
        ),
        <HandoverMeterIssue>[HandoverMeterIssue.odometerLower],
      );
      expect(
        validateHandoverMeters(
          odometerText: '14500',
          hourMeterText: '100',
          fuelText: '50',
          adblueText: '101',
          previousOdometer: 12000,
          previousHourMeter: 120,
        ),
        <HandoverMeterIssue>[
          HandoverMeterIssue.hourMeterLower,
          HandoverMeterIssue.adblueOutOfRange,
        ],
      );
      expect(handoverOdometerJumped(current: 14001, previous: 12000), isTrue);
      expect(handoverOdometerJumped(current: 14000, previous: 12000), isFalse);
    });

    test('every equipment item and document must be answered', () {
      expect(
        validateHandoverInventory(
          equipment: const <HandoverEquipmentEntry>[
            HandoverEquipmentEntry(
              item: HandoverEquipmentItem.keys,
              present: true,
            ),
          ],
          documents: const <HandoverDocumentEntry>[],
        ),
        <HandoverInventoryIssue>[
          HandoverInventoryIssue.equipmentUnanswered,
          HandoverInventoryIssue.keysCount,
          HandoverInventoryIssue.documentsUnanswered,
        ],
      );
    });

    test('shift change needs a shift', () {
      expect(
        validateHandoverForSubmit(_payload(shift: null)),
        contains(HandoverSubmitIssue.missingShift),
      );
    });

    test('site transfer needs the destination site', () {
      expect(
        validateHandoverForSubmit(
          _payload(type: HandoverType.siteTransfer, toSite: '  '),
        ),
        contains(HandoverSubmitIssue.missingToSite),
      );
      expect(
        validateHandoverForSubmit(
          _payload(type: HandoverType.siteTransfer, toSite: 'RIYADH'),
        ),
        isNot(contains(HandoverSubmitIssue.missingToSite)),
      );
      expect(
        validateHandoverForSubmit(
          const HandoverPayload(
            assetNo: 'TM1',
            handoverType: HandoverType.siteTransfer,
            toDriver: 'A',
            site: 'JED',
            toSite: 'jed',
          ),
        ),
        contains(HandoverSubmitIssue.toSiteSameAsSite),
      );
    });

    test('a defect needs a photo and a note; a local photo counts', () {
      final List<HandoverSubmitIssue> bare = validateHandoverForSubmit(
        _payload(
          checklist: const <HandoverCheckEntry>[
            HandoverCheckEntry(
              item: HandoverCheckItem.mirrors,
              result: HandoverCheckResult.defect,
            ),
          ],
        ),
      );
      expect(bare, contains(HandoverSubmitIssue.defectNeedsPhoto));
      expect(bare, contains(HandoverSubmitIssue.defectNeedsNote));
      expect(
        validateHandoverForSubmit(
          _payload(
            checklist: const <HandoverCheckEntry>[
              HandoverCheckEntry(
                item: HandoverCheckItem.mirrors,
                result: HandoverCheckResult.defect,
                note: 'cracked',
                photoLocalPath: '/local/m.jpg',
              ),
            ],
          ),
        ),
        isEmpty,
      );
    });

    test('new types need fit or unfit; old check-out does not', () {
      expect(
        validateHandoverForSubmit(_payload(fit: null)),
        contains(HandoverSubmitIssue.missingFitToDrive),
      );
      expect(
        validateHandoverForSubmit(
          _payload(type: HandoverType.checkout, fit: null, shift: null),
        ),
        isEmpty,
      );
    });

    test('a previous handover with issues must be reviewed', () {
      expect(
        validateHandoverForSubmit(_payload(previous: 'prev-1')),
        contains(HandoverSubmitIssue.openIssuesNotReviewed),
      );
      expect(
        validateHandoverForSubmit(
          _payload(previous: 'prev-1'),
          previousHasIssues: false,
        ),
        isEmpty,
      );
      expect(
        validateHandoverForSubmit(_payload(previous: 'prev-1', reviewed: true)),
        isEmpty,
      );
    });

    test('refusal needs a reason; accept with notes needs notes', () {
      expect(
        validateReceiverDecision(decision: HandoverReceiverDecision.refused),
        <HandoverReceiptIssue>[HandoverReceiptIssue.missingReason],
      );
      expect(
        validateReceiverDecision(
          decision: HandoverReceiverDecision.refused,
          note: 'brakes',
        ),
        isEmpty,
      );
      expect(
        validateReceiverDecision(
          decision: HandoverReceiverDecision.acceptedWithNotes,
          note: ' ',
        ),
        <HandoverReceiptIssue>[HandoverReceiptIssue.missingNote],
      );
      expect(
        validateReceiverDecision(
          decision: HandoverReceiverDecision.accepted,
          hasPreviousHandover: true,
        ),
        <HandoverReceiptIssue>[HandoverReceiptIssue.openIssuesNotReviewed],
      );
      expect(
        const HandoverReceiptInput(
          handoverId: 'h1',
          decision: HandoverReceiverDecision.acceptedWithNotes,
          note: ' dent ',
          reviewedOpenIssues: true,
        ).toParams(),
        <String, Object?>{
          'p_id': 'h1',
          'p_decision': 'accepted_with_notes',
          'p_note': 'dent',
          'p_reviewed_open_issues': true,
        },
      );
    });
  });

  group('equipment, damage and open issues', () {
    test('missing and expired equipment', () {
      const HandoverEquipmentEntry keys = HandoverEquipmentEntry(
        item: HandoverEquipmentItem.keys,
        present: false,
      );
      expect(keys.isMissing, isTrue);
      const HandoverEquipmentEntry unchecked =
          HandoverEquipmentEntry(item: HandoverEquipmentItem.jack);
      expect(unchecked.isMissing, isFalse);
      const HandoverEquipmentEntry ext = HandoverEquipmentEntry(
        item: HandoverEquipmentItem.fireExtinguisher,
        present: true,
        expiry: '2026-01-31',
      );
      expect(ext.isExpired(DateTime(2026, 2)), isTrue);
      expect(ext.isExpired(DateTime(2026, 1, 31)), isFalse);
    });

    test('carried-over damage is written only when set', () {
      const HandoverDamageMarker fresh = HandoverDamageMarker(
        view: HandoverDamageView.left,
        type: HandoverDamageType.dent,
        level: HandoverDamageLevel.minor,
      );
      expect(fresh.toJson().containsKey('carried_over'), isFalse);
      final HandoverDamageMarker old = fresh.copyWith(carriedOver: true);
      expect(old.toJson()['carried_over'], isTrue);
      expect(HandoverDamageMarker.fromJson(old.toJson()).carriedOver, isTrue);
    });

    test('open issues decode; an empty object means no earlier handover', () {
      expect(HandoverOpenIssues.fromJson(<String, Object?>{}), isNull);
      final HandoverOpenIssues? issues =
          HandoverOpenIssues.fromJson(<String, Object?>{
        'handover_id': 'prev-1',
        'from_driver': 'Day driver',
        'fit_to_drive': false,
        'defects': <Object?>[
          <String, Object?>{'item': 'lights', 'note': 'out'},
        ],
        'damages': <Object?>[<String, Object?>{}],
        'odometer_km': 12000,
        'shift': 'day',
      });
      expect(issues!.handoverId, 'prev-1');
      expect(issues.hasIssues, isTrue);
      expect(issues.damageCount, 1);
      expect(issues.odometerKm, 12000);
      expect(issues.shift, HandoverShift.day);
      expect(handoverMeterIsLower(current: 11900, previous: 12000), isTrue);
      expect(handoverMeterIsLower(current: 12100, previous: 12000), isFalse);
      expect(handoverMeterIsLower(previous: 12000), isFalse);
    });
  });

  group('device storage', () {
    test('the draft keeps its client_uuid and every new field', () {
      const HandoverDraft draft = HandoverDraft(
        assetNo: 'TM514',
        clientUuid: 'uuid-1',
        shift: HandoverShift.day,
        toSite: 'JED',
        adblueText: '40',
        fitToDrive: false,
        openIssuesReviewed: true,
        checklist: <HandoverCheckEntry>[
          HandoverCheckEntry(
            item: HandoverCheckItem.drum,
            result: HandoverCheckResult.defect,
            note: 'noise',
            photoLocalPath: '/local/d.jpg',
          ),
        ],
      );
      final HandoverDraft back =
          HandoverDraft.fromJsonString(draft.toJsonString());
      expect(back.clientUuid, 'uuid-1');
      expect(back.shift, HandoverShift.day);
      expect(back.fitToDrive, isFalse);
      expect(back.openIssuesReviewed, isTrue);
      expect(back.checklist.single.photoLocalPath, '/local/d.jpg');
      expect(back.copyWith(notes: 'x').clientUuid, 'uuid-1');
      // An old draft without a type keeps working.
      expect(
        HandoverDraft.fromJson(<String, Object?>{'handoverType': 'checkin'})
            .handoverType,
        HandoverType.checkin,
      );
    });

    test('a queued entry round-trips and counts the photos still local', () {
      final QueuedHandover item = QueuedHandover(
        id: 'uuid-1',
        createdAt: DateTime.utc(2026, 11, 28),
        recordSyncedAt: DateTime.utc(2026, 11, 28, 1),
        payload: _payload(
          photos: <String>['tp-storage://a', '/local/b.jpg'],
          checklist: const <HandoverCheckEntry>[
            HandoverCheckEntry(
              item: HandoverCheckItem.body,
              result: HandoverCheckResult.defect,
              note: 'scratch',
              photoLocalPath: '/local/c.jpg',
            ),
          ],
        ),
      );
      final QueuedHandover back =
          QueuedHandover.fromJsonString(item.toJsonString());
      expect(back.isRecordSynced, isTrue);
      expect(back.localPhotoCount, 2);
      expect(back.payload.shift, HandoverShift.night);
      expect(back.payload.equipment, hasLength(9));
      expect(back.payload.handoverType, HandoverType.shiftChange);
    });
  });

  group('sync: photos never block the record', () {
    test('a failed photo keeps the record moving and stays queued', () async {
      final _MemoryQueue queue = _MemoryQueue();
      final _Remote remote = _Remote();
      final _Uploader uploader = _Uploader(failing: <String>{'/local/b.jpg'});
      final HandoverSyncEngine engine = HandoverSyncEngine(
        queue: queue,
        remote: remote,
        photoUploader: uploader,
      );
      final HandoverSubmitResult first = await engine.submitNow(
        payload: _payload(photos: <String>['/local/a.jpg', '/local/b.jpg']),
        clientUuid: 'uuid-1',
      );
      expect(first.outcome, HandoverSubmitOutcome.deliveredNow);
      expect(first.photosWaiting, 1);
      expect(remote.upserts, 1);
      expect(
        remote.lastPhotos,
        <String>['tp-storage://h/local/a.jpg', '/local/b.jpg'],
      );
      expect((await queue.byId('uuid-1'))!.isRecordSynced, isTrue);

      // The next pass (network back) uploads the photo and attaches it to
      // the same row; it never writes a second row.
      uploader.failing.clear();
      final HandoverFlushSummary flushed = await engine.flushQueue();
      expect(flushed.delivered, 1);
      expect(remote.upserts, 1);
      expect(remote.attached, 1);
      expect(await queue.byId('uuid-1'), isNull);
    });

    test('a refused late photo is flagged, kept and retried', () async {
      final _MemoryQueue queue = _MemoryQueue();
      final _Remote remote = _Remote();
      final _Uploader uploader = _Uploader(failing: <String>{'/local/b.jpg'});
      final HandoverSyncEngine engine = HandoverSyncEngine(
        queue: queue,
        remote: remote,
        photoUploader: uploader,
      );
      await engine.submitNow(
        payload: _payload(photos: <String>['/local/a.jpg', '/local/b.jpg']),
        clientUuid: 'uuid-1',
      );
      uploader.failing.clear();
      remote.refuseAttach = true;
      await engine.flushQueue();
      QueuedHandover? q = await queue.byId('uuid-1');
      expect(q, isNotNull);
      expect(q!.photosRefused, isTrue);
      expect(q.photosNotOnServer, 1);
      expect(
        QueuedHandover.fromJsonString(q.toJsonString()).unattachedPhotos,
        1,
      );

      // The next pass links it; the flag clears and the entry goes.
      remote.refuseAttach = false;
      await engine.flushQueue();
      expect(remote.attached, 1);
      q = await queue.byId('uuid-1');
      expect(q, isNull);
    });
  });
}

final class _MemoryQueue implements HandoverSubmissionQueue {
  final Map<String, QueuedHandover> items = <String, QueuedHandover>{};

  @override
  Future<void> enqueue(QueuedHandover item) async => items[item.id] = item;

  @override
  Future<HandoverQueueReadResult> list() async =>
      HandoverQueueReadResult.ok(items.values.toList());

  @override
  Future<QueuedHandover?> byId(String id) async => items[id];

  @override
  Future<void> markSynced(String id, DateTime at) async {
    final QueuedHandover? c = items[id];
    if (c != null) {
      items[id] = c.copyWith(status: HandoverQueueStatus.synced, syncedAt: at);
    }
  }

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
  Future<int> pendingCount() async => items.values
      .where((QueuedHandover q) => q.status != HandoverQueueStatus.synced)
      .length;
}

final class _Uploader implements HandoverPhotoUploader {
  _Uploader({required this.failing});
  final Set<String> failing;

  @override
  Future<String> upload({
    required String localPath,
    required String handoverId,
    String slot = 'photo',
  }) async {
    if (failing.contains(localPath)) throw Exception('upload failed');
    return 'tp-storage://h$localPath';
  }
}

final class _Remote implements HandoverRemoteRepository {
  int upserts = 0;
  bool refuseAttach = false;
  int attached = 0;
  List<String> lastPhotos = const <String>[];

  @override
  Future<void> upsertHandover({
    required HandoverPayload payload,
    required String clientUuid,
  }) async {
    upserts++;
    lastPhotos = payload.photos;
  }

  @override
  Future<void> attachPhotos({
    required String clientUuid,
    required List<String> photos,
    required List<HandoverDamageMarker> damages,
    required List<HandoverCheckEntry> checklist,
  }) async {
    if (refuseAttach) {
      throw const PostgrestException(
        message: 'This handover can no longer be changed',
        code: '42501',
      );
    }
    attached++;
    lastPhotos = photos;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
