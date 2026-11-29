/// Vehicle Handover Authorization document model, built from
/// `docs/document-specs/handover-authorization.json` and one
/// `handover_reports` row.
///
/// A port of the pure half of `src/lib/vehicleHandoverPdf.js`
/// (`documentNumber`, `formatSpecValue`, `handoverPdfRows`,
/// `signatureBlocks`, the header lines and the tiles) and of
/// `rowLocation` / `formatCoords` / `openStreetMapUrl` in
/// `src/lib/handoverAuthorization.js`. Sections come out in spec order, with
/// the spec's labels; the renderer only draws them.
library;

import 'package:tyre_pulse/core/documents/document_spec_support.dart';

const Map<String, String> _enTemplates = <String, String>{
  'label_value': '{label}: {value}',
  'walkaround': 'Walk-around checklist ({ok} OK, {defect} defect, {na} N/A)',
  'marked': '{n} marked',
  'photos_count': '{title} ({n})',
  'photos_of': '{title} ({shown} of {total})',
  'photo_n': 'Photo {n}',
  'damage_photo': 'Damage mark {n}, {side}',
  'defect_photo': 'Defect: {item}',
  'page': 'Page {n} of {total}',
  'locked': 'Signed record. Content locked at {at}.',
  'within': '{coords} (within {m} m)',
  'captured_at': '{status} at {at}',
  'behalf': '{sub}, {behalf}',
  'position_missing': '{view} (position not recorded)',
  'expired': '{date} (expired)',
  'km': '{n} km',
  'hours': '{n} h',
  'photos_more': '{n} more in the app.',
  'photos_in_app': '{n} attached. Open the handover in the app to view them.',
  'footer': '{title}  |  {company}',
};

/// Arabic and Urdu wording for the handover paper, read from the spec's
/// `i18n` block (keyed by the English text), mirroring
/// `src/lib/handoverPdfI18n.js`. English returns every string unchanged.
final class HandoverI18n {
  const HandoverI18n._(this.lang, this.rtl, this._strings, this._templates);

  /// Reads [spec]'s `i18n` block for [language] (`ar`, `ur`, else English).
  factory HandoverI18n.fromSpec(Map<String, Object?> spec, String language) {
    final String code =
        language.length >= 2 ? language.substring(0, 2) : language;
    final Object? raw = spec['i18n'];
    if (code == 'en' || raw is! Map) {
      return english;
    }
    final Object? rtlList = raw['rtl'];
    final Object? strings = (raw['strings'] as Map?)?[code];
    final Map<Object?, Object?> templates =
        (raw['templates'] as Map?) ?? const <Object?, Object?>{};
    return HandoverI18n._(
      code,
      rtlList is List && rtlList.contains(code),
      <String, String>{
        if (strings is Map)
          for (final MapEntry<Object?, Object?> e in strings.entries)
            '${e.key}': '${e.value}',
      },
      <String, String>{
        ..._enTemplates,
        if (templates['en'] case final Map<Object?, Object?> en)
          for (final MapEntry<Object?, Object?> e in en.entries)
            '${e.key}': '${e.value}',
        if (templates[code] case final Map<Object?, Object?> own)
          for (final MapEntry<Object?, Object?> e in own.entries)
            '${e.key}': '${e.value}',
      },
    );
  }

  static const HandoverI18n english =
      HandoverI18n._('en', false, <String, String>{}, _enTemplates);

  final String lang;

  /// True when the paper is laid out right to left (Arabic, Urdu).
  final bool rtl;
  final Map<String, String> _strings;
  final Map<String, String> _templates;

  /// One label or value; unknown text prints as given.
  String s(String text) =>
      _strings.containsKey(text) ? pdfArabicSpaces(_strings[text]!) : text;

  /// A table column heading ("No" is the number column there).
  String column(String text) => text == 'No' && _strings.containsKey('#No')
      ? pdfArabicSpaces(_strings['#No']!)
      : s(text);

  /// A sentence template with its placeholders filled.
  String t(String key, Map<String, Object?> vars) => _space(
        (_templates[key] ?? key).replaceAllMapped(
          RegExp(r'\{(\w+)\}'),
          (Match m) => vars[m[1]] == null ? m[0]! : '${vars[m[1]]}',
        ),
      );

  String _space(String text) => lang == 'en' ? text : pdfArabicSpaces(text);

  static final RegExp _position = RegExp(r'^(.*) \(position not recorded\)$');
  static final RegExp _expired = RegExp(r'^(.*) \(expired\)$');
  static final RegExp _km = RegExp(r'^(-?[\d,.]+) km$');
  static final RegExp _hours = RegExp(r'^(-?[\d,.]+) h$');

