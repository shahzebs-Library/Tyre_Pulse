/// The Store item card: what a Store Keeper needs about ONE item on the
/// shelf, and the place to add what is missing.
///
/// Shows the item's photos, where it sits (every bin and the quantity there,
/// with totals), its company SKU, brand and category, its part numbers per
/// brand, its barcodes and other numbers, and its recent movements. Lets the
/// person add a photo, a part number (with a brand picked from the company's
/// shared list or a new one), a barcode, correct the brand, propose an item
/// that is not in the company catalogue yet, and move it to another bin.
///
/// Every addition goes through the same governed proposal RPCs as the web
/// (see `store_item_repository.dart`): a part number, barcode or brand is
/// shared with the whole company and approved by a second person, so the
/// card says "Pending approval" rather than pretending it is final. Actions
/// the person may not do are hidden; the server stays the boundary.
///
/// Pushed with Navigator from the Stock Count list, behind the same `stock`
/// module gate; it adds no route and no role.
library;

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:tyre_pulse/app/localization/tp_localizations.dart';
import 'package:tyre_pulse/app/theme/tp_colors.dart';
import 'package:tyre_pulse/app/theme/tp_spacing.dart';
import 'package:tyre_pulse/core/design_system/design_system.dart';
import 'package:tyre_pulse/core/errors/app_error.dart';
import 'package:tyre_pulse/core/network/supabase_error_mapper.dart';
import 'package:tyre_pulse/core/storage/storage_providers.dart';
import 'package:tyre_pulse/core/workspace/workspace_providers.dart';
import 'package:tyre_pulse/features/inventory/domain/material_use.dart';
import 'package:tyre_pulse/features/inventory/inventory_providers.dart';
import 'package:tyre_pulse/features/inventory/presentation/entry_correction_sheet.dart';
import 'package:tyre_pulse/features/inventory/presentation/inventory_copy.dart';
import 'package:tyre_pulse/features/inventory/presentation/stock_correction_review_screen.dart';
import 'package:tyre_pulse/features/inventory/presentation/transfers_screen.dart';
import 'package:tyre_pulse/features/scanning/presentation/asset_camera_scanner_dialog.dart';
import 'package:tyre_pulse/features/stock_count/data/store_item_repository.dart';
import 'package:tyre_pulse/features/stock_count/domain/stock_incoming.dart';
import 'package:tyre_pulse/features/stock_count/domain/stock_item.dart';
import 'package:tyre_pulse/features/stock_count/domain/stock_movement.dart';
import 'package:tyre_pulse/features/stock_count/domain/store_item_card.dart';
import 'package:tyre_pulse/features/stock_count/presentation/stock_count_copy.dart';
import 'package:tyre_pulse/features/stock_count/presentation/stock_item_detail_screen.dart'
    show StockItemDetailScreen, stockHistoryAppError;
import 'package:tyre_pulse/features/stock_count/presentation/stock_movement_pager.dart';
import 'package:tyre_pulse/features/stock_count/presentation/stock_movement_widgets.dart';
import 'package:tyre_pulse/features/stock_count/presentation/store_brand_field.dart';
import 'package:tyre_pulse/features/stock_count/presentation/store_history_copy.dart';
import 'package:tyre_pulse/features/stock_count/presentation/store_item_copy.dart';
import 'package:tyre_pulse/features/stock_count/stock_count_providers.dart';
import 'package:tyre_pulse/features/stock_count/store_item_providers.dart';

class StoreItemScreen extends ConsumerStatefulWidget {
  const StoreItemScreen({required this.item, this.countPanel, super.key});
  final StockItem item;

  /// The count actions for this line (Matches / Doesn't match, genuine, job
  /// card issue). Stock Count passes them in so its one-line list stays
  /// compact; they show above everything else and do not wait for the card.
  final WidgetBuilder? countPanel;

  static Route<void> route(StockItem item, {WidgetBuilder? countPanel}) =>
      MaterialPageRoute<void>(
        builder: (_) => StoreItemScreen(item: item, countPanel: countPanel),
        settings: const RouteSettings(name: 'stock/storeItem'),
      );

  @override
  ConsumerState<StoreItemScreen> createState() => _StoreItemScreenState();
}

class _StoreItemScreenState extends ConsumerState<StoreItemScreen> {
  late final StockMovementPager _pager = StockMovementPager(
    repository: ref.read(stockHistoryRepositoryProvider),
    pageSize: 10,
  );
  bool _busy = false;

  StockHistoryQuery get _query => StockHistoryQuery(stockId: widget.item.id);

  @override
  void initState() {
    super.initState();
    _pager.addListener(_onPager);
    unawaited(_pager.refresh(_query));
  }

  @override
  void dispose() {
    _pager
      ..removeListener(_onPager)
      ..dispose();
    super.dispose();
  }

  void _onPager() {
    if (mounted) setState(() {});
  }

  Future<void> _reload() async {
    ref.invalidate(storeItemCardProvider(widget.item));
    await Future.wait(<Future<void>>[
      ref
          .read(storeItemCardProvider(widget.item).future)
          .then<void>((_) {}, onError: (Object _) {}),
      _pager.refresh(_query),
    ]);
  }

