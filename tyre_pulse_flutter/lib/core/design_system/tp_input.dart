/// Text entry.
///
/// The label sits ABOVE the field rather than floating inside it. Two reasons,
/// both field reasons: a floating label is small and low contrast at the moment
/// it matters most, and a label that moves when focus arrives is one more thing
/// to read in the sun. It also keeps the label readable under a right-to-left
/// locale without any special handling.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tyre_pulse/app/localization/tp_localizations.dart';
import 'package:tyre_pulse/app/theme/tp_colors.dart';
import 'package:tyre_pulse/app/theme/tp_spacing.dart';
import 'package:tyre_pulse/core/design_system/tp_number_field.dart';
import 'package:tyre_pulse/core/design_system/tp_number_input_mode.dart';

/// A labelled text field.
class TpInput extends StatelessWidget {
  const TpInput({
    required this.label,
    this.controller,
    this.hint,
    this.errorText,
    this.helperText,
    this.isRequired = false,
    this.enabled = true,
    this.obscureText = false,
    this.maxLines = 1,
    this.maxLength,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.prefixIcon,
    this.suffix,
    this.textStyle,
    this.autofocus = false,
    this.onChanged,
    this.onSubmitted,
    this.textDirection,
    this.useNumberPad = false,
    this.padUnit,
    this.searchPad,
    this.padButtonOnlyWhenEmpty = false,
    super.key,
  }) : assert(
          !(useNumberPad || searchPad != null) ||
              (controller != null && !obscureText),
          'A number pad field needs a controller and visible text.',
        );

  final String label;
  final TextEditingController? controller;
  final String? hint;

  /// Non-null puts the field into its error appearance and shows the message.
  final String? errorText;

  final String? helperText;
  final bool isRequired;
  final bool enabled;
  final bool obscureText;
  final int maxLines;
  final int? maxLength;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final List<TextInputFormatter>? inputFormatters;
  final IconData? prefixIcon;
  final Widget? suffix;
  final TextStyle? textStyle;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// Forces the typed value's direction, e.g. left-to-right for plate and
  /// chassis codes on an Arabic screen. Null keeps the ambient direction.
  final TextDirection? textDirection;

  /// A number field: opens the in-app number pad (or the numeric keyboard,
  /// per the person's choice). [keyboardType] decides whether a decimal point
  /// is offered. See [TpNumberField].
  final bool useNumberPad;

  /// The unit shown beside the value on the number pad.
  final String? padUnit;

  /// A field where a code is typed (an asset number, a tyre serial, a part
  /// number): offers the number pad as [TpSearchPad] says.
  final TpSearchPad? searchPad;

  /// See [TpNumberField.padButtonOnlyWhenEmpty]; for narrow fields in a row.
  final bool padButtonOnlyWhenEmpty;