  /// A printed value: labels, km / hours and the "(position not recorded)"
  /// and "(expired)" suffixes translate; codes, numbers, dates and user text
  /// pass through.
  String cell(String text) {
    if (lang == 'en') return text;
    if (_strings.containsKey(text)) return pdfArabicSpaces(_strings[text]!);
    Match? m = _position.firstMatch(text);
    if (m != null) {
      return t('position_missing', <String, Object?>{'view': s(m[1]!)});
    }
    m = _expired.firstMatch(text);
    if (m != null) return t('expired', <String, Object?>{'date': m[1]});
    m = _km.firstMatch(text);
    if (m != null) return t('km', <String, Object?>{'n': m[1]});
    m = _hours.firstMatch(text);
    if (m != null) return t('hours', <String, Object?>{'n': m[1]});
    return text;
  }
}

const List<String> _gbMonths = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sept',
  'Oct',
  'Nov',
  'Dec',
];

/// One photo the paper embeds: its storage reference and its caption.
///
/// [template] and [vars] let the paper print the caption in its own language
/// (`photo_n`, `damage_photo`, `defect_photo` in the spec); [caption] is the
/// English wording. [time] is filled in by the paper from the file name.
final class HandoverDocumentPhoto {
  const HandoverDocumentPhoto({
    required this.ref,
    required this.caption,
    this.template,
    this.vars = const <String, String>{},
    this.time,
  });
  final String ref;
  final String caption;
  final String? template;
  final Map<String, String> vars;
  final String? time;
}

/// When a stored photo was taken, read from its file name: the phone writes
/// `<slot>_<epoch ms>.jpg`, the web `<epoch ms>_<i>_<rand>.jpg`. Null when the
/// name carries no plausible timestamp (a pasted link): never invented.
DateTime? handoverPhotoTakenAt(String ref) {
  final List<String> parts =
      ref.split(RegExp(r'[/?#]')).where((String s) => s.isNotEmpty).toList();
  if (parts.isEmpty) return null;
  final RegExpMatch? m =
      RegExp(r'(?:^|\D)(\d{13})(?:\D|$)').firstMatch(parts.last);
  if (m == null) return null;
  final DateTime d = DateTime.fromMillisecondsSinceEpoch(
    int.parse(m.group(1)!),
    isUtc: true,
  );
  return d.year >= 2020 && d.year <= 2100 ? d : null;
}

/// One table in the handover checks (walk-around, equipment, documents,
/// defects). [flagged] holds body row indexes printed in red.
final class HandoverCheckTable {
  const HandoverCheckTable({
    required this.title,
    required this.head,
    required this.body,
    this.flagged = const <int>{},
  });

  final String title;
  final List<String> head;
  final List<List<String>> body;
  final Set<int> flagged;
}

/// The full-handover checks as pure data, mirroring `handoverCheckSections`
/// in `src/lib/vehicleHandoverPdf.js`. Empty for a row from before the
/// full-handover update (no `receiver_decision` column).
final class HandoverChecks {
  const HandoverChecks({
    this.facts = const <List<String>>[],
    this.tables = const <HandoverCheckTable>[],
  });

  final List<List<String>> facts;
  final List<HandoverCheckTable> tables;

  bool get isEmpty => facts.isEmpty;
}

/// English labels the web paper prints (`src/lib/handoverChecklist.js`).
const Map<String, String> handoverTypeLabels = <String, String>{
  'shift_change': 'Shift change',
  'reassignment': 'Reassignment',
  'to_workshop': 'To workshop',
  'from_workshop': 'From workshop',
  'site_transfer': 'Site transfer',
  'yard_in': 'Yard in',
  'yard_out': 'Yard out',
  'checkout': 'Check-out',
  'checkin': 'Check-in',
};

const Map<String, String> _resultLabels = <String, String>{
  'ok': 'OK',
  'defect': 'Defect',
  'na': 'Not applicable',
};

const Map<String, String> _decisionLabels = <String, String>{
  'pending': 'Waiting for acceptance',
  'accepted': 'Accepted',
  'accepted_with_notes': 'Accepted with notes',
  'refused': 'Refused',
};

String _yesNo(Object? v) => v == true ? 'Yes' : (v == false ? 'No' : 'N/A');

List<Map<String, Object?>> _maps(Object? raw) => <Map<String, Object?>>[
      if (raw is List)
        for (final Object? e in raw)
          if (e is Map) Map<String, Object?>.from(e),
    ];

