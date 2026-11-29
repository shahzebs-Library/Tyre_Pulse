/// ARB text for [AccidentReportIssue], so a blocked accident report page
/// speaks the user's language (en/ar/ur) instead of the domain's English.
library;

import 'package:tyre_pulse/app/localization/tp_localizations.dart';
import 'package:tyre_pulse/features/accidents/domain/accident_report_intake.dart';

String accidentReportIssueText(
  AppLocalizations l10n,
  AccidentReportIssue issue,
) =>
    switch (issue.code) {
      AccidentReportIssueCode.assetMissing => l10n.accidentIssueAssetMissing,
      AccidentReportIssueCode.siteRequired => l10n.accidentIssueSiteRequired,
      AccidentReportIssueCode.eventTypeRequired =>
        l10n.accidentIssueEventTypeRequired,
      AccidentReportIssueCode.narrativeRequired =>
        l10n.accidentIssueNarrativeRequired,
      AccidentReportIssueCode.futureIncident =>
        l10n.accidentIssueFutureIncident,
      AccidentReportIssueCode.driverNameRequired =>
        l10n.accidentIssueDriverNameRequired,
      AccidentReportIssueCode.safetyQuestions =>
        l10n.accidentIssueSafetyQuestions,
      AccidentReportIssueCode.passengerCount =>
        l10n.accidentIssuePassengerCount,
      AccidentReportIssueCode.injuryDetails => l10n.accidentIssueInjuryDetails,
      AccidentReportIssueCode.emergencyDetails =>
        l10n.accidentIssueEmergencyDetails,
      AccidentReportIssueCode.thirdPartyNajmQuestions =>
        l10n.accidentIssueThirdPartyNajmQuestions,
      AccidentReportIssueCode.thirdPartyDetails =>
        l10n.accidentIssueThirdPartyDetails,
      AccidentReportIssueCode.thirdPartyInvoice =>
        l10n.accidentIssueThirdPartyInvoice,
      AccidentReportIssueCode.najmReference => l10n.accidentIssueNajmReference,
      AccidentReportIssueCode.photosMissing =>
        l10n.accidentIssuePhotosMissing(issue.count),
    };

List<String> accidentReportIssueTexts(
  AppLocalizations l10n,
  Iterable<AccidentReportIssue> issues,
) =>
    <String>[
      for (final AccidentReportIssue issue in issues)
        accidentReportIssueText(l10n, issue),
    ];
