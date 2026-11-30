/// The walk-around checklist, equipment counts, documents carried, shift,
/// receiver decision and the previous handover's open issues - the parts of a
/// full professional handover beyond who handed what to whom.
///
/// MIRRORS `src/lib/handoverChecklist.js` (the web's shared vocabulary): the
/// same keys, the same English item labels stored next to each key, the same
/// vehicle-class rules and the same validation. A test parses that file and
/// fails if the two drift.
///
/// Every key here is the value written to `handover_reports`
/// (`supabase/migrations/20261128150000_handover_full.sql`): `checklist`,
/// `equipment`, `documents` and `defects` are jsonb arrays of these entries,
/// `shift` and `receiver_decision` are CHECK-constrained text. Pure Dart, no
/// Flutter: the labels are localised in the presentation layer.
library;

/// `handover_reports.shift`. The CHECK allows only these two.
enum HandoverShift {
  day('day'),
  night('night');

  const HandoverShift(this.key);
  final String key;

  static HandoverShift? fromKey(String? raw) {
    final String value = raw?.trim().toLowerCase() ?? '';
    for (final HandoverShift s in HandoverShift.values) {
      if (s.key == value) return s;
    }
    return null;
  }
}

/// Which walk-around list a vehicle gets. Derived from the fleet register's
/// vehicle type, then the asset number prefix; anything else is general.
enum HandoverVehicleClass {
  general('general'),
  mixer('mixer'),
  pump('pump');

  const HandoverVehicleClass(this.key);
  final String key;
}

/// The class for a fleet-register vehicle type (`TR-MIXER`, `PUMPS`,
/// `SPIDER`, `LINE PUMP`, ...), falling back to the asset prefix (`TM` =
/// mixer, `MP` = pump). Same rule as the web `vehicleClassFor`.
HandoverVehicleClass handoverVehicleClassFor(
  String? vehicleType, [
  String? assetNo,
]) {
  final String t = (vehicleType ?? '').toUpperCase();
  if (RegExp(r'MIXER|TR-MIXER|TRANSIT\s*MIX').hasMatch(t)) {
    return HandoverVehicleClass.mixer;
  }
  if (RegExp(r'PUMP|SPIDER|BOOM|LINE\s*PUMP').hasMatch(t)) {
    return HandoverVehicleClass.pump;
  }
  final String a = (assetNo ?? '').trim().toUpperCase();
  if (RegExp(r'^TM(\d|[-\s])').hasMatch(a)) return HandoverVehicleClass.mixer;
  if (RegExp(r'^MP(\d|[-\s])').hasMatch(a)) return HandoverVehicleClass.pump;
  return HandoverVehicleClass.general;
}

/// One walk-around item. [key] is `checklist[].key`; [label] is the English
/// name stored beside it in `checklist[].item` (the screens translate).
enum HandoverCheckItem {
  tyresWheelNuts('tyres_wheel_nuts', 'Tyres and wheel nuts'),
  lights('lights_indicators', 'Lights and indicators'),
  mirrors('mirrors', 'Mirrors'),
  glassWipers('glass_wipers', 'Glass and wipers'),
  brakesAir('brakes_air', 'Brakes and air leaks'),
  fluidsLeaks('fluids_leaks', 'Fluids and leaks'),
  horn('horn', 'Horn'),
  seatBelt('seat_belt', 'Seat belt'),
  exhaust('exhaust_smoke', 'Exhaust smoke'),
  body('body_load', 'Body and load'),
  drum('drum', 'Drum'),
  chutePins('chute_pins', 'Chute and pins'),
  travelLatch('travel_latch', 'Travel latch'),
  waterTankPump('water_tank_pump', 'Water tank and pump'),
  hydraulicsPto('hydraulics_pto', 'Hydraulics and PTO'),
  boom('boom', 'Boom'),
  outriggers('outriggers', 'Outriggers'),
  hosesClamps('hoses_clamps', 'Hoses and clamps'),
  remote('remote', 'Remote control');