String _itemName(Map<String, Object?> e) =>
    jsTruthy(e['item']) ? jsString(e['item']) : jsString(e['key'] ?? '');

/// True when an equipment expiry (`YYYY-MM-DD`) is before [now], counting
/// the whole expiry day as still valid (the web `isExpired`).
bool handoverExpiryPassed(Object? expiry, DateTime now) {
  final String s = jsString(expiry ?? '').trim();
  if (s.isEmpty) return false;
  final DateTime? d = DateTime.tryParse(
    '${s.length >= 10 ? s.substring(0, 10) : s}T23:59:59',
  );
  if (d == null) return false;
  return d.isBefore(now);
}

/// The handover checks of [row]. [now] decides which expiries have passed.
HandoverChecks handoverCheckSections(
  Map<String, Object?> row, {
  required DateTime now,
  HandoverI18n i18n = HandoverI18n.english,
}) {
  if (!row.containsKey('receiver_decision')) return const HandoverChecks();
  final String decision = jsTruthy(row['receiver_decision'])
      ? jsString(row['receiver_decision'])
      : 'pending';
  final Object? adblue = row['adblue_pct'];
  final double adblueN = jsNumber(adblue);
  final List<List<String>> facts = <List<String>>[
    <String>[
      'Shift',
      jsTruthy(row['shift'])
          ? (row['shift'] == 'night' ? 'Night' : 'Day')
          : 'N/A',
    ],
    <String>[
      'Moving to site',
      jsTruthy(row['to_site']) ? jsString(row['to_site']) : 'N/A',
    ],
    <String>[
      'AdBlue',
      adblue == null || (adblue is String && adblue.trim().isEmpty)
          ? 'N/A'
          : (adblueN.isFinite ? '${jsString(adblueN)}%' : 'N/A'),
    ],
    <String>['Fit to drive', _yesNo(row['fit_to_drive'])],
    <String>['Receiver decision', _decisionLabels[decision] ?? 'N/A'],
    <String>[
      'Receiver note',
      jsTruthy(row['receiver_note']) ? jsString(row['receiver_note']) : 'N/A',
    ],
    <String>[
      'Decided',
      jsTruthy(row['receiver_decided_at'])
          ? _HandoverFormatter(const <String, Object?>{}, null, rtl: i18n.rtl)
              .when(row['receiver_decided_at'])
          : 'N/A',
    ],
    <String>[
      'Previous open issues',
      jsTruthy(row['previous_handover_id'])
          ? (row['open_issues_reviewed'] == true ? 'Reviewed' : 'Not reviewed')
          : 'No previous handover',
    ],
  ];

  final List<Map<String, Object?>> checklist = _maps(row['checklist']);
  int ok = 0, defect = 0, na = 0;
  for (final Map<String, Object?> c in checklist) {
    switch (c['result']) {
      case 'ok':
        ok++;
      case 'defect':
        defect++;
      case 'na':
        na++;
    }
  }
  final List<Map<String, Object?>> equipment = _maps(row['equipment']);
  final Set<int> expired = <int>{
    for (int i = 0; i < equipment.length; i++)
      if (handoverExpiryPassed(equipment[i]['expiry'], now)) i,
  };
  final List<HandoverCheckTable> tables = <HandoverCheckTable>[
    HandoverCheckTable(
      title: i18n.t('walkaround', <String, Object?>{
        'ok': ok,
        'defect': defect,
        'na': na,
      }),
      head: const <String>['Item', 'Result', 'Note'],
      body: <List<String>>[
        for (final Map<String, Object?> c in checklist)
          <String>[
            _itemName(c),
            _resultLabels[c['result']] ?? 'Not answered',
            jsString(c['note'] ?? ''),
          ],
      ],
      flagged: <int>{
        for (int i = 0; i < checklist.length; i++)
          if (checklist[i]['result'] == 'defect') i,
      },
    ),
    HandoverCheckTable(
      title: 'Equipment',
      head: const <String>['Item', 'Present', 'Count', 'Expiry'],
      body: <List<String>>[
        for (int i = 0; i < equipment.length; i++)
          <String>[
            _itemName(equipment[i]),
            _yesNo(equipment[i]['present']),
            equipment[i]['count'] != null &&
                    jsString(equipment[i]['count']).isNotEmpty
                ? jsString(equipment[i]['count'])
                : '',
            jsTruthy(equipment[i]['expiry'])
                ? '${jsString(equipment[i]['expiry'])}'
                    '${expired.contains(i) ? ' (expired)' : ''}'
                : '',
          ],
      ],
      flagged: <int>{
        ...expired,
        for (int i = 0; i < equipment.length; i++)
          if (equipment[i]['present'] == false) i,
      },
    ),
    HandoverCheckTable(
      title: 'Documents',
      head: const <String>['Document', 'Carried'],
      body: <List<String>>[
        for (final Map<String, Object?> d in _maps(row['documents']))
          <String>[_itemName(d), _yesNo(d['present'])],
      ],
    ),
    HandoverCheckTable(
      title: 'Defects',
      head: const <String>['Item', 'Note', 'Photo'],
      body: <List<String>>[
        for (final Map<String, Object?> d in _maps(row['defects']))
          <String>[
            _itemName(d),
            jsString(d['note'] ?? ''),
            jsTruthy(d['photo']) ? 'Attached' : '',
          ],
      ],
    ),
  ].where((HandoverCheckTable t) => t.body.isNotEmpty).toList();
  if (i18n.lang == 'en') return HandoverChecks(facts: facts, tables: tables);
  return HandoverChecks(
    facts: <List<String>>[
      for (final List<String> f in facts)
        <String>[i18n.s(f[0]), i18n.cell(f[1])],
    ],
    tables: <HandoverCheckTable>[
      for (final HandoverCheckTable t in tables)
        HandoverCheckTable(
          title: i18n.s(t.title),
          head: <String>[for (final String h in t.head) i18n.column(h)],
          body: <List<String>>[
            for (final List<String> r in t.body)
              <String>[for (final String c in r) i18n.cell(c)],
          ],
          flagged: t.flagged,
        ),
    ],
  );
}

