/// ARB text for a checklist sign-off rung. The domain's [stageLabel] and
/// [ApprovalRung.label] stay English-only parity fallbacks and are never
/// shown on screen; screens use this instead.
library;

import 'package:tyre_pulse/app/localization/tp_localizations.dart';
import 'package:tyre_pulse/features/approvals/domain/checklist_approval.dart';

String checklistApprovalStageText(
  AppLocalizations l10n,
  ApprovalStage stage, {
  required bool twoStage,
}) =>
    switch (stage) {
      ApprovalStage.areaManager => l10n.checklistApprovalStageAreaManager,
      ApprovalStage.supervisor => twoStage
          ? l10n.checklistApprovalStageSupervisor
          : l10n.checklistApprovalStageApproval,
    };