  void _say(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  /// Runs one write, says what happened, and re-reads the card. Never throws.
  Future<void> _send(
    StoreItemCopy copy,
    Future<void> Function() call, {
    required String doneKey,
    String offlineKey = 'needsConnection',
  }) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await call();
      _say(copy(doneKey));
      ref.invalidate(storeBrandsProvider);
      ref.invalidate(storeItemCardProvider(widget.item));
      // The list's photos and part numbers are kept for the session; a
      // saved change on the card makes them stale.
      ref.invalidate(stockItemFacesProvider);
    } on SupabaseFailure catch (f) {
      _say(
        f.isConnectivity
            ? copy(offlineKey)
            : '${copy('failed')} ${f.error.message}',
      );
    } on Object {
      _say(
        copy(
          offlineKey == 'photoNeedsConnection'
              ? 'photoFailed'
              : 'needsConnection',
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _newId() => ref.read(inventoryIdFactoryProvider)();

  Future<void> _addPhoto(StoreItemCopy copy, StoreItemCard card) async {
    final StoreCatalogueEntry? cat = card.catalogue;
    if (cat == null) return;
    final bool? camera = await showModalBottomSheet<bool>(
      context: context,
      builder: (BuildContext context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ListTile(
              key: const Key('storeItem.photo.camera'),
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(copy('camera')),
              onTap: () => Navigator.pop(context, true),
            ),
            ListTile(
              key: const Key('storeItem.photo.gallery'),
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(copy('gallery')),
              onTap: () => Navigator.pop(context, false),
            ),
          ],
        ),
      ),
    );
    if (camera == null || !mounted) return;
    Uint8List? bytes;
    try {
      bytes = await ref.read(storeItemPhotoPickerProvider)(camera: camera);
    } on Object {
      _say(copy('photoFailed'));
      return;
    }
    if (bytes == null || bytes.isEmpty) return;
    final workspace = ref.read(workspaceContextProvider);
    final String? org = workspace?.tenantId ?? workspace?.companyId;
    if (org == null || org.isEmpty) {
      _say(copy('photoFailed'));
      return;
    }
    final Uint8List data = bytes;
    await _send(
      copy,
      () => ref.read(storeItemRepositoryProvider).addPhoto(
            orgId: org,
            canonicalId: cat.id,
            bytes: data,
            clientUuid: _newId(),
          ),
      doneKey: 'photoAdded',
      offlineKey: 'photoNeedsConnection',
    );
  }

  Future<void> _addPartNumber(StoreItemCopy copy, StoreItemCard card) async {
    final StoreCatalogueEntry? cat = card.catalogue;
    if (cat == null) return;
    final _FormResult? r = await _StoreForm.show(
      context,
      copy: copy,
      title: copy('addPartNumber'),
      fields: const <_Field>[
        _Field.brand,
        _Field.partNumber,
        _Field.manufacturer,
      ],
      initialBrand: card.brand,
    );
    if (r == null || !mounted) return;
    final String key = _newId();
    await _send(
      copy,
      () => ref.read(storeItemRepositoryProvider).addPartNumber(
            canonicalId: cat.id,
            brand: r.brand,
            partNumber: r.value,
            manufacturer: r.manufacturer,
            idempotencyKey: key,
          ),
      doneKey: 'partNumberSent',
    );
  }

  Future<void> _addBarcode(StoreItemCopy copy, StoreItemCard card) async {
    final StoreCatalogueEntry? cat = card.catalogue;
    if (cat == null) return;
    final _FormResult? r = await _StoreForm.show(
      context,
      copy: copy,
      title: copy('addBarcode'),
      fields: const <_Field>[_Field.numberType, _Field.barcode],
    );
    if (r == null || !mounted) return;
    final String key = _newId();
    await _send(
      copy,
      () => ref.read(storeItemRepositoryProvider).addReference(
            canonicalId: cat.id,
            aliasType: r.aliasType,
            value: r.value,
            reason: copy('defaultReason'),
            idempotencyKey: key,
          ),
      doneKey: 'barcodeSent',
    );
  }

  Future<void> _setBrand(StoreItemCopy copy, StoreItemCard card) async {
    final StoreCatalogueEntry? cat = card.catalogue;
    if (cat == null) return;
    final _FormResult? r = await _StoreForm.show(
      context,
      copy: copy,
      title: copy('setBrand'),
      fields: const <_Field>[_Field.brand, _Field.reason],
      initialBrand: card.brand,
    );
    if (r == null || !mounted) return;
    final String key = _newId();
    await _send(
      copy,
      () => ref.read(storeItemRepositoryProvider).correctBrand(
            targetKind: 'canonical',
            targetId: cat.id,
            brand: r.brand,
            reason: r.reason,
            idempotencyKey: key,
          ),
      doneKey: 'brandSent',
    );
  }

  Future<void> _propose(StoreItemCopy copy, StoreItemCard card) async {
    final _FormResult? r = await _StoreForm.show(
      context,
      copy: copy,
      title: copy('proposeTitle'),
      fields: const <_Field>[
        _Field.description,
        _Field.brandOptional,
        _Field.partNumberOptional,
        _Field.barcodeOptional,
      ],
      initialDescription:
          card.name.isEmpty ? widget.item.description : card.name,
      initialBrand: card.brand,
    );
    if (r == null || !mounted) return;
    final String key = _newId();
    await _send(
      copy,
      () => ref.read(storeItemRepositoryProvider).proposeCatalogueEntry(
            item: widget.item,
            description: r.description,
            brand: r.brand.isEmpty ? null : r.brand,
            partNumber: r.value.isEmpty ? null : r.value,
            barcode: r.barcode.isEmpty ? null : r.barcode,
            idempotencyKey: key,
          ),
      doneKey: 'proposeSent',
    );
  }

  @override
  Widget build(BuildContext context) {
    final StoreItemCopy copy = StoreItemCopy.of(context);
    final AsyncValue<StoreItemCard> card =
        ref.watch(storeItemCardProvider(widget.item));
    final StoreItemPermissions perms =
        ref.watch(storeItemPermissionsProvider).asData?.value ??
            const StoreItemPermissions();
    return TpScaffold(
      appBar: TpAppBar(
        title: copy('title'),
        actions: <Widget>[
          // Reorder levels and receiving stock live on the line's detail.
          IconButton(
            key: const Key('storeItem.levels'),
            tooltip: copy('levelsReceive'),
            icon: const Icon(Icons.tune_rounded),
            onPressed: () => unawaited(
              Navigator.of(context)
                  .push(StockItemDetailScreen.route(widget.item))
                  .then((_) => _reload()),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _reload,
        child: switch (card) {
          AsyncData<StoreItemCard>(:final value) =>
            _content(copy, value, perms),
          AsyncError<StoreItemCard>(:final error) => ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(TpSpace.lg),
              children: <Widget>[
                if (widget.countPanel != null) widget.countPanel!(context),
                TpErrorState(
                  key: const Key('storeItem.error'),
                  error: switch (error) {
                    final SupabaseFailure f => f.error,
                    _ => AppError(
                        kind: AppErrorKind.unknown,
                        message: copy('loadFailed'),
                        cause: error,
                        isRetryable: true,
                      ),
                  },
                  onRetry: () =>
                      ref.invalidate(storeItemCardProvider(widget.item)),
                ),
              ],
            ),
          _ when widget.countPanel != null => ListView(
              padding: const EdgeInsets.all(TpSpace.lg),
              children: <Widget>[
                widget.countPanel!(context),
                const SizedBox(
                  height: 160,
                  child: TpLoadingState(key: Key('storeItem.loading')),
                ),
              ],
            ),
          _ => const TpLoadingState(key: Key('storeItem.loading')),
        },
      ),
    );
  }

  /// Opens "Correct stock here" for [bin], offering the item's other
  /// locations as "found it here".
  Future<void> _correctHere(StoreItemCard card, StoreItemBin bin) async {
    final bool? saved = await showCorrectStockScreen(
      context: context,
      subject: card.name.isEmpty
          ? (widget.item.description ?? card.itemCode ?? '')
          : card.name,
      locationLabel: binLocationLabel(bin),
      stockId: bin.stockId,
      itemId: bin.itemId ?? card.itemId,
      locationId: bin.locationId,
      currentQty: bin.quantity,
      others: <CorrectionOtherLocation>[
        for (final StoreItemBin o in card.bins)
          if (o.stockId != bin.stockId &&
              (o.locationId ?? '').isNotEmpty &&
              (o.condition ?? 'new') == 'new')
            CorrectionOtherLocation(
              locationId: o.locationId!,
              label: binLocationLabel(o),
              quantity: o.quantity,
            ),
      ],
    );
    if (saved == true && mounted && (card.itemId ?? '').isNotEmpty) {
      ref.invalidate(itemCorrectionsProvider(card.itemId!));
    }
  }

  Widget _content(
    StoreItemCopy copy,
    StoreItemCard card,
    StoreItemPermissions perms,
  ) {
    final TextTheme text = Theme.of(context).textTheme;
    final bool linked = card.linked;
    final bool can = perms.canPropose && !_busy;
    Widget section(String title, {Widget? action}) => Padding(
          padding: const EdgeInsets.only(top: TpSpace.lg, bottom: TpSpace.sm),
          // A Wrap, not a Row: on a narrow phone (or a long Arabic / Urdu
          // label) the action drops under the title instead of overflowing.
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: TpSpace.xs,
            children: <Widget>[
              Text(title, style: text.titleMedium),
              if (action != null) action,
            ],
          ),
        );
    Widget addButton(String key, String label, VoidCallback onPressed) =>
        TextButton.icon(
          key: Key(key),
          onPressed: _busy ? null : onPressed,
          icon: const Icon(Icons.add_rounded),
          label: Text(label),
        );
    return ListView(
      key: const Key('storeItem.content'),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        TpSpace.lg,
        TpSpace.md,
        TpSpace.lg,
        TpSpace.xxxl,
      ),
      children: <Widget>[
        if (widget.countPanel != null) ...<Widget>[
          widget.countPanel!(context),
          const SizedBox(height: TpSpace.md),
        ],
        _Photos(
          photos: card.photos,
          copy: copy,
          onAdd: linked && perms.canPropose
              ? () => unawaited(_addPhoto(copy, card))
              : null,
          busy: _busy,
        ),
        const SizedBox(height: TpSpace.md),
        _Identity(
          card: card,
          copy: copy,
          // The count panel above already names the item (said once).
          showName: widget.countPanel == null,
          onSetBrand:
              linked && can ? () => unawaited(_setBrand(copy, card)) : null,
        ),
        if (!linked) ...<Widget>[
          const SizedBox(height: TpSpace.md),
          TpCard(
            key: const Key('storeItem.notLinked'),
            padding: const EdgeInsets.all(TpSpace.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  copy('notLinked'),
                  style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: TpSpace.xs),
                Text(copy('notLinkedBody')),
                if (perms.canPropose) ...<Widget>[
                  const SizedBox(height: TpSpace.sm),
                  FilledButton.icon(
                    key: const Key('storeItem.propose'),
                    onPressed:
                        can ? () => unawaited(_propose(copy, card)) : null,
                    icon: const Icon(Icons.playlist_add_rounded),
                    label: Text(copy('propose')),
                  ),
                ],
              ],
            ),
          ),
        ],
        section(
          copy('whereItIs'),
          action: perms.canTransfer
              ? TextButton.icon(
                  key: const Key('storeItem.moveBin'),
                  onPressed: () => unawaited(
                    Navigator.of(context).push(TransfersScreen.route()),
                  ),
                  icon: const Icon(Icons.swap_horiz_rounded),
                  label: Text(copy('moveBin')),
                )
              : null,
        ),
        _Bins(
          card: card,
          copy: copy,
          canCorrect: perms.canPropose && (card.itemId ?? '').isNotEmpty,
          onCorrect: (StoreItemBin b) => unawaited(_correctHere(card, b)),
        ),
        if ((card.itemId ?? '').isNotEmpty) ...<Widget>[
          section(
            InventoryCopy.of(context)('corr_itemSection'),
            action: perms.canApproveCorrections
                ? TextButton.icon(
                    key: const Key('storeItem.reviewCorrections'),
                    onPressed: () => unawaited(
                      Navigator.of(context)
                          .push(StockCorrectionReviewScreen.route()),
                    ),
                    icon: const Icon(Icons.fact_check_outlined),
                    label: Text(InventoryCopy.of(context)('corr_reviewOpen')),
                  )
                : null,
          ),
          ItemCorrectionsSection(
            itemId: card.itemId!,
            canApprove: perms.canApproveCorrections,
          ),
        ],
        if ((card.itemId ?? '').isNotEmpty) ...<Widget>[
          section(copy('incoming')),
          _Incoming(itemId: card.itemId!, copy: copy, uom: card.uom),
        ],
        section(
          copy('partNumbers'),
          action: linked && perms.canPropose
              ? addButton(
                  'storeItem.addPartNumber',
                  copy('addPartNumber'),
                  () => unawaited(_addPartNumber(copy, card)),
                )
              : null,
        ),
        if (card.partNumbers.isEmpty)
          Text(copy('noPartNumbers'), key: const Key('storeItem.noParts'))
        else
          for (final StorePartNumber p in card.partNumbers)
            _RefRow(
              key: Key('storeItem.part.${p.id}'),
              title: <String?>[p.brand, p.partNumber]
                  .whereType<String>()
                  .join(' · '),
              subtitle: p.manufacturer,
              verified: p.verified,
              copy: copy,
            ),
        section(
          copy('barcodes'),
          action: linked && perms.canPropose
              ? addButton(
                  'storeItem.addBarcode',
                  copy('addBarcode'),
                  () => unawaited(_addBarcode(copy, card)),
                )
              : null,
        ),
        if (card.barcodes.isEmpty && card.otherNumbers.isEmpty)
          Text(copy('noBarcodes'), key: const Key('storeItem.noBarcodes'))
        else
          for (final StoreItemReference r in <StoreItemReference>[
            ...card.barcodes,
            ...card.otherNumbers,
          ])
            _RefRow(
              title: r.value,
              subtitle: copy(
                switch (r.type) {
                  'barcode' => 'typeBarcode',
                  'oem' => 'typeOem',
                  _ => 'typeAlternative',
                },
              ),
              verified: r.verified,
              copy: copy,
            ),
        if (card.pendingChanges.isNotEmpty) ...<Widget>[
          section(copy('pendingChanges')),
          for (final StorePendingChange c in card.pendingChanges)
            _RefRow(
              title: c.newValue,
              subtitle: c.topic,
              verified: false,
              copy: copy,
            ),
        ],
        section(copy('recent')),
        ..._movements(),
      ],
    );
  }

  List<Widget> _movements() {
    final StoreHistoryCopy copy = StoreHistoryCopy.of(context);
    final List<StockMovement> rows = _pager.rows;
    if (rows.isEmpty && _pager.loading) {
      return const <Widget>[SizedBox(height: 120, child: TpLoadingState())];
    }
    final Object? error = _pager.error;
    if (rows.isEmpty && error != null) {
      if (error is SupabaseFailure && error.isConnectivity) {
        return <Widget>[
          TpEmptyState(
            key: const Key('storeItem.movementsOffline'),
            icon: Icons.cloud_off_rounded,
            title: StockCountCopy.of(context)('movementsOffline'),
            actionLabel: AppLocalizations.of(context).actionRetry,
            onAction: () => unawaited(_pager.refresh(_query)),
          ),
        ];
      }
      return <Widget>[
        TpErrorState(
          error: stockHistoryAppError(error, copy),
          onRetry: () => unawaited(_pager.refresh(_query)),
        ),
      ];
    }
    if (rows.isEmpty) {
      return <Widget>[Text(copy('noMovements'))];
    }
    final List<num?> balances =
        resolveBalances(rows, currentQuantity: widget.item.quantity);
    return <Widget>[
      for (int i = 0; i < rows.length; i++) ...<Widget>[
        StockMovementTile(
          movement: rows[i],
          balance: balances[i],
          copy: copy,
          onRequestCorrection: canRequestMovementCorrection(
            rows[i],
            ref.watch(stockUserIdProvider),
          )
              ? () => unawaited(
                    requestMovementCorrection(context, rows[i], copy),
                  )
              : null,
        ),
        const SizedBox(height: TpSpace.sm),
      ],
    ];
  }
}

