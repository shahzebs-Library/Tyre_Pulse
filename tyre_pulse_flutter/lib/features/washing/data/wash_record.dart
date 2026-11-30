/// Row shape for `wash_records`, decoded once.
///
/// #mirror: `WashRecord` in `mobile/lib/wash.ts`. Column set matches that
/// file's own `WASH_COLS` exactly - AGENTS.md rule 4: never select a wider
/// column list than what is consumed.
library;

/// The two statuses a driver or supervisor picks. Default is the first.
///
/// #mirror: `WASH_STATUS_CHOICES` in `mobile/lib/wash.ts`. These are
/// DB-CHECK vocabulary - stored verbatim in English; only the on-screen
/// label is translated, exactly as `mobile/app/(app)/washing.tsx`'s own
/// comment states for [kWashTypes] below.
const List<String> kWashStatusChoices = <String>['In Progress', 'Completed'];

/// The default status when none is chosen, matching `submitWash`'s own
/// fallback in `mobile/lib/wash.ts`.
const String kWashDefaultStatus = 'In Progress';

/// The status a wash logged on the entry screen is saved with. The screen
/// requires after photos, so the wash is already done when it is logged;
/// the In Progress choice was never used (every live record is Completed)
/// and is no longer offered.
const String kWashLoggedStatus = 'Completed';

/// The wash types the entry screens offer. A wash always covers the whole
/// vehicle, so only Exterior (outside) and Full (outside plus the cabin)
/// are asked; they are the only two values the fleet has recorded. The rest
/// of [kWashTypes] stays valid so older records still read and filter.
const List<String> kWashFormTypes = <String>['Exterior', 'Full'];

/// `wash_records.wash_type` CHECK vocabulary, quickest-first.
///
/// #mirror: `WASH_TYPES` in `mobile/app/(app)/washing.tsx`.
const List<String> kWashTypes = <String>[
  'Exterior',
  'Interior',
  'Full',
  'Engine Bay',
  'Undercarriage',
  'Steam',
  'Waterless',
];

/// One row of `wash_records`.
final class WashRecord {
  const WashRecord({
    required this.id,
    required this.assetNo,
    this.vehicleType,
    this.washDate,
    this.washTime,
    this.washType,
    this.site,
    this.bay,
    this.washedBy,
    this.odometerKm,
    this.status,
    this.notes,
    this.photos,
    this.createdAt,
    this.createdBy,
    this.entryName,
    this.entryUsername,
    this.washDetails,
    this.capturedAt,
    this.verificationStatus,
    this.verifiedBy,
    this.verifiedAt,
    this.verificationNote,
    this.verifiedByName,
    this.nextWashDueDate,
  });

  /// Throws a [FormatException] when the row has no usable `id`, mirroring
  /// `MeterReading.fromRow`'s own choice for the sibling meter-log table.
  factory WashRecord.fromRow(Map<String, dynamic> row) {
    final String id = _stringOrNull(row['id']) ?? '';
    if (id.isEmpty) {
      throw const FormatException('wash_records row has no usable id');
    }
    return WashRecord(
      id: id,
      assetNo: _stringOrNull(row['asset_no']) ?? '',
      vehicleType: _stringOrNull(row['vehicle_type']),
      washDate: _stringOrNull(row['wash_date']),
      washTime: _stringOrNull(row['wash_time']),
      washType: _stringOrNull(row['wash_type']),
      site: _stringOrNull(row['site']),
      bay: _stringOrNull(row['bay']),
      washedBy: _stringOrNull(row['washed_by']),
      odometerKm: _numOrNull(row['odometer_km']),
      status: _stringOrNull(row['status']),
      notes: _stringOrNull(row['notes']),
      photos: _stringListOrNull(row['photos']),
      createdAt: _stringOrNull(row['created_at']),
      createdBy: _stringOrNull(row['created_by']),
      entryName: _stringOrNull(row['entry_name']),
      entryUsername: _stringOrNull(row['entry_username']),
      capturedAt: _stringOrNull(row['captured_at']),
      verificationStatus: _stringOrNull(row['verification_status']),
      verifiedBy: _stringOrNull(row['verified_by']),
      verifiedAt: _stringOrNull(row['verified_at']),
      verificationNote: _stringOrNull(row['verification_note']),
      verifiedByName: _stringOrNull(row['verified_by_name']),
      nextWashDueDate: _stringOrNull(row['next_wash_due']),
      washDetails: row['wash_details'] is Map<String, dynamic>
          ? row['wash_details'] as Map<String, dynamic>
          : null,
    );
  }

