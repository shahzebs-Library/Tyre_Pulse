library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tyre_pulse/app/localization/tp_direction.dart';
import 'package:tyre_pulse/app/localization/tp_localizations.dart';
import 'package:tyre_pulse/app/router/routes.dart';
import 'package:tyre_pulse/app/theme/tp_colors.dart';
import 'package:tyre_pulse/app/theme/tp_spacing.dart';
import 'package:tyre_pulse/core/design_system/design_system.dart';
import 'package:tyre_pulse/core/errors/app_error.dart';
import 'package:tyre_pulse/core/network/supabase_error_mapper.dart';
import 'package:tyre_pulse/core/workspace/workspace_providers.dart';
import 'package:tyre_pulse/features/alerts/alerts_providers.dart';
import 'package:tyre_pulse/features/alerts/domain/tyre_alert.dart';
import 'package:tyre_pulse/features/alerts/presentation/alerts_copy.dart';

class AlertsScreen extends ConsumerStatefulWidget {
  const AlertsScreen({required this.backFallback, super.key});

  final String backFallback;

  @override
  ConsumerState<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends ConsumerState<AlertsScreen> {
  TyreAlertFilter _filter = TyreAlertFilter.all;
  String? _ackingId;

  /// Expo parity (`mobile/app/(app)/alerts.tsx` acknowledge): confirm, write
  /// the resolved `tyre_risk` marker, then refresh so the tyre leaves the
  /// feed. Online only - a failure says so and keeps the alert listed.
  Future<void> _acknowledge(TyreAlert alert, AlertsCopy copy) async {
    if (_ackingId != null) return;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(copy('ackTitle')),
        content: Text(copy('ackBody')),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(copy('cancel')),
          ),
          FilledButton(
            key: const Key('alerts.ack.confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(copy('acknowledge')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _ackingId = alert.id);
    try {
      final workspace = ref.read(workspaceContextProvider);
      await ref.read(alertsRepositoryProvider).acknowledge(
            alert: alert,
            userId: workspace?.userId,
            country: workspace?.activeCountry,
          );
      ref.invalidate(tyreAlertsProvider);
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(copy('ackFailed'))),
        );
      }
    } finally {
      if (mounted) setState(() => _ackingId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AlertsCopy copy = AlertsCopy.of(context);
    final AsyncValue<List<TyreAlert>> alerts = ref.watch(tyreAlertsProvider);

    return TpScaffold(
      backFallback: widget.backFallback,
      appBar: TpAppBar(
        title: copy('title'),
        showBack: Navigator.of(context).canPop(),
        // No filter action here: the counted tabs below are the one filter
        // (the header sheet repeated them, owner 2026-11-29).
      ),
      body: Column(
        children: <Widget>[
          _AlertTabs(
            selected: _filter,
            copy: copy,
            counts: switch (alerts) {
              AsyncData<List<TyreAlert>>(:final List<TyreAlert> value) =>
                <TyreAlertFilter, int>{
                  for (final TyreAlertFilter f in TyreAlertFilter.values)
                    f: value.where((TyreAlert a) => a.matches(f)).length,
                },
              _ => null,
            },
            onSelected: _selectFilter,
          ),
          Expanded(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: alerts.when(
                loading: () => const TpLoadingState(),
                error: (Object error, StackTrace stackTrace) => _AlertsFailure(
                  error: error,
                  copy: copy,
                  onRetry: _refresh,
                ),
                data: (List<TyreAlert> items) => _AlertsList(
                  items: items
                      .where((TyreAlert item) => item.matches(_filter))
                      .toList(growable: false),
                  hasFilter: _filter != TyreAlertFilter.all,
                  copy: copy,
                  onRefresh: _refresh,
                  onOpen: _openInspection,
                  onAcknowledge: (TyreAlert alert) =>
                      unawaited(_acknowledge(alert, copy)),
                  busyId: _ackingId,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _selectFilter(TyreAlertFilter filter) {
    if (_filter == filter) return;
    setState(() => _filter = filter);
  }

  Future<void> _refresh() => ref.refresh(tyreAlertsProvider.future);

  void _openInspection(TyreAlert alert) {
    final String? assetNo = alert.assetNo;
    if (assetNo == null) return;
    GoRouter.of(context).push(
      NewInspectionRoute(
        siteName: alert.site == null ? null : SiteName(alert.site!),
        assetNo: AssetNo(assetNo),
      ).location,
    );
  }
}

/// The one filter on this screen: each tab carries its count, and the chosen
/// one is tinted green and underlined - the same strip Stock Count uses.
class _AlertTabs extends StatelessWidget {
  const _AlertTabs({
    required this.selected,
    required this.copy,
    required this.counts,
    required this.onSelected,
  });

  final TyreAlertFilter selected;
  final AlertsCopy copy;

  /// Null while the feed loads or when it failed: no count is guessed.
  final Map<TyreAlertFilter, int>? counts;
  final ValueChanged<TyreAlertFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final TpPalette palette = TpPalette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        TpSpace.lg,
        TpSpace.md,
        TpSpace.lg,
        TpSpace.sm,
      ),
      child: TpCard(
        padding: EdgeInsets.zero,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(TpRadius.lg),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (final TyreAlertFilter filter
                    in TyreAlertFilter.values) ...<Widget>[
                  if (filter != TyreAlertFilter.values.first)
                    VerticalDivider(
                      width: TpBorderWidth.hairline,
                      thickness: TpBorderWidth.hairline,
                      color: palette.border,
                    ),
                  Expanded(
                    child: _AlertTab(
                      filter: filter,
                      label: _filterLabel(copy, filter),
                      count: counts?[filter],
                      selected: selected == filter,
                      onTap: () => onSelected(filter),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AlertTab extends StatelessWidget {
  const _AlertTab({
    required this.filter,
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final TyreAlertFilter filter;
  final String label;
  final int? count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final TpPalette palette = TpPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final Color countColor = switch (filter) {
      TyreAlertFilter.critical when (count ?? 0) > 0 => palette.critical.base,
      TyreAlertFilter.warnings when (count ?? 0) > 0 => palette.warning.base,
      _ => palette.text,
    };
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      value: count == null ? null : '$count',
      child: InkWell(
        key: Key('alerts.filter.${filter.name}'),
        onTap: onTap,
        child: DecoratedBox(
          key: selected ? Key('alerts.filter.${filter.name}.selected') : null,
          decoration: selected
              ? BoxDecoration(
                  color: palette.primary.withValues(alpha: 0.10),
                  border: Border(
                    bottom: BorderSide(
                      color: palette.primary,
                      width: TpBorderWidth.strong,
                    ),
                  ),
                )
              : const BoxDecoration(),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: TpSizing.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: TpSpace.xs,
                vertical: TpSpace.sm,
              ),
              child: Center(
                child: ExcludeSemantics(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        if (count != null)
                          Text(
                            '$count',
                            style: text.titleMedium?.copyWith(
                              color: countColor,
                              fontWeight: FontWeight.w800,
                              height: 1.1,
                              fontFeatures: const <FontFeature>[
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        Text(
                          label,
                          maxLines: 1,
                          style: text.bodySmall?.copyWith(
                            color:
                                selected ? palette.text : palette.textSecondary,
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AlertsList extends StatelessWidget {
  const _AlertsList({
    required this.items,
    required this.hasFilter,
    required this.copy,
    required this.onRefresh,
    required this.onOpen,
    required this.onAcknowledge,
    required this.busyId,
  });

  final ValueChanged<TyreAlert> onAcknowledge;
  final String? busyId;
  final List<TyreAlert> items;
  final bool hasFilter;
  final AlertsCopy copy;
  final Future<void> Function() onRefresh;
  final ValueChanged<TyreAlert> onOpen;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: items.isEmpty
          ? ListView(
              key: const Key('alerts.empty.list'),
              physics: const AlwaysScrollableScrollPhysics(),
              children: <Widget>[
                SizedBox(
                  height: MediaQuery.sizeOf(context).height * 0.58,
                  child: TpEmptyState(
                    icon: Icons.notifications_none_rounded,
                    title: copy('emptyTitle'),
                    message: hasFilter
                        ? copy('emptyFilter')
                        : AppLocalizations.of(context).alertsEmptyMessage,
                  ),
                ),
              ],
            )
          : ListView.separated(
              key: const Key('alerts.list'),
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                TpSpace.lg,
                TpSpace.xs,
                TpSpace.lg,
                TpSpace.xxxl,
              ),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: TpSpace.sm),
              itemBuilder: (BuildContext context, int index) {
                final TyreAlert alert = items[index];
                return _AlertCard(
                  alert: alert,
                  copy: copy,
                  onTap: alert.assetNo == null ? null : () => onOpen(alert),
                  onAcknowledge: () => onAcknowledge(alert),
                  acknowledging: busyId == alert.id,
                );
              },
            ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  const _AlertCard({
    required this.alert,
    required this.copy,
    required this.onTap,
    required this.onAcknowledge,
    required this.acknowledging,
  });

  final TyreAlert alert;
  final AlertsCopy copy;
  final VoidCallback? onTap;
  final VoidCallback onAcknowledge;
  final bool acknowledging;

  @override
  Widget build(BuildContext context) {
    final TpPalette palette = TpPalette.of(context);
    final TpStatusColors tone = palette.forStatus(alert.status);
    final String asset = alert.assetNo ?? copy('unknownAsset');

    return Semantics(
      container: true,
      label: '${alert.riskLevel}, $asset',
      button: onTap != null,
      child: TpCard(
        onTap: onTap,
        padding: const EdgeInsets.all(TpSpace.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: tone.soft,
                    shape: BoxShape.circle,
                  ),
                  child: SizedBox(
                    width: 40,
                    height: 40,
                    child: Icon(
                      alert.isCritical
                          ? Icons.priority_high_rounded
                          : Icons.warning_amber_rounded,
                      size: TpSizing.iconMd,
                      color: tone.base,
                    ),
                  ),
                ),
                const SizedBox(width: TpSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      TpIdentifierText(
                        asset,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: TpSpace.xs),
                      _AlertDetailLine(alert: alert, copy: copy),
                      if (alert.issueDate != null) ...<Widget>[
                        const SizedBox(height: TpSpace.xs),
                        Text(
                          alert.issueDate!,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: palette.textMuted,
                                  ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                if (alert.treadDepthMm != null) ...<Widget>[
                  const SizedBox(width: TpSpace.sm),
                  // The measurement is the reason for the alert: the one
                  // figure on the card, beside the asset.
                  Text(
                    '${_formatNumber(alert.treadDepthMm!)} mm',
                    key: Key('alerts.metric.${alert.id}'),
                    textDirection: TextDirection.ltr,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: tone.base,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ],
                if (onTap != null) ...<Widget>[
                  const SizedBox(width: TpSpace.xs),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: palette.textMuted,
                  ),
                ],
              ],
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 44),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  key: Key('alerts.ack.${alert.id}'),
                  onPressed: acknowledging ? null : onAcknowledge,
                  icon: acknowledging
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.done_all_rounded, size: 18),
                  label: Text(copy('acknowledge')),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AlertDetailLine extends StatelessWidget {
  const _AlertDetailLine({required this.alert, required this.copy});

  final TyreAlert alert;
  final AlertsCopy copy;

  @override
  Widget build(BuildContext context) {
    final TpPalette palette = TpPalette.of(context);
    // One line of text: two Flexible pieces in a Row shared the width
    // 50/50 and cut "Tread depth is low" in half.
    final List<String> parts = <String>[
      // First-strong isolate keeps a Latin position code in order in Arabic.
      if (alert.position != null) '\u2068${alert.position}\u2069',
      if (alert.treadDepthMm != null) copy('treadLow'),
    ];
    final String? fallback = alert.site ?? alert.brand ?? alert.serialNo;
    if (parts.isEmpty) parts.add(fallback ?? alert.riskLevel);
    return Text(
      parts.join(' \u2022 '),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: palette.textSecondary,
          ),
    );
  }
}

class _AlertsFailure extends StatelessWidget {
  const _AlertsFailure({
    required this.error,
    required this.copy,
    required this.onRetry,
  });

  final Object error;
  final AlertsCopy copy;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final AppError? source = switch (error) {
      final SupabaseFailure failure => failure.error,
      final AppError appError => appError,
      _ => null,
    };
    if (source?.kind == AppErrorKind.network ||
        (source?.kind == AppErrorKind.server && source!.isRetryable)) {
      return TpBackendUnavailableState(
        detail: copy('loadError'),
        onRetry: () => unawaited(onRetry()),
      );
    }
    return TpErrorState(
      error: AppError(
        kind: source?.kind ?? AppErrorKind.unknown,
        message: copy('loadError'),
        technical: source?.technical,
        cause: source?.cause ?? error,
        isRetryable: true,
      ),
      onRetry: () => unawaited(onRetry()),
    );
  }
}

String _filterLabel(AlertsCopy copy, TyreAlertFilter filter) =>
    switch (filter) {
      TyreAlertFilter.all => copy('all'),
      TyreAlertFilter.critical => copy('critical'),
      TyreAlertFilter.warnings => copy('warnings'),
      TyreAlertFilter.info => copy('info'),
    };

String _formatNumber(num value) {
  final double decimal = value.toDouble();
  return decimal == decimal.truncateToDouble()
      ? decimal.toInt().toString()
      : decimal.toStringAsFixed(1);
}
