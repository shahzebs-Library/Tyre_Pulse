/// The search field.
///
/// Owns a controller when the caller does not supply one, and DISPOSES only the
/// one it created. Disposing a controller the caller owns is how a search box
/// starts throwing "used after being disposed" on the second visit to a screen.
/// Spec section 55 lists controller disposal as a device-support requirement,
/// not a tidiness one.
///
/// DEBOUNCING IS NOT DONE HERE. It belongs to the caller, because only the
/// caller knows whether its query hits the local database (cheap, no debounce
/// needed) or the network (expensive). The production web application shipped a
/// grid that issued one query PER KEYSTROKE against eleven thousand rows; the
/// fix was at the call site.
library;

import 'package:flutter/material.dart';
import 'package:tyre_pulse/app/localization/tp_localizations.dart';
import 'package:tyre_pulse/app/theme/tp_colors.dart';
import 'package:tyre_pulse/app/theme/tp_spacing.dart';
import 'package:tyre_pulse/core/design_system/tp_number_field.dart';
import 'package:tyre_pulse/core/design_system/tp_number_input_mode.dart';

class TpSearchField extends StatefulWidget {
  const TpSearchField({
    this.controller,
    this.hint,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
    this.enabled = true,
    this.pad,
    super.key,
  });

  final TextEditingController? controller;
  final String? hint;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;
  final bool enabled;

  /// Set on a search where codes are typed, to offer the number pad on
  /// phones and tablets. See [TpSearchPad]. Null: an ordinary search box.
  final TpSearchPad? pad;

  @override
  State<TpSearchField> createState() => _TpSearchFieldState();
}

class _TpSearchFieldState extends State<TpSearchField> {
  TextEditingController? _owned;

  TextEditingController get _controller {
    final TextEditingController? provided = widget.controller;
    if (provided != null) return provided;
    return _owned ??= TextEditingController();
  }

  @override
  void dispose() {
    _owned?.dispose();
    super.dispose();
  }

  void _handleChanged(String value) {
    // Rebuild so the clear button appears or disappears. Cheap: this widget
    // has no children beyond the field itself.
    setState(() {});
    widget.onChanged?.call(value);
  }

  void _clear() {
    _controller.clear();
    setState(() {});
    widget.onChanged?.call('');
  }

  @override
  Widget build(BuildContext context) {
    final TpPalette palette = TpPalette.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool hasText = _controller.text.isNotEmpty;

    final InputDecoration decoration = InputDecoration(
      hintText: widget.hint ?? l10n.searchHint,
      // One line, a step smaller than the typed text: a long hint such as
      // "Search asset, reference, site or location" must fit a 360 dp
      // phone instead of ending in an ellipsis.
      hintMaxLines: 1,
      hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: palette.textMuted,
          ),
      filled: true,
      fillColor: palette.surface,
      prefixIcon: const Icon(Icons.search, size: TpSizing.iconMd),
      suffixIcon: hasText
          ? IconButton(
              icon: const Icon(Icons.close, size: TpSizing.iconMd),
              tooltip: l10n.actionClear,
              onPressed: _clear,
            )
          : null,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: TpSpace.lg,
        vertical: TpSpace.md,
      ),
      // controlBorder: the field's outline must reach 3:1 (WCAG 1.4.11);
      // borderStrong is 1.6:1 on white and read as no field at all.
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(TpRadius.md),
        borderSide: BorderSide(
          color: palette.controlBorder,
          width: TpBorderWidth.hairline,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(TpRadius.md),
        borderSide: BorderSide(
          color: palette.focus,
          width: TpBorderWidth.strong,
        ),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(TpRadius.md),
        borderSide: BorderSide(
          color: palette.border,
          width: TpBorderWidth.hairline,
        ),
      ),
    );
    final TextStyle? style = Theme.of(context).textTheme.bodyLarge;
    final TpSearchPad? pad = widget.pad;

    if (pad != null) {
      return TpNumberField(
        controller: _controller,
        search: pad,
        padLabel: widget.hint ?? l10n.searchHint,
        enabled: widget.enabled,
        autofocus: widget.autofocus,
        textInputAction: TextInputAction.search,
        onChanged: _handleChanged,
        onSubmitted: widget.onSubmitted,
        style: style,
        decoration: decoration,
      );
    }
    return TextField(
      controller: _controller,
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      textInputAction: TextInputAction.search,
      onChanged: _handleChanged,
      onSubmitted: widget.onSubmitted,
      style: style,
      decoration: decoration,
    );
  }
}
