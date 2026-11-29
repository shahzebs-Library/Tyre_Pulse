/// Photos that finish uploading after a handover row was saved.
///
/// Once a handover is signed the server lets `checklist`, `defects` and
/// `damages` change ONLY by filling a photo reference that is still empty,
/// and lets `photos` only grow. This builds that one allowed update from the
/// row as stored: every other field of every entry stays byte for byte what
/// the server holds, an existing reference is never replaced, and a column
/// with nothing to fill is left out entirely.
library;

import 'package:tyre_pulse/features/handover/domain/handover_damage_marker.dart';
import 'package:tyre_pulse/features/handover/domain/handover_inspection.dart';
import 'package:tyre_pulse/features/handover/domain/handover_payload.dart';

bool _blank(Object? v) => v == null || '$v'.trim().isEmpty;

String? _durable(String? ref) {
  final String r = (ref ?? '').trim();
  return r.isNotEmpty && isDurablePhotoReference(r) ? r : null;
}

/// Fills one entry when [fill] returns a reference for it; any entry that
/// is not an object is passed through untouched. Null when nothing changed.
List<Object?>? _fillEach(
  Object? raw,
  String photoKey,
  String? Function(int index, Map<Object?, Object?> entry) fill,
) {
  if (raw is! List) return null;
  bool changed = false;
  final List<Object?> next = <Object?>[
    for (int i = 0; i < raw.length; i++)
      () {
        final Object? e = raw[i];
        if (e is! Map || !_blank(e[photoKey])) return e;
        final String? ref = fill(i, e);
        if (ref == null) return e;
        changed = true;
        return <Object?, Object?>{...e, photoKey: ref};
      }(),
  ];
  return changed ? next : null;
}

/// The columns to write so [photos], the damage photos and the defect photos
/// reach the stored row, or an empty map when nothing is missing. [stored]
/// holds the row's current `photos`, `damages`, `checklist` and `defects`
/// (a missing key means the server does not have that column).
Map<String, Object?> latePhotoUpdate({
  required Map<String, Object?> stored,
  required List<String> photos,
  required List<HandoverDamageMarker> damages,
  required List<HandoverCheckEntry> checklist,
}) {
  final Map<String, Object?> out = <String, Object?>{};

  // photos[]: keep the stored list as it is, append what is new.
  final List<Object?> storedPhotos = stored['photos'] is List
      ? List<Object?>.of(stored['photos']! as List)
      : <Object?>[];
  final Set<String> have = <String>{for (final Object? p in storedPhotos) '$p'};
  final List<String> added = <String>[
    for (final String p in photos)
      if (_durable(p) case final String ref)
        if (have.add(ref)) ref,
  ];
  if (added.isNotEmpty) out['photos'] = <Object?>[...storedPhotos, ...added];

  // damages[]: same position, same view, empty photo_url -> fill it.
  final List<Object?>? nextDamages = _fillEach(
    stored['damages'],
    'photo_url',
    (int i, Map<Object?, Object?> e) {
      if (i >= damages.length) return null;
      final HandoverDamageMarker local = damages[i];
      if ('${e['view']}' != local.view.key) return null;
      return _durable(local.photoUrl);
    },
  );
  if (nextDamages != null) out['damages'] = nextDamages;

  // checklist[] and defects[]: matched by item key, empty photo -> fill it.
  final Map<String, String> byKey = <String, String>{
    for (final HandoverCheckEntry c in checklist)
      if (_durable(c.photoUrl) case final String ref) c.item.key: ref,
  };
  for (final String column in const <String>['checklist', 'defects']) {
    final List<Object?>? next = _fillEach(
      stored[column],
      'photo',
      (int _, Map<Object?, Object?> e) => byKey['${e['key']}'],
    );
    if (next != null) out[column] = next;
  }
  return out;
}
