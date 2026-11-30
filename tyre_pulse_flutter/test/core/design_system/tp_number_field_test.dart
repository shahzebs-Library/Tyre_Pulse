/// The in-app number pad and the field that opens it.
library;

import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tyre_pulse/app/localization/tp_localizations.dart';
import 'package:tyre_pulse/app/theme/tp_theme.dart';
import 'package:tyre_pulse/core/design_system/design_system.dart';

class _MockPrefs extends Mock implements SharedPreferencesAsync {}

const Key _fieldKey = Key('qty');

Future<void> _pump(
  WidgetTester tester,
  Widget body, {
  TpNumberInputModeStore? store,
  TpNumberInputModeStore? searchStore,
  Locale locale = const Locale('en'),
  ThemeData? theme,
  double textScale = 1,
  bool accessibleNavigation = false,
}) {
  return tester.pumpWidget(
    ProviderScope(
      overrides: [
        numberInputModeStoreProvider.overrideWithValue(
          store ?? InMemoryNumberInputModeStore(),
        ),
        searchInputModeStoreProvider.overrideWithValue(
          searchStore ?? InMemoryNumberInputModeStore(),
        ),
      ],
      child: MaterialApp(
        theme: theme ?? TpTheme.light,
        locale: locale,
        supportedLocales: TpLocalizations.supportedLocales,
        localizationsDelegates: TpLocalizations.delegates,
        builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            accessibleNavigation: accessibleNavigation,
          ),
          child: child!,
        ),
        home: Scaffold(body: body),
      ),
    ),
  );
}

TextEditingController _controller([String text = '']) {
  final TextEditingController c = TextEditingController(text: text);
  addTearDown(c.dispose);
  return c;
}

TextField _textField(WidgetTester tester) => tester.widget<TextField>(
      find.descendant(
        of: find.byKey(_fieldKey),
        matching: find.byType(TextField),
      ),
    );

Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.byKey(_fieldKey));
  await tester.pumpAndSettle();
}

Future<void> _tapKey(WidgetTester tester, Key key) async {
  await tester.ensureVisible(find.byKey(key));
  await tester.tap(find.byKey(key));
  await tester.pump();
}

Future<void> _digits(WidgetTester tester, String digits) async {
  for (final String d in digits.split('')) {
    await _tapKey(
      tester,
      d == '.' ? TpNumberPadKeys.decimal : TpNumberPadKeys.digit(int.parse(d)),
    );
  }
}

Future<void> _done(WidgetTester tester) async {
  await _tapKey(tester, TpNumberPadKeys.done);
  await tester.pumpAndSettle();
}

final Finder _sheet = find.byKey(TpNumberPadKeys.sheet);

Widget _decimalField(
  TextEditingController c, {
  ValueChanged<String>? onChanged,
  bool decimal = true,
  bool? enabled,
  bool readOnly = false,
}) =>
    TpNumberField(
      key: _fieldKey,
      controller: c,
      padLabel: 'Tread depth',
      padUnit: 'mm',
      keyboardType: TextInputType.numberWithOptions(decimal: decimal),
      onChanged: onChanged,
      enabled: enabled,
      readOnly: readOnly,
    );

Future<void> _mouseClick(WidgetTester tester, Finder target) async {
  final TestGesture mouse = await tester.startGesture(
    tester.getCenter(target),
    kind: PointerDeviceKind.mouse,
  );
  addTearDown(mouse.removePointer);
  await tester.pump(const Duration(milliseconds: 50));
  await mouse.up();
  await tester.pumpAndSettle();
}

TextInputType _typeOf(WidgetTester tester) => _textField(tester).keyboardType;

