/// A field that can use the in-app number pad, or the system keyboard,
/// whichever the person chose on this device.
///
/// Use it where a raw [TextField] would take a number or a code; labelled form
/// fields use `TpInput(useNumberPad: true)` or `TpInput(searchPad: ...)`, and
/// search boxes `TpSearchField(pad: ...)`, which all build this. Everything a
/// field already does (formatters, length limit, `onChanged`, validation,
/// error text, enabled and read-only states) behaves the same in both modes.
///
/// Three uses:
///
/// * a quantity or reading ([search] null): the pad comes first, and the
///   choice is remembered for all such fields;
/// * an item-code search ([TpSearchPad.code]): the pad comes first, with its
///   own remembered choice;
/// * asset, serial or other mixed text ([TpSearchPad.mixed]): the ordinary
///   keyboard comes first, with a small number-pad button.
///
/// In pad mode the field asks for [TextInputType.none]: the system keyboard
/// stays hidden but the field still takes focus, so a hardware keyboard (or a
/// wedge barcode scanner) keeps working.
///
/// The pad is for touch only: on a desktop (see [tpNumberPadAvailable]), and
/// wherever a mouse or trackpad is in use (see [TpPointerUse]), this is an
/// ordinary text field.
///
/// In pad mode the pad opens on a tap, and also when the field gets focus
/// without one (autofocus, the keyboard's "Next", focus traversal), once for
/// each time the field gains focus.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tyre_pulse/app/localization/tp_localizations.dart';
import 'package:tyre_pulse/core/design_system/tp_number_input_mode.dart';
import 'package:tyre_pulse/core/design_system/tp_number_pad.dart';

/// Stable targets for tests.
abstract final class TpNumberFieldKeys {
  /// The "number pad" button shown inside a field when the keyboard is first.
  static const ValueKey<String> openPad =
      ValueKey<String>('numberField.openPad');
}

/// An item code placed inside a sentence or row: it reads left to right even
/// on an Arabic screen, without moving the text around it. Unchanged on a
/// left-to-right screen.
String tpCodeText(BuildContext context, String code) =>
    Directionality.maybeOf(context) == TextDirection.rtl
        ? '\u2066$code\u2069'
        : code;

class TpNumberField extends ConsumerStatefulWidget {
  const TpNumberField({
    this.controller,
    this.initialValue,
    this.focusNode,
    this.padLabel,
    this.padUnit,
    this.search,
    this.padButtonOnlyWhenEmpty = false,
    this.keyboardType,
    this.inputFormatters,
    this.maxLength,
    this.minLines,
    this.maxLines = 1,
    this.decoration = const InputDecoration(),
    this.enabled,
    this.readOnly = false,
    this.autofocus = false,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.onTapOutside,
    this.validator,
    this.textAlign = TextAlign.start,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.textDirection,
    this.style,
    super.key,
  }) : assert(
          controller == null || initialValue == null,
          'Give a controller or an initial value, not both.',
        );

  /// Null: the field keeps its own, starting at [initialValue].
  final TextEditingController? controller;
  final String? initialValue;
  final FocusNode? focusNode;

  /// The field's name, shown at the top of the pad. Defaults to the
  /// decoration's label, then its hint.
  final String? padLabel;

  /// Shown beside the value on the pad, when the field has a unit.
  final String? padUnit;

  /// Null for a quantity or reading; otherwise how a search uses the pad.
  final TpSearchPad? search;

  /// For a narrow field (several in one row), where the pad button would hide
  /// the value: in keyboard mode the button shows only while the field is
  /// empty. A screen reader always gets it.
  final bool padButtonOnlyWhenEmpty;

  /// The keyboard used in keyboard mode. For a quantity it defaults to the
  /// number keyboard, and its `decimal` and `signed` flags decide whether the
  /// pad offers a decimal point and a minus. A search defaults to text.
  final TextInputType? keyboardType;

  final List<TextInputFormatter>? inputFormatters;
  final int? maxLength;
  final int? minLines;
  final int maxLines;
  final InputDecoration decoration;
  final bool? enabled;
  final bool readOnly;
  final bool autofocus;
  final ValueChanged<String>? onChanged;

