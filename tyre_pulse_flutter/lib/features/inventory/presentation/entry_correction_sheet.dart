/// "Correct stock here": the Store Keeper says how many are at ONE location
/// now, why, with at least one photo, and optionally where the rest was
/// found. A DIFFERENT person approves; only then does the server correct the
/// stock (it posts the movement and refuses if the stock moved since).
///
/// Works without signal: the request and its photos are saved on this phone
/// (`StockCorrectionOutbox`) and sent with one client id when the connection
/// returns, so it is recorded once however many times it is retried.
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tyre_pulse/app/theme/tp_colors.dart';
import 'package:tyre_pulse/app/theme/tp_spacing.dart';
import 'package:tyre_pulse/core/design_system/design_system.dart';
import 'package:tyre_pulse/core/permissions/device_access_notice.dart';
import 'package:tyre_pulse/core/workspace/workspace_context.dart';
import 'package:tyre_pulse/core/workspace/workspace_providers.dart';
import 'package:tyre_pulse/features/inventory/data/stock_correction_outbox.dart';
import 'package:tyre_pulse/features/inventory/domain/stock_correction.dart';
import 'package:tyre_pulse/features/inventory/inventory_providers.dart';
import 'package:tyre_pulse/features/inventory/presentation/inventory_copy.dart';
import 'package:tyre_pulse/features/inventory/presentation/inventory_widgets.dart';

/// Another location of the same item, offered as "found it here".
@immutable
final class CorrectionOtherLocation {
  const CorrectionOtherLocation({
    required this.locationId,
    required this.label,
    required this.quantity,
  });

  final String locationId;
  final String label;
  final num quantity;
}

/// Returns a picked photo's path on this phone, or null when cancelled.
typedef CorrectionPhotoPicker = Future<String?> Function(int n);

/// Opens the screen; true when a request was saved (sent or waiting).
Future<bool?> showCorrectStockScreen({
  required BuildContext context,
  required String subject,
  required String locationLabel,
  StockCorrectionSource source = StockCorrectionSource.location,
  String? stockId,
  String? itemId,
  String? locationId,
  String? sourceId,
  String? sourceClientUuid,
  num? currentQty,
  bool loadCurrent = false,
  bool hideCurrent = false,
  List<CorrectionOtherLocation> others = const <CorrectionOtherLocation>[],
}) =>
    Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => CorrectStockScreen(
          subject: subject,
          locationLabel: locationLabel,
          source: source,
          stockId: stockId,
          itemId: itemId,
          locationId: locationId,
          sourceId: sourceId,
          sourceClientUuid: sourceClientUuid,
          currentQty: currentQty,
          loadCurrent: loadCurrent,
          hideCurrent: hideCurrent,
          others: others,
        ),
        settings: const RouteSettings(name: 'inventory/correct-stock'),
      ),
    );

class CorrectStockScreen extends ConsumerStatefulWidget {
  const CorrectStockScreen({
    required this.subject,
    required this.locationLabel,
    this.source = StockCorrectionSource.location,
    this.stockId,
    this.itemId,
    this.locationId,
    this.sourceId,
    this.sourceClientUuid,
    this.currentQty,
    this.loadCurrent = false,
    this.hideCurrent = false,
    this.others = const <CorrectionOtherLocation>[],
    this.pickPhoto,
    super.key,
  });

  final String subject;
  final String locationLabel;
  final StockCorrectionSource source;
  final String? stockId;
  final String? itemId;
  final String? locationId;
  final String? sourceId;
  final String? sourceClientUuid;
  final num? currentQty;

  /// Read the current quantity of [stockId] from the server (a movement
  /// does not carry it).
  final bool loadCurrent;

  /// A blind count: the counter never sees the system quantity.
  final bool hideCurrent;
  final List<CorrectionOtherLocation> others;

  /// Defaults to the camera (1280 px, quality 60, kept on the phone).
  final CorrectionPhotoPicker? pickPhoto;

  @override
  ConsumerState<CorrectStockScreen> createState() => _CorrectStockScreenState();
}

class _CorrectStockScreenState extends ConsumerState<CorrectStockScreen> {
  final TextEditingController _qty = TextEditingController();
  final TextEditingController _note = TextEditingController();
  final TextEditingController _moveQty = TextEditingController();
  StockCorrectionReason _reason = StockCorrectionReason.miscounted;
  final List<String> _photos = <String>[];
  bool _move = false;
  String? _moveTo;
  bool _sending = false;
  String? _problem;
  num? _current;
  bool _loadingCurrent = false;

