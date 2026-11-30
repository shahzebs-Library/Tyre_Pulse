/// Accident register - the landing screen of the Accidents tab.
///
/// A paged, permission-scoped read of real accident cases with search and
/// one filter, drawn in the approved mock family's list language: one
/// full-width primary "Report accident" action, a count strip that is the
/// list's only filter, and one card per case. No KPI is computed here - every row value is a
/// column the register read returned.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tyre_pulse/app/localization/tp_direction.dart';
import 'package:tyre_pulse/app/router/routes.dart';
import 'package:tyre_pulse/app/theme/tp_colors.dart';
import 'package:tyre_pulse/app/theme/tp_spacing.dart';
import 'package:tyre_pulse/core/design_system/design_system.dart';
import 'package:tyre_pulse/core/errors/app_error.dart';
import 'package:tyre_pulse/core/navigation/list_drilldown.dart';
import 'package:tyre_pulse/core/workspace/workspace_providers.dart';
import 'package:tyre_pulse/features/accidents/accidents_providers.dart';
import 'package:tyre_pulse/features/accidents/domain/accident_models.dart';
import 'package:tyre_pulse/features/accidents/presentation/accident_copy.dart';
import 'package:tyre_pulse/features/accidents/presentation/accident_mock_copy.dart';
import 'package:tyre_pulse/features/accidents/presentation/accident_ui.dart';
import 'package:tyre_pulse/features/approvals/presentation/widgets/queue_list_kit.dart';

enum _StatusFilter { all, open, closed }

abstract final class AccidentDashboardScreenKeys {
  static const Key reportAction = Key('accident.dashboard.reportAction');

  /// Always-visible app-bar entry, so reporting an accident stays one tap
  /// away after the in-list primary button scrolls off screen.
  static const Key search = Key('accident.dashboard.search');

  /// Retired: the all / mine chips became one app-bar toggle
  /// ([reportedByMe]). Kept so older references still compile.
  static const Key allCases = Key('accident.dashboard.allCases');
  static const Key reportedByMe = Key('accident.dashboard.reportedByMe');

  static Key status(String value) => Key('accident.dashboard.status.$value');
  static Key card(String id) => Key('accident.dashboard.card.$id');
}

class AccidentDashboardScreen extends ConsumerStatefulWidget {
  const AccidentDashboardScreen({required this.route, super.key});
  final AccidentDashboardRoute route;

  @override
  ConsumerState<AccidentDashboardScreen> createState() =>
      _AccidentDashboardScreenState();
}