  const HandoverCheckItem(this.key, this.label);
  final String key;
  final String label;

  static HandoverCheckItem? fromKey(String? raw) {
    final String value = raw?.trim().toLowerCase() ?? '';
    for (final HandoverCheckItem i in HandoverCheckItem.values) {
      if (i.key == value) return i;
    }
    return null;
  }
}

const List<HandoverCheckItem> _commonItems = <HandoverCheckItem>[
  HandoverCheckItem.tyresWheelNuts,
  HandoverCheckItem.lights,
  HandoverCheckItem.mirrors,
  HandoverCheckItem.glassWipers,
  HandoverCheckItem.brakesAir,
  HandoverCheckItem.fluidsLeaks,
  HandoverCheckItem.horn,
  HandoverCheckItem.seatBelt,
  HandoverCheckItem.exhaust,
  HandoverCheckItem.body,
];

/// The ordered walk-around items for [vehicleClass]: the common list first,
/// then the items only that class carries.
List<HandoverCheckItem> handoverChecklistFor(
  HandoverVehicleClass vehicleClass,
) =>
    <HandoverCheckItem>[
      ..._commonItems,
      ...switch (vehicleClass) {
        HandoverVehicleClass.general => const <HandoverCheckItem>[],
        HandoverVehicleClass.mixer => const <HandoverCheckItem>[
            HandoverCheckItem.drum,
            HandoverCheckItem.chutePins,
            HandoverCheckItem.travelLatch,
            HandoverCheckItem.waterTankPump,
            HandoverCheckItem.hydraulicsPto,
          ],
        HandoverVehicleClass.pump => const <HandoverCheckItem>[
            HandoverCheckItem.boom,
            HandoverCheckItem.outriggers,
            HandoverCheckItem.hosesClamps,
            HandoverCheckItem.remote,
          ],
      },
    ];

/// `checklist[].result`.
enum HandoverCheckResult {
  ok('ok'),
  defect('defect'),
  notApplicable('na');

  const HandoverCheckResult(this.key);
  final String key;

  static HandoverCheckResult? fromKey(String? raw) {
    final String value = raw?.trim().toLowerCase() ?? '';
    for (final HandoverCheckResult r in HandoverCheckResult.values) {
      if (r.key == value) return r;
    }
    return null;
  }
}

/// One answered walk-around item. A [HandoverCheckResult.defect] needs a
/// photo and a note before the handover can be submitted.
final class HandoverCheckEntry {
  const HandoverCheckEntry({
    required this.item,
    required this.result,
    this.note,
    this.photoUrl,
    this.photoLocalPath,
  });

  final HandoverCheckItem item;
  final HandoverCheckResult result;
  final String? note;

  /// Durable `tp-storage://` reference once uploaded.
  final String? photoUrl;

  /// Still-local device path; never written to the server row.
  final String? photoLocalPath;

  bool get isDefect => result == HandoverCheckResult.defect;
  bool get hasPhoto =>
      (photoUrl ?? '').trim().isNotEmpty ||
      (photoLocalPath ?? '').trim().isNotEmpty;
  bool get hasNote => (note ?? '').trim().isNotEmpty;

  HandoverCheckEntry copyWith({
    HandoverCheckResult? result,
    String? note,
    String? photoUrl,
    bool clearPhotoUrl = false,
    String? photoLocalPath,
    bool clearPhotoLocalPath = false,
  }) =>
      HandoverCheckEntry(
        item: item,
        result: result ?? this.result,
        note: note ?? this.note,
        photoUrl: clearPhotoUrl ? null : (photoUrl ?? this.photoUrl),
        photoLocalPath: clearPhotoLocalPath
            ? null
            : (photoLocalPath ?? this.photoLocalPath),
      );

  /// The `checklist[]` entry, the web shape (`key`, `item`, `result`,
  /// `note`, `photo`). The local path is never written.
  Map<String, Object?> toJson() => <String, Object?>{
        'key': item.key,
        'item': item.label,
        'result': result.key,
        'note': hasNote ? note!.trim() : null,
        'photo': photoUrl,
      };

