// Handover fixes: a late photo only fills empty photo references (the server
// refuses anything else once signed), the receiver panel follows the
// decide_handover_receipt rule, and the paper prints the notes.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/core/documents/handover_document.dart';
import 'package:tyre_pulse/features/handover/domain/handover_damage_marker.dart';
import 'package:tyre_pulse/features/handover/domain/handover_inspection.dart';
import 'package:tyre_pulse/features/handover/domain/handover_late_photos.dart';
import 'package:tyre_pulse/features/handover/domain/handover_record.dart';

const String _a = 'tp-storage://handover-photos/a.jpg';
const String _b = 'tp-storage://handover-photos/b.jpg';
const String _c = 'tp-storage://handover-photos/c.jpg';

/// Every value in [after] equals [before] except photo references that were
/// empty and are now filled.
void _onlyPhotoRefsFilled(Object? before, Object? after, String path) {
  if (before is Map && after is Map) {
    expect(after.keys.toSet(), before.keys.toSet(), reason: path);
    for (final Object? k in before.keys) {
      final Object? b = before[k];
      final Object? a = after[k];
      if ((k == 'photo' || k == 'photo_url') && (b == null || '$b'.isEmpty)) {
        continue;
      }
      _onlyPhotoRefsFilled(b, a, '$path.$k');
    }
  } else if (before is List && after is List) {
    expect(after.length, before.length, reason: path);
    for (int i = 0; i < before.length; i++) {
      _onlyPhotoRefsFilled(before[i], after[i], '$path[$i]');
    }
  } else {
    expect(after, before, reason: path);
  }
}

