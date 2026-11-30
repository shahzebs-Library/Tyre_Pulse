/// The fleet register list.
///
/// Ported from `mobile/app/(app)/vehicles.tsx`, restructured onto the seven
/// design-system states rather than the production screen's simpler
/// loading/error/empty split - see [_buildBody] for the full mapping.
///
/// # Gating
///
/// This screen is reached ONLY through the router at [TpRoutePaths.vehicles],
/// and `app_router.dart`'s `_GuardedScreen` ALREADY wraps every registered
/// route in `TpModuleGuard(guard: TpRouteGuards.forRouteId(route.routeId),
/// ...)` BEFORE calling the screen registry's builder - verified by reading
/// that file. So the `vehicles` module gate has already run, and this
/// screen's own `build` method never executes for a denied user at all. A
/// second `TpModuleGuard` wrap here would be redundant with the one the
/// router already applies to every registered screen; see
/// `vehicle_detail_screen.dart` for the screen that DOES need its own guard,
/// because it is reached by a plain `Navigator.push` the router never sees.
///
/// # The scanner hand-off this screen exists to honour
///
/// [VehiclesListScreen.initialSearchTerm] is [VehiclesRoute.assetNo]
/// resolved by [assetsScreenRegistrations]. `routes.dart`'s own comment on
/// that field records the defect it fixes: "the production scanner passes
/// `q` here and the screen never reads it, so scanning an asset and choosing
/// 'View asset' opens the unfiltered fleet list." Seeding the search field
/// with it - rather than silently discarding it - is what makes that
/// hand-off real.
library;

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
import 'package:tyre_pulse/core/navigation/list_drilldown.dart';
import 'package:tyre_pulse/core/workspace/workspace_providers.dart';
import 'package:tyre_pulse/features/assets/data/fleet_signals_repository.dart';
import 'package:tyre_pulse/features/assets/data/vehicle_fleet_repository.dart';
import 'package:tyre_pulse/features/assets/domain/asset_360_facts.dart';
import 'package:tyre_pulse/features/assets/domain/asset_financials.dart'
    show formatAssetMoney;
import 'package:tyre_pulse/features/assets/domain/fleet_class_groups.dart';
import 'package:tyre_pulse/features/assets/domain/fleet_signals.dart';
import 'package:tyre_pulse/features/assets/domain/vehicle_asset.dart';
import 'package:tyre_pulse/features/assets/domain/vehicle_type_display.dart';
import 'package:tyre_pulse/features/assets/presentation/vehicle_detail_screen.dart';
import 'package:tyre_pulse/features/assets/presentation/vehicle_fleet_providers.dart';
import 'package:tyre_pulse/features/assets/presentation/vehicle_photo_resolver.dart';

class VehiclesListScreen extends ConsumerStatefulWidget {
  const VehiclesListScreen({
    this.initialSearchTerm,
    this.backFallback = TpRoutePaths.home,
    super.key,
  });

  /// Pre-fills the search box. See the library comment.
  final String? initialSearchTerm;

  /// Where Back goes with no history to pop. [TpBackFallbacks.forRoute]
  /// resolves this to [TpRoutePaths.home] today, because `vehicles` has no
  /// entry in `TpBackFallbacks.byRouteId` - passed explicitly rather than
  /// hard-coded here so a future fallback-table entry is honoured without
  /// this file changing.
  final String backFallback;

  @override
  ConsumerState<VehiclesListScreen> createState() => _VehiclesListScreenState();
}

@visibleForTesting
abstract final class VehiclesListScreenKeys {
  static const Key search = Key('vehicles.search');
  static const Key scanner = Key('vehicles.scanner');
  static const Key filter = Key('vehicles.filter');
  static const Key classFilters = Key('vehicles.class_filters');
  static const Key groupTabs = Key('vehicles.group_tabs');
  static const Key scope = Key('vehicles.scope');
  static const Key sync = Key('vehicles.sync');
  static const Key dueSoon = Key('vehicles.due_soon');
  static const Key filterSheet = Key('vehicles.filter_sheet');
  static const Key sort = Key('vehicles.sort');
  static const Key opsStatusChip = Key('vehicles.ops_status_chip');
  static Key serviceDue(String id) => Key('vehicles.asset.$id.service_due');
  static Key tyreActions(String id) => Key('vehicles.asset.$id.tyre_actions');
  static Key groupTab(FleetClassGroup? group) =>
      Key('vehicles.group_tab.${group?.name ?? 'all'}');
  static Key asset(String id) => Key('vehicles.asset.$id');
}

class _VehiclesListScreenState extends ConsumerState<VehiclesListScreen> {
  late final TextEditingController _searchController;
  late String _searchTerm;

  /// Exact `vehicle_fleet.vehicle_type` selected from values that really
  /// exist in the loaded register. Null keeps every vehicle type visible.
  String? _vehicleTypeFilter;
  String? _siteFilter;
  String? _statusFilter;

  /// Exact `vehicle_fleet.ops_status` (e.g. `breakdown` = off road). Set
  /// only by a Home drill-down so "Off road 30" opens those 30 machines -
  /// the same rule `countOffRoad` counts by. Cleared from its chip.
  String? _opsStatusFilter;

  /// The browse group tab. Null is All. Like the vehicle-type chips, it is a
  /// BROWSE filter: a typed search looks across the whole register.
  FleetClassGroup? _group;

  /// "Due soon": only assets whose next PM service is overdue or inside the
  /// window [isFleetServiceDueSoon] states.
  bool _dueSoonOnly = false;

  FleetSortOrder _sort = FleetSortOrder.assetNumber;

  int get _activeFilterCount => <Object?>[
        _vehicleTypeFilter,
        _siteFilter,
        _statusFilter,
        _opsStatusFilter,
        if (_dueSoonOnly) true,
      ].whereType<Object>().length;

