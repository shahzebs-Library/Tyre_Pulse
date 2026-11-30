/// The approver's side of "Correct stock here": open requests with their
/// photos, location and quantities; Approve or Reject (a rejection needs a
/// reason). The requester can never decide their own request (hidden here,
/// refused by the server). On approval the SERVER posts the movement; if the
/// stock at the location moved since the request it refuses and asks for a
/// recount, and nothing changes.
///
/// Also [ItemCorrectionsSection]: an item's correction history (sent,
/// approved, rejected, and requests still waiting on this phone).
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:tyre_pulse/app/theme/tp_colors.dart';
import 'package:tyre_pulse/app/theme/tp_spacing.dart';
import 'package:tyre_pulse/core/design_system/design_system.dart';
import 'package:tyre_pulse/core/network/supabase_error_mapper.dart';
import 'package:tyre_pulse/core/workspace/workspace_providers.dart';
import 'package:tyre_pulse/features/inventory/data/entry_correction_repository.dart';
import 'package:tyre_pulse/features/inventory/data/stock_correction_outbox.dart';
import 'package:tyre_pulse/features/inventory/domain/stock_correction.dart';
import 'package:tyre_pulse/features/inventory/inventory_providers.dart';
import 'package:tyre_pulse/features/inventory/presentation/inventory_copy.dart';
import 'package:tyre_pulse/features/inventory/presentation/inventory_widgets.dart';

class StockCorrectionReviewScreen extends ConsumerStatefulWidget {
  const StockCorrectionReviewScreen({this.canApprove = true, super.key});

  final bool canApprove;

  static Route<void> route({bool canApprove = true}) => MaterialPageRoute<void>(
        builder: (_) => StockCorrectionReviewScreen(canApprove: canApprove),
        settings: const RouteSettings(name: 'inventory/corrections'),
      );

  @override
  ConsumerState<StockCorrectionReviewScreen> createState() =>
      _StockCorrectionReviewScreenState();
}

class _StockCorrectionReviewScreenState
    extends ConsumerState<StockCorrectionReviewScreen> {
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// The waiting requests whose item, site or location holds the typed text.
  /// Filters the loaded list only; nothing is fetched.
  List<StockCorrectionRequest> _matching(List<StockCorrectionRequest> rows) {
    final String query = _search.text.trim().toLowerCase();
    if (query.isEmpty) return rows;
    return <StockCorrectionRequest>[
      for (final StockCorrectionRequest r in rows)
        if (<String?>[
          r.itemCode,
          r.itemName,
          r.site,
          r.locationCode,
          r.locationName,
        ].any((String? v) => v?.toLowerCase().contains(query) ?? false))
          r,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final InventoryCopy copy = InventoryCopy.of(context);
    final AsyncValue<List<StockCorrectionRequest>> state =
        ref.watch(openCorrectionsProvider);
    return TpScaffold(
      appBar: TpAppBar(title: copy('corr_reviewTitle')),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(openCorrectionsProvider.future),
          child: state.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (Object e, _) => ListView(
              padding: const EdgeInsets.all(TpSpace.lg),
              children: <Widget>[
                Text(
                  copy(entryCorrectionFailureKey(e)),
                  key: const Key('inventory.corrReview.error'),
                ),
                TextButton(
                  onPressed: () => ref.invalidate(openCorrectionsProvider),
                  child: Text(copy('retry')),
                ),
              ],
            ),
            data: (List<StockCorrectionRequest> rows) => rows.isEmpty
                ? ListView(
                    padding: const EdgeInsets.all(TpSpace.lg),
                    children: <Widget>[
                      Text(
                        copy('corr_reviewEmpty'),
                        key: const Key('inventory.corrReview.empty'),
                      ),
                    ],
                  )
                : _requests(copy, _matching(rows)),
          ),
        ),
      ),
    );
  }

  Widget _requests(InventoryCopy copy, List<StockCorrectionRequest> rows) =>
      ListView.separated(
        padding: const EdgeInsets.all(TpSpace.lg),
        itemCount: rows.isEmpty ? 2 : rows.length + 1,
        separatorBuilder: (_, __) => const SizedBox(height: TpSpace.md),
        itemBuilder: (BuildContext context, int i) {
          if (i == 0) {
            return TpSearchField(
              key: const Key('inventory.corrReview.search'),
              controller: _search,
              hint: copy('corr_search'),
              pad: TpSearchPad.mixed,
              onChanged: (_) => setState(() {}),
            );
          }
          if (rows.isEmpty) {
            return Text(
              copy('corr_noMatch'),
              key: const Key('inventory.corrReview.noMatch'),
            );
          }
          final StockCorrectionRequest request = rows[i - 1];
          return StockCorrectionCard(
            // A card keeps its own state; it must follow its request when
            // the filter changes the order.
            key: ValueKey<String>(request.id),
            request: request,
            copy: copy,
            canApprove: widget.canApprove,
            onDecided: () {
              ref
                ..invalidate(openCorrectionsProvider)
                ..invalidate(itemCorrectionsProvider);
            },
          );
        },
      );
}