void main() {
  setUp(TpPointerUse.reset);

  group('pointer in use', () {
    testWidgets(
      'a mouse gets an ordinary field; a finger brings the pad back',
      (WidgetTester tester) async {
        final TextEditingController c = _controller();
        await _pump(tester, _decimalField(c));
        expect(_typeOf(tester), TextInputType.none);

        await _mouseClick(tester, find.byKey(_fieldKey));
        expect(_sheet, findsNothing);
        expect(find.byKey(TpNumberFieldKeys.openPad), findsNothing);
        expect(
          _typeOf(tester),
          const TextInputType.numberWithOptions(decimal: true),
        );
        expect(tester.testTextInput.isVisible, isTrue);
        await tester.enterText(find.byType(TextField), '7.5');
        expect(c.text, '7.5');

        await _open(tester);
        expect(_sheet, findsOneWidget);
      },
      variant: TargetPlatformVariant.mobile(),
    );

    testWidgets('moving a mouse is enough, and no pad button shows', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        TpNumberField(
          key: _fieldKey,
          controller: _controller(),
          search: TpSearchPad.mixed,
        ),
      );
      expect(find.byKey(TpNumberFieldKeys.openPad), findsOneWidget);
      final TestGesture mouse =
          await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.byKey(_fieldKey)));
      await tester.pumpAndSettle();
      expect(find.byKey(TpNumberFieldKeys.openPad), findsNothing);
    });

    testWidgets('a stylus keeps the pad', (WidgetTester tester) async {
      await _pump(tester, _decimalField(_controller()));
      await tester.tap(
        find.byKey(_fieldKey),
        kind: PointerDeviceKind.stylus,
      );
      await tester.pumpAndSettle();
      expect(_sheet, findsOneWidget);
    });

    testWidgets('a field opened by a mouse click does not open the pad', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        Builder(
          builder: (BuildContext context) => TextButton(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => const AlertDialog(
                content: TpNumberField(key: _fieldKey, autofocus: true),
              ),
            ),
            child: const Text('count'),
          ),
        ),
      );
      await _mouseClick(tester, find.text('count'));
      expect(find.byKey(_fieldKey), findsOneWidget);
      expect(_sheet, findsNothing);
      expect(tester.testTextInput.isVisible, isTrue);
    });
  });

  group('focus without a tap', () {
    Future<void> settle(WidgetTester tester) async {
      for (int i = 0; i < 4; i++) {
        await tester.pumpAndSettle(const Duration(milliseconds: 100));
      }
    }

    testWidgets('autofocus in a dialog opens the pad once', (
      WidgetTester tester,
    ) async {
      final TextEditingController c = _controller();
      await _pump(
        tester,
        Builder(
          builder: (BuildContext context) => TextButton(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => AlertDialog(
                content: TpNumberField(
                  key: _fieldKey,
                  controller: c,
                  autofocus: true,
                ),
              ),
            ),
            child: const Text('count'),
          ),
        ),
      );
      await tester.tap(find.text('count'));
      await settle(tester);
      expect(_sheet, findsOneWidget);

      // A hardware keyboard types into the field while the pad is open.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.digit4, character: '4');
      await tester.sendKeyUpEvent(LogicalKeyboardKey.digit4);
      await tester.pump();
      expect(c.text, '4');

      await _done(tester);
      await settle(tester);
      expect(_sheet, findsNothing);
      // Focus is back on the field, and the field still takes typing.
      expect(
        tester
            .widget<EditableText>(find.byType(EditableText))
            .focusNode
            .hasFocus,
        isTrue,
      );
      await tester.enterText(find.byType(TextField), '45');
      await settle(tester);
      expect(c.text, '45');
      expect(_sheet, findsNothing);
    });

    testWidgets('Done, dismissal and focus returning never reopen it', (
      WidgetTester tester,
    ) async {
      final FocusNode focus = FocusNode();
      addTearDown(focus.dispose);
      await _pump(
        tester,
        Column(
          children: <Widget>[
            TpNumberField(
              key: _fieldKey,
              controller: _controller(),
              focusNode: focus,
            ),
          ],
        ),
      );
      focus.requestFocus();
      await settle(tester);
      expect(_sheet, findsOneWidget);

      // Dismissed by a tap outside.
      await tester.tapAt(const Offset(5, 5));
      await settle(tester);
      expect(_sheet, findsNothing);

      // The next turn of focus opens it again.
      focus.unfocus();
      await settle(tester);
      focus.requestFocus();
      await settle(tester);
      expect(_sheet, findsOneWidget);
      await _done(tester);
      await settle(tester);
      expect(_sheet, findsNothing);
    });

    testWidgets('the keyboard Next action opens the pad', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        Column(
          children: <Widget>[
            const TextField(
              key: Key('first'),
              textInputAction: TextInputAction.next,
            ),
            TpNumberField(key: _fieldKey, controller: _controller()),
          ],
        ),
      );
      await tester.showKeyboard(find.byKey(const Key('first')));
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await settle(tester);
      expect(_sheet, findsOneWidget);
      await _done(tester);
      await settle(tester);
      expect(_sheet, findsNothing);
    });

    testWidgets('a tap opens one pad only', (WidgetTester tester) async {
      await _pump(tester, _decimalField(_controller()));
      await _open(tester);
      await settle(tester);
      expect(_sheet, findsOneWidget);
      await _done(tester);
      await settle(tester);
      expect(_sheet, findsNothing);
      // The field still has focus; another tap opens it again.
      await _open(tester);
      expect(_sheet, findsOneWidget);
    });

    testWidgets('closing a dialog above the field does not open it', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        Builder(
          builder: (BuildContext context) => Column(
            children: <Widget>[
              TpNumberField(key: _fieldKey, controller: _controller()),
              TextButton(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (BuildContext dialog) => AlertDialog(
                    actions: <Widget>[
                      TextButton(
                        onPressed: () => Navigator.of(dialog).pop(),
                        child: const Text('close'),
                      ),
                    ],
                  ),
                ),
                child: const Text('save'),
              ),
            ],
          ),
        ),
      );
      await _open(tester);
      await _done(tester);
      await settle(tester);
      await tester.tap(find.text('save'));
      await settle(tester);
      await tester.tap(find.text('close'));
      await settle(tester);
      expect(_sheet, findsNothing);
    });

    testWidgets('moving to another field and back opens it again', (
      WidgetTester tester,
    ) async {
      final FocusNode pad = FocusNode();
      final FocusNode other = FocusNode();
      addTearDown(pad.dispose);
      addTearDown(other.dispose);
      await _pump(
        tester,
        Column(
          children: <Widget>[
            TpNumberField(
              key: _fieldKey,
              controller: _controller(),
              focusNode: pad,
            ),
            TextField(focusNode: other),
          ],
        ),
      );
      pad.requestFocus();
      await settle(tester);
      await _done(tester);
      await settle(tester);
      other.requestFocus();
      await settle(tester);
      expect(_sheet, findsNothing);
      pad.requestFocus();
      await settle(tester);
      expect(_sheet, findsOneWidget);
    });

    testWidgets('a press before it opens cancels it', (
      WidgetTester tester,
    ) async {
      int saves = 0;
      final FocusNode focus = FocusNode();
      addTearDown(focus.dispose);
      await _pump(
        tester,
        Column(
          children: <Widget>[
            TpNumberField(
              key: _fieldKey,
              controller: _controller(),
              focusNode: focus,
            ),
            TextButton(onPressed: () => saves++, child: const Text('save')),
          ],
        ),
      );
      focus.requestFocus();
      // Focus lands, but no frame is drawn yet.
      await tester.idle();
      await tester.tap(find.text('save'));
      await settle(tester);
      expect(saves, 1);
      expect(_sheet, findsNothing);
    });

    testWidgets('disabling the field closes its pad', (
      WidgetTester tester,
    ) async {
      final ValueNotifier<bool> enabled = ValueNotifier<bool>(true);
      addTearDown(enabled.dispose);
      final TextEditingController c = _controller();
      await _pump(
        tester,
        ValueListenableBuilder<bool>(
          valueListenable: enabled,
          builder: (BuildContext context, bool on, Widget? _) =>
              _decimalField(c, enabled: on),
        ),
      );
      await _open(tester);
      enabled.value = false;
      await settle(tester);
      expect(_sheet, findsNothing);
      expect(tester.takeException(), isNull);
      // Enabled again, it opens as before.
      enabled.value = true;
      await settle(tester);
      await _open(tester);
      expect(_sheet, findsOneWidget);
    });

    testWidgets('keyboard mode and mixed searches stay shut', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        const TpNumberField(key: _fieldKey, autofocus: true),
        store: InMemoryNumberInputModeStore(TpNumberInputMode.keyboard),
      );
      await settle(tester);
      expect(_sheet, findsNothing);

      await _pump(
        tester,
        const TpNumberField(
          key: Key('mixed'),
          autofocus: true,
          search: TpSearchPad.mixed,
        ),
      );
      await settle(tester);
      expect(_sheet, findsNothing);
    });
  });

  group('search pad height', () {
    for (final (String name, Locale locale, double scale)
        in <(String, Locale, double)>[
      ('English', const Locale('en'), 1),
      ('Arabic', const Locale('ar'), 1),
      ('Urdu, large text', const Locale('ur'), 2),
    ]) {
      testWidgets('$name at 360x800: low, 48dp keys, no overflow', (
        WidgetTester tester,
      ) async {
        tester.view
          ..physicalSize = const Size(360, 800)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await _pump(
          tester,
          const TpSearchField(
            key: _fieldKey,
            hint: 'Search item codes',
            pad: TpSearchPad.code,
          ),
          locale: locale,
          textScale: scale,
        );
        await _open(tester);
        expect(tester.takeException(), isNull);
        // The label block and the large value box are gone.
        expect(
          find.descendant(
            of: _sheet,
            matching: find.text('Search item codes'),
          ),
          findsNothing,
        );
        expect(find.byKey(TpNumberPadKeys.keyboard), findsOneWidget);
        for (final Key key in <Key>[
          for (int d = 0; d <= 9; d++) TpNumberPadKeys.digit(d),
          TpNumberPadKeys.hyphen,
          TpNumberPadKeys.backspace,
          TpNumberPadKeys.done,
        ]) {
          expect(tester.getSize(find.byKey(key)).height, greaterThan(47.9));
        }
        if (scale == 1) {
          expect(tester.getSize(_sheet).height, lessThanOrEqualTo(360));
        }
      });
    }

    testWidgets('a screen reader still hears the typed value', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await _pump(
        tester,
        TpNumberField(
          key: _fieldKey,
          controller: _controller('0035'),
          search: TpSearchPad.code,
        ),
      );
      await _open(tester);
      expect(
        tester.getSemantics(find.byKey(TpNumberPadKeys.value)).value,
        '0035',
      );
      handle.dispose();
    });

    testWidgets('the number pad keeps its value box and 60dp keys', (
      WidgetTester tester,
    ) async {
      await _pump(tester, _decimalField(_controller('12')));
      await _open(tester);
      expect(
        find.descendant(of: _sheet, matching: find.text('Tread depth')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(TpNumberPadKeys.value),
          matching: find.text('12', findRichText: true),
        ),
        findsOneWidget,
      );
      expect(tester.getSize(find.byKey(TpNumberPadKeys.digit(1))).height, 60);
    });
  });

  group('codes on a right-to-left screen', () {
    EditableText editable(WidgetTester tester) =>
        tester.widget<EditableText>(find.byType(EditableText));

    testWidgets('a code starting with a digit reads left to right', (
      WidgetTester tester,
    ) async {
      final TextEditingController c = _controller();
      await _pump(
        tester,
        TpNumberField(
          key: _fieldKey,
          controller: c,
          search: TpSearchPad.code,
        ),
        locale: const Locale('ar'),
      );
      expect(_textField(tester).textDirection, isNull);

      c.text = '0035-';
      await tester.pump();
      expect(editable(tester).textDirection, TextDirection.ltr);
      // Still against the right edge, where it was.
      expect(editable(tester).textAlign, TextAlign.right);

      c.text = 'فلتر';
      await tester.pump();
      expect(_textField(tester).textDirection, isNull);
      expect(editable(tester).textAlign, TextAlign.start);
    });

    testWidgets('English and mixed searches are untouched', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        TpNumberField(
          key: _fieldKey,
          controller: _controller('0035-'),
          search: TpSearchPad.code,
        ),
      );
      expect(_textField(tester).textDirection, isNull);
      expect(_textField(tester).textAlign, TextAlign.start);
      await _pump(
        tester,
        TpNumberField(
          key: _fieldKey,
          controller: _controller('0035-'),
          search: TpSearchPad.mixed,
        ),
        locale: const Locale('ar'),
      );
      expect(_textField(tester).textDirection, isNull);
    });

    for (final (Locale locale, String expected) in <(Locale, String)>[
      (const Locale('en'), '310504-O'),
      (const Locale('ar'), '\u2066310504-O\u2069'),
    ]) {
      testWidgets('an item code in a row (${locale.languageCode})', (
        WidgetTester tester,
      ) async {
        await _pump(
          tester,
          Builder(
            builder: (BuildContext context) =>
                Text(tpCodeText(context, '310504-O')),
          ),
          locale: locale,
        );
        expect(find.text(expected), findsOneWidget);
      });
    }
  });

  group('pad entry', () {
    testWidgets('a tap opens the pad instead of the system keyboard', (
      WidgetTester tester,
    ) async {
      final TextEditingController c = _controller();
      final List<String> changes = <String>[];
      await _pump(tester, _decimalField(c, onChanged: changes.add));
      expect(_textField(tester).keyboardType, TextInputType.none);

      await _open(tester);
      expect(_sheet, findsOneWidget);
      expect(find.text('Tread depth'), findsOneWidget);
      expect(find.text('mm'), findsOneWidget);
      // Blank shows a dash, never a zero.
      expect(
        find.descendant(
          of: find.byKey(TpNumberPadKeys.value),
          matching: find.text('-'),
        ),
        findsOneWidget,
      );

      await _digits(tester, '1203');
      expect(c.text, '1203');
      expect(changes, <String>['1', '12', '120', '1203']);

      await _done(tester);
      expect(_sheet, findsNothing);
      expect(c.text, '1203');
    });

    testWidgets('a blank field stays blank', (WidgetTester tester) async {
      final TextEditingController c = _controller();
      final List<String> changes = <String>[];
      await _pump(tester, _decimalField(c, onChanged: changes.add));
      await _open(tester);
      await _tapKey(tester, TpNumberPadKeys.backspace);
      await _done(tester);
      expect(c.text, '');
      expect(changes, isEmpty);
    });

    testWidgets('formatters and the length limit still apply', (
      WidgetTester tester,
    ) async {
      final TextEditingController c = _controller();
      await _pump(
        tester,
        TpNumberField(
          key: _fieldKey,
          controller: c,
          padLabel: 'Quantity',
          maxLength: 3,
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.deny('7'),
          ],
        ),
      );
      await _open(tester);
      await _digits(tester, '172345');
      expect(c.text, '123');
    });

    testWidgets('a selected value is replaced by the first key', (
      WidgetTester tester,
    ) async {
      final TextEditingController c = _controller('40');
      await _pump(
        tester,
        TpNumberField(
          key: _fieldKey,
          controller: c,
          padLabel: 'Quantity',
          onTap: () => c.selection = TextSelection(
            baseOffset: 0,
            extentOffset: c.text.length,
          ),
        ),
      );
      await _open(tester);
      await _digits(tester, '75');
      expect(c.text, '75');
    });

    testWidgets('typing goes after the existing value', (
      WidgetTester tester,
    ) async {
      final TextEditingController c = _controller('40');
      await _pump(tester, _decimalField(c));
      await _open(tester);
      await _digits(tester, '5');
      expect(c.text, '405');
    });
  });

  group('decimal rules', () {
    testWidgets('one decimal point only', (WidgetTester tester) async {
      final TextEditingController c = _controller();
      await _pump(tester, _decimalField(c));
      await _open(tester);
      await _digits(tester, '1.5.2');
      expect(c.text, '1.52');
    });

    testWidgets('a whole-number field offers no decimal point', (
      WidgetTester tester,
    ) async {
      final TextEditingController c = _controller();
      await _pump(tester, _decimalField(c, decimal: false));
      await _open(tester);
      expect(find.byKey(TpNumberPadKeys.decimal), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.period);
      await tester.pump();
      expect(c.text, '');
    });

    test('a comma already counts as the decimal point', () {
      const TextEditingValue value = TextEditingValue(text: '1,5');
      expect(
        tpNumberPadEdit(value, const TpPadDecimalPoint(), decimal: true),
        value,
      );
    });
  });

  group('phones and tablets only', () {
    testWidgets(
      'a phone or tablet gets the pad',
      (WidgetTester tester) async {
        await _pump(tester, _decimalField(_controller()));
        expect(_textField(tester).keyboardType, TextInputType.none);
        await _open(tester);
        expect(_sheet, findsOneWidget);
      },
      variant: const TargetPlatformVariant(<TargetPlatform>{
        TargetPlatform.android,
        TargetPlatform.iOS,
      }),
    );

    // Desktop web reports a desktop platform too, so this covers a browser
    // used with a mouse.
    for (final TpNumberInputMode mode in TpNumberInputMode.values) {
      testWidgets(
        'a mouse desktop gets an ordinary text field (${mode.name})',
        (WidgetTester tester) async {
          final TextEditingController c = _controller();
          final InMemoryNumberInputModeStore store =
              InMemoryNumberInputModeStore(mode);
          await _pump(
            tester,
            _decimalField(c),
            store: store,
            accessibleNavigation: true,
          );
          expect(find.byKey(TpNumberFieldKeys.openPad), findsNothing);

          await tester.tap(
            find.byKey(_fieldKey),
            kind: PointerDeviceKind.mouse,
          );
          await tester.pumpAndSettle();

          expect(_sheet, findsNothing);
          expect(
            _textField(tester).keyboardType,
            const TextInputType.numberWithOptions(decimal: true),
          );
          expect(tester.testTextInput.isVisible, isTrue);
          await tester.enterText(find.byKey(_fieldKey), '6.5');
          expect(c.text, '6.5');
          // The saved choice for touch use is left alone.
          expect(store.readMode(), mode);
        },
        variant: TargetPlatformVariant.desktop(),
      );
    }
  });

  group('caret', () {
    TextEditingValue at(String text, int offset) => TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: offset),
        );

    test('typing, the point and backspace happen at the caret', () {
      expect(
        tpNumberPadEdit(at('123', 1), const TpPadDigit(4), decimal: false),
        at('1423', 2),
      );
      expect(
        tpNumberPadEdit(at('123', 1), const TpPadDecimalPoint(), decimal: true),
        at('1.23', 2),
      );
      expect(
        tpNumberPadEdit(at('123', 2), const TpPadBackspace(), decimal: false),
        at('13', 1),
      );
      expect(
        tpNumberPadEdit(at('123', 0), const TpPadBackspace(), decimal: false),
        at('123', 0),
      );
    });

    test('without a valid selection the end is used', () {
      const TextEditingValue none = TextEditingValue(text: '123');
      expect(
        tpNumberPadEdit(none, const TpPadDigit(4), decimal: false),
        at('1234', 4),
      );
      expect(
        tpNumberPadEdit(none, const TpPadBackspace(), decimal: false),
        at('12', 2),
      );
    });

    Future<TextEditingController> openAt(
      WidgetTester tester,
      String text,
      int offset, {
      List<String>? changes,
    }) async {
      final TextEditingController c = _controller(text);
      await _pump(tester, _decimalField(c, onChanged: changes?.add));
      await _open(tester);
      c.selection = TextSelection.collapsed(offset: offset);
      await tester.pump();
      return c;
    }

    testWidgets('the pad keys edit at the caret', (WidgetTester tester) async {
      final TextEditingController c = await openAt(tester, '123', 1);
      await _digits(tester, '4');
      expect(c.text, '1423');
      await _tapKey(tester, TpNumberPadKeys.backspace);
      expect(c.text, '123');
      await _digits(tester, '.');
      expect(c.text, '1.23');
    });

    testWidgets('a hardware keyboard types at the caret', (
      WidgetTester tester,
    ) async {
      final TextEditingController c = await openAt(tester, '123', 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.digit4);
      expect(c.text, '1423');
      await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      expect(c.text, '123');
      expect(c.selection, const TextSelection.collapsed(offset: 1));
    });

    testWidgets('arrows, Home and End move the caret without a change', (
      WidgetTester tester,
    ) async {
      final List<String> changes = <String>[];
      final TextEditingController c = await openAt(
        tester,
        '123',
        3,
        changes: changes,
      );
      Future<void> expectCaret(LogicalKeyboardKey key, int offset) async {
        await tester.sendKeyEvent(key);
        await tester.pump();
        expect(c.selection, TextSelection.collapsed(offset: offset));
      }

      await expectCaret(LogicalKeyboardKey.arrowLeft, 2);
      await expectCaret(LogicalKeyboardKey.arrowLeft, 1);
      await expectCaret(LogicalKeyboardKey.arrowRight, 2);
      await expectCaret(LogicalKeyboardKey.home, 0);
      await expectCaret(LogicalKeyboardKey.arrowLeft, 0);
      await expectCaret(LogicalKeyboardKey.end, 3);
      await expectCaret(LogicalKeyboardKey.arrowRight, 3);
      await expectCaret(LogicalKeyboardKey.arrowUp, 0);
      await expectCaret(LogicalKeyboardKey.arrowDown, 3);
      expect(c.text, '123');
      expect(changes, isEmpty);
      expect(_sheet, findsOneWidget);
    });

    testWidgets('forward delete removes the digit after the caret', (
      WidgetTester tester,
    ) async {
      final List<String> changes = <String>[];
      final TextEditingController c = await openAt(
        tester,
        '123',
        1,
        changes: changes,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.delete);
      expect(c.text, '13');
      expect(c.selection, const TextSelection.collapsed(offset: 1));
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.sendKeyEvent(LogicalKeyboardKey.delete);
      expect(c.text, '13');
      expect(changes, <String>['13']);
    });

    testWidgets('Shift and an arrow select, and typing replaces', (
      WidgetTester tester,
    ) async {
      final TextEditingController c = await openAt(tester, '123', 3);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pump();
      expect(c.selection, const TextSelection(baseOffset: 3, extentOffset: 1));
      await tester.sendKeyEvent(LogicalKeyboardKey.digit9);
      await tester.pump();
      expect(c.text, '19');
      expect(tester.takeException(), isNull);
    });
  });

  group('delete', () {
    testWidgets('backspace removes one digit, a long press clears', (
      WidgetTester tester,
    ) async {
      final TextEditingController c = _controller('123');
      final List<String> changes = <String>[];
      await _pump(tester, _decimalField(c, onChanged: changes.add));
      await _open(tester);
      await _tapKey(tester, TpNumberPadKeys.backspace);
      expect(c.text, '12');
      await tester.longPress(find.byKey(TpNumberPadKeys.backspace));
      await tester.pump();
      expect(c.text, '');
      expect(changes, <String>['12', '']);
    });
  });

  group('hardware keyboard', () {
    testWidgets('types, deletes and finishes while the pad is open', (
      WidgetTester tester,
    ) async {
      final TextEditingController c = _controller();
      await _pump(tester, _decimalField(c));
      await _open(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.digit4);
      await tester.sendKeyEvent(LogicalKeyboardKey.period);
      await tester.sendKeyEvent(LogicalKeyboardKey.digit2);
      await tester.sendKeyEvent(LogicalKeyboardKey.digit9);
      await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      await tester.pump();
      expect(c.text, '4.2');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(_sheet, findsNothing);
    });

    testWidgets('the field itself still accepts typed input', (
      WidgetTester tester,
    ) async {
      final TextEditingController c = _controller();
      final List<String> changes = <String>[];
      await _pump(tester, _decimalField(c, onChanged: changes.add));
      await tester.enterText(find.byKey(_fieldKey), '8.4');
      expect(c.text, '8.4');
      expect(changes, <String>['8.4']);
    });
  });

  group('keyboard mode', () {
    testWidgets('switches to the keyboard and back to the pad', (
      WidgetTester tester,
    ) async {
      final TextEditingController c = _controller('5');
      final InMemoryNumberInputModeStore store = InMemoryNumberInputModeStore();
      await _pump(tester, _decimalField(c), store: store);
      expect(find.byKey(TpNumberFieldKeys.openPad), findsNothing);

      await _open(tester);
      await tester.tap(find.byKey(TpNumberPadKeys.keyboard));
      await tester.pumpAndSettle();

      expect(_sheet, findsNothing);
      expect(store.readMode(), TpNumberInputMode.keyboard);
      expect(
        _textField(tester).keyboardType,
        const TextInputType.numberWithOptions(decimal: true),
      );
      // The system keyboard is up on this field, with the numeric type.
      expect(tester.testTextInput.isVisible, isTrue);
      expect(
        (tester.testTextInput.setClientArgs!['inputType'] as Map)['name'],
        'TextInputType.number',
      );

      // Tapping the field in keyboard mode does not open the pad.
      await _open(tester);
      expect(_sheet, findsNothing);

      await tester.tap(find.byKey(TpNumberFieldKeys.openPad));
      await tester.pumpAndSettle();
      expect(_sheet, findsOneWidget);
      expect(store.readMode(), TpNumberInputMode.pad);
      expect(c.text, '5');
      await _done(tester);
      expect(find.byKey(TpNumberFieldKeys.openPad), findsNothing);
      expect(_textField(tester).keyboardType, TextInputType.none);
    });

    testWidgets('keeps the field suffix beside the number pad button', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        TpInput(
          label: 'Pressure',
          controller: _controller(),
          useNumberPad: true,
          suffix: const Text('psi'),
        ),
        store: InMemoryNumberInputModeStore(TpNumberInputMode.keyboard),
      );
      expect(find.text('psi'), findsOneWidget);
      expect(find.byKey(TpNumberFieldKeys.openPad), findsOneWidget);
      expect(find.byTooltip('Number pad'), findsOneWidget);
    });

    testWidgets('the choice applies to every number field at once', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        Column(
          children: <Widget>[
            _decimalField(_controller()),
            TpInput(
              label: 'Odometer',
              controller: _controller(),
              useNumberPad: true,
            ),
          ],
        ),
      );
      await _open(tester);
      await tester.tap(find.byKey(TpNumberPadKeys.keyboard));
      await tester.pumpAndSettle();
      expect(find.byKey(TpNumberFieldKeys.openPad), findsNWidgets(2));
    });
  });

  group('remembered choice', () {
    test('defaults to the pad and saves under tp_number_input_mode', () async {
      final _MockPrefs prefs = _MockPrefs();
      when(() => prefs.getString(any())).thenAnswer((_) async => null);
      when(() => prefs.setString(any(), any())).thenAnswer((_) async {});

      final SharedPreferencesNumberInputModeStore store =
          await SharedPreferencesNumberInputModeStore.load(preferences: prefs);
      expect(store.readMode(), TpNumberInputMode.pad);

      store.writeMode(TpNumberInputMode.keyboard);
      await store.flushed;
      verify(() => prefs.setString('tp_number_input_mode', 'keyboard'))
          .called(1);
      expect(store.readMode(), TpNumberInputMode.keyboard);
    });

    test('reads the saved choice on the next start', () async {
      final _MockPrefs prefs = _MockPrefs();
      when(() => prefs.getString('tp_number_input_mode'))
          .thenAnswer((_) async => 'keyboard');
      final SharedPreferencesNumberInputModeStore store =
          await SharedPreferencesNumberInputModeStore.load(preferences: prefs);
      expect(store.readMode(), TpNumberInputMode.keyboard);
    });

    test('unreadable or unknown values give the pad', () async {
      final _MockPrefs prefs = _MockPrefs();
      when(() => prefs.getString(any())).thenThrow(StateError('broken'));
      expect(
        (await SharedPreferencesNumberInputModeStore.load(preferences: prefs))
            .readMode(),
        TpNumberInputMode.pad,
      );
      when(() => prefs.getString(any())).thenAnswer((_) async => 'voice');
      expect(
        (await SharedPreferencesNumberInputModeStore.load(preferences: prefs))
            .readMode(),
        TpNumberInputMode.pad,
      );
    });

    test('a failed save is reported, and the choice still applies', () async {
      final _MockPrefs prefs = _MockPrefs();
      when(() => prefs.getString(any())).thenAnswer((_) async => null);
      when(() => prefs.setString(any(), any()))
          .thenAnswer((_) async => throw StateError('full'));
      final List<Object> errors = <Object>[];
      final SharedPreferencesNumberInputModeStore store =
          await SharedPreferencesNumberInputModeStore.load(
        preferences: prefs,
        onWriteError: (Object e, StackTrace _) => errors.add(e),
      );
      store.writeMode(TpNumberInputMode.keyboard);
      await store.flushed;
      expect(errors, hasLength(1));
      expect(store.readMode(), TpNumberInputMode.keyboard);
    });
  });

  group('code search', () {
    testWidgets('pad first; leading zeros and a hyphen stay as typed', (
      WidgetTester tester,
    ) async {
      final TextEditingController c = _controller();
      final List<String> changes = <String>[];
      await _pump(
        tester,
        TpNumberField(
          key: _fieldKey,
          controller: c,
          search: TpSearchPad.code,
          onChanged: changes.add,
        ),
      );
      expect(_textField(tester).keyboardType, TextInputType.none);
      await _open(tester);
      expect(find.byKey(TpNumberPadKeys.decimal), findsNothing);
      expect(find.byKey(TpNumberPadKeys.sign), findsNothing);

      await _digits(tester, '0031');
      await _tapKey(tester, TpNumberPadKeys.hyphen);
      await _digits(tester, '0');
      expect(c.text, '0031-0');
      // Results update as typed: one change per key, nothing reformatted.
      expect(changes, <String>['0', '00', '003', '0031', '0031-', '0031-0']);

      // The letter ending of an item code comes from a hardware keyboard.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyO, character: 'O');
      await tester.sendKeyUpEvent(LogicalKeyboardKey.keyO);
      await tester.pump();
      expect(c.text, '0031-0O');
      await _done(tester);
      expect(c.text, '0031-0O');
    });

    testWidgets('TpSearchField sends every key to the search', (
      WidgetTester tester,
    ) async {
      final TextEditingController c = _controller();
      final List<String> changes = <String>[];
      await _pump(
        tester,
        TpSearchField(
          key: _fieldKey,
          controller: c,
          hint: 'Search codes',
          pad: TpSearchPad.code,
          onChanged: changes.add,
        ),
      );
      await _open(tester);
      await _digits(tester, '07');
      await _done(tester);
      expect(c.text, '07');
      expect(changes, containsAllInOrder(<String>['0', '07']));
    });
  });

  group('mixed search', () {
    testWidgets('keyboard first; the pad button saves no choice', (
      WidgetTester tester,
    ) async {
      final TextEditingController c = _controller('TM');
      final InMemoryNumberInputModeStore numbers =
          InMemoryNumberInputModeStore();
      final InMemoryNumberInputModeStore searches =
          InMemoryNumberInputModeStore(TpNumberInputMode.keyboard);
      await _pump(
        tester,
        TpNumberField(
          key: _fieldKey,
          controller: c,
          search: TpSearchPad.mixed,
        ),
        store: numbers,
        searchStore: searches,
      );
      expect(_textField(tester).keyboardType, TextInputType.text);
      await _open(tester);
      expect(_sheet, findsNothing);

      c.selection = const TextSelection.collapsed(offset: 2);
      await tester.tap(find.byKey(TpNumberFieldKeys.openPad));
      await tester.pumpAndSettle();
      await _digits(tester, '036');
      expect(c.text, 'TM036');
      await _tapKey(tester, TpNumberPadKeys.keyboard);
      await tester.pumpAndSettle();
      expect(_textField(tester).keyboardType, TextInputType.text);
      expect(numbers.readMode(), TpNumberInputMode.pad);
      expect(searches.readMode(), TpNumberInputMode.keyboard);
    });
  });

  group('separate search choice', () {
    Widget both() => Column(
          children: <Widget>[
            _decimalField(_controller()),
            TpNumberField(
              key: const Key('code'),
              controller: _controller(),
              search: TpSearchPad.code,
            ),
          ],
        );
    TextInputType? typeOf(WidgetTester tester, Key key) => tester
        .widget<TextField>(
          find.descendant(
            of: find.byKey(key),
            matching: find.byType(TextField),
          ),
        )
        .keyboardType;

    for (final (String name, Key switched, Key other) in <(String, Key, Key)>[
      ('in a search leaves quantity pads on', const Key('code'), _fieldKey),
      ('on a quantity leaves search pads on', _fieldKey, const Key('code')),
    ]) {
      testWidgets('choosing the keyboard $name', (WidgetTester tester) async {
        final InMemoryNumberInputModeStore numbers =
            InMemoryNumberInputModeStore();
        final InMemoryNumberInputModeStore searches =
            InMemoryNumberInputModeStore();
        await _pump(tester, both(), store: numbers, searchStore: searches);
        await tester.tap(find.byKey(switched));
        await tester.pumpAndSettle();
        await _tapKey(tester, TpNumberPadKeys.keyboard);
        await tester.pumpAndSettle();

        expect(typeOf(tester, switched), isNot(TextInputType.none));
        expect(typeOf(tester, other), TextInputType.none);
        final bool search = switched == const Key('code');
        expect(
          (search ? searches : numbers).readMode(),
          TpNumberInputMode.keyboard,
        );
        expect(
          (search ? numbers : searches).readMode(),
          TpNumberInputMode.pad,
        );
      });
    }

    test('is saved under tp_search_input_mode', () async {
      final _MockPrefs prefs = _MockPrefs();
      when(() => prefs.getString(any())).thenAnswer((_) async => null);
      when(() => prefs.setString(any(), any())).thenAnswer((_) async {});
      final SharedPreferencesNumberInputModeStore store =
          await SharedPreferencesNumberInputModeStore.load(
        key: SharedPreferencesNumberInputModeStore.searchModeKey,
        preferences: prefs,
      );
      verify(() => prefs.getString('tp_search_input_mode')).called(1);
      store.writeMode(TpNumberInputMode.keyboard);
      await store.flushed;
      verify(() => prefs.setString('tp_search_input_mode', 'keyboard'))
          .called(1);
    });
  });

  group('signed fields', () {
    testWidgets('the sign key adds and removes the minus', (
      WidgetTester tester,
    ) async {
      final TextEditingController c = _controller('07');
      await _pump(
        tester,
        TpNumberField(
          key: _fieldKey,
          controller: c,
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
            signed: true,
          ),
        ),
      );
      await _open(tester);
      await _tapKey(tester, TpNumberPadKeys.sign);
      expect(c.text, '-07');
      await _tapKey(tester, TpNumberPadKeys.sign);
      expect(c.text, '07');
    });

    testWidgets('an unsigned field has no sign or hyphen key', (
      WidgetTester tester,
    ) async {
      await _pump(tester, _decimalField(_controller()));
      await _open(tester);
      expect(find.byKey(TpNumberPadKeys.sign), findsNothing);
      expect(find.byKey(TpNumberPadKeys.hyphen), findsNothing);
    });
  });

  group('narrow fields', () {
    Widget narrow(TextEditingController c) => Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 93,
            child: TpInput(
              key: _fieldKey,
              label: 'Cost',
              controller: c,
              useNumberPad: true,
              padButtonOnlyWhenEmpty: true,
            ),
          ),
        );

    testWidgets('the value takes the room of the pad button', (
      WidgetTester tester,
    ) async {
      final TextEditingController c = _controller();
      await _pump(
        tester,
        narrow(c),
        store: InMemoryNumberInputModeStore(TpNumberInputMode.keyboard),
      );
      final Finder button = find.byKey(TpNumberFieldKeys.openPad);
      expect(button, findsOneWidget);
      final double crowded = tester.getSize(find.byType(EditableText)).width;

      await tester.enterText(find.byType(TextField), '1250.50');
      await tester.pump();
      expect(button, findsNothing);
      expect(
        tester.getSize(find.byType(EditableText)).width,
        greaterThan(crowded),
      );
      expect(
        tester
            .widget<EditableText>(find.byType(EditableText))
            .focusNode
            .hasFocus,
        isTrue,
      );

      c.clear();
      await tester.pump();
      expect(button, findsOneWidget);
    });

    testWidgets('a screen reader keeps the button', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        narrow(_controller('12')),
        store: InMemoryNumberInputModeStore(TpNumberInputMode.keyboard),
        accessibleNavigation: true,
      );
      expect(find.byKey(TpNumberFieldKeys.openPad), findsOneWidget);
    });
  });

  group('unavailable fields', () {
    for (final TpNumberInputMode mode in TpNumberInputMode.values) {
      testWidgets('a disabled field has no pad or button (${mode.name})', (
        WidgetTester tester,
      ) async {
        await _pump(
          tester,
          _decimalField(_controller('3'), enabled: false),
          store: InMemoryNumberInputModeStore(mode),
        );
        await tester.tap(find.byKey(_fieldKey), warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(_sheet, findsNothing);
        expect(find.byKey(TpNumberFieldKeys.openPad), findsNothing);
      });

      testWidgets('a read-only field has no pad or button (${mode.name})', (
        WidgetTester tester,
      ) async {
        await _pump(
          tester,
          _decimalField(_controller('3'), readOnly: true),
          store: InMemoryNumberInputModeStore(mode),
        );
        await _open(tester);
        expect(_sheet, findsNothing);
        expect(find.byKey(TpNumberFieldKeys.openPad), findsNothing);
      });
    }

    testWidgets('a disabled TpInput stays disabled', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        TpInput(
          key: _fieldKey,
          label: 'Odometer',
          controller: _controller(),
          useNumberPad: true,
          enabled: false,
        ),
      );
      await tester.tap(find.byType(TextField), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(_sheet, findsNothing);
    });

    testWidgets('the pad closes if its field goes away', (
      WidgetTester tester,
    ) async {
      final TextEditingController c = _controller();
      final ValueNotifier<bool> shown = ValueNotifier<bool>(true);
      addTearDown(shown.dispose);
      await _pump(
        tester,
        ValueListenableBuilder<bool>(
          valueListenable: shown,
          builder: (BuildContext context, bool show, Widget? _) =>
              show ? _decimalField(c) : const SizedBox.shrink(),
        ),
      );
      await _open(tester);
      shown.value = false;
      await tester.pumpAndSettle();
      expect(_sheet, findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('accessibility and layout', () {
    testWidgets('every key is labelled for a screen reader', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await _pump(tester, _decimalField(_controller('12')));
      await _open(tester);
      for (final String label in <String>[
        for (int d = 0; d <= 9; d++) '$d',
        'Decimal point',
        'Delete last digit',
      ]) {
        expect(find.bySemanticsLabel(label), findsOneWidget, reason: label);
      }
      expect(find.bySemanticsLabel('Done'), findsOneWidget);
      expect(find.bySemanticsLabel('Keyboard'), findsOneWidget);
      expect(
        tester.getSemantics(find.byKey(TpNumberPadKeys.value)).value,
        '12 mm',
      );
      handle.dispose();
    });

    testWidgets('a screen reader user gets the button in pad mode', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        _decimalField(_controller()),
        accessibleNavigation: true,
      );
      await tester.tap(find.byKey(TpNumberFieldKeys.openPad));
      await tester.pumpAndSettle();
      expect(_sheet, findsOneWidget);
    });

    for (final (String name, Locale locale, ThemeData theme)
        in <(String, Locale, ThemeData)>[
      ('English light', const Locale('en'), TpTheme.light),
      ('Arabic dark', const Locale('ar'), TpTheme.dark),
      ('Urdu light', const Locale('ur'), TpTheme.light),
    ]) {
      for (final double scale in <double>[1, 2]) {
        testWidgets('$name at 360dp, text x$scale: no overflow, large keys', (
          WidgetTester tester,
        ) async {
          tester.view.physicalSize = const Size(360, 800);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);

          await _pump(
            tester,
            ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                TpInput(
                  key: _fieldKey,
                  label: 'A rather long field label for the odometer reading',
                  controller: _controller('1234567.5'),
                  useNumberPad: true,
                  padUnit: 'km',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
              ],
            ),
            locale: locale,
            theme: theme,
            textScale: scale,
          );
          await tester.tap(find.byType(TextField));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          for (int d = 0; d <= 9; d++) {
            final Size size = tester.getSize(
              find.byKey(TpNumberPadKeys.digit(d)),
            );
            expect(size.height, greaterThanOrEqualTo(56));
            expect(size.width, greaterThanOrEqualTo(56));
          }
          // 1-2-3 reads from the left in every language.
          expect(
            tester.getCenter(find.byKey(TpNumberPadKeys.digit(1))).dx,
            lessThan(tester.getCenter(find.byKey(TpNumberPadKeys.digit(3))).dx),
          );
          await tester.ensureVisible(find.byKey(TpNumberPadKeys.done));
          await tester.pumpAndSettle();
          expect(
            tester.getSize(find.byKey(TpNumberPadKeys.done)).height,
            greaterThanOrEqualTo(56),
          );
          expect(tester.takeException(), isNull);

          // The keyboard-mode field fits too.
          await tester.ensureVisible(find.byKey(TpNumberPadKeys.keyboard));
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(TpNumberPadKeys.keyboard));
          await tester.pumpAndSettle();
          expect(find.byKey(TpNumberFieldKeys.openPad), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