class _Photos extends ConsumerWidget {
  const _Photos({
    required this.photos,
    required this.copy,
    required this.onAdd,
    required this.busy,
  });
  final List<String> photos;
  final StoreItemCopy copy;
  final VoidCallback? onAdd;
  final bool busy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TpPalette palette = TpPalette.of(context);
    final Widget add = onAdd == null
        ? const SizedBox.shrink()
        : OutlinedButton.icon(
            key: const Key('storeItem.addPhoto'),
            onPressed: busy ? null : onAdd,
            icon: const Icon(Icons.add_a_photo_outlined),
            label: Text(copy('addPhoto')),
          );
    if (photos.isEmpty) {
      return TpCard(
        key: const Key('storeItem.noPhoto'),
        padding: const EdgeInsets.all(TpSpace.md),
        child: Column(
          children: <Widget>[
            Icon(Icons.image_outlined, size: 48, color: palette.textSecondary),
            const SizedBox(height: TpSpace.xs),
            Text(
              copy('noPhoto'),
              style: TextStyle(color: palette.textSecondary),
            ),
            const SizedBox(height: TpSpace.sm),
            add,
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SizedBox(
          height: 200,
          child: PageView.builder(
            key: const Key('storeItem.photos'),
            // With more than one photo the next one peeks in, so it is clear
            // there is more to swipe to.
            controller: PageController(
              viewportFraction: photos.length > 1 ? 0.86 : 1,
            ),
            padEnds: photos.length <= 1,
            itemCount: photos.length,
            itemBuilder: (BuildContext context, int i) => Padding(
              // Flush with the screen's side padding; a gap only between
              // photos when there is more than one.
              padding: EdgeInsetsDirectional.only(
                end: photos.length > 1 ? TpSpace.sm : 0,
              ),
              child: GestureDetector(
                onTap: () =>
                    unawaited(showStorePhotoViewer(context, photos[i])),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(TpRadius.lg),
                  child: _SignedImage(reference: photos[i]),
                ),
              ),
            ),
          ),
        ),
        if (onAdd != null) ...<Widget>[
          const SizedBox(height: TpSpace.sm),
          Align(alignment: AlignmentDirectional.centerStart, child: add),
        ],
      ],
    );
  }
}