/// One damage mark as printed in the damage table.
final class HandoverDocumentMark {
  const HandoverDocumentMark(this.cells);
  final List<String> cells;
}

/// One signature block (title, captured mark, printed name, sub line).
final class HandoverSignatureBlock {
  const HandoverSignatureBlock({
    required this.title,
    required this.signature,
    required this.name,
    required this.sub,
  });

  final String title;
  final String? signature;
  final String? name;
  final String sub;

  Map<String, Object?> toJson() => <String, Object?>{
        'title': title,
        'signature': signature,
        'name': name,
        'sub': sub,
      };
}

/// One section in spec order. Only the members of its [type] are set.
final class HandoverDocumentSection {
  const HandoverDocumentSection({
    required this.key,
    required this.type,
    required this.title,
    this.rows = const <List<String>>[],
    this.note,
    this.blocks = const <HandoverSignatureBlock>[],
    this.lines = const <String>[],
    this.link,
    this.tableHead = const <String>[],
    this.emptyText,
    this.max,
    this.columns,
    this.missingText,
    this.count = 0,
    this.photos = const <HandoverDocumentPhoto>[],
  });

  final String key;
  final String type;
  final String title;

  /// fields / tiles: label and value pairs. damage_views: table rows.
  final List<List<String>> rows;
  final String? note;
  final List<HandoverSignatureBlock> blocks;

  /// location: printed lines. notes: the recorded text (empty when none).
  final List<String> lines;

  /// location: map link, null when no reading.
  final String? link;
  final List<String> tableHead;
  final String? emptyText;
  final int? max;
  final int? columns;
  final String? missingText;

  /// photos: number of attached photo references.
  final int count;

  /// photos: the references to embed, in print order.
  final List<HandoverDocumentPhoto> photos;
}

final class HandoverDocumentModel {
  const HandoverDocumentModel({
    required this.title,
    required this.documentNumber,
    required this.headerLines,
    required this.statusWord,
    required this.statusTone,
    required this.sections,
    required this.lockedNote,
    required this.qrTarget,
    required this.qrCaption,
    required this.page,
    required this.fileName,
    this.checks = const HandoverChecks(),
    this.i18n = HandoverI18n.english,
  });

  /// The paper's language: its words for the renderer's own lines and
  /// whether the page is laid out right to left.
  final HandoverI18n i18n;

  /// The full-handover checks, printed after the condition summary (as the
  /// web does). Not a spec section, so the parity section keys are unchanged.
  final HandoverChecks checks;

  final String title;
  final String documentNumber;
  final List<String> headerLines;
  final String statusWord;
  final String statusTone;
  final List<HandoverDocumentSection> sections;
  final String? lockedNote;

  /// `/handovers?view=<id>` path; the renderer prefixes the web origin.
  final String? qrTarget;
  final List<String> qrCaption;
  final Map<String, Object?> page;
  final String fileName;

