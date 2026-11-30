/// What a Store Keeper sees on one stock item's card: its shared identity
/// (company catalogue entry, brand, part numbers, barcodes, photos) and
/// where it sits in the store (every bin and the quantity there).
///
/// Server objects (`supabase/migrations/20261122100000_inv_physical_inventory_master.sql`):
/// `material_canonical` (company SKU, brand), `material_variants` (brand +
/// part number, proposed or active), `material_aliases` (barcodes and other
/// numbers), `material_canonical_items` (the ERP item -> catalogue link),
/// `physical_inventory_photos` (photos on a catalogue entry or variant) and
/// `stock_records` (the balance per bin). Everything here is read only: every
/// change goes through the governed `inv_*` proposal RPCs, so a new part
/// number or brand is visible to the whole company and approved by a second
/// person. Pure, for tests.
library;

import 'package:flutter/foundation.dart';
import 'package:tyre_pulse/core/storage/private_storage_reference_resolver.dart';
import 'package:tyre_pulse/features/inventory/domain/material_use.dart';

/// The bucket material photos live in (`physical_inventory_photos`
/// storage_bucket CHECK).
const String storeItemPhotoBucket = 'tyre-photos';

/// The storage path for a photo added from the item card. Mirrors the web
/// (`src/lib/inventory/physicalInventory.js` photoPath with no session):
/// always under the company folder, which `inv_pi_photo_attach` checks.
String storeItemPhotoPath(String orgId, String clientUuid) =>
    'physical_inventory/$orgId/material/$clientUuid.jpg';

String? _text(Object? v) {
  final String s = '${v ?? ''}'.trim();
  return s.isEmpty || s == 'null' ? null : s;
}

num _num(Object? v) {
  if (v is num) return v;
  return num.tryParse('${v ?? ''}') ?? 0;
}

Map<String, Object?>? _map(Object? v) =>
    v is Map ? Map<String, Object?>.from(v) : null;

/// The company catalogue entry (replacement group / company SKU).
@immutable
final class StoreCatalogueEntry {
  const StoreCatalogueEntry({
    required this.id,
    required this.description,
    required this.status,
    this.companySku,
    this.brand,
    this.manufacturer,
    this.category,
    this.use = MaterialUse.none,
  });

  factory StoreCatalogueEntry.fromJson(Map<String, Object?> j) =>
      StoreCatalogueEntry(
        id: '${j['id'] ?? ''}',
        description: _text(j['description']) ?? '',
        status: _text(j['status']) ?? 'proposed',
        companySku: _text(j['company_sku']),
        brand: _text(j['brand']),
        manufacturer: _text(j['manufacturer']),
        category: _text(j['category']),
        use: MaterialUse.fromSpecs(j['specs']),
      );

  final String id;
  final String description;
  final String status;
  final String? companySku;
  final String? brand;
  final String? manufacturer;
  final String? category;

  /// The vehicle the part fits and the sites that need it.
  final MaterialUse use;

  bool get pending => status == 'proposed';
}

/// One bin (location) holding this item and the quantity there.
@immutable
final class StoreItemBin {
  const StoreItemBin({
    required this.stockId,
    required this.quantity,
    this.reserved = 0,
    this.site,
    this.locationCode,
    this.locationName,
    this.condition,
    this.itemId,
    this.locationId,
    this.storeName,
    this.path = const <String>[],
    this.lastCounted,
    this.lastMoved,
  });

  factory StoreItemBin.fromJson(Map<String, Object?> j) {
    final Map<String, Object?>? loc = _map(j['location']);
    DateTime? d(Object? v) => v == null ? null : DateTime.tryParse('$v');
    final List<DateTime> moved = <DateTime?>[
      d(j['last_receipt_at']),
      d(j['last_issue_at']),
      d(j['updated_at']),
    ].whereType<DateTime>().toList()
      ..sort();
    return StoreItemBin(
      stockId: '${j['id'] ?? ''}',
      // qty_on_hand is the ledger balance; stock_qty is the legacy integer.
      quantity: _num(j['qty_on_hand'] ?? j['stock_qty']),
      reserved: _num(j['qty_reserved']),
      site: _text(j['site']),
      locationCode: _text(loc?['code']),
      locationName: _text(loc?['name']),
      condition: _text(j['condition']),
      itemId: _text(j['item_id']),
      locationId: _text(j['location_id']) ?? _text(loc?['id']),
      lastCounted: d(j['last_counted_at']),
      lastMoved: moved.isEmpty ? null : moved.last,
    );
  }

