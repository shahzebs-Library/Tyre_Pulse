/// Builds the spec-driven PDFs and opens the platform share sheet.
///
/// Spec labels are English, like the web. The driver notice box and the signed
/// statements are in the driver's language; Arabic script needs a fallback
/// font, bundled with the app (assets/fonts, SIL Open Font License) so the
/// paper prints offline.
library;

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart' show Printing;
import 'package:tyre_pulse/core/documents/charge_document.dart';
import 'package:tyre_pulse/core/documents/document_pdf.dart';
import 'package:tyre_pulse/core/documents/document_spec_support.dart';
import 'package:tyre_pulse/core/documents/handover_document.dart';

/// The Arabic or Urdu font could not be loaded, so a paper with Arabic-script
/// text (the driver notice or a signed statement) is not produced: printed
/// without the font it would be unreadable boxes. The caller says so.
final class ChargePdfFontUnavailable implements Exception {
  const ChargePdfFontUnavailable();
}

final RegExp _arabicScript =
    RegExp('[\u0600-\u06FF\u0750-\u077F\uFB50-\uFDFF\uFE70-\uFEFF]');

/// True when the paper carries Arabic-script text that needs the font.
bool chargeDocumentNeedsArabicFont(ChargeDocumentModel model) {
  final List<String> texts = <String>[
    model.driverNotice.title,
    ...model.driverNotice.lines,
    for (final ChargeDocumentSignature s in model.signatures) s.statement,
  ];
  return texts.any(_arabicScript.hasMatch);
}

/// Loads every photo at the same time, waiting at most [overall] in total.
/// A photo not ready by then prints as "Photo could not be loaded.".
Future<Map<String, Uint8List>> loadChargePhotos(
  Iterable<String> references,
  ChargePhotoLoader loadPhoto, {
  Duration overall = const Duration(seconds: 25),
}) async {
  final Map<String, Uint8List> photos = <String, Uint8List>{};
  final List<Future<void>> jobs = <Future<void>>[
    for (final String ref in references.toSet())
      () async {
        try {
          final Uint8List? bytes = await loadPhoto(ref);
          if (bytes != null) photos[ref] = bytes;
        } on Object {
          // The paper prints "Photo could not be loaded." for this one.
        }
      }(),
  ];
  try {
    await Future.wait(jobs).timeout(overall);
  } on TimeoutException {
    // Use the photos that arrived in time.
  }
  return Map<String, Uint8List>.of(photos);
}

/// The bundled Noto Naskh Arabic (covers Arabic and Urdu script). Loaded
/// from the app's own assets, never the network, so a phone without signal
/// still prints the driver's language.
const String arabicFontAsset = 'assets/fonts/NotoNaskhArabic-Regular.ttf';

Future<pw.Font>? _arabicFont;

Future<List<pw.Font>> _fallbackFonts() async {
  try {
    final pw.Font arabic = await (_arabicFont ??= rootBundle
        .load(arabicFontAsset)
        .then((ByteData data) => pw.Font.ttf(data)));
    return <pw.Font>[arabic];
  } on Object {
    _arabicFont = null;
    return const <pw.Font>[];
  }
}

/// The bundled fallback fonts, for callers that render a paper themselves.
Future<List<pw.Font>> bundledPdfFallbackFonts() => _fallbackFonts();

String _fileSafe(String value) =>
    value.replaceAll(RegExp(r'[^A-Za-z0-9 _-]'), ' ').trim();

/// Loads one photo's bytes for the PDF. Null when it cannot be loaded; the
/// paper then says so instead of dropping the photo.
typedef ChargePhotoLoader = Future<Uint8List?> Function(String reference);

