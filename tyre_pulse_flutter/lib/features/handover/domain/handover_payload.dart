/// The `handover_reports` row this feature writes, and the pure rules that
/// decide whether it is ready to submit.
///
/// Column names match the live table 1:1 (`MIGRATIONS_V181_HANDOVER_REPORTS.sql`
/// plus the two-stage columns added by
/// `20261112130000_handover_two_stage_signoff.sql`). The write is modelled on
/// `inspection_payload.dart`: a plain immutable value with a `toRow()` and a
/// pure `validateHandoverForSubmit` in the order the wizard checks them. The
/// driver's own drawn signature is `signature_url` - FIELD evidence, never a
/// sign-off (the supervisor and incharge signatures are captured separately,
/// through `decide_handover_approval`).
library;

import 'package:flutter/foundation.dart';
import 'package:tyre_pulse/features/handover/domain/handover_damage_marker.dart';
import 'package:tyre_pulse/features/handover/domain/handover_inspection.dart';

/// `handover_reports.handover_type`, matching the CHECK in
/// `20261128150000_handover_full.sql`. [checkout] and [checkin] are kept so
/// older records stay readable; new handovers use the seven named types.
enum HandoverType {
  checkout('checkout', legacyKey: 'checkout'),
  checkin('checkin', legacyKey: 'checkin'),

  /// Day <-> night driver on the same vehicle.
  shiftChange('shift_change', legacyKey: 'checkout'),

  /// A permanent change of driver.
  reassignment('reassignment', legacyKey: 'checkout'),
  toWorkshop('to_workshop', legacyKey: 'checkin'),

  /// The workshop returns the vehicle after repair.
  fromWorkshop('from_workshop', legacyKey: 'checkout'),
  siteTransfer('site_transfer', legacyKey: 'checkout'),
  yardIn('yard_in', legacyKey: 'checkin'),
  yardOut('yard_out', legacyKey: 'checkout');

  const HandoverType(this.key, {required this.legacyKey});

  final String key;

  /// The value a server WITHOUT the full-handover migration accepts (its
  /// CHECK allows only checkout / checkin): the vehicle leaving the giver is a
  /// checkout, arriving somewhere it is parked or repaired is a checkin.
  final String legacyKey;

  /// The types offered when starting a new handover, in picker order.
  static const List<HandoverType> offered = <HandoverType>[
    shiftChange,
    reassignment,
    toWorkshop,
    fromWorkshop,
    siteTransfer,
    yardIn,
    yardOut,
  ];

  /// The English label, as the web writes it into a fallback note.
  String get englishLabel => switch (this) {
        checkout => 'Check-out',
        checkin => 'Check-in',
        shiftChange => 'Shift change',
        reassignment => 'Reassignment',
        toWorkshop => 'To workshop',
        fromWorkshop => 'From workshop',
        siteTransfer => 'Site transfer',
        yardIn => 'Yard in',
        yardOut => 'Yard out',
      };

  /// True for the two original types, kept only so old records read.
  bool get isLegacy => this == checkout || this == checkin;

  /// Shift change carries the day / night shift.
  bool get needsShift => this == shiftChange;

  /// Site transfer carries the site the vehicle goes to.
  bool get needsToSite => this == siteTransfer;

  static HandoverType? fromKey(String? raw) {
    final String value = raw?.trim().toLowerCase() ?? '';
    for (final HandoverType type in HandoverType.values) {
      if (type.key == value) return type;
    }
    return null;
  }
}

/// `handover_reports.condition_rating`. The DB CHECK allows only these four.
enum HandoverConditionRating {
  excellent('excellent'),
  good('good'),
  fair('fair'),
  poor('poor');

  const HandoverConditionRating(this.key);

  final String key;

  static HandoverConditionRating? fromKey(String? raw) {
    final String value = raw?.trim().toLowerCase() ?? '';
    for (final HandoverConditionRating r in HandoverConditionRating.values) {
      if (r.key == value) return r;
    }
    return null;
  }
}