  final String stockId;
  final num quantity;
  final num reserved;
  final String? site;
  final String? locationCode;
  final String? locationName;
  final String? condition;
  final String? itemId;
  final String? locationId;

  /// The top location (store / warehouse) above the bin, when known.
  final String? storeName;

  /// Location codes from the store down to the bin.
  final List<String> path;
  final DateTime? lastCounted;
  final DateTime? lastMoved;

  num get available {
    final num free = quantity - reserved;
    return free < 0 ? 0 : free;
  }

  /// "Store > Rack > Bin" (or the bin code alone). Pure.
  String get pathLabel =>
      path.isNotEmpty ? path.join(' / ') : (locationCode ?? '');

  StoreItemBin withPath({String? storeName, List<String>? path}) =>
      StoreItemBin(
        stockId: stockId,
        quantity: quantity,
        reserved: reserved,
        site: site,
        locationCode: locationCode,
        locationName: locationName,
        condition: condition,
        itemId: itemId,
        locationId: locationId,
        storeName: storeName ?? this.storeName,
        path: path ?? this.path,
        lastCounted: lastCounted,
        lastMoved: lastMoved,
      );
}

/// Builds the store-to-bin chain of [locationId] from location rows keyed by
/// id (each with code, name and parent_id). Stops at 8 levels and on a loop.
/// Returns (store name, codes root-first). Pure, for tests.
(String?, List<String>) locationChain(
  String? locationId,
  Map<String, Map<String, Object?>> byId,
) {
  final List<Map<String, Object?>> up = <Map<String, Object?>>[];
  final Set<String> seen = <String>{};
  String? id = locationId;
  while (id != null && byId.containsKey(id) && seen.add(id) && up.length < 8) {
    final Map<String, Object?> row = byId[id]!;
    up.add(row);
    final String p = '${row['parent_id'] ?? ''}';
    id = p.isEmpty ? null : p;
  }
  if (up.isEmpty) return (null, const <String>[]);
  final List<Map<String, Object?>> down = up.reversed.toList();
  final Map<String, Object?> root = down.first;
  final String? store = _text(root['name']) ?? _text(root['code']);
  return (
    store,
    <String>[
      for (final Map<String, Object?> r in down)
        if (_text(r['code']) != null) _text(r['code'])!,
    ],
  );
}

/// A brand + part number for this item (a `material_variants` row).
@immutable
final class StorePartNumber {
  const StorePartNumber({
    required this.id,
    required this.status,
    this.brand,
    this.manufacturer,
    this.partNumber,
    this.classification = 'unknown',
  });

  factory StorePartNumber.fromJson(Map<String, Object?> j) => StorePartNumber(
        id: '${j['id'] ?? ''}',
        status: _text(j['status']) ?? 'proposed',
        brand: _text(j['brand']),
        manufacturer: _text(j['manufacturer']),
        partNumber: _text(j['part_number']),
        classification: _text(j['part_classification']) ?? 'unknown',
      );

  final String id;
  final String status;
  final String? brand;
  final String? manufacturer;
  final String? partNumber;
  final String classification;

  bool get verified => status == 'active';
}

/// A barcode or another number (`material_aliases`).
@immutable
final class StoreItemReference {
  const StoreItemReference({
    required this.type,
    required this.value,
    this.verified = false,
    this.refStatus = 'active',
  });

  factory StoreItemReference.fromJson(Map<String, Object?> j) =>
      StoreItemReference(
        type: _text(j['alias_type']) ?? 'alternative',
        value: _text(j['value']) ?? '',
        verified: j['verified'] == true,
        refStatus: _text(j['ref_status']) ?? 'active',
      );

