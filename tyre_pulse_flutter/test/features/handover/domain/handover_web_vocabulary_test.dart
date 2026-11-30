/// Keeps the phone's handover vocabulary identical to the web's shared file
/// `src/lib/handoverChecklist.js`: the same type, shift, checklist,
/// equipment, document and receiver-decision keys, in the same order, and
/// the same English item labels stored next to each key. If either side
/// changes alone, this test fails.
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/features/handover/domain/handover_inspection.dart';
import 'package:tyre_pulse/features/handover/domain/handover_payload.dart';

String _webSource() {
  for (final String path in <String>[
    '../src/lib/handoverChecklist.js',
    'src/lib/handoverChecklist.js',
  ]) {
    final File f = File(path);
    if (f.existsSync()) return f.readAsStringSync();
  }
  fail('Could not find src/lib/handoverChecklist.js from '
      '${Directory.current.path}.');
}

/// The body of `export const NAME = Object.freeze([ ... ])`.
String _block(String source, String name) {
  final RegExp start =
      RegExp('export const $name\\s*=\\s*Object\\.freeze\\(\\[');
  final Match? m = start.firstMatch(source);
  expect(m, isNotNull, reason: 'missing $name in handoverChecklist.js');
  final int end = source.indexOf(']);', m!.end);
  final int alt = source.indexOf('])', m.end);
  return source.substring(m.end, end < 0 ? alt : (alt < end ? alt : end));
}

List<String> _keys(String block) => <String>[
      for (final Match m in RegExp(r"key:\s*'([a-z_]+)'").allMatches(block))
        m.group(1)!,
    ];

List<String> _labels(String block) => <String>[
      for (final Match m in RegExp(r"label:\s*'([^']+)'").allMatches(block))
        m.group(1)!,
    ];

void main() {
  late final String js;
  setUpAll(() => js = _webSource());

  test('handover types, legacy flag and defaults match', () {
    final String types = _block(js, 'HANDOVER_TYPES');
    expect(
      _keys(types),
      HandoverType.values.map((HandoverType t) => t.key).toList()
        ..sort(
          (String a, String b) =>
              _keys(types).indexOf(a).compareTo(_keys(types).indexOf(b)),
        ),
    );
    expect(
      _keys(types).toSet(),
      HandoverType.values.map((HandoverType t) => t.key).toSet(),
    );
    final List<String> offeredOnWeb = <String>[
      for (final String line in types.split('\n'))
        if (line.contains("key: '") && !line.contains('legacy: true'))
          RegExp(r"key:\s*'([a-z_]+)'").firstMatch(line)!.group(1)!,
    ];
    expect(offeredOnWeb, HandoverType.offered.map((HandoverType t) => t.key));
    for (final HandoverType t in HandoverType.values) {
      final String line = types
          .split('\n')
          .firstWhere((String l) => l.contains("key: '${t.key}'"));
      expect(line.contains('needsShift: true'), t.needsShift, reason: t.key);
      expect(line.contains('needsToSite: true'), t.needsToSite, reason: t.key);
      expect(
        line.contains("label: '${t.englishLabel}'"),
        isTrue,
        reason: t.key,
      );
      // legacyTypeFor: a receiving driver is a check-out.
      final bool receives = line.contains("driverParty: 'receiving'");
      if (!t.isLegacy) {
        expect(t.legacyKey, receives ? 'checkout' : 'checkin', reason: t.key);
      }
    }
    expect(js, contains("DEFAULT_HANDOVER_TYPE = 'shift_change'"));
  });

  test('shifts and receiver decisions match', () {
    expect(
      _keys(_block(js, 'SHIFTS')),
      HandoverShift.values.map((HandoverShift s) => s.key),
    );
    expect(
      _keys(_block(js, 'RECEIVER_DECISIONS')),
      HandoverReceiverDecision.values
          .map((HandoverReceiverDecision d) => d.key),
    );
    expect(
      _keys(_block(js, 'CHECK_RESULTS')),
      HandoverCheckResult.values.map((HandoverCheckResult r) => r.key),
    );
  });

  test('checklist items per class match, with the same labels', () {
    final List<String> common = _keys(_block(js, 'COMMON_CHECKS'));
    final List<String> mixer = _keys(_block(js, 'MIXER_CHECKS'));
    final List<String> pump = _keys(_block(js, 'PUMP_CHECKS'));
    expect(common, hasLength(10));
    expect(mixer, hasLength(5));
    expect(pump, hasLength(4));
    List<String> dart(HandoverVehicleClass c) =>
        handoverChecklistFor(c).map((HandoverCheckItem i) => i.key).toList();
    expect(dart(HandoverVehicleClass.general), common);
    expect(dart(HandoverVehicleClass.mixer), <String>[...common, ...mixer]);
    expect(dart(HandoverVehicleClass.pump), <String>[...common, ...pump]);
    final List<String> labels = <String>[
      ..._labels(_block(js, 'COMMON_CHECKS')),
      ..._labels(_block(js, 'MIXER_CHECKS')),
      ..._labels(_block(js, 'PUMP_CHECKS')),
    ];
    expect(
      HandoverCheckItem.values.map((HandoverCheckItem i) => i.label),
      labels,
    );
    expect(_block(js, 'VEHICLE_CLASSES'), contains("'general'"));
  });

  test('equipment and documents match, with the same flags and labels', () {
    final String eq = _block(js, 'EQUIPMENT');
    expect(
      _keys(eq),
      HandoverEquipmentItem.values.map((HandoverEquipmentItem i) => i.key),
    );
    expect(
      _labels(eq),
      HandoverEquipmentItem.values.map((HandoverEquipmentItem i) => i.label),
    );
    for (final HandoverEquipmentItem i in HandoverEquipmentItem.values) {
      final String line =
          eq.split('\n').firstWhere((String l) => l.contains("'${i.key}'"));
      expect(line.contains('hasExpiry: true'), i.hasExpiry, reason: i.key);
      expect(line.contains('counted: true'), i.isCounted, reason: i.key);
    }
    final String docs = _block(js, 'DOCUMENTS');
    expect(
      _keys(docs),
      HandoverDocumentItem.values.map((HandoverDocumentItem i) => i.key),
    );
    expect(
      _labels(docs),
      HandoverDocumentItem.values.map((HandoverDocumentItem i) => i.label),
    );
  });

  test('vehicle class rules and the meter limits match', () {
    expect(js, contains('MIXER|TR-MIXER|TRANSIT'));
    expect(js, contains('PUMP|SPIDER|BOOM|LINE'));
    expect(js, contains('^TM'));
    expect(js, contains('^MP'));
    expect(js, contains('> 2000'));
    expect(handoverOdometerJumpWarnKm, 2000);
    expect(handoverVehicleClassFor('TR-MIXER'), HandoverVehicleClass.mixer);
    expect(handoverVehicleClassFor('SPIDER'), HandoverVehicleClass.pump);
    expect(handoverVehicleClassFor(null, 'TM7'), HandoverVehicleClass.mixer);
    expect(handoverVehicleClassFor(null, 'MP7'), HandoverVehicleClass.pump);
  });
}
