/// An in-progress (not yet submitted) handover, and its on-device JSON shape.
///
/// The wizard auto-saves this so a half-filled handover survives the app being
/// killed - unsynced work is the only copy (AGENTS.md offline rule). It is NOT
/// the submission queue: a draft is work still being filled, a `QueuedHandover`
/// is work already submitted and awaiting delivery. Photos are kept as local
/// paths (the image files live in the durable `handover_draft_photos` folder);
/// the driver signature is an embedded `data:` URL.
///
/// [clientUuid] is generated ONCE when the draft starts and kept with it, so a
/// submit that is tapped twice, or retried after a crash, always writes the
/// same `client_uuid` and can never create a second server row.
library;

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:tyre_pulse/features/handover/domain/handover_damage_marker.dart';
import 'package:tyre_pulse/features/handover/domain/handover_inspection.dart';
import 'package:tyre_pulse/features/handover/domain/handover_payload.dart';

@immutable
class HandoverDraft {
  const HandoverDraft({
    this.assetNo = '',
    this.handoverType = HandoverType.shiftChange,
    this.fromDriver = '',
    this.toDriver = '',
    this.odometerText = '',
    this.fuelText = '',
    this.conditionRating,
    this.cleanliness,
    this.damages = const <HandoverDamageMarker>[],
    this.photos = const <String>[],
    this.signatureDataUrl,
    this.notes = '',
    this.fromDriverId,
    this.toDriverId,
    this.hourMeterText = '',
    this.site = '',
    this.clientUuid,
    this.shift,
    this.toSite = '',
    this.adblueText = '',
    this.checklist = const <HandoverCheckEntry>[],
    this.equipment = const <HandoverEquipmentEntry>[],
    this.documents = const <HandoverDocumentEntry>[],
    this.fitToDrive,
    this.openIssuesReviewed = false,
    this.previousHandoverId,
  });

  /// Driver register ids for the two parties, when picked from the register.
  final String? fromDriverId;
  final String? toDriverId;
  final String hourMeterText;
  final String site;

  final String assetNo;
  final HandoverType handoverType;
  final String fromDriver;
  final String toDriver;

  /// Typed text, parsed to a number only at submit time.
  final String odometerText;
  final String fuelText;

  final HandoverConditionRating? conditionRating;
  final HandoverCleanliness? cleanliness;
  final List<HandoverDamageMarker> damages;

  /// Local device paths (and/or already-uploaded refs) of general photos.
  final List<String> photos;
  final String? signatureDataUrl;
  final String notes;

  /// The idempotency key this draft will be submitted under.
  final String? clientUuid;
  final HandoverShift? shift;
  final String toSite;
  final String adblueText;
  final List<HandoverCheckEntry> checklist;
  final List<HandoverEquipmentEntry> equipment;
  final List<HandoverDocumentEntry> documents;
  final bool? fitToDrive;
  final bool openIssuesReviewed;
  final String? previousHandoverId;

  bool get isEmpty =>
      assetNo.trim().isEmpty &&
      fromDriver.trim().isEmpty &&
      toDriver.trim().isEmpty &&
      odometerText.trim().isEmpty &&
      fuelText.trim().isEmpty &&
      conditionRating == null &&
      cleanliness == null &&
      damages.isEmpty &&
      photos.isEmpty &&
      (signatureDataUrl == null || signatureDataUrl!.isEmpty) &&
      notes.trim().isEmpty &&
      hourMeterText.trim().isEmpty &&
      site.trim().isEmpty &&
      toSite.trim().isEmpty &&
      adblueText.trim().isEmpty &&
      checklist.isEmpty &&
      equipment.isEmpty &&
      documents.isEmpty &&
      fitToDrive == null;

