// ignore_for_file: unused_element_parameter
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/core/storage/private_storage_reference_resolver.dart';
import 'package:tyre_pulse/core/storage/storage_providers.dart';
import 'package:tyre_pulse/features/checklists/checklists_providers.dart';
import 'package:tyre_pulse/features/checklists/data/checklist_remote_models.dart';
import 'package:tyre_pulse/features/checklists/data/checklist_remote_repository.dart';
import 'package:tyre_pulse/features/checklists/data/checklist_submission_detail.dart';
import 'package:tyre_pulse/features/checklists/presentation/checklist_submission_detail_screen.dart';

import 'shot_harness.dart';

/// The template as it was when the sheet was filled. `hidden` only shows
/// when `brakes` is 'Not OK', so it must NOT render for this sheet.
final Map<String, dynamic> _snapshot = <String, dynamic>{
  'template_id': 'tpl-1',
  'name': 'Workshop Daily Checklist',
  'require_approval': true,
  'require_area_manager': true,
  'fields': <dynamic>[
    <String, dynamic>{'id': 'brakes', 'type': 'text', 'label': 'Brakes'},
    <String, dynamic>{
      'id': 'tyres',
      'type': 'text',
      'label': 'Tyre condition',
      'allow_note': true,
    },
    <String, dynamic>{
      'id': 'hidden',
      'type': 'text',
      'label': 'Brake repair detail',
      'visibleWhen': <dynamic>[
        <String, dynamic>{'field': 'brakes', 'op': '=', 'value': 'Not OK'},
      ],
    },
  ],
};

ChecklistSubmissionDetail _detail({
  Map<String, dynamic>? snapshot,
  String? reviewNote = 'Replace the cut tyre before the next shift.',
  Object? scorePassed = true,
  Map<String, dynamic> photos = const <String, dynamic>{},
}) =>
    ChecklistSubmissionDetail.fromRow(<String, dynamic>{
      'id': 'sub-1',
      'template_id': 'tpl-1',
      'template_name': 'Workshop Daily Checklist',
      'template_snapshot': snapshot ?? _snapshot,
      'site': 'NHC',
      'asset_no': 'TM514',
      'answers': <String, dynamic>{'brakes': 'OK', 'tyres': 'Cut on LHF1'},
      'notes': <String, dynamic>{'tyres': 'Sidewall cut 3 cm'},
      'printed_name': 'Ijaz Ali',
      'submitted_at': '2026-10-05T08:12:00Z',
      'score_pct': 92,
      'score_passed': scorePassed,
      'photos': photos,
      'approval_status': 'pending_area_manager',
      'document_no': 'WDC-TM514-2026-0007',
      'supervisor_name': 'Vinay Kumar',
      'supervisor_at': '2026-10-05T09:00:00Z',
      'review_note': reviewNote,
    })!;

final class _RemoteFake implements ChecklistRemoteRepository {
  _RemoteFake({this.detail, this.fail = false, this.liveTemplate});

  ChecklistSubmissionDetail? detail;
  bool fail;
  ChecklistTemplateRecord? liveTemplate;
  int submissionCalls = 0;
  int templateCalls = 0;

  @override
  Future<ChecklistSubmissionDetail?> getSubmission(String id) async {
    submissionCalls++;
    if (fail) throw Exception('network down');
    return detail;
  }

  @override
  Future<ChecklistTemplateRecord?> getTemplate(String id) async {
    templateCalls++;
    return liveTemplate;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUpAll(loadShotFonts);
  testWidgets('checklist submission detail', (WidgetTester tester) async {
    if (!shotsEnabled) return;
    await shoot(
      tester,
      name: 'checklists_submission_detail',
      size: const Size(390, 1300),
      overrides: <Override>[
        checklistRemoteRepositoryProvider
            .overrideWithValue(_RemoteFake(detail: _detail())),
        privateStorageReferenceResolverProvider.overrideWithValue(
          PrivateStorageReferenceResolver(
            (String bucket, String path, int expiresIn) async =>
                'https://example.invalid/$path',
          ),
        ),
      ],
      home: () => const ChecklistSubmissionDetailScreen(
        submissionId: 'sub-1',
        fallbackTitle: 'WDC-TM514-2026-0007',
      ),
    );
  });
}