/// `handover_reports.cleanliness`. The DB CHECK allows only these three.
enum HandoverCleanliness {
  clean('clean'),
  acceptable('acceptable'),
  dirty('dirty');

  const HandoverCleanliness(this.key);

  final String key;

  static HandoverCleanliness? fromKey(String? raw) {
    final String value = raw?.trim().toLowerCase() ?? '';
    for (final HandoverCleanliness c in HandoverCleanliness.values) {
      if (c.key == value) return c;
    }
    return null;
  }
}

/// One reason a handover is not ready to submit, in the order
/// [validateHandoverForSubmit] checks them. A pure code, never prose - the
/// presentation layer decides the sentence, in the user's language.
enum HandoverSubmitIssue {
  missingVehicle,
  missingHandoverType,

  /// Neither an outgoing nor an incoming driver was named.
  missingDriver,

  /// A shift change without the day / night shift.
  missingShift,

  /// A site transfer without the site the vehicle is going to.
  missingToSite,

  /// The previous handover left issues and nobody ticked "I reviewed these".
  openIssuesNotReviewed,

  /// A walk-around item marked defect has no photo.
  defectNeedsPhoto,

  /// A walk-around item marked defect has no note.
  defectNeedsNote,
  missingConditionRating,

  /// A new-type handover that does not say fit or unfit to drive.
  missingFitToDrive,

  /// Unfit to drive, with no note saying why.
  unfitNeedsNote,

  /// The site the vehicle moves to is its current site.
  toSiteSameAsSite,

  /// An equipment item is neither present nor missing.
  equipmentUnanswered,

  /// Keys marked present without a count of at least one.
  keysCount,

  /// A document is neither in the vehicle nor marked missing.
  documentsUnanswered,

  /// The odometer or fuel field holds text that is not a readable number.
  /// Raised by the wizard state (which owns the typed text), never by
  /// [validateHandoverForSubmit], which only sees the parsed payload.
  invalidMeterReading,

  /// The driver's own field signature is missing.
  missingSignature,
}

/// The full `handover_reports` row. Column names match the table 1:1.
@immutable
class HandoverPayload {
  const HandoverPayload({
    required this.assetNo,
    required this.handoverType,
    this.fromDriver,
    this.toDriver,
    this.handoverAt,
    this.odometerKm,
    this.fuelLevelPct,
    this.conditionRating,
    this.cleanliness,
    this.damages = const <HandoverDamageMarker>[],
    this.signatureDataUrl,
    this.photos = const <String>[],
    this.notes = '',
    this.createdBy,
    this.country,
    this.approvalStatus,
    this.fromDriverId,
    this.toDriverId,
    this.hourMeter,
    this.site,
    this.shift,
    this.adbluePct,
    this.checklist = const <HandoverCheckEntry>[],
    this.equipment = const <HandoverEquipmentEntry>[],
    this.documents = const <HandoverDocumentEntry>[],
    this.fitToDrive,
    this.toSite,
    this.openIssuesReviewed = false,
    this.previousHandoverId,
  });

  /// `drivers.id` of the handing / receiving driver when picked from the
  /// driver register. The server reads the signed name from the register and
  /// refuses a sign-off by either linked driver.
  final String? fromDriverId;
  final String? toDriverId;

  /// Engine hours at handover. Null when not read (never 0).
  final double? hourMeter;

  /// Site of the handover (site isolation applies on the server).
  final String? site;

  final String assetNo;
  final HandoverType handoverType;

  /// The outgoing driver (who is handing the vehicle over).
  final String? fromDriver;

  /// The incoming driver (who is taking it).
  final String? toDriver;

  /// When the handover happened. Null lets the server default (`now()`) apply.
  final DateTime? handoverAt;

  /// Odometer in km. Null, never 0, for "not entered" - a zero here is a real
  /// reading, and folding "not entered" into it fabricates fleet history
  /// (the same `Number('') is 0` trap `inspection_payload.dart` documents).
  final double? odometerKm;

