/// Lays the spec-driven document models out on A4 with the `pdf` package.
///
/// The models (`charge_document.dart`, `handover_document.dart`) already hold
/// every word and value in spec order; this file only draws them, mirroring
/// the section shapes of the web renderers (`src/lib/driverChargePdf.js`,
/// `src/lib/vehicleHandoverPdf.js`). Like the web, the paper is English: the
/// spec labels are English. The driver notice box and each signed statement
/// are in the driver's language (Arabic and Urdu right to left); the caller
/// passes an Arabic-script fallback font.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:tyre_pulse/core/documents/charge_document.dart';
import 'package:tyre_pulse/core/documents/document_spec_support.dart';
import 'package:tyre_pulse/core/documents/handover_document.dart';

const PdfColor _ink = PdfColor.fromInt(0xFF111827);
const PdfColor _ghost = PdfColor.fromInt(0xFF6B7280);
const PdfColor _silver = PdfColor.fromInt(0xFFD1D5DB);
const PdfColor _offWhite = PdfColor.fromInt(0xFFF8FAFC);
const PdfColor _steel = PdfColor.fromInt(0xFF475569);
const PdfColor _accent = PdfColor.fromInt(0xFF15803D);
const PdfColor _flagInk = PdfColor.fromInt(0xFFB91C1C);
const PdfColor _flagFill = PdfColor.fromInt(0xFFFEF2F2);

/// A signature value as an image widget: a PNG/JPEG `data:` URL or SVG
/// markup. Null when it cannot be drawn.
pw.Widget? signatureImageWidget(
  String? value, {
  double height = 40,
  double? width,
}) {
  final String v = (value ?? '').trim();
  if (v.isEmpty) return null;
  if (v.toLowerCase().startsWith('<svg')) {
    try {
      return pw.SvgImage(svg: v, height: height, width: width);
    } on Object {
      return null;
    }
  }
  final Uri? uri = Uri.tryParse(v);
  final UriData? data = uri?.data;
  if (data == null || !data.mimeType.toLowerCase().startsWith('image/')) {
    return null;
  }
  try {
    final Uint8List bytes = Uint8List.fromList(data.contentAsBytes());
    if (data.mimeType.toLowerCase().contains('svg')) {
      return pw.SvgImage(svg: utf8.decode(bytes), height: height, width: width);
    }
    return pw.Image(pw.MemoryImage(bytes), height: height, width: width);
  } on Object {
    return null;
  }
}

PdfPageFormat _format(Map<String, Object?> page) {
  final double margin =
      ((page['margin'] as num?)?.toDouble() ?? 14) * PdfPageFormat.mm;
  final PdfPageFormat base = PdfPageFormat.a4.copyWith(
    marginLeft: margin,
    marginRight: margin,
    marginTop: margin,
    marginBottom: margin,
  );
  return page['orientation'] == 'landscape' ? base.landscape : base;
}

final RegExp _arabicText =
    RegExp('[\u0600-\u06FF\u0750-\u077F\uFB50-\uFDFF\uFE70-\uFEFF]');

/// How a user-written value is drawn. Arabic-script text (a driver name, a
/// note, a site) goes right to left AND in the Arabic font itself: through
/// the plain fallback list the pdf package draws the letters unjoined, and
/// left to right it draws them as boxes. Everything else is unchanged and
/// left to right; the paper's labels stay English, like the web.
({pw.TextDirection? direction, pw.TextStyle style}) pdfTextRun(
  String text,
  pw.TextStyle style, {
  pw.Font? arabicFont,
}) {
  if (!_arabicText.hasMatch(text)) {
    return (direction: null, style: style);
  }
  return (
    direction: pw.TextDirection.rtl,
    style: arabicFont == null
        ? style
        : style.copyWith(
            font: arabicFont,
            fontNormal: arabicFont,
            fontBold: arabicFont,
            fontItalic: arabicFont,
            fontBoldItalic: arabicFont,
          ),
  );
}