  // One id for this request: saving again or a retry is the same request.
  late final String _key = ref.read(inventoryIdFactoryProvider)();

  @override
  void initState() {
    super.initState();
    _current = widget.currentQty;
    if (widget.loadCurrent && (widget.stockId ?? '').isNotEmpty) {
      _loadingCurrent = true;
      unawaited(_readCurrent());
    }
  }

  Future<void> _readCurrent() async {
    num? v;
    try {
      v = await ref
          .read(entryCorrectionRepositoryProvider)
          .currentQty(widget.stockId!);
    } on Object {
      v = null;
    }
    if (!mounted) return;
    setState(() {
      _current = v;
      _loadingCurrent = false;
      if (v == null) _problem = InventoryCopy.of(context)('corr_currentFailed');
    });
  }

  @override
  void dispose() {
    _qty.dispose();
    _note.dispose();
    _moveQty.dispose();
    super.dispose();
  }

  CorrectionOtherLocation? get _moveTarget {
    for (final CorrectionOtherLocation o in widget.others) {
      if (o.locationId == _moveTo) return o;
    }
    return null;
  }

  StockCorrectionDraft? _draft() {
    final num? q = parseCorrectionQty(_qty.text);
    if (q == null) return null;
    final CorrectionOtherLocation? to = _move ? _moveTarget : null;
    return StockCorrectionDraft(
      source: widget.source,
      sourceId: widget.sourceId,
      sourceClientUuid: widget.sourceClientUuid,
      stockId: widget.stockId,
      itemId: widget.itemId,
      locationId: widget.locationId,
      currentQty: widget.hideCurrent ? null : _current,
      proposedQty: q,
      reason: _reason,
      note: _note.text,
      moveToLocationId: to?.locationId,
      moveQty: _move ? parseCorrectionQty(_moveQty.text) : null,
      moveCurrentQty: to?.quantity,
    );
  }

  Future<void> _takePhoto(InventoryCopy copy) async {
    if (_photos.length >= stockCorrectionMaxPhotos) return;
    final int n = _photos.length + 1;
    final CorrectionPhotoPicker pick = widget.pickPhoto ??
        (int n) async {
          final XFile? f = await NoticingImagePicker().pickImage(
            source: ImageSource.camera,
            maxWidth: 1280,
            maxHeight: 1280,
            imageQuality: 60,
          );
          if (f == null) return null;
          return keepCorrectionPhotoOnPhone(f.path, _key, n);
        };
    try {
      final String? path = await pick(n);
      if (path == null || !mounted) return;
      setState(() {
        _photos.add(path);
        _problem = null;
      });
    } on Object {
      if (mounted) setState(() => _problem = copy('corr_photoFailed'));
    }
  }