  final String type;
  final String value;
  final bool verified;
  final String refStatus;

  bool get historical => refStatus == 'historical';
}

/// A proposal the person or a colleague sent and nobody has decided yet.
@immutable
final class StorePendingChange {
  const StorePendingChange({required this.topic, required this.newValue});

  factory StorePendingChange.fromJson(Map<String, Object?> j) {
    final Map<String, Object?> nv = _map(j['new_value']) ?? <String, Object?>{};
    final String? value = _text(nv['value']) ??
        _text(nv['brand']) ??
        _text(nv['part_number']) ??
        (nv.isEmpty ? null : nv.values.map((Object? v) => '$v').join(', '));
    return StorePendingChange(
      topic: _text(j['topic']) ?? 'reference',
      newValue: value ?? '',
    );
  }

  final String topic;
  final String newValue;
}

@immutable
final class StoreItemCard {
  const StoreItemCard({
    required this.stockId,
    required this.name,
    required this.bins,
    this.itemId,
    this.itemCode,
    this.itemBrand,
    this.itemCategory,
    this.itemBarcode,
    this.uom,
    this.catalogue,
    this.linkedVariantId,
    this.partNumbers = const <StorePartNumber>[],
    this.references = const <StoreItemReference>[],
    this.photos = const <String>[],
    this.pendingChanges = const <StorePendingChange>[],
  });

  final String stockId;
  final String name;
  final String? itemId;
  final String? itemCode;
  final String? itemBrand;
  final String? itemCategory;
  final String? itemBarcode;
  final String? uom;

  /// Null when the ERP item is not linked to a company catalogue entry.
  final StoreCatalogueEntry? catalogue;
  final String? linkedVariantId;
  final List<StoreItemBin> bins;
  final List<StorePartNumber> partNumbers;
  final List<StoreItemReference> references;

  /// `tp-storage://tyre-photos/<path>` references, newest first.
  final List<String> photos;
  final List<StorePendingChange> pendingChanges;

  bool get linked => catalogue != null;

  /// The brand to show: the catalogue's, else the linked part number's, else
  /// the ERP item's.
  String? get brand {
    final String? c = catalogue?.brand;
    if (c != null) return c;
    for (final StorePartNumber p in partNumbers) {
      if (p.id == linkedVariantId && p.brand != null) return p.brand;
    }
    return itemBrand;
  }

  String? get category => catalogue?.category ?? itemCategory;

  num get totalQuantity =>
      bins.fold<num>(0, (num s, StoreItemBin b) => s + b.quantity);
  num get totalReserved =>
      bins.fold<num>(0, (num s, StoreItemBin b) => s + b.reserved);
  num get totalAvailable =>
      bins.fold<num>(0, (num s, StoreItemBin b) => s + b.available);

  /// Barcodes first (the ERP item's own one included), then other numbers.
  List<StoreItemReference> get barcodes => <StoreItemReference>[
        if (itemBarcode != null &&
            !references.any(
              (StoreItemReference r) =>
                  r.type == 'barcode' && r.value == itemBarcode,
            ))
          StoreItemReference(
            type: 'barcode',
            value: itemBarcode!,
            verified: true,
          ),
        ...references.where((StoreItemReference r) => r.type == 'barcode'),
      ];

  List<StoreItemReference> get otherNumbers => references
      .where((StoreItemReference r) => r.type != 'barcode')
      .toList(growable: false);
}

/// Turns a `physical_inventory_photos.storage_path` into the private storage
/// reference the image resolver signs.
String storeItemPhotoRef(String storagePath) =>
    '$privateStorageReferencePrefix$storeItemPhotoBucket/$storagePath';

/// Case-insensitive merge of brand names from several sources, keeping the
/// first spelling seen, sorted alphabetically.
List<String> mergeBrands(Iterable<Iterable<String?>> sources) {
  final Map<String, String> byKey = <String, String>{};
  for (final Iterable<String?> source in sources) {
    for (final String? raw in source) {
      final String? v = _text(raw);
      if (v == null) continue;
      byKey.putIfAbsent(v.toLowerCase(), () => v);
    }
  }
  final List<String> out = byKey.values.toList()
    ..sort((String a, String b) => a.toLowerCase().compareTo(b.toLowerCase()));
  return out;
}

