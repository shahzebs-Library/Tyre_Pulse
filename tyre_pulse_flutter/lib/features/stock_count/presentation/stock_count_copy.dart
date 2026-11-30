library;

import 'package:flutter/widgets.dart';
import 'package:tyre_pulse/app/localization/tp_localizations.dart';

final class StockCountCopy {
  factory StockCountCopy.of(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    // The brand and genuine words live in their own catalog
    // (`stockBrandCopyCatalog`); the main catalog wins on a shared key.
    return StockCountCopy._(<String, String>{
      for (final String catalog in <String>[
        l.stockBrandCopyCatalog,
        l.stockCountCopyCatalog,
      ])
        for (final String entry in catalog.split('~'))
          if (entry.indexOf('=') > 0)
            entry.substring(0, entry.indexOf('=')):
                entry.substring(entry.indexOf('=') + 1),
    });
  }

  StockCountCopy._(this.values);
  final Map<String, String> values;
  String call(String key) => values[key] ?? key;
}