class _SignedImage extends ConsumerWidget {
  const _SignedImage({
    required this.reference,
    this.fit = BoxFit.cover,
    this.cacheWidth,
    super.key,
  });
  final String reference;
  final BoxFit fit;

  /// Pixel width to decode at; null decodes the full image.
  final int? cacheWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TpPalette palette = TpPalette.of(context);
    return ref.watch(privateStorageImageUrlProvider(reference)).when(
          data: (String url) => Image.network(
            url,
            fit: fit,
            // Decoded at the size it is drawn, not the full photo: a list
            // of thumbnails otherwise holds megabytes per line.
            cacheWidth: cacheWidth,
            errorBuilder: (_, __, ___) => _broken(palette),
          ),
          loading: () => ColoredBox(
            color: palette.surfaceSunken,
            child:
                const Center(child: CircularProgressIndicator(strokeWidth: 2)),
          ),
          error: (_, __) => _broken(palette),
        );
  }

  Widget _broken(TpPalette palette) => ColoredBox(
        color: palette.surfaceSunken,
        child: Center(
          child:
              Icon(Icons.broken_image_outlined, color: palette.textSecondary),
        ),
      );
}

class _Identity extends StatelessWidget {
  const _Identity({
    required this.card,
    required this.copy,
    required this.onSetBrand,
    this.showName = true,
  });
  final bool showName;
  final StoreItemCard card;
  final StoreItemCopy copy;
  final VoidCallback? onSetBrand;

