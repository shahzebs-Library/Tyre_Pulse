// The phone handover paper prints the same full-handover sections as the web
// PDF (`handoverCheckSections` in src/lib/vehicleHandoverPdf.js) and embeds
// the handover and defect photos.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:tyre_pulse/core/documents/document_pdf.dart';
import 'package:tyre_pulse/core/documents/handover_document.dart';
import 'package:tyre_pulse/features/handover/domain/handover_approval.dart';
import 'package:tyre_pulse/features/handover/domain/handover_damage_marker.dart';
import 'package:tyre_pulse/features/handover/domain/handover_paper.dart';

Map<String, Object?> _spec() => Map<String, Object?>.from(
      jsonDecode(
        File('assets/document_specs/handover-authorization.json')
            .readAsStringSync(),
      ) as Map,
    );

Map<String, Object?> fullRow() => <String, Object?>{
      'id': '11111111-2222-3333-4444-555555555555',
      'document_no': 'HO-TM514-2026-0007',
      'asset_no': 'TM514',
      'handover_type': 'shift_change',
      'handover_at': '2026-11-28T06:00:00Z',
      'shift': 'night',
      'to_site': null,
      'adblue_pct': 60,
      'fit_to_drive': false,
      'receiver_decision': 'refused',
      'receiver_note': 'Left mirror broken',
      'receiver_decided_at': '2026-11-28T06:30:00Z',
      'previous_handover_id': 'prev',
      'open_issues_reviewed': true,
      'checklist': <Map<String, Object?>>[
        <String, Object?>{'key': 'tyres', 'item': 'Tyres', 'result': 'ok'},
        <String, Object?>{
          'key': 'mirrors',
          'item': 'Mirrors',
          'result': 'defect',
          'note': 'Left mirror broken',
          'photo': 'tp-storage://h/mirror.jpg',
        },
        <String, Object?>{'key': 'drum', 'item': 'Drum', 'result': 'na'},
      ],
      'equipment': <Map<String, Object?>>[
        <String, Object?>{
          'key': 'fire_extinguisher',
          'item': 'Fire extinguisher',
          'present': true,
          'count': null,
          'expiry': '2026-10-01',
        },
        <String, Object?>{
          'key': 'keys',
          'item': 'Keys',
          'present': true,
          'count': 2,
          'expiry': null,
        },
      ],
      'documents': <Map<String, Object?>>[
        <String, Object?>{
          'key': 'registration',
          'item': 'Registration',
          'present': false,
        },
      ],
      'defects': <Map<String, Object?>>[
        <String, Object?>{
          'item': 'Mirrors',
          'note': 'Left mirror broken',
          'photo': 'tp-storage://h/mirror.jpg',
        },
      ],
    };