/// A user-written value as a text widget (see [pdfTextRun]).
pw.Text pdfUserText(
  String text,
  pw.TextStyle style, {
  pw.Font? arabicFont,
  int? maxLines,
}) {
  final ({pw.TextDirection? direction, pw.TextStyle style}) run =
      pdfTextRun(text, style, arabicFont: arabicFont);
  return pw.Text(
    run.direction == pw.TextDirection.rtl ? pdfArabicSpaces(text) : text,
    textDirection: run.direction,
    style: run.style,
    maxLines: maxLines,
  );
}

pw.Widget _gridTable(
  List<List<String>> rows, {
  List<String>? head,
  double labelWidth = 0,
  double fontSize = 8,
  Set<int> flagged = const <int>{},
  pw.Font? arabicFont,
  bool rtl = false,
  bool equalColumns = false,
  int flagOffset = 0,
}) {
  final pw.TextStyle body = pw.TextStyle(fontSize: fontSize, color: _ink);
  // A right-to-left paper reads its columns from the right: reverse them.
  if (rtl) {
    rows = <List<String>>[
      for (final List<String> r in rows) r.reversed.toList(),
    ];
    head = head?.reversed.toList();
  }
  final int labelColumn = rtl && rows.isNotEmpty ? rows.first.length - 1 : 0;
  return pw.Table(
    border: pw.TableBorder.all(color: _silver, width: 0.4),
    columnWidths: labelWidth > 0
        ? <int, pw.TableColumnWidth>{
            labelColumn: pw.FixedColumnWidth(labelWidth),
            1 - labelColumn.clamp(0, 1): const pw.FlexColumnWidth(),
          }
        : null,
    defaultColumnWidth: equalColumns
        ? const pw.FlexColumnWidth()
        : const pw.IntrinsicColumnWidth(),
    children: <pw.TableRow>[
      if (head != null)
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: _steel),
          children: <pw.Widget>[
            for (final String h in head)
              pw.Padding(
                padding: const pw.EdgeInsets.all(4),
                child: pw.Text(
                  h,
                  style: pw.TextStyle(
                    fontSize: fontSize,
                    color: PdfColors.white,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      for (int r = 0; r < rows.length; r++)
        pw.TableRow(
          decoration: flagged.contains(r + flagOffset)
              ? const pw.BoxDecoration(color: _flagFill)
              : null,
          children: <pw.Widget>[
            for (int i = 0; i < rows[r].length; i++)
              pw.Padding(
                padding: const pw.EdgeInsets.all(4),
                child: pdfUserText(
                  rows[r][i],
                  labelWidth > 0 && i == labelColumn
                      ? body.copyWith(fontWeight: pw.FontWeight.bold)
                      : (flagged.contains(r + flagOffset)
                          ? body.copyWith(color: _flagInk)
                          : body),
                  arabicFont: arabicFont,
                ),
              ),
          ],
        ),
    ],
  );
}

/// A headed table that never leaves its heading alone at the foot of a page:
/// the heading and the first row move together (a block that cannot split),
/// the remaining rows follow and may break across pages. Equal column widths
/// keep the two parts aligned.
List<pw.Widget> _headedTable(
  List<List<String>> rows, {
  required List<String> head,
  double fontSize = 8,
  Set<int> flagged = const <int>{},
  pw.Font? arabicFont,
  bool rtl = false,
  pw.Widget? lead,
}) {
  final pw.Widget first = _gridTable(
    rows.isEmpty ? rows : rows.sublist(0, 1),
    head: head,
    fontSize: fontSize,
    flagged: flagged,
    arabicFont: arabicFont,
    rtl: rtl,
    equalColumns: true,
  );
  return <pw.Widget>[
    // Inseparable never splits across pages, so the lead (section title), the
    // heading and the first row share a page.
    pw.Inseparable(
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: <pw.Widget>[if (lead != null) lead, first],
      ),
    ),
    if (rows.length > 1)
      _gridTable(
        rows.sublist(1),
        fontSize: fontSize,
        flagged: flagged,
        flagOffset: 1,
        arabicFont: arabicFont,
        rtl: rtl,
        equalColumns: true,
      ),
  ];
}

pw.Widget _title(String text, {double size = 11}) => pw.Padding(
      padding: const pw.EdgeInsets.only(top: 10, bottom: 4),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: size,
          fontWeight: pw.FontWeight.bold,
          color: _ink,
        ),
      ),
    );