  /// Called by the keyboard's action key, and by "Done" on the pad.
  final ValueChanged<String>? onSubmitted;

  /// Runs before the pad opens, as it would before the keyboard.
  final VoidCallback? onTap;
  final TapRegionCallback? onTapOutside;

  /// Non-null makes this a [TextFormField] inside a [Form].
  final FormFieldValidator<String>? validator;

  final TextAlign textAlign;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final TextDirection? textDirection;
  final TextStyle? style;

  @override
  ConsumerState<TpNumberField> createState() => _TpNumberFieldState();
}

class _TpNumberFieldState extends ConsumerState<TpNumberField> {
  TextEditingController? _ownedController;
  FocusNode? _ownedFocus;
  bool _padOpen = false;
  Route<Object?>? _padRoute;

  /// The node being listened to (the field's own, or the caller's).
  FocusNode? _watched;
  bool _hadFocus = false;

  /// The pad has been shown since the field last gained focus, so focus
  /// coming back when it closes does not open it again.
  bool _shownThisFocus = false;

  /// A finger or stylus is down on the field: its tap or long press decides.
  bool _pressed = false;

  TextEditingController get _controller =>
      widget.controller ??
      (_ownedController ??=
          TextEditingController(text: widget.initialValue ?? ''));

  FocusNode get _focus => widget.focusNode ?? (_ownedFocus ??= FocusNode());

  bool get _usable =>
      (widget.enabled ?? widget.decoration.enabled) && !widget.readOnly;

  TextInputType get _keyboardType =>
      widget.keyboardType ??
      (widget.search == null ? TextInputType.number : TextInputType.text);

  bool get _decimal =>
      widget.search == null && (_keyboardType.decimal ?? false);

  bool get _signed => widget.search == null && (_keyboardType.signed ?? false);

  /// The pad applies here and now: a touch device, not being used by mouse.
  bool get _padAvailable => tpNumberPadAvailable && !TpPointerUse.mouse.value;

  /// A tap (or gaining focus) opens the pad.
  bool get _padFirst =>
      _padAvailable &&
      switch (widget.search) {
        null => ref.read(numberInputModeProvider) == TpNumberInputMode.pad,
        TpSearchPad.code =>
          ref.read(searchInputModeProvider) == TpNumberInputMode.pad,
        TpSearchPad.mixed => false,
      };

  @override
  void initState() {
    super.initState();
    TpPointerUse.ensureWatching();
    TpPointerUse.mouse.addListener(_onPointerKind);
    _watch(_focus);
  }