void main() {
  final DateTime now = DateTime(2026, 11, 28, 12);

  test('checks mirror the web sections and flag what needs attention', () {
    final HandoverChecks c = handoverCheckSections(fullRow(), now: now);
    expect(c.facts.map((List<String> f) => f[0]).toList(), <String>[
      'Shift',
      'Moving to site',
      'AdBlue',
      'Fit to drive',
      'Receiver decision',
      'Receiver note',
      'Decided',
      'Previous open issues',
    ]);
    expect(c.facts[0][1], 'Night');
    expect(c.facts[1][1], 'N/A');
    expect(c.facts[2][1], '60%');
    expect(c.facts[3][1], 'No');
    expect(c.facts[4][1], 'Refused');
    expect(c.facts[7][1], 'Reviewed');

    expect(c.tables.map((HandoverCheckTable t) => t.title).toList(), <String>[
      'Walk-around checklist (1 OK, 1 defect, 1 N/A)',
      'Equipment',
      'Documents',
      'Defects',
    ]);
    final HandoverCheckTable walk = c.tables[0];
    expect(walk.body[1], <String>['Mirrors', 'Defect', 'Left mirror broken']);
    expect(walk.body[2][1], 'Not applicable');
    expect(walk.flagged, <int>{1});
    final HandoverCheckTable eq = c.tables[1];
    expect(eq.body[0], <String>[
      'Fire extinguisher',
      'Yes',
      '',
      '2026-10-01 (expired)',
    ]);
    expect(eq.body[1][2], '2');
    expect(eq.flagged, <int>{0});
    expect(c.tables[2].body.single, <String>['Registration', 'No']);
    expect(c.tables[3].body.single[2], 'Attached');
  });

  test('an expiry is valid through its own day', () {
    expect(handoverExpiryPassed('2026-11-28', now), isFalse);
    expect(handoverExpiryPassed('2026-11-27', now), isTrue);
    expect(handoverExpiryPassed('', now), isFalse);
  });

  test('a row from before the full handover has no checks', () {
    expect(
      handoverCheckSections(<String, Object?>{'asset_no': 'X'}, now: now)
          .isEmpty,
      isTrue,
    );
  });

  test('new handover types print their label, not N/A', () {
    final HandoverDocumentModel m = buildHandoverDocument(
      _spec(),
      fullRow(),
      generatedAt: '2026-11-28T10:00:00Z',
      now: now,
    );
    final List<List<String>> details = m.section('details')!.rows;
    expect(
      details.firstWhere((List<String> r) => r[0] == 'Type')[1],
      'Shift change',
    );
    // Checks are not a spec section, so the web parity keys are unchanged.
    expect(
      m.sections.map((HandoverDocumentSection s) => s.key),
      isNot(contains('checks')),
    );
    expect(m.checks.isEmpty, isFalse);
  });

  test('photos: handover, marks, then defects, without repeats', () {
    final List<HandoverDocumentPhoto> photos = handoverPaperPhotos(
      photos: <String>['tp-storage://h/1.jpg', 'tp-storage://h/1.jpg'],
      marks: const <HandoverDamageMarker>[
        HandoverDamageMarker(
          view: HandoverDamageView.left,
          type: HandoverDamageType.dent,
          level: HandoverDamageLevel.minor,
          photoUrl: 'tp-storage://h/m.jpg',
        ),
      ],
      defects: <Map<String, Object?>>[
        <String, Object?>{'item': 'Mirrors', 'photo': 'tp-storage://h/d.jpg'},
      ],
      checklist: <Map<String, Object?>>[
        <String, Object?>{
          'item': 'Mirrors',
          'result': 'defect',
          'photo': 'tp-storage://h/d.jpg',
        },
      ],
    );
    expect(
        photos.map((HandoverDocumentPhoto p) => p.caption).toList(), <String>[
      'Photo 1',
      'Damage mark 1, Left',
      'Defect: Mirrors',
    ]);
  });

  test('the photos section embeds up to the spec maximum', () {
    final HandoverDocumentModel m = buildHandoverDocument(
      _spec(),
      fullRow(),
      generatedAt: '2026-11-28T10:00:00Z',
      photos: <HandoverDocumentPhoto>[
        for (int i = 0; i < 14; i++)
          HandoverDocumentPhoto(ref: 'r$i', caption: 'Photo ${i + 1}'),
      ],
    );
    final HandoverDocumentSection s = m.section('photos')!;
    expect(s.count, 14);
    expect(s.photos, hasLength(12));
    expect(m.section('condition')!.rows.last[1], '14');
  });

  test('the paper renders with embedded photos and the checks', () async {
    final Uint8List jpeg =
        File('assets/tyre_conditions/good.png').readAsBytesSync();
    final Uint8List bytes = await renderHandoverPdf(
      buildHandoverDocument(
        _spec(),
        fullRow(),
        generatedAt: '2026-11-28T10:00:00Z',
        now: now,
        photos: const <HandoverDocumentPhoto>[
          HandoverDocumentPhoto(ref: 'a', caption: 'Photo 1'),
          HandoverDocumentPhoto(ref: 'missing', caption: 'Photo 2'),
        ],
      ),
      photoBytes: <String, Uint8List>{'a': jpeg},
    );
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    expect(bytes.length, greaterThan(jpeg.length));
  });

  test('Admin, Manager and Director record the receipt for others', () {
    expect(canRecordReceiptForOthers('admin'), isTrue);
    expect(canRecordReceiptForOthers('Manager'), isTrue);
    expect(canRecordReceiptForOthers('director'), isTrue);
    expect(canRecordReceiptForOthers('fleet_supervisor'), isFalse);
    expect(canRecordReceiptForOthers('driver'), isFalse);
    expect(canRecordReceiptForOthers(null), isFalse);
  });

  test('an Arabic table cell runs right to left in the Arabic font', () {
    final pw.Font arabic = pw.Font.times();
    const pw.TextStyle base = pw.TextStyle(fontSize: 8);
    final run = pdfTextRun('خدش على الباب', base, arabicFont: arabic);
    expect(run.direction, pw.TextDirection.rtl);
    expect(run.style.font, same(arabic));
    expect(run.style.fontBold, same(arabic));
    expect(run.style.fontSize, 8);

    final english = pdfTextRun('Door dent', base, arabicFont: arabic);
    expect(english.direction, isNull);
    expect(english.style, same(base));

    final pw.Text cell = pdfUserText('أحمد علي', base, arabicFont: arabic);
    expect(cell.textDirection, pw.TextDirection.rtl);
  });
}