/// Text that is Arabic or Urdu is drawn right to left.
pw.TextDirection _dirFor(bool rtl) =>
    rtl ? pw.TextDirection.rtl : pw.TextDirection.ltr;

/// The Driver Charge Notice, laid out like `renderDriverChargePdf`.
/// [photoBytes] maps a photo reference to its image bytes (loaded by the
/// caller); a missing entry prints the spec's "could not be loaded" line.
Future<Uint8List> renderChargeNoticePdf(
  ChargeDocumentModel model, {
  List<pw.Font> fontFallback = const <pw.Font>[],
  Map<String, Uint8List> photoBytes = const <String, Uint8List>{},
}) {
  pw.Widget photoTile(ChargeDocumentPhoto photo, String missing) {
    final Uint8List? bytes = photoBytes[photo.ref];
    pw.Widget image = pw.Text(missing, style: const pw.TextStyle(fontSize: 7));
    if (bytes != null) {
      try {
        image = pw.Image(
          pw.MemoryImage(bytes),
          width: 160,
          height: 120,
          fit: pw.BoxFit.cover,
        );
      } on Object {
        image = pw.Text(missing, style: const pw.TextStyle(fontSize: 7));
      }
    }
    return pw.SizedBox(
      width: 160,
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: <pw.Widget>[
          pw.SizedBox(width: 160, height: 120, child: image),
          pw.Text(photo.caption, style: const pw.TextStyle(fontSize: 7)),
        ],
      ),
    );
  }

  final ChargeDriverNotice notice = model.driverNotice;
  final pw.Document doc = pw.Document(
    title: model.title,
    theme: pw.ThemeData.withFont(fontFallback: fontFallback),
  );
  final String footerText = model.footerLines.join(' ');
  doc.addPage(
    pw.MultiPage(
      pageFormat: _format(model.page),
      footer: (pw.Context context) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: <pw.Widget>[
          pw.Text(
            footerText,
            style: const pw.TextStyle(fontSize: 7, color: _ghost),
          ),
          pw.SizedBox(height: 3),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: <pw.Widget>[
              pw.Text(
                model.documentNumber,
                style: const pw.TextStyle(fontSize: 7),
              ),
              pw.Text(
                model.pageNumber
                    .replaceAll('{page}', '${context.pageNumber}')
                    .replaceAll('{pages}', '${context.pagesCount}'),
                style: const pw.TextStyle(fontSize: 7),
              ),
            ],
          ),
        ],
      ),
      build: (pw.Context context) => <pw.Widget>[
        pw.Text(
          model.title,
          style:
              const pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 4),
        for (final String line in model.headerLines)
          pw.Text(line, style: const pw.TextStyle(fontSize: 9)),
        pw.Container(
          margin: const pw.EdgeInsets.only(top: 8),
          padding: const pw.EdgeInsets.all(6),
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: _accent, width: 0.8),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: <pw.Widget>[
              pw.Text(
                notice.title,
                textDirection: _dirFor(notice.rtl),
                style: const pw.TextStyle(
                  fontSize: 10,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              for (final String line in notice.lines)
                pw.Text(
                  '- $line',
                  textDirection: _dirFor(notice.rtl),
                  style: const pw.TextStyle(fontSize: 9),
                ),
            ],
          ),
        ),
        for (final ChargeDocumentSection s in model.sections) ...<pw.Widget>[
          _title(s.title),
          if (s.type == 'photos')
            s.empty != null
                ? pw.Text(s.empty!, style: const pw.TextStyle(fontSize: 9))
                : pw.Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <pw.Widget>[
                      for (final ChargeDocumentPhoto p in s.photos!)
                        photoTile(p, s.imageMissing ?? ''),
                    ],
                  )
          else if (s.type == 'text')
            pw.Text(s.text ?? '', style: const pw.TextStyle(fontSize: 9))
          else if (s.type == 'fields')
            _gridTable(s.rows ?? const <List<String>>[], labelWidth: 150)
          else if (s.empty != null)
            pw.Text(s.empty!, style: const pw.TextStyle(fontSize: 9))
          else
            _gridTable(
              s.body ?? const <List<String>>[],
              head: s.head,
              fontSize: 7.5,
            ),
        ],
        _title(model.signatureTitle),
        if (model.signatures.isEmpty)
          pw.Text(model.signatureEmpty, style: const pw.TextStyle(fontSize: 9)),
        for (final ChargeDocumentSignature s in model.signatures)
          pw.Container(
            margin: const pw.EdgeInsets.only(top: 6),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: <pw.Widget>[
                pw.Text(
                  s.heading,
                  style: const pw.TextStyle(
                    fontSize: 9,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 2),
                pw.Text(
                  s.statement,
                  textDirection: _dirFor(
                    s.language == 'ar' || s.language == 'ur',
                  ),
                  style: const pw.TextStyle(fontSize: 8),
                ),
                pw.Text(
                  '(${s.statementVersion})',
                  style: const pw.TextStyle(fontSize: 7),
                ),
                pw.SizedBox(height: 4),
                signatureImageWidget(s.image, height: 55, width: 180) ??
                    pw.Text(
                      s.imageMissing,
                      style: const pw.TextStyle(fontSize: 8),
                    ),
                pw.SizedBox(height: 4),
                _gridTable(s.rows, labelWidth: 150, fontSize: 7.5),
              ],
            ),
          ),
      ],
    ),
  );
  return doc.save();
}

