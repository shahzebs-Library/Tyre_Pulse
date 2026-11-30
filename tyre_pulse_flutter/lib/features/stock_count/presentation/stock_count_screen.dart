library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show CustomSemanticsAction;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tyre_pulse/app/router/back_navigation.dart';
import 'package:tyre_pulse/app/router/routes.dart';
import 'package:tyre_pulse/app/theme/tp_colors.dart';
import 'package:tyre_pulse/app/theme/tp_spacing.dart';
import 'package:tyre_pulse/core/design_system/design_system.dart';
import 'package:tyre_pulse/core/errors/app_error.dart';
import 'package:tyre_pulse/core/network/supabase_error_mapper.dart';
import 'package:tyre_pulse/core/workspace/workspace_providers.dart';
import 'package:tyre_pulse/features/inventory/domain/job_card_issue.dart';
import 'package:tyre_pulse/features/inventory/inventory_providers.dart';
import 'package:tyre_pulse/features/inventory/presentation/inventory_copy.dart';
import 'package:tyre_pulse/features/inventory/presentation/job_card_issue_screen.dart';
import 'package:tyre_pulse/features/inventory/presentation/my_audits_screen.dart';
import 'package:tyre_pulse/features/inventory/presentation/physical_inventory_screen.dart';
import 'package:tyre_pulse/features/inventory/presentation/store_receipt_screen.dart';
import 'package:tyre_pulse/features/inventory/presentation/transfers_screen.dart';
import 'package:tyre_pulse/features/scanning/presentation/asset_camera_scanner_dialog.dart';
import 'package:tyre_pulse/features/stock_count/data/stock_count_recorder.dart';
import 'package:tyre_pulse/features/stock_count/domain/stock_item.dart';
import 'package:tyre_pulse/features/stock_count/domain/store_item_card.dart';
import 'package:tyre_pulse/features/stock_count/presentation/stock_count_copy.dart';
import 'package:tyre_pulse/features/stock_count/presentation/store_brand_field.dart';
import 'package:tyre_pulse/features/stock_count/presentation/store_history_copy.dart';
import 'package:tyre_pulse/features/stock_count/presentation/store_history_screen.dart';
import 'package:tyre_pulse/features/stock_count/presentation/store_item_screen.dart';
import 'package:tyre_pulse/features/stock_count/stock_count_providers.dart';
import 'package:tyre_pulse/features/stock_count/store_item_providers.dart';

class StockCountScreen extends ConsumerStatefulWidget {
  const StockCountScreen({required this.route, super.key});
  final StockCountRoute route;

  @override
  ConsumerState<StockCountScreen> createState() => _StockCountScreenState();
}

class _StockCountScreenState extends ConsumerState<StockCountScreen> {
  final TextEditingController _search = TextEditingController();
  StockCountFilter _filter = StockCountFilter.all;

  /// The search term sent to the serial / barcode lookup: set after a short
  /// pause in typing (so each keystroke is not a server read), or at once
  /// for a scan.
  String _codeTerm = '';
  Timer? _codeDebounce;

  /// The term the list is filtered by (trimmed, lower case): follows the
  /// box after a short pause, so a fast typist does not re-filter a large
  /// register on every key.
  String _term = '';
  Timer? _termDebounce;

  void _searchChanged(String value) {
    final String typed = value.trim().toLowerCase();
    // Only the clear button depends on the raw text.
    if ((value.trim().isEmpty) != _searchWasEmpty) {
      setState(() => _searchWasEmpty = value.trim().isEmpty);
    }
    _termDebounce?.cancel();
    if (typed.isEmpty) {
      if (_term.isNotEmpty) setState(() => _term = '');
    } else {
      _termDebounce = Timer(const Duration(milliseconds: 150), () {
        if (mounted && _term != typed) setState(() => _term = typed);
      });
    }
    _codeDebounce?.cancel();
    final String t = value.trim();
    if (t.length < 4) {
      if (_codeTerm.isNotEmpty) setState(() => _codeTerm = '');
      return;
    }
    _codeDebounce = Timer(const Duration(milliseconds: 450), () {
      if (mounted) setState(() => _codeTerm = t);
    });
  }

  Future<void> _scanSearch() async {
    final String? code = await showAssetCameraScanner(context);
    if (code == null || !mounted) return;
    _codeDebounce?.cancel();
    _termDebounce?.cancel();
    setState(() {
      _search.text = code.trim();
      _codeTerm = code.trim();
      _term = code.trim().toLowerCase();
      _searchWasEmpty = _term.isEmpty;
    });
  }

  bool _searchWasEmpty = true;

  // Worked out once per loaded list, not on every rebuild (a tap, a key, a
  // count): the photos key, the reorder count and each line's search text.
  List<StockItem>? _indexedRows;
  String _facesKey = '';
  int _lowCount = 0;
  List<StockSearchIndex> _index = const <StockSearchIndex>[];

  void _reindex(List<StockItem> rows) {
    if (identical(rows, _indexedRows)) return;
    _indexedRows = rows;
    _facesKey = stockFacesKey(rows);
    _lowCount = rows.where((StockItem row) => row.needsReorder).length;
    _index = <StockSearchIndex>[
      for (final StockItem row in rows) StockSearchIndex.of(row),
    ];
    _staleFor = null;
    _visibleFor = null;
  }

  // "Not counted today", recomputed only when the list, the phone's own
  // counts or the day change.
  (List<StockItem>, Map<String, DateTime>, int)? _staleFor;
  int _staleCount = 0;

  int _stale(List<StockItem> rows, DateTime now, Map<String, DateTime> local) {
    final int day = now.year * 10000 + now.month * 100 + now.day;
    final (List<StockItem>, Map<String, DateTime>, int)? f = _staleFor;
    if (f == null ||
        !identical(f.$1, rows) ||
        !identical(f.$2, local) ||
        f.$3 != day) {
      _staleCount = rows
          .where((StockItem row) => !stockLineCountedToday(row, now, local))
          .length;
      _staleFor = (rows, local, day);
    }
    return _staleCount;
  }

  // The filtered list, recomputed only when one of its inputs changes.
  (
    List<StockItem>,
    String,
    StockCountFilter,
    StockCodeMatch?,
    Map<String, DateTime>,
    int,
  )? _visibleFor;
  List<StockItem> _visible = const <StockItem>[];

  List<StockItem> _filtered(
    List<StockItem> rows,
    String term,
    StockCodeMatch? code,
    DateTime now,
    Map<String, DateTime> local,
  ) {
    final int day = now.year * 10000 + now.month * 100 + now.day;
    final f = _visibleFor;
    // The phone's own counts only matter to the "not counted" filter.
    final bool usesLocal = _filter == StockCountFilter.stale;
    if (f != null &&
        identical(f.$1, rows) &&
        f.$2 == term &&
        f.$3 == _filter &&
        identical(f.$4, code) &&
        (!usesLocal || (identical(f.$5, local) && f.$6 == day))) {
      return _visible;
    }
    final String termKey = stockSearchKey(term);
    _visible = <StockItem>[
      for (int i = 0; i < rows.length; i++)
        if (switch (_filter) {
              StockCountFilter.all => true,
              StockCountFilter.low => rows[i].needsReorder,
              StockCountFilter.stale =>
                !stockLineCountedToday(rows[i], now, local),
            } &&
            _index[i].matches(rows[i], term, termKey, codeMatch: code))
          rows[i],
    ];
    _visibleFor = (rows, term, _filter, code, local, day);
    return _visible;
  }

  String? _busyId;