  HandoverDocumentSection? section(String key) {
    for (final HandoverDocumentSection s in sections) {
      if (s.key == key) return s;
    }
    return null;
  }

  /// The parts the web exposes as pure functions, for the parity fixture.
  Map<String, Object?> toParityJson() {
    final HandoverDocumentSection? details = section('details');
    return <String, Object?>{
      'documentNumber': documentNumber,
      'headerLines': headerLines,
      'statusWord': statusWord,
      'detailRows': <List<String>>[
        for (final List<String> r in details?.rows ?? const <List<String>>[])
          if (r[0] != i18n.s(_statusLabel)) r,
      ],
      'tiles': section('condition')?.rows ?? const <List<String>>[],
      'location': section('location')?.lines ?? const <String>[],
      'locationLink': section('location')?.link,
      'driverSignatures': <Map<String, Object?>>[
        for (final HandoverSignatureBlock b
            in section('driver_signatures')?.blocks ??
                const <HandoverSignatureBlock>[])
          b.toJson(),
      ],
      'approval': <Map<String, Object?>>[
        for (final HandoverSignatureBlock b
            in section('approval')?.blocks ?? const <HandoverSignatureBlock>[])
          b.toJson(),
      ],
      'lockedNote': lockedNote,
      'sectionKeys': <String>[for (final s in sections) s.key],
    };
  }
}

const String _statusLabel = 'Sign-off status';

/// The printed document number: the server number, else the legacy
/// `HND-<first 8 hex>` fallback.
String handoverDocumentNumber(Map<String, Object?> row) {
  final Object? number = row['document_no'];
  if (jsTruthy(number)) return jsString(number);
  final String hex = jsString(row['id'] ?? '').replaceAll('-', '');
  final String head =
      (hex.length > 8 ? hex.substring(0, 8) : hex).toUpperCase();
  return 'HND-${head.isEmpty ? 'DRAFT' : head}';
}

/// A finite location on the row, or null.
({double lat, double lng, double? accuracy})? handoverRowLocation(
  Map<String, Object?> row,
) {
  if (row['latitude'] == null || row['longitude'] == null) return null;
  final double lat = jsNumber(row['latitude']);
  final double lng = jsNumber(row['longitude']);
  if (!lat.isFinite || !lng.isFinite) return null;
  if (lat < -90 || lat > 90 || lng < -180 || lng > 180) return null;
  final double acc = jsNumber(row['location_accuracy_m']);
  return (
    lat: lat,
    lng: lng,
    accuracy: row['location_accuracy_m'] != null && acc.isFinite ? acc : null,
  );
}

/// `https://www.openstreetmap.org/?mlat=..&mlon=..#map=17/../..`
String handoverMapUrl(double lat, double lng, {int zoom = 17}) {
  final String la = jsToFixed(lat, 6);
  final String lo = jsToFixed(lng, 6);
  return 'https://www.openstreetmap.org/?mlat=$la&mlon=$lo#map=$zoom/$la/$lo';
}