  @override
  Widget build(BuildContext context) {
    final TpPalette palette = TpPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    Widget fact(
      String key,
      String label,
      String? value, {
      double width = 140,
    }) =>
        SizedBox(
          width: width,
          child: Column(
            key: Key('storeItem.fact.$key'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: text.bodySmall?.copyWith(color: palette.textSecondary),
              ),
              Text(value ?? '-', style: text.titleSmall),
            ],
          ),
        );
    final StoreCatalogueEntry? cat = card.catalogue;
    // Long catalogue texts take the whole width, and show only when stated.
    final MaterialUse use = cat?.use ?? MaterialUse.none;
    return TpCard(
      padding: const EdgeInsets.all(TpSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (showName)
            Text(
              card.name.isEmpty ? copy('title') : card.name,
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
          if (cat != null && cat.pending) ...<Widget>[
            if (showName) const SizedBox(height: TpSpace.xs),
            TpStatusChip(
              status: TpStatus.warning,
              label: copy('pendingApproval'),
              isCompact: true,
            ),
          ],
          if (showName || (cat != null && cat.pending))
            const SizedBox(height: TpSpace.sm),
          Wrap(
            spacing: TpSpace.md,
            runSpacing: TpSpace.sm,
            children: <Widget>[
              fact('sku', copy('companySku'), cat?.companySku),
              fact('code', copy('itemCode'), card.itemCode),
              fact('brand', copy('brand'), card.brand ?? copy('noBrand')),
              fact('category', copy('category'), card.category),
              if (card.uom != null) fact('uom', copy('unit'), card.uom),
            ],
          ),
          for (final (String key, String? value) in <(String, String?)>[
            ('fitsVehicle', use.fitsVehicleDisplay),
            ('neededAt', use.neededAtDisplay),
          ])
            if (value != null) ...<Widget>[
              const SizedBox(height: TpSpace.sm),
              fact(key, copy(key), value, width: double.infinity),
            ],
          if (onSetBrand != null)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                key: const Key('storeItem.setBrand'),
                onPressed: onSetBrand,
                icon: const Icon(Icons.edit_outlined),
                label: Text(copy('setBrand')),
              ),
            ),
        ],
      ),
    );
  }
}

/// "Site / store / bin" for one stock line. Pure.
String binLocationLabel(StoreItemBin b) => <String>[
      if ((b.site ?? '').isNotEmpty) b.site!,
      if (b.pathLabel.isNotEmpty) b.pathLabel,
    ].join(' / ');

/// Every location that holds the item (site, store, bin), the quantity,
/// condition and when it was last counted / moved, with the total; a store
/// role can open "Correct stock here" on each row.
class _Bins extends StatelessWidget {
  const _Bins({
    required this.card,
    required this.copy,
    this.canCorrect = false,
    this.onCorrect,
  });
  final StoreItemCard card;
  final StoreItemCopy copy;
  final bool canCorrect;
  final void Function(StoreItemBin bin)? onCorrect;

