// Layout-pass review screenshots for Report a problem (EN light + AR dark).
// Skipped unless TP_LAYOUT_SHOTS is set; see layout_shots/shot_harness.dart.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/core/auth/auth_dependency_providers.dart';
import 'package:tyre_pulse/features/problem_report/data/device_context_reader.dart';
import 'package:tyre_pulse/features/problem_report/data/problem_report_repository.dart';
import 'package:tyre_pulse/features/problem_report/domain/problem_report.dart';
import 'package:tyre_pulse/features/problem_report/presentation/report_problem_screen.dart';
import 'package:tyre_pulse/features/problem_report/problem_report_providers.dart';

import '../layout_shots/shot_harness.dart';

final class _Repo implements ProblemReportRepository {
  @override
  Future<ProblemSubmitOutcome> submit(ProblemReportDraft draft) async =>
      const ProblemSubmitted(id: 'x', linkedLogs: 0);
}

final class _Device implements DeviceContextReader {
  @override
  Future<DeviceDescription> read() async =>
      (device: 'samsung SM-A155F', os: 'Android 14 (SDK 34)');
}

void main() {
  setUpAll(loadLayoutShotFonts);

  for (final (String name, double height) in <(String, double)>[
    ('problem_report', 800),
    ('problem_report_full', 1400),
  ]) {
    layoutShot(
      name,
      height: height,
      overrides: () => [
        problemReportRepositoryProvider.overrideWithValue(_Repo()),
        deviceContextReaderProvider.overrideWithValue(_Device()),
        currentAppVersionProvider.overrideWithValue('0.1.1'),
      ],
      home: () => const ReportProblemScreen(sourceScreen: '/inspections'),
    );
  }
}