/// Builds the paper. [damageRows] are the printed damage table rows (the
/// caller numbers the marks with its own vocabulary); [photoCount] the number
/// of attached photo references.
HandoverDocumentModel buildHandoverDocument(
  Map<String, Object?> spec,
  Map<String, Object?> row, {
  required String generatedAt,
  int damageMarkCount = 0,
  int photoCount = 0,
  List<List<String>> damageRows = const <List<String>>[],
  List<HandoverDocumentPhoto> photos = const <HandoverDocumentPhoto>[],
  DateTime? now,
  Duration? utcOffset,
  String language = 'en',
}) {
  final HandoverI18n i18n = HandoverI18n.fromSpec(spec, language);
  final int attached = photoCount == 0 ? photos.length : photoCount;
  final _HandoverFormatter f =
      _HandoverFormatter(spec, utcOffset, rtl: i18n.rtl);
  final String number = handoverDocumentNumber(row);
  final Map<String, Object?> ctx = <String, Object?>{
    'document_no': number,
    'generated_at': generatedAt,
    'damage_mark_count': '$damageMarkCount',
    'photo_count': '$attached',
  };
  final Map<String, Object?> header =
      Map<String, Object?>.from(spec['header']! as Map);
  final List<String> headerLines = <String>[
    for (final Object? raw in header['right_lines']! as List)
      () {
        final Map<String, Object?> line =
            Map<String, Object?>.from(raw! as Map);
        return i18n.t('label_value', <String, Object?>{
          'label': i18n.s('${line['label']}'),
          'value': i18n.cell(
            f.value(line['format'] as String?, f.field(row, line, ctx)),
          ),
        });
      }(),
  ];
  final Map<String, Object?> statusWords =
      Map<String, Object?>.from(spec['status_words']! as Map);
  final Object? status =
      statusWords[jsString(row['approval_status'] ?? '').toLowerCase()];
  final String statusWord =
      i18n.s(status is Map ? '${status['word']}' : 'No sign-off');
  final String statusTone = status is Map ? '${status['tone']}' : 'none';

  final List<HandoverDocumentSection> sections = <HandoverDocumentSection>[];
  for (final Object? raw in spec['sections']! as List) {
    final Map<String, Object?> s = Map<String, Object?>.from(raw! as Map);
    final String key = '${s['key']}';
    final String type = '${s['type']}';
    final String title = i18n.s('${s['title']}');
    switch (type) {
      case 'fields':
        sections.add(
          HandoverDocumentSection(
            key: key,
            type: type,
            title: title,
            rows: <List<String>>[
              for (final Object? fld in s['fields']! as List)
                () {
                  final Map<String, Object?> field =
                      Map<String, Object?>.from(fld! as Map);
                  return <String>[
                    i18n.s('${field['label']}'),
                    i18n.cell(
                      f.value(
                        field['format'] as String?,
                        f.field(row, field, ctx),
                      ),
                    ),
                  ];
                }(),
            ],
          ),
        );
      case 'tiles':
        sections.add(
          HandoverDocumentSection(
            key: key,
            type: type,
            title: title,
            rows: <List<String>>[
              for (final Object? t in s['tiles']! as List)
                () {
                  final Map<String, Object?> tile =
                      Map<String, Object?>.from(t! as Map);
                  return <String>[
                    i18n.s('${tile['label']}'),
                    i18n.cell(
                      f.value(
                        tile['format'] as String?,
                        f.field(row, tile, ctx),
                      ),
                    ),
                  ];
                }(),
            ],
          ),
        );
      case 'damage_views':
        sections.add(
          HandoverDocumentSection(
            key: key,
            type: type,
            title: title,
            // The note column (index 4) is the user's own text.
            rows: <List<String>>[
              for (final List<String> r in damageRows)
                <String>[
                  for (int i = 0; i < r.length; i++)
                    i == 4 ? r[i] : i18n.cell(r[i]),
                ],
            ],
            tableHead: <String>[
              for (final Object? c in s['table_columns']! as List)
                i18n.column('$c'),
            ],
            emptyText: i18n.s('${s['empty_text']}'),
          ),
        );
      case 'photos':
        sections.add(
          HandoverDocumentSection(
            key: key,
            type: type,
            title: title,
            max: (s['max'] as num?)?.toInt(),
            columns: (s['columns'] as num?)?.toInt(),
            missingText: s['missing_text'] == null
                ? null
                : i18n.s('${s['missing_text']}'),
            count: attached,
            photos: <HandoverDocumentPhoto>[
              for (final HandoverDocumentPhoto p in photos)
                if (p.ref.trim().isNotEmpty)
                  HandoverDocumentPhoto(
                    ref: p.ref,
                    caption: p.template == null
                        ? i18n.s(p.caption)
                        : i18n.t(p.template!, <String, Object?>{
                            for (final MapEntry<String, String> e
                                in p.vars.entries)
                              e.key:
                                  e.key == 'n' ? e.value : i18n.cell(e.value),
                          }),
                    time: () {
                      final DateTime? at = handoverPhotoTakenAt(p.ref);
                      return at == null
                          ? i18n.s('Time not recorded')
                          : f.numeric(at);
                    }(),
                  ),
            ].take((s['max'] as num?)?.toInt() ?? 12).toList(),
          ),
        );
      case 'location':
        final Map<String, Object?> statusText =
            Map<String, Object?>.from(s['status_text']! as Map);
        final loc = handoverRowLocation(row);
        final List<String> lines = <String>[];
        String? link;
        if (loc != null) {
          final String coords =
              '${jsToFixed(loc.lat, 5)}, ${jsToFixed(loc.lng, 5)}';
          lines
            ..add(
              loc.accuracy != null
                  ? i18n.t('within', <String, Object?>{
                      'coords': coords,
                      'm': loc.accuracy!.round(),
                    })
                  : coords,
            )
            ..add(
              jsTruthy(row['location_captured_at'])
                  ? i18n.t('captured_at', <String, Object?>{
                      'status': i18n.s('${statusText['captured']}'),
                      'at': f.when(row['location_captured_at']),
                    })
                  : i18n.s('${statusText['captured']}'),
            );
          link = handoverMapUrl(loc.lat, loc.lng);
          lines.add(link);
        } else {
          final Object? text = statusText[jsString(row['location_status'])];
          lines.add(i18n.s(jsTruthy(text) ? '$text' : 'No location recorded'));
        }
        sections.add(
          HandoverDocumentSection(
            key: key,
            type: type,
            title: title,
            lines: lines,
            link: link,
          ),
        );
      case 'notes':
        final String text =
            jsString(row['${s['column'] ?? 'notes'}'] ?? '').trim();
        sections.add(
          HandoverDocumentSection(
            key: key,
            type: type,
            title: title,
            note: s['note'] == null ? null : i18n.s('${s['note']}'),
            lines: <String>[if (text.isNotEmpty) text],
            emptyText: i18n.s('${s['empty_text'] ?? 'No notes recorded.'}'),
          ),
        );
      case 'consent':
        final Map<String, Object?> block =
            Map<String, Object?>.from(s['block']! as Map);
        final HandoverSignatureBlock signer = _signatureBlocks(
          f,
          row,
          <String, Object?>{
            'blocks': <Object?>[block],
            'legacy_block': s['legacy_block'],
          },
          i18n,
        ).first;
        final Object? at = block['at'] == null ? null : row['${block['at']}'];
        sections.add(
          HandoverDocumentSection(
            key: key,
            type: type,
            title: title,
            note: i18n.s('${s['text']}'),
            blocks: <HandoverSignatureBlock>[
              HandoverSignatureBlock(
                title: signer.title,
                signature: signer.signature,
                name: signer.name,
                sub: jsTruthy(at)
                    ? f.when(at)
                    : i18n.s('${block['pending_text'] ?? 'Not signed'}'),
              ),
            ],
          ),
        );
      case 'signatures':
        sections.add(
          HandoverDocumentSection(
            key: key,
            type: type,
            title: title,
            note: s['note'] == null ? null : i18n.s('${s['note']}'),
            blocks: _signatureBlocks(f, row, s, i18n),
          ),
        );
    }
  }

  final Map<String, Object?> footer =
      Map<String, Object?>.from(spec['footer']! as Map);
  final Map<String, Object?> qr =
      Map<String, Object?>.from(footer['qr']! as Map);
  final String id = jsString(row['id'] ?? '');
  return HandoverDocumentModel(
    title: i18n.s('${spec['title']}'),
    documentNumber: number,
    headerLines: headerLines,
    statusWord: statusWord,
    statusTone: statusTone,
    sections: sections,
    lockedNote: jsTruthy(row['frozen_at'])
        ? i18n.t('locked', <String, Object?>{'at': f.when(row['frozen_at'])})
        : null,
    qrTarget: id.isEmpty ? null : '/handovers?view=${Uri.encodeComponent(id)}',
    qrCaption: <String>[
      for (final Object? c in qr['caption']! as List) i18n.s('$c'),
    ],
    page: Map<String, Object?>.from(spec['page']! as Map),
    fileName: '${spec['file_name']}',
    checks: handoverCheckSections(
      row,
      now: now ?? parseSpecDate(generatedAt) ?? DateTime.now(),
      i18n: i18n,
    ),
    i18n: i18n,
  );
}