  @override
  void initState() {
    super.initState();
    final String initial = widget.initialSearchTerm?.trim() ?? '';
    _searchController = TextEditingController(text: initial);
    _searchTerm = initial;
    if (ref.read(listDrilldownProvider.notifier).take(ListDrilldown.offRoad)) {
      _opsStatusFilter = kFleetOpsStatusOffRoad;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _selectVehicleType(String? vehicleType) {
    setState(() {
      // Tapping the active type widens the register back to All.
      _vehicleTypeFilter =
          (vehicleType != null && vehicleType == _vehicleTypeFilter)
              ? null
              : vehicleType;
    });
  }

  void _openDetail(String assetNo) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (BuildContext _) => VehicleDetailScreen(assetNo: assetNo),
      ),
    );
  }

  /// The mock's tune button: every filter in one sheet, with Clear.
  ///
  /// The sheet edits the SAME state the inline controls do, so the two can
  /// never disagree; [StatefulBuilder] only repaints the sheet itself.
  Future<void> _openFilterSheet(
    BuildContext context,
    AppLocalizations l10n, {
    required List<MapEntry<String, int>> vehicleTypes,
    required bool dueSoonAvailable,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext sheetContext) => StatefulBuilder(
        builder: (BuildContext context, StateSetter setSheet) {
          void update(VoidCallback change) {
            setState(change);
            setSheet(() {});
          }

          final TpPalette palette = TpPalette.of(context);
          final TextTheme text = Theme.of(context).textTheme;
          return SafeArea(
            key: VehiclesListScreenKeys.filterSheet,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * .8,
              ),
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(
                  TpSpace.lg,
                  0,
                  TpSpace.lg,
                  TpSpace.lg,
                ),
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            l10n.fleetListFiltersTitle,
                            style: text.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _activeFilterCount == 0
                            ? null
                            : () => update(
                                  () {
                                    _vehicleTypeFilter = null;
                                    _siteFilter = null;
                                    _statusFilter = null;
                                    _opsStatusFilter = null;
                                    _dueSoonOnly = false;
                                  },
                                ),
                        child: Text(l10n.recordsClearFilters),
                      ),
                    ],
                  ),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.fleetListDueSoon),
                    subtitle: dueSoonAvailable
                        ? null
                        : Text(l10n.fleetListDueSoonUnavailable),
                    value: _dueSoonOnly,
                    onChanged: dueSoonAvailable
                        ? (bool on) => update(() => _dueSoonOnly = on)
                        : null,
                  ),
                  const SizedBox(height: TpSpace.sm),
                  Text(
                    l10n.accIntakeVehicleType,
                    style: text.titleSmall?.copyWith(
                      color: palette.textSecondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: TpSpace.xs),
                  Wrap(
                    spacing: TpSpace.xs,
                    runSpacing: TpSpace.xs,
                    children: <Widget>[
                      _VehicleTypeChip(
                        label: l10n.vehiclesAllFilter,
                        isSelected: _vehicleTypeFilter == null,
                        onTap: () => update(() => _vehicleTypeFilter = null),
                      ),
                      for (final MapEntry<String, int> type in vehicleTypes)
                        _VehicleTypeChip(
                          label: '${type.key} (${type.value})',
                          isSelected: _vehicleTypeFilter == type.key,
                          onTap: () =>
                              update(() => _vehicleTypeFilter = type.key),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<VehicleFleetListOutcome> outcomeAsync = ref.watch(
      vehicleFleetListProvider,
    );

    return TpScaffold(
      backFallback: widget.backFallback,
      backgroundColor: TpPalette.of(context).surface,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: TpPalette.of(context).surface,
        foregroundColor: TpPalette.of(context).text,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleSpacing: TpSpace.lg,
        title: const TpBrandLockup(),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.scannerTitle,
            onPressed: () => context.push(const ScannerRoute().location),
            icon: Icon(
              Icons.document_scanner_outlined,
              color: TpPalette.of(context).primary,
            ),
          ),
          // The real offline-queue state, never a hard-coded "Synced": a
          // failed or pending read shows nothing rather than a false claim.
          switch (ref.watch(fleetPendingSyncCountProvider)) {
            AsyncData<int>(:final int value) => Padding(
                key: VehiclesListScreenKeys.sync,
                padding: const EdgeInsetsDirectional.only(end: TpSpace.lg),
                child: Center(
                  child: TpSyncLabel(
                    label: value == 0
                        ? l10n.inspectionStatusSynced
                        : l10n.myWorkSyncPending(value),
                    isPending: value > 0,
                  ),
                ),
              ),
            _ => const SizedBox(width: TpSpace.lg),
          },
        ],
      ),
      body: _buildBody(context, l10n, outcomeAsync),
    );
  }

  /// The seven-state mapping.
  ///
  /// - `AsyncLoading` -> [TpLoadingState]. The only case that may spin, and
  ///   it ends by itself.
  /// - `AsyncError` -> [TpErrorState]. Defensive only:
  ///   [VehicleFleetRepository.loadAll] never throws, so this branch fires
  ///   only for a genuine bug in provider construction, never for an
  ///   expected outcome.
  /// - [VehicleFleetListLoaded] -> the real list, search box and class
  ///   chips, built in [_buildLoaded].
  /// - [VehicleFleetListFromCache] -> [TpOfflineCachedState]. Deliberately
  ///   NOT [TpOfflineBanner]: that widget takes a `TpSyncSummary`, which
  ///   describes the offline WRITE queue this read-only screen has none of -
  ///   using it here would misuse a widget built for a different domain.
  ///   [TpOfflineCachedState] is the purpose-built widget for exactly this
  ///   situation: a read that could not reach the server, answered from the
  ///   copy already on the device.
  /// - [VehicleFleetListFailed] -> [TpBackendUnavailableState] when the
  ///   failure is network-classified (see [isBackendUnavailableError]),
  ///   otherwise [TpErrorState]. [TpNotConfiguredState] is deliberately
  ///   never reached from this screen - `vehicle_fleet` is a core,
  ///   always-provisioned table with no per-organisation toggle, so there is
  ///   no genuine "this has not been set up" condition to map onto it.
  ///   Inventing one would be exactly the kind of fabricated state this
  ///   application's own standards forbid.
  Widget _buildBody(
    BuildContext context,
    AppLocalizations l10n,
    AsyncValue<VehicleFleetListOutcome> outcomeAsync,
  ) {
    return outcomeAsync.when(
      loading: () => const TpLoadingState(),
      error: (Object error, StackTrace stackTrace) => TpErrorState(
        error: error is AppError ? error : _unexpectedError(l10n),
        onRetry: () => ref.invalidate(vehicleFleetListProvider),
      ),
      data: (VehicleFleetListOutcome outcome) => switch (outcome) {
        VehicleFleetListLoaded(
          assets: final List<VehicleAsset> assets,
          truncated: final bool truncated,
        ) =>
          _buildLoaded(context, l10n, assets, truncated: truncated),
        VehicleFleetListFromCache(cachedAt: final DateTime? cachedAt) =>
          TpOfflineCachedState(
            cachedAtLabel: _formatCachedAt(cachedAt),
            onRetry: () => ref.invalidate(vehicleFleetListProvider),
          ),
        VehicleFleetListFailed(error: final AppError error) =>
          isBackendUnavailableError(error)
              ? TpBackendUnavailableState(
                  onRetry: () => ref.invalidate(vehicleFleetListProvider),
                )
              : TpErrorState(
                  error: error,
                  onRetry: () => ref.invalidate(vehicleFleetListProvider),
                ),
      },
    );
  }

  Widget _buildLoaded(
    BuildContext context,
    AppLocalizations l10n,
    List<VehicleAsset> assets, {
    required bool truncated,
  }) {
    final FleetSignalsOutcome? signalsOutcome =
        switch (ref.watch(fleetSignalsProvider)) {
      AsyncData<FleetSignalsOutcome>(:final FleetSignalsOutcome value) => value,
      AsyncError<FleetSignalsOutcome>() => const FleetSignalsUnavailable(),
      _ => null,
    };
    final FleetSignals? signals = switch (signalsOutcome) {
      FleetSignalsLoaded(signals: final FleetSignals s) => s,
      _ => null,
    };
    final DateTime now = DateTime.now();
    final Map<String, FleetAssetSignal> signalById = <String, FleetAssetSignal>{
      if (signals != null)
        for (final VehicleAsset asset in assets)
          asset.id: signals.signalFor(asset, now),
    };
    final List<VehicleAsset> filtered = applyVehicleFilters(
      assets,
      vehicleTypeFilter: _vehicleTypeFilter,
      searchTerm: _searchTerm,
    ).where((VehicleAsset asset) {
      final bool matchesGroup = _group == null ||
          _searchTerm.trim().isNotEmpty ||
          fleetClassGroupOf(asset.assetNo) == _group;
      if (!matchesGroup) return false;
      final bool matchesSite = _siteFilter == null ||
          asset.site?.trim().toLowerCase() == _siteFilter!.toLowerCase();
      final bool matchesStatus = _statusFilter == null ||
          asset.status?.trim().toLowerCase() == _statusFilter!.toLowerCase();
      final bool matchesDue =
          !_dueSoonOnly || (signalById[asset.id]?.isDueSoon ?? false);
      final bool matchesOps = fleetOpsStatusMatches(asset, _opsStatusFilter);
      return matchesSite && matchesStatus && matchesDue && matchesOps;
    }).toList();
    // Dart's List.sort is not stable: ties fall back to the register order.
    final Map<String, int> registerOrder = <String, int>{
      for (int i = 0; i < filtered.length; i++) filtered[i].id: i,
    };
    int tie(VehicleAsset a, VehicleAsset b) =>
        registerOrder[a.id]!.compareTo(registerOrder[b.id]!);
    switch (signals == null ? FleetSortOrder.assetNumber : _sort) {
      case FleetSortOrder.assetNumber:
        break;
      case FleetSortOrder.serviceDue:
        filtered.sort((VehicleAsset a, VehicleAsset b) {
          final int byDue = compareFleetServiceDue(
            signalById[a.id]?.serviceDue,
            signalById[b.id]?.serviceDue,
          );
          return byDue != 0 ? byDue : tie(a, b);
        });
      case FleetSortOrder.tyreActions:
        filtered.sort((VehicleAsset a, VehicleAsset b) {
          final int byActions = (signalById[b.id]?.tyreActions ?? 0)
              .compareTo(signalById[a.id]?.tyreActions ?? 0);
          return byActions != 0 ? byActions : tie(a, b);
        });
    }
    // Filters come from the authoritative vehicle_type values on the loaded
    // fleet rows, not from an inferred asset-number prefix.
    // Counts follow the search, so the chips and "All (N)" describe what the
    // search can actually reach instead of the whole fleet.
    final List<VehicleAsset> countScope = _searchTerm.trim().isEmpty
        ? assets
        : applyVehicleFilters(
            assets,
            vehicleTypeFilter: null,
            searchTerm: _searchTerm,
          );
    final Map<String, int> vehicleTypeCounts = <String, int>{};
    for (final VehicleAsset asset in countScope) {
      final String? type = asset.vehicleType?.trim();
      if (type == null || type.isEmpty) continue;
      vehicleTypeCounts.update(
        type,
        (int count) => count + 1,
        ifAbsent: () => 1,
      );
    }
    final List<MapEntry<String, int>> vehicleTypes =
        vehicleTypeCounts.entries.toList(growable: false)
          ..sort(
            (MapEntry<String, int> a, MapEntry<String, int> b) =>
                a.key.toLowerCase().compareTo(b.key.toLowerCase()),
          );
    final List<String> sites = assets
        .map((VehicleAsset asset) => asset.site?.trim())
        .whereType<String>()
        .where((String value) => value.isNotEmpty)
        .toSet()
        .toList(growable: false)
      ..sort();
    final List<String> statuses = assets
        .map((VehicleAsset asset) => asset.status?.trim())
        .whereType<String>()
        .where((String value) => value.isNotEmpty)
        .toSet()
        .toList(growable: false)
      ..sort();

    // Everything above the list. On a normal phone it stays pinned and only
    // the list scrolls. With large text, or a short window (landscape, split
    // screen), the pinned block alone is taller than the screen - measured at
    // 360x640 with text scale 2.0 it overflowed by 162 px and left the list
    // no room at all - so there the header scrolls WITH the list instead.
    final List<Widget> header = <Widget>[
      if (truncated) _TruncatedNotice(message: l10n.vehiclesTruncatedNotice),
      Padding(
        padding: const EdgeInsets.fromLTRB(
          TpSpace.lg,
          TpSpace.md,
          TpSpace.lg,
          TpSpace.xs,
        ),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                l10n.loginScopeFleetAssets,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
              ),
              const SizedBox(height: TpSpace.xs),
              Text(
                // Only the active count: the fleet total is the "All (N)"
                // chip just below (owner rule: each fact once per screen).
                _hasAnyStatus(assets)
                    ? l10n.fleetMockActiveAssets(_activeCount(assets))
                    : l10n.vehiclesCount(assets.length),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: TpPalette.of(context).textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ],
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(
          TpSpace.lg,
          TpSpace.md,
          TpSpace.lg,
          TpSpace.xs,
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: KeyedSubtree(
                key: VehiclesListScreenKeys.search,
                child: TpSearchField(
                  controller: _searchController,
                  hint: l10n.vehiclesSearchHint,
                  pad: TpSearchPad.mixed,
                  onChanged: (String value) =>
                      setState(() => _searchTerm = value),
                ),
              ),
            ),
          ],
        ),
      ),
      _GroupTabs(
        key: VehiclesListScreenKeys.groupTabs,
        selected: _group,
        // A search covers the whole fleet and bypasses the group, so while
        // one is typed no tab may look selected (see the filter above).
        searching: _searchTerm.trim().isNotEmpty,
        onSelect: (FleetClassGroup? g) => setState(() => _group = g),
      ),
      const SizedBox(height: TpSpace.sm),
      _VehicleTypeChipsRow(
        key: VehiclesListScreenKeys.classFilters,
        selected: _vehicleTypeFilter,
        vehicleTypes: vehicleTypes,
        allLabel: '${l10n.vehiclesAllFilter} (${countScope.length})',
        onSelect: _selectVehicleType,
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(
          TpSpace.lg,
          TpSpace.sm,
          TpSpace.lg,
          TpSpace.sm,
        ),
        // Four controls do not fit one row on a 360dp phone: the two menus
        // were squeezed below their icon + arrow width and overflowed.
        // Narrow screens put the menus on one row and the toggles below.
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final Widget site = Expanded(
              child: _FleetFilterMenu(
                icon: Icons.location_on_outlined,
                label: _siteFilter == null
                    ? '${l10n.vehiclesFieldSite}: ${l10n.vehiclesAllFilter}'
                    : _siteFilter!,
                values: sites,
                allLabel: l10n.vehiclesAllFilter,
                onSelect: (String? value) =>
                    setState(() => _siteFilter = value),
              ),
            );
            final Widget status = Expanded(
              child: _FleetFilterMenu(
                icon: Icons.tune_rounded,
                label: _statusFilter == null
                    ? '${l10n.washStatusLabel}: ${l10n.vehiclesAllFilter}'
                    : _statusFilter!,
                values: statuses,
                allLabel: l10n.vehiclesAllFilter,
                onSelect: (String? value) =>
                    setState(() => _statusFilter = value),
              ),
            );
            final Widget dueSoon = _DueSoonToggle(
              key: VehiclesListScreenKeys.dueSoon,
              label: l10n.fleetListDueSoon,
              unavailableLabel: l10n.fleetListDueSoonUnavailable,
              selected: _dueSoonOnly,
              // Loading or unavailable: the filter cannot answer, so it is
              // disabled rather than returning an empty "nothing due" list.
              available: signals != null,
              onChanged: (bool on) => setState(() => _dueSoonOnly = on),
            );
            final Widget filter = _FilterButton(
              key: VehiclesListScreenKeys.filter,
              count: _activeFilterCount,
              label: l10n.fleetListFiltersActive(_activeFilterCount),
              onPressed: () => _openFilterSheet(
                context,
                l10n,
                vehicleTypes: vehicleTypes,
                dueSoonAvailable: signals != null,
              ),
            );
            const Widget gap = SizedBox(width: TpSpace.sm);
            if (constraints.maxWidth >= 480) {
              return Row(
                children: <Widget>[
                  site,
                  gap,
                  status,
                  gap,
                  dueSoon,
                  gap,
                  filter,
                ],
              );
            }
            return Column(
              children: <Widget>[
                Row(children: <Widget>[site, gap, status]),
                const SizedBox(height: TpSpace.sm),
                Row(
                  children: <Widget>[Expanded(child: dueSoon), gap, filter],
                ),
              ],
            );
          },
        ),
      ),
      if (_opsStatusFilter != null)
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            TpSpace.lg,
            0,
            TpSpace.lg,
            TpSpace.sm,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: InputChip(
              key: VehiclesListScreenKeys.opsStatusChip,
              label: Text(l10n.fleetListOffRoadFilter),
              selected: true,
              onDeleted: () => setState(() => _opsStatusFilter = null),
              deleteButtonTooltipMessage: l10n.recordsClearFilters,
            ),
          ),
        ),
      _ScopeLine(
        key: VehiclesListScreenKeys.scope,
        country: ref.watch(activeCountryProvider),
        site: _siteFilter,
        sort: _sort,
        // Sorting by a signal that could not be read would order the list
        // by nothing; only the register order is offered then.
        signalsAvailable: signals != null,
        onSort: (FleetSortOrder order) => setState(() => _sort = order),
      ),
    ];

    const EdgeInsets listPadding = EdgeInsets.fromLTRB(
      TpSpace.lg,
      TpSpace.xs,
      TpSpace.lg,
      TpSpace.xxl,
    );
    final Widget emptyState = TpEmptyState(
      title: l10n.vehiclesEmptyTitle,
      message: _searchTerm.trim().isNotEmpty
          ? l10n.vehiclesEmptySearchMessage
          : null,
    );
    Widget assetCard(BuildContext context, int index) {
      final VehicleAsset asset = filtered[index];
      return _FleetAssetCard(
        key: VehiclesListScreenKeys.asset(asset.id),
        asset: asset,
        signal: signalById[asset.id],
        unknownAssetLabel: l10n.vehiclesUnknownAsset,
        onTap: asset.hasNavigableAssetNo
            ? () => _openDetail(asset.assetNo!)
            : null,
      );
    }

    Widget separator(BuildContext context, int index) =>
        const SizedBox(height: TpSpace.sm);
    final Widget scanBar = _ScanBar(
      key: VehiclesListScreenKeys.scanner,
      label: l10n.fleetMockScanAssetQr,
      onTap: () => context.push(const ScannerRoute().location),
    );

    final double textScale = MediaQuery.textScalerOf(context).scale(100) / 100;
    final bool headerScrolls =
        textScale > 1.3 || MediaQuery.sizeOf(context).height < 560;
    if (headerScrolls) {
      return Column(
        children: <Widget>[
          Expanded(
            child: CustomScrollView(
              slivers: <Widget>[
                SliverToBoxAdapter(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: header,
                  ),
                ),
                if (filtered.isEmpty)
                  SliverToBoxAdapter(child: emptyState)
                else
                  SliverPadding(
                    padding: listPadding,
                    sliver: SliverList.separated(
                      itemCount: filtered.length,
                      separatorBuilder: separator,
                      itemBuilder: assetCard,
                    ),
                  ),
              ],
            ),
          ),
          scanBar,
        ],
      );
    }

    return Column(
      children: <Widget>[
        ...header,
        Expanded(
          child: filtered.isEmpty
              ? emptyState
              : ListView.separated(
                  padding: listPadding,
                  itemCount: filtered.length,
                  separatorBuilder: separator,
                  itemBuilder: assetCard,
                ),
        ),
        scanBar,
      ],
    );
  }

  static bool _hasAnyStatus(List<VehicleAsset> assets) => assets.any(
        (VehicleAsset a) => a.status?.trim().isNotEmpty == true,
      );

  /// `vehicle_fleet.status` Active: "is this machine on the current fleet"
  /// (V508). Operational state lives in `ops_status` and is not counted.
  static int _activeCount(List<VehicleAsset> assets) => assets
      .where((VehicleAsset a) => a.status?.trim().toLowerCase() == 'active')
      .length;

  static AppError _unexpectedError(AppLocalizations l10n) => AppError(
        kind: AppErrorKind.unknown,
        message: l10n.stateErrorMessage,
        isRetryable: true,
      );

  static String? _formatCachedAt(DateTime? cachedAt) {
    if (cachedAt == null) {
      return null;
    }
    final DateTime local = cachedAt.toLocal();
    final String hh = local.hour.toString().padLeft(2, '0');
    final String mm = local.minute.toString().padLeft(2, '0');
    return '${local.year}-${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')} $hh:$mm';
  }
}

