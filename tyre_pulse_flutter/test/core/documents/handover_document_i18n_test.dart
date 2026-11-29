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
};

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

  test('Urdu renders a right-to-left paper with the Arabic font', () async {
    final HandoverDocumentModel m = _build('ur');
    expect(m.i18n.rtl, isTrue);
    expect(m.title, pdfArabicSpaces('گاڑی کی حوالگی کی اجازت'));
    final pw.Font font = pw.Font.ttf(
      ByteData.sublistView(
        File('assets/fonts/NotoNaskhArabic-Regular.ttf').readAsBytesSync(),
      ),
    );
    final Uint8List bytes = await renderHandoverPdf(
      m,
      company: 'Green Concrete',
      fontFallback: <pw.Font>[font],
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
        ),
      );
    }
  });
}