List<HandoverSignatureBlock> _signatureBlocks(
  _HandoverFormatter f,
  Map<String, Object?> row,
  Map<String, Object?> section,
  HandoverI18n i18n,
) {
  final bool legacy = section['legacy_block'] != null &&
      !jsTruthy(row['from_signature']) &&
      !jsTruthy(row['to_signature']) &&
      jsTruthy(row['signature_url']);
  final List<Object?> blocks = legacy
      ? <Object?>[section['legacy_block']]
      : section['blocks']! as List<Object?>;
  return <HandoverSignatureBlock>[
    for (final Object? raw in blocks)
      () {
        final Map<String, Object?> b = Map<String, Object?>.from(raw! as Map);
        final Object? signature = row['${b['signature']}'];
        final Object? at = b['at'] != null ? row['${b['at']}'] : null;
        final Object? named = b['name'] != null ? row['${b['name']}'] : null;
        final Object? fallback =
            b['name_fallback'] != null ? row['${b['name_fallback']}'] : null;
        final String? name = !f.blank(named) && jsTruthy(named)
            ? jsString(named)
            : (jsTruthy(fallback) ? jsString(fallback) : null);
        String sub = jsTruthy(at)
            ? i18n.t('label_value', <String, Object?>{
                'label': i18n.s('${b['at_label'] ?? 'Signed'}'),
                'value': f.when(at),
              })
            : i18n.s(
                jsTruthy(signature)
                    ? 'Signed'
                    : '${b['pending_text'] ?? 'Not signed'}',
              );
        // An on-behalf signature says so on the paper, not only in the data.
        if (jsTruthy(signature) &&
            b['behalf'] != null &&
            row['${b['behalf']}'] == true) {
          sub = i18n.t('behalf', <String, Object?>{
            'sub': sub,
            'behalf': i18n.s(
              jsTruthy(b['behalf_text'])
                  ? '${b['behalf_text']}'
                  : 'signed on behalf',
            ),
          });
        }
        return HandoverSignatureBlock(
          title: i18n.s('${b['title']}'),
          signature: jsTruthy(signature) ? jsString(signature) : null,
          name: name,
          sub: sub,
        );
      }(),
  ];
}