  @override
  void didUpdateWidget(TpNumberField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(_watched, _focus)) _watch(_focus);
    // Disabled while the pad is open (a save has started): close the pad, so
    // its keys cannot change the value and a later "pop" reaches the screen.
    if (_padOpen && !_usable) _removePad();
  }

  void _removePad() {
    final Route<Object?>? route = _padRoute;
    if (route == null) return;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (route.isActive) route.navigator?.removeRoute(route);
      })
      ..ensureVisualUpdate();
  }

  void _watch(FocusNode node) {
    _watched?.removeListener(_onFocusChange);
    _watched = node..addListener(_onFocusChange);
    _hadFocus = node.hasFocus;
  }

  void _onPointerKind() {
    if (mounted) setState(() {});
  }

  void _onFocusChange() {
    final bool has = _watched?.hasFocus ?? false;
    if (has == _hadFocus) return;
    _hadFocus = has;
    if (!has) {
      // Losing focus to the pad itself does not start a new turn. Neither does
      // losing it to a dialog or screen above, where this field stays the one
      // its screen returns to: focus coming back must not open the pad.
      // Moving to another field, or unfocusing, does start a new turn.
      if (!_padOpen) {
        _shownThisFocus =
            identical(_watched?.enclosingScope?.focusedChild, _watched);
      }
      return;
    }
    if (_shownThisFocus || _pressed) return;
    final int presses = TpPointerUse.presses;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        // A press somewhere since then: the person has moved on.
        if (presses == TpPointerUse.presses) _openPadForFocus();
      })
      ..ensureVisualUpdate();
  }

  /// Focus arrived without a tap: in pad mode there is no system keyboard, so
  /// the pad opens.
  void _openPadForFocus() {
    if (!mounted || _padOpen || _shownThisFocus || _pressed) return;
    if (!_focus.hasPrimaryFocus || !_usable || !_padFirst) return;
    // Not over another dialog or screen.
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
    unawaited(_openPad());
  }

  /// After the pad's route is gone: if focus did not come back to the field,
  /// the next time it does is a new turn.
  Future<void> _settleFocus(Route<Object?>? route) async {
    if (route is TransitionRoute<Object?>) await route.completed;
    if (!mounted) return;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted && !_padOpen && !_focus.hasFocus) _shownThisFocus = false;
      })
      ..ensureVisualUpdate();
  }

  @override
  void dispose() {
    TpPointerUse.mouse.removeListener(_onPointerKind);
    _watched?.removeListener(_onFocusChange);
    // The field is going away while its pad is open: close the pad rather
    // than leave keys that change nothing.
    if (_padOpen) _removePad();
    _ownedController?.dispose();
    _ownedFocus?.dispose();
    super.dispose();
  }

  /// One pad key, under the same rules typed input goes through.
  void _apply(TpPadKey key) {
    if (!mounted || !_usable) return;
    final TextEditingValue current = _controller.value;
    final int? maxLength = widget.maxLength;
    final TextEditingValue next = tpNumberPadEdit(
      current,
      key,
      decimal: _decimal,
      signed: _signed,
      formatters: <TextInputFormatter>[
        ...?widget.inputFormatters,
        if (maxLength != null && maxLength > 0)
          LengthLimitingTextInputFormatter(maxLength),
      ],
    );
    if (next == current) return;
    _controller.value = next;
    if (next.text != current.text) widget.onChanged?.call(next.text);
  }

  /// Saves the choice for this kind of field. A mixed search has none: its
  /// keyboard always comes first.
  void _remember(TpNumberInputMode mode) {
    switch (widget.search) {
      case null:
        ref.read(numberInputModeProvider.notifier).setMode(mode);
      case TpSearchPad.code:
        ref.read(searchInputModeProvider.notifier).setMode(mode);
      case TpSearchPad.mixed:
        break;
    }
  }

  Future<void> _openPad() async {
    if (_padOpen || !_usable) return;
    _padOpen = true;
    _shownThisFocus = true;
    final InputDecoration decoration = widget.decoration;
    final TpNumberPadResult? result = await TpNumberPad.show(
      context: context,
      controller: _controller,
      label: widget.padLabel ??
          decoration.labelText ??
          decoration.hintText ??
          AppLocalizations.of(context).numberPadOpen,
      unit: widget.padUnit,
      decimal: _decimal,
      signed: _signed,
      search: widget.search != null,
      onKey: _apply,
      onRoute: (Route<Object?> route) => _padRoute = route,
    );
    final Route<Object?>? route = _padRoute;
    _padOpen = false;
    _padRoute = null;
    if (!mounted) return;
    unawaited(_settleFocus(route));
    switch (result) {
      case TpNumberPadResult.done:
        widget.onSubmitted?.call(_controller.text);
      case TpNumberPadResult.keyboard:
        _remember(TpNumberInputMode.keyboard);
        _showKeyboard();
      case null:
        break;
    }
  }

  /// Drops focus first so the field reconnects with the right keyboard.
  void _showKeyboard() {
    _focus.unfocus();
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted) _focus.requestFocus();
      })
      ..ensureVisualUpdate();
  }

  void _openFromButton() {
    _focus.unfocus();
    _remember(TpNumberInputMode.pad);
    widget.onTap?.call();
    unawaited(_openPad());
  }

  @override
  Widget build(BuildContext context) {
    // Rebuild when the saved choice changes.
    switch (widget.search) {
      case null:
        ref.watch(numberInputModeProvider);
      case TpSearchPad.code:
        ref.watch(searchInputModeProvider);
      case TpSearchPad.mixed:
        break;
    }
    // A finger or stylus on the field: its own tap or long press decides
    // about the pad, not the focus it brings.
    return Listener(
      onPointerDown: (PointerDownEvent _) => _pressed = true,
      onPointerUp: (PointerUpEvent _) => _pressed = false,
      onPointerCancel: (PointerCancelEvent _) => _pressed = false,
      child: widget.padButtonOnlyWhenEmpty || widget.search == TpSearchPad.code
          // Rebuilds as the value appears, changes or is cleared.
          ? ValueListenableBuilder<TextEditingValue>(
              valueListenable: _controller,
              builder: (BuildContext context, TextEditingValue _, Widget? __) =>
                  _buildField(context),
            )
          : Builder(builder: _buildField),
    );
  }

  Widget _buildField(BuildContext context) {
    // With a mouse, or on a desktop, this is an ordinary field: no pad and no
    // pad button.
    final bool available = _padAvailable;
    final bool padFirst = _padFirst;
    final bool usable = _usable;

    InputDecoration decoration = widget.decoration;
    // A screen reader's "activate" focuses the field without tapping it, so
    // it gets the button in pad mode too.
    final bool screenReader = MediaQuery.accessibleNavigationOf(context);
    final bool roomForButton =
        !widget.padButtonOnlyWhenEmpty || _controller.text.isEmpty;
    if (available && usable && (screenReader || (!padFirst && roomForButton))) {
      final Widget? suffix = decoration.suffixIcon;
      decoration = decoration.copyWith(
        suffixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (suffix != null) suffix,
            IconButton(
              key: TpNumberFieldKeys.openPad,
              tooltip: AppLocalizations.of(context).numberPadOpen,
              icon: const Icon(Icons.dialpad_rounded),
              onPressed: _openFromButton,
            ),
          ],
        ),
      );
    }

    final TextInputType keyboardType =
        padFirst && usable ? TextInputType.none : _keyboardType;
    void onTap() {
      widget.onTap?.call();
      // Read now: the pointer that is tapping may have just changed the answer.
      if (_padFirst) unawaited(_openPad());
    }

    // A code that starts with a digit would show reversed on a right-to-left
    // screen ("0035-" as "-0035"). It reads left to right, on the same side
    // of the field as before.
    TextDirection? textDirection = widget.textDirection;
    TextAlign textAlign = widget.textAlign;
    if (widget.search == TpSearchPad.code &&
        textDirection == null &&
        Directionality.of(context) == TextDirection.rtl &&
        _controller.text.startsWith(RegExp('[0-9]'))) {
      textDirection = TextDirection.ltr;
      textAlign = switch (textAlign) {
        TextAlign.start => TextAlign.right,
        TextAlign.end => TextAlign.left,
        _ => textAlign,
      };
    }

    final FormFieldValidator<String>? validator = widget.validator;
    if (validator != null) {
      return TextFormField(
        controller: _controller,
        focusNode: _focus,
        validator: validator,
        keyboardType: keyboardType,
        inputFormatters: widget.inputFormatters,
        maxLength: widget.maxLength,
        minLines: widget.minLines,
        maxLines: widget.maxLines,
        decoration: decoration,
        enabled: widget.enabled,
        readOnly: widget.readOnly,
        autofocus: widget.autofocus,
        onChanged: widget.onChanged,
        onFieldSubmitted: widget.onSubmitted,
        onTap: onTap,
        onTapOutside: widget.onTapOutside,
        textAlign: textAlign,
        textInputAction: widget.textInputAction,
        textCapitalization: widget.textCapitalization,
        textDirection: textDirection,
        style: widget.style,
      );
    }
    return TextField(
      controller: _controller,
      focusNode: _focus,
      keyboardType: keyboardType,
      inputFormatters: widget.inputFormatters,
      maxLength: widget.maxLength,
      minLines: widget.minLines,
      maxLines: widget.maxLines,
      decoration: decoration,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      onTap: onTap,
      onTapOutside: widget.onTapOutside,
      textAlign: textAlign,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      textDirection: textDirection,
      style: widget.style,
    );
  }
}
