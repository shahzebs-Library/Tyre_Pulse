/// Columns that are `NOT NULL` with a server default, per table.
///
/// PostgREST sends an explicit JSON `null` as SQL NULL; a column default only
/// applies when the key is absent. So a payload that carries `null` for one
/// of these columns is refused with 23502 instead of taking the default.
/// [dropNullsForDefaultedColumns] removes those keys so the default applies.
///
/// Read from the live schema (`information_schema.columns`,
/// `is_nullable = 'NO'` with a non-null `column_default`). Columns that are
/// `NOT NULL` with NO default (`accidents.asset_no`, `incident_date`) are not
/// listed: dropping them would not help, and the capture screen requires
/// them.
library;

import 'package:tyre_pulse/core/network/supabase_tables.dart';

const Map<String, Set<String>> notNullDefaultedColumnsByTable =
    <String, Set<String>>{
  SupabaseTables.accidents: <String>{
    'accident_type',
    'case_flags',
    'created_at',
    'departments_involved',
    'documents',
    'id',
    'injuries',
    'injury_count',
    'is_reopened',
    'legal_hold',
    'organisation_id',
    'photos',
    'reopen_count',
    'reopened_flag',
    'severity',
    'site',
    'stage_waivers',
    'status',
    'third_party_involved',
    'total_loss_route',
    'updated_at',
    'videos',
    'vor',
  },
};

/// [payload] without the keys whose value is null for a NOT NULL column of
/// [table] that has a server default. Every other key is kept as is.
Map<String, Object?> dropNullsForDefaultedColumns(
  String table,
  Map<String, Object?> payload,
) {
  final Set<String>? defaulted = notNullDefaultedColumnsByTable[table];
  if (defaulted == null) return payload;
  return <String, Object?>{
    for (final MapEntry<String, Object?> entry in payload.entries)
      if (!(entry.value == null && defaulted.contains(entry.key)))
        entry.key: entry.value,
  };
}