/// One request: what, where, current vs counted, reason, photos, who, and
/// (for an approver, never the requester) Approve / Reject.
class StockCorrectionCard extends ConsumerStatefulWidget {
  const StockCorrectionCard({
    required this.request,
    required this.copy,
    this.canApprove = false,
    this.onDecided,
    super.key,
  });

  final StockCorrectionRequest request;
  final InventoryCopy copy;
  final bool canApprove;
  final VoidCallback? onDecided;

  @override
  ConsumerState<StockCorrectionCard> createState() =>
      _StockCorrectionCardState();
}

class _StockCorrectionCardState extends ConsumerState<StockCorrectionCard> {
  bool _busy = false;
  String? _problem;

  Future<void> _decide(bool approve) async {
    final InventoryCopy copy = widget.copy;
    String? note;
    if (!approve) {
      note = await _askRejectNote(context, copy);
      if (note == null) return;
    }
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      await ref.read(entryCorrectionRepositoryProvider).decide(
            id: widget.request.id,
            approve: approve,
            note: note,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(copy(approve ? 'corr_approved' : 'corr_rejected')),
        ),
      );
      widget.onDecided?.call();
    } on Object catch (e) {
      if (mounted) {
        setState(() => _problem = copy(entryCorrectionFailureKey(e)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final StockCorrectionRequest r = widget.request;
    final InventoryCopy copy = widget.copy;
    final ThemeData theme = Theme.of(context);
    final TpPalette palette = TpPalette.of(context);
    final String locale = Localizations.localeOf(context).toLanguageTag();
    final num d = r.difference;
    final Color tone = d == 0
        ? palette.textSecondary
        : d > 0
            ? palette.ok.base
            : theme.colorScheme.error;
    String loc(String? code, String? name) => <String?>[code, name]
        .whereType<String>()
        .where((String s) => s.isNotEmpty)
        .toSet()
        .join(' · ');
    return TpCard(
      key: Key('inventory.corr.card.${r.id}'),
      padding: const EdgeInsets.all(TpSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  r.itemName ??
                      (r.itemCode == null
                          ? '-'
                          : tpCodeText(context, r.itemCode!)),
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              // Every card in this queue is waiting; the pill speaks only
              // when a request has been decided.
              if (r.status != 'submitted')
                _StatusPill(status: r.status, copy: copy),
            ],
          ),
          if (r.itemCode != null && r.itemName != null)
            Text(
              tpCodeText(context, r.itemCode!),
              style: theme.textTheme.bodySmall,
            ),
          const SizedBox(height: TpSpace.xs),
          Text(
            <String>[
              if (r.site != null) r.site!,
              loc(r.locationCode, r.locationName),
            ].where((String s) => s.isNotEmpty).join(' · '),
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: TpSpace.sm),
          Row(
            children: <Widget>[
              _Figure(label: copy('corr_inSystem'), value: _fmt(r.currentQty)),
              _Figure(
                label: copy('corr_countedShort'),
                value: _fmt(r.proposedQty),
              ),
              _Figure(
                label: copy('corr_difference'),
                value: formatCorrectionDifference(d),
                color: tone,
              ),
            ],
          ),
          if (r.moveQty != null) ...<Widget>[
            const SizedBox(height: TpSpace.xs),
            Text(
              copy('corr_movedLine')
                  .replaceAll('%q', _fmt(r.moveQty!))
                  .replaceAll('%l', loc(r.moveToCode, r.moveToName)),
              key: Key('inventory.corr.move.${r.id}'),
            ),
          ],
          const SizedBox(height: TpSpace.xs),
          Text(
            <String>[
              copy.label('corr_r_', r.reasonCode ?? 'other'),
              if (r.reason != null) r.reason!,
            ].join(': '),
          ),
          if (r.photos.isNotEmpty) ...<Widget>[
            const SizedBox(height: TpSpace.sm),
            InventoryPhotoStrip(
              photos: <String>[
                for (final String p in r.photos) 'tp-storage://tyre-photos/$p',
              ],
              fileNameStem: 'correction_${r.id}',
            ),
          ],
          const SizedBox(height: TpSpace.xs),
          Text(
            <String>[
              copy('corr_by').replaceAll('%n', r.requestedByName ?? '-'),
              if (r.requestedAt != null)
                DateFormat.yMMMd(locale)
                    .add_jm()
                    .format(r.requestedAt!.toLocal()),
            ].join(' · '),
            style: theme.textTheme.bodySmall
                ?.copyWith(color: palette.textSecondary),
          ),
          if (!r.open && r.decidedByName != null)
            Text(
              <String>[
                copy('corr_decidedBy').replaceAll('%n', r.decidedByName!),
                if (r.decisionNote != null) r.decisionNote!,
              ].join(' · '),
              style: theme.textTheme.bodySmall,
            ),
          if (r.open && r.mine)
            Padding(
              padding: const EdgeInsets.only(top: TpSpace.xs),
              child: Text(copy('corr_yours'), style: theme.textTheme.bodySmall),
            ),
          if (_problem != null)
            Padding(
              padding: const EdgeInsets.only(top: TpSpace.sm),
              child: Text(
                _problem!,
                key: Key('inventory.corr.problem.${r.id}'),
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          if (r.decidableBy(canApprove: widget.canApprove)) ...<Widget>[
            const SizedBox(height: TpSpace.sm),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton(
                    key: Key('inventory.corr.reject.${r.id}'),
                    onPressed: _busy ? null : () => unawaited(_decide(false)),
                    child: Text(copy('corr_reject')),
                  ),
                ),
                const SizedBox(width: TpSpace.sm),
                Expanded(
                  child: FilledButton(
                    key: Key('inventory.corr.approve.${r.id}'),
                    onPressed: _busy ? null : () => unawaited(_decide(true)),
                    child: Text(copy('corr_approve')),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

Future<String?> _askRejectNote(BuildContext context, InventoryCopy copy) =>
    showDialog<String>(
      context: context,
      builder: (BuildContext ctx) => _RejectDialog(copy: copy),
    );

/// Owns its text controller, so it is disposed only when the dialog is gone
/// (after its exit animation), never while it still paints.
class _RejectDialog extends StatefulWidget {
  const _RejectDialog({required this.copy});
  final InventoryCopy copy;

  @override
  State<_RejectDialog> createState() => _RejectDialogState();
}

class _RejectDialogState extends State<_RejectDialog> {
  final TextEditingController _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final InventoryCopy copy = widget.copy;
    return AlertDialog(
      title: Text(copy('corr_rejectTitle')),
      content: TextField(
        key: const Key('inventory.corr.rejectNote'),
        controller: _c,
        maxLines: 3,
        maxLength: 1000,
        onChanged: (_) => setState(() {}),
        decoration: tpFieldDecoration(
          context,
          labelText: copy('corr_rejectWhy'),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(copy('corr_cancel')),
        ),
        FilledButton(
          key: const Key('inventory.corr.rejectConfirm'),
          onPressed: _c.text.trim().isEmpty
              ? null
              : () => Navigator.of(context).pop(_c.text.trim()),
          child: Text(copy('corr_reject')),
        ),
      ],
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value, this.color});
  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: <Widget>[
          Text(
            label,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: TpPalette.of(context).textSecondary),
          ),
          Text(
            value,
            textDirection: TextDirection.ltr,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800, color: color),
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status, required this.copy});
  final String status;
  final InventoryCopy copy;

  @override
  Widget build(BuildContext context) {
    final TpPalette p = TpPalette.of(context);
    final TpStatusColors c = switch (status) {
      'approved' => p.ok,
      'rejected' => p.critical,
      'cancelled' => p.neutral,
      _ => p.warning,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: c.soft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        copy.label('corr_s_', status),
        style: TextStyle(color: c.onSoft, fontWeight: FontWeight.w700),
      ),
    );
  }
}

/// An item's corrections: requests still waiting on this phone, then the
/// server's list (open and decided), each with its photos and outcome.
class ItemCorrectionsSection extends ConsumerWidget {
  const ItemCorrectionsSection({
    required this.itemId,
    this.canApprove = false,
    super.key,
  });

  final String itemId;
  final bool canApprove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final InventoryCopy copy = InventoryCopy.of(context);
    final ThemeData theme = Theme.of(context);
    final String? user =
        ref.watch(workspaceContextProvider.select((c) => c?.userId));
    final AsyncValue<List<StockCorrectionRequest>> state =
        ref.watch(itemCorrectionsProvider(itemId));
    return Column(
      key: const Key('inventory.corr.itemSection'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (user != null)
          _PendingHere(userId: user, itemId: itemId, copy: copy),
        state.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(TpSpace.sm),
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          ),
          error: (Object e, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                e is SupabaseFailure && e.isSchemaMismatch
                    ? copy('corr_notSetUp')
                    : copy(entryCorrectionFailureKey(e)),
                key: const Key('inventory.corr.itemError'),
              ),
              TextButton(
                onPressed: () =>
                    ref.invalidate(itemCorrectionsProvider(itemId)),
                child: Text(copy('retry')),
              ),
            ],
          ),
          data: (List<StockCorrectionRequest> rows) => rows.isEmpty
              ? Text(copy('corr_none'), style: theme.textTheme.bodySmall)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    for (final StockCorrectionRequest r in rows)
                      Padding(
                        padding: const EdgeInsets.only(bottom: TpSpace.sm),
                        child: StockCorrectionCard(
                          request: r,
                          copy: copy,
                          canApprove: canApprove,
                          onDecided: () => ref
                            ..invalidate(itemCorrectionsProvider(itemId))
                            ..invalidate(openCorrectionsProvider),
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

/// Requests for this item still on this phone (not yet confirmed).
class _PendingHere extends ConsumerStatefulWidget {
  const _PendingHere({
    required this.userId,
    required this.itemId,
    required this.copy,
  });
  final String userId;
  final String itemId;
  final InventoryCopy copy;

  @override
  ConsumerState<_PendingHere> createState() => _PendingHereState();
}

class _PendingHereState extends ConsumerState<_PendingHere> {
  List<PendingStockCorrection> _rows = const <PendingStockCorrection>[];
  StreamSubscription<void>? _sub;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final StockCorrectionOutbox outbox =
          ref.read(stockCorrectionOutboxProvider);
      _sub ??= outbox.changes.listen((_) => unawaited(_load()));
      final List<PendingStockCorrection> all =
          await outbox.pending(widget.userId);
      if (!mounted) return;
      setState(() {
        _rows = all
            .where(
              (PendingStockCorrection p) => p.draft.itemId == widget.itemId,
            )
            .toList();
      });
    } on Object {
      // Unreadable now; the outbox stays as stored.
    }
  }

  @override
  void dispose() {
    unawaited(_sub?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_rows.isEmpty) return const SizedBox.shrink();
    final InventoryCopy copy = widget.copy;
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final PendingStockCorrection p in _rows)
          Padding(
            key: Key('inventory.corr.pending.${p.clientUuid}'),
            padding: const EdgeInsets.only(bottom: TpSpace.sm),
            child: TpCard(
              padding: const EdgeInsets.all(TpSpace.md),
              child: Row(
                children: <Widget>[
                  Icon(
                    p.refused
                        ? Icons.error_outline_rounded
                        : Icons.cloud_upload_outlined,
                    color: p.refused ? theme.colorScheme.error : null,
                  ),
                  const SizedBox(width: TpSpace.sm),
                  Expanded(
                    child: Text(
                      p.refused
                          ? copy(p.lastError!)
                          : copy('corr_waitingPhone'),
                    ),
                  ),
                  if (p.refused)
                    TextButton(
                      onPressed: () => unawaited(
                        ref
                            .read(stockCorrectionOutboxProvider)
                            .dismissRefused(widget.userId, p.clientUuid),
                      ),
                      child: Text(copy('pi_dismiss')),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

String _fmt(num v) =>
    v == v.roundToDouble() ? v.toInt().toString() : v.toString();
