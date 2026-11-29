// Review screenshots of the workshop screens (layout pass). Not a golden.
// Runs only with TP_LAYOUT_SHOTS set; see ../layout_shots/shot_harness.dart.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/core/permissions/access_resolver.dart';
import 'package:tyre_pulse/core/permissions/roles.dart';
import 'package:tyre_pulse/core/storage/private_storage_reference_resolver.dart';
import 'package:tyre_pulse/core/storage/storage_providers.dart';
import 'package:tyre_pulse/core/workspace/workspace_context.dart';
import 'package:tyre_pulse/core/workspace/workspace_providers.dart';
import 'package:tyre_pulse/core/workspace/workspace_scope.dart';
import 'package:tyre_pulse/features/workshop/data/workshop_completion_service.dart';
import 'package:tyre_pulse/features/workshop/data/workshop_job_check_service.dart';
import 'package:tyre_pulse/features/workshop/data/workshop_offline.dart';
import 'package:tyre_pulse/features/workshop/data/workshop_photo_capture.dart';
import 'package:tyre_pulse/features/workshop/data/workshop_photo_uploader.dart';
import 'package:tyre_pulse/features/workshop/data/workshop_repository.dart';
import 'package:tyre_pulse/features/workshop/domain/workshop_completion.dart';
import 'package:tyre_pulse/features/workshop/presentation/workshop_completion_sheet.dart';
import 'package:tyre_pulse/features/workshop/presentation/workshop_copy.dart';
import 'package:tyre_pulse/features/workshop/presentation/workshop_jobs_to_check_screen.dart';
import 'package:tyre_pulse/features/workshop/presentation/workshop_screen.dart';
import 'package:tyre_pulse/features/workshop/workshop_providers.dart';

import '../layout_shots/shot_harness.dart';

const WorkspaceContext _tyreMan = WorkspaceContext(
  userId: 'tech-1',
  role: UserRole.known(RoleId.tyreMan),
  effectivePermissions: AccessState(role: UserRole.known(RoleId.tyreMan)),
  countryScope: CountryScope.none,
  siteScope: SiteScope.none,
  fullName: 'Ijaz Ali',
);

final class _Repo implements WorkshopRepository {
  @override
  Future<List<WorkshopJob>> listMyJobs(String userId) async => <WorkshopJob>[
        const WorkshopJob(
          id: 'wo-1',
          workOrderNo: 'GCKR/JC/1001/0926',
          assetNo: 'TM514',
          status: 'In Progress',
          site: 'NHC',
        ),
        const WorkshopJob(
          id: 'wo-2',
          workOrderNo: 'GCKR/JC/1002/0926',
          assetNo: 'MP083',
          status: 'Assigned',
          site: 'NHC',
        ),
      ];

  @override
  Future<List<WorkshopEventRecord>> listMyRecentEvents(
    String userId, {
    int limit = 200,
  }) async =>
      const <WorkshopEventRecord>[];

  @override
  Future<List<WorkshopTask>> listTasksForJob(String jobId) async =>
      const <WorkshopTask>[];

  @override
  Future<WorkshopEventRecord> recordEvent({
    required WorkspaceContext workspace,
    required RecordWorkshopEventInput input,
  }) async =>
      WorkshopEventRecord(
        eventType: input.eventType,
        jobId: input.jobId,
        clientUuid: 'ws_1',
        localAt: DateTime.now(),
      );
}

final class _Picker implements WorkshopPhotoPicker {
  @override
  Future<String?> capture(WorkshopPhotoSource source) async => null;
  @override
  Future<void> discard(String localPath) async {}
}

final class _Uploader implements WorkshopPhotoUploader {
  @override
  Future<String> upload({
    required String localPath,
    required String userId,
    required int index,
  }) async =>
      'tp-storage://x/$index.jpg';
}

final class _Cache implements WorkshopOfflineCache {
  @override
  Duration get maxAge => const Duration(days: 7);
  @override
  Future<void> save({
    required String userId,
    required List<WorkshopJob> jobs,
    required List<WorkshopEventRecord> events,
  }) async {}
  @override
  Future<WorkshopOfflineSnapshot?> load(String userId) async => null;
  @override
  Future<void> clear() async {}
}

final class _Completion implements WorkshopCompletionService {
  @override
  Future<List<WorkshopPartUsed>> jobPartsRequests(String jobId) async =>
      const <WorkshopPartUsed>[];
  @override
  Future<WorkshopAssetMeters> assetMeters(String? assetNo) async =>
      WorkshopAssetMeters.unknown;
  @override
  Future<String> submit({
    required WorkspaceContext workspace,
    required WorkshopJob job,
    required WorkshopCompletionDraft draft,
    required String workDone,
    String? taskId,
  }) async =>
      'x';
}

final class _Parts implements WorkshopPartsRequester {
  @override
  Future<void> request(WorkshopPartsRequestInput input) async {}
}

