/// The vehicle handover history and signer queue.
///
/// Two scopes: "My handovers" (what this user captured) and "To sign"
/// (handovers awaiting a sign-off, for a supervisor/incharge). Each row opens
/// the detail screen, where the sign-off happens. A new handover is started
/// from the header. On open it flushes the submission queue so anything
/// captured offline earlier is delivered.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tyre_pulse/app/localization/tp_direction.dart'
    show TpDirection, TpIdentifierText;
import 'package:tyre_pulse/app/localization/tp_localizations.dart';
import 'package:tyre_pulse/app/router/routes.dart';
import 'package:tyre_pulse/app/theme/tp_colors.dart';
import 'package:tyre_pulse/app/theme/tp_spacing.dart';
import 'package:tyre_pulse/core/design_system/design_system.dart';
import 'package:tyre_pulse/features/handover/domain/handover_inspection.dart';
import 'package:tyre_pulse/features/handover/domain/handover_payload.dart';
import 'package:tyre_pulse/features/handover/domain/handover_record.dart';
import 'package:tyre_pulse/features/handover/handover_providers.dart';
import 'package:tyre_pulse/features/handover/presentation/handover_copy.dart';
import 'package:tyre_pulse/features/handover/presentation/handover_full_copy.dart';
import 'package:tyre_pulse/features/handover/presentation/handover_ui.dart';
import 'package:tyre_pulse/features/handover/presentation/widgets/handover_type_picker.dart';

enum _HandoverScope { mine, toSign }

class HandoverHistoryScreen extends ConsumerStatefulWidget {
  const HandoverHistoryScreen({super.key});

  @override
  ConsumerState<HandoverHistoryScreen> createState() =>
      _HandoverHistoryScreenState();
}

class _HandoverHistoryScreenState extends ConsumerState<HandoverHistoryScreen> {
  _HandoverScope _scope = _HandoverScope.mine;

  @override
  void initState() {
    super.initState();
    unawaited(_flush());
  }

  Future<void> _flush() async {
    try {
      await ref.read(handoverSyncEngineProvider).flushQueue();
    } on Object {
      // Best effort - a flush failure is the ordinary offline case.
    }
    if (!mounted) return;
    ref
      ..invalidate(handoverPendingCountProvider)
      ..invalidate(handoverQueueSummaryProvider)
      ..invalidate(myHandoversProvider)
      ..invalidate(pendingHandoversProvider);
  }

  Future<void> _refresh() async {
    await _flush();
    ref
      ..invalidate(myHandoversProvider)
      ..invalidate(pendingHandoversProvider);
    await ref.read(
      _scope == _HandoverScope.mine
          ? myHandoversProvider.future
          : pendingHandoversProvider.future,
    );
  }

  void _openNew() {
    unawaited(context.push(const NewHandoverRoute().location));
  }