  HandoverDraft copyWith({
    String? assetNo,
    HandoverType? handoverType,
    String? fromDriver,
    String? toDriver,
    String? odometerText,
    String? fuelText,
    HandoverConditionRating? conditionRating,
    bool clearConditionRating = false,
    HandoverCleanliness? cleanliness,
    bool clearCleanliness = false,
    List<HandoverDamageMarker>? damages,
    List<String>? photos,
    String? signatureDataUrl,
    bool clearSignature = false,
    String? notes,
    String? clientUuid,
  }) {
    return HandoverDraft(
      assetNo: assetNo ?? this.assetNo,
      handoverType: handoverType ?? this.handoverType,
      fromDriver: fromDriver ?? this.fromDriver,
      toDriver: toDriver ?? this.toDriver,
      odometerText: odometerText ?? this.odometerText,
      fuelText: fuelText ?? this.fuelText,
      conditionRating: clearConditionRating
          ? null
          : (conditionRating ?? this.conditionRating),
      cleanliness: clearCleanliness ? null : (cleanliness ?? this.cleanliness),
      damages: damages ?? this.damages,
      photos: photos ?? this.photos,
      signatureDataUrl:
          clearSignature ? null : (signatureDataUrl ?? this.signatureDataUrl),
      notes: notes ?? this.notes,
      fromDriverId: fromDriverId,
      toDriverId: toDriverId,
      hourMeterText: hourMeterText,
      site: site,
      clientUuid: clientUuid ?? this.clientUuid,
      shift: shift,
      toSite: toSite,
      adblueText: adblueText,
      checklist: checklist,
      equipment: equipment,
      documents: documents,
      fitToDrive: fitToDrive,
      openIssuesReviewed: openIssuesReviewed,
      previousHandoverId: previousHandoverId,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'schemaVersion': 2,
        'assetNo': assetNo,
        'handoverType': handoverType.key,
        'fromDriver': fromDriver,
        'toDriver': toDriver,
        'odometerText': odometerText,
        'fuelText': fuelText,
        'conditionRating': conditionRating?.key,
        'cleanliness': cleanliness?.key,
        'damages': <Map<String, Object?>>[
          for (final HandoverDamageMarker m in damages) m.toLocalJson(),
        ],
        'photos': List<String>.of(photos),
        'signatureDataUrl': signatureDataUrl,
        'notes': notes,
        'fromDriverId': fromDriverId,
        'toDriverId': toDriverId,
        'hourMeterText': hourMeterText,
        'site': site,
        'clientUuid': clientUuid,
        'shift': shift?.key,
        'toSite': toSite,
        'adblueText': adblueText,
        'checklist': <Map<String, Object?>>[
          for (final HandoverCheckEntry e in checklist) e.toLocalJson(),
        ],
        'equipment': <Map<String, Object?>>[
          for (final HandoverEquipmentEntry e in equipment) e.toJson(),
        ],
        'documents': <Map<String, Object?>>[
          for (final HandoverDocumentEntry e in documents) e.toJson(),
        ],
        'fitToDrive': fitToDrive,
        'openIssuesReviewed': openIssuesReviewed,
        'previousHandoverId': previousHandoverId,
      };

  String toJsonString() => jsonEncode(toJson());

  static HandoverDraft fromJson(Map<String, Object?> json) {
    final List<HandoverDamageMarker> damages = <HandoverDamageMarker>[
      if (json['damages'] case final List<Object?> raw)
        for (final Object? item in raw)
          if (item is Map)
            HandoverDamageMarker.fromLocalJson(item.cast<String, Object?>()),
    ];
    final List<String> photos = <String>[
      if (json['photos'] case final List<Object?> raw)
        for (final Object? item in raw)
          if (item is String && item.trim().isNotEmpty) item,
    ];
    final Object? fit = json['fitToDrive'];
    return HandoverDraft(
      assetNo: json['assetNo'] as String? ?? '',
      // An old (schemaVersion 1) draft carries checkout / checkin and keeps it.
      handoverType: HandoverType.fromKey(json['handoverType'] as String?) ??
          HandoverType.shiftChange,
      fromDriver: json['fromDriver'] as String? ?? '',
      toDriver: json['toDriver'] as String? ?? '',
      odometerText: json['odometerText'] as String? ?? '',
      fuelText: json['fuelText'] as String? ?? '',
      conditionRating:
          HandoverConditionRating.fromKey(json['conditionRating'] as String?),
      cleanliness: HandoverCleanliness.fromKey(json['cleanliness'] as String?),
      damages: damages,
      photos: photos,
      signatureDataUrl: json['signatureDataUrl'] as String?,
      notes: json['notes'] as String? ?? '',
      fromDriverId: json['fromDriverId'] as String?,
      toDriverId: json['toDriverId'] as String?,
      hourMeterText: json['hourMeterText'] as String? ?? '',
      site: json['site'] as String? ?? '',
      clientUuid: json['clientUuid'] as String?,
      shift: HandoverShift.fromKey(json['shift'] as String?),
      toSite: json['toSite'] as String? ?? '',
      adblueText: json['adblueText'] as String? ?? '',
      checklist: HandoverCheckEntry.listFromJson(json['checklist']),
      equipment: HandoverEquipmentEntry.listFromJson(json['equipment']),
      documents: HandoverDocumentEntry.listFromJson(json['documents']),
      fitToDrive: fit is bool ? fit : null,
      openIssuesReviewed: json['openIssuesReviewed'] == true,
      previousHandoverId: json['previousHandoverId'] as String?,
    );
  }

  static HandoverDraft fromJsonString(String raw) =>
      fromJson((jsonDecode(raw) as Map).cast<String, Object?>());
}
