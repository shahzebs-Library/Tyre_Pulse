// The phone handover paper renders offline with the bundled Arabic font: a
// row with English text and a row with Arabic names, notes (the unfit reason)
// and receiver note. Set VERIFY_OUT to a folder to keep the PDFs.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/core/documents/document_share.dart';

final String? _out = Platform.environment['VERIFY_OUT'];

Map<String, Object?> _row({required bool arabic}) => <String, Object?>{
      'id': '43321023-5b2d-422f-bc73-69d0a4874b31',
      'document_no': 'HO-TM01-2026-0001',
      'asset_no': 'TM01',
      'handover_type': 'shift_change',
      'handover_at': '2026-11-29T07:40:00Z',
      'site': 'DEMO YARD',
      'country': 'KSA',
      'odometer_km': 120450,
      'hour_meter': 4310,
      'fuel_level_pct': 60,
      'condition_rating': 'fair',
      'cleanliness': 'clean',
      'shift': 'day',
      'fit_to_drive': false,
      'from_driver': arabic ? 'عمر المغادر' : 'Omar Leaving',
      'to_driver': arabic ? 'علي القادم' : 'Ali Arriving',
      'notes': arabic
          ? 'السيارة غير صالحة للقيادة: انتفاخ في الإطار الأمامي الأيسر'
          : 'Not fit to drive: bulge on the front left tyre.',
      'from_signed_name': arabic ? 'عمر المغادر' : 'Omar Leaving',
      'from_signed_at': '2026-11-29T07:46:32Z',
      'receiver_decision': 'accepted_with_notes',
      'receiver_note':
          arabic ? 'تم القبول مع ملاحظة الإطار' : 'Accepted, tyre noted.',
      'receiver_decided_at': '2026-11-29T07:51:00Z',
      'approval_status': 'pending_supervisor',
      'latitude': 24.7,
      'longitude': 46.7,
      'location_status': 'captured',
    };

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final bool arabic in <bool>[false, true]) {
    test('phone paper renders offline (${arabic ? 'ar' : 'en'})', () async {
      // No fontLoader: the default loader reads the font from the app bundle.
      final Uint8List bytes = await buildHandoverAuthorizationPdf(
        _row(arabic: arabic),
        photoCount: 0,
        damageRows: const <List<String>>[],
        company: 'Demo Fleet Co',
        clock: () => DateTime.utc(2026, 11, 29, 8),
      );
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
      final String? out = _out;
      if (out != null) {
        File('$out/fixed_pdf_${arabic ? 'ar' : 'en'}.pdf')
            .writeAsBytesSync(bytes);
      }
    });
  }
}
