/// The in-app number pad: a bottom sheet with large keys.
///
/// Open it through [TpNumberPad.show]; screens never call it directly, they
/// use `TpNumberField` (or `TpInput(useNumberPad: true)`), which owns the
/// field rules (formatters, length, onChanged).
///
/// The pad edits nothing itself: every key goes back to the field, which
/// applies its own rules, and the pad shows whatever the field's controller
/// then holds. A blank field stays blank.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tyre_pulse/app/localization/tp_localizations.dart';
import 'package:tyre_pulse/app/theme/tp_colors.dart';
import 'package:tyre_pulse/app/theme/tp_spacing.dart';
import 'package:tyre_pulse/core/design_system/tp_button.dart';

/// One press on the pad (or on a hardware keyboard while the pad is open).
@immutable
sealed class TpPadKey {
  const TpPadKey();
}

final class TpPadDigit extends TpPadKey {
  const TpPadDigit(this.digit) : assert(digit >= 0 && digit <= 9, 'one digit');
  final int digit;
}

final class TpPadDecimalPoint extends TpPadKey {
  const TpPadDecimalPoint();
}

final class TpPadBackspace extends TpPadKey {
  const TpPadBackspace();
}

/// A character typed into a search box: the hyphen key, or anything a
/// hardware keyboard types there.
final class TpPadText extends TpPadKey {
  const TpPadText(this.text);
  final String text;
}

/// The minus key of a signed number field: adds or removes the leading minus.
final class TpPadSign extends TpPadKey {
  const TpPadSign();
}

/// The Delete key of a hardware keyboard: removes what follows the caret.
final class TpPadForwardDelete extends TpPadKey {
  const TpPadForwardDelete();
}

/// Where an arrow, Home or End key takes the caret.
enum TpPadCaretMove { back, forward, start, end }

/// A caret movement from a hardware keyboard. [extend] (Shift held) selects.
final class TpPadMove extends TpPadKey {
  const TpPadMove(this.move, {this.extend = false});
  final TpPadCaretMove move;
  final bool extend;
}

final class TpPadClear extends TpPadKey {
  const TpPadClear();
}

/// The value after pressing [key] on [value].
///
/// Keys act where the field's caret is, or replace the selected range, as
/// they would from a keyboard; without a valid selection they act at the end
/// of the text. A decimal point is added only when [decimal] is true and
/// there is none yet, and a minus sign only when [signed] is true. The
/// field's [formatters] run on every change of text, exactly as they would for
/// typed input. Moving the caret changes no text. The value is only ever
/// text: leading zeros are kept and nothing is parsed.
TextEditingValue tpNumberPadEdit(
  TextEditingValue value,
  TpPadKey key, {
  required bool decimal,
  bool signed = false,
  List<TextInputFormatter> formatters = const <TextInputFormatter>[],
}) {
  final String text = value.text;
  final TextSelection selection = value.selection;
  final bool valid = selection.isValid && selection.end <= text.length;
  final int start = valid ? selection.start : text.length;
  final int end = valid ? selection.end : text.length;
  final bool hasRange = start != end;

  String replaced(int from, int to, String insert) =>
      text.replaceRange(from, to, insert);

  String next;
  int cursor;
  switch (key) {
    case TpPadDigit(:final int digit):
      next = replaced(start, end, '$digit');
      cursor = start + 1;
    case TpPadDecimalPoint():
      if (!decimal) return value;
      // A comma or the Arabic decimal mark already counts as the point.
      if (replaced(start, end, '').contains(RegExp('[.,\u066B]'))) {
        return value;
      }
      next = replaced(start, end, '.');
      cursor = start + 1;
    case TpPadText(text: final String typed):
      next = replaced(start, end, typed);
      cursor = start + typed.length;
    case TpPadSign():
      if (!signed) return value;
      final bool negative = text.startsWith('-');
      next = negative ? text.substring(1) : '-$text';
      cursor = negative ? (end > 0 ? end - 1 : 0) : end + 1;
    case TpPadBackspace():
      if (!hasRange && start == 0) return value;
      cursor = hasRange ? start : start - 1;
      next = replaced(cursor, end, '');
    case TpPadForwardDelete():
      if (!hasRange && start == text.length) return value;
      cursor = start;
      next = replaced(start, hasRange ? end : start + 1, '');
    case TpPadClear():
      if (text.isEmpty) return value;
      next = '';
      cursor = 0;
    case TpPadMove(:final TpPadCaretMove move, :final bool extend):
      final int extent = valid ? selection.extentOffset : text.length;
      // An arrow on a selection (without Shift) drops to that side of it.
      final bool collapsing = hasRange && !extend;
      final int target = switch (move) {
        TpPadCaretMove.back =>
          collapsing ? start : (extent > 0 ? extent - 1 : 0),
        TpPadCaretMove.forward =>
          collapsing ? end : (extent < text.length ? extent + 1 : extent),
        TpPadCaretMove.start => 0,
        TpPadCaretMove.end => text.length,
      };
      return value.copyWith(
        selection: extend
            ? TextSelection(
                baseOffset: valid ? selection.baseOffset : text.length,
                extentOffset: target,
              )
            : TextSelection.collapsed(offset: target),
      );
  }

  TextEditingValue result = TextEditingValue(
    text: next,
    selection: TextSelection.collapsed(offset: cursor),
  );
  for (final TextInputFormatter formatter in formatters) {
    result = formatter.formatEditUpdate(value, result);
  }
  return result;
}