  /// The on-device shape (draft and queue): keeps the local path too.
  Map<String, Object?> toLocalJson() => <String, Object?>{
        ...toJson(),
        'note': note,
        'photoLocalPath': photoLocalPath,
      };

  static HandoverCheckEntry? fromJson(Map<String, Object?> json) {
    final HandoverCheckItem? item =
        HandoverCheckItem.fromKey((json['key'] ?? json['item']) as String?);
    final HandoverCheckResult? result =
        HandoverCheckResult.fromKey(json['result'] as String?);
    if (item == null || result == null) return null;
    return HandoverCheckEntry(
      item: item,
      result: result,
      note: json['note']?.toString(),
      photoUrl: (json['photo'] ?? json['photo_url'])?.toString(),
      photoLocalPath: json['photoLocalPath']?.toString(),
    );
  }

  static List<HandoverCheckEntry> listFromJson(Object? raw) =>
      <HandoverCheckEntry>[
        if (raw is List)
          for (final Object? e in raw)
            if (e is Map)
              if (HandoverCheckEntry.fromJson(e.cast<String, Object?>())
                  case final HandoverCheckEntry entry)
                entry,
      ];
}

/// One piece of equipment counted on the vehicle. [key] is
/// `equipment[].key`, [label] the English name stored in `equipment[].item`.
enum HandoverEquipmentItem {
  fireExtinguisher('fire_extinguisher', 'Fire extinguisher'),
  firstAidKit('first_aid_kit', 'First aid kit'),
  warningTriangle('warning_triangle', 'Warning triangle'),
  jack('jack', 'Jack'),
  spareTyre('spare_tyre', 'Spare tyre'),
  wheelSpanner('wheel_spanner', 'Wheel spanner'),
  keys('keys', 'Keys'),
  fuelCard('fuel_card', 'Fuel card'),
  radioTablet('radio_tablet', 'Radio or tablet');

  const HandoverEquipmentItem(this.key, this.label);
  final String key;
  final String label;

  /// Items counted as a number rather than present / missing.
  bool get isCounted => this == HandoverEquipmentItem.keys;

  /// Items that carry an expiry date.
  bool get hasExpiry => this == HandoverEquipmentItem.fireExtinguisher;

  static HandoverEquipmentItem? fromKey(String? raw) {
    final String value = raw?.trim().toLowerCase() ?? '';
    for (final HandoverEquipmentItem i in HandoverEquipmentItem.values) {
      if (i.key == value) return i;
    }
    return null;
  }
}

final class HandoverEquipmentEntry {
  const HandoverEquipmentEntry({
    required this.item,
    this.present,
    this.count,
    this.expiry,
  });

  final HandoverEquipmentItem item;

  /// Null means "not checked" - never folded into "missing".
  final bool? present;

  /// For [HandoverEquipmentItem.isCounted] items.
  final int? count;

  /// `YYYY-MM-DD`, for [HandoverEquipmentItem.hasExpiry] items.
  final String? expiry;

  /// Same as the web: only an explicit "missing" counts as missing.
  bool get isMissing => present == false;

  /// True when [expiry] is a date before [today].
  bool isExpired(DateTime today) {
    final DateTime? date = DateTime.tryParse(expiry ?? '');
    if (date == null) return false;
    final DateTime day = DateTime(today.year, today.month, today.day);
    return date.isBefore(day);
  }

  HandoverEquipmentEntry copyWith({
    bool? present,
    int? count,
    bool clearCount = false,
    String? expiry,
    bool clearExpiry = false,
  }) =>
      HandoverEquipmentEntry(
        item: item,
        present: present ?? this.present,
        count: clearCount ? null : (count ?? this.count),
        expiry: clearExpiry ? null : (expiry ?? this.expiry),
      );

  Map<String, Object?> toJson() => <String, Object?>{
        'key': item.key,
        'item': item.label,
        'present': present,
        'count': item.isCounted ? count : null,
        'expiry': item.hasExpiry ? expiry : null,
      };