/// Brands whose name contains [query] (case-insensitive), the whole list for
/// a blank query.
List<String> filterBrands(List<String> brands, String query) {
  final String q = query.trim().toLowerCase();
  if (q.isEmpty) return brands;
  return brands
      .where((String b) => b.toLowerCase().contains(q))
      .toList(growable: false);
}

/// What a stock list row shows about a part, besides the stock line itself.
enum StockGenuine { genuine, notGenuine, aftermarket, unchecked }

/// The genuine status for a row. A Store Keeper's own mark on a count
/// ([mark], newest first) wins; else the part number's classification
/// (genuine / OES count as genuine, aftermarket as aftermarket); else
/// unchecked. Pure, for tests.
StockGenuine stockGenuineFor({bool? mark, String? classification}) {
  if (mark == true) return StockGenuine.genuine;
  if (mark == false) return StockGenuine.notGenuine;
  return switch ((classification ?? '').toLowerCase()) {
    'genuine' || 'oes' => StockGenuine.genuine,
    'aftermarket' => StockGenuine.aftermarket,
    _ => StockGenuine.unchecked,
  };
}

/// The thumbnail, brand, part number and genuine data for one ERP item on
/// the stock list, read in one batch for the whole list.
@immutable
final class StockItemFace {
  const StockItemFace({
    this.photo,
    this.brand,
    this.partNumber,
    this.partBrand,
    this.classification,
    this.genuineByStock = const <String, bool>{},
    this.genuineMark,
    this.canonicalId,
    this.countedBrandByStock = const <String, String>{},
  });
  final String? photo;

  /// The approved brand: the catalogue item's, else the ERP item's.
  final String? brand;

  /// The catalogue item the ERP item is linked to (the target of a brand
  /// correction); null when it is not linked yet.
  final String? canonicalId;

  /// The newest brand a Store Keeper wrote on a count of each stock line
  /// (`entered_refs.brand`). Evidence for review, shown only while nothing
  /// approved names a brand.
  final Map<String, String> countedBrandByStock;

  /// The linked part number (or the catalogue item's first active one) and
  /// its brand; null when the item has none.
  final String? partNumber;
  final String? partBrand;

  /// That part number's classification: genuine, oes, aftermarket, unknown.
  final String? classification;

  /// The newest genuine / not genuine mark per stock line (by stock id).
  final Map<String, bool> genuineByStock;

  /// The newest mark on any line of this item (fallback).
  final bool? genuineMark;

  StockGenuine genuineFor(String stockId) => stockGenuineFor(
        mark: genuineByStock[stockId] ?? genuineMark,
        classification: classification,
      );
}

/// The brand a stock row shows. A brand stated on this phone this session
/// wins ([local]); then the part number's brand, the approved brand, the
/// stock line's own brand, and last the brand written on an earlier count.
/// Null when nothing names one (the row then says so, never guesses).
/// Pure, for tests.
String? stockBrandFor({
  required String stockId,
  StockItemFace? face,
  String? lineBrand,
  String? local,
}) =>
    _text(local) ??
    _text(face?.partBrand) ??
    _text(face?.brand) ??
    _text(lineBrand) ??
    _text(face?.countedBrandByStock[stockId]);

/// The brand to prefill and compare against when counting: the approved
/// brand (what a correction would change), else the line's own.
String? stockCurrentBrand({StockItemFace? face, String? lineBrand}) =>
    _text(face?.brand) ?? _text(lineBrand);

/// The brand to send with a count: the typed value when it names a brand
/// different from [current] (case and spaces ignored), else null (nothing
/// changed, nothing to review). Pure, for tests.
String? stockBrandChange(String? typed, String? current) {
  final String? t = _text(typed);
  if (t == null) return null;
  final String? c = _text(current);
  if (c != null && c.toLowerCase() == t.toLowerCase()) return null;
  return t;
}