final class _HandoverFormatter {
  _HandoverFormatter(this.spec, this.utcOffset, {this.rtl = false});

  final Map<String, Object?> spec;
  final Duration? utcOffset;

  /// A right-to-left paper prints dates as numbers only (`2026-11-29 12:30`)
  /// so each value stays one left-to-right run.
  final bool rtl;

  bool blank(Object? v) => v == null || (v is String && v.trim().isEmpty);

  Object? field(
    Map<String, Object?> row,
    Map<String, Object?> field,
    Map<String, Object?> ctx,
  ) {
    if (field['source'] != null) return ctx['${field['source']}'];
    final Object? v = row['${field['column']}'];
    if (blank(v) && field['fallback_column'] != null) {
      return row['${field['fallback_column']}'];
    }
    return v;
  }

  /// en-GB medium date and short time: `5 Jan 2026, 14:20`.
  String when(Object? v) {
    final DateTime? instant = jsTruthy(v) ? parseSpecDate(v) : null;
    if (instant == null) return 'N/A';
    final (DateTime d, _) = specWallClock(instant, utcOffset);
    if (rtl) {
      return '${d.year}-${twoDigits(d.month)}-${twoDigits(d.day)} '
          '${twoDigits(d.hour)}:${twoDigits(d.minute)}';
    }
    return '${d.day} ${_gbMonths[d.month - 1]} ${d.year}, '
        '${twoDigits(d.hour)}:${twoDigits(d.minute)}';
  }

  /// `YYYY-MM-DD HH:mm` on the paper's clock, in any language (photo times).
  String numeric(DateTime instant) {
    final (DateTime d, _) = specWallClock(instant, utcOffset);
    return '${d.year}-${twoDigits(d.month)}-${twoDigits(d.day)} '
        '${twoDigits(d.hour)}:${twoDigits(d.minute)}';
  }

  /// `YYYY-MM-DD` in local time; a bare date is local midnight.
  String date(Object? v) {
    final String s = jsString(v);
    final DateTime? instant =
        s.length == 10 ? DateTime.tryParse('${s}T00:00:00') : parseSpecDate(v);
    if (instant == null) return s.length > 10 ? s.substring(0, 10) : s;
    final DateTime d =
        s.length == 10 ? instant : specWallClock(instant, utcOffset).$1;
    return '${d.year}-${twoDigits(d.month)}-${twoDigits(d.day)}';
  }

  String value(String? format, Object? v) {
    if (blank(v)) return 'N/A';
    switch (format) {
      case 'date':
        return date(v);
      case 'datetime':
        return when(v);
      case 'km':
        final double n = jsNumber(v);
        return n.isFinite ? '${enUsNumber(n)} km' : 'N/A';
      case 'hours':
        final double n = jsNumber(v);
        return n.isFinite ? '${enUsNumber(n)} h' : 'N/A';
      case 'percent':
        final double n = jsNumber(v);
        return n.isFinite ? '${jsString(n)}%' : 'N/A';
      case 'capitalize':
        final String s = jsString(v);
        return s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';
      case 'handover_type':
        final Object? label =
            ((spec['formats']! as Map)['handover_type'] as Map)[jsString(v)];
        if (jsTruthy(label)) return '$label';
        return handoverTypeLabels[jsString(v)] ?? 'N/A';
      case 'status_pill':
        final Object? meta =
            (spec['status_words']! as Map)[jsString(v).toLowerCase()];
        return meta is Map ? '${meta['word']}' : 'No sign-off';
      default:
        return jsString(v);
    }
  }
}