class _ScanBar extends StatelessWidget {
  const _ScanBar({required this.label, required this.onTap, super.key});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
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
          child: TpButton(
            label: label,
            icon: Icons.qr_code_scanner_rounded,
            variant: TpButtonVariant.secondary,
            isFullWidth: true,
            onPressed: onTap,
          ),
        ),
      ),
    );
  }
}

/// All / Vehicles / Plant and equipment / Stationary, underline tabs.
///
/// Each tab is a selectable button in one mutually exclusive group, and
/// carries a MINIMUM (not fixed) touch height so a large text scale grows the
/// row instead of clipping the label. While [searching], the search covers
/// the whole fleet, so no tab reads as selected and the tabs are disabled.
class _GroupTabs extends StatelessWidget {
  const _GroupTabs({
    required this.selected,
    required this.onSelect,
    this.searching = false,
    super.key,
  });

  final FleetClassGroup? selected;
  final ValueChanged<FleetClassGroup?> onSelect;
  final bool searching;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TpPalette palette = TpPalette.of(context);
    final List<(FleetClassGroup?, String)> tabs = <(FleetClassGroup?, String)>[
      (null, l10n.vehiclesAllFilter),
      (FleetClassGroup.vehicles, l10n.fleetMockClassVehicles),
      (FleetClassGroup.plant, l10n.fleetMockClassPlant),
      (FleetClassGroup.stationary, l10n.fleetMockClassStationary),
    ];
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: TpSpace.lg),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: palette.border)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: <Widget>[
            for (final (FleetClassGroup? group, String label) in tabs)
              _groupTab(context, palette, group, label),
          ],
        ),
      ),
    );
  }

  Widget _groupTab(
    BuildContext context,
    TpPalette palette,
    FleetClassGroup? group,
    String label,
  ) {
    final bool on = !searching && selected == group;
    return Semantics(
      button: true,
      selected: on,
      enabled: !searching,
      inMutuallyExclusiveGroup: true,
      child: InkWell(
        key: VehiclesListScreenKeys.groupTab(group),
        onTap: searching ? null : () => onSelect(group),
        child: Container(
          constraints: const BoxConstraints(
            minHeight: TpSizing.minTouchTarget,
          ),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(
            horizontal: TpSpace.md,
            vertical: TpSpace.xs,
          ),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: on ? palette.text : Colors.transparent,
                width: 3,
              ),
            ),
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: searching
                      ? palette.textMuted
                      : on
                          ? palette.text
                          : palette.textSecondary,
                  fontWeight: on ? FontWeight.w800 : FontWeight.w500,
                ),
          ),
        ),
      ),
    );
  }
}