  static HandoverEquipmentEntry? fromJson(Map<String, Object?> json) {
    final HandoverEquipmentItem? item = HandoverEquipmentItem.fromKey(
      (json['key'] ?? json['item']) as String?,
    );
    if (item == null) return null;
    final Object? present = json['present'];
    return HandoverEquipmentEntry(
      item: item,
      present: present is bool ? present : null,
      count: (json['count'] as num?)?.toInt(),
      expiry: json['expiry']?.toString(),
    );
  }

  static List<HandoverEquipmentEntry> listFromJson(Object? raw) =>
      <HandoverEquipmentEntry>[
        if (raw is List)
          for (final Object? e in raw)
            if (e is Map)
              if (HandoverEquipmentEntry.fromJson(e.cast<String, Object?>())
                  case final HandoverEquipmentEntry entry)
                entry,
      ];
}

/// A document carried in the vehicle. [key] is `documents[].key`.
enum HandoverDocumentItem {
  registration('registration', 'Registration (Istimara)'),
  insurance('insurance', 'Insurance'),
  operatingCard('operating_card', 'Operating card'),
  driverCard('driver_card', 'Driver card');

  const HandoverDocumentItem(this.key, this.label);
  final String key;
  final String label;

  static HandoverDocumentItem? fromKey(String? raw) {
    final String value = raw?.trim().toLowerCase() ?? '';
    for (final HandoverDocumentItem i in HandoverDocumentItem.values) {
      if (i.key == value) return i;
    }
    return null;
  }
}

final class HandoverDocumentEntry {
  const HandoverDocumentEntry({required this.item, this.carried});

  final HandoverDocumentItem item;

  /// Null means "not checked".
  final bool? carried;

  /// The web shape: `present` is true when the document is in the vehicle.
  Map<String, Object?> toJson() => <String, Object?>{
        'key': item.key,
        'item': item.label,
        'present': carried,
      };

  static HandoverDocumentEntry? fromJson(Map<String, Object?> json) {
    final HandoverDocumentItem? item = HandoverDocumentItem.fromKey(
      (json['key'] ?? json['item']) as String?,
    );
    if (item == null) return null;
    final Object? carried = json['present'] ?? json['carried'];
    return HandoverDocumentEntry(
      item: item,
      carried: carried is bool ? carried : null,
    );
  }

  static List<HandoverDocumentEntry> listFromJson(Object? raw) =>
      <HandoverDocumentEntry>[
        if (raw is List)
          for (final Object? e in raw)
            if (e is Map)
              if (HandoverDocumentEntry.fromJson(e.cast<String, Object?>())
                  case final HandoverDocumentEntry entry)
                entry,
      ];
}

/// `handover_reports.receiver_decision`.
enum HandoverReceiverDecision {
  pending('pending'),
  accepted('accepted'),
  acceptedWithNotes('accepted_with_notes'),
  refused('refused');

  const HandoverReceiverDecision(this.key);
  final String key;

  static HandoverReceiverDecision? fromKey(String? raw) {
    final String value = raw?.trim().toLowerCase() ?? '';
    for (final HandoverReceiverDecision d in HandoverReceiverDecision.values) {
      if (d.key == value) return d;
    }
    return null;
  }
}

/// Why a receiver decision cannot be sent yet.
enum HandoverReceiptIssue {
  /// Refusing needs a reason (the server CHECK refuses it too).
  missingReason,

  /// Accepting with notes needs the notes.
  missingNote,

  /// The previous handover had open issues the receiver has not ticked.
  openIssuesNotReviewed,

  /// [HandoverReceiverDecision.pending] is not a decision.
  invalidDecision,
}