  /// Fuel level 0..100. Null for "not entered".
  final double? fuelLevelPct;

  final HandoverConditionRating? conditionRating;
  final HandoverCleanliness? cleanliness;

  /// Logged damage. Written to `damages` jsonb; `damage_count` is derived.
  final List<HandoverDamageMarker> damages;

  /// The driver's own drawn signature as a `data:` URL, or null. This is FIELD
  /// evidence (`signature_url`), never a sign-off.
  final String? signatureDataUrl;

  /// General evidence photos as `tp-storage://bucket/path` references. Per-
  /// marker damage photos live inside [damages], not here.
  final List<String> photos;

  final String notes;
  final String? createdBy;
  final String? country;

  /// `pending_supervisor` once submitted (the server default). Left null while
  /// the payload is still being assembled so a half-built value can never be
  /// written.
  final String? approvalStatus;

  /// Day / night, for a shift change.
  final HandoverShift? shift;

  /// AdBlue level 0..100. Null for "not entered".
  final double? adbluePct;

  /// The walk-around answers.
  final List<HandoverCheckEntry> checklist;

  /// Equipment found on the vehicle.
  final List<HandoverEquipmentEntry> equipment;

  /// Documents carried in the vehicle.
  final List<HandoverDocumentEntry> documents;

  /// The giver's verdict. Null when not said (only allowed on old types).
  final bool? fitToDrive;

  /// Destination site for a site transfer.
  final String? toSite;

  /// The receiver ticked that they reviewed the previous handover's issues.
  final bool openIssuesReviewed;

  /// The previous handover of this vehicle, when the wizard loaded one. The
  /// server stamps it too; sending it makes the review explicit.
  final String? previousHandoverId;

  /// Walk-around defects in the `defects` jsonb shape.
  List<Map<String, Object?>> get defects => handoverDefectsFrom(checklist);

  HandoverPayload copyWith({
    String? assetNo,
    HandoverType? handoverType,
    String? fromDriver,
    bool clearFromDriver = false,
    String? toDriver,
    bool clearToDriver = false,
    DateTime? handoverAt,
    double? odometerKm,
    bool clearOdometerKm = false,
    double? fuelLevelPct,
    bool clearFuelLevelPct = false,
    HandoverConditionRating? conditionRating,
    bool clearConditionRating = false,
    HandoverCleanliness? cleanliness,
    bool clearCleanliness = false,
    List<HandoverDamageMarker>? damages,
    String? signatureDataUrl,
    bool clearSignature = false,
    List<String>? photos,
    String? notes,
    String? createdBy,
    String? country,
    String? approvalStatus,
    List<HandoverCheckEntry>? checklist,
  }) {
    return HandoverPayload(
      fromDriverId: fromDriverId,
      toDriverId: toDriverId,
      hourMeter: hourMeter,
      site: site,
      shift: shift,
      adbluePct: adbluePct,
      checklist: checklist ?? this.checklist,
      equipment: equipment,
      documents: documents,
      fitToDrive: fitToDrive,
      toSite: toSite,
      openIssuesReviewed: openIssuesReviewed,
      previousHandoverId: previousHandoverId,
      assetNo: assetNo ?? this.assetNo,
      handoverType: handoverType ?? this.handoverType,
      fromDriver: clearFromDriver ? null : (fromDriver ?? this.fromDriver),
      toDriver: clearToDriver ? null : (toDriver ?? this.toDriver),
      handoverAt: handoverAt ?? this.handoverAt,
      odometerKm: clearOdometerKm ? null : (odometerKm ?? this.odometerKm),
      fuelLevelPct:
          clearFuelLevelPct ? null : (fuelLevelPct ?? this.fuelLevelPct),
      conditionRating: clearConditionRating
          ? null
          : (conditionRating ?? this.conditionRating),
      cleanliness: clearCleanliness ? null : (cleanliness ?? this.cleanliness),
      damages: damages ?? this.damages,
      signatureDataUrl:
          clearSignature ? null : (signatureDataUrl ?? this.signatureDataUrl),
      photos: photos ?? this.photos,
      notes: notes ?? this.notes,
      createdBy: createdBy ?? this.createdBy,
      country: country ?? this.country,
      approvalStatus: approvalStatus ?? this.approvalStatus,
    );
  }

