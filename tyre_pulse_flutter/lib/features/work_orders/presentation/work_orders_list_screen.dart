/// Work Orders - the permission-gated, live maintenance job-card list.
///
/// Reads stay bounded through [WorkOrderRepository.listRecent]. Create and
/// status changes keep their existing queued command paths; this presentation
/// pass changes hierarchy only and never presents a queued change as synced.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tyre_pulse/app/localization/tp_direction.dart';
import 'package:tyre_pulse/app/localization/tp_localizations.dart';
import 'package:tyre_pulse/app/router/back_navigation.dart';
import 'package:tyre_pulse/app/router/routes.dart';
import 'package:tyre_pulse/app/theme/tp_colors.dart';
import 'package:tyre_pulse/app/theme/tp_spacing.dart';
import 'package:tyre_pulse/core/design_system/design_system.dart';
import 'package:tyre_pulse/core/errors/app_error.dart';
import 'package:tyre_pulse/core/network/supabase_error_mapper.dart';
import 'package:tyre_pulse/core/workspace/workspace_context.dart';
import 'package:tyre_pulse/core/workspace/workspace_providers.dart';
import 'package:tyre_pulse/features/work_orders/data/work_order_item.dart';
import 'package:tyre_pulse/features/work_orders/domain/work_order_status.dart';
import 'package:tyre_pulse/features/work_orders/presentation/widgets/create_work_order_sheet.dart';
import 'package:tyre_pulse/features/work_orders/presentation/widgets/work_order_badges.dart';
import 'package:tyre_pulse/features/work_orders/work_orders_providers.dart';

enum _WorkOrdersFilter { all, inProgress, completed }

abstract final class WorkOrdersListScreenKeys {
  static const Key filters = Key('workOrders.list.filters');
  static const Key results = Key('workOrders.list.results');
  static Key row(String id) => Key('workOrders.list.row.$id');
  static Key advance(String id) => Key('workOrders.list.advance.$id');
}

class WorkOrdersListScreen extends ConsumerStatefulWidget {
  const WorkOrdersListScreen({
    required this.route,
    this.leadingActions = const <Widget>[],
    super.key,
  });

  final WorkOrdersRoute route;

  /// Extra app-bar actions placed before the filter and add buttons (the
  /// Workshop board adds "Jobs to check" here).
  final List<Widget> leadingActions;

  @override
  ConsumerState<WorkOrdersListScreen> createState() =>
      _WorkOrdersListScreenState();
}