  void _open(HandoverRecord record) {
    unawaited(
      context.push(
        HandoverDetailRoute(handoverId: HandoverId(record.id)).location,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<int> pending = ref.watch(handoverPendingCountProvider);
    final HandoverQueueSummary summary =
        ref.watch(handoverQueueSummaryProvider).value ??
            const HandoverQueueSummary();
    final AsyncValue<List<HandoverRecord>> records = ref.watch(
      _scope == _HandoverScope.mine
          ? myHandoversProvider
          : pendingHandoversProvider,
    );

    return TpScaffold(
      // New handover is the one floating button below; the app bar no longer
      // repeats it (owner rule: one control per action).
      appBar: TpAppBar(title: l10n.handoverNavTitle),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openNew,
        icon: const Icon(Icons.add),
        label: Text(l10n.handoverNewAction),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                TpSpace.lg,
                TpSpace.md,
                TpSpace.lg,
                TpSpace.sm,
              ),
              child: TpSegmented<_HandoverScope>(
                expanded: true,
                value: _scope,
                options: <TpSegmentedOption<_HandoverScope>>[
                  TpSegmentedOption<_HandoverScope>(
                    value: _HandoverScope.mine,
                    label: l10n.handoverTabMine,
                  ),
                  TpSegmentedOption<_HandoverScope>(
                    value: _HandoverScope.toSign,
                    label: l10n.handoverTabToSign,
                  ),
                ],
                onChanged: (_HandoverScope s) => setState(() => _scope = s),
              ),
            ),
            if ((pending.value ?? 0) > 0)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  TpSpace.lg,
                  0,
                  TpSpace.lg,
                  TpSpace.sm,
                ),
                child: _PendingSyncBanner(
                  count: pending.value!,
                  summary: summary,
                ),
              ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refresh,
                child: records.when(
                  loading: () => const TpLoadingState(),
                  error: (Object error, StackTrace stack) => TpErrorState(
                    error:
                        handoverAsAppError(error, l10n.handoverListLoadFailed),
                    onRetry: _refresh,
                  ),
                  data: (List<HandoverRecord> list) {
                    if (list.isEmpty) {
                      return ListView(
                        children: <Widget>[
                          const SizedBox(height: TpSpace.huge),
                          TpEmptyState(
                            icon: Icons.swap_horiz,
                            title: _scope == _HandoverScope.mine
                                ? l10n.handoverEmptyMineTitle
                                : l10n.handoverEmptyToSignTitle,
                            message: _scope == _HandoverScope.mine
                                ? l10n.handoverEmptyMineMessage
                                : l10n.handoverEmptyToSignMessage,
                            actionLabel: _scope == _HandoverScope.mine
                                ? l10n.handoverNewAction
                                : null,
                            onAction:
                                _scope == _HandoverScope.mine ? _openNew : null,
                          ),
                        ],
                      );
                    }
                    return ListView.separated(
                      // Room at the end so the floating button never covers
                      // the last card.
                      padding: const EdgeInsets.fromLTRB(
                        TpSpace.lg,
                        TpSpace.sm,
                        TpSpace.lg,
                        TpSpace.huge + TpSpace.huge,
                      ),
                      itemCount: list.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: TpSpace.sm),
                      itemBuilder: (BuildContext context, int index) =>
                          _HandoverCard(
                        record: list[index],
                        onTap: () => _open(list[index]),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PendingSyncBanner extends StatelessWidget {
  const _PendingSyncBanner({required this.count, required this.summary});

  final int count;
  final HandoverQueueSummary summary;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TpStatusColors colors =
        TpPalette.of(context).forStatus(TpStatus.warning);
    return TpCard(
      background: colors.soft,
      borderColor: colors.base,
      padding: const EdgeInsets.all(TpSpace.md),
      child: Row(
        children: <Widget>[
          Icon(Icons.cloud_upload_outlined, color: colors.onSoft),
          const SizedBox(width: TpSpace.sm),
          Expanded(
            child: Text(
              key: const Key('handover.syncStatus'),
              <String>[
                if (summary.recordsWaiting > 0)
                  HandoverFullCopy.of(context)
                      .recordsWaiting(summary.recordsWaiting),
                if (summary.photosWaiting > 0)
                  HandoverFullCopy.of(context)
                      .photosWaiting(summary.photosWaiting),
                for (final HandoverRefusedPhotos r in summary.refused)
                  HandoverFullCopy.of(context).photosRefused(
                    TpDirection.isolateLtr(r.assetNo),
                    r.count,
                  ),
              ].join('\n').ifEmpty(l10n.handoverPendingSync),
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: colors.onSoft),
            ),
          ),
          TpStatusChip(
            status: TpStatus.warning,
            label: '$count',
            isCompact: true,
          ),
        ],
      ),
    );
  }
}

class _HandoverCard extends StatelessWidget {
  const _HandoverCard({required this.record, required this.onTap});

  final HandoverRecord record;
  final VoidCallback onTap;

  /// A chip only for a status that needs action or is good news; anything
  /// else (draft, pending, informational) is quiet text.
  static bool _loud(TpStatus s) =>
      s == TpStatus.ok || s == TpStatus.warning || s == TpStatus.critical;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final HandoverFullCopy copy = HandoverFullCopy.of(context);
    final TpPalette palette = TpPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final TextStyle? muted =
        text.bodySmall?.copyWith(color: palette.textSecondary);
    final String? when =
        formatHandoverDateTime(record.handoverAt ?? record.createdAt);
    final String typeLabel = record.handoverType == null
        ? l10n.handoverNavTitle
        : handoverTypeLabel(l10n, record.handoverType!);
    final TpStatus statusTone = handoverStatusTone(record.approvalStatus);
    final String statusLabel = handoverStatusText(l10n, record.approvalStatus);
    final HandoverReceiverDecision? decision = record.receiverDecision;
    final bool unfit = record.fitToDrive == false;
    // One status and one reason: a refusal is not repeated when the card
    // already says Returned or Unfit to drive.
    final bool refusalRepeated = decision == HandoverReceiverDecision.refused &&
        (unfit || statusTone == TpStatus.critical);
    final bool decisionLoud = decision != null &&
        !refusalRepeated &&
        _loud(handoverDecisionTone(decision));
    final bool damaged = record.effectiveDamageCount > 0;
    final List<String> line2 = <String>[
      typeLabel,
      if (record.documentNo != null) record.documentNo!,
    ];
    final bool statusLoud = _loud(statusTone);
    // Same card shape as every other list (owner, 2026-11-29): title and
    // date, then quiet facts, then one chip line at the bottom.
    final List<String> line3 = <String>[
      if (!statusLoud) statusLabel,
      if (decision != null && !decisionLoud && !refusalRepeated)
        copy.decision(decision),
    ];

    return TpCard(
      onTap: onTap,
      padding: const EdgeInsets.all(TpSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: TpIdentifierText(
                  record.assetNo,
                  style: text.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
              ),
              if (when != null) ...<Widget>[
                const SizedBox(width: TpSpace.sm),
                Text(when, style: muted),
              ],
            ],
          ),
          const SizedBox(height: TpSpace.xs),
          Row(
            children: <Widget>[
              TpIcon(
                handoverTypeIcon(record.handoverType ?? HandoverType.checkout),
                size: TpSizing.iconSm,
                color: palette.textSecondary,
              ),
              const SizedBox(width: TpSpace.xs),
              Expanded(child: Text(line2.join(' · '), style: muted)),
            ],
          ),
          if (line3.isNotEmpty) ...<Widget>[
            const SizedBox(height: TpSpace.xs),
            Text(line3.join(' · '), style: muted),
          ],
          if (statusLoud || decisionLoud || unfit || damaged) ...<Widget>[
            const SizedBox(height: TpSpace.sm),
            Wrap(
              spacing: TpSpace.sm,
              runSpacing: TpSpace.xs,
              children: <Widget>[
                if (statusLoud)
                  TpStatusChip(
                    status: statusTone,
                    label: statusLabel,
                    isCompact: true,
                  ),
                if (decisionLoud)
                  TpStatusChip(
                    key: Key('handover.decision.${record.id}'),
                    status: handoverDecisionTone(decision),
                    label: copy.decision(decision),
                    isCompact: true,
                  ),
                if (unfit)
                  TpStatusChip(
                    status: TpStatus.critical,
                    icon: Icons.block,
                    label: copy('unfit'),
                    isCompact: true,
                  ),
                if (damaged)
                  TpStatusChip(
                    status: TpStatus.warning,
                    icon: Icons.report_problem_outlined,
                    label: '${l10n.handoverDamageSectionTitle}: '
                        '${record.effectiveDamageCount}',
                    isCompact: true,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

extension on String {
  String ifEmpty(String fallback) => isEmpty ? fallback : this;
}