/// "KSA · All authorized sites": what the list is scoped to.
class _ScopeLine extends StatelessWidget {
  const _ScopeLine({
    required this.country,
    required this.site,
    required this.sort,
    required this.signalsAvailable,
    required this.onSort,
    super.key,
  });

  final String? country;
  final String? site;
  final FleetSortOrder sort;
  final bool signalsAvailable;
  final ValueChanged<FleetSortOrder> onSort;

  static String sortLabel(AppLocalizations l10n, FleetSortOrder order) =>
      switch (order) {
        FleetSortOrder.assetNumber => l10n.fleetListSortAssetNo,
        FleetSortOrder.serviceDue => l10n.fleetListSortServiceDue,
        FleetSortOrder.tyreActions => l10n.fleetListSortTyreActions,
      };

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TpPalette palette = TpPalette.of(context);
    final String c = country?.trim().isNotEmpty == true
        ? country!.trim()
        : l10n.fleetMockScopeAllCountries;
    final String s = site ?? l10n.fleetMockScopeAllSites;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        TpSpace.lg,
        0,
        TpSpace.lg,
        TpSpace.sm,
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.public_rounded, size: 18, color: palette.textSecondary),
          const SizedBox(width: TpSpace.xs),
          Expanded(
            // Two lines: beside the sort control, one line cut the scope to
            // "All countries · All authoriz..." on every phone width.
            child: Text(
              '$c · $s',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context)
                  .textTheme
                  .labelMedium
                  ?.copyWith(color: palette.textSecondary),
            ),
          ),
          const SizedBox(width: TpSpace.sm),
          Flexible(
            child: PopupMenuButton<FleetSortOrder>(
              key: VehiclesListScreenKeys.sort,
              tooltip: l10n.tyreMockSortTooltip,
              onSelected: onSort,
              itemBuilder: (BuildContext context) =>
                  <PopupMenuEntry<FleetSortOrder>>[
                for (final FleetSortOrder order in FleetSortOrder.values)
                  CheckedPopupMenuItem<FleetSortOrder>(
                    value: order,
                    checked: order == sort,
                    enabled:
                        signalsAvailable || order == FleetSortOrder.assetNumber,
                    child: Text(sortLabel(l10n, order)),
                  ),
              ],
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: TpSizing.minTouchTarget,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        sortLabel(
                          l10n,
                          signalsAvailable ? sort : FleetSortOrder.assetNumber,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    ),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: palette.text,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The mock's "Due soon" pill: a real toggle over the PM plans read. While
/// that read is loading or failed it is disabled and says why, instead of
/// narrowing the list to a false "nothing is due".
class _DueSoonToggle extends StatelessWidget {
  const _DueSoonToggle({
    required this.label,
    required this.unavailableLabel,
    required this.selected,
    required this.available,
    required this.onChanged,
    super.key,
  });

  final String label;
  final String unavailableLabel;
  final bool selected;
  final bool available;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final TpPalette palette = TpPalette.of(context);
    final bool on = available && selected;
    final Widget pill = Semantics(
      button: true,
      toggled: on,
      enabled: available,
      label: available ? label : '$label. $unavailableLabel',
      excludeSemantics: true,
      child: Material(
        color: on ? palette.primary : palette.surface,
        shape: RoundedRectangleBorder(
          side: BorderSide(
            color: on ? palette.primary : palette.controlBorder,
          ),
          borderRadius: BorderRadius.circular(TpRadius.md),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: available ? () => onChanged(!selected) : null,
          child: Container(
            constraints: const BoxConstraints(
              minHeight: TpSizing.minTouchTarget,
              maxWidth: 132,
            ),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: TpSpace.md),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: on
                        ? palette.onPrimary
                        : available
                            ? palette.text
                            : palette.textMuted,
                  ),
            ),
          ),
        ),
      ),
    );
    return available ? pill : Tooltip(message: unavailableLabel, child: pill);
  }
}