  /// The full row, ready to `.insert()` / `.upsert()`. `client_uuid` is added
  /// by the caller at the point of the actual write (the sync engine), never
  /// baked in here - this type has no opinion about which attempt is writing
  /// it. [signatureDataUrl] goes to `signature_url`; [photos] and [damages]
  /// are already resolved to durable references by the time the sync engine
  /// calls this. Any still-local photo path is left out: only durable
  /// references belong on the server row.
  Map<String, Object?> toRow() {
    return <String, Object?>{
      'asset_no': assetNo,
      'country': country,
      'handover_type': handoverType.key,
      'from_driver': _trimmedOrNull(fromDriver),
      'to_driver': _trimmedOrNull(toDriver),
      'handover_at': (handoverAt ?? DateTime.now().toUtc()).toIso8601String(),
      'odometer_km': odometerKm,
      'fuel_level_pct': fuelLevelPct,
      'condition_rating': conditionRating?.key,
      'cleanliness': cleanliness?.key,
      'damages': <Map<String, Object?>>[
        for (final HandoverDamageMarker m in damages) m.toJson(),
      ],
      'damage_count': damages.length,
      'signature_url': signatureDataUrl,
      'photos': <String>[
        for (final String p in photos)
          if (isDurablePhotoReference(p)) p,
      ],
      'notes': notes,
      'created_by': createdBy,
      'approval_status': approvalStatus,
      if (fromDriverId != null) 'from_driver_id': fromDriverId,
      if (toDriverId != null) 'to_driver_id': toDriverId,
      if (hourMeter != null) 'hour_meter': hourMeter,
      if (_trimmedOrNull(site) != null)
        'site': _trimmedOrNull(site)!.toUpperCase(),
      // Full handover (20261128150000). Stripped and retried by the
      // repository when the server has not had that migration applied.
      'shift': shift?.key,
      'adblue_pct': adbluePct,
      'checklist': <Map<String, Object?>>[
        for (final HandoverCheckEntry e in checklist) e.toJson(),
      ],
      'equipment': <Map<String, Object?>>[
        for (final HandoverEquipmentEntry e in equipment) e.toJson(),
      ],
      'documents': <Map<String, Object?>>[
        for (final HandoverDocumentEntry e in documents) e.toJson(),
      ],
      'defects': defects,
      'fit_to_drive': fitToDrive,
      if (_trimmedOrNull(toSite) != null)
        'to_site': _trimmedOrNull(toSite)!.toUpperCase(),
      'open_issues_reviewed': openIssuesReviewed,
      if (previousHandoverId != null)
        'previous_handover_id': previousHandoverId,
    };
  }

  /// The authorization-paper columns [toRow] may carry. Stripped and retried
  /// when the server has not had `20261126171000` applied yet.
  static const List<String> authorizationKeys = <String>[
    'from_driver_id',
    'to_driver_id',
    'hour_meter',
    'site',
  ];

  /// The full-handover columns (`20261128150000`). Stripped and retried when
  /// the server has not had that migration applied yet.
  static const List<String> fullHandoverKeys = <String>[
    'shift',
    'adblue_pct',
    'checklist',
    'equipment',
    'documents',
    'defects',
    'fit_to_drive',
    'to_site',
    'open_issues_reviewed',
    'previous_handover_id',
  ];