final class _Checks implements WorkshopJobCheckService {
  @override
  Future<List<WorkshopCheckItem>> list(WorkshopCheckQueue queue) async =>
      queue == WorkshopCheckQueue.toCheck
          ? <WorkshopCheckItem>[
              WorkshopCheckItem(
                id: 'c-1',
                jobId: 'wo-1',
                status: 'submitted',
                workDone: 'Replaced the brake pads and bled the system',
                completedAt: DateTime(2026, 11, 27, 9, 40),
                workOrderNo: 'GCKR/JC/1001/1126',
                assetNo: 'TM514',
                site: 'NHC',
                technicianName: 'SHARIF KHAN',
                quickPicks: const <String>['replaced'],
                parts: const <({String name, num qty})>[
                  (name: 'Brake pad set', qty: 2),
                ],
                afterPhotos: const <String>[
                  'tp-storage://tyre-photos/modules/workshop/a/b.jpg',
                ],
                km: 68420,
                engineHours: 8742,
              ),
              WorkshopCheckItem(
                id: 'c-3',
                jobId: 'wo-3',
                status: 'submitted',
                kind: 'partial',
                workDone: 'Changed the front left tyre',
                completedAt: DateTime(2026, 11, 27, 10, 5),
                workOrderNo: 'GCKR/JC/1010/1126',
                assetNo: 'MP083',
                technicianName: 'SHOUKAT ALI',
                afterPhotos: const <String>[
                  'tp-storage://tyre-photos/modules/workshop/a/d.jpg',
                ],
              ),
            ]
          : <WorkshopCheckItem>[];

  @override
  Future<WorkshopCheckDecision> decide({
    required String completionId,
    required String decision,
    String? note,
  }) async =>
      const WorkshopCheckDecision(ok: true);
}

List<Override> _techOverrides() => <Override>[
      workshopRepositoryProvider.overrideWithValue(_Repo()),
      workspaceContextProvider.overrideWithValue(_tyreMan),
      workshopPhotoPickerProvider.overrideWithValue(_Picker()),
      workshopPhotoUploaderProvider.overrideWithValue(_Uploader()),
      workshopLocatorProvider.overrideWithValue(() async => null),
      workshopOfflineCacheProvider.overrideWithValue(_Cache()),
      workshopPartsRequesterProvider.overrideWithValue(_Parts()),
      workshopPendingEventsProvider.overrideWithValue(
        (String userId) async => const <WorkshopEventRecord>[],
      ),
      workshopCompletionServiceProvider.overrideWithValue(_Completion()),
      workshopPendingCompletionsProvider.overrideWithValue(
        (String userId) async => const <String, WorkshopPendingCompletion>{},
      ),
    ];

void main() {
  setUpAll(loadLayoutShotFonts);

  layoutShot(
    'workshop_technician',
    overrides: _techOverrides,
    home: () => const WorkshopScreen(),
  );
  layoutShot(
    'workshop_technician_tall',
    height: 1800,
    overrides: _techOverrides,
    home: () => const WorkshopScreen(),
  );
  layoutShot(
    'workshop_jobs_to_check',
    overrides: () => <Override>[
      workshopJobCheckServiceProvider.overrideWithValue(_Checks()),
      privateStorageReferenceResolverProvider.overrideWithValue(
        PrivateStorageReferenceResolver(
          (String bucket, String path, int expiresIn) async =>
              throw StateError('offline'),
        ),
      ),
    ],
    home: () => const WorkshopJobsToCheckScreen(),
  );
  layoutShot(
    'workshop_job_check_detail',
    height: 1600,
    overrides: () => <Override>[
      workshopJobCheckServiceProvider.overrideWithValue(_Checks()),
      privateStorageReferenceResolverProvider.overrideWithValue(
        PrivateStorageReferenceResolver(
          (String bucket, String path, int expiresIn) async =>
              throw StateError('offline'),
        ),
      ),
    ],
    home: () => WorkshopJobCheckDetailScreen(
      item: WorkshopCheckItem(
        id: 'c-1',
        jobId: 'wo-1',
        status: 'submitted',
        workDone: 'Replaced the brake pads and bled the system',
        completedAt: DateTime(2026, 11, 27, 9, 40),
        workOrderNo: 'GCKR/JC/1001/1126',
        assetNo: 'TM514',
        site: 'NHC',
        technicianName: 'SHARIF KHAN',
        quickPicks: const <String>['replaced'],
        parts: const <({String name, num qty})>[
          (name: 'Brake pad set', qty: 2),
        ],
        afterPhotos: const <String>[
          'tp-storage://tyre-photos/modules/workshop/a/b.jpg',
        ],
        km: 68420,
        engineHours: 8742,
      ),
    ),
  );
  layoutShot(
    'workshop_completion',
    height: 1800,
    overrides: () => <Override>[],
    home: () => Builder(
      builder: (BuildContext context) => WorkshopCompletionSheet(
        copy: WorkshopCopy.of(context),
        job: const WorkshopJob(
          id: 'wo-1',
          workOrderNo: 'GCKR/JC/1001/0926',
          assetNo: 'TM514',
        ),
        picker: _Picker(),
        requestedParts: Future<List<WorkshopPartUsed>>.value(
          const <WorkshopPartUsed>[],
        ),
        meters: Future<WorkshopAssetMeters>.value(WorkshopAssetMeters.unknown),
        initial: const WorkshopCompletionDraft(),
        onDraftChanged: (_) {},
      ),
    ),
  );
}