  Future<void> _send(InventoryCopy copy) async {
    if (_sending) return;
    final StockCorrectionDraft? draft = _draft();
    if (draft == null) {
      setState(() => _problem = copy('corr_qtyRequired'));
      return;
    }
    if (!widget.hideCurrent && _current == null) {
      setState(() => _problem = copy('corr_currentFailed'));
      return;
    }
    if (_move && _moveTo == null) {
      setState(() => _problem = copy('corr_movePick'));
      return;
    }
    final String? invalid = draft.validate(photoCount: _photos.length);
    if (invalid != null) {
      setState(() => _problem = copy(invalid));
      return;
    }
    final WorkspaceContext? ctx = ref.read(workspaceContextProvider);
    final String? user = ctx?.userId;
    final String? org = ctx?.tenantId ?? ctx?.companyId;
    if (user == null || org == null) {
      setState(() => _problem = copy('corr_failed'));
      return;
    }
    setState(() {
      _sending = true;
      _problem = null;
    });
    final StockCorrectionOutbox outbox =
        ref.read(stockCorrectionOutboxProvider);
    try {
      await outbox.add(
        PendingStockCorrection(
          clientUuid: _key,
          userId: user,
          draft: draft,
          subject: '${widget.subject} · ${widget.locationLabel}',
          localPhotos: List<String>.of(_photos),
          createdAt: DateTime.now(),
        ),
      );
    } on Object {
      if (mounted) {
        setState(() {
          _sending = false;
          _problem = copy('corr_saveFailed');
        });
      }
      return;
    }
    String message = copy('corr_savedOffline');
    bool close = true;
    if (await ref.read(inventoryOnlineCheckProvider)()) {
      try {
        await outbox.flush(
          userId: user,
          orgId: org,
          repository: ref.read(entryCorrectionRepositoryProvider),
        );
        final List<PendingStockCorrection> left = await outbox.pending(user);
        final PendingStockCorrection? mine = left
            .where((PendingStockCorrection p) => p.clientUuid == _key)
            .firstOrNull;
        if (mine == null) {
          message = copy('corr_sent');
        } else if (mine.refused) {
          message = copy(mine.lastError!);
          close = false;
          await outbox.dismissRefused(user, _key);
        }
      } on Object {
        // Saved on the phone; the sync binding sends it later.
      }
    }
    if (!mounted) return;
    setState(() => _sending = false);
    if (!close) {
      setState(() => _problem = message);
      return;
    }
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final InventoryCopy copy = InventoryCopy.of(context);
    final ThemeData theme = Theme.of(context);
    final TpPalette palette = TpPalette.of(context);
    final StockCorrectionDraft? d = _draft();
    final num? diff = widget.hideCurrent ? null : d?.difference;
    return TpScaffold(
      appBar: TpAppBar(title: copy('corr_title')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(TpSpace.lg),
          children: <Widget>[
            TpCard(
              key: const Key('inventory.corr.subject'),
              padding: const EdgeInsets.all(TpSpace.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    widget.subject,
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: TpSpace.xs),
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.place_outlined,
                        size: 18,
                        color: palette.textSecondary,
                      ),
                      const SizedBox(width: TpSpace.xs),
                      Expanded(child: Text(widget.locationLabel)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: TpSpace.md),
            if (!widget.hideCurrent)
              _QtyCompare(
                copy: copy,
                current: _current,
                loading: _loadingCurrent,
                proposed: d?.proposedQty,
                difference: diff,
              )
            else
              Text(copy('corr_blindNote'), style: theme.textTheme.bodySmall),
            const SizedBox(height: TpSpace.md),
            TpNumberField(
              key: const Key('inventory.corr.qty'),
              controller: _qty,
              padLabel: copy('corr_countedNow'),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => setState(() {}),
              decoration: tpFieldDecoration(
                context,
                labelText: copy('corr_countedNow'),
              ),
            ),
            const SizedBox(height: TpSpace.md),
            Text(copy('corr_reasonPick'), style: theme.textTheme.titleSmall),
            const SizedBox(height: TpSpace.xs),
            Wrap(
              spacing: TpSpace.sm,
              runSpacing: TpSpace.xs,
              children: <Widget>[
                for (final StockCorrectionReason r
                    in StockCorrectionReason.values)
                  ChoiceChip(
                    key: Key('inventory.corr.reason.${r.wire}'),
                    label: Text(copy('corr_r_${r.wire}')),
                    selected: _reason == r,
                    onSelected: (_) => setState(() {
                      _reason = r;
                      if (r == StockCorrectionReason.foundElsewhere &&
                          widget.others.isNotEmpty) {
                        _move = true;
                      }
                    }),
                  ),
              ],
            ),
            const SizedBox(height: TpSpace.sm),
            TextField(
              key: const Key('inventory.corr.reason'),
              controller: _note,
              maxLines: 2,
              maxLength: 1000,
              decoration: tpFieldDecoration(
                context,
                labelText: _reason == StockCorrectionReason.other
                    ? copy('corr_noteRequired')
                    : copy('corr_noteOptional'),
              ),
            ),
            Text(copy('corr_photos'), style: theme.textTheme.titleSmall),
            const SizedBox(height: TpSpace.xs),
            Wrap(
              spacing: TpSpace.sm,
              runSpacing: TpSpace.sm,
              children: <Widget>[
                for (int i = 0; i < _photos.length; i++)
                  Stack(
                    key: Key('inventory.corr.photo.$i'),
                    children: <Widget>[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: _photos[i].startsWith('test:')
                            ? Container(
                                width: 72,
                                height: 72,
                                color: palette.textSecondary
                                    .withValues(alpha: 0.25),
                                child: const Icon(Icons.image_outlined),
                              )
                            : Image.file(
                                File(_photos[i]),
                                width: 72,
                                height: 72,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const SizedBox(
                                  width: 72,
                                  height: 72,
                                  child: Icon(Icons.broken_image_outlined),
                                ),
                              ),
                      ),
                      PositionedDirectional(
                        top: 0,
                        end: 0,
                        child: IconButton(
                          tooltip: copy('removePhoto'),
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(Icons.cancel_rounded),
                          onPressed: () => setState(() => _photos.removeAt(i)),
                        ),
                      ),
                    ],
                  ),
                if (_photos.length < stockCorrectionMaxPhotos)
                  SizedBox(
                    width: 72,
                    height: 72,
                    child: OutlinedButton(
                      key: const Key('inventory.corr.addPhoto'),
                      style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
                      onPressed: () => unawaited(_takePhoto(copy)),
                      child: Semantics(
                        label: copy('addPhoto'),
                        child: const Icon(Icons.add_a_photo_outlined),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: TpSpace.xs),
            Text(copy('corr_photoHint'), style: theme.textTheme.bodySmall),
            if (widget.others.isNotEmpty) ...<Widget>[
              const SizedBox(height: TpSpace.md),
              SwitchListTile(
                key: const Key('inventory.corr.move'),
                contentPadding: EdgeInsets.zero,
                value: _move,
                title: Text(copy('corr_moveToggle')),
                subtitle: Text(copy('corr_moveHint')),
                onChanged: (bool v) => setState(() => _move = v),
              ),
              if (_move) ...<Widget>[
                const SizedBox(height: TpSpace.sm),
                DropdownButtonFormField<String>(
                  key: const Key('inventory.corr.moveTo'),
                  isExpanded: true,
                  initialValue: _moveTo,
                  decoration: tpFieldDecoration(
                    context,
                    labelText: copy('corr_moveTo'),
                  ),
                  items: <DropdownMenuItem<String>>[
                    for (final CorrectionOtherLocation o in widget.others)
                      DropdownMenuItem<String>(
                        value: o.locationId,
                        child: Text(
                          '${o.label} (${_fmt(o.quantity)})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (String? v) => setState(() => _moveTo = v),
                ),
                const SizedBox(height: TpSpace.md),
                TpNumberField(
                  key: const Key('inventory.corr.moveQty'),
                  controller: _moveQty,
                  padLabel: copy('corr_moveQty'),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: tpFieldDecoration(
                    context,
                    labelText: copy('corr_moveQty'),
                  ),
                ),
              ],
            ],
            const SizedBox(height: TpSpace.md),
            Text(copy('corr_note'), style: theme.textTheme.bodySmall),
            if (_problem != null) ...<Widget>[
              const SizedBox(height: TpSpace.sm),
              Text(
                _problem!,
                key: const Key('inventory.corr.problem'),
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ],
            const SizedBox(height: TpSpace.md),
            ConstrainedBox(
              constraints:
                  const BoxConstraints(minHeight: inventoryTouchTarget),
              child: FilledButton(
                key: const Key('inventory.corr.send'),
                onPressed: _sending ? null : () => unawaited(_send(copy)),
                child: _sending
                    ? const SizedBox.square(
                        dimension: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      )
                    : Text(copy('corr_send')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QtyCompare extends StatelessWidget {
  const _QtyCompare({
    required this.copy,
    required this.current,
    required this.loading,
    required this.proposed,
    required this.difference,
  });

  final InventoryCopy copy;
  final num? current;
  final bool loading;
  final num? proposed;
  final num? difference;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TpPalette palette = TpPalette.of(context);
    final num? d = difference;
    final Color tone = d == null || d == 0
        ? palette.textSecondary
        : d > 0
            ? palette.ok.base
            : theme.colorScheme.error;
    Widget cell(String label, String value, {Color? color, Key? key}) =>
        Expanded(
          child: Column(
            key: key,
            children: <Widget>[
              Text(
                label,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: palette.textSecondary),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                // Numbers keep their sign on the left in Arabic and Urdu.
                textDirection: TextDirection.ltr,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ],
          ),
        );
    return TpCard(
      key: const Key('inventory.corr.compare'),
      padding: const EdgeInsets.all(TpSpace.md),
      child: Row(
        children: <Widget>[
          cell(
            copy('corr_inSystem'),
            loading ? '...' : (current == null ? '-' : _fmt(current!)),
            key: const Key('inventory.corr.current'),
          ),
          cell(
            copy('corr_countedShort'),
            proposed == null ? '-' : _fmt(proposed!),
          ),
          cell(
            copy('corr_difference'),
            d == null ? '-' : formatCorrectionDifference(d),
            color: tone,
            key: const Key('inventory.corr.diff'),
          ),
        ],
      ),
    );
  }
}

String _fmt(num v) =>
    v == v.roundToDouble() ? v.toInt().toString() : v.toString();