  /// [row] for a server WITHOUT the full-handover migration: the new columns
  /// removed, the type folded to the legacy CHECK values (the driver taking
  /// the vehicle is a check-out), and the full-handover facts appended to the
  /// notes in plain English so nothing the driver recorded is lost. Mirrors
  /// the web `legacyTypeFor` + `legacyDetailsText`.
  static Map<String, Object?> legacyRow(Map<String, Object?> row) {
    final String type = '${row['handover_type'] ?? ''}';
    final HandoverType? parsed = HandoverType.fromKey(type);
    final String details = legacyDetailsText(row);
    final String notes = '${row['notes'] ?? ''}'.trim();
    return <String, Object?>{
      for (final MapEntry<String, Object?> e in row.entries)
        if (!fullHandoverKeys.contains(e.key)) e.key: e.value,
      'handover_type': parsed?.legacyKey ?? type,
      'notes': <String>[
        if (notes.isNotEmpty) notes,
        if (details.isNotEmpty) details,
      ].join('\n'),
    };
  }

  /// The plain-text summary of the full-handover columns of [row], line for
  /// line the web `legacyDetailsText`.
  static String legacyDetailsText(Map<String, Object?> row) {
    List<Map<String, Object?>> maps(Object? v) => <Map<String, Object?>>[
          if (v is List)
            for (final Object? e in v)
              if (e is Map) e.cast<String, Object?>(),
        ];
    final List<String> lines = <String>[];
    final HandoverType? type = HandoverType.fromKey('${row['handover_type']}');
    if (type != null && !type.isLegacy) {
      lines.add('Handover type: ${type.englishLabel}');
    }
    final Object? shift = row['shift'];
    if (shift != null) {
      lines.add('Shift: ${shift == 'night' ? 'Night' : 'Day'}');
    }
    if (row['to_site'] != null) lines.add('Moving to site: ${row['to_site']}');
    if (row['adblue_pct'] != null) {
      lines.add('AdBlue: ${_fmt(row['adblue_pct'])}%');
    }
    if (row['fit_to_drive'] == true) lines.add('Fit to drive: yes');
    if (row['fit_to_drive'] == false) lines.add('Fit to drive: NO');
    final List<Map<String, Object?>> checklist = maps(row['checklist']);
    if (checklist.isNotEmpty) {
      int count(String r) =>
          checklist.where((Map<String, Object?> c) => c['result'] == r).length;
      lines.add(
        'Checklist: ${count('ok')} OK, ${count('defect')} defect, '
        '${count('na')} not applicable',
      );
    }
    for (final Map<String, Object?> d in maps(row['defects'])) {
      final Object? note = d['note'];
      lines.add('Defect: ${d['item']}${note == null ? '' : ' ($note)'}');
    }
    final List<Map<String, Object?>> equipment = maps(row['equipment']);
    final List<String> missing = <String>[
      for (final Map<String, Object?> e in equipment)
        if (e['present'] == false) '${e['item'] ?? e['key']}',
    ];
    final DateTime today = DateTime.now();
    final List<String> expired = <String>[
      for (final Map<String, Object?> e in equipment)
        if (e['present'] != false &&
            e['expiry'] != null &&
            (DateTime.tryParse('${e['expiry']}')
                    ?.isBefore(DateTime(today.year, today.month, today.day)) ??
                false))
          '${e['item'] ?? e['key']}',
    ];
    if (missing.isNotEmpty) {
      lines.add('Missing equipment: ${missing.join(', ')}');
    }
    if (expired.isNotEmpty) lines.add('Expired: ${expired.join(', ')}');
    for (final Map<String, Object?> e in equipment) {
      if (e['key'] == 'keys' && e['count'] != null) {
        lines.add('Keys handed over: ${e['count']}');
      }
    }
    final List<String> docsMissing = <String>[
      for (final Map<String, Object?> d in maps(row['documents']))
        if (d['present'] == false) '${d['item']}',
    ];
    if (docsMissing.isNotEmpty) {
      lines.add('Missing documents: ${docsMissing.join(', ')}');
    }
    if (row['open_issues_reviewed'] == true) {
      lines.add('Previous handover issues reviewed');
    }
    return lines.join('\n');
  }

  static String _fmt(Object? v) {
    if (v is num && v == v.roundToDouble()) return v.toInt().toString();
    return '$v';
  }

  static String? _trimmedOrNull(String? raw) {
    final String trimmed = raw?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }
}

