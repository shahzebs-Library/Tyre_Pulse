/// One live work order, reached independently from a list or notification.
///
/// The light layout follows the approved Work Order mock and the dark layout
/// follows the approved Job Details mock. Only columns already decoded by
/// [WorkOrderItem] are rendered. The existing status advance remains queued
/// through [WorkOrderRepository.advanceStatus] and retains its disclosure.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
import 'package:tyre_pulse/features/work_orders/presentation/widgets/work_order_badges.dart';
import 'package:tyre_pulse/features/work_orders/work_orders_providers.dart';

enum _DetailMenu { refresh }

abstract final class WorkOrderDetailScreenKeys {
  static const Key header = Key('workOrder.detail.header');
  static const Key tabs = Key('workOrder.detail.tabs');
  static const Key lifecycle = Key('workOrder.detail.lifecycle');
  static const Key assetImage = Key('workOrder.detail.assetImage');
  static const Key bottomAction = Key('workOrder.detail.bottomAction');
}

class WorkOrderDetailScreen extends ConsumerStatefulWidget {
  const WorkOrderDetailScreen({required this.route, super.key});

  final WorkOrderDetailRoute route;

  @override
  ConsumerState<WorkOrderDetailScreen> createState() =>
      _WorkOrderDetailScreenState();
}

class _WorkOrderDetailScreenState extends ConsumerState<WorkOrderDetailScreen> {
  bool _loading = true;
  AppError? _error;
  WorkOrderItem? _item;
  bool _advancing = false;

  String get _workOrderId => widget.route.workOrderId.value;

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
      final WorkOrderItem? item =
          await ref.read(workOrderRepositoryProvider).byId(_workOrderId);
      if (!mounted) return;
      setState(() {
        _item = item;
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

  Future<void> _advance() async {
    final WorkOrderItem? item = _item;
    if (item == null || _advancing) return;
    final WorkspaceContext? workspace = ref.read(workspaceContextProvider);
    if (workspace == null) return;

    setState(() => _advancing = true);
    try {
      await ref
          .read(workOrderRepositoryProvider)
          .advanceStatus(workspace: workspace, current: item);
      if (!mounted) return;
      await _load();
      if (!mounted) return;
      final AppLocalizations l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(l10n.workOrderStatusQueuedMessage)),
        );
    } on Object {
      if (!mounted) return;
      final AppLocalizations l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(l10n.workOrderSaveFailedMessage)),
        );
    } finally {
      if (mounted) setState(() => _advancing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String fallback = TpBackFallbacks.forRoute(widget.route);
    final WorkOrderItem? item = _item;
    final TpPalette palette = TpPalette.of(context);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return DefaultTabController(
      length: 4,
      child: TpScaffold(
        backFallback: fallback,
        // The grey canvas in both themes, so the cards read as cards.
        backgroundColor: palette.background,
        appBar: TpAppBar(
          title: l10n.workOrderDetailTitle,
          backFallback: fallback,
          actions: item == null
              ? null
              : <Widget>[
                  PopupMenuButton<_DetailMenu>(
                    icon: const Icon(Icons.more_vert_rounded),
                    onSelected: (_) => unawaited(_load()),
                    itemBuilder: (BuildContext context) =>
                        <PopupMenuEntry<_DetailMenu>>[
                      PopupMenuItem<_DetailMenu>(
                        value: _DetailMenu.refresh,
                        child: Text(l10n.actionRetry),
                      ),
                    ],
                  ),
                ],
        ),
        body: _body(l10n, item, isDark: isDark),
        bottomNavigationBar: _bottomAction(l10n, item),
      ),
    );
  }

  Widget? _bottomAction(AppLocalizations l10n, WorkOrderItem? item) {
    if (item == null || _loading || _error != null) return null;
    final String? next = nextWorkOrderStatus(item.status);
    if (next == null) return null;
    final TpPalette palette = TpPalette.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(top: BorderSide(color: palette.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            TpSpace.lg,
            TpSpace.sm,
            TpSpace.lg,
            TpSpace.sm,
          ),
          child: TpButton.primary(
            key: WorkOrderDetailScreenKeys.bottomAction,
            label: next == kWorkOrderStatusInProgress
                ? l10n.workOrderAdvanceToInProgress
                : l10n.workOrderMarkComplete,
            isBusy: _advancing,
            isFullWidth: true,
            onPressed: _advancing ? null : _advance,
          ),
        ),
      ),
    );
  }

  Widget _body(
    AppLocalizations l10n,
    WorkOrderItem? item, {
    required bool isDark,
  }) {
    if (_loading) return const TpLoadingState();
    if (_error != null) return TpErrorState(error: _error!, onRetry: _load);
    if (item == null) {
      return TpEmptyState(
        icon: Icons.help_outline,
        title: l10n.workOrderNotFoundTitle,
        message: l10n.workOrderNotFoundMessage,
      );
    }
    return isDark
        ? _DarkJobBody(item: item, l10n: l10n, onRefresh: _load)
        : _LightWorkOrderBody(item: item, l10n: l10n, onRefresh: _load);
  }
}