  final String id;
  final String assetNo;
  final String? vehicleType;

  /// `YYYY-MM-DD`.
  final String? washDate;

  /// `HH:MM`, local time at the moment the wash was saved.
  final String? washTime;

  final String? washType;
  final String? site;
  final String? bay;
  final String? washedBy;

  /// See `MeterReading.odometerKm` for why this is a plain [num].
  final num? odometerKm;

  final String? status;
  final String? notes;
  final List<String>? photos;
  final String? createdAt;
  final String? createdBy;
  final String? entryName;
  final String? entryUsername;
  final String? capturedAt;
  final Map<String, dynamic>? washDetails;

  /// `pending`, `verified` or `not_required` (a supervisor's own entry).
  /// Null when the database predates supervisor verification.
  final String? verificationStatus;
  final String? verifiedBy;
  final String? verifiedAt;
  final String? verificationNote;

  /// Display name of [verifiedBy], filled by the repository.
  final String? verifiedByName;

  /// The stored `next_wash_due` column (wash date plus 7 days).
  final String? nextWashDueDate;

  /// When this vehicle is next due a wash: the stored column, else the wash
  /// date plus [kWashIntervalDays] computed here, so it shows even before the
  /// column exists.
  String? get nextWashDue {
    if (nextWashDueDate != null) return nextWashDueDate;
    final String? d = washDate;
    if (d == null || d.length < 10) return null;
    final DateTime? parsed = DateTime.tryParse(
      '${d.substring(0, 10)}T00:00:00Z',
    );
    if (parsed == null) return null;
    final DateTime due = parsed.add(const Duration(days: 7));
    String two(int v) => v.toString().padLeft(2, '0');
    return '${due.year}-${two(due.month)}-${two(due.day)}';
  }

  bool get isPendingVerification => verificationStatus == 'pending';

  WashRecord copyWith({String? verifiedByName}) => WashRecord(
        id: id,
        assetNo: assetNo,
        vehicleType: vehicleType,
        washDate: washDate,
        washTime: washTime,
        washType: washType,
        site: site,
        bay: bay,
        washedBy: washedBy,
        odometerKm: odometerKm,
        status: status,
        notes: notes,
        photos: photos,
        createdAt: createdAt,
        createdBy: createdBy,
        entryName: entryName,
        entryUsername: entryUsername,
        washDetails: washDetails,
        capturedAt: capturedAt,
        verificationStatus: verificationStatus,
        verifiedBy: verifiedBy,
        verifiedAt: verifiedAt,
        verificationNote: verificationNote,
        verifiedByName: verifiedByName ?? this.verifiedByName,
        nextWashDueDate: nextWashDueDate,
      );

  @override
  String toString() =>
      'WashRecord(assetNo: $assetNo, washDate: $washDate, washType: $washType)';
}

String? _stringOrNull(Object? raw) {
  if (raw is! String) {
    return null;
  }
  final String trimmed = raw.trim();
  return trimmed.isEmpty ? null : trimmed;
}

num? _numOrNull(Object? raw) {
  if (raw is num) {
    return raw;
  }
  if (raw is String) {
    return num.tryParse(raw.trim());
  }
  return null;
}

List<String>? _stringListOrNull(Object? raw) {
  if (raw is! List) {
    return null;
  }
  final List<String> values = <String>[
    for (final Object? item in raw)
      if (item is String && item.trim().isNotEmpty) item,
  ];
  return values.isEmpty ? null : List<String>.unmodifiable(values);
}
