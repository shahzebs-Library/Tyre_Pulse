// Layout-pass review screenshots for Report Issue (EN light + AR dark).
// Skipped unless TP_LAYOUT_SHOTS is set; see layout_shots/shot_harness.dart.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/app/router/routes.dart';
import 'package:tyre_pulse/core/permissions/access_resolver.dart';
import 'package:tyre_pulse/core/permissions/roles.dart';
import 'package:tyre_pulse/core/workspace/workspace_context.dart';
import 'package:tyre_pulse/core/workspace/workspace_providers.dart';
import 'package:tyre_pulse/core/workspace/workspace_scope.dart';
import 'package:tyre_pulse/features/report_issue/presentation/report_issue_screen.dart';
import 'package:tyre_pulse/features/tyre_diagram/data/tyre_defect_report_repository.dart';
import 'package:tyre_pulse/features/tyre_diagram/tyre_diagram_providers.dart';

import '../layout_shots/shot_harness.dart';

final class _Repo implements TyreDefectReportRepository {
  @override
  Future<Set<String>> submitDefectReport({
    required WorkspaceContext workspace,
    required SubmitTyreDefectReportInput input,
  }) async =>
      const <String>{};
}

const AccessState _access = AccessState(role: UserRole.known(RoleId.admin));
const WorkspaceContext _ws = WorkspaceContext(
  userId: 'user-1',
  role: UserRole.known(RoleId.admin),
  effectivePermissions: _access,
  countryScope: CountryScope.none,
  siteScope: SiteScope.none,
  activeCountry: 'KSA',
  legacySite: 'NHC',
  fullName: 'Eng Vinay',
);

void main() {
  setUpAll(loadLayoutShotFonts);

  for (final (String name, double height) in <(String, double)>[
    ('report_issue', 800),
    ('report_issue_full', 2000),
  ]) {
    layoutShot(
      name,
      height: height,
      overrides: () => [
        workspaceContextProvider.overrideWithValue(_ws),
        tyreDefectReportRepositoryProvider.overrideWithValue(_Repo()),
      ],
      home: () => const ReportIssueScreen(
        route: ReportIssueRoute(
          assetNo: AssetNo('PUMP-208'),
          siteName: SiteName('Qiddiya G2'),
          tyreSerial: TyreSerial('TY-90'),
        ),
      ),
    );
  }
}