/// The Vehicle Handover Authorization, laid out like `exportHandoverPdf`.
/// [verifyOrigin] prefixes the QR target (`https://host`); no QR without it.
/// [photoBytes] maps a photo reference to its image bytes (loaded by the
/// caller); a missing entry prints the spec's "could not load" text.
Future<Uint8List> renderHandoverPdf(
  HandoverDocumentModel model, {
  String? company,
  String? verifyOrigin,
  List<pw.Font> fontFallback = const <pw.Font>[],
  Map<String, Uint8List> photoBytes = const <String, Uint8List>{},
}) {
  final pw.Font? arabic = fontFallback.isEmpty ? null : fontFallback.first;
  // An Arabic or Urdu paper is laid out right to left and set in the Arabic
  // font (which also carries Latin letters and digits for codes and numbers).
  final HandoverI18n tr = model.i18n;
  final bool rtl = tr.rtl;
  final pw.Document doc = pw.Document(
    title: model.title,
    theme: rtl && arabic != null
        ? pw.ThemeData.withFont(
            base: arabic,
            bold: arabic,
            italic: arabic,
            boldItalic: arabic,
            fontFallback: fontFallback,
          )
        : pw.ThemeData.withFont(fontFallback: fontFallback),
  );
  final String? qr = verifyOrigin != null && model.qrTarget != null
      ? '$verifyOrigin${model.qrTarget}'
      : null;

  pw.Widget sectionBar(String title) => pw.Container(
        margin: const pw.EdgeInsets.only(top: 12, bottom: 5),
        padding: rtl
            ? const pw.EdgeInsets.only(right: 6)
            : const pw.EdgeInsets.only(left: 6),
        decoration: pw.BoxDecoration(
          border: rtl
              ? const pw.Border(
                  right: pw.BorderSide(color: _accent, width: 2.5),
                )
              : const pw.Border(
                  left: pw.BorderSide(color: _accent, width: 2.5),
                ),
        ),
        child: pw.Text(
          title,
          style: const pw.TextStyle(
            fontSize: 10.5,
            fontWeight: pw.FontWeight.bold,
            color: _ink,
          ),
        ),
      );

  pw.Widget card(pw.Widget child) => pw.Container(
        width: double.infinity,
        padding: const pw.EdgeInsets.all(6),
        decoration: pw.BoxDecoration(
          color: _offWhite,
          border: pw.Border.all(color: _silver, width: 0.4),
          borderRadius: pw.BorderRadius.circular(4),
        ),
        child: child,
      );

  List<pw.Widget> checks() {
    final HandoverChecks c = model.checks;
    if (c.isEmpty) return const <pw.Widget>[];
    final int half = (c.facts.length / 2).ceil();
    pw.Widget factColumn(List<List<String>> facts) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: <pw.Widget>[
            for (final List<String> f in facts)
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 1.5),
                child: pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: <pw.Widget>[
                    pw.SizedBox(
                      width: 92,
                      child: pw.Text(
                        f[0],
                        style: const pw.TextStyle(fontSize: 7.2, color: _ghost),
                      ),
                    ),
                    pw.Expanded(
                      child: pdfUserText(
                        f[1],
                        arabicFont: arabic,
                        pw.TextStyle(
                          fontSize: 8.2,
                          fontWeight: pw.FontWeight.bold,
                          color: (f[0] == tr.s('Fit to drive') &&
                                      f[1] == tr.s('No')) ||
                                  (f[0] == tr.s('Receiver decision') &&
                                      f[1] == tr.s('Refused'))
                              ? _flagInk
                              : _ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
    return <pw.Widget>[
      sectionBar(tr.s('Handover checks')),
      card(
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: <pw.Widget>[
            pw.Expanded(child: factColumn(c.facts.sublist(0, half))),
            pw.SizedBox(width: 8),
            pw.Expanded(child: factColumn(c.facts.sublist(half))),
          ],
        ),
      ),
      for (final HandoverCheckTable t in c.tables)
        ..._headedTable(
          t.body,
          head: t.head,
          fontSize: 7.6,
          flagged: t.flagged,
          arabicFont: arabic,
          rtl: rtl,
          lead: pw.Padding(
            padding: const pw.EdgeInsets.only(top: 8, bottom: 3),
            child: pw.Text(
              t.title,
              style: const pw.TextStyle(
                fontSize: 8.6,
                fontWeight: pw.FontWeight.bold,
                color: _ink,
              ),
            ),
          ),
        ),
    ];
  }

  List<pw.Widget> section(HandoverDocumentSection s) {
    switch (s.type) {
      case 'fields':
        return <pw.Widget>[
          sectionBar(s.title),
          card(
            _gridTable(
              s.rows,
              labelWidth: 110,
              arabicFont: arabic,
              rtl: rtl,
            ),
          ),
        ];
      case 'tiles':
        return <pw.Widget>[
          sectionBar(s.title),
          pw.Row(
            children: <pw.Widget>[
              for (int i = 0; i < s.rows.length; i++) ...<pw.Widget>[
                if (i > 0) pw.SizedBox(width: 6),
                pw.Expanded(
                  child: card(
                    pw.Column(
                      children: <pw.Widget>[
                        pw.Text(
                          s.rows[i][1],
                          style: const pw.TextStyle(
                            fontSize: 12,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.Text(
                          s.rows[i][0],
                          style: const pw.TextStyle(fontSize: 7),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ];
      case 'damage_views':
        final String marked =
            tr.t('marked', <String, Object?>{'n': s.rows.length});
        final String title = rtl
            ? '${s.title}: $marked'
            : '${s.title}  (${s.rows.length} marked)';
        return <pw.Widget>[
          if (s.rows.isEmpty) ...<pw.Widget>[
            sectionBar(title),
            pw.Text(s.emptyText ?? '', style: const pw.TextStyle(fontSize: 9)),
          ] else
            ..._headedTable(
              s.rows,
              head: s.tableHead,
              fontSize: 8,
              arabicFont: arabic,
              rtl: rtl,
              lead: sectionBar(title),
            ),
        ];
      case 'photos':
        if (s.count == 0) return const <pw.Widget>[];
        final int columns = (s.columns ?? 4).clamp(1, 6);
        const double gap = 6;
        // Half a point spare so rounding never pushes the last cell of a
        // row onto the next line.
        final double cell =
            (_format(model.page).availableWidth - gap * (columns - 1) - 0.5) /
                columns;
        pw.Widget tile(HandoverDocumentPhoto p) {
          final Uint8List? bytes = photoBytes[p.ref];
          pw.Widget image = pw.Center(
            child: pw.Text(
              s.missingText ?? tr.s('Could not load'),
              style: const pw.TextStyle(fontSize: 7, color: _ghost),
            ),
          );
          if (bytes != null) {
            try {
              image = pw.Image(
                pw.MemoryImage(bytes),
                width: cell,
                height: cell * 0.75,
                fit: pw.BoxFit.cover,
              );
            } on Object {
              // Keeps the "could not load" text.
            }
          }
          return pw.SizedBox(
            width: cell,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: <pw.Widget>[
                pw.Container(
                  width: cell,
                  height: cell * 0.75,
                  decoration: pw.BoxDecoration(
                    color: _offWhite,
                    border: pw.Border.all(color: _silver, width: 0.4),
                  ),
                  child: image,
                ),
                pw.SizedBox(height: 2),
                pdfUserText(
                  p.caption,
                  const pw.TextStyle(
                    fontSize: 7.4,
                    color: _ink,
                    fontWeight: pw.FontWeight.bold,
                  ),
                  arabicFont: arabic,
                  maxLines: 2,
                ),
                if (p.time != null)
                  pw.Text(
                    p.time!,
                    style: const pw.TextStyle(fontSize: 6.8, color: _ghost),
                  ),
              ],
            ),
          );
        }

        return <pw.Widget>[
          sectionBar(
            tr.t('photos_count', <String, Object?>{
              'title': s.title,
              'n': s.count,
            }),
          ),
          if (s.photos.isEmpty)
            pw.Text(
              tr.t('photos_in_app', <String, Object?>{'n': s.count}),
              style: const pw.TextStyle(fontSize: 8, color: _ghost),
            )
          else
            pw.Wrap(
              spacing: gap,
              runSpacing: gap,
              children: <pw.Widget>[
                for (final HandoverDocumentPhoto p in s.photos) tile(p),
              ],
            ),
          if (s.count > s.photos.length && s.photos.isNotEmpty)
            pw.Padding(
              padding: const pw.EdgeInsets.only(top: 3),
              child: pw.Text(
                tr.t('photos_more', <String, Object?>{
                  'n': s.count - s.photos.length,
                }),
                style: const pw.TextStyle(fontSize: 7, color: _ghost),
              ),
            ),
        ];
      case 'location':
        return <pw.Widget>[
          sectionBar(s.title),
          card(
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: <pw.Widget>[
                for (int i = 0; i < s.lines.length; i++)
                  i == s.lines.length - 1 && s.link != null
                      ? pw.UrlLink(
                          destination: s.link!,
                          child: pw.Text(
                            s.lines[i],
                            style: const pw.TextStyle(
                              fontSize: 7.5,
                              color: PdfColors.blue800,
                            ),
                          ),
                        )
                      : pw.Text(
                          s.lines[i],
                          style: pw.TextStyle(
                            fontSize: i == 0 ? 8.5 : 7.5,
                            fontWeight: i == 0 ? pw.FontWeight.bold : null,
                          ),
                        ),
              ],
            ),
          ),
        ];
      case 'notes':
        return <pw.Widget>[
          sectionBar(s.title),
          card(
            s.lines.isEmpty
                ? pw.Text(
                    s.emptyText ?? tr.s('No notes recorded.'),
                    style: const pw.TextStyle(fontSize: 7.5, color: _ghost),
                  )
                : pdfUserText(
                    s.lines.join('\n'),
                    const pw.TextStyle(fontSize: 8.2, color: _ink),
                    arabicFont: arabic,
                  ),
          ),
        ];
      case 'consent':
        // The receiving driver's consent, signed with their own signature,
        // name and date (the same data as their signature block).
        if (s.blocks.isEmpty) return const <pw.Widget>[];
        final HandoverSignatureBlock c = s.blocks.first;
        pw.Widget labelled(String label, pw.Widget value) => pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: <pw.Widget>[
                pw.Text(
                  tr.s(label),
                  style: const pw.TextStyle(
                    fontSize: 6.8,
                    color: _ghost,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 1.5),
                value,
              ],
            );
        return <pw.Widget>[
          pw.Inseparable(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: <pw.Widget>[
                sectionBar(s.title),
                card(
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: <pw.Widget>[
                      pdfUserText(
                        s.note ?? '',
                        const pw.TextStyle(fontSize: 8.4, lineSpacing: 2),
                        arabicFont: arabic,
                        maxLines: 6,
                      ),
                      pw.SizedBox(height: 6),
                      pw.Row(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: <pw.Widget>[
                          pw.Expanded(
                            child: labelled(
                              'Signature',
                              pw.Container(
                                height: 40,
                                color: PdfColors.white,
                                alignment: pw.Alignment.center,
                                child: signatureImageWidget(
                                      c.signature,
                                      height: 36,
                                    ) ??
                                    pw.Text(
                                      c.sub,
                                      style: const pw.TextStyle(
                                        fontSize: 7,
                                        color: _ghost,
                                      ),
                                    ),
                              ),
                            ),
                          ),
                          pw.SizedBox(width: 12),
                          pw.Expanded(
                            child: pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              children: <pw.Widget>[
                                labelled(
                                  'Name',
                                  pdfUserText(
                                    c.name ?? tr.s('Not recorded'),
                                    const pw.TextStyle(fontSize: 8.4),
                                    arabicFont: arabic,
                                  ),
                                ),
                                pw.SizedBox(height: 5),
                                labelled(
                                  'Date',
                                  pw.Text(
                                    c.sub,
                                    style: const pw.TextStyle(fontSize: 8.4),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ];
      case 'signatures':
        // The heading never sits alone at a page foot: it moves with the
        // signature cards.
        return <pw.Widget>[
          pw.Inseparable(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: <pw.Widget>[
                sectionBar(s.title),
                if (s.note != null)
                  pw.Text(
                    s.note!,
                    style: const pw.TextStyle(
                      fontSize: 6.8,
                      color: _ghost,
                      fontStyle: pw.FontStyle.italic,
                    ),
                  ),
                pw.SizedBox(height: 4),
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: <pw.Widget>[
                    for (int i = 0; i < s.blocks.length; i++) ...<pw.Widget>[
                      if (i > 0) pw.SizedBox(width: 8),
                      pw.Expanded(
                        child: card(
                          pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: <pw.Widget>[
                              pw.Text(
                                s.blocks[i].title,
                                style: const pw.TextStyle(
                                  fontSize: 8,
                                  fontWeight: pw.FontWeight.bold,
                                ),
                              ),
                              pw.Container(
                                height: 38,
                                margin:
                                    const pw.EdgeInsets.symmetric(vertical: 3),
                                color: PdfColors.white,
                                alignment: pw.Alignment.center,
                                child: signatureImageWidget(
                                      s.blocks[i].signature,
                                      height: 34,
                                    ) ??
                                    pw.Text(
                                      s.blocks[i].sub,
                                      style: const pw.TextStyle(
                                        fontSize: 7,
                                        color: _ghost,
                                      ),
                                    ),
                              ),
                              pdfUserText(
                                s.blocks[i].name ?? tr.s('Not recorded'),
                                const pw.TextStyle(
                                  fontSize: 8,
                                  fontWeight: pw.FontWeight.bold,
                                ),
                                arabicFont: arabic,
                              ),
                              pw.Text(
                                s.blocks[i].sub,
                                style: const pw.TextStyle(
                                  fontSize: 7,
                                  color: _ghost,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ];
    }
    return const <pw.Widget>[];
  }

  doc.addPage(
    pw.MultiPage(
      pageFormat: _format(model.page),
      textDirection: rtl ? pw.TextDirection.rtl : pw.TextDirection.ltr,
      header: (pw.Context context) => pw.Container(
        padding: const pw.EdgeInsets.only(bottom: 4),
        margin: const pw.EdgeInsets.only(bottom: 6),
        decoration: const pw.BoxDecoration(
          border: pw.Border(bottom: pw.BorderSide(color: _accent, width: 1.5)),
        ),
        child: pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: <pw.Widget>[
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: <pw.Widget>[
                pw.Text(
                  model.title,
                  style: const pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                if ((company ?? '').isNotEmpty)
                  pdfUserText(
                    company!,
                    const pw.TextStyle(fontSize: 7.5, color: _ghost),
                    arabicFont: arabic,
                  ),
              ],
            ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: <pw.Widget>[
                for (final String line in model.headerLines)
                  pw.Text(
                    line,
                    style: const pw.TextStyle(fontSize: 7, color: _ghost),
                  ),
                pw.SizedBox(height: 2),
                pw.Text(
                  model.statusWord,
                  style: const pw.TextStyle(
                    fontSize: 7.5,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      footer: (pw.Context context) => pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: <pw.Widget>[
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: <pw.Widget>[
                pw.Row(
                  children: <pw.Widget>[
                    pw.Text(
                      '${model.title}${(company ?? '').isEmpty ? '' : '  |  '}',
                      style: const pw.TextStyle(fontSize: 6.8, color: _ghost),
                    ),
                    if ((company ?? '').isNotEmpty)
                      pdfUserText(
                        company!,
                        const pw.TextStyle(fontSize: 6.8, color: _ghost),
                        arabicFont: arabic,
                      ),
                  ],
                ),
                if (model.lockedNote != null)
                  pw.Text(
                    model.lockedNote!,
                    style: const pw.TextStyle(fontSize: 6.8, color: _ghost),
                  ),
              ],
            ),
          ),
          pw.Text(
            tr.t('page', <String, Object?>{
              'n': context.pageNumber,
              'total': context.pagesCount,
            }),
            style: const pw.TextStyle(fontSize: 6.8, color: _ghost),
          ),
          if (qr != null) ...<pw.Widget>[
            pw.SizedBox(width: 8),
            pw.BarcodeWidget(
              barcode: pw.Barcode.qrCode(),
              data: qr,
              width: 30,
              height: 30,
            ),
            pw.SizedBox(width: 4),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: <pw.Widget>[
                for (final String c in model.qrCaption)
                  pw.Text(
                    c,
                    style: const pw.TextStyle(fontSize: 5.8, color: _ghost),
                  ),
              ],
            ),
          ],
        ],
      ),
      build: (pw.Context context) => <pw.Widget>[
        for (final HandoverDocumentSection s in model.sections) ...<pw.Widget>[
          ...section(s),
          // The full-handover checks follow the condition summary.
          if (s.key == 'condition') ...checks(),
        ],
      ],
    ),
  );
  return doc.save();
}