void main() {
  group('late photo update', () {
    // As stored by the server: note text and coordinates the phone would
    // write differently, and one photo already on record.
    final Map<String, Object?> stored = <String, Object?>{
      'photos': <Object?>[_a],
      'damages': <Object?>[
        <String, Object?>{
          'view': 'front',
          'x': 0.30000001,
          'y': 0.5,
          'type': 'dent',
          'level': 'minor',
          'note': 'Dent on bumper ',
          'photo_url': null,
        },
        <String, Object?>{
          'view': 'left',
          'type': 'scratch',
          'level': 'severe',
          'photo_url': _a,
        },
      ],
      'checklist': <Object?>[
        <String, Object?>{
          'key': 'mirrors',
          'item': 'Mirrors',
          'result': 'defect',
          'note': 'Cracked',
          'photo': null,
        },
        <String, Object?>{
          'key': 'horn',
          'item': 'Horn',
          'result': 'ok',
          'note': null,
          'photo': null,
        },
      ],
      'defects': <Object?>[
        <String, Object?>{
          'key': 'mirrors',
          'item': 'Mirrors',
          'note': 'Cracked',
          'photo': '',
          'source': 'checklist',
        },
      ],
    };

    // What the phone holds: a different note and position, a replacement
    // photo for the damage that already has one, and a photo for the defect.
    final List<HandoverDamageMarker> damages = <HandoverDamageMarker>[
      const HandoverDamageMarker(
        view: HandoverDamageView.front,
        type: HandoverDamageType.dent,
        level: HandoverDamageLevel.moderate,
        x: 0.3,
        y: 0.5,
        note: 'Edited later',
        photoUrl: _b,
      ),
      const HandoverDamageMarker(
        view: HandoverDamageView.left,
        type: HandoverDamageType.scratch,
        level: HandoverDamageLevel.severe,
        photoUrl: _c,
      ),
    ];
    final List<HandoverCheckEntry> checklist = <HandoverCheckEntry>[
      const HandoverCheckEntry(
        item: HandoverCheckItem.mirrors,
        result: HandoverCheckResult.defect,
        note: 'Edited later',
        photoUrl: _c,
      ),
      const HandoverCheckEntry(
        item: HandoverCheckItem.horn,
        result: HandoverCheckResult.defect,
        photoLocalPath: '/data/local.jpg',
      ),
    ];

    test('fills only empty photo references and only grows photos', () {
      final Map<String, Object?> before =
          jsonDecode(jsonEncode(stored)) as Map<String, Object?>;
      final Map<String, Object?> update = latePhotoUpdate(
        stored: stored,
        photos: <String>[_a, _b, '/data/local.jpg'],
        damages: damages,
        checklist: checklist,
      );
      expect(
        update.keys.toSet(),
        <String>{'photos', 'damages', 'checklist', 'defects'},
      );
      expect(update['photos'], <Object?>[_a, _b]);
      for (final String column in <String>['damages', 'checklist', 'defects']) {
        _onlyPhotoRefsFilled(before[column], update[column], column);
      }
      final List<Object?> d = update['damages']! as List<Object?>;
      expect((d[0]! as Map)['photo_url'], _b);
      // An existing reference is never replaced.
      expect((d[1]! as Map)['photo_url'], _a);
      expect(((update['checklist']! as List)[0]! as Map)['photo'], _c);
      // A still-local photo never reaches the row.
      expect(((update['checklist']! as List)[1]! as Map)['photo'], isNull);
      expect(((update['defects']! as List)[0]! as Map)['photo'], _c);
      // The stored row map itself is not changed.
      expect(jsonEncode(stored), jsonEncode(before));
    });

    test('nothing missing means nothing to write', () {
      final Map<String, Object?> update = latePhotoUpdate(
        stored: <String, Object?>{
          'photos': <Object?>[_a],
          'damages': <Object?>[
            <String, Object?>{'view': 'front', 'photo_url': _a},
          ],
        },
        photos: <String>[_a],
        damages: damages,
        checklist: const <HandoverCheckEntry>[],
      );
      expect(update, isEmpty);
    });

    test('a damage at the same position on another side is not filled', () {
      final Map<String, Object?> update = latePhotoUpdate(
        stored: <String, Object?>{
          'damages': <Object?>[
            <String, Object?>{'view': 'rear', 'photo_url': null},
          ],
        },
        photos: const <String>[],
        damages: damages,
        checklist: const <HandoverCheckEntry>[],
      );
      expect(update, isEmpty);
    });
  });

  group('who can decide the receipt', () {
    HandoverRecord row(Map<String, Object?> extra) =>
        HandoverRecord.fromRow(<String, dynamic>{
          'id': 'h1',
          'receiver_decision': 'pending',
          'to_driver_id': 'drv-2',
          'from_signed_at': '2026-11-28T08:00:00Z',
          ...extra,
        });

    bool can(
      HandoverRecord r, {
      String userId = 'u-9',
      String? linked,
      bool elevated = false,
    }) =>
        canDecideHandoverReceipt(
          r,
          userId: userId,
          linkedDriverId: linked,
          elevated: elevated,
        );

    test('the linked receiver, the signed receiver or a supervisor', () {
      expect(can(row(<String, Object?>{}), linked: 'drv-2'), isTrue);
      expect(can(row(<String, Object?>{'to_signed_by': 'u-9'})), isTrue);
      expect(can(row(<String, Object?>{}), elevated: true), isTrue);
    });

    test('anyone else is refused', () {
      expect(can(row(<String, Object?>{})), isFalse);
      expect(can(row(<String, Object?>{}), linked: 'drv-1'), isFalse);
      expect(
        can(row(<String, Object?>{'to_driver_id': null}), linked: 'drv-2'),
        isFalse,
      );
    });

    test('not before the driver handing over has signed', () {
      final HandoverRecord r = row(<String, Object?>{'from_signed_at': null});
      expect(can(r, linked: 'drv-2'), isFalse);
      expect(can(r, elevated: true), isFalse);
    });

    test('not once decided', () {
      expect(
        can(
          row(<String, Object?>{'receiver_decision': 'accepted'}),
          elevated: true,
        ),
        isFalse,
      );
    });
  });

  group('paper notes', () {
    final Map<String, Object?> spec = Map<String, Object?>.from(
      jsonDecode(
        File('assets/document_specs/handover-authorization.json')
            .readAsStringSync(),
      ) as Map,
    );

    test('the spec copies match and carry the notes section', () {
      expect(
        File('assets/document_specs/handover-authorization.json')
            .readAsStringSync(),
        File('../docs/document-specs/handover-authorization.json')
            .readAsStringSync(),
      );
    });

    test('the unfit reason is printed', () {
      final HandoverDocumentModel model = buildHandoverDocument(
        spec,
        <String, Object?>{
          'id': 'h1',
          'asset_no': 'TM101',
          'fit_to_drive': false,
          'notes': 'Brake pedal goes to the floor.',
        },
        generatedAt: '2026-11-29T08:00:00Z',
      );
      expect(
        model.section('notes')?.lines,
        <String>['Brake pedal goes to the floor.'],
      );
    });

    test('no notes says so', () {
      final HandoverDocumentModel model = buildHandoverDocument(
        spec,
        <String, Object?>{'id': 'h1', 'notes': '  '},
        generatedAt: '2026-11-29T08:00:00Z',
      );
      expect(model.section('notes')?.lines, isEmpty);
      expect(model.section('notes')?.emptyText, 'No notes recorded.');
    });
  });
}