/// How the pad was closed. A dismissal (back, tap outside) resolves to null.
enum TpNumberPadResult {
  /// The "Done" button.
  done,

  /// The "Keyboard" button: switch to the system keyboard.
  keyboard,
}

/// Stable targets for tests.
abstract final class TpNumberPadKeys {
  static const ValueKey<String> sheet = ValueKey<String>('numberPad.sheet');
  static const ValueKey<String> value = ValueKey<String>('numberPad.value');
  static const ValueKey<String> caret = ValueKey<String>('numberPad.caret');
  static const ValueKey<String> decimal = ValueKey<String>('numberPad.decimal');
  static const ValueKey<String> backspace =
      ValueKey<String>('numberPad.backspace');
  static const ValueKey<String> done = ValueKey<String>('numberPad.done');
  static const ValueKey<String> keyboard =
      ValueKey<String>('numberPad.keyboard');
  static const ValueKey<String> hyphen = ValueKey<String>('numberPad.hyphen');
  static const ValueKey<String> sign = ValueKey<String>('numberPad.sign');

  static ValueKey<String> digit(int d) => ValueKey<String>('numberPad.d$d');
}

/// The smallest height of a key.
const double tpNumberPadKeyHeight = 60;

/// The smallest height of a key on the shorter search pad.
const double tpSearchPadKeyHeight = TpSizing.minTouchTarget;

abstract final class TpNumberPad {
  /// Shows the pad above everything (tab bar, dialogs, other sheets).
  ///
  /// [onRoute] receives the sheet's route, so the owner of the field can
  /// close the pad if the field goes away while it is open.
  static Future<TpNumberPadResult?> show({
    required BuildContext context,
    required TextEditingController controller,
    required String label,
    required bool decimal,
    required ValueChanged<TpPadKey> onKey,
    String? unit,
    bool signed = false,
    bool search = false,
    ValueChanged<Route<Object?>>? onRoute,
  }) {
    final TpPalette palette = TpPalette.of(context);
    return showModalBottomSheet<TpNumberPadResult>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: palette.surface,
      // A search is not dimmed: its results update behind the pad.
      barrierColor: search ? Colors.transparent : palette.overlay,
      // Without the dimming, a shadow separates the sheet from the screen.
      elevation: search ? 16 : null,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(TpRadius.xl)),
      ),
      builder: (BuildContext sheetContext) {
        final ModalRoute<Object?>? route = ModalRoute.of(sheetContext);
        if (route != null) onRoute?.call(route);
        return _NumberPadSheet(
          controller: controller,
          label: label,
          unit: unit,
          decimal: decimal,
          signed: signed,
          search: search,
          onKey: onKey,
        );
      },
    );
  }
}

class _NumberPadSheet extends StatelessWidget {
  const _NumberPadSheet({
    required this.controller,
    required this.label,
    required this.decimal,
    required this.onKey,
    required this.signed,
    required this.search,
    this.unit,
  });

  final TextEditingController controller;
  final String label;
  final String? unit;
  final bool decimal;
  final bool signed;

  /// A search or code: the pad has a hyphen, and a hardware keyboard may
  /// type any character.
  final bool search;
  final ValueChanged<TpPadKey> onKey;

  void _press(TpPadKey key) {
    unawaited(HapticFeedback.selectionClick());
    onKey(key);
  }

