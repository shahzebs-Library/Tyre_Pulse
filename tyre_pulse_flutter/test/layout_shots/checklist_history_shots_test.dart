import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/core/permissions/access_resolver.dart';
import 'package:tyre_pulse/core/permissions/roles.dart';
import 'package:tyre_pulse/core/workspace/workspace_context.dart';
import 'package:tyre_pulse/core/workspace/workspace_providers.dart';
import 'package:tyre_pulse/core/workspace/workspace_scope.dart';
import 'package:tyre_pulse/features/checklists/checklists_providers.dart';
import 'package:tyre_pulse/features/checklists/data/checklist_history_repository.dart';
import 'package:tyre_pulse/features/checklists/data/checklist_history_row.dart';
import 'package:tyre_pulse/features/checklists/presentation/checklist_history_screen.dart';

import 'shot_harness.dart';

const WorkspaceContext _workspace = WorkspaceContext(
  userId: 'operator-1',
  role: UserRole.known(RoleId.inspector),
  effectivePermissions: AccessState(role: UserRole.known(RoleId.inspector)),
  countryScope: CountryScope.none,
  siteScope: SiteScope.none,
  tenantId: 'org-1',
  companyId: 'org-1',
);

final class _Repo implements ChecklistHistoryRepository {
  @override
  Future<ChecklistHistory> load({
    required String userId,
    required String workspaceId,
  }) async =>
      const ChecklistHistory(
        completedTotal: 3,
        queued: [],
        completed: <ChecklistHistoryRow>[
          ChecklistHistoryRow(
            id: 'a',
            templateName: 'Workshop Daily Checklist',
            documentNo: 'WDC-TM514-2026-0007',
            assetNo: 'TM514',
            site: 'NHC',
            submittedAt: '2026-10-05T08:12:00Z',
            approvalStatus: 'pending_area_manager',
            scorePct: 92,
            scorePassed: true,
          ),
          ChecklistHistoryRow(
            id: 'b',
            templateName: 'Pre-start equipment checklist',
            documentNo: 'PSE-MP083-2026-0011',
            assetNo: 'MP083',
            site: 'NHC',
            submittedAt: '2026-10-04T06:40:00Z',
            approvalStatus: 'approved',
          ),
          ChecklistHistoryRow(
            id: 'c',
            templateName: 'Fleet Transit Mixer',
            documentNo: 'FTM-TM400-2026-0003',
            assetNo: 'TM400',
            site: 'DIRIYAH',
            submittedAt: '2026-10-02T07:05:00Z',
            approvalStatus: 'rejected',
            reviewNote: 'Photo of the brake lines missing',
          ),
        ],
      );
}

void main() {
  setUpAll(loadShotFonts);
  testWidgets('checklist history', (WidgetTester tester) async {
    if (!shotsEnabled) return;
    await shoot(
      tester,
      name: 'checklists_history',
      overrides: <Override>[
        workspaceContextProvider.overrideWithValue(_workspace),
        checklistHistoryRepositoryProvider.overrideWithValue(_Repo()),
      ],
      home: () => const ChecklistHistoryScreen(),
    );
  });
}