  @override
  Widget build(BuildContext context) {
    final TpPalette palette = TpPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final InventoryCopy inv = InventoryCopy.of(context);
    final String locale = Localizations.localeOf(context).toLanguageTag();
    String day(DateTime d) => DateFormat.yMMMd(locale).format(d.toLocal());
    // One card per bin with a small gap between them, then the totals as
    // one quiet line (owner rule: every list item its own card).
    return Column(
      key: const Key('storeItem.bins'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final StoreItemBin b in card.bins)
          TpCard(
            key: Key('storeItem.bin.${b.stockId}'),
            margin: const EdgeInsets.only(bottom: TpSpace.sm),
            padding: const EdgeInsets.all(TpSpace.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(
                      Icons.shelves,
                      size: 20,
                      color: palette.textSecondary,
                    ),
                    const SizedBox(width: TpSpace.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            b.locationCode ?? copy('noBin'),
                            style: text.titleSmall,
                          ),
                          const SizedBox(height: TpSpace.xs),
                          Text(
                            <String?>[
                              b.site,
                              if ((b.storeName ?? '').isNotEmpty &&
                                  b.storeName != b.locationCode)
                                b.storeName,
                              if (b.path.length > 1) b.pathLabel,
                              if ((b.condition ?? '').isNotEmpty)
                                inv.label('pi_cond_', b.condition!),
                            ].whereType<String>().join(' · '),
                            style: text.bodySmall
                                ?.copyWith(color: palette.textSecondary),
                          ),
                          if (b.lastCounted != null || b.lastMoved != null)
                            Text(
                              <String>[
                                if (b.lastCounted != null)
                                  inv('corr_lastCounted')
                                      .replaceAll('%d', day(b.lastCounted!)),
                                if (b.lastMoved != null)
                                  inv('corr_lastMoved')
                                      .replaceAll('%d', day(b.lastMoved!)),
                              ].join(' · '),
                              key: Key('storeItem.bin.dates.${b.stockId}'),
                              style: text.bodySmall
                                  ?.copyWith(color: palette.textMuted),
                            ),
                        ],
                      ),
                    ),
                    Text(formatQty(b.quantity), style: text.titleMedium),
                  ],
                ),
                if (canCorrect && onCorrect != null)
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton.icon(
                      key: Key('storeItem.bin.correct.${b.stockId}'),
                      onPressed: () => onCorrect!(b),
                      icon: const Icon(Icons.edit_note_rounded),
                      label: Text(inv('corr_action')),
                    ),
                  ),
              ],
            ),
          ),
        // The number of locations is the number of cards above, so it is
        // not repeated here.
        Padding(
          padding: const EdgeInsets.only(top: TpSpace.xs),
          child: Wrap(
            spacing: TpSpace.lg,
            runSpacing: TpSpace.xs,
            children: <Widget>[
              Text(
                '${copy('total')}: ${formatQty(card.totalQuantity)}',
                key: const Key('storeItem.total'),
                style: text.titleSmall,
              ),
              Text(
                '${copy('reserved')}: ${formatQty(card.totalReserved)}',
                style: text.bodyMedium?.copyWith(color: palette.textSecondary),
              ),
              Text(
                '${copy('available')}: ${formatQty(card.totalAvailable)}',
                style: text.bodyMedium?.copyWith(color: palette.textSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// On order (open purchase order lines with the order's expected delivery
/// date) and on the way (transfers dispatched, not yet received).
class _Incoming extends ConsumerWidget {
  const _Incoming({required this.itemId, required this.copy, this.uom});
  final String itemId;
  final StoreItemCopy copy;
  final String? uom;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TpPalette palette = TpPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final String locale = Localizations.localeOf(context).toLanguageTag();
    String day(DateTime d) => DateFormat.yMMMd(locale).format(d);
    String qty(num q) => uom == null ? formatQty(q) : '${formatQty(q)} $uom';
    final AsyncValue<StockIncoming> state =
        ref.watch(stockIncomingProvider(itemId));
    return TpCard(
      key: const Key('storeItem.incoming'),
      padding: const EdgeInsets.all(TpSpace.md),
      child: state.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(TpSpace.sm),
          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
        ),
        error: (Object e, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              e is SupabaseFailure && e.isConnectivity
                  ? copy('incomingOffline')
                  : copy('incomingFailed'),
              key: const Key('storeItem.incoming.error'),
            ),
            TextButton(
              onPressed: () => ref.invalidate(stockIncomingProvider(itemId)),
              child: Text(copy('retry')),
            ),
          ],
        ),
        data: (StockIncoming inc) {
          if (inc.isEmpty) {
            return Text(
              copy('incomingNone'),
              key: const Key('storeItem.incoming.none'),
              style: TextStyle(color: palette.textSecondary),
            );
          }
          final DateTime today = DateTime.now();
          final DateTime? next = inc.nextExpected;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Wrap(
                spacing: TpSpace.lg,
                runSpacing: TpSpace.xs,
                children: <Widget>[
                  Text(
                    '${copy('onOrder')}: ${qty(inc.onOrder)}',
                    key: const Key('storeItem.onOrder'),
                    style: text.titleSmall,
                  ),
                  Text(
                    '${copy('onTheWay')}: ${qty(inc.onTheWay)}',
                    key: const Key('storeItem.onTheWay'),
                    style: text.titleSmall,
                  ),
                  if (next != null)
                    Text('${copy('nextArrival')}: ${day(next)}'),
                ],
              ),
              for (final IncomingOrderLine o in inc.orders) ...<Widget>[
                const Divider(),
                Row(
                  key: Key('storeItem.order.${o.lineId}'),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(
                      Icons.local_shipping_outlined,
                      size: 20,
                      color: palette.textSecondary,
                    ),
                    const SizedBox(width: TpSpace.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            <String?>[o.poNumber, o.supplier]
                                .whereType<String>()
                                .join(' · '),
                            style: text.titleSmall,
                          ),
                          Text(
                            o.expectedDate == null
                                ? <String>[
                                    if (o.orderDate != null)
                                      '${copy('ordered')}: ${day(o.orderDate!)}',
                                    copy('noExpectedDate'),
                                  ].join(' · ')
                                : '${copy('expected')}: ${day(o.expectedDate!)}'
                                    '${o.overdue(today) ? ' · ${copy('overdue')}' : ''}',
                            style: text.bodySmall?.copyWith(
                              color: o.overdue(today)
                                  ? Theme.of(context).colorScheme.error
                                  : palette.textSecondary,
                            ),
                          ),
                          if (o.site != null)
                            Text(
                              o.site!,
                              style: text.bodySmall
                                  ?.copyWith(color: palette.textSecondary),
                            ),
                        ],
                      ),
                    ),
                    Text(formatQty(o.qtyOpen), style: text.titleMedium),
                  ],
                ),
              ],
              for (final IncomingTransferLine t in inc.transfers) ...<Widget>[
                const Divider(),
                Row(
                  key: Key('storeItem.transfer.${t.lineId}'),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(
                      Icons.swap_horiz_rounded,
                      size: 20,
                      color: palette.textSecondary,
                    ),
                    const SizedBox(width: TpSpace.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            <String?>[
                              t.ref,
                              if (t.fromSite != null || t.toSite != null)
                                copy('fromTo')
                                    .replaceAll('%a', t.fromSite ?? '-')
                                    .replaceAll('%b', t.toSite ?? '-'),
                            ].whereType<String>().join(' · '),
                            style: text.titleSmall,
                          ),
                          Text(
                            <String>[
                              if (t.dispatchedAt != null)
                                '${copy('dispatched')}: ${day(t.dispatchedAt!)}',
                              copy('noExpectedArrival'),
                            ].join(' · '),
                            style: text.bodySmall
                                ?.copyWith(color: palette.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    Text(formatQty(t.qtyInTransit), style: text.titleMedium),
                  ],
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _RefRow extends StatelessWidget {
  const _RefRow({
    required this.title,
    required this.verified,
    required this.copy,
    this.subtitle,
    super.key,
  });
  final String title;
  final String? subtitle;
  final bool verified;
  final StoreItemCopy copy;

  @override
  Widget build(BuildContext context) {
    final TpPalette palette = TpPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    // One card per number. Verified is the normal state, so only a number
    // still waiting for approval carries a status (owner rule).
    return TpCard(
      margin: const EdgeInsets.only(bottom: TpSpace.sm),
      padding: const EdgeInsets.all(TpSpace.md),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: text.titleSmall),
                if (subtitle != null && subtitle!.isNotEmpty) ...<Widget>[
                  const SizedBox(height: TpSpace.xs),
                  Text(
                    subtitle!,
                    style:
                        text.bodySmall?.copyWith(color: palette.textSecondary),
                  ),
                ],
              ],
            ),
          ),
          if (!verified) ...<Widget>[
            const SizedBox(width: TpSpace.sm),
            TpStatusChip(
              status: TpStatus.warning,
              label: copy('pendingApproval'),
              isCompact: true,
            ),
          ],
        ],
      ),
    );
  }
}

