/// The receiving driver's decision on a handover: Accept, Accept with notes,
/// or Refuse (a reason is required), sent through `decide_handover_receipt`.
/// The server is the authority on who may decide; this panel is only shown
/// when `canDecideHandoverReceipt` (the same rule) allows it.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tyre_pulse/app/theme/tp_colors.dart';
import 'package:tyre_pulse/app/theme/tp_spacing.dart';
import 'package:tyre_pulse/core/design_system/design_system.dart';
import 'package:tyre_pulse/features/handover/data/handover_remote_repository.dart';
import 'package:tyre_pulse/features/handover/domain/handover_inspection.dart';
import 'package:tyre_pulse/features/handover/domain/handover_record.dart';
import 'package:tyre_pulse/features/handover/handover_providers.dart';
import 'package:tyre_pulse/features/handover/presentation/handover_full_copy.dart';
import 'package:tyre_pulse/features/handover/presentation/handover_ui.dart';
import 'package:tyre_pulse/features/handover/presentation/widgets/handover_wizard_parts.dart';

class HandoverReceiverPanel extends ConsumerStatefulWidget {
  const HandoverReceiverPanel({
    required this.record,
    required this.onDecided,
    super.key,
  });

  final HandoverRecord record;
  final Future<void> Function() onDecided;

  @override
  ConsumerState<HandoverReceiverPanel> createState() =>
      _HandoverReceiverPanelState();
}

class _HandoverReceiverPanelState extends ConsumerState<HandoverReceiverPanel> {
  HandoverReceiverDecision? _decision;
  final TextEditingController _note = TextEditingController();
  bool _reviewed = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _reviewed = widget.record.openIssuesReviewed;
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  String _issueMessage(HandoverFullCopy copy, HandoverReceiptIssue issue) =>
      switch (issue) {
        HandoverReceiptIssue.missingReason => copy('needReason'),
        HandoverReceiptIssue.missingNote => copy('needNote'),
        HandoverReceiptIssue.openIssuesNotReviewed => copy('needReviewed'),
        HandoverReceiptIssue.invalidDecision => copy('recvIntro'),
      };

  String _reasonMessage(HandoverFullCopy copy, HandoverReceiptResult r) =>
      switch (r.reason) {
        'reason_required' => copy('needReason'),
        'review_open_issues' => copy('needReviewed'),
        'forbidden' => copy('recvForbidden'),
        'already_decided' => copy('recvAlready'),
        'not_signed_yet' => copy('recvNotSignedYet'),
        'unavailable' => copy('recvUnavailable'),
        'offline' => copy('recvOffline'),
        _ => r.message ?? copy('recvFailed'),
      };

  Future<void> _send() async {
    final HandoverFullCopy copy = HandoverFullCopy.of(context);
    final HandoverReceiverDecision? decision = _decision;
    final List<HandoverReceiptIssue> issues = validateReceiverDecision(
      decision: decision ?? HandoverReceiverDecision.pending,
      note: _note.text,
      hasPreviousHandover: widget.record.previousHandoverId != null,
      reviewedOpenIssues: _reviewed,
    );
    if (issues.isNotEmpty) {
      await showHandoverInfoDialog(
        context,
        title: copy('recvTitle'),
        message: _issueMessage(copy, issues.first),
      );
      return;
    }
    setState(() => _busy = true);
    final HandoverReceiptResult result =
        await ref.read(handoverRemoteRepositoryProvider).decideReceipt(
              HandoverReceiptInput(
                handoverId: widget.record.id,
                decision: decision!,
                note: _note.text,
                reviewedOpenIssues: _reviewed,
              ),
            );
    if (!mounted) return;
    setState(() => _busy = false);
    await showHandoverInfoDialog(
      context,
      title: copy('recvTitle'),
      message: result.ok ? copy('recvDone') : _reasonMessage(copy, result),
    );
    if (result.ok || result.reason == 'already_decided') {
      ref
        ..invalidate(myHandoversProvider)
        ..invalidate(pendingHandoversProvider);
      await widget.onDecided();
    }
  }

  @override
  Widget build(BuildContext context) {
    final HandoverFullCopy copy = HandoverFullCopy.of(context);
    final TpPalette palette = TpPalette.of(context);
    final bool needsNote = _decision == HandoverReceiverDecision.refused ||
        _decision == HandoverReceiverDecision.acceptedWithNotes;
    return TpCard(
      key: const Key('handover.receiverPanel'),
      borderColor: palette.primary,
      child: IgnorePointer(
        ignoring: _busy,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              copy('recvTitle'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: TpSpace.xs),
            Text(
              copy('recvIntro'),
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: palette.textMuted),
            ),
            const SizedBox(height: TpSpace.md),
            HandoverChoice<HandoverReceiverDecision>(
              key: const Key('handover.receiverDecision'),
              value: _decision,
              options: <(HandoverReceiverDecision, String, IconData?)>[
                (
                  HandoverReceiverDecision.accepted,
                  copy('accept'),
                  Icons.check,
                ),
                (
                  HandoverReceiverDecision.acceptedWithNotes,
                  copy('acceptNotes'),
                  Icons.edit_note,
                ),
                (
                  HandoverReceiverDecision.refused,
                  copy('refuse'),
                  Icons.block,
                ),
              ],
              onChanged: (HandoverReceiverDecision d) =>
                  setState(() => _decision = d),
            ),
            if (needsNote) ...<Widget>[
              const SizedBox(height: TpSpace.md),
              TpInput(
                key: const Key('handover.receiverNote'),
                label: _decision == HandoverReceiverDecision.refused
                    ? copy('recvReason')
                    : copy('recvNote'),
                controller: _note,
                maxLines: 3,
                isRequired: true,
                textCapitalization: TextCapitalization.sentences,
              ),
            ],
            if (widget.record.previousHandoverId != null)
              Material(
                type: MaterialType.transparency,
                child: CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _reviewed,
                  onChanged: (bool? v) =>
                      setState(() => _reviewed = v ?? false),
                  title: Text(copy('recvReviewed')),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
              ),
            const SizedBox(height: TpSpace.md),
            TpButton.primary(
              key: const Key('handover.receiverSend'),
              label: copy('recvSend'),
              icon: Icons.send_outlined,
              isBusy: _busy,
              onPressed: _busy ? null : () => unawaited(_send()),
            ),
          ],
        ),
      ),
    );
  }
}
