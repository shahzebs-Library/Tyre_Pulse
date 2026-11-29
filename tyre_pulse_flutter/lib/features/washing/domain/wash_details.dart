import 'package:tyre_pulse/app/localization/tp_localizations.dart';

/// The checklist labels older records carry, for translating them.
const washCheckLabels = <String>[
  'Exterior surfaces',
  'Windows, mirrors and lights',
  'Wheels and wheel arches',
  'Cab interior',
  'Final rinse and visible residue',
];

/// A new wash's details. The checklist is no longer asked for (the web
/// dropped it first; no report reads it), so it is stored empty, which the
/// live CHECK accepts and means "no checklist recorded". Older records keep
/// theirs and the viewer still shows it.
Map<String, dynamic> emptyWashDetails() => <String, dynamic>{
      'version': 1,
      'chemical_status': 'not_recorded',
      'chemicals': <Map<String, dynamic>>[],
      'checklist': <Map<String, dynamic>>[],
    };

List<Map<String, dynamic>> detailItems(
  Map<String, dynamic>? details,
  String key,
) =>
    (details?[key] as List<dynamic>? ?? <dynamic>[])
        .whereType<Map<String, dynamic>>()
        .toList();

bool validWashDetails(Map<String, dynamic> details) {
  final chemicals = detailItems(details, 'chemicals');
  if (details['chemical_status'] == 'used' &&
      (chemicals.isEmpty ||
          chemicals.any((c) => (c['name'] as String? ?? '').trim().isEmpty))) {
    return false;
  }
  return !detailItems(details, 'checklist').any(
    (c) => c['result'] == 'fail' && (c['note'] as String? ?? '').trim().isEmpty,
  );
}

String washCheckLabel(AppLocalizations l, String label) {
  final labels = <String>[
    l.washCheckExterior,
    l.washCheckGlass,
    l.washCheckWheels,
    l.washCheckCab,
    l.washCheckRinse,
  ];
  final index = washCheckLabels.indexOf(label);
  return index < 0 ? label : labels[index];
}

Map<String, String> washResultLabels(AppLocalizations l) => <String, String>{
      'not_checked': l.washNotChecked,
      'pass': l.washChecked,
      'fail': l.washIssueFound,
      'na': l.washNotApplicable,
    };