class _LightWorkOrderBody extends StatelessWidget {
  const _LightWorkOrderBody({
    required this.item,
    required this.l10n,
    required this.onRefresh,
  });

  final WorkOrderItem item;
  final AppLocalizations l10n;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final TpPalette palette = TpPalette.of(context);
    final String workType = workOrderWorkTypeLabel(l10n, item.workType);
    return Column(
      children: <Widget>[
        Padding(
          key: WorkOrderDetailScreenKeys.header,
          padding: const EdgeInsets.fromLTRB(
            TpSpace.lg,
            TpSpace.md,
            TpSpace.lg,
            TpSpace.sm,
          ),
          child: TpCard(
            padding: const EdgeInsets.all(TpSpace.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: TpIdentifierText(
                        item.assetNo ?? l10n.valueNotMeasured,
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    const SizedBox(width: TpSpace.sm),
                    WorkOrderStatusChip(status: item.status, isCompact: true),
                  ],
                ),
                const SizedBox(height: TpSpace.xs),
                // The job, said once here in full (the Details tab no longer
                // repeats it).
                Text(
                  _display(item.description, l10n),
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                ),
                if (item.site?.trim().isNotEmpty == true) ...<Widget>[
                  const SizedBox(height: TpSpace.xs),
                  Text(
                    item.site!.trim(),
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: palette.textSecondary),
                  ),
                ],
                const SizedBox(height: TpSpace.md),
                Divider(height: 1, color: palette.border),
                const SizedBox(height: TpSpace.md),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: _CompactFact(
                        label: l10n.workOrderPriorityLabel,
                        child: _PriorityValue(item: item, l10n: l10n),
                      ),
                    ),
                    const SizedBox(width: TpSpace.md),
                    Expanded(
                      child: _CompactFact(
                        label: l10n.workOrderFieldOpened,
                        child: Text(
                          _formatTimestamp(item.openedAt) ??
                              l10n.valueNotMeasured,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: TpSpace.md),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: _CompactFact(
                        label: l10n.workOrderFieldWorkType,
                        child: Text(workType),
                      ),
                    ),
                    const SizedBox(width: TpSpace.md),
                    Expanded(
                      child: _CompactFact(
                        label: l10n.workOrderFieldStarted,
                        child: Text(
                          _formatTimestamp(item.startedAt) ??
                              l10n.valueNotMeasured,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        TabBar(
          key: WorkOrderDetailScreenKeys.tabs,
          // Scrollable so a long label (Checklists, Arabic) is never cut.
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          indicatorColor: palette.primary,
          labelColor: palette.primary,
          unselectedLabelColor: palette.textSecondary,
          tabs: <Widget>[
            Tab(text: l10n.workOrderDescriptionLabel),
            Tab(text: l10n.tabChecklists),
            Tab(text: l10n.inspectionNotesLabel),
            Tab(text: l10n.tabHistory),
          ],
        ),
        Expanded(
          child: TabBarView(
            children: <Widget>[
              _DetailTab(item: item, l10n: l10n, onRefresh: onRefresh),
              _NotConfiguredTab(l10n: l10n),
              _NotConfiguredTab(l10n: l10n),
              _HistoryTab(item: item, l10n: l10n, onRefresh: onRefresh),
            ],
          ),
        ),
      ],
    );
  }
}

class _DarkJobBody extends StatelessWidget {
  const _DarkJobBody({
    required this.item,
    required this.l10n,
    required this.onRefresh,
  });

  final WorkOrderItem item;
  final AppLocalizations l10n;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final String workType = workOrderWorkTypeLabel(l10n, item.workType);
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          TpSpace.lg,
          TpSpace.md,
          TpSpace.lg,
          TpSpace.xxxl,
        ),
        children: <Widget>[
          TpCard(
            margin: const EdgeInsets.only(bottom: TpSpace.sm),
            child: Column(
              key: WorkOrderDetailScreenKeys.header,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: TpIdentifierText(
                        item.workOrderNo ?? l10n.valueNotMeasured,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                    const SizedBox(width: TpSpace.sm),
                    WorkOrderStatusChip(status: item.status, isCompact: true),
                  ],
                ),
                const SizedBox(height: TpSpace.md),
                Row(
                  children: <Widget>[
                    _AssetThumbnail(assetNo: item.assetNo),
                    const SizedBox(width: TpSpace.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          TpIdentifierText(
                            item.assetNo ?? l10n.valueNotMeasured,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          Text(workType),
                          if (item.description?.trim().isNotEmpty == true)
                            Text(
                              item.description!.trim(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          TpCard(
            margin: const EdgeInsets.only(bottom: TpSpace.sm),
            padding: const EdgeInsets.all(TpSpace.md),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: _CompactFact(
                    label: l10n.workOrderFieldSite,
                    child: Text(_display(item.site, l10n)),
                  ),
                ),
                const SizedBox(width: TpSpace.md),
                Expanded(
                  child: _CompactFact(
                    label: l10n.workOrderFieldOpened,
                    child: Text(
                      _formatTimestamp(item.openedAt) ?? l10n.valueNotMeasured,
                    ),
                  ),
                ),
              ],
            ),
          ),
          _LifecycleCard(item: item, l10n: l10n),
        ],
      ),
    );
  }
}

class _DetailTab extends StatelessWidget {
  const _DetailTab({
    required this.item,
    required this.l10n,
    required this.onRefresh,
  });

  final WorkOrderItem item;
  final AppLocalizations l10n;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) => RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            TpSpace.lg,
            TpSpace.md,
            TpSpace.lg,
            TpSpace.xxxl,
          ),
          children: <Widget>[
            // The description is said once, in the header above.
            TpCard(
              padding: const EdgeInsets.symmetric(horizontal: TpSpace.md),
              child: Column(
                children: <Widget>[
                  _FieldRow(
                    label: l10n.workOrderFieldWorkOrderNo,
                    value: item.workOrderNo,
                    first: true,
                  ),
                  _FieldRow(
                    label: l10n.workOrderFieldCountry,
                    value: item.country,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}

class _HistoryTab extends StatelessWidget {
  const _HistoryTab({
    required this.item,
    required this.l10n,
    required this.onRefresh,
  });

  final WorkOrderItem item;
  final AppLocalizations l10n;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) => RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            TpSpace.lg,
            TpSpace.md,
            TpSpace.lg,
            TpSpace.xxxl,
          ),
          children: <Widget>[
            _LifecycleCard(item: item, l10n: l10n),
          ],
        ),
      );
}

class _NotConfiguredTab extends StatelessWidget {
  const _NotConfiguredTab({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) => TpNotConfiguredState(
        title: l10n.stateNotConfiguredTitle,
        detail: l10n.stateNotConfiguredMessage,
      );
}

class _AssetThumbnail extends StatelessWidget {
  const _AssetThumbnail({required this.assetNo});

  final String? assetNo;

  @override
  Widget build(BuildContext context) {
    final TpPalette palette = TpPalette.of(context);
    final String? path = _assetPhotoFor(assetNo);
    final BorderRadius radius = BorderRadius.circular(TpRadius.sm);
    return Container(
      key: WorkOrderDetailScreenKeys.assetImage,
      width: 60,
      height: 48,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: palette.surfaceAlt,
        borderRadius: radius,
        border: Border.all(color: palette.border),
      ),
      child: path == null
          ? Icon(Icons.local_shipping_outlined, color: palette.textMuted)
          : Image.asset(
              path,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.medium,
              errorBuilder: (BuildContext context, Object _, StackTrace? __) {
                return Icon(
                  Icons.local_shipping_outlined,
                  color: palette.textMuted,
                );
              },
            ),
    );
  }
}

class _LifecycleCard extends StatelessWidget {
  const _LifecycleCard({required this.item, required this.l10n});

  final WorkOrderItem item;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final List<(String, String?)> steps = <(String, String?)>[
      (l10n.workOrderFieldOpened, _formatTimestamp(item.openedAt)),
      (l10n.workOrderFieldStarted, _formatTimestamp(item.startedAt)),
      (l10n.workOrderFieldCompleted, _formatTimestamp(item.completedAt)),
    ];
    final int complete = steps.where((step) => step.$2 != null).length;
    final TpPalette palette = TpPalette.of(context);
    return TpCard(
      key: WorkOrderDetailScreenKeys.lifecycle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.tabHistory,
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              Text('$complete/${steps.length}'),
            ],
          ),
          const SizedBox(height: TpSpace.sm),
          LinearProgressIndicator(
            value: complete / steps.length,
            minHeight: 5,
            borderRadius: BorderRadius.circular(TpRadius.pill),
            backgroundColor: palette.surfaceSunken,
          ),
          const SizedBox(height: TpSpace.md),
          for (final (String label, String? value) in steps)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: TpSpace.xs),
              child: Row(
                children: <Widget>[
                  Icon(
                    value == null
                        ? Icons.radio_button_unchecked_rounded
                        : Icons.check_circle_rounded,
                    color: value == null ? palette.textMuted : palette.ok.base,
                    size: 20,
                  ),
                  const SizedBox(width: TpSpace.sm),
                  Expanded(child: Text(label)),
                  const SizedBox(width: TpSpace.sm),
                  Text(
                    value ?? l10n.valueNotMeasured,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

String? _assetPhotoFor(String? assetNo) {
  final String value = assetNo?.trim().toLowerCase() ?? '';
  if (value.contains('mixer')) {
    return 'assets/vehicle_photos/tri_mixer_perspective.webp';
  }
  if (value.contains('loader')) {
    return 'assets/vehicle_photos/wheel_loader.png';
  }
  if (value.contains('pickup')) {
    return 'assets/vehicle_photos/pickup.png';
  }
  if (value.contains('bus') || value.contains('hiace')) {
    return 'assets/vehicle_photos/staff_bus.png';
  }
  if (value.contains('pump')) {
    return 'assets/vehicle_photos/truck_mounted_pump.png';
  }
  return null;
}

class _CompactFact extends StatelessWidget {
  const _CompactFact({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: TpPalette.of(context).textSecondary,
                ),
          ),
          const SizedBox(height: TpSpace.xs),
          DefaultTextStyle.merge(
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
            child: child,
          ),
        ],
      );
}

/// The priority: a chip only for High / Critical (it needs action); any
/// other priority is plain text.
class _PriorityValue extends StatelessWidget {
  const _PriorityValue({required this.item, required this.l10n});

  final WorkOrderItem item;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final String priority = item.priority?.trim() ?? '';
    if (priority.isEmpty) return Text(l10n.valueNotMeasured);
    if (workOrderPriorityTone(priority) == WorkOrderTone.critical) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: WorkOrderPriorityChip(priority: priority, isCompact: true),
      );
    }
    return Text(workOrderPriorityOptionLabel(l10n, priority));
  }
}