/// The mock's tune button with the active-filter count badge.
class _FilterButton extends StatelessWidget {
  const _FilterButton({
    required this.count,
    required this.label,
    required this.onPressed,
    super.key,
  });

  final int count;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final TpPalette palette = TpPalette.of(context);
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: palette.surface,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: palette.controlBorder),
          borderRadius: BorderRadius.circular(TpRadius.md),
        ),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(TpRadius.md),
          child: SizedBox(
            width: TpSizing.minTouchTarget,
            height: TpSizing.minTouchTarget,
            child: Badge(
              isLabelVisible: count > 0,
              label: Text('$count'),
              backgroundColor: palette.primary,
              textColor: palette.onPrimary,
              alignment: AlignmentDirectional.topEnd,
              offset: const Offset(4, -4),
              child: Center(
                child: Icon(Icons.tune_rounded, color: palette.text),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FleetFilterMenu extends StatelessWidget {
  const _FleetFilterMenu({
    required this.icon,
    required this.label,
    required this.values,
    required this.allLabel,
    required this.onSelect,
  });

  final IconData icon;
  final String label;
  final List<String> values;
  final String allLabel;
  final ValueChanged<String?> onSelect;

  @override
  Widget build(BuildContext context) {
    final TpPalette palette = TpPalette.of(context);
    return PopupMenuButton<String?>(
      onSelected: onSelect,
      itemBuilder: (BuildContext context) => <PopupMenuEntry<String?>>[
        PopupMenuItem<String?>(value: null, child: Text(allLabel)),
        for (final String value in values)
          PopupMenuItem<String?>(value: value, child: Text(value)),
      ],
      child: Container(
        height: TpSizing.minTouchTarget,
        padding: const EdgeInsets.symmetric(horizontal: TpSpace.md),
        decoration: BoxDecoration(
          color: palette.surface,
          border: Border.all(color: palette.controlBorder),
          borderRadius: BorderRadius.circular(TpRadius.md),
        ),
        child: Row(
          children: <Widget>[
            TpIcon(icon, size: 18, color: palette.text),
            const SizedBox(width: TpSpace.sm),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ),
            Icon(Icons.keyboard_arrow_down_rounded, color: palette.text),
          ],
        ),
      ),
    );
  }
}

/// The production fleet row rendered in the approved light register style.
///
/// The leading artwork is one of the exact vehicle assets supplied with the
/// Figma hand-off. It is selected only when the real make/model/type text
/// identifies that class; an unrecognised class keeps the honest generic icon
/// instead of receiving a random vehicle photograph.
class _FleetAssetCard extends StatelessWidget {
  const _FleetAssetCard({
    required this.asset,
    required this.unknownAssetLabel,
    this.signal,
    this.onTap,
    super.key,
  });

  final VehicleAsset asset;
  final String unknownAssetLabel;

  /// PM service due and open tyre actions, or null when that read has not
  /// arrived or failed (the lines are then simply absent, never "0").
  final FleetAssetSignal? signal;
  final VoidCallback? onTap;

  static String _serviceDueLabel(AppLocalizations l10n, AssetServiceDue due) {
    if (due.isOverdue) return l10n.fleet360AlertServiceOverdue;
    final String amount = formatAssetMoney(due.remaining.toDouble());
    return switch (due.unit) {
      AssetServiceDueUnit.km => l10n.fleet360AlertServiceDueKm(amount),
      AssetServiceDueUnit.hours => l10n.fleet360AlertServiceDueHours(amount),
      AssetServiceDueUnit.days => l10n.fleet360AlertServiceDueDays(
          due.remaining,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final TpPalette palette = TpPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final String identity = asset.displayIdentity ?? unknownAssetLabel;
    final String? description = _joinNonEmpty(
      <String?>[asset.make, asset.model, vehicleTypeDisplay(asset.vehicleType)],
      separator: ' · ',
    );
    final String? displayStatus = asset.opsStatus?.trim().isNotEmpty == true
        ? asset.opsStatus!.trim()
        : asset.status?.trim();
    final TpStatusColors statusColors = palette.forStatus(
      vehicleStatusTone(displayStatus),
    );
    final String? photo = vehiclePhotoAsset(asset);

    return Semantics(
      button: onTap != null,
      label: identity,
      child: Material(
        color: palette.surface,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: palette.border),
          borderRadius: BorderRadius.circular(TpRadius.lg),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 124),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.all(TpSpace.xs),
                  child: Container(
                    width: 120,
                    height: 112,
                    decoration: BoxDecoration(
                      color: palette.surfaceAlt,
                      border: BorderDirectional(
                        end: BorderSide(color: palette.border),
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    alignment: Alignment.center,
                    child: photo == null
                        ? vehicleFallbackGlyph(
                            asset,
                            size: 54,
                            color: palette.primary,
                          )
                        : Image.asset(
                            photo,
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.contain,
                            filterQuality: FilterQuality.high,
                            semanticLabel: identity,
                          ),
                  ),
                ),
                const SizedBox(width: TpSpace.md),
                Expanded(
                  child: Padding(
                    // Room above and below the text so a tall card (status
                    // and signal lines) never touches its own border.
                    padding: const EdgeInsets.symmetric(vertical: TpSpace.md),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        // Identity and status share the title row, as in
                        // the fleet mock: the status belongs to the vehicle,
                        // not to the chevron.
                        // A Wrap, not a Row: a long identity takes its own line
                        // and the status pill drops beneath it instead of
                        // being overlapped.
                        Wrap(
                          spacing: TpSpace.sm,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: <Widget>[
                            TpIdentifierText(
                              identity,
                              style: text.titleMedium?.copyWith(
                                color: palette.text,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            // Running normally is the default and needs no
                            // badge; only a status that needs attention
                            // (repair, idle, unknown...) shows one.
                            if (displayStatus?.isNotEmpty == true &&
                                vehicleStatusTone(displayStatus) !=
                                    TpStatus.ok) ...<Widget>[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: TpSpace.sm,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: statusColors.soft,
                                  borderRadius:
                                      BorderRadius.circular(TpRadius.md),
                                  border: Border.all(color: statusColors.base),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    // The mock's status dot. Colour is never
                                    // the only signal: the label is beside it.
                                    ExcludeSemantics(
                                      child: Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          color: statusColors.base,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        displayStatus!,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: text.labelSmall?.copyWith(
                                          color: statusColors.onSoft,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (description != null) ...<Widget>[
                          const SizedBox(height: 3),
                          Text(
                            description,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.bodySmall?.copyWith(
                              color: palette.textSecondary,
                            ),
                          ),
                        ],
                        if (asset.site?.trim().isNotEmpty == true) ...<Widget>[
                          const SizedBox(height: 5),
                          Row(
                            children: <Widget>[
                              Icon(
                                Icons.location_on_outlined,
                                size: 16,
                                color: palette.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  asset.site!.trim(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: text.labelSmall?.copyWith(
                                    color: palette.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                        if (asset.currentKm != null) ...<Widget>[
                          const SizedBox(height: 5),
                          Row(
                            children: <Widget>[
                              Icon(
                                Icons.speed_rounded,
                                size: 16,
                                color: palette.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${formatVehicleOdometer(asset.currentKm!)} km',
                                // "68,420 km" keeps its order in Arabic.
                                textDirection: TextDirection.ltr,
                                style: text.labelSmall?.copyWith(
                                  color: palette.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                        ..._signalLines(context, palette, text),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: TpSpace.xs),
                Icon(
                  Icons.chevron_right_rounded,
                  color: palette.text,
                  size: TpSizing.iconLg,
                ),
                const SizedBox(width: TpSpace.sm),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// "Service due in 320 km" / "2 tyre actions", from the register-wide PM
  /// and tyre-action read. Nothing is drawn for an asset with no plan and
  /// no open action: an empty line would read as a measurement.
  List<Widget> _signalLines(
    BuildContext context,
    TpPalette palette,
    TextTheme text,
  ) {
    final FleetAssetSignal? s = signal;
    if (s == null) return const <Widget>[];
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AssetServiceDue? due = s.serviceDue;
    final List<Widget> items = <Widget>[
      if (due != null)
        _SignalLine(
          key: VehiclesListScreenKeys.serviceDue(asset.id),
          icon: due.unit == AssetServiceDueUnit.days
              ? Icons.event_outlined
              : Icons.schedule_rounded,
          label: _serviceDueLabel(l10n, due),
          tone: due.isOverdue
              ? palette.forStatus(TpStatus.critical)
              : s.isDueSoon
                  ? palette.forStatus(TpStatus.warning)
                  : palette.forStatus(TpStatus.info),
        ),
      if (s.tyreActions > 0)
        _SignalLine(
          key: VehiclesListScreenKeys.tyreActions(asset.id),
          icon: Icons.tire_repair_outlined,
          label: l10n.fleet360AlertTyreActions(s.tyreActions),
          tone: palette.forStatus(TpStatus.warning),
        ),
    ];
    if (items.isEmpty) return const <Widget>[];
    return <Widget>[
      const SizedBox(height: 5),
      Wrap(spacing: TpSpace.md, runSpacing: 2, children: items),
    ];
  }
}

class _SignalLine extends StatelessWidget {
  const _SignalLine({
    required this.icon,
    required this.label,
    required this.tone,
    super.key,
  });

  final IconData icon;
  final String label;
  final TpStatusColors tone;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        TpIcon(icon, size: 16, color: tone.base),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: tone.onSoft,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
      ],
    );
  }
}

/// Joins the non-blank values in [parts] with [separator]. Returns null when
/// nothing survives, so a caller can tell "no detail line" apart from an
/// empty string that would still take up layout space.
String? _joinNonEmpty(List<String?> parts, {required String separator}) {
  final List<String> present = parts
      .whereType<String>()
      .map((String s) => s.trim())
      .where((String s) => s.isNotEmpty)
      .toList(growable: false);
  return present.isEmpty ? null : present.join(separator);
}

/// A slim, non-blocking notice that the list may be shorter than the whole
/// fleet. Not a full-screen state: there IS a usable, complete-looking list
/// underneath it, and the seven-state widgets are for when there is nothing
/// else to show.
class _TruncatedNotice extends StatelessWidget {
  const _TruncatedNotice({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final TpPalette palette = TpPalette.of(context);
    final TpStatusColors colors = palette.forStatus(TpStatus.info);
    return Container(
      width: double.infinity,
      color: colors.soft,
      padding: const EdgeInsets.symmetric(
        horizontal: TpSpace.lg,
        vertical: TpSpace.sm,
      ),
      child: Text(
        message,
        style: Theme.of(context)
            .textTheme
            .labelSmall
            ?.copyWith(color: colors.onSoft),
      ),
    );
  }
}

/// Exact vehicle-type values from the live fleet register.
class _VehicleTypeChipsRow extends StatelessWidget {
  const _VehicleTypeChipsRow({
    required this.selected,
    required this.vehicleTypes,
    required this.allLabel,
    required this.onSelect,
    super.key,
  });

  final String? selected;
  final List<MapEntry<String, int>> vehicleTypes;
  final String allLabel;
  final ValueChanged<String?> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: TpSpace.lg),
        children: <Widget>[
          _VehicleTypeChip(
            label: allLabel,
            isSelected: selected == null,
            onTap: () => onSelect(null),
          ),
          for (final MapEntry<String, int> type in vehicleTypes) ...<Widget>[
            const SizedBox(width: TpSpace.xs),
            _VehicleTypeChip(
              label: '${type.key} (${type.value})',
              isSelected: selected == type.key,
              onTap: () => onSelect(type.key),
            ),
          ],
        ],
      ),
    );
  }
}

class _VehicleTypeChip extends StatelessWidget {
  const _VehicleTypeChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final TpPalette palette = TpPalette.of(context);
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (bool _) => onTap(),
      showCheckmark: false,
      backgroundColor: palette.surfaceAlt,
      selectedColor: palette.primary,
      labelStyle: Theme.of(context)
          .textTheme
          .labelMedium
          ?.copyWith(color: isSelected ? palette.onPrimary : palette.text),
      side: BorderSide(
        color: isSelected ? palette.primary : palette.border,
        width: TpBorderWidth.hairline,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(TpRadius.pill),
      ),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
    );
  }
}
