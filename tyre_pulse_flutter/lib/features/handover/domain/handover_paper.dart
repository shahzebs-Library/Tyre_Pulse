/// Inputs of the Vehicle Handover Authorization paper that come from the
/// handover feature's own types (the damage table), in the web's English
/// wording (`vehicleHandoverMarks.viewName / damageTypeName / levelName`), so
/// the phone paper matches the web paper word for word.
library;

import 'package:tyre_pulse/core/documents/handover_document.dart'
    show HandoverDocumentPhoto;
import 'package:tyre_pulse/features/handover/domain/handover_damage_marker.dart';

String _viewName(HandoverDamageView view) => switch (view) {
      HandoverDamageView.front => 'Front',
      HandoverDamageView.rear => 'Rear',
      HandoverDamageView.left => 'Left',
      HandoverDamageView.right => 'Right',
      HandoverDamageView.top => 'Top',
    };

/// The web vocabulary has no chip or rust; it prints those as Other.
String _typeName(HandoverDamageType type) => switch (type) {
      HandoverDamageType.dent => 'Dent',
      HandoverDamageType.scratch => 'Scratch',
      HandoverDamageType.crack => 'Cracked',
      HandoverDamageType.broken => 'Broken',
      HandoverDamageType.missing => 'Missing',
      HandoverDamageType.chip ||
      HandoverDamageType.rust ||
      HandoverDamageType.other =>
        'Other',
    };

String _levelName(HandoverDamageLevel level) => switch (level) {
      HandoverDamageLevel.minor => 'Minor',
      HandoverDamageLevel.moderate => 'Moderate',
      HandoverDamageLevel.severe => 'Major',
    };

/// One row per numbered mark: No, Side, Damage, Level, Note, Photo.
List<List<String>> handoverPaperDamageRows(List<HandoverDamageMarker> marks) =>
    <List<String>>[
      for (int i = 0; i < marks.length; i++)
        <String>[
          '${i + 1}',
          '${_viewName(marks[i].view)}'
              '${marks[i].x == null ? ' (position not recorded)' : ''}',
          _typeName(marks[i].type),
          _levelName(marks[i].level),
          marks[i].note ?? '',
          (marks[i].photoUrl ?? '').isNotEmpty ? 'Attached' : '',
        ],
    ];

/// The photos the paper embeds, in print order and without repeats: the
/// handover photos, then each damage mark's close-up, then each defect's
/// photo (walk-around defects and the defects list).
List<HandoverDocumentPhoto> handoverPaperPhotos({
  required List<String> photos,
  required List<HandoverDamageMarker> marks,
  required List<Map<String, Object?>> defects,
  List<Map<String, Object?>> checklist = const <Map<String, Object?>>[],
}) {
  final List<HandoverDocumentPhoto> out = <HandoverDocumentPhoto>[];
  final Set<String> seen = <String>{};
  void add(
    Object? ref,
    String caption,
    String template,
    Map<String, String> vars,
  ) {
    final String s = ref is String ? ref.trim() : '';
    if (s.isEmpty || !seen.add(s)) return;
    out.add(
      HandoverDocumentPhoto(
        ref: s,
        caption: caption,
        template: template,
        vars: vars,
      ),
    );
  }

  // Handover photos come first, so their number is their place on the paper.
  for (int i = 0; i < photos.length; i++) {
    final String n = '${out.length + 1}';
    add(photos[i], 'Photo $n', 'photo_n', <String, String>{'n': n});
  }
  for (int i = 0; i < marks.length; i++) {
    final String side = _viewName(marks[i].view);
    add(
      marks[i].photoUrl,
      'Damage mark ${i + 1}, $side',
      'damage_photo',
      <String, String>{'n': '${i + 1}', 'side': side},
    );
  }
  String name(Map<String, Object?> e) {
    final Object? item = e['item'] ?? e['key'];
    return item == null || '$item'.trim().isEmpty ? 'Item' : '$item';
  }

  for (final Map<String, Object?> c in checklist) {
    if (c['result'] == 'defect') {
      add(
        c['photo'],
        'Defect: ${name(c)}',
        'defect_photo',
        <String, String>{'item': name(c)},
      );
    }
  }
  for (final Map<String, Object?> d in defects) {
    add(
      d['photo'],
      'Defect: ${name(d)}',
      'defect_photo',
      <String, String>{'item': name(d)},
    );
  }
  return out;
}