/// Renders the Driver Charge Notice for a `driver_charge_detail` payload.
/// [language] is the app language, used for the driver notice box when the
/// driver has not signed yet.
Future<Uint8List> buildChargeNoticePdf(
  Map<String, Object?> detail, {
  DateTime Function() clock = DateTime.now,
  String language = 'en',
  ChargePhotoLoader? loadPhoto,
  Future<List<pw.Font>> Function()? fontLoader,
}) async {
  final Map<String, Object?> spec =
      await loadDocumentSpec(DocumentSpecAssets.driverChargeNotice);
  final ChargeDocumentModel model = buildChargeDocument(
    spec,
    detail,
    generatedAt: clock().toUtc().toIso8601String(),
    language: language,
  );
  final Future<List<pw.Font>> fonts = (fontLoader ?? _fallbackFonts)();
  final Map<String, Uint8List> photos = loadPhoto == null
      ? <String, Uint8List>{}
      : await loadChargePhotos(
          <String>[
            for (final ChargeDocumentSection s in model.sections)
              for (final ChargeDocumentPhoto p
                  in s.photos ?? const <ChargeDocumentPhoto>[])
                p.ref,
          ],
          loadPhoto,
        );
  final List<pw.Font> fallback = await fonts;
  if (fallback.isEmpty && chargeDocumentNeedsArabicFont(model)) {
    throw const ChargePdfFontUnavailable();
  }
  return renderChargeNoticePdf(
    model,
    fontFallback: fallback,
    photoBytes: photos,
  );
}

/// Shares the notice. Throws when it cannot be built; the caller says so.
Future<void> shareChargeNoticePdf(
  Map<String, Object?> detail, {
  String language = 'en',
  ChargePhotoLoader? loadPhoto,
}) async {
  final Uint8List bytes = await buildChargeNoticePdf(
    detail,
    language: language,
    loadPhoto: loadPhoto,
  );
  final Object? charge = detail['charge'];
  final String number = charge is Map ? '${charge['charge_no'] ?? ''}' : '';
  await Printing.sharePdf(
    bytes: bytes,
    filename: '${_fileSafe('Driver Charge $number')}.pdf',
  );
}

/// Renders the Vehicle Handover Authorization for one `handover_reports` row.
/// [photos] are embedded as thumbnails; [loadPhoto] fetches their bytes (a
/// photo that does not load prints "Could not load" in its place).
Future<Uint8List> buildHandoverAuthorizationPdf(
  Map<String, Object?> row, {
  required int photoCount,
  required List<List<String>> damageRows,
  List<HandoverDocumentPhoto> photos = const <HandoverDocumentPhoto>[],
  ChargePhotoLoader? loadPhoto,
  String? company,
  String? verifyOrigin,
  DateTime Function() clock = DateTime.now,
  Future<List<pw.Font>> Function()? fontLoader,
  String language = 'en',
}) async {
  final Map<String, Object?> spec =
      await loadDocumentSpec(DocumentSpecAssets.handoverAuthorization);
  final DateTime now = clock();
  final List<pw.Font> fallback = await (fontLoader ?? _fallbackFonts)();
  // An Arabic or Urdu paper needs the Arabic font; without it the paper
  // prints in English rather than as unreadable boxes.
  final HandoverDocumentModel model = buildHandoverDocument(
    spec,
    row,
    generatedAt: now.toUtc().toIso8601String(),
    damageMarkCount: damageRows.length,
    photoCount: photoCount,
    damageRows: damageRows,
    photos: photos,
    now: now,
    language: fallback.isEmpty ? 'en' : language,
  );
  final Future<List<pw.Font>> fonts = Future<List<pw.Font>>.value(fallback);
  final List<String> refs = <String>[
    for (final HandoverDocumentSection s in model.sections)
      for (final HandoverDocumentPhoto p in s.photos) p.ref,
  ];
  final Map<String, Uint8List> bytes = loadPhoto == null || refs.isEmpty
      ? <String, Uint8List>{}
      : await loadChargePhotos(refs, loadPhoto);
  return renderHandoverPdf(
    model,
    company: company,
    verifyOrigin: verifyOrigin,
    fontFallback: await fonts,
    photoBytes: bytes,
  );
}

/// Shares the handover paper. Throws when it cannot be built.
Future<void> shareHandoverAuthorizationPdf(
  Map<String, Object?> row, {
  required int photoCount,
  required List<List<String>> damageRows,
  List<HandoverDocumentPhoto> photos = const <HandoverDocumentPhoto>[],
  ChargePhotoLoader? loadPhoto,
  String? verifyOrigin,
  String language = 'en',
}) async {
  final Uint8List bytes = await buildHandoverAuthorizationPdf(
    row,
    photoCount: photoCount,
    damageRows: damageRows,
    photos: photos,
    loadPhoto: loadPhoto,
    verifyOrigin: verifyOrigin,
    language: language,
  );
  await Printing.sharePdf(
    bytes: bytes,
    filename:
        '${_fileSafe('TyrePulse Vehicle Handover ${row['asset_no'] ?? ''}')}.pdf',
  );
}
