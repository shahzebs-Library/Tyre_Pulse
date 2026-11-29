/// The "Request correction" sheet for a count line already sent or a stock
/// movement already posted.
///
/// It asks what is wrong and, optionally, the quantity the person believes
/// is right, then records a REQUEST for a different person to decide. The
/// entry itself is never changed from here, so a counter can never quietly
/// overwrite their own count.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tyre_pulse/app/theme/tp_spacing.dart';
import 'package:tyre_pulse/features/inventory/data/entry_correction_repository.dart';
import 'package:tyre_pulse/features/inventory/inventory_providers.dart';
import 'package:tyre_pulse/features/inventory/presentation/inventory_copy.dart';
import 'package:tyre_pulse/features/inventory/presentation/inventory_widgets.dart';

/// Opens the sheet; true when a request was recorded.
Future<bool?> showEntryCorrectionSheet({
  required BuildContext context,
  required EntryCorrectionTarget target,
  required String subject,
  String? targetId,
  String? targetClientUuid,
  num? recordedQty,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (BuildContext context) => EntryCorrectionSheet(
      target: target,
      subject: subject,
      targetId: targetId,
      targetClientUuid: targetClientUuid,
      recordedQty: recordedQty,
    ),
  );
}

class EntryCorrectionSheet extends ConsumerStatefulWidget {
  const EntryCorrectionSheet({
    required this.target,
    required this.subject,
    this.targetId,
    this.targetClientUuid,
    this.recordedQty,
    super.key,
  });

  final EntryCorrectionTarget target;
  final String subject;
  final String? targetId;
  final String? targetClientUuid;
  final num? recordedQty;

  @override
  ConsumerState<EntryCorrectionSheet> createState() =>
      _EntryCorrectionSheetState();
}

class _EntryCorrectionSheetState extends ConsumerState<EntryCorrectionSheet> {
  final TextEditingController _reason = TextEditingController();
  final TextEditingController _qty = TextEditingController();
  bool _sending = false;
  String? _problem;

  // One key per sheet: Send again after a timeout repeats the same request.
  late final String _key = ref.read(inventoryIdFactoryProvider)();

  @override
  void dispose() {
    _reason.dispose();
    _qty.dispose();
    super.dispose();
  }

  Future<void> _send(InventoryCopy copy) async {
    if (_sending) return;
    final String rawQty = _qty.text.trim().replaceAll(',', '.');
    final num? qty = rawQty.isEmpty ? null : num.tryParse(rawQty);
    if (rawQty.isNotEmpty && qty == null) {
      setState(() => _problem = copy('corr_qtyInvalid'));
      return;
    }
    final EntryCorrectionDraft draft = EntryCorrectionDraft(
      target: widget.target,
      targetId: widget.targetId,
      targetClientUuid: widget.targetClientUuid,
      reason: _reason.text,
      proposedQty: qty,
    );
    final String? invalid = draft.validate();
    if (invalid != null) {
      setState(() => _problem = copy(invalid));
      return;
    }
    setState(() {
      _sending = true;
      _problem = null;
    });
    try {
      final EntryCorrectionOutcome out = await ref
          .read(entryCorrectionRepositoryProvider)
          .request(draft, clientUuid: _key);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            out.replayed ? copy('corr_alreadySent') : copy('corr_sent'),
          ),
        ),
      );
      Navigator.of(context).pop(true);
    } on Object catch (error) {
      if (mounted) {
        setState(() => _problem = copy(entryCorrectionFailureKey(error)));
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final InventoryCopy copy = InventoryCopy.of(context);
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(TpSpace.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(copy('corr_title'), style: theme.textTheme.titleMedium),
            const SizedBox(height: TpSpace.xs),
            Text(widget.subject, style: theme.textTheme.bodyMedium),
            if (widget.recordedQty != null)
              Text(
                copy('corr_recorded')
                    .replaceAll('%n', _fmt(widget.recordedQty!)),
                style: theme.textTheme.bodySmall,
              ),
            const SizedBox(height: TpSpace.sm),
            Text(copy('corr_note'), style: theme.textTheme.bodySmall),
            const SizedBox(height: TpSpace.md),
            TextField(
              key: const Key('inventory.corr.reason'),
              controller: _reason,
              maxLines: 3,
              maxLength: 1000,
              decoration: InputDecoration(labelText: copy('corr_reason')),
            ),
            TextField(
              key: const Key('inventory.corr.qty'),
              controller: _qty,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: copy('corr_qty')),
            ),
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

String _fmt(num v) =>
    v == v.roundToDouble() ? v.toInt().toString() : v.toString();