/// Every reason the receiver's [decision] is not yet valid, in check order.
List<HandoverReceiptIssue> validateReceiverDecision({
  required HandoverReceiverDecision decision,
  String? note,
  bool hasPreviousHandover = false,
  bool reviewedOpenIssues = false,
}) {
  final bool hasNote = (note ?? '').trim().isNotEmpty;
  return <HandoverReceiptIssue>[
    if (decision == HandoverReceiverDecision.pending)
      HandoverReceiptIssue.invalidDecision,
    if (decision == HandoverReceiverDecision.refused && !hasNote)
      HandoverReceiptIssue.missingReason,
    if (decision == HandoverReceiverDecision.acceptedWithNotes && !hasNote)
      HandoverReceiptIssue.missingNote,
    if (hasPreviousHandover && !reviewedOpenIssues)
      HandoverReceiptIssue.openIssuesNotReviewed,
  ];
}

/// The defects a handover reports: every walk-around item marked defect, in
/// the `defects` jsonb shape the server alert reads (`key`, `item`, `note`,
/// `photo`, `source`).
List<Map<String, Object?>> handoverDefectsFrom(
  List<HandoverCheckEntry> checklist,
) =>
    <Map<String, Object?>>[
      for (final HandoverCheckEntry e in checklist)
        if (e.isDefect)
          <String, Object?>{
            'key': e.item.key,
            'item': e.item.label,
            'note': e.hasNote ? e.note!.trim() : null,
            'photo': e.photoUrl,
            'source': 'checklist',
          },
    ];

/// What the last handover of a vehicle left behind, from
/// `get_vehicle_open_handover_issues`.
final class HandoverOpenIssues {
  const HandoverOpenIssues({
    required this.handoverId,
    this.documentNo,
    this.handoverAt,
    this.fromDriver,
    this.toDriver,
    this.shift,
    this.fitToDrive,
    this.defects = const <Map<String, Object?>>[],
    this.damageCount = 0,
    this.damages = const <Map<String, Object?>>[],
    this.odometerKm,
    this.hourMeter,
    this.fuelLevelPct,
    this.notes,
    this.missingEquipment = const <String>[],
  });

  /// Equipment the last driver marked missing (stored labels or keys).
  final List<String> missingEquipment;

  final String handoverId;
  final String? documentNo;
  final DateTime? handoverAt;
  final String? fromDriver;
  final String? toDriver;
  final HandoverShift? shift;
  final bool? fitToDrive;
  final List<Map<String, Object?>> defects;
  final int damageCount;
  final List<Map<String, Object?>> damages;
  final double? odometerKm;
  final double? hourMeter;
  final double? fuelLevelPct;
  final String? notes;

  /// True when there is something the next driver must look at.
  bool get hasIssues =>
      defects.isNotEmpty ||
      damageCount > 0 ||
      missingEquipment.isNotEmpty ||
      fitToDrive == false;

  /// Null for an empty object (`{}`, no earlier handover) or anything that is
  /// not a usable map.
  static HandoverOpenIssues? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final Map<String, Object?> json = raw.cast<String, Object?>();
    final String id = json['handover_id']?.toString().trim() ?? '';
    if (id.isEmpty) return null;
    List<Map<String, Object?>> maps(Object? v) => <Map<String, Object?>>[
          if (v is List)
            for (final Object? e in v)
              if (e is Map) e.cast<String, Object?>(),
        ];
    final Object? fit = json['fit_to_drive'];
    final List<Map<String, Object?>> damages = maps(json['damages']);
    String? text(String key) {
      final String t = json[key]?.toString().trim() ?? '';
      return t.isEmpty ? null : t;
    }

    return HandoverOpenIssues(
      handoverId: id,
      documentNo: text('document_no'),
      handoverAt: DateTime.tryParse(json['handover_at']?.toString() ?? ''),
      fromDriver: text('from_driver'),
      toDriver: text('to_driver'),
      shift: HandoverShift.fromKey(json['shift'] as String?),
      fitToDrive: fit is bool ? fit : null,
      defects: maps(json['defects']),
      damages: damages,
      damageCount: damages.length,
      odometerKm: (json['odometer_km'] as num?)?.toDouble(),
      hourMeter: (json['hour_meter'] as num?)?.toDouble(),
      fuelLevelPct: (json['fuel_level_pct'] as num?)?.toDouble(),
      notes: text('notes'),
      missingEquipment: <String>[
        for (final Map<String, Object?> e in maps(json['equipment']))
          if (e['present'] == false) '${e['key'] ?? e['item']}',
      ],
    );
  }
}