  /// In a one-line field Up and Down go to the start and the end.
  static final Map<LogicalKeyboardKey, TpPadCaretMove> _caretMoves =
      <LogicalKeyboardKey, TpPadCaretMove>{
    LogicalKeyboardKey.arrowLeft: TpPadCaretMove.back,
    LogicalKeyboardKey.arrowRight: TpPadCaretMove.forward,
    LogicalKeyboardKey.arrowUp: TpPadCaretMove.start,
    LogicalKeyboardKey.arrowDown: TpPadCaretMove.end,
    LogicalKeyboardKey.home: TpPadCaretMove.start,
    LogicalKeyboardKey.end: TpPadCaretMove.end,
  };

  static void _close(BuildContext context, TpNumberPadResult result) =>
      Navigator.of(context).pop(result);

  /// A hardware (Bluetooth or USB) keyboard keeps working while the pad is
  /// open.
  KeyEventResult _onHardwareKey(
    BuildContext context,
    FocusNode node,
    KeyEvent event,
  ) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final LogicalKeyboardKey logical = event.logicalKey;
    if (logical == LogicalKeyboardKey.backspace) {
      onKey(const TpPadBackspace());
      return KeyEventResult.handled;
    }
    if (logical == LogicalKeyboardKey.delete) {
      onKey(const TpPadForwardDelete());
      return KeyEventResult.handled;
    }
    final TpPadCaretMove? move = _caretMoves[logical];
    if (move != null) {
      // With a button focused, the arrows move between the buttons instead.
      if (!node.hasPrimaryFocus) return KeyEventResult.ignored;
      onKey(
        TpPadMove(move, extend: HardwareKeyboard.instance.isShiftPressed),
      );
      return KeyEventResult.handled;
    }
    if (logical == LogicalKeyboardKey.enter ||
        logical == LogicalKeyboardKey.numpadEnter) {
      // With a button focused, Enter presses that button instead.
      if (!node.hasPrimaryFocus) return KeyEventResult.ignored;
      _close(context, TpNumberPadResult.done);
      return KeyEventResult.handled;
    }
    final String? character = event.character;
    if (search) {
      // Any printable character, but never a shortcut or a control code.
      final bool shortcut = HardwareKeyboard.instance.isControlPressed ||
          HardwareKeyboard.instance.isMetaPressed;
      if (shortcut ||
          character == null ||
          character.isEmpty ||
          character.codeUnitAt(0) < 0x20 ||
          character.codeUnitAt(0) == 0x7F) {
        return KeyEventResult.ignored;
      }
      // With a button focused, Space presses it.
      if (character == ' ' && !node.hasPrimaryFocus) {
        return KeyEventResult.ignored;
      }
      onKey(TpPadText(character));
      return KeyEventResult.handled;
    }
    if (character == '-' && signed) {
      onKey(const TpPadSign());
      return KeyEventResult.handled;
    }
    if (character == '.' ||
        character == ',' ||
        logical == LogicalKeyboardKey.numpadDecimal) {
      onKey(const TpPadDecimalPoint());
      return KeyEventResult.handled;
    }
    final int? digit = character == null || character.length != 1
        ? null
        : int.tryParse(character);
    if (digit != null) {
      onKey(TpPadDigit(digit));
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final TpPalette palette = TpPalette.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    // A search pad stays low so the results behind it show.
    final double keyHeight =
        search ? tpSearchPadKeyHeight : tpNumberPadKeyHeight;
    final Widget keyboardButton = OutlinedButton.icon(
      key: TpNumberPadKeys.keyboard,
      style: OutlinedButton.styleFrom(
        foregroundColor: palette.text,
        side: BorderSide(color: palette.controlBorder),
        minimumSize: const Size(
          TpSizing.minTouchTarget,
          TpSizing.minTouchTarget,
        ),
      ),
      onPressed: () => _close(context, TpNumberPadResult.keyboard),
      icon: const Icon(Icons.keyboard_outlined),
      label: Text(l10n.numberPadKeyboard),
    );

    Widget digit(int d) => Expanded(
          child: _PadKey(
            height: keyHeight,
            key: TpNumberPadKeys.digit(d),
            semanticLabel: '$d',
            onTap: () => _press(TpPadDigit(d)),
            child: Text('$d'),
          ),
        );
    const SizedBox gap = SizedBox(width: TpSpace.sm, height: TpSpace.sm);
    // Beside 0: a hyphen for codes, a decimal point where the field takes
    // one; otherwise an empty space, so 0 keeps its usual place.
    final Widget corner;
    if (search) {
      corner = _PadKey(
        height: keyHeight,
        key: TpNumberPadKeys.hyphen,
        semanticLabel: l10n.numberPadHyphen,
        onTap: () => _press(const TpPadText('-')),
        child: const Text('-'),
      );
    } else if (decimal) {
      corner = _PadKey(
        height: keyHeight,
        key: TpNumberPadKeys.decimal,
        semanticLabel: l10n.numberPadDecimalPoint,
        onTap: () => _press(const TpPadDecimalPoint()),
        child: const Text('.'),
      );
    } else {
      corner = SizedBox(height: keyHeight);
    }

    // The pad belongs to its field: a tap on it must not count as a tap
    // outside the text field (which would drop the pad's focus).
    return TextFieldTapRegion(
      child: Focus(
        autofocus: true,
        onKeyEvent: (FocusNode node, KeyEvent event) =>
            _onHardwareKey(context, node, event),
        child: SafeArea(
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: SingleChildScrollView(
                key: TpNumberPadKeys.sheet,
                padding: EdgeInsets.fromLTRB(
                  TpSpace.lg,
                  search ? TpSpace.sm : TpSpace.md,
                  TpSpace.lg,
                  search ? TpSpace.sm : TpSpace.lg,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    if (search)
                      // One compact row. The field behind shows the value; a
                      // screen reader, which cannot reach the field while the
                      // pad is open, hears it from here.
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: _PadValueSemantics(
                              controller: controller,
                              label: label,
                              unit: unit,
                              child: const SizedBox(
                                height: TpSizing.minTouchTarget,
                              ),
                            ),
                          ),
                          keyboardButton,
                        ],
                      )
                    else ...<Widget>[
                      Center(
                        child: SizedBox(
                          width: 40,
                          height: 4,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: palette.borderStrong,
                              borderRadius:
                                  BorderRadius.circular(TpRadius.pill),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: TpSpace.sm),
                      // The button drops under the label when both do not fit
                      // (large text, long translations).
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: TpSpace.sm,
                        runSpacing: TpSpace.xs,
                        children: <Widget>[
                          Semantics(
                            header: true,
                            child: Text(label, style: text.titleMedium),
                          ),
                          keyboardButton,
                        ],
                      ),
                      const SizedBox(height: TpSpace.sm),
                      _PadValue(
                        controller: controller,
                        label: label,
                        unit: unit,
                      ),
                    ],
                    SizedBox(height: search ? TpSpace.sm : TpSpace.md),
                    // A number pad reads 1-2-3 from the left in every
                    // language, as on a phone's own dialler.
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          for (final List<int> row in const <List<int>>[
                            <int>[1, 2, 3],
                            <int>[4, 5, 6],
                            <int>[7, 8, 9],
                          ]) ...<Widget>[
                            Row(
                              children: <Widget>[
                                digit(row[0]),
                                gap,
                                digit(row[1]),
                                gap,
                                digit(row[2]),
                              ],
                            ),
                            gap,
                          ],
                          Row(
                            children: <Widget>[
                              Expanded(child: corner),
                              gap,
                              digit(0),
                              gap,
                              Expanded(
                                child: _PadKey(
                                  height: keyHeight,
                                  key: TpNumberPadKeys.backspace,
                                  semanticLabel: l10n.numberPadBackspace,
                                  longPressHint: l10n.numberPadClearHint,
                                  onTap: () => _press(const TpPadBackspace()),
                                  onLongPress: () => _press(const TpPadClear()),
                                  child: const Icon(
                                    Icons.backspace_outlined,
                                    size: 28,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (signed) ...<Widget>[
                            gap,
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: _PadKey(
                                    height: keyHeight,
                                    key: TpNumberPadKeys.sign,
                                    semanticLabel: l10n.numberPadMinus,
                                    onTap: () => _press(const TpPadSign()),
                                    child: const Text('+/-'),
                                  ),
                                ),
                                gap,
                                const Spacer(),
                                gap,
                                const Spacer(),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    SizedBox(height: search ? TpSpace.sm : TpSpace.md),
                    ConstrainedBox(
                      constraints: BoxConstraints(minHeight: keyHeight),
                      child: TpButton.primary(
                        key: TpNumberPadKeys.done,
                        label: l10n.numberPadDone,
                        icon: Icons.check_rounded,
                        isFullWidth: true,
                        onPressed: () =>
                            _close(context, TpNumberPadResult.done),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// What a screen reader hears for the value: the field's name, then the value
/// and unit, announced as it changes.
class _PadValueSemantics extends StatelessWidget {
  const _PadValueSemantics({
    required this.controller,
    required this.label,
    required this.unit,
    required this.child,
  });

  final TextEditingController controller;
  final String label;
  final String? unit;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      child: child,
      builder: (BuildContext context, TextEditingValue value, Widget? child) =>
          Semantics(
        key: TpNumberPadKeys.value,
        container: true,
        liveRegion: true,
        label: label,
        value: value.text.isEmpty
            ? l10n.numberPadEmptyValue
            : '${value.text} ${unit?.trim() ?? ''}'.trim(),
        excludeSemantics: true,
        child: child,
      ),
    );
  }
}

/// The current value and its unit, large.
class _PadValue extends StatelessWidget {
  const _PadValue({
    required this.controller,
    required this.label,
    required this.unit,
  });

  final TextEditingController controller;
  final String label;
  final String? unit;

  @override
  Widget build(BuildContext context) {
    final TpPalette palette = TpPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final String unitText = unit?.trim() ?? '';

    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (BuildContext context, TextEditingValue value, Widget? _) {
        final bool empty = value.text.isEmpty;
        final TextStyle? valueStyle = text.displaySmall?.copyWith(
          fontWeight: FontWeight.w800,
          color: empty ? palette.textMuted : palette.text,
        );
        return _PadValueSemantics(
          controller: controller,
          label: label,
          unit: unit,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: palette.surfaceAlt,
              borderRadius: BorderRadius.circular(TpRadius.md),
              border: Border.all(
                color: palette.primary,
                width: TpBorderWidth.strong,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: TpSpace.lg,
                vertical: TpSpace.sm,
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text.rich(
                          // A dash, never 0: nothing has been entered.
                          empty
                              ? const TextSpan(text: '-')
                              : _marked(value, palette, valueStyle),
                          textDirection: TextDirection.ltr,
                          maxLines: 1,
                          style: valueStyle,
                        ),
                      ),
                    ),
                  ),
                  if (unitText.isNotEmpty) ...<Widget>[
                    const SizedBox(width: TpSpace.sm),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 120),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          unitText,
                          maxLines: 1,
                          style: text.titleMedium?.copyWith(
                            color: palette.textSecondary,
                            fontWeight: FontWeight.w700,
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
      },
    );
  }
}

/// The value as the field holds it: a selected range is tinted (the next key
/// replaces it), and a caret is drawn when it is not at the end.
InlineSpan _marked(
  TextEditingValue value,
  TpPalette palette,
  TextStyle? style,
) {
  final String text = value.text;
  final TextSelection selection = value.selection;
  if (!selection.isValid || selection.end > text.length) {
    return TextSpan(text: text);
  }
  if (selection.isCollapsed) {
    if (selection.start == text.length) return TextSpan(text: text);
    return TextSpan(
      children: <InlineSpan>[
        TextSpan(text: selection.textBefore(text)),
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: SizedBox(
            key: TpNumberPadKeys.caret,
            width: TpBorderWidth.strong,
            height: style?.fontSize ?? 32,
            child: ColoredBox(color: palette.primary),
          ),
        ),
        TextSpan(text: selection.textAfter(text)),
      ],
    );
  }
  return TextSpan(
    children: <InlineSpan>[
      TextSpan(text: selection.textBefore(text)),
      TextSpan(
        text: selection.textInside(text),
        style: TextStyle(backgroundColor: palette.primarySoft),
      ),
      TextSpan(text: selection.textAfter(text)),
    ],
  );
}

class _PadKey extends StatelessWidget {
  const _PadKey({
    required this.height,
    required this.semanticLabel,
    required this.onTap,
    required this.child,
    this.onLongPress,
    this.longPressHint,
    super.key,
  });

  final double height;
  final String semanticLabel;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final String? longPressHint;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final TpPalette palette = TpPalette.of(context);
    final BorderRadius radius = BorderRadius.circular(TpRadius.md);
    return Semantics(
      button: true,
      label: semanticLabel,
      onTap: onTap,
      onLongPress: onLongPress,
      onLongPressHint: longPressHint,
      excludeSemantics: true,
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Material(
          color: palette.surfaceAlt,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(color: palette.controlBorder),
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            onLongPress: onLongPress,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(TpSpace.xs),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: DefaultTextStyle.merge(
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: palette.text,
                          fontWeight: FontWeight.w700,
                        ),
                    child: IconTheme.merge(
                      data: IconThemeData(color: palette.text),
                      child: child,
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
}
