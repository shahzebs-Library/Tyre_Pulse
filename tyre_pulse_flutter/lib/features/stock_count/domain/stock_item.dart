library;

import 'package:flutter/foundation.dart';

@immutable
final class StockItem {
  const StockItem({
    required this.id,
    this.site,
    this.description,
    this.quantity = 0,
    this.minimum = 0,
    this.critical = 0,
    this.status,
    this.updatedAt,
    this.country,
    this.itemId,
    this.locationId,
    this.reserved,
    this.condition,
    this.ownership,
    this.uom,
    this.locationCode,
    this.itemCode,
    this.tyreSize,
    this.brand,
    this.barcode,
  });

  final String id;
  final String? site;
  final String? description;
  final num quantity;
  final num minimum;
  final num critical;
  final String? status;
  final DateTime? updatedAt;

  /// Where and what the line is, so a physical count can be recorded against
  /// it (`inv_pi_capture`) and stock issued from it (`inv_issue`).
  final String? country;
  final String? itemId;
  final String? locationId;

  /// Held for job cards (`qty_reserved`); null when not read.
  final num? reserved;
  final String? condition;
  final String? ownership;

  /// What tells two lines with the same description apart on the shelf:
  /// the unit, the store location (bin) code and the ERP item code. Read
  /// through the `location_id` / `item_id` foreign keys; null when unknown.
  final String? uom;
  final String? locationCode;
  final String? itemCode;

  /// Tyre size and brand on the stock line, and the ERP item's barcode, so a
  /// search for "315/80R22.5" or a scanned barcode finds the line.
  final String? tyreSize;
  final String? brand;
  final String? barcode;

  /// On hand minus reserved, never below zero. A hint for the issue form;
  /// the server decides with the live balance.
  num get available {
    final num free = quantity - (reserved ?? 0);
    return free < 0 ? 0 : free;
  }

  bool get needsReorder => quantity <= minimum;

  bool countedToday(DateTime now) {
    final DateTime? value = updatedAt?.toLocal();
    return value != null &&
        value.year == now.year &&
        value.month == now.month &&
        value.day == now.day;
  }

  StockItem counted(num value, DateTime now) => StockItem(
        id: id,
        site: site,
        description: description,
        quantity: value.floor(),
        minimum: minimum,
        critical: critical,
        status: stockStatus(value.floor(), minimum, critical),
        updatedAt: now,
        country: country,
        itemId: itemId,
        locationId: locationId,
        reserved: reserved,
        condition: condition,
        ownership: ownership,
        uom: uom,
        locationCode: locationCode,
        itemCode: itemCode,
        tyreSize: tyreSize,
        brand: brand,
        barcode: barcode,
      );
}

String stockStatus(num quantity, num minimum, num critical) {
  if (quantity <= critical) return 'Critical';
  if (quantity <= minimum) return 'Low';
  return 'OK';
}

/// Letters and digits only, lower case: "315/80 R22.5" and "31580r225" are the
/// same tyre size to a person typing on a phone.
String stockSearchKey(String? value) =>
    (value ?? '').toLowerCase().replaceAll(_nonAlphanumeric, '');

/// Compiled once: [stockSearchKey] runs for every row on every search.
final RegExp _nonAlphanumeric = RegExp(r'[^a-z0-9]');

/// A row's search text worked out once (when the list loads) instead of on
/// every keystroke. [matches] answers exactly what [stockRowMatchesSearch]
/// answers. Fields are joined with a separator no typed term can contain,
/// so a term never matches across two fields.
@immutable
final class StockSearchIndex {
  const StockSearchIndex._(this._text, this._key);

  factory StockSearchIndex.of(StockItem row) => StockSearchIndex._(
        <String?>[
          row.description,
          row.site,
          row.locationCode,
          row.itemCode,
          row.brand,
          row.barcode,
          row.tyreSize,
        ].map((String? v) => (v ?? '').toLowerCase()).join('\u0000'),
        <String?>[
          row.tyreSize,
          row.description,
          row.itemCode,
          row.barcode,
        ].map(stockSearchKey).join('\u0000'),
      );

  final String _text;
  final String _key;

  /// [term] is already trimmed and lower case; [termKey] is
  /// `stockSearchKey(term)`.
  bool matches(
    StockItem row,
    String term,
    String termKey, {
    StockCodeMatch? codeMatch,
  }) {
    if (term.isEmpty) return true;
    if (_text.contains(term)) return true;
    if (termKey.length >= 3 && _key.contains(termKey)) return true;
    return codeMatch?.matches(row) ?? false;
  }
}

/// What a typed or scanned code resolved to on the server: serials
/// (`tyre_items`) and barcodes / part numbers (`material_aliases`,
/// `material_master.barcode`).
@immutable
final class StockCodeMatch {
  const StockCodeMatch({
    this.itemIds = const <String>{},
    this.itemAtLocation = const <String>{},
  });

  /// ERP items the code names (a barcode or another number).
  final Set<String> itemIds;

  /// `item_id|location_id` pairs where a tyre with that serial sits.
  final Set<String> itemAtLocation;

  bool get isEmpty => itemIds.isEmpty && itemAtLocation.isEmpty;

  bool matches(StockItem row) {
    final String? item = row.itemId;
    if (item == null) return false;
    if (itemIds.contains(item)) return true;
    return itemAtLocation.contains('$item|${row.locationId ?? ''}');
  }
}

/// True when [row] matches the search [term]: the description, site, bin,
/// item code, brand, barcode or tyre size (sizes compared without spaces or
/// slashes), or a server [codeMatch] for a serial / barcode. Pure, for tests.
bool stockRowMatchesSearch(
  StockItem row,
  String term, {
  StockCodeMatch? codeMatch,
}) {
  final String t = term.trim().toLowerCase();
  if (t.isEmpty) return true;
  final bool text = <String?>[
    row.description,
    row.site,
    row.locationCode,
    row.itemCode,
    row.brand,
    row.barcode,
    row.tyreSize,
  ].any((String? v) => (v ?? '').toLowerCase().contains(t));
  if (text) return true;
  final String key = stockSearchKey(t);
  if (key.length >= 3) {
    for (final String? v in <String?>[
      row.tyreSize,
      row.description,
      row.itemCode,
      row.barcode,
    ]) {
      if (stockSearchKey(v).contains(key)) return true;
    }
  }
  return codeMatch?.matches(row) ?? false;
}