  @override
  Widget build(BuildContext context) {
    final TpPalette palette = TpPalette.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final bool hasError = errorText != null;

    OutlineInputBorder borderWith(Color color, double width) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(TpRadius.md),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    final InputDecoration decoration = InputDecoration(
      hintText: hint,
      // A placeholder is a prompt, not the value: cap its size so a
      // large value style (the meter reading) does not turn
      // "Enter the reading" into "Enter the readi...".
      hintMaxLines: 1,
      hintStyle: (textStyle ?? text.bodyLarge)?.copyWith(
        fontSize: _hintSize(textStyle ?? text.bodyLarge),
        fontWeight: FontWeight.w500,
        color: palette.textMuted,
      ),
      errorText: errorText,
      helperText: helperText,
      helperMaxLines: 3,
      errorMaxLines: 3,
      filled: true,
      fillColor: enabled ? palette.surface : palette.surfaceAlt,
      prefixIcon:
          prefixIcon == null ? null : Icon(prefixIcon, size: TpSizing.iconMd),
      suffixIcon: suffix,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: TpSpace.lg,
        vertical: TpSpace.md,
      ),
      enabledBorder: borderWith(
        hasError
            ? palette.critical.base
            // 3:1 identifying boundary for a control (WCAG 1.4.11).
            : palette.controlBorder,
        TpBorderWidth.hairline,
      ),
      focusedBorder: borderWith(palette.focus, TpBorderWidth.strong),
      errorBorder: borderWith(
        palette.critical.base,
        TpBorderWidth.hairline,
      ),
      focusedErrorBorder: borderWith(
        palette.critical.base,
        TpBorderWidth.strong,
      ),
      disabledBorder: borderWith(palette.border, TpBorderWidth.hairline),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          children: <Widget>[
            Flexible(child: Text(label, style: text.labelMedium)),
            if (isRequired) ...<Widget>[
              const SizedBox(width: TpSpace.xs),
              // A quiet hint until the field is in error (the form shows
              // errorText once it is submitted or validated): red before
              // anyone has typed reads as a fault that does not exist yet.
              Text(
                l10n.fieldRequired,
                style: text.labelSmall?.copyWith(
                  color:
                      hasError ? palette.critical.base : palette.textSecondary,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: TpSpace.xs),
        if (useNumberPad || searchPad != null)
          TpNumberField(
            controller: controller,
            padLabel: label,
            padUnit: padUnit,
            search: searchPad,
            padButtonOnlyWhenEmpty: padButtonOnlyWhenEmpty,
            keyboardType: keyboardType,
            textCapitalization: textCapitalization,
            inputFormatters: inputFormatters,
            maxLength: maxLength,
            enabled: enabled,
            autofocus: autofocus,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            textInputAction: textInputAction,
            textDirection: textDirection,
            style: textStyle ?? text.bodyLarge,
            decoration: decoration,
          )
        else
          TextField(
            controller: controller,
            enabled: enabled,
            obscureText: obscureText,
            maxLines: obscureText ? 1 : maxLines,
            maxLength: maxLength,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            textCapitalization: textCapitalization,
            inputFormatters: inputFormatters,
            autofocus: autofocus,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            textDirection: textDirection,
            style: textStyle ?? text.bodyLarge,
            decoration: decoration,
          ),
      ],
    );
  }

  static double _hintSize(TextStyle? style) {
    final double size = style?.fontSize ?? 16;
    return size > 18 ? 18 : size;
  }
}

/// The [TpInput] field look (filled surface, rounded outline that reaches
/// 3:1, focus ring) for a raw [TextField] that cannot be a [TpInput]: a
/// scan field, an autocomplete, a field inside a dialog. Use this rather
/// than the theme's default underline, so every field on a screen looks the
/// same (owner rule 2026-11-29: one field style).
InputDecoration tpFieldDecoration(
  BuildContext context, {
  String? labelText,
  String? hintText,
  Widget? prefixIcon,
  Widget? suffixIcon,
  String? errorText,
  String? helperText,
  bool enabled = true,
}) {
  final TpPalette palette = TpPalette.of(context);
  OutlineInputBorder borderWith(Color color, double width) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(TpRadius.md),
        borderSide: BorderSide(color: color, width: width),
      );
  return InputDecoration(
    labelText: labelText,
    hintText: hintText,
    hintMaxLines: 1,
    hintStyle: TextStyle(color: palette.textMuted),
    errorText: errorText,
    helperText: helperText,
    helperMaxLines: 3,
    errorMaxLines: 3,
    filled: true,
    fillColor: enabled ? palette.surface : palette.surfaceAlt,
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    contentPadding: const EdgeInsets.symmetric(
      horizontal: TpSpace.lg,
      vertical: TpSpace.md,
    ),
    enabledBorder: borderWith(palette.controlBorder, TpBorderWidth.hairline),
    focusedBorder: borderWith(palette.focus, TpBorderWidth.strong),
    errorBorder: borderWith(palette.critical.base, TpBorderWidth.hairline),
    focusedErrorBorder: borderWith(palette.critical.base, TpBorderWidth.strong),
    disabledBorder: borderWith(palette.border, TpBorderWidth.hairline),
  );
}
