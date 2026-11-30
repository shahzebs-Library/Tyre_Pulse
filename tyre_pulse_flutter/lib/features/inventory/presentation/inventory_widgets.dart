/// Shared pieces for the inventory screens: the scan input that accepts a
/// Bluetooth HID (keyboard-wedge) scanner, a camera scan, or typing; a big
/// glove-friendly quantity stepper; and the failure renderer that tells a
/// missing server object apart from a real error.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tyre_pulse/app/theme/tp_colors.dart';
import 'package:tyre_pulse/app/theme/tp_spacing.dart';
import 'package:tyre_pulse/core/design_system/design_system.dart';
import 'package:tyre_pulse/core/errors/app_error.dart';
import 'package:tyre_pulse/core/network/supabase_error_mapper.dart';
import 'package:tyre_pulse/features/inspections/presentation/widgets/inspection_photo_viewer.dart'
    show InspectionFindingPhoto;
import 'package:tyre_pulse/features/inventory/presentation/inventory_copy.dart';
import 'package:tyre_pulse/features/scanning/presentation/asset_camera_scanner_dialog.dart';

/// Minimum touch target for gloved hands. Above Material's 48dp.
const double inventoryTouchTarget = 56;

/// The one scan entry point.
///
/// A wedge scanner "types" into whichever field has focus and ends with Enter,
/// so this field keeps focus (it re-requests it after every submit) and
/// submits on Enter. The camera button and manual typing feed the same
/// [onScan], so all three paths behave identically.
class InventoryScanField extends StatefulWidget {
  const InventoryScanField({
    required this.onScan,
    required this.hint,
    required this.copy,
    this.autofocus = true,
    super.key,
  });

  final ValueChanged<String> onScan;
  final String hint;
  final InventoryCopy copy;
  final bool autofocus;

  @override
  State<InventoryScanField> createState() => _InventoryScanFieldState();
}

class _InventoryScanFieldState extends State<InventoryScanField> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode(debugLabel: 'inventory.scan');

  void _submit(String value) {
    final String text = value.trim();
    _controller.clear();
    if (text.isNotEmpty) widget.onScan(text);
    // Keep focus so the next wedge burst lands here, not in another field.
    if (mounted) _focus.requestFocus();
  }

  Future<void> _camera() async {
    final String? code = await showAssetCameraScanner(context);
    if (code != null && code.trim().isNotEmpty) _submit(code);
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: TpNumberField(
            key: const Key('inventory.scan.field'),
            // Labels, serials and part numbers carry letters: the keyboard
            // comes first and the pad is one tap away. A wedge scanner types
            // straight into the focused field.
            search: TpSearchPad.mixed,
            controller: _controller,
            focusNode: _focus,
            autofocus: widget.autofocus,
            textInputAction: TextInputAction.done,
            // Wedge scanners send printable ASCII; block line breaks so a CR
            // never ends up inside the code.
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.deny(RegExp(r'[\r\n\t]')),
            ],
            onSubmitted: _submit,
            decoration: tpFieldDecoration(
              context,
              prefixIcon: const Icon(Icons.qr_code_2_rounded),
              hintText: widget.hint,
            ),
          ),
        ),
        const SizedBox(width: TpSpace.sm),
        SizedBox(
          width: inventoryTouchTarget,
          height: inventoryTouchTarget,
          child: IconButton.filled(
            key: const Key('inventory.scan.camera'),
            tooltip: widget.copy('scanCamera'),
            onPressed: () => unawaited(_camera()),
            icon: const Icon(Icons.photo_camera_outlined),
          ),
        ),
      ],
    );
  }
}

/// A large quantity stepper: -10, -1, the value, +1, +10. Never goes below 0.
class InventoryQtyStepper extends StatelessWidget {
  const InventoryQtyStepper({
    required this.value,
    required this.onChanged,
    required this.copy,
    super.key,
  });

  final num? value;
  final ValueChanged<num> onChanged;
  final InventoryCopy copy;

  void _bump(num delta) {
    final num next = (value ?? 0) + delta;
    unawaited(HapticFeedback.selectionClick());
    onChanged(next < 0 ? 0 : next);
  }

  // At least a touch target, growing with the text so "+10" never clips at
  // large text sizes. The label is always laid out left to right, so "-10"
  // reads as minus ten in Arabic and Urdu instead of "10-".
  Widget _button(String label, num delta, String key) => ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: inventoryTouchTarget,
          minHeight: inventoryTouchTarget,
        ),
        child: OutlinedButton(
          key: Key(key),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            minimumSize: const Size(inventoryTouchTarget, inventoryTouchTarget),
          ),
          onPressed: () => _bump(delta),
          child: Text(label, textDirection: TextDirection.ltr),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        _button('-10', -10, 'inventory.qty.minus10'),
        _button('-1', -1, 'inventory.qty.minus1'),
        Expanded(
          child: Text(
            value == null ? '-' : '$value',
            key: const Key('inventory.qty.value'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ),
        _button('+1', 1, 'inventory.qty.plus1'),
        _button('+10', 10, 'inventory.qty.plus10'),
      ],
    );
  }
}