/// True when [current] is a real reading lower than the [previous] one. Such
/// a reading is REFUSED (same as the web `validateMeters`).
bool handoverMeterIsLower({double? current, double? previous}) =>
    current != null && previous != null && current < previous;

/// The odometer jump that only warns (web `meterWarnings`).
const double handoverOdometerJumpWarnKm = 2000;

/// True when the odometer rose by more than [handoverOdometerJumpWarnKm]
/// since the previous handover. A warning, never a block.
bool handoverOdometerJumped({double? current, double? previous}) =>
    current != null &&
    previous != null &&
    current - previous > handoverOdometerJumpWarnKm;

/// Why the meters cannot be accepted, in check order (web `validateMeters`).
enum HandoverMeterIssue {
  invalidNumber,
  odometerLower,
  hourMeterLower,
  fuelOutOfRange,
  adblueOutOfRange,
}

List<HandoverMeterIssue> validateHandoverMeters({
  required String odometerText,
  required String hourMeterText,
  required String fuelText,
  required String adblueText,
  double? previousOdometer,
  double? previousHourMeter,
}) {
  final List<HandoverMeterIssue> issues = <HandoverMeterIssue>[];
  bool bad = false;
  double? read(String text) {
    final String t = text.trim().replaceAll(',', '');
    if (t.isEmpty) return null;
    final double? n = double.tryParse(t);
    if (n == null || n < 0) bad = true;
    return n != null && n >= 0 ? n : null;
  }

  final double? odo = read(odometerText);
  final double? hm = read(hourMeterText);
  final double? fuel = read(fuelText);
  final double? adblue = read(adblueText);
  if (bad) issues.add(HandoverMeterIssue.invalidNumber);
  if (handoverMeterIsLower(current: odo, previous: previousOdometer)) {
    issues.add(HandoverMeterIssue.odometerLower);
  }
  if (handoverMeterIsLower(current: hm, previous: previousHourMeter)) {
    issues.add(HandoverMeterIssue.hourMeterLower);
  }
  if (fuel != null && fuel > 100) issues.add(HandoverMeterIssue.fuelOutOfRange);
  if (adblue != null && adblue > 100) {
    issues.add(HandoverMeterIssue.adblueOutOfRange);
  }
  return issues;
}

/// Why the equipment or documents step is not complete (web
/// `validateEquipment` / `validateDocuments`).
enum HandoverInventoryIssue {
  equipmentUnanswered,
  keysCount,
  documentsUnanswered
}

List<HandoverInventoryIssue> validateHandoverInventory({
  required List<HandoverEquipmentEntry> equipment,
  required List<HandoverDocumentEntry> documents,
}) {
  final Map<HandoverEquipmentItem, HandoverEquipmentEntry> eq =
      <HandoverEquipmentItem, HandoverEquipmentEntry>{
    for (final HandoverEquipmentEntry e in equipment) e.item: e,
  };
  final Map<HandoverDocumentItem, HandoverDocumentEntry> docs =
      <HandoverDocumentItem, HandoverDocumentEntry>{
    for (final HandoverDocumentEntry d in documents) d.item: d,
  };
  return <HandoverInventoryIssue>[
    if (HandoverEquipmentItem.values
        .any((HandoverEquipmentItem i) => eq[i]?.present == null))
      HandoverInventoryIssue.equipmentUnanswered,
    if (eq[HandoverEquipmentItem.keys] case final HandoverEquipmentEntry k
        when k.present == true && (k.count == null || k.count! < 1))
      HandoverInventoryIssue.keysCount,
    if (HandoverDocumentItem.values
        .any((HandoverDocumentItem i) => docs[i]?.carried == null))
      HandoverInventoryIssue.documentsUnanswered,
  ];
}
