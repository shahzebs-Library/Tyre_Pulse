/// What the company catalogue says about where a part is used: the vehicle it
/// fits and the sites that asked for it (`material_canonical.specs`, keys
/// `fits_vehicle` and `requested_locations`). Both are optional; nothing is
/// filled in when the catalogue does not state it. Pure, for tests.
///
/// Writer: the spare parts catalogue load of 2026-11-30 passed both keys into
/// `inv_material_canonical_propose` (`requested_locations` is a list of site
/// names). `inv_material_search` returns proposed and active materials.
library;

import 'package:flutter/foundation.dart';

@immutable
final class MaterialUse {
  const MaterialUse({this.fitsVehicle, this.neededAt = const <String>[]});

  /// Reads the `specs` jsonb. Anything that is not the expected text (or list
  /// of texts) counts as not stated.
  factory MaterialUse.fromSpecs(Object? specs) {
    if (specs is! Map) return none;
    String? text(Object? v) {
      if (v is! String) return null;
      final String s = v.trim();
      return s.isEmpty || s == 'null' ? null : s;
    }

    final Object? places = specs['requested_locations'];
    final Map<String, String> sites = <String, String>{};
    if (places is List) {
      for (final Object? p in places) {
        final String? s = text(p);
        if (s != null) sites.putIfAbsent(s.toLowerCase(), () => s);
      }
    }
    return MaterialUse(
      fitsVehicle: text(specs['fits_vehicle']),
      neededAt: List<String>.unmodifiable(sites.values),
    );
  }

  static const MaterialUse none = MaterialUse();

  final String? fitsVehicle;

  /// Site names, in the catalogue's order.
  final List<String> neededAt;

  /// The vehicle text ready to show, or null when not stated.
  String? get fitsVehicleDisplay =>
      fitsVehicle == null ? null : _isolate(fitsVehicle!);

  /// The site names ready to show on one line, or null when none are stated.
  /// A long list wraps between sites rather than inside a short site name
  /// (which reads badly when the line runs right to left). A long name keeps
  /// its own spaces so it can still wrap on a small phone.
  String? get neededAtDisplay => neededAt.isEmpty
      ? null
      : neededAt
          .map(
            (String s) => _isolate(
              s.length > _unbrokenSiteLength ? s : s.replaceAll(' ', '\u00A0'),
            ),
          )
          .join('\u00A0· ');
}

/// The longest site name held together on one line.
const int _unbrokenSiteLength = 24;

/// Keeps a catalogue value in its own writing direction (Unicode first strong
/// isolate), so an English vehicle or site name reads correctly inside an
/// Arabic or Urdu line.
String _isolate(String value) => '\u2068$value\u2069';