/// Renders a load failure. A missing server object (the `inv_*` migrations
/// are not applied yet) is NOT an error the user can retry and NOT an empty
/// list: it is "not set up yet", and it says so.
class InventoryFailureView extends StatelessWidget {
  const InventoryFailureView({
    required this.error,
    required this.copy,
    this.onRetry,
    super.key,
  });

  final Object error;
  final InventoryCopy copy;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final Object e = error;
    if (e is SupabaseFailure && e.isSchemaMismatch) {
      return TpNotConfiguredState(
        key: const Key('inventory.notProvisioned'),
        title: copy('notProvisionedTitle'),
        detail: copy('notProvisionedBody'),
      );
    }
    final AppError appError = switch (e) {
      final SupabaseFailure failure => failure.error,
      final AppError appError => appError,
      _ => AppError(
          kind: AppErrorKind.unknown,
          message: copy('loadFailed'),
          cause: e,
          isRetryable: true,
        ),
    };
    return TpErrorState(error: appError, onRetry: onRetry);
  }
}

/// The photos on a count line or a delivery note, as real thumbnails.
///
/// Each entry is either a stored reference (`tp-storage://...`, signed on
/// demand under the person's own Storage RLS) or a local file still waiting
/// on this phone to be uploaded. A tap opens the photo full screen. A photo
/// that cannot be shown says so in words, never as a blank box.
class InventoryPhotoStrip extends StatelessWidget {
  const InventoryPhotoStrip({
    required this.photos,
    required this.fileNameStem,
    this.size = 56,
    super.key,
  });

  final List<String> photos;
  final String fileNameStem;
  final double size;

  @override
  Widget build(BuildContext context) {
    final List<String> shown = <String>[
      for (final String p in photos)
        if (p.trim().isNotEmpty) p.trim(),
    ];
    if (shown.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: TpSpace.sm,
      runSpacing: TpSpace.sm,
      children: <Widget>[
        for (int i = 0; i < shown.length; i++)
          InspectionFindingPhoto(
            key: Key('inventory.photo.$i'),
            value: shown[i],
            fileNameStem: '${fileNameStem}_${i + 1}',
            size: size,
          ),
      ],
    );
  }
}

/// The section heading every inventory screen uses: bold title, optional
/// action on the trailing edge (it drops under the title when both do not
/// fit, so a long Arabic label never overflows).
class InventorySectionHeader extends StatelessWidget {
  const InventorySectionHeader({
    required this.title,
    this.action,
    this.first = false,
    super.key,
  });

  final String title;
  final Widget? action;

  /// The first section on a screen sits closer to the top.
  final bool first;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        top: first ? 0 : TpSpace.lg,
        bottom: TpSpace.sm,
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        runSpacing: TpSpace.xs,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(
              title,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}

/// One list item on an inventory screen: its own card with a small gap
/// under it, the title, short secondary lines with small gaps between them,
/// an optional trailing value (a quantity) and an optional status that is
/// shown only when it needs action or is good news (owner rule 2026-11-29).
class InventoryListCard extends StatelessWidget {
  const InventoryListCard({
    required this.title,
    this.details = const <String>[],
    this.trailing,
    this.status,
    this.footer,
    this.onTap,
    super.key,
  });

  final String title;

  /// Secondary lines; blank ones are skipped.
  final List<String> details;

  /// A value on the trailing edge, usually a quantity.
  final Widget? trailing;

  /// A [TpStatusChip], only when the state needs action or is good news.
  final Widget? status;

  /// Extra content under the text (photos, an action).
  final Widget? footer;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final TpPalette palette = TpPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final List<String> lines = <String>[
      for (final String d in details)
        if (d.trim().isNotEmpty) d.trim(),
    ];
    return TpCard(
      margin: const EdgeInsets.only(bottom: TpSpace.sm),
      padding: const EdgeInsets.all(TpSpace.md),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: text.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    for (final String line in lines) ...<Widget>[
                      const SizedBox(height: TpSpace.xs),
                      Text(
                        line,
                        style: text.bodySmall
                            ?.copyWith(color: palette.textSecondary),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...<Widget>[
                const SizedBox(width: TpSpace.sm),
                trailing!,
              ],
            ],
          ),
          if (status != null) ...<Widget>[
            const SizedBox(height: TpSpace.sm),
            Align(alignment: AlignmentDirectional.centerStart, child: status),
          ],
          if (footer != null) ...<Widget>[
            const SizedBox(height: TpSpace.sm),
            footer!,
          ],
        ],
      ),
    );
  }
}

/// A quantity on the trailing edge of an [InventoryListCard]: the number
/// large, the unit / label small under it.
class InventoryQtyValue extends StatelessWidget {
  const InventoryQtyValue({required this.value, this.label, super.key});

  final String value;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Text(
          value,
          style: text.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          ),
        ),
        if (label != null && label!.isNotEmpty)
          Text(
            label!,
            style: text.bodySmall
                ?.copyWith(color: TpPalette.of(context).textSecondary),
          ),
      ],
    );
  }
}