/// The photo thumbnail for one stock line (the item's first catalogue
/// photo), or an icon when it has none. Reads [stockItemFacesProvider] with
/// the list's own [facesKey] so a whole list costs three queries.
class StockItemThumb extends ConsumerWidget {
  const StockItemThumb({
    required this.item,
    this.facesKey,
    this.size = 44,
    super.key,
  });
  final StockItem item;

  /// [stockFacesKey] of the list the line is in; null reads this line alone.
  final String? facesKey;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TpPalette palette = TpPalette.of(context);
    final String? itemId = item.itemId;
    final String key = facesKey ?? stockFacesKey(<StockItem>[item]);
    final String? photo = itemId == null
        ? null
        : ref.watch(stockItemFacesProvider(key)).asData?.value[itemId]?.photo;
    return SizedBox.square(
      dimension: size,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: photo == null
            ? ColoredBox(
                key: Key('stock.thumb.icon.${item.id}'),
                color: palette.surfaceSunken,
                child: Icon(
                  Icons.inventory_2_outlined,
                  size: size * 0.5,
                  color: palette.textSecondary,
                ),
              )
            : GestureDetector(
                // The photo opens full screen; the rest of the line opens
                // the item card.
                onTap: () => unawaited(showStorePhotoViewer(context, photo)),
                child: _SignedImage(
                  key: Key('stock.thumb.photo.${item.id}'),
                  reference: photo,
                  // 1.5x the box: a 4:3 photo cropped to a square still
                  // has enough height to stay sharp.
                  cacheWidth:
                      (size * 1.5 * MediaQuery.devicePixelRatioOf(context))
                          .round(),
                ),
              ),
      ),
    );
  }
}

/// A full screen, zoomable view of one item photo.
Future<void> showStorePhotoViewer(BuildContext context, String reference) =>
    showDialog<void>(
      context: context,
      useSafeArea: false,
      barrierColor: Colors.black,
      builder: (BuildContext context) => Scaffold(
        key: const Key('storeItem.photoViewer'),
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          leading: IconButton(
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            icon: const Icon(Icons.close_rounded),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: InteractiveViewer(
          maxScale: 5,
          child: Center(
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: _SignedImage(reference: reference, fit: BoxFit.contain),
            ),
          ),
        ),
      ),
    );

/// The brand for one stock line from the same batch read, or null.
/// Everything the stock list row shows from the batch read, or null.
StockItemFace? stockItemFace(
  WidgetRef ref,
  StockItem item, {
  String? facesKey,
}) {
  final String? itemId = item.itemId;
  if (itemId == null) return null;
  return ref
      .watch(
        stockItemFacesProvider(facesKey ?? stockFacesKey(<StockItem>[item])),
      )
      .asData
      ?.value[itemId];
}

String? stockItemBrand(WidgetRef ref, StockItem item, {String? facesKey}) {
  final String? itemId = item.itemId;
  if (itemId == null) return null;
  return ref
      .watch(
        stockItemFacesProvider(facesKey ?? stockFacesKey(<StockItem>[item])),
      )
      .asData
      ?.value[itemId]
      ?.brand;
}

enum _Field {
  brand,
  brandOptional,
  partNumber,
  partNumberOptional,
  manufacturer,
  numberType,
  barcode,
  barcodeOptional,
  reason,
  description,
}

final class _FormResult {
  const _FormResult({
    this.brand = '',
    this.value = '',
    this.manufacturer,
    this.aliasType = 'barcode',
    this.barcode = '',
    this.reason = '',
    this.description = '',
  });
  final String brand;

  /// The part number, or the barcode / number for an add-barcode form.
  final String value;
  final String? manufacturer;
  final String aliasType;
  final String barcode;
  final String reason;
  final String description;
}

/// One bottom-sheet form for every card action. The brand field searches
/// the company's shared brand list as the person types and offers the typed
/// name as a NEW brand when it is not in the list.
class _StoreForm extends ConsumerStatefulWidget {
  const _StoreForm({
    required this.copy,
    required this.title,
    required this.fields,
    this.initialBrand,
    this.initialDescription,
  });
  final StoreItemCopy copy;
  final String title;
  final List<_Field> fields;
  final String? initialBrand;
  final String? initialDescription;

