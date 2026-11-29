import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:tyre_pulse/core/documents/document_pdf.dart';
import 'package:tyre_pulse/core/documents/document_spec_support.dart';
import 'package:tyre_pulse/core/documents/handover_document.dart';

Map<String, Object?> _json(String path) =>
    Map<String, Object?>.from(jsonDecode(File(path).readAsStringSync()) as Map);

final Map<String, Object?> _row = <String, Object?>{
  'id': '1a2b3c4d-0000-0000-0000-000000000001',
  'asset_no': 'TM514',
  'document_no': 'HO-TM514-2026-0042',
  'handover_type': 'shift_change',
  'handover_at': '2026-11-29T09:30:00Z',
  'from_signed_name': 'Imran Khan',
  'to_signed_name': 'بلال أحمد',
  'odometer_km': 152340,
  'condition_rating': 'good',
  'approval_status': 'pending_supervisor',
  'receiver_decision': 'refused',
  'fit_to_drive': false,
  'checklist': <Object?>[
    <String, Object?>{'key': 'horn', 'item': 'Horn', 'result': 'ok'},
  ],
  'from_signed_at': '2026-11-29T09:30:00Z',
  'to_signed_at': '2026-11-29T09:40:00Z',
  'to_signature':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 300 100"><path d="M10 70 C 40 10, 70 90, 100 40 S 160 20, 190 60 S 250 80, 290 30" stroke="#111" stroke-width="4" fill="none"/></svg>',
};

const List<HandoverDocumentPhoto> _photos = <HandoverDocumentPhoto>[
  HandoverDocumentPhoto(
    ref: 'tp-storage://tyre-photos/handover/x/photo_1764408600000.jpg',
    caption: 'Photo 1',
    template: 'photo_n',
    vars: <String, String>{'n': '1'},
  ),
  HandoverDocumentPhoto(
    ref: 'https://example.com/pasted.jpg',
    caption: 'Photo 2',
    template: 'photo_n',
    vars: <String, String>{'n': '2'},
  ),
  HandoverDocumentPhoto(
    ref: 'tp-storage://tyre-photos/handover/x/damage_left_1764408780000.jpg',
    caption: 'Damage mark 1, Left',
    template: 'damage_photo',
    vars: <String, String>{'n': '1', 'side': 'Left'},
  ),
  HandoverDocumentPhoto(
    ref: 'tp-storage://tyre-photos/handover/x/check_mirrors_1764408840000.jpg',
    caption: 'Defect: Mirrors',
    template: 'defect_photo',
    vars: <String, String>{'item': 'Mirrors'},
  ),
];

HandoverDocumentModel _build(String language) => buildHandoverDocument(
      _json('assets/document_specs/handover-authorization.json'),
      _row,
      generatedAt: '2026-11-29T10:00:00Z',
      damageRows: const <List<String>>[
        <String>[
          '1',
          'Left (position not recorded)',
          'Scratch',
          'Minor',
          'خدش',
          '',
        ],
      ],
      now: DateTime.utc(2026, 11, 29),
      utcOffset: Duration.zero,
      photos: _photos,
      language: language,
    );