class _FieldRow extends StatelessWidget {
  const _FieldRow({
    required this.label,
    required this.value,
    this.first = false,
  });

  final String label;
  final String? value;

  /// The first row in its card has no rule above it.
  final bool first;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        border: first
            ? null
            : Border(
                top: BorderSide(color: TpPalette.of(context).border),
              ),
      ),
      padding: const EdgeInsets.symmetric(vertical: TpSpace.md),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: TpPalette.of(context).textSecondary,
                  ),
            ),
          ),
          const SizedBox(width: TpSpace.md),
          Expanded(
            child: Text(
              _display(value, l10n),
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

AppError _asAppError(BuildContext context, Object error) {
  if (error is AppError) return error;
  if (error is SupabaseFailure) return error.error;
  return AppError(
    kind: AppErrorKind.unknown,
    message: AppLocalizations.of(context).workOrderLoadErrorMessage,
    technical: error.toString(),
    cause: error,
    isRetryable: true,
  );
}

String _display(String? value, AppLocalizations l10n) {
  final String text = value?.trim() ?? '';
  return text.isEmpty ? l10n.valueNotMeasured : text;
}

String? _formatTimestamp(String? iso) {
  if (iso == null || iso.isEmpty) return null;
  final DateTime? parsed = DateTime.tryParse(iso);
  if (parsed == null) return null;
  final DateTime local = parsed.toLocal();
  final String y = local.year.toString().padLeft(4, '0');
  final String m = local.month.toString().padLeft(2, '0');
  final String d = local.day.toString().padLeft(2, '0');
  final String hh = local.hour.toString().padLeft(2, '0');
  final String mm = local.minute.toString().padLeft(2, '0');
  return TpDirection.isolateLtr('$y-$m-$d $hh:$mm');
}