/// True for a reference that is safe to write to the server (an uploaded
/// `tp-storage://` reference, a `data:` URL or an `http(s)` URL) - i.e. NOT a
/// still-local device path.
bool isDurablePhotoReference(String reference) {
  final String lower = reference.trim().toLowerCase();
  if (lower.isEmpty) return false;
  return lower.startsWith('tp-storage://') ||
      lower.startsWith('data:') ||
      lower.startsWith('http://') ||
      lower.startsWith('https://');
}

/// Every reason [payload] is not yet ready to submit, in check order. An empty
/// list means it may be submitted. Mirrors the wizard's step order: vehicle and
/// type, drivers, the previous shift, the walk-around, then the outcome.
///
/// [previousHasIssues] says whether the previous handover left anything to
/// review (defects, damage, missing equipment, unfit); the review tick is only
/// required then, as on the web.
List<HandoverSubmitIssue> validateHandoverForSubmit(
  HandoverPayload payload, {
  bool previousHasIssues = true,
}) {
  final List<HandoverSubmitIssue> issues = <HandoverSubmitIssue>[];

  if (payload.assetNo.trim().isEmpty) {
    issues.add(HandoverSubmitIssue.missingVehicle);
  }
  final bool hasFrom = payload.fromDriver?.trim().isNotEmpty ?? false;
  final bool hasTo = payload.toDriver?.trim().isNotEmpty ?? false;
  if (!hasFrom && !hasTo) {
    issues.add(HandoverSubmitIssue.missingDriver);
  }
  if (payload.handoverType.needsShift && payload.shift == null) {
    issues.add(HandoverSubmitIssue.missingShift);
  }
  if (payload.handoverType.needsToSite &&
      (payload.toSite?.trim().isEmpty ?? true)) {
    issues.add(HandoverSubmitIssue.missingToSite);
  } else if (payload.handoverType.needsToSite &&
      (payload.site?.trim().isNotEmpty ?? false) &&
      payload.toSite!.trim().toUpperCase() ==
          payload.site!.trim().toUpperCase()) {
    issues.add(HandoverSubmitIssue.toSiteSameAsSite);
  }
  if (payload.previousHandoverId != null &&
      previousHasIssues &&
      !payload.openIssuesReviewed) {
    issues.add(HandoverSubmitIssue.openIssuesNotReviewed);
  }
  final Iterable<HandoverCheckEntry> defects =
      payload.checklist.where((HandoverCheckEntry e) => e.isDefect);
  if (defects.any((HandoverCheckEntry e) => !e.hasPhoto)) {
    issues.add(HandoverSubmitIssue.defectNeedsPhoto);
  }
  if (defects.any((HandoverCheckEntry e) => !e.hasNote)) {
    issues.add(HandoverSubmitIssue.defectNeedsNote);
  }
  if (payload.conditionRating == null) {
    issues.add(HandoverSubmitIssue.missingConditionRating);
  }
  if (!payload.handoverType.isLegacy) {
    for (final HandoverInventoryIssue i in validateHandoverInventory(
      equipment: payload.equipment,
      documents: payload.documents,
    )) {
      issues.add(
        switch (i) {
          HandoverInventoryIssue.equipmentUnanswered =>
            HandoverSubmitIssue.equipmentUnanswered,
          HandoverInventoryIssue.keysCount => HandoverSubmitIssue.keysCount,
          HandoverInventoryIssue.documentsUnanswered =>
            HandoverSubmitIssue.documentsUnanswered,
        },
      );
    }
    if (payload.fitToDrive == null) {
      issues.add(HandoverSubmitIssue.missingFitToDrive);
    }
  }
  if (payload.fitToDrive == false && payload.notes.trim().isEmpty) {
    issues.add(HandoverSubmitIssue.unfitNeedsNote);
  }
  // Signatures are not captured in the wizard: both drivers sign the saved
  // draft online through `sign_handover`, which stamps the server time and
  // location and freezes the record.
  return issues;
}
