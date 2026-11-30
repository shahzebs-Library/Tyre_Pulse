import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/app/localization/tp_localizations.dart';
import 'package:tyre_pulse/features/stock_count/presentation/stock_count_copy.dart';

/// The five Add stock messages that used to exist only as English fallbacks.
const List<String> _addKeys = <String>[
  'addNote',
  'addRecorded',
  'addSavedOnPhone',
  'addNoCountry',
  'addRefused',
];

/// The two catalogs [StockCountCopy] reads, merged in the same order.
Map<String, String> _catalog(String lang) {
  final Map<String, dynamic> arb = jsonDecode(
    File('lib/l10n/app_$lang.arb').readAsStringSync(),
  ) as Map<String, dynamic>;
  return <String, String>{
    for (final String name in <String>[
      'stockBrandCopyCatalog',
      'stockCountCopyCatalog',
    ])
      for (final String entry in (arb[name]! as String).split('~'))
        if (entry.indexOf('=') > 0)
          entry.substring(0, entry.indexOf('=')):
              entry.substring(entry.indexOf('=') + 1),
  };
}

void main() {
  test('en, ar and ur stock count catalogs carry the same keys', () {
    final Set<String> en = _catalog('en').keys.toSet();
    expect(en, isNotEmpty);
    expect(_catalog('ar').keys.toSet(), en);
    expect(_catalog('ur').keys.toSet(), en);
  });

  test('every key the Stock Count screen asks for is in the catalog', () {
    final String source = File(
      'lib/features/stock_count/presentation/stock_count_screen.dart',
    ).readAsStringSync();
    final Set<String> used = <String>{
      for (final RegExpMatch m
          in RegExp(r"\bcopy\(\s*'([A-Za-z_]+)'").allMatches(source))
        m.group(1)!,
    };
    expect(used, containsAll(_addKeys));
    expect(used.difference(_catalog('en').keys.toSet()), isEmpty);
  });

  test('the Add stock messages are translated, not copied from English', () {
    final Map<String, String> en = _catalog('en');
    final RegExp arabicScript = RegExp(r'[؀-ۿ]');
    for (final String lang in <String>['ar', 'ur']) {
      final Map<String, String> c = _catalog(lang);
      for (final String key in _addKeys) {
        expect(c[key], isNot(en[key]), reason: '$lang $key');
        expect(c[key], matches(arabicScript), reason: '$lang $key');
        expect(
          c[key],
          isNot(matches(RegExp('[A-Za-z]'))),
          reason: '$lang $key',
        );
      }
    }
  });

  testWidgets('StockCountCopy returns the localized Add stock messages',
      (WidgetTester tester) async {
    for (final String lang in <String>['en', 'ar', 'ur']) {
      late StockCountCopy copy;
      await tester.pumpWidget(
        Localizations(
          key: ValueKey<String>(lang),
          locale: Locale(lang),
          delegates: TpLocalizations.delegates,
          child: Builder(
            builder: (BuildContext context) {
              copy = StockCountCopy.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      final Map<String, String> expected = _catalog(lang);
      for (final String key in _addKeys) {
        expect(copy(key), expected[key], reason: '$lang $key');
      }
    }
  });
}