  static Future<_FormResult?> show(
    BuildContext context, {
    required StoreItemCopy copy,
    required String title,
    required List<_Field> fields,
    String? initialBrand,
    String? initialDescription,
  }) =>
      showModalBottomSheet<_FormResult>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (BuildContext context) => _StoreForm(
          copy: copy,
          title: title,
          fields: fields,
          initialBrand: initialBrand,
          initialDescription: initialDescription,
        ),
      );

  @override
  ConsumerState<_StoreForm> createState() => _StoreFormState();
}

class _StoreFormState extends ConsumerState<_StoreForm> {
  late final TextEditingController _brand =
      TextEditingController(text: widget.initialBrand ?? '');
  final TextEditingController _value = TextEditingController();
  final TextEditingController _manufacturer = TextEditingController();
  final TextEditingController _barcode = TextEditingController();
  final TextEditingController _reason = TextEditingController();
  late final TextEditingController _description =
      TextEditingController(text: widget.initialDescription ?? '');
  String _aliasType = 'barcode';
  String? _problem;

  bool _has(_Field f) => widget.fields.contains(f);

  @override
  void dispose() {
    for (final TextEditingController c in <TextEditingController>[
      _brand,
      _value,
      _manufacturer,
      _barcode,
      _reason,
      _description,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _scan(TextEditingController target) async {
    final String? code = await showAssetCameraScanner(context);
    if (code != null && code.trim().isNotEmpty && mounted) {
      setState(() => target.text = code.trim());
    }
  }

  void _submit() {
    final StoreItemCopy copy = widget.copy;
    final String brand = _brand.text.trim();
    final String? issue = switch (true) {
      _ when _has(_Field.description) && _description.text.trim().length < 2 =>
        copy('descriptionRequired'),
      _ when _has(_Field.brand) && brand.isEmpty => copy('brandRequired'),
      _ when _has(_Field.partNumber) && _value.text.trim().isEmpty =>
        copy('partNumberRequired'),
      _ when _has(_Field.barcode) && _barcode.text.trim().isEmpty =>
        copy('valueRequired'),
      _ when _has(_Field.reason) && _reason.text.trim().length < 3 =>
        copy('reasonRequired'),
      _ => null,
    };
    if (issue != null) {
      setState(() => _problem = issue);
      return;
    }
    Navigator.pop(
      context,
      _FormResult(
        brand: brand,
        value: _has(_Field.barcode) ? _barcode.text.trim() : _value.text.trim(),
        manufacturer: _manufacturer.text.trim(),
        aliasType: _aliasType,
        barcode: _barcode.text.trim(),
        reason: _reason.text.trim(),
        description: _description.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final StoreItemCopy copy = widget.copy;
    final EdgeInsets inset = MediaQuery.viewInsetsOf(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        TpSpace.lg,
        TpSpace.md,
        TpSpace.lg,
        TpSpace.lg + inset.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(widget.title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: TpSpace.md),
            if (_has(_Field.description))
              TextField(
                key: const Key('storeItem.field.description'),
                controller: _description,
                decoration: tpFieldDecoration(
                  context,
                  labelText: copy('description'),
                ),
              ),
            if (_has(_Field.brand) || _has(_Field.brandOptional)) _brandField(),
            if (_has(_Field.numberType))
              Padding(
                padding: const EdgeInsets.only(bottom: TpSpace.sm),
                child: Wrap(
                  key: const Key('storeItem.field.type'),
                  spacing: TpSpace.xs,
                  runSpacing: TpSpace.xs,
                  children: <Widget>[
                    for (final (String value, String label)
                        in <(String, String)>[
                      ('barcode', 'typeBarcode'),
                      ('oem', 'typeOem'),
                      ('alternative', 'typeAlternative'),
                    ])
                      ChoiceChip(
                        key: Key('storeItem.type.$value'),
                        label: Text(copy(label)),
                        selected: _aliasType == value,
                        onSelected: (_) => setState(() => _aliasType = value),
                      ),
                  ],
                ),
              ),
            if (_has(_Field.partNumber) || _has(_Field.partNumberOptional))
              TpNumberField(
                key: const Key('storeItem.field.partNumber'),
                search: TpSearchPad.mixed,
                controller: _value,
                decoration: tpFieldDecoration(
                  context,
                  labelText: copy('partNumber'),
                ),
              ),
            if (_has(_Field.manufacturer))
              TextField(
                key: const Key('storeItem.field.manufacturer'),
                controller: _manufacturer,
                decoration: tpFieldDecoration(
                  context,
                  labelText: copy('manufacturer'),
                ),
              ),
            if (_has(_Field.barcode) || _has(_Field.barcodeOptional))
              TpNumberField(
                key: const Key('storeItem.field.barcode'),
                // Also takes OEM and alternative numbers, which carry letters.
                search: TpSearchPad.mixed,
                controller: _barcode,
                decoration: tpFieldDecoration(
                  context,
                  labelText: copy('barcode'),
                  suffixIcon: IconButton(
                    key: const Key('storeItem.scan'),
                    tooltip: copy('scan'),
                    icon: const Icon(Icons.qr_code_scanner_rounded),
                    onPressed: () => unawaited(_scan(_barcode)),
                  ),
                ),
              ),
            if (_has(_Field.reason))
              TextField(
                key: const Key('storeItem.field.reason'),
                controller: _reason,
                decoration: tpFieldDecoration(
                  context,
                  labelText: copy('reason'),
                ),
              ),
            if (_problem != null) ...<Widget>[
              const SizedBox(height: TpSpace.sm),
              Text(
                _problem!,
                key: const Key('storeItem.problem'),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: TpSpace.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(copy('cancel')),
                ),
                const SizedBox(width: TpSpace.sm),
                FilledButton(
                  key: const Key('storeItem.send'),
                  onPressed: _submit,
                  child: Text(copy('send')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _brandField() {
    final StoreItemCopy copy = widget.copy;
    return StoreBrandField(
      controller: _brand,
      labels: StoreBrandFieldLabels(
        label: copy('brand'),
        hint: copy('searchBrand'),
        newBrand: copy('newBrand'),
        failed: copy('brandsFailed'),
      ),
    );
  }
}