class _WorkOrdersListScreenState extends ConsumerState<WorkOrdersListScreen> {
  bool _loading = true;
  AppError? _error;
  List<WorkOrderItem> _items = const <WorkOrderItem>[];
  _WorkOrdersFilter _filter = _WorkOrdersFilter.inProgress;
  String? _advancingId;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final List<WorkOrderItem> items = await ref
          .read(workOrderRepositoryProvider)
          .listRecent(country: ref.read(activeCountryProvider));
      if (!mounted) return;
      setState(() {
        _items = items;
        _loading = false;
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _error = _asAppError(context, error);
        _loading = false;
      });
    }
  }

  Future<void> _openCreateSheet() async {
    final bool? created = await showCreateWorkOrderSheet(context);
    if (!mounted || created != true) return;
    _showSnack(AppLocalizations.of(context).workOrderSavedMessage);
    unawaited(_load());
  }

  void _open(WorkOrderItem item) => context.push(
        WorkOrderDetailRoute(workOrderId: WorkOrderId(item.id)).location,
      );

  Future<void> _advance(WorkOrderItem item) async {
    if (_advancingId != null) return;
    final WorkspaceContext? workspace = ref.read(workspaceContextProvider);
    if (workspace == null) return;

    setState(() => _advancingId = item.id);
    try {
      await ref
          .read(workOrderRepositoryProvider)
          .advanceStatus(workspace: workspace, current: item);
      if (!mounted) return;
      _showSnack(AppLocalizations.of(context).workOrderStatusQueuedMessage);
      await _load();
    } on Object {
      if (!mounted) return;
      _showSnack(AppLocalizations.of(context).workOrderSaveFailedMessage);
    } finally {
      if (mounted) setState(() => _advancingId = null);
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  List<WorkOrderItem> get _shown => switch (_filter) {
        _WorkOrdersFilter.all => _items,
        _WorkOrdersFilter.inProgress => _items
            .where(
              (WorkOrderItem item) =>
                  item.status?.trim().toLowerCase() == 'in progress',
            )
            .toList(growable: false),
        _WorkOrdersFilter.completed => _items
            .where(
              (WorkOrderItem item) =>
                  item.status?.trim().toLowerCase() == 'completed',
            )
            .toList(growable: false),
      };

  int _countOf(String status) => _items
      .where(
        (WorkOrderItem item) => item.status?.trim().toLowerCase() == status,
      )
      .length;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String fallback = TpBackFallbacks.forRoute(widget.route);
    return TpScaffold(
      backFallback: fallback,
      // The grey canvas with white cards, like every other list (the white
      // canvas made the cards disappear).
      appBar: TpAppBar(
        // The counts are said once, in the filter strip below (owner rule:
        // one fact once, one filter control).
        title: l10n.workOrdersNavTitle,
        backFallback: fallback,
        actions: <Widget>[
          ...widget.leadingActions,
          IconButton(
            icon: const Icon(Icons.add_rounded),
            tooltip: l10n.workOrderNewTitle,
            onPressed: () => unawaited(_openCreateSheet()),
          ),
        ],
      ),
      body: _body(l10n),
    );
  }

  Widget _body(AppLocalizations l10n) {
    if (_loading) return const TpLoadingState();
    if (_error != null) return TpErrorState(error: _error!, onRetry: _load);
    final List<WorkOrderItem> shown = _shown;

    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(
            TpSpace.lg,
            TpSpace.md,
            TpSpace.lg,
            TpSpace.md,
          ),
          // One strip: each status's count, and the list's only filter.
          child: _FilterStrip(
            key: WorkOrdersListScreenKeys.filters,
            selected: _filter,
            onSelect: (_WorkOrdersFilter f) => setState(() => _filter = f),
            segments: <(_WorkOrdersFilter, int, String)>[
              (_WorkOrdersFilter.all, _items.length, l10n.workOrdersFilterAll),
              (
                _WorkOrdersFilter.inProgress,
                _countOf('in progress'),
                l10n.workOrderAdvanceToInProgress,
              ),
              (
                _WorkOrdersFilter.completed,
                _countOf('completed'),
                l10n.workOrderAdvanceToCompleted,
              ),
            ],
          ),
        ),
        Expanded(
          child: shown.isEmpty
              ? RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    children: <Widget>[
                      SizedBox(
                        height: MediaQuery.sizeOf(context).height * 0.55,
                        child: TpEmptyState(
                          icon: Icons.build_circle_outlined,
                          title: l10n.workOrdersEmptyTitle,
                          message: l10n.workOrdersEmptyMessage,
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.separated(
                    key: WorkOrdersListScreenKeys.results,
                    padding: const EdgeInsets.fromLTRB(
                      TpSpace.lg,
                      0,
                      TpSpace.lg,
                      TpSpace.xxxl,
                    ),
                    itemCount: shown.length,
                    separatorBuilder: (BuildContext context, int index) =>
                        const SizedBox(height: TpSpace.sm),
                    itemBuilder: (BuildContext context, int index) {
                      final WorkOrderItem item = shown[index];
                      return _WorkOrderRow(
                        item: item,
                        isAdvancing: _advancingId == item.id,
                        // Every row in the In progress view is in progress:
                        // its status is not repeated on each card.
                        showStatus: _filter != _WorkOrdersFilter.inProgress,
                        onTap: () => _open(item),
                        onAdvance: () => unawaited(_advance(item)),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }
}

AppError _asAppError(BuildContext context, Object error) {
  if (error is AppError) return error;
  if (error is SupabaseFailure) return error.error;
  return AppError(
    kind: AppErrorKind.unknown,
    message: AppLocalizations.of(context).workOrdersLoadErrorMessage,
    technical: error.toString(),
    cause: error,
    isRetryable: true,
  );
}

class _WorkOrderRow extends StatelessWidget {
  const _WorkOrderRow({
    required this.item,
    required this.isAdvancing,
    required this.showStatus,
    required this.onTap,
    required this.onAdvance,
  });

  final WorkOrderItem item;
  final bool isAdvancing;

  /// False when the list is already filtered to this row's status.
  final bool showStatus;
  final VoidCallback onTap;
  final VoidCallback onAdvance;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TpPalette palette = TpPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final TextStyle? muted = text.bodySmall?.copyWith(
      color: palette.textSecondary,
    );
    final String? next = nextWorkOrderStatus(item.status);
    final String? priority = item.priority?.trim();
    final String title = item.description?.trim().isNotEmpty == true
        ? item.description!.trim()
        : workOrderWorkTypeLabel(l10n, item.workType);
    // Colour only where it means something: a completed job (good news) and
    // a High / Critical priority (needs action). Other statuses and Low /
    // Medium priority are quiet text.
    final WorkOrderTone statusTone = workOrderStatusTone(item.status);
    final bool statusChip = statusTone == WorkOrderTone.ok;
    final bool urgent = priority != null &&
        priority.isNotEmpty &&
        workOrderPriorityTone(priority) == WorkOrderTone.critical;
    final List<String> metaText = <String>[
      if (item.site?.trim().isNotEmpty == true) item.site!.trim(),
      if (item.openedAt?.trim().isNotEmpty == true)
        _formatTimestamp(item.openedAt!) ?? l10n.valueNotMeasured,
      if (showStatus && !statusChip) workOrderStatusLabel(l10n, item.status),
      if (priority != null && priority.isNotEmpty && !urgent)
        workOrderPriorityOptionLabel(l10n, priority),
    ];

    // Each job is its own card with space between (owner, 2026-11-29).
    return Material(
      color: palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(TpRadius.lg),
        side: BorderSide(color: palette.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: WorkOrdersListScreenKeys.row(item.id),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(TpSpace.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: TpSpace.xs),
                    TpIdentifierText(
                      <String>[
                        item.assetNo ?? l10n.valueNotMeasured,
                        if (item.workOrderNo != null) item.workOrderNo!,
                      ].join(' · '),
                      style: muted,
                    ),
                    if (metaText.isNotEmpty) ...<Widget>[
                      const SizedBox(height: TpSpace.xs),
                      Text(metaText.join(' · '), style: muted),
                    ],
                    if (statusChip && showStatus || urgent) ...<Widget>[
                      const SizedBox(height: TpSpace.sm),
                      Wrap(
                        spacing: TpSpace.sm,
                        runSpacing: TpSpace.xs,
                        children: <Widget>[
                          if (statusChip && showStatus)
                            WorkOrderStatusChip(
                              status: item.status,
                              isCompact: true,
                            ),
                          if (urgent)
                            WorkOrderPriorityChip(
                              priority: priority,
                              isCompact: true,
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (next != null) ...<Widget>[
                const SizedBox(width: TpSpace.sm),
                _AdvanceButton(
                  key: WorkOrdersListScreenKeys.advance(item.id),
                  label: next == kWorkOrderStatusInProgress
                      ? l10n.workOrderAdvanceToInProgress
                      : l10n.workOrderMarkComplete,
                  isBusy: isAdvancing,
                  onPressed: onAdvance,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The list's counts as one short strip (the same strip as Stock Count): a
/// number and a one-line label per status, divided by hairlines. A tap
/// filters the list; the chosen count is tinted and underlined.
class _FilterStrip extends StatelessWidget {
  const _FilterStrip({
    required this.segments,
    required this.selected,
    required this.onSelect,
    super.key,
  });

  final List<(_WorkOrdersFilter, int, String)> segments;
  final _WorkOrdersFilter selected;
  final ValueChanged<_WorkOrdersFilter> onSelect;

  @override
  Widget build(BuildContext context) {
    final TpPalette palette = TpPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    return TpCard(
      padding: EdgeInsets.zero,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (int i = 0; i < segments.length; i++) ...<Widget>[
              if (i > 0)
                VerticalDivider(
                  width: TpBorderWidth.hairline,
                  thickness: TpBorderWidth.hairline,
                  color: palette.border,
                ),
              Expanded(
                child: Semantics(
                  button: true,
                  selected: selected == segments[i].$1,
                  label: '${segments[i].$2} ${segments[i].$3}',
                  excludeSemantics: true,
                  child: InkWell(
                    key: Key('workOrders.list.filter.${segments[i].$1.name}'),
                    onTap: () => onSelect(segments[i].$1),
                    child: DecoratedBox(
                      decoration: selected == segments[i].$1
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
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: TpSpace.xs,
                          vertical: TpSpace.md,
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text.rich(
                            TextSpan(
                              children: <InlineSpan>[
                                TextSpan(
                                  text: '${segments[i].$2}',
                                  style: text.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: palette.text,
                                    fontFeatures: const <FontFeature>[
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                                TextSpan(
                                  text: ' ${segments[i].$3}',
                                  style: text.bodySmall?.copyWith(
                                    color: palette.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            maxLines: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AdvanceButton extends StatelessWidget {
  const _AdvanceButton({
    required this.label,
    required this.isBusy,
    required this.onPressed,
    super.key,
  });

  final String label;
  final bool isBusy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final TpPalette palette = TpPalette.of(context);
    return SizedBox(
      width: TpSizing.minTouchTarget,
      height: TpSizing.minTouchTarget,
      child: InkWell(
        onTap: isBusy ? null : onPressed,
        borderRadius: BorderRadius.circular(TpRadius.md),
        child: Center(
          child: isBusy
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Tooltip(
                  message: label,
                  child: Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: TpSizing.iconSm,
                    color: palette.primary,
                  ),
                ),
        ),
      ),
    );
  }
}

String? _formatTimestamp(String iso) {
  final DateTime? parsed = DateTime.tryParse(iso);
  if (parsed == null) return null;
  final DateTime local = parsed.toLocal();
  final String y = local.year.toString().padLeft(4, '0');
  final String m = local.month.toString().padLeft(2, '0');
  final String d = local.day.toString().padLeft(2, '0');
  final String hh = local.hour.toString().padLeft(2, '0');
  final String mm = local.minute.toString().padLeft(2, '0');
  return '$y-$m-$d $hh:$mm';
}