  @override
  void initState() {
    super.initState();
    // Home's store tiles ask for a filter ("Need reorder" -> low stock,
    // "Not counted" -> not counted today, "Items" -> all).
    _filter =
        ref.read(stockCountRequestedFilterProvider) ?? StockCountFilter.all;
    // Cleared after the first frame: a provider may not change during build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(stockCountRequestedFilterProvider.notifier).take();
    });
    ref.listenManual<StockCountFilter?>(stockCountRequestedFilterProvider, (
      StockCountFilter? previous,
      StockCountFilter? next,
    ) {
      if (next == null || !mounted) return;
      final StockCountFilter? f =
          ref.read(stockCountRequestedFilterProvider.notifier).take();
      if (f != null) setState(() => _filter = f);
    });
  }

  /// The genuine / not genuine mark chosen on a line before "Matches" (and
  /// the starting choice in the count dialog). Null = not stated.
  final Map<String, bool?> _genuine = <String, bool?>{};

  /// A brand stated on this phone this session for a line (the shelf brand
  /// sent with a count, or picked on the card before "Matches"). Shown on
  /// the row at once; the approved brand changes only after review.
  final Map<String, String> _brand = <String, String>{};

  /// The shared faces read for [item] (no extra read: the list's key).
  StockItemFace? _face(StockItem item) {
    final String? id = item.itemId;
    if (id == null || _facesKey.isEmpty) return null;
    return ref.read(stockItemFacesProvider(_facesKey)).asData?.value[id];
  }

  String? _currentBrand(StockItem item) =>
      stockCurrentBrand(face: _face(item), lineBrand: item.brand);

  /// Sends the brand seen on the shelf as a brand correction for approval
  /// (`inv_correction_request`, the same path as Set brand on the item
  /// card) after the count itself was saved, and returns the sentence to
  /// add. A line not linked to a catalogue item keeps the brand only with
  /// the count (entered_refs.brand) for the reviewer.
  Future<String> _sendBrand(
    StockItem item,
    String brand,
    StockCountCopy copy,
  ) async {
    final String? canonicalId = _face(item)?.canonicalId;
    if (canonicalId == null || canonicalId.isEmpty) {
      return copy('brandKeptWithCount');
    }
    try {
      await ref.read(storeItemRepositoryProvider).correctBrand(
            targetKind: 'canonical',
            targetId: canonicalId,
            brand: brand,
            reason: copy('brandReason'),
            idempotencyKey: ref.read(inventoryIdFactoryProvider)(),
          );
      return copy('brandSent');
    } on Object {
      return copy('brandNotSent');
    }
  }

  /// [outcome]'s message, plus what happened to a stated brand [change].
  Future<String> _withBrand(
    StockItem item,
    String? change,
    _CountOutcome outcome,
    StockCountCopy copy,
  ) async {
    if (change == null || !outcome.saved) return outcome.message;
    if (mounted) setState(() => _brand[item.id] = change);
    final String extra = await _sendBrand(item, change, copy);
    return '${outcome.message} $extra';
  }

  /// Quick +/- (Expo `quickAdjust`): one audited movement per tap.
  Future<void> _adjust(StockItem item, int delta, StockCountCopy copy) async {
    if (_busyId != null) return;
    if (delta < 0 && item.quantity <= 0) return;
    final workspace = ref.read(workspaceContextProvider);
    if (workspace == null) return;
    setState(() => _busyId = item.id);
    try {
      final bool queued = await ref
          .read(stockCountRepositoryProvider)
          .adjust(item: item, delta: delta, workspace: workspace);
      ref.invalidate(stockItemsProvider);
      if (queued && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(copy('offlineSaved'))),
        );
      }
    } on Object catch (e) {
      ref.invalidate(stockItemsProvider);
      if (mounted) {
        // A count difference needs an approver (WP5): a +/- by someone
        // without adjustment_approve is refused by the server. Say so, and
        // point to the count, which is recorded for review instead.
        final String text = e is SupabaseFailure && e.isPermissionDenied
            ? copy('needsApproval')
            : copy('saveFailed');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(text)),
        );
      }
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  /// The item card: photo, where it is, part numbers, brand, movements;
  /// levels and receiving stay one tap further on its app bar.
  Future<void> _open(
    StockItem item, {
    required StockCountCopy copy,
    required bool canAdjust,
  }) async {
    await Navigator.of(context).push(
      StoreItemScreen.route(
        item,
        countPanel: (BuildContext context) => _CountPanel(
          item: item,
          canAdjust: canAdjust,
          facesKey: _facesKey,
          initialGenuine: _genuine[item.id],
          onGenuine: (bool? value) => _genuine[item.id] = value,
          initialBrand: _brand[item.id],
          onBrand: (String? value) => setState(() {
            if (value == null) {
              _brand.remove(item.id);
            } else {
              _brand[item.id] = value;
            }
          }),
          onMatches: () => _matches(item, copy),
          onCount: () => _count(item, copy),
          onAdjust: (int delta) => _adjust(item, delta, copy),
          onMove: (JobCardMove move) => _move(item, move),
        ),
      ),
    );
    if (mounted) ref.invalidate(stockItemsProvider);
  }

  /// Issue this stock to a job card, or take it back from one.
  Future<void> _move(StockItem item, JobCardMove move) async {
    final bool? posted = await Navigator.of(context).push<bool>(
      JobCardIssueScreen.route(item: item, move: move),
    );
    if (posted == true) ref.invalidate(stockItemsProvider);
  }

  /// Add stock for a tyre size at a site. Recorded as a proposed new line
  /// for approval (never a direct stock write): a reviewer identifies the
  /// item and an approver posts the quantity. Reorder thresholds are set on
  /// the web once the line exists.
  Future<void> _add(StockCountCopy copy, List<StockItem> rows) async {
    final workspace = ref.read(workspaceContextProvider);
    if (workspace == null) return;
    final List<String> sites = <String>{
      for (final StockItem row in rows)
        if ((row.site ?? '').trim().isNotEmpty) row.site!.trim(),
    }.toList()
      ..sort();
    bool saving = false;
    String? problem;
    String? outcome;
    await showDialog<bool>(
      context: context,
      // The dialog route owns its controllers (disposed only once the route
      // has finished animating out; see [_CountDialog] for the crash this
      // avoids).
      builder: (BuildContext dialogContext) => _OwnedControllers(
        count: 4,
        builder: (BuildContext context, List<TextEditingController> c) {
          final TextEditingController size = c[0];
          final TextEditingController description = c[1];
          final TextEditingController site = c[2];
          final TextEditingController quantity = c[3];
          return StatefulBuilder(
            builder: (BuildContext context, StateSetter setDialogState) =>
                // While a capture is being sent the dialog cannot be dismissed
                // (back or barrier), so it cannot be reopened and sent twice.
                PopScope(
              canPop: !saving,
              child: AlertDialog(
                title: Text(copy('addTitle')),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      TextField(
                        key: const Key('stock.add.size'),
                        controller: size,
                        autofocus: true,
                        decoration: tpFieldDecoration(
                          context,
                          labelText: copy('size'),
                        ),
                      ),
                      TextField(
                        key: const Key('stock.add.description'),
                        controller: description,
                        decoration: tpFieldDecoration(
                          context,
                          labelText: copy('description'),
                        ),
                      ),
                      TextField(
                        key: const Key('stock.add.site'),
                        controller: site,
                        decoration: tpFieldDecoration(
                          context,
                          labelText: copy('site'),
                        ),
                      ),
                      if (sites.isNotEmpty) ...<Widget>[
                        const SizedBox(height: TpSpace.xs),
                        Wrap(
                          spacing: TpSpace.xs,
                          runSpacing: TpSpace.xs,
                          children: <Widget>[
                            for (final String option in sites)
                              ActionChip(
                                label: Text(option),
                                onPressed: () =>
                                    setDialogState(() => site.text = option),
                              ),
                          ],
                        ),
                      ],
                      TpNumberField(
                        key: const Key('stock.add.quantity'),
                        controller: quantity,
                        padLabel: copy('quantity'),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: false,
                        ),
                        decoration: tpFieldDecoration(
                          context,
                          labelText: copy('quantity'),
                        ),
                      ),
                      const SizedBox(height: TpSpace.sm),
                      Text(
                        copy('addNote'),
                        key: const Key('stock.add.note'),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      if (problem != null) ...<Widget>[
                        const SizedBox(height: TpSpace.sm),
                        Text(
                          problem!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                actions: <Widget>[
                  TextButton(
                    onPressed:
                        saving ? null : () => Navigator.pop(context, false),
                    child: Text(copy('cancel')),
                  ),
                  FilledButton(
                    key: const Key('stock.add.save'),
                    onPressed: saving
                        ? null
                        : () async {
                            // In-flight guard: a second tap that lands before the
                            // rebuild disables the button would otherwise record
                            // a second capture (each send mints its own key).
                            if (saving) return;
                            final int? qty = int.tryParse(quantity.text.trim());
                            final String? issue = size.text.trim().isEmpty
                                ? copy('sizeRequired')
                                : site.text.trim().isEmpty
                                    ? copy('siteRequired')
                                    : (qty == null || qty < 0)
                                        ? copy('invalid')
                                        : null;
                            if (issue != null) {
                              setDialogState(() => problem = issue);
                              return;
                            }
                            setDialogState(() {
                              saving = true;
                              problem = null;
                            });
                            final _AddOutcome result = await _recordNew(
                              size: size.text,
                              description: description.text,
                              site: site.text,
                              quantity: qty!,
                              copy: copy,
                            );
                            if (result.done) {
                              outcome = result.message;
                              if (context.mounted) Navigator.pop(context, true);
                            } else {
                              setDialogState(() {
                                saving = false;
                                problem = result.message;
                              });
                            }
                          },
                    child: saving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          )
                        : Text(copy('add')),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    if (outcome != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(outcome!)),
      );
    }
  }

  @override
  void dispose() {
    _codeDebounce?.cancel();
    _termDebounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final StockCountCopy copy = StockCountCopy.of(context);
    final AsyncValue<List<StockItem>> state = ref.watch(stockItemsProvider);
    // The last list that loaded: shown while a reload runs or after it failed
    // (offline), so the shelf never disappears behind a spinner.
    final List<StockItem>? cached = ref.watch(
      lastStockItemsProvider.select(
        (Map<String, List<StockItem>> m) =>
            m[LastStockItemsNotifier.keyFor(ref.watch(activeCountryProvider))],
      ),
    );
    final String fallback = TpBackFallbacks.forRoute(widget.route);
    return TpScaffold(
      backFallback: fallback,
      appBar: TpAppBar(
        title: copy('title'),
        backFallback: fallback,
        actions: <Widget>[
          // At most three icons on a phone bar; the rest sit in a labelled
          // overflow menu. Counts, transfers and receipts are pushed with
          // Navigator: their routes belong in reserved router files (see
          // docs/inventory_reserved_patch.md). Same `stock` module gate.
          // Goods received against an open PO line, sent for approval.
          IconButton(
            key: const Key('stock.receiveGoods'),
            tooltip: InventoryCopy.of(context)('sr_entry'),
            icon: const Icon(Icons.move_to_inbox_outlined),
            onPressed: () => unawaited(
              Navigator.of(context).push(StoreReceiptScreen.route()),
            ),
          ),
          // Store history: every movement, filterable. Same `stock` gate.
          IconButton(
            key: const Key('stock.history'),
            tooltip: StoreHistoryCopy.of(context)('historyTitle'),
            icon: const Icon(Icons.history_rounded),
            onPressed: () => unawaited(
              Navigator.of(context).push(StoreHistoryScreen.route()),
            ),
          ),
          PopupMenuButton<String>(
            key: const Key('stock.more'),
            tooltip: InventoryCopy.of(context)('sr_more'),
            onSelected: (String v) {
              final NavigatorState nav = Navigator.of(context);
              switch (v) {
                case 'counts':
                  unawaited(nav.push(MyAuditsScreen.route()));
                case 'transfers':
                  unawaited(nav.push(TransfersScreen.route()));
                case 'add':
                  unawaited(
                    _add(
                      copy,
                      switch (state) {
                        AsyncData<List<StockItem>>(:final value) => value,
                        _ => const <StockItem>[],
                      },
                    ),
                  );
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                key: const Key('stock.add'),
                value: 'add',
                child: ListTile(
                  leading: const Icon(Icons.add_rounded),
                  title: Text(copy('add')),
                ),
              ),
              PopupMenuItem<String>(
                key: const Key('stock.myCounts'),
                value: 'counts',
                child: ListTile(
                  leading: const TpIcon(Icons.fact_check_outlined),
                  title: Text(copy('myCounts')),
                ),
              ),
              PopupMenuItem<String>(
                key: const Key('stock.transfers'),
                value: 'transfers',
                child: ListTile(
                  leading: const Icon(Icons.swap_horiz_rounded),
                  title: Text(copy('transfers')),
                ),
              ),
            ],
          ),
        ],
      ),
      // Physical inventory sits outside the menu (owner): a labelled button
      // that stays while the list loads, fails or is offline.
      banner: Padding(
        padding: const EdgeInsets.fromLTRB(
          TpSpace.lg,
          TpSpace.sm,
          TpSpace.lg,
          0,
        ),
        child: TpButton.secondary(
          key: const Key('stock.physicalInventory'),
          label: InventoryCopy.of(context)('pi_entry'),
          icon: Icons.inventory_2_outlined,
          isFullWidth: true,
          onPressed: () => unawaited(
            Navigator.of(context).push(PhysicalInventoryScreen.route()),
          ),
        ),
      ),
      body: _body(copy, state, cached),
    );
  }

  /// The list, kept on screen from the last good load while a reload runs
  /// or after it failed, with a banner saying so. A full screen spinner or
  /// error only when nothing was ever loaded.
  Widget _body(
    StockCountCopy copy,
    AsyncValue<List<StockItem>> state,
    List<StockItem>? cached,
  ) {
    if (state is AsyncData<List<StockItem>>) return _content(copy, state.value);
    final List<StockItem>? last = cached ?? state.asData?.value;
    if (state.isLoading) {
      return last == null
          ? const TpLoadingState()
          : _content(copy, last, banner: _ListBanner.refreshing);
    }
    final Object? error = state.error;
    if (last != null) {
      return _content(
        copy,
        last,
        banner: error is SupabaseFailure && error.isConnectivity
            ? _ListBanner.offline
            : _ListBanner.refreshFailed,
      );
    }
    return TpErrorState(
      error: switch (error) {
        final SupabaseFailure failure => failure.error,
        final AppError appError => appError,
        _ => AppError(
            kind: AppErrorKind.unknown,
            message: copy('loadFailed'),
            cause: error,
            isRetryable: true,
          ),
      },
      onRetry: () => ref.invalidate(stockItemsProvider),
    );
  }

  Widget _content(
    StockCountCopy copy,
    List<StockItem> rows, {
    _ListBanner? banner,
  }) {
    // One thumbnail / brand read for the whole register, not per filter.
    _reindex(rows);
    final String facesKey = _facesKey;
    final DateTime now = DateTime.now();
    final Map<String, DateTime> local = ref.watch(stockCountedTodayProvider);
    final bool canAdjust = ref.watch(canPostCountDifferenceProvider);
    bool counted(StockItem row) => stockLineCountedToday(row, now, local);
    final int low = _lowCount;
    final int stale = _stale(rows, now, local);
    final String term = _term;
    final bool lookingUp =
        _codeTerm.isNotEmpty && _codeTerm.toLowerCase() == term;
    final AsyncValue<StockCodeMatch>? code =
        lookingUp ? ref.watch(stockCodeMatchProvider(_codeTerm)) : null;
    final List<StockItem> visible =
        _filtered(rows, term, code?.value, now, local);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(stockItemsProvider);
        ref.invalidate(stockItemFacesProvider);
        await ref.read(stockItemsProvider.future);
      },
      // Slivers, so only the lines on screen are built: a register of
      // thousands of lines used to build every line before the first frame.
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        // A scroll puts the keyboard away so it never covers the list.
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: <Widget>[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              TpSpace.lg,
              TpSpace.md,
              TpSpace.lg,
              0,
            ),
            sliver: SliverList.list(
              children: <Widget>[
                if (banner != null) ...<Widget>[
                  _ListBannerView(banner: banner, copy: copy),
                  const SizedBox(height: TpSpace.sm),
                ],
                // One compact strip (owner, 2026-11-29): number and label on
                // one line each, so "Need reorder" never wraps into a tall
                // tile. A tap on a count opens that filter.
                _SummaryStrip(
                  segments: <_Segment>[
                    _Segment(
                      key: 'items',
                      value: rows.length,
                      label: copy('items'),
                      filter: StockCountFilter.all,
                    ),
                    _Segment(
                      key: 'reorder',
                      value: low,
                      label: copy('reorder'),
                      filter: StockCountFilter.low,
                      tone: low > 0 ? TpStatus.warning : null,
                    ),
                    _Segment(
                      key: 'notToday',
                      value: stale,
                      label: copy('notToday'),
                      filter: StockCountFilter.stale,
                    ),
                  ],
                  selected: _filter,
                  onSelect: (StockCountFilter f) => setState(() => _filter = f),
                ),
                const SizedBox(height: TpSpace.md),
                TpNumberField(
                  key: const Key('stock.search'),
                  search: TpSearchPad.code,
                  padLabel: copy('searchCodes'),
                  controller: _search,
                  // Never opens the keyboard on entry; a tap outside closes it.
                  autofocus: false,
                  onTapOutside: (_) =>
                      FocusManager.instance.primaryFocus?.unfocus(),
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) =>
                      FocusManager.instance.primaryFocus?.unfocus(),
                  onChanged: _searchChanged,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search_rounded),
                    hintText: copy('searchCodes'),
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        if (!_searchWasEmpty)
                          IconButton(
                            key: const Key('stock.search.clear'),
                            tooltip: copy('clearSearch'),
                            onPressed: () => setState(() {
                              _codeDebounce?.cancel();
                              _termDebounce?.cancel();
                              _search.clear();
                              _codeTerm = '';
                              _term = '';
                              _searchWasEmpty = true;
                            }),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        IconButton(
                          key: const Key('stock.search.scan'),
                          tooltip: copy('scanCode'),
                          onPressed: () => unawaited(_scanSearch()),
                          icon: const Icon(Icons.qr_code_scanner_rounded),
                        ),
                      ],
                    ),
                  ),
                ),
                if (code != null && code.isLoading) ...<Widget>[
                  const SizedBox(height: TpSpace.xs),
                  Text(
                    copy('lookingUpCode'),
                    key: const Key('stock.search.lookingUp'),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ] else if (code != null && code.hasError) ...<Widget>[
                  const SizedBox(height: TpSpace.xs),
                  Text(
                    copy('codeLookupOffline'),
                    key: const Key('stock.search.lookupFailed'),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
                const SizedBox(height: TpSpace.md),
              ],
            ),
          ),
          if (visible.isEmpty)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                TpSpace.lg,
                0,
                TpSpace.lg,
                TpSpace.xxxl,
              ),
              sliver: SliverToBoxAdapter(
                child: SizedBox(
                  height: MediaQuery.sizeOf(context).height * 0.4,
                  child: TpEmptyState(
                    icon: Icons.inventory_2_outlined,
                    title: copy('empty'),
                    message:
                        term.isEmpty ? copy('emptyBody') : copy('noCodeMatch'),
                  ),
                ),
              ),
            )
          else
            // One compact line per item (owner, 2026-11-27): thumbnail, name
            // and brand / bin, quantity and a status dot. Counting, genuine,
            // SKU, bins and part numbers are on the item card a tap away.
            // Same look as a TpCard around the lines, drawn as a sliver.
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                TpSpace.lg,
                0,
                TpSpace.lg,
                TpSpace.xxxl,
              ),
              sliver: SliverList.separated(
                key: const Key('stock.list'),
                itemCount: visible.length,
                separatorBuilder: (BuildContext context, int i) =>
                    const SizedBox(height: TpSpace.sm),
                itemBuilder: (BuildContext context, int i) {
                  final StockItem item = visible[i];
                  return _StockRow(
                    key: ValueKey<String>(item.id),
                    item: item,
                    copy: copy,
                    countedToday: counted(item),
                    facesKey: facesKey,
                    localGenuine: _genuine[item.id],
                    localBrand: _brand[item.id],
                    onOpen: () => unawaited(
                      _open(item, copy: copy, canAdjust: canAdjust),
                    ),
                    onQuickMatches: (StockGenuine g) => unawaited(
                      _quickMatches(
                        item,
                        copy,
                        g,
                        canAdjust: canAdjust,
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  /// "Doesn't match" (and Count for an approver): the person types what is
  /// on the shelf. The dialog owns its text controllers (see [_CountDialog]),
  /// so nothing it renders is disposed while its route is still animating
  /// out.
  Future<void> _count(StockItem item, StockCountCopy copy) async {
    final String? message = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) => _CountDialog(
        item: item,
        copy: copy,
        initialGenuine: _genuine[item.id],
        initialBrand: _brand[item.id] ?? _currentBrand(item),
        currentBrand: _currentBrand(item),
        onSave: (_CountInput input) async {
          _genuine[item.id] = input.genuine;
          final String? change =
              stockBrandChange(input.brand, _currentBrand(item));
          final _CountOutcome outcome = await _record(
            item: item,
            count: input.count,
            reason: input.reason,
            genuine: input.genuine,
            genuineNote: input.genuineNote,
            brand: change,
            copy: copy,
          );
          return _withBrand(item, change, outcome, copy);
        },
      ),
    );
    if (message != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
    // The balance does not change from a count; nothing to reload.
  }

  /// "Matches": one tap records a physical count equal to the system
  /// quantity, through the same path as the count dialog.
  Future<void> _matches(StockItem item, StockCountCopy copy) async {
    if (_busyId != null) return;
    setState(() => _busyId = item.id);
    final String? change =
        stockBrandChange(_brand[item.id], _currentBrand(item));
    final _CountOutcome outcome = await _record(
      item: item,
      count: item.quantity,
      reason: null,
      genuine: _genuine[item.id],
      genuineNote: null,
      brand: change,
      copy: copy,
      matches: true,
    );
    final String message = await _withBrand(item, change, outcome, copy);
    if (!mounted) return;
    setState(() => _busyId = null);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  /// Long-press "Matches" on a row: records that the shelf matches the
  /// system for this line, through the same recorder and offline outbox as
  /// the card. The count is held on the phone for the snackbar's 5 seconds
  /// so Undo truly removes it (nothing was sent); then it is sent. When the
  /// line still needs a decision first (genuine status unchecked, or an
  /// approver who posts differences) it opens the card instead.
  Future<void> _quickMatches(
    StockItem item,
    StockCountCopy copy,
    StockGenuine genuine, {
    required bool canAdjust,
  }) async {
    if (canAdjust || genuine == StockGenuine.unchecked) {
      await _open(item, copy: copy, canAdjust: canAdjust);
      return;
    }
    if (_busyId != null) return;
    final workspace = ref.read(workspaceContextProvider);
    if (workspace == null) return;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    void say(String m) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(m)));
    }

    final bool? mark = switch (genuine) {
      StockGenuine.genuine => true,
      StockGenuine.notGenuine => false,
      _ => null,
    };
    final StockCountRecorder recorder = ref.read(stockCountRecorderProvider);
    setState(() => _busyId = item.id);
    String id;
    try {
      id = await recorder.recordHeld(
        item: item,
        count: item.quantity,
        userId: workspace.userId,
        fallbackCountry: workspace.activeCountry,
        genuine: mark,
        brand: stockBrandChange(_brand[item.id], _currentBrand(item)),
      );
    } on StockCountRecordFailure catch (f) {
      say(
        switch (f.problem) {
          StockCountRecordProblem.noPlace => copy('countNoPlace'),
          StockCountRecordProblem.needsConnectionForSession =>
            copy('countNeedsConnection'),
          StockCountRecordProblem.storage => copy('saveFailed'),
        },
      );
      return;
    } on SupabaseFailure catch (f) {
      say(f.error.message);
      return;
    } on Object {
      say(copy('saveFailed'));
      return;
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
    unawaited(HapticFeedback.mediumImpact());
    final CountedTodayNotifier counted =
        ref.read(stockCountedTodayProvider.notifier);
    final DateTime? before = ref.read(stockCountedTodayProvider)[item.id];
    counted.mark(item.id, DateTime.now());
    bool undone = false;
    messenger.hideCurrentSnackBar();
    final ScaffoldFeatureController<SnackBar, SnackBarClosedReason> bar =
        messenger.showSnackBar(
      SnackBar(
        key: Key('stock.quick.${item.id}'),
        duration: const Duration(seconds: 5),
        // A snackbar with an action stays until dismissed by default; this
        // one must close on its own so the count is sent.
        persist: false,
        content: Text(
          '${copy('countedItem')} ${item.description ?? copy('stockItem')}',
        ),
        action: SnackBarAction(
          key: const Key('stock.quick.undo'),
          label: copy('undo'),
          onPressed: () => undone = true,
        ),
      ),
    );
    await bar.closed;
    if (undone) {
      final bool removed = await recorder.discardHeld(workspace.userId, id);
      if (removed) counted.restore(item.id, before);
      say(removed ? copy('countUndone') : copy('undoTooLate'));
      return;
    }
    String? device;
    try {
      device = await ref.read(inventoryDeviceIdProvider.future);
    } on Object {
      device = null;
    }
    await recorder.send(
      userId: workspace.userId,
      orgId: workspace.tenantId ?? workspace.companyId,
      deviceId: device,
    );
  }

  /// Records a new stock line for approval and returns what to show. Never
  /// throws. `done` is false only when nothing was saved, so the dialog stays
  /// open with the reason.
  Future<_AddOutcome> _recordNew({
    required String size,
    required String description,
    required String site,
    required int quantity,
    required StockCountCopy copy,
  }) async {
    final workspace = ref.read(workspaceContextProvider);
    if (workspace == null) return _AddOutcome(false, copy('addFailed'));
    String? device;
    try {
      device = await ref.read(inventoryDeviceIdProvider.future);
    } on Object {
      device = null;
    }
    try {
      final StockCountRecordResult r =
          await ref.read(stockCountRecorderProvider).recordNew(
                size: size,
                description: description,
                site: site,
                quantity: quantity,
                country: workspace.activeCountry,
                userId: workspace.userId,
                orgId: workspace.tenantId ?? workspace.companyId,
                deviceId: device,
              );
      return _AddOutcome(
        true,
        switch (r) {
          StockCountRecordResult.sent => copy('addRecorded'),
          StockCountRecordResult.savedOnPhone => copy('addSavedOnPhone'),
        },
      );
    } on StockCountRecordFailure catch (f) {
      return _AddOutcome(
        false,
        switch (f.problem) {
          StockCountRecordProblem.noPlace => copy('addNoCountry'),
          StockCountRecordProblem.needsConnectionForSession =>
            copy('countNeedsConnection'),
          StockCountRecordProblem.storage => copy('addFailed'),
        },
      );
    } on StockCountRefused catch (r) {
      // The line is kept on the phone with the reason (Physical inventory
      // lists it under needs attention), so the dialog can close.
      return _AddOutcome(true, '${copy('addRefused')} ${r.message}');
    } on SupabaseFailure catch (f) {
      return _AddOutcome(false, f.error.message);
    } on Object {
      return _AddOutcome(false, copy('addFailed'));
    }
  }

  /// Records the count as physical count evidence and returns the sentence
  /// to show. Never throws: every outcome is a message, and the count is kept
  /// on the phone whenever it could be saved at all.
  Future<_CountOutcome> _record({
    required StockItem item,
    required num count,
    required String? reason,
    required bool? genuine,
    required String? genuineNote,
    required StockCountCopy copy,
    String? brand,
    bool matches = false,
  }) async {
    final workspace = ref.read(workspaceContextProvider);
    if (workspace == null) return _CountOutcome.failed(copy('saveFailed'));
    String? device;
    try {
      device = await ref.read(inventoryDeviceIdProvider.future);
    } on Object {
      device = null;
    }
    try {
      final StockCountRecordResult r =
          await ref.read(stockCountRecorderProvider).record(
                item: item,
                count: count,
                reason: reason,
                userId: workspace.userId,
                // app_current_org() reads profiles.org_id; the server checks
                // photo paths against it.
                orgId: workspace.tenantId ?? workspace.companyId,
                fallbackCountry: workspace.activeCountry,
                deviceId: device,
                genuine: genuine,
                genuineNote: genuineNote,
                brand: brand,
              );
      // Saved (sent, or on the phone): this line has been counted today.
      if (mounted) {
        ref
            .read(stockCountedTodayProvider.notifier)
            .mark(item.id, DateTime.now());
      }
      return _CountOutcome.saved(
        switch (r) {
          StockCountRecordResult.sent =>
            copy(matches ? 'matchesRecorded' : 'countRecorded'),
          StockCountRecordResult.savedOnPhone =>
            copy(matches ? 'matchesSavedOnPhone' : 'countSavedOnPhone'),
        },
      );
    } on StockCountRecordFailure catch (f) {
      return _CountOutcome.failed(
        switch (f.problem) {
          StockCountRecordProblem.noPlace => copy('countNoPlace'),
          StockCountRecordProblem.needsConnectionForSession =>
            copy('countNeedsConnection'),
          StockCountRecordProblem.storage => copy('saveFailed'),
        },
      );
    } on StockCountRefused catch (r) {
      return _CountOutcome.failed('${copy('countRefused')} ${r.message}');
    } on SupabaseFailure catch (f) {
      return _CountOutcome.failed(f.error.message);
    } on Object {
      return _CountOutcome.failed(copy('saveFailed'));
    }
  }
}

/// Creates [count] text controllers for a dialog and disposes them with the
/// dialog's own element, after its route has finished animating out.
class _OwnedControllers extends StatefulWidget {
  const _OwnedControllers({required this.count, required this.builder});
  final int count;
  final Widget Function(BuildContext, List<TextEditingController>) builder;

  @override
  State<_OwnedControllers> createState() => _OwnedControllersState();
}

class _OwnedControllersState extends State<_OwnedControllers> {
  late final List<TextEditingController> _controllers =
      List<TextEditingController>.generate(
    widget.count,
    (_) => TextEditingController(),
  );

  @override
  void dispose() {
    for (final TextEditingController c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _controllers);
}

final class _CountOutcome {
  const _CountOutcome.saved(this.message) : saved = true;
  const _CountOutcome.failed(this.message) : saved = false;
  final String message;
  final bool saved;
}

/// What the count dialog hands back on Save.
final class _CountInput {
  const _CountInput({
    required this.count,
    required this.reason,
    required this.genuine,
    required this.genuineNote,
    required this.brand,
  });
  final num count;
  final String reason;
  final bool? genuine;
  final String? genuineNote;

  /// The brand typed or picked (may equal the current one).
  final String? brand;
}

final class _AddOutcome {
  const _AddOutcome(this.done, this.message);
  final bool done;
  final String message;
}

/// One count in the summary strip.
@immutable
class _Segment {
  const _Segment({
    required this.key,
    required this.value,
    required this.label,
    required this.filter,
    this.tone,
  });
  final String key;
  final int value;
  final String label;
  final StockCountFilter filter;

  /// Colours the number when it needs attention (`null` = normal ink).
  final TpStatus? tone;
}

/// The list's summary as one short strip: three counts, each a number and
/// a one-line label, divided by hairlines. A tap filters the list.
class _SummaryStrip extends StatelessWidget {
  const _SummaryStrip({
    required this.segments,
    required this.selected,
    required this.onSelect,
  });
  final List<_Segment> segments;
  final StockCountFilter selected;
  final ValueChanged<StockCountFilter> onSelect;

  @override
  Widget build(BuildContext context) {
    final TpPalette palette = TpPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    return TpCard(
      key: const Key('stock.summary'),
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
                  selected: selected == segments[i].filter,
                  label: '${segments[i].value} ${segments[i].label}',
                  excludeSemantics: true,
                  // The strip is the list's only filter (the chips that
                  // repeated it were removed, owner 2026-11-29), so the
                  // chosen count is tinted and underlined.
                  child: InkWell(
                    key: Key('stock.summary.${segments[i].key}'),
                    onTap: () => onSelect(segments[i].filter),
                    child: DecoratedBox(
                      key: selected == segments[i].filter
                          ? Key('stock.summary.${segments[i].key}.selected')
                          : null,
                      decoration: selected == segments[i].filter
                          ? BoxDecoration(
                              color: palette.primary.withValues(alpha: 0.10),
                              border: Border(
                                bottom: BorderSide(
                                  color: palette.primary,
                                  width: 2,
                                ),
                              ),
                            )
                          : const BoxDecoration(),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: TpSpace.xs,
                          vertical: TpSpace.md,
                        ),
                        // Scales down rather than wrapping or clipping when a
                        // label is long or the text is very large.
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text.rich(
                            TextSpan(
                              children: <InlineSpan>[
                                TextSpan(
                                  text: '${segments[i].value}',
                                  style: text.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: segments[i].tone == null
                                        ? palette.text
                                        : palette
                                            .forStatus(segments[i].tone!)
                                            .base,
                                    fontFeatures: const <FontFeature>[
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                                TextSpan(
                                  text: ' ${segments[i].label}',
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

/// One stock line in the list, four short lines so the part is clear at a
/// glance: the name (at most two lines), part number and brand (else SKU /
/// ERP code), bin and site, then the genuine status beside the count status
/// (a dot and its word). A 60dp thumbnail on the left (tap = full screen
/// photo) and the quantity with its unit on the right. About 88-104dp tall at normal text; at large
/// text it grows and the part number and bin lines wrap instead of clipping.
/// Long-press records "Matches" (see _StockCountScreenState._quickMatches).
class _StockRow extends ConsumerWidget {
  const _StockRow({
    required this.item,
    super.key,
    required this.copy,
    required this.countedToday,
    required this.facesKey,
    required this.localGenuine,
    required this.localBrand,
    required this.onOpen,
    required this.onQuickMatches,
  });
  final StockItem item;
  final StockCountCopy copy;
  final bool countedToday;
  final String facesKey;

  /// A genuine mark stated on this phone this session (wins over the read).
  final bool? localGenuine;

  /// A brand stated on this phone this session (wins over the read).
  final String? localBrand;
  final VoidCallback onOpen;
  final ValueChanged<StockGenuine> onQuickMatches;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TpPalette palette = TpPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final String status = stockStatus(
      item.quantity,
      item.minimum,
      item.critical,
    );
    final StockItemFace? face = stockItemFace(ref, item, facesKey: facesKey);
    final StockGenuine genuine = localGenuine != null
        ? stockGenuineFor(mark: localGenuine)
        : (face?.genuineFor(item.id) ?? StockGenuine.unchecked);
    // Line 2: the part number (else the SKU / ERP code) and the brand. Every
    // line names its brand, or says it has none (never a guess).
    final String? number = face?.partNumber ?? item.itemCode;
    final String? brand = stockBrandFor(
      stockId: item.id,
      face: face,
      lineBrand: item.brand,
      local: localBrand,
    );
    final String line2 = <String>[
      if ((number ?? '').isNotEmpty) tpCodeText(context, number!),
      brand ?? copy('brandNotSet'),
    ].join(' · ');
    // Line 3: where it is.
    final String line3 = <String>[
      if ((item.locationCode ?? '').isNotEmpty)
        '${copy('bin')} ${item.locationCode}',
      if ((item.site ?? '').isNotEmpty) item.site!,
    ].join(' · ');
    final (TpStatus chipStatus, String chipLabel) = switch (genuine) {
      StockGenuine.genuine => (TpStatus.ok, copy('genuine')),
      StockGenuine.notGenuine => (TpStatus.critical, copy('notGenuine')),
      StockGenuine.aftermarket => (TpStatus.warning, copy('aftermarket')),
      StockGenuine.unchecked => (TpStatus.unknown, copy('genuineUnknown')),
    };
    // The dot says what needs attention: stock level first, then whether it
    // was counted today. A fine line counted today has a quiet green dot.
    final (Color dot, bool hollow, String dotLabel) = switch (status) {
      'Critical' => (palette.critical.base, false, copy('Critical')),
      'Low' => (palette.warning.base, false, copy('Low')),
      _ when !countedToday => (palette.textSecondary, true, copy('notToday')),
      _ => (palette.ok.base, false, copy('countedToday')),
    };
    final TextStyle? muted =
        text.bodySmall?.copyWith(color: palette.textSecondary);
    final String name = item.description ?? copy('stockItem');
    // At normal text the part and place lines stay one line each (ellipsis);
    // at large text they wrap, so nothing is clipped.
    final bool large = MediaQuery.textScalerOf(context).scale(14) > 14 * 1.3;
    // The chip is a short label in a narrow column: capped at 1.5x so the
    // whole word fits instead of ending in an ellipsis at very large text.
    final Widget chip = MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.5,
      child: TpStatusChip(
        key: Key('stock.genuineChip.${item.id}'),
        status: chipStatus,
        label: chipLabel,
        isCompact: true,
      ),
    );
    final Widget? whereText = line3.isEmpty
        ? null
        : Text(
            line3,
            key: Key('stock.where.${item.id}'),
            style: muted,
            maxLines: large ? null : 1,
            overflow: large ? null : TextOverflow.ellipsis,
          );
    return Semantics(
      button: true,
      label: <String>[
        name,
        if (line2.isNotEmpty) line2,
        if (line3.isNotEmpty) line3,
        chipLabel,
        '${item.quantity} ${item.uom ?? ''} ${copy('onHand')}'.trim(),
        dotLabel,
      ].join(', '),
      customSemanticsActions: <CustomSemanticsAction, VoidCallback>{
        CustomSemanticsAction(label: copy('markMatches')): () =>
            onQuickMatches(genuine),
      },
      excludeSemantics: true,
      // Each line is its own card with space between (owner, 2026-11-29).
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
          key: Key('stock.item.${item.id}'),
          onTap: onOpen,
          onLongPress: () => onQuickMatches(genuine),
          child: Padding(
            padding: const EdgeInsets.all(TpSpace.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                StockItemThumb(item: item, facesKey: facesKey, size: 60),
                const SizedBox(width: TpSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        name,
                        key: Key('stock.name.${item.id}'),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                      ),
                      if (line2.isNotEmpty) ...<Widget>[
                        const SizedBox(height: TpSpace.xs),
                        Text(
                          line2,
                          key: Key('stock.part.${item.id}'),
                          style: muted,
                          maxLines: large ? null : 1,
                          overflow: large ? null : TextOverflow.ellipsis,
                        ),
                      ],
                      if (whereText != null) ...<Widget>[
                        const SizedBox(height: TpSpace.xs),
                        whereText,
                      ],
                      const SizedBox(height: TpSpace.sm),
                      // Last line: genuine and count status side by side, the
                      // status moving under the chip when they do not fit.
                      Wrap(
                        spacing: TpSpace.sm,
                        runSpacing: TpSpace.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          chip,
                          // Nothing to say for a fine line not yet counted:
                          // "Not counted" is said once, in the summary strip.
                          if (!hollow)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Container(
                                  key: Key('stock.dot.${item.id}'),
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: hollow ? null : dot,
                                    border: hollow
                                        ? Border.all(color: dot, width: 2)
                                        : null,
                                  ),
                                ),
                                // "Not counted" is said once, in the summary
                                // strip; a line shows only the quiet ring here.
                                const SizedBox(width: TpSpace.xs),
                                Flexible(
                                  child: Text(
                                    dotLabel,
                                    key: Key('stock.statusText.${item.id}'),
                                    style: muted,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: TpSpace.sm),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Text.rich(
                      TextSpan(
                        children: <InlineSpan>[
                          TextSpan(
                            text: '${item.quantity}',
                            style: text.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              fontFeatures: const <FontFeature>[
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          if ((item.uom ?? '').isNotEmpty)
                            TextSpan(text: ' ${item.uom}', style: muted),
                        ],
                      ),
                      key: Key('stock.qty.${item.id}'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The count actions for one line, shown at the top of its item card:
/// on hand and status, Matches / Doesn't match with the genuine mark (or
/// +/- and Count for an approver), and issue / return to a job card. Holds
/// its own busy and genuine state because it lives on the pushed card route;
/// the work itself is done by Stock Count (the same recorder and dialogs).
class _CountPanel extends ConsumerStatefulWidget {
  const _CountPanel({
    required this.item,
    required this.canAdjust,
    required this.facesKey,
    required this.initialGenuine,
    required this.onGenuine,
    required this.initialBrand,
    required this.onBrand,
    required this.onMatches,
    required this.onCount,
    required this.onAdjust,
    required this.onMove,
  });
  final StockItem item;
  final bool canAdjust;
  final String facesKey;
  final bool? initialGenuine;
  final ValueChanged<bool?> onGenuine;

  /// The brand stated on this phone for the line (null: not stated).
  final String? initialBrand;
  final ValueChanged<String?> onBrand;
  final Future<void> Function() onMatches;
  final Future<void> Function() onCount;
  final Future<void> Function(int delta) onAdjust;
  final Future<void> Function(JobCardMove move) onMove;

  @override
  ConsumerState<_CountPanel> createState() => _CountPanelState();
}

class _CountPanelState extends ConsumerState<_CountPanel> {
  late bool? _genuine = widget.initialGenuine;
  late String? _brand = widget.initialBrand;
  bool _busy = false;
  bool _matching = false;

  /// Picks the brand on the shelf; it is sent with the next count of this
  /// line (Matches or Doesn't match), never on its own.
  Future<void> _pickBrand(StockCountCopy copy, String? current) async {
    final String? picked = await showDialog<String>(
      context: context,
      builder: (BuildContext context) => _BrandDialog(
        copy: copy,
        initial: _brand ?? current,
        current: current,
      ),
    );
    if (picked == null || !mounted) return;
    final String? value = stockBrandChange(picked, current);
    setState(() => _brand = value);
    widget.onBrand(value);
  }

  Future<void> _run(
    Future<void> Function() action, {
    bool matching = false,
  }) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _matching = matching;
    });
    try {
      await action();
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _matching = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final StockCountCopy copy = StockCountCopy.of(context);
    final InventoryCopy inventoryCopy = InventoryCopy.of(context);
    final StockItem item = widget.item;
    final bool counted = stockLineCountedToday(
      item,
      DateTime.now(),
      ref.watch(stockCountedTodayProvider),
    );
    final String status = stockStatus(
      item.quantity,
      item.minimum,
      item.critical,
    );
    final TpStatus tpStatus = switch (status) {
      'Critical' => TpStatus.critical,
      'Low' => TpStatus.warning,
      _ => TpStatus.ok,
    };
    final TextTheme text = Theme.of(context).textTheme;
    // The list's shared faces read (same key, so no extra read).
    final StockItemFace? face = widget.facesKey.isEmpty || item.itemId == null
        ? null
        : ref
            .watch(stockItemFacesProvider(widget.facesKey))
            .asData
            ?.value[item.itemId];
    final String? current =
        stockCurrentBrand(face: face, lineBrand: item.brand);
    final String? shown = _brand ?? current;
    final TpPalette palette = TpPalette.of(context);
    return TpCard(
      key: Key('stock.panel.${item.id}'),
      padding: const EdgeInsets.all(TpSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            item.description ?? copy('stockItem'),
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          Wrap(
            spacing: TpSpace.sm,
            runSpacing: TpSpace.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              if (widget.canAdjust) ...<Widget>[
                IconButton(
                  key: Key('stock.decrease.${item.id}'),
                  tooltip: copy('decrease'),
                  onPressed: _busy || item.quantity <= 0
                      ? null
                      : () => _run(() => widget.onAdjust(-1)),
                  icon: const Icon(Icons.remove_circle_outline_rounded),
                ),
              ],
              Text(
                '${item.quantity}',
                style:
                    text.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              if (widget.canAdjust)
                IconButton(
                  key: Key('stock.increase.${item.id}'),
                  tooltip: copy('increase'),
                  onPressed:
                      _busy ? null : () => _run(() => widget.onAdjust(1)),
                  icon: const Icon(Icons.add_circle_outline_rounded),
                ),
              Text(copy('onHand')),
              // A status shows only when it needs action (Low / Critical);
              // "OK" is the normal state and says nothing (owner rule).
              if (status != 'OK')
                TpStatusChip(status: tpStatus, label: copy(status)),
              if (counted)
                TpStatusChip(
                  key: Key('stock.countedToday.${item.id}'),
                  status: TpStatus.info,
                  label: copy('countedToday'),
                ),
            ],
          ),
          // The brand seen on the shelf, with a way to correct it. The
          // button moves under the brand when both do not fit (large text,
          // long Arabic / Urdu labels), never overflowing.
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints box) => Wrap(
              spacing: TpSpace.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: box.maxWidth),
                  child: Text.rich(
                    TextSpan(
                      children: <InlineSpan>[
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Padding(
                            padding: const EdgeInsetsDirectional.only(
                              end: TpSpace.xs,
                            ),
                            child: Icon(
                              Icons.sell_outlined,
                              size: 18,
                              color: palette.textSecondary,
                            ),
                          ),
                        ),
                        TextSpan(
                          text: '${copy('brandLabel')}: ',
                          style: text.bodyMedium
                              ?.copyWith(color: palette.textSecondary),
                        ),
                        TextSpan(
                          // Isolated, so a Latin brand in Arabic / Urdu text
                          // keeps the label and colon in reading order.
                          text: shown == null
                              ? copy('brandNotSet')
                              : '\u2068$shown\u2069',
                          style: text.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    key: Key('stock.panel.brand.${item.id}'),
                  ),
                ),
                TextButton(
                  key: Key('stock.panel.changeBrand.${item.id}'),
                  onPressed: _busy ? null : () => _pickBrand(copy, current),
                  child: Text(copy('brandChange')),
                ),
              ],
            ),
          ),
          if (_brand != null) ...<Widget>[
            Text(
              copy('brandNote'),
              key: Key('stock.panel.brandNote.${item.id}'),
              style: text.bodySmall?.copyWith(color: palette.textSecondary),
            ),
            const SizedBox(height: TpSpace.xs),
          ],
          const SizedBox(height: TpSpace.sm),
          if (widget.canAdjust)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: OutlinedButton.icon(
                key: Key('stock.count.${item.id}'),
                onPressed: _busy ? null : () => _run(widget.onCount),
                icon: const Icon(Icons.edit_note_rounded),
                label: Text(copy('count')),
              ),
            )
          else ...<Widget>[
            _GenuineChoice(
              keyPrefix: 'stock.genuine.${item.id}',
              copy: copy,
              value: _genuine,
              onChanged: _busy
                  ? null
                  : (bool? v) {
                      setState(() => _genuine = v);
                      widget.onGenuine(v);
                    },
            ),
            const SizedBox(height: TpSpace.sm),
            // Two equal buttons across the card's width, so they line up
            // with the card's padding instead of floating to one side, and
            // keep the same height when one label wraps.
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Expanded(
                    child: FilledButton.tonalIcon(
                      key: Key('stock.matches.${item.id}'),
                      onPressed: _busy
                          ? null
                          : () => _run(widget.onMatches, matching: true),
                      icon: _matching
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child:
                                  CircularProgressIndicator(strokeWidth: 2.2),
                            )
                          : const Icon(Icons.check_circle_outline_rounded),
                      label: Text(
                        copy('matches'),
                        maxLines: 2,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  const SizedBox(width: TpSpace.sm),
                  Expanded(
                    child: OutlinedButton.icon(
                      key: Key('stock.notMatch.${item.id}'),
                      onPressed: _busy ? null : () => _run(widget.onCount),
                      icon: const Icon(Icons.edit_note_rounded),
                      label: Text(
                        copy('notMatch'),
                        maxLines: 2,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const Divider(height: TpSpace.lg),
          Wrap(
            spacing: TpSpace.sm,
            children: <Widget>[
              TextButton.icon(
                key: Key('stock.issue.${item.id}'),
                onPressed: _busy
                    ? null
                    : () => unawaited(widget.onMove(JobCardMove.issue)),
                icon: const Icon(Icons.outbox_outlined),
                label: Text(inventoryCopy('jc_issueTitle')),
              ),
              TextButton.icon(
                key: Key('stock.return.${item.id}'),
                onPressed: _busy
                    ? null
                    : () => unawaited(widget.onMove(JobCardMove.issueReturn)),
                icon: const Icon(Icons.move_to_inbox_outlined),
                label: Text(inventoryCopy('jc_returnTitle')),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Genuine / Not genuine, both optional: tapping the chosen one again clears
/// it (not stated).
/// One of the three genuine answers: equal width, 48dp tall.
Widget _answer(
  BuildContext context, {
  required Key key,
  required String label,
  required bool selected,
  required VoidCallback? onTap,
}) {
  final TpPalette palette = TpPalette.of(context);
  final BorderRadius radius = BorderRadius.circular(TpRadius.sm);
  return Expanded(
    child: Semantics(
      button: true,
      selected: selected,
      child: Material(
        key: key,
        color: selected
            ? palette.primary.withValues(alpha: 0.12)
            : palette.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected ? palette.primary : palette.borderStrong,
            width: selected ? 1.5 : TpBorderWidth.hairline,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: TpSpace.xs),
              child: Center(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: selected ? palette.text : palette.textSecondary,
                        fontWeight:
                            selected ? FontWeight.w800 : FontWeight.w600,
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

class _GenuineChoice extends StatelessWidget {
  const _GenuineChoice({
    required this.keyPrefix,
    required this.copy,
    required this.value,
    required this.onChanged,
  });
  final String keyPrefix;
  final StockCountCopy copy;
  final bool? value;
  final ValueChanged<bool?>? onChanged;

  // The question on its own line and the three answers under it, so the
  // answers stay together instead of one wrapping beside the question.
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            copy('genuineQuestion'),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: TpSpace.xs),
          // One row of three equal answers, so "Not sure" never drops to
          // its own line on a phone. Labels scale down rather than clip.
          Row(
            children: <Widget>[
              _answer(
                context,
                key: Key('$keyPrefix.yes'),
                label: copy('genuine'),
                selected: value == true,
                onTap: onChanged == null
                    ? null
                    : () => onChanged!(value == true ? null : true),
              ),
              const SizedBox(width: TpSpace.xs),
              _answer(
                context,
                key: Key('$keyPrefix.no'),
                label: copy('notGenuine'),
                selected: value == false,
                onTap: onChanged == null
                    ? null
                    : () => onChanged!(value == false ? null : false),
              ),
              const SizedBox(width: TpSpace.xs),
              // Not stated: never shown as genuine.
              _answer(
                context,
                key: Key('$keyPrefix.unknown'),
                label: copy('notSure'),
                selected: value == null,
                onTap: onChanged == null ? null : () => onChanged!(null),
              ),
            ],
          ),
        ],
      );
}

/// Picks the brand seen on the shelf (the shared searchable picker). Pops
/// the typed / picked name (blank or the system's brand = no change); null
/// when cancelled.
class _BrandDialog extends StatefulWidget {
  const _BrandDialog({
    required this.copy,
    required this.initial,
    required this.current,
  });
  final StockCountCopy copy;
  final String? initial;

  /// The system's brand for the line (no change when picked again).
  final String? current;

  @override
  State<_BrandDialog> createState() => _BrandDialogState();
}

class _BrandDialogState extends State<_BrandDialog> {
  late final TextEditingController _brand =
      TextEditingController(text: widget.initial ?? '');

  @override
  void dispose() {
    _brand.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final StockCountCopy copy = widget.copy;
    return AlertDialog(
      title: Text(copy('brandDialogTitle')),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            StoreBrandField(
              controller: _brand,
              keyPrefix: 'stock.brandDialog',
              alsoKnown: <String>[
                if (widget.current != null) widget.current!,
              ],
              labels: _brandLabels(copy),
            ),
            _BrandChangeNote(
              controller: _brand,
              current: widget.current,
              copy: copy,
              noteKey: const Key('stock.brandDialog.brandNote'),
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(copy('cancel')),
        ),
        FilledButton(
          key: const Key('stock.brandDialog.use'),
          onPressed: () => Navigator.of(context).pop(_brand.text.trim()),
          child: Text(copy('useBrand')),
        ),
      ],
    );
  }
}

/// "Sent for approval" under a brand field, only while the brand differs
/// from the system's (no note for nothing).
class _BrandChangeNote extends StatelessWidget {
  const _BrandChangeNote({
    required this.controller,
    required this.current,
    required this.copy,
    required this.noteKey,
  });
  final TextEditingController controller;
  final String? current;
  final StockCountCopy copy;
  final Key noteKey;

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (BuildContext context, TextEditingValue v, _) =>
            stockBrandChange(v.text, current) == null
                ? const SizedBox.shrink()
                : Text(
                    copy('brandNote'),
                    key: noteKey,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: TpPalette.of(context).textSecondary,
                        ),
                  ),
      );
}

StoreBrandFieldLabels _brandLabels(StockCountCopy copy) =>
    StoreBrandFieldLabels(
      label: copy('brandLabel'),
      hint: copy('brandHint'),
      newBrand: copy('brandNew'),
      failed: copy('brandsFailed'),
    );

/// The count dialog. It OWNS its controllers and disposes them in its own
/// [State.dispose], which runs only after the route has finished animating
/// out.
///
/// Root cause of the "Save count" crash (framework.dart
/// `_dependents.isEmpty`): the controllers used to be created by the screen,
/// and disposed on the line after `await showDialog(...)`. That future
/// completes as soon as `Navigator.pop` is called, while the dialog's
/// TextFields are still mounted for the exit transition, so the next frame
/// rebuilt EditableText against a disposed controller and the element tree
/// was torn down mid-failure.
class _CountDialog extends StatefulWidget {
  const _CountDialog({
    required this.item,
    required this.copy,
    required this.initialGenuine,
    required this.initialBrand,
    required this.currentBrand,
    required this.onSave,
  });
  final StockItem item;
  final StockCountCopy copy;
  final bool? initialGenuine;

  /// The system's brand for the line (what a change is compared with).
  final String? currentBrand;

  /// Prefilled: a brand stated this session, else the system's brand.
  final String? initialBrand;

  /// Records the count and returns the sentence to show. Never throws.
  final Future<String> Function(_CountInput input) onSave;

  @override
  State<_CountDialog> createState() => _CountDialogState();
}

class _CountDialogState extends State<_CountDialog> {
  // Empty on purpose: the counter types what is on the shelf, not what the
  // system says.
  final TextEditingController _quantity = TextEditingController();
  final TextEditingController _reason = TextEditingController();
  final TextEditingController _note = TextEditingController();
  late final TextEditingController _brand =
      TextEditingController(text: widget.initialBrand ?? '');
  late bool? _genuine = widget.initialGenuine;
  bool _saving = false;
  String? _problem;

  @override
  void dispose() {
    _quantity.dispose();
    _reason.dispose();
    _note.dispose();
    _brand.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    // In-flight guard: a second tap before the rebuild must not record twice.
    if (_saving) return;
    final num? value = num.tryParse(_quantity.text.trim());
    if (value == null || value < 0) {
      setState(() => _problem = widget.copy('invalid'));
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _saving = true;
      _problem = null;
    });
    final String message = await widget.onSave(
      _CountInput(
        count: value,
        reason: _reason.text,
        genuine: _genuine,
        genuineNote: _note.text,
        brand: _brand.text,
      ),
    );
    if (!mounted) return;
    Navigator.of(context).pop(message);
  }

  @override
  Widget build(BuildContext context) {
    final StockCountCopy copy = widget.copy;
    return PopScope(
      // While the count is being sent the dialog cannot be dismissed.
      canPop: !_saving,
      child: AlertDialog(
        title: Text(copy('count')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(widget.item.description ?? copy('stockItem')),
              const SizedBox(height: TpSpace.sm),
              Text(
                copy('countNote'),
                key: const Key('stock.countNote'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: TpSpace.md),
              TpNumberField(
                key: const Key('stock.quantity'),
                controller: _quantity,
                padLabel: copy('physicalCount'),
                padUnit: widget.item.uom,
                autofocus: true,
                enabled: !_saving,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: false),
                decoration: tpFieldDecoration(
                  context,
                  labelText: copy('physicalCount'),
                  errorText: _problem,
                ),
              ),
              TextField(
                key: const Key('stock.reason'),
                controller: _reason,
                enabled: !_saving,
                decoration: tpFieldDecoration(
                  context,
                  labelText: copy('reason'),
                ),
              ),
              const SizedBox(height: TpSpace.md),
              _GenuineChoice(
                keyPrefix: 'stock.dialog.genuine',
                copy: copy,
                value: _genuine,
                onChanged:
                    _saving ? null : (bool? v) => setState(() => _genuine = v),
              ),
              if (_genuine != null)
                TextField(
                  key: const Key('stock.genuineNote'),
                  controller: _note,
                  enabled: !_saving,
                  decoration: tpFieldDecoration(
                    context,
                    labelText: copy('genuineNote'),
                  ),
                ),
              const SizedBox(height: TpSpace.md),
              // Optional: the brand on the shelf. A different one goes with
              // the count for approval.
              StoreBrandField(
                controller: _brand,
                keyPrefix: 'stock.dialog',
                alsoKnown: <String>[
                  if (widget.currentBrand != null) widget.currentBrand!,
                ],
                enabled: !_saving,
                maxChips: 8,
                labels: _brandLabels(copy),
              ),
              _BrandChangeNote(
                controller: _brand,
                current: widget.currentBrand,
                copy: copy,
                noteKey: const Key('stock.dialog.brandNote'),
              ),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: _saving ? null : () => Navigator.of(context).pop(),
            child: Text(copy('cancel')),
          ),
          FilledButton(
            key: const Key('stock.save'),
            onPressed: _saving ? null : () => unawaited(_save()),
            child: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  )
                : Text(copy('save')),
          ),
        ],
      ),
    );
  }
}

/// Why the list on screen is the last loaded one.
enum _ListBanner { offline, refreshFailed, refreshing }

class _ListBannerView extends StatelessWidget {
  const _ListBannerView({required this.banner, required this.copy});
  final _ListBanner banner;
  final StockCountCopy copy;

  @override
  Widget build(BuildContext context) {
    final TpPalette palette = TpPalette.of(context);
    final (IconData icon, String text, TpStatusColors tone) = switch (banner) {
      _ListBanner.offline => (
          Icons.cloud_off_rounded,
          copy('offlineShowingLast'),
          palette.warning,
        ),
      _ListBanner.refreshFailed => (
          Icons.error_outline_rounded,
          copy('refreshFailedShowingLast'),
          palette.warning,
        ),
      _ListBanner.refreshing => (
          Icons.sync_rounded,
          copy('refreshing'),
          palette.info,
        ),
    };
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        key: Key('stock.banner.${banner.name}'),
        decoration: BoxDecoration(
          color: tone.soft,
          borderRadius: BorderRadius.circular(TpRadius.md),
        ),
        child: Padding(
          padding: const EdgeInsets.all(TpSpace.sm),
          child: Row(
            children: <Widget>[
              Icon(icon, size: 20, color: tone.onSoft),
              const SizedBox(width: TpSpace.sm),
              Expanded(
                child: Text(text, style: TextStyle(color: tone.onSoft)),
              ),
              if (banner == _ListBanner.refreshing)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
