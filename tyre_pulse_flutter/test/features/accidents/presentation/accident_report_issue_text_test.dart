import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/features/accidents/domain/accident_report_intake.dart';
import 'package:tyre_pulse/features/accidents/presentation/accident_report_issue_text.dart';
import 'package:tyre_pulse/features/approvals/domain/checklist_approval.dart';
import 'package:tyre_pulse/features/approvals/presentation/checklist_approval_stage_text.dart';
import 'package:tyre_pulse/l10n/generated/app_localizations.dart';

/// Validation and sign-off labels must reach ar/ur users in their own
/// language, never as the domain's English fallback.
void main() {
  final AppLocalizations en = lookupAppLocalizations(const Locale('en'));

  test('English ARB text matches the domain English for every issue', () {
    for (final AccidentReportIssueCode code in AccidentReportIssueCode.values) {
      final AccidentReportIssue issue = AccidentReportIssue(code, count: 2);
      expect(accidentReportIssueText(en, issue), issue.englishText);
    }
  });

  for (final String lang in <String>['ar', 'ur']) {
    final AppLocalizations l10n = lookupAppLocalizations(Locale(lang));

    test('$lang: every accident issue is translated', () {
      for (final AccidentReportIssueCode code
          in AccidentReportIssueCode.values) {
        final AccidentReportIssue issue = AccidentReportIssue(code, count: 2);
        final String text = accidentReportIssueText(l10n, issue);
        expect(text, isNotEmpty, reason: code.name);
        expect(text, isNot(issue.englishText), reason: code.name);
      }
      expect(
        accidentReportIssueText(
          l10n,
          const AccidentReportIssue(
            AccidentReportIssueCode.photosMissing,
            count: 3,
          ),
        ),
        contains('3'),
      );
    });

    test('$lang: sign-off rung labels are translated', () {
      for (final ApprovalStage stage in ApprovalStage.values) {
        for (final bool twoStage in <bool>[true, false]) {
          final String text =
              checklistApprovalStageText(l10n, stage, twoStage: twoStage);
          expect(text, isNot(stageLabel(stage)));
          expect(text, isNot('Approval'));
        }
      }
    });
  }
}