void main() {
  test('the bundled spec copy is byte for byte the docs spec', () {
    expect(
      File('assets/document_specs/handover-authorization.json')
          .readAsBytesSync(),
      File('../docs/document-specs/handover-authorization.json')
          .readAsBytesSync(),
    );
  });

  test('English is unchanged', () {
    final HandoverDocumentModel m = _build('en');
    expect(m.i18n.rtl, isFalse);
    expect(m.title, 'Vehicle Handover Authorization');
    expect(m.statusWord, 'Awaiting supervisor');
    expect(m.section('details')!.rows.first, <String>['Asset', 'TM514']);
    expect(
      m.checks.tables.first.title,
      'Walk-around checklist (1 OK, 0 defect, 0 N/A)',
    );
  });

  test('Arabic: words from the spec, codes and numbers as written', () {
    final HandoverDocumentModel m = _build('ar');
    expect(m.i18n.rtl, isTrue);
    expect(m.title, pdfArabicSpaces('تفويض تسليم المركبة'));
    expect(m.statusWord, pdfArabicSpaces('بانتظار المشرف'));
    final List<List<String>> rows = m.section('details')!.rows;
    expect(rows.first, <String>[pdfArabicSpaces('الأصل'), 'TM514']);
    expect(
      rows.firstWhere(
        (List<String> r) => r[0] == pdfArabicSpaces('عداد المسافة'),
      )[1],
      pdfArabicSpaces('152,340 كم'),
    );
    expect(
      rows.firstWhere(
        (List<String> r) => r[0] == pdfArabicSpaces('وقت التسليم'),
      )[1],
      '2026-11-29 09:30',
    );
    expect(m.section('damage')!.tableHead.first, pdfArabicSpaces('رقم'));
    expect(m.section('damage')!.rows.first, <String>[
      '1',
      pdfArabicSpaces('يسار، الموضع غير مسجل'),
      pdfArabicSpaces('خدش'),
      pdfArabicSpaces('بسيط'),
      pdfArabicSpaces('خدش'),
      '',
    ]);
    expect(
      m.checks.facts.firstWhere(
        (List<String> f) => f[0] == pdfArabicSpaces('صالحة للقيادة'),
      )[1],
      pdfArabicSpaces('لا'),
    );
    expect(
      m.checks.tables.first.title,
      pdfArabicSpaces('قائمة الفحص الخارجي: 1 سليم، 0 عيب، 0 غير متاح'),
    );
    expect(
      m.section('approval')!.blocks.first.sub,
      pdfArabicSpaces('الفحص: قيد الانتظار'),
    );
  });

  test('each photo prints its own label and the time it was taken', () {
    final List<HandoverDocumentPhoto> en =
        _build('en').section('photos')!.photos;
    expect(en.map((HandoverDocumentPhoto p) => p.caption), <String>[
      'Photo 1',
      'Photo 2',
      'Damage mark 1, Left',
      'Defect: Mirrors',
    ]);
    expect(en[0].time, '2025-11-29 09:30');
    expect(en[1].time, 'Time not recorded');
    final List<HandoverDocumentPhoto> ar =
        _build('ar').section('photos')!.photos;
    expect(ar[2].caption, pdfArabicSpaces('ضرر رقم 1، يسار'));
    expect(ar[3].caption, pdfArabicSpaces('عيب: المرايا'));
  });

  test('the receiving driver consents before the signatures', () {
    final HandoverDocumentModel m = _build('en');
    final List<String> keys =
        m.sections.map((HandoverDocumentSection s) => s.key).toList();
    expect(
      keys.indexOf('consent'),
      lessThan(keys.indexOf('driver_signatures')),
    );
    final HandoverDocumentSection c = m.section('consent')!;
    expect(c.note, contains('traffic fines or penalties'));
    expect(c.blocks.single.name, 'بلال أحمد');
    expect(c.blocks.single.sub, '29 Nov 2026, 09:40');
    expect(c.blocks.single.signature, isNotNull);
    expect(
      _build('ar').section('consent')!.title,
      pdfArabicSpaces('إقرار السائق'),
    );
  });

  test('Urdu renders a right-to-left paper with the Arabic font', () async {
    final HandoverDocumentModel m = _build('ur');
    expect(m.i18n.rtl, isTrue);
    expect(m.title, pdfArabicSpaces('گاڑی کی حوالگی کی اجازت'));
    final pw.Font font = pw.Font.ttf(
      ByteData.sublistView(
        File('assets/fonts/NotoNaskhArabic-Regular.ttf').readAsBytesSync(),
      ),
    );
    final String? sample = Platform.environment['HANDOVER_PHOTO_DIR'];
    final Map<String, Uint8List> photoBytes = sample == null
        ? <String, Uint8List>{}
        : <String, Uint8List>{
            _photos[0].ref: File('$sample/a.jpg').readAsBytesSync(),
            _photos[2].ref: File('$sample/b.jpg').readAsBytesSync(),
            _photos[3].ref: File('$sample/c.jpg').readAsBytesSync(),
          };
    final Uint8List bytes = await renderHandoverPdf(
      m,
      company: 'Green Concrete',
      fontFallback: <pw.Font>[font],
      photoBytes: photoBytes,
    );
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    final String? out = Platform.environment['HANDOVER_PDF_OUT'];
    if (out != null) {
      File(out).writeAsBytesSync(bytes);
      File(out.replaceAll('.pdf', '-ar.pdf')).writeAsBytesSync(
        await renderHandoverPdf(
          _build('ar'),
          company: 'Green Concrete',
          fontFallback: <pw.Font>[font],
          photoBytes: photoBytes,
        ),
      );
      File(out.replaceAll('.pdf', '-en.pdf')).writeAsBytesSync(
        await renderHandoverPdf(
          _build('en'),
          company: 'Green Concrete',
          fontFallback: <pw.Font>[font],
          photoBytes: photoBytes,
        ),
      );
    }
  });
}