class _AccidentDashboardScreenState
    extends ConsumerState<AccidentDashboardScreen> {
  static const int _pageSize = 40;
  final TextEditingController _search = TextEditingController();
  final List<AccidentRecord> _items = <AccidentRecord>[];
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = false;
  bool _mine = false;
  _StatusFilter _status = _StatusFilter.all;
  AppError? _error;

  @override
  void initState() {
    super.initState();
    // Home's "Open accidents" tile opens this register on the Open filter,
    // the same closed-token rule its count uses (`accidentRecordIsClosed`).
    // This screen is a shell branch root kept alive by the indexed stack, so
    // it must react to EVERY tap while mounted, not only the first build.
    _drilldown = ListDrilldownController.watch(
      ref,
      ListDrilldown.openAccidents,
      _applyOpenDrilldown,
    );
    _initialised = true;
    unawaited(_load(reset: true));
  }

  ProviderSubscription<ListDrilldownRequest?>? _drilldown;
  bool _initialised = false;

  void _applyOpenDrilldown() {
    void apply() {
      _status = _StatusFilter.open;
      _search.clear();
    }

    if (!_initialised) {
      apply(); // fired immediately from initState: no setState yet
      return;
    }
    if (mounted) setState(apply);
  }

  @override
  void dispose() {
    _drilldown?.close();
    _search.dispose();
    super.dispose();
  }

  Future<void> _load({required bool reset}) async {
    if (reset) {
      setState(() {
        _loading = true;
        _error = null;
      });
    } else {
      setState(() => _loadingMore = true);
    }
    try {
      final workspace = ref.read(workspaceContextProvider);
      // C2: "Mine" also covers cases where a step is assigned to me. A failed
      // task read falls back to "reported by me" rather than failing the list.
      Set<String> assigned = const <String>{};
      if (_mine) {
        try {
          assigned =
              (await ref.read(accidentMyTasksProvider.future)).accidentIds;
        } on Object {
          assigned = const <String>{};
        }
      }
      final AccidentListPage page =
          await ref.read(accidentRepositoryProvider).list(
                offset: reset ? 0 : _items.length,
                pageSize: _pageSize,
                country: workspace?.activeCountry,
                reporterId: _mine ? workspace?.userId : null,
                assignedAccidentIds: assigned,
              );
      if (!mounted) return;
      setState(() {
        if (reset) _items.clear();
        _items.addAll(page.items);
        // A later page that loads clears an earlier load-more failure;
        // otherwise the inline error banner outlives the problem it reports.
        _error = null;
        _hasMore = page.hasMore;
        _loading = false;
        _loadingMore = false;
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _error = accidentAppError(error, AccidentCopy.of(context));
        _loading = false;
        _loadingMore = false;
      });
    }
  }

  List<AccidentRecord> get _shown {
    final String query = _search.text.trim().toLowerCase();
    final AccidentMockCopy mockCopy = AccidentMockCopy.of(context);
    return _items.where((AccidentRecord item) {
      final bool closed = accidentRecordIsClosed(item);
      if (_status == _StatusFilter.open && closed) return false;
      if (_status == _StatusFilter.closed && !closed) return false;
      if (query.isEmpty) return true;
      return <String?>[
        item.assetNo,
        item.site,
        item.referenceNo,
        item.location,
        item.accidentType,
        accidentTokenText(context, item.accidentType),
        humaniseAccidentToken(item.accidentType),
        item.displayStatus,
        accidentTokenText(context, item.displayStatus),
        humaniseAccidentToken(item.displayStatus),
        item.severity,
        accidentTokenText(context, item.severity),
        humaniseAccidentToken(item.severity),
        accidentSeverityLevel(mockCopy, item.severity),
        item.reporterName,
      ].any((String? value) => value?.toLowerCase().contains(query) ?? false);
    }).toList(growable: false);
  }

  void _report() => context.push(const AccidentReportRoute().location);

  @override
  Widget build(BuildContext context) {
    final AccidentCopy copy = AccidentCopy.of(context);
    return TpScaffold(
      backgroundColor: TpPalette.of(context).background,
      appBar: TpAppBar(
        title: copy('dashboardTitle'),
        actions: <Widget>[
          // Who the register shows (everyone's cases or mine) is a scope, not
          // a second filter: one toggle in the bar, so the status strip stays
          // the list's only filter (owner, 2026-11-29) and the two still
          // combine.
          IconButton(
            key: AccidentDashboardScreenKeys.reportedByMe,
            tooltip: copy('reportedByMe'),
            isSelected: _mine,
            onPressed: () {
              setState(() => _mine = !_mine);
              unawaited(_load(reset: true));
            },
            icon: const Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(
              Icons.person_rounded,
              color: TpPalette.of(context).primary,
            ),
          ),
        ],
      ),
      body: _body(copy),
    );
  }

  /// Centres [child] at the phone-first reading width.
  static Widget _capped(Widget child) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: child,
        ),
      );

  Widget _intro(AccidentCopy copy) {
    final int closed = _items.where(accidentRecordIsClosed).length;
    final String more = _hasMore ? '+' : '';
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        TpSpace.lg,
        TpSpace.md,
        TpSpace.lg,
        TpSpace.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // The single full-width green primary action of the mock family.
          QueuePrimaryLift(
            child: TpButton.primary(
              key: AccidentDashboardScreenKeys.reportAction,
              label: copy('reportAction'),
              icon: Icons.add_a_photo_outlined,
              isFullWidth: true,
              onPressed: _report,
            ),
          ),
          const SizedBox(height: TpSpace.md),
          // The counts are the list's only filter: a tap on one shows it.
          _StatusStrip(
            selected: _status,
            onSelect: (_StatusFilter f) => setState(() => _status = f),
            segments: <(_StatusFilter, String, String)>[
              (_StatusFilter.all, '${_items.length}$more', copy('cases')),
              (
                _StatusFilter.open,
                '${_items.length - closed}$more',
                copy('open'),
              ),
              (_StatusFilter.closed, '$closed$more', copy('closed')),
            ],
          ),
          const SizedBox(height: TpSpace.md),
          TpSearchField(
            key: AccidentDashboardScreenKeys.search,
            pad: TpSearchPad.mixed,
            controller: _search,
            hint: copy('searchHint'),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
    );
  }

  Widget _body(AccidentCopy copy) {
    if (_loading) {
      return TpLoadingState(message: copy('loadingRegister'));
    }
    if (_error != null && _items.isEmpty) {
      return TpErrorState(error: _error!, onRetry: () => _load(reset: true));
    }
    final TpPalette palette = TpPalette.of(context);
    final List<AccidentRecord> shown = _shown;
    return RefreshIndicator(
      onRefresh: () => _load(reset: true),
      child: ListView(
        padding: const EdgeInsets.only(bottom: TpSpace.xxxl),
        children: <Widget>[
          _capped(_intro(copy)),
          if (_error != null)
            // A later page failed while earlier cases are still on screen:
            // keep them, and say plainly that the register is incomplete.
            _capped(
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  TpSpace.lg,
                  TpSpace.md,
                  TpSpace.lg,
                  0,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(
                      Icons.error_outline,
                      size: TpSizing.iconMd,
                      color: palette.forStatus(TpStatus.critical).base,
                    ),
                    const SizedBox(width: TpSpace.sm),
                    Expanded(
                      child: Text(
                        _error!.message,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: palette.forStatus(TpStatus.critical).base,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (shown.isEmpty)
            SizedBox(
              height: 360,
              child: TpEmptyState(
                icon: Icons.car_crash_outlined,
                title: copy('noMatches'),
                message: copy('noMatchesMessage'),
              ),
            )
          else
            // One card per case with space between (owner, 2026-11-29).
            for (int i = 0; i < shown.length; i++) ...<Widget>[
              if (i > 0) const SizedBox(height: TpSpace.sm),
              _capped(
                _AccidentRow(
                  key: AccidentDashboardScreenKeys.card(shown[i].id),
                  item: shown[i],
                  notRecordedLabel: copy('notRecorded'),
                  closedLabel: copy('closed'),
                  severityLabel: (shown[i].severity?.trim().isEmpty ?? true)
                      ? copy('notRecorded')
                      : accidentSeverityLevel(
                          AccidentMockCopy.of(context),
                          shown[i].severity,
                        ),
                  unrecordedAssetLabel: copy('unrecordedAsset'),
                  onTap: () => context.push(
                    AccidentDetailRoute(accidentId: AccidentId(shown[i].id))
                        .location,
                  ),
                ),
              ),
            ],
          if (_hasMore)
            _capped(
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  TpSpace.lg,
                  TpSpace.lg,
                  TpSpace.lg,
                  0,
                ),
                child: TpButton.secondary(
                  label: _loadingMore ? copy('loading') : copy('loadMore'),
                  onPressed: _loadingMore ? null : () => _load(reset: false),
                  isBusy: _loadingMore,
                  isFullWidth: true,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// One register row in the mock family's compact list shape. Every value is
/// a column the paged register read already returned.
class _AccidentRow extends StatelessWidget {
  const _AccidentRow({
    required this.item,
    required this.onTap,
    required this.notRecordedLabel,
    required this.closedLabel,
    required this.severityLabel,
    required this.unrecordedAssetLabel,
    super.key,
  });
  final AccidentRecord item;
  final VoidCallback onTap;
  final String notRecordedLabel;
  final String closedLabel;

  /// The canonical Minor / Moderate / Major level, already localised. The
  /// stored token is never shown raw: `severe` (and legacy `fatal` /
  /// `total loss`) read Major, matching the web ladder in accidentVocab.js.
  final String severityLabel;
  final String unrecordedAssetLabel;

  /// Only action (warning, critical) and good news (ok) carry colour; every
  /// other value is drawn as the same chip in neutral grey.
  static TpStatus _shown(TpStatus tone) => tone == TpStatus.critical ||
          tone == TpStatus.warning ||
          tone == TpStatus.ok
      ? tone
      : TpStatus.unknown;

  @override
  Widget build(BuildContext context) {
    final TpPalette palette = TpPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    // Closed follows the same rule as the count strip
    // (accidentRecordIsClosed, which also reads the closure level), so a
    // legacy-closed case says Closed even when its status column does not.
    final bool closed = accidentRecordIsClosed(item);
    final String statusLabel = closed
        ? closedLabel
        : _humanisedOr(context, item.displayStatus, notRecordedLabel);
    final TpStatus statusTone =
        closed ? TpStatus.ok : _shown(accidentTone(item.displayStatus));
    final bool hasSeverity = item.severity?.trim().isNotEmpty ?? false;
    // Minor is a plain fact here, not good news: neutral grey.
    final TpStatus rawSeverity = accidentTone(item.severity);
    final TpStatus severityTone =
        rawSeverity == TpStatus.ok ? TpStatus.unknown : _shown(rawSeverity);
    final String reference = _joined(<String?>[item.reference, item.site]);
    final String kind = _joined(<String?>[
      accidentTokenText(context, item.accidentType),
      item.location,
    ]);
    final TextStyle? muted =
        text.bodySmall?.copyWith(color: palette.textSecondary);
    // Every card has the same three parts in the same place: asset and date,
    // the quiet reference lines, then one chip line (status, severity).
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: TpSpace.lg),
      child: Material(
        color: palette.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(TpRadius.lg),
          side: BorderSide(
            color: palette.border,
            width: TpBorderWidth.hairline,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Semantics(
            button: true,
            child: Padding(
              padding: const EdgeInsets.all(TpSpace.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                item.assetNo.trim().isEmpty
                                    ? unrecordedAssetLabel
                                    : TpDirection.isolateLtr(
                                        item.assetNo.trim(),
                                      ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: text.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  height: 1.2,
                                ),
                              ),
                            ),
                            const SizedBox(width: TpSpace.sm),
                            Text(
                              formatAccidentIncidentDate(
                                context,
                                item.incidentDate,
                              ),
                              style: muted,
                            ),
                          ],
                        ),
                        if (reference.isNotEmpty) ...<Widget>[
                          const SizedBox(height: TpSpace.xs),
                          Text(reference, style: muted),
                        ],
                        if (kind.isNotEmpty) ...<Widget>[
                          const SizedBox(height: TpSpace.xs),
                          Text(kind, style: muted),
                        ],
                        const SizedBox(height: TpSpace.sm),
                        Wrap(
                          spacing: TpSpace.xs,
                          runSpacing: TpSpace.xs,
                          children: <Widget>[
                            QueueStatusTag(
                              label: statusLabel,
                              status: statusTone,
                            ),
                            if (hasSeverity)
                              QueueStatusTag(
                                label: severityLabel,
                                status: severityTone,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: TpSpace.xs),
                  Padding(
                    padding: const EdgeInsets.only(top: TpSpace.xs),
                    child: Icon(Icons.chevron_right, color: palette.textMuted),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The register's counts as one short strip (number and label on one
/// line), divided by hairlines; the chosen count is tinted and underlined.
/// Same shape as the Stock Count summary strip.
class _StatusStrip extends StatelessWidget {
  const _StatusStrip({
    required this.segments,
    required this.selected,
    required this.onSelect,
  });

  final List<(_StatusFilter, String, String)> segments;
  final _StatusFilter selected;
  final ValueChanged<_StatusFilter> onSelect;

  @override
  Widget build(BuildContext context) {
    final TpPalette palette = TpPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    return TpCard(
      padding: EdgeInsets.zero,
      // Clipped so the chosen segment's tint follows the card's corners.
      child: ClipRRect(
        borderRadius: BorderRadius.circular(TpRadius.lg - 1),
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
                      key: AccidentDashboardScreenKeys.status(
                        segments[i].$1.name,
                      ),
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
                                    text: segments[i].$2,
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
      ),
    );
  }
}

String _humanisedOr(BuildContext context, String? token, String fallback) {
  final String label = accidentTokenText(context, token);
  return label.isEmpty ? fallback : label;
}

String _joined(List<String?> parts) => parts
    .map((String? value) => value?.trim() ?? '')
    .where((String value) => value.isNotEmpty)
    .join(' • ');
