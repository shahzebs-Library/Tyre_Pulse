/// Strings for the full vehicle handover (types, shift, previous shift,
/// walk-around, equipment, documents, outcome, receiver decision and sync
/// status), read from one packed ARB catalog (`handoverFullCopyCatalog`).
/// Source lists: `lib/l10n/fragments/handover_full.{en,ar,ur}.json`.
library;

import 'package:flutter/widgets.dart';
import 'package:tyre_pulse/app/localization/tp_localizations.dart';
import 'package:tyre_pulse/features/handover/domain/handover_inspection.dart';
import 'package:tyre_pulse/features/handover/domain/handover_payload.dart';

final class HandoverFullCopy {
  factory HandoverFullCopy.of(BuildContext context) => HandoverFullCopy.parse(
        AppLocalizations.of(context).handoverFullCopyCatalog,
      );

  factory HandoverFullCopy.parse(String catalog) =>
      HandoverFullCopy._(<String, String>{
        for (final String entry in catalog.split('~'))
          if (entry.indexOf('=') > 0)
            entry.substring(0, entry.indexOf('=')):
                entry.substring(entry.indexOf('=') + 1),
      });

  HandoverFullCopy._(this.values);

  final Map<String, String> values;

  String call(String key) => values[key] ?? key;

  String type(HandoverType t) => call('type_${t.key}');
  String typeHint(HandoverType t) => values['hint_${t.key}'] ?? '';
  String shift(HandoverShift s) => call('shift_${s.key}');
  String vehicleClass(HandoverVehicleClass c) => call('class_${c.key}');
  String checkItem(HandoverCheckItem i) => call('ci_${i.key}');

  /// A stored defect item key, or the raw text for something this version
  /// does not model.
  String itemKey(String raw) =>
      values['ci_$raw'] ?? values['eq_$raw'] ?? values['doc_$raw'] ?? raw;
  String checkResult(HandoverCheckResult r) => switch (r) {
        HandoverCheckResult.ok => call('check_ok'),
        HandoverCheckResult.defect => call('check_defect'),
        HandoverCheckResult.notApplicable => call('check_na'),
      };
  String equipment(HandoverEquipmentItem i) => call('eq_${i.key}');
  String document(HandoverDocumentItem i) => call('doc_${i.key}');
  String decision(HandoverReceiverDecision d) => call('decision_${d.key}');

  String stepOf(int index, int total) =>
      call('stepOf').replaceAll('%i%', '$index').replaceAll('%n%', '$total');
  String checkProgress(int done, int total) => call('checkProgress')
      .replaceAll('%d%', '$done')
      .replaceAll('%n%', '$total');
  String checklistFor(String vehicleClass) =>
      call('checklistFor').replaceAll('%c%', vehicleClass);
  String prevBy(String name) => call('prevBy').replaceAll('%name%', name);
  String prevAt(String date) => call('prevAt').replaceAll('%date%', date);
  String prevDamageCount(int n) =>
      call('prevDamageCount').replaceAll('%n%', '$n');
  String meterLower(String value) =>
      call('meterLower').replaceAll('%v%', value);
  String lastReading(String value) =>
      call('lastReading').replaceAll('%v%', value);
  String odometerJump(String km) => call('odometerJump').replaceAll('%v%', km);
  String photosRefused(String asset, int n) => (n == 1
          ? call('photosRefusedOne')
          : call('photosRefused').replaceAll('%n%', '$n'))
      .replaceAll('%a%', asset);
  String photosWaiting(int n) => n == 1
      ? call('photosWaitingOne')
      : call('photosWaiting').replaceAll('%n%', '$n');
  String recordsWaiting(int n) => n == 1
      ? call('recordsWaitingOne')
      : call('recordsWaiting').replaceAll('%n%', '$n');
  String savedPhotosLater(int n) =>
      call('savedPhotosLater').replaceAll('%n%', '$n');
}
