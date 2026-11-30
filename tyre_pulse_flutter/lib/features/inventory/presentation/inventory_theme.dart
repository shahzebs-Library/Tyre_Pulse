/// Small colour helpers for the physical inventory screens.
///
/// The inventory screens use the app's own [TpPalette] (fleet green in light
/// and dark) like every other screen; they no longer carry a palette of their
/// own (owner rule 2026-11-29: green is the one main colour everywhere).
library;

import 'package:flutter/material.dart';
import 'package:tyre_pulse/app/theme/tp_colors.dart';

/// An accent-coloured foreground (an icon or outline that carries meaning).
Color inventoryAccentInk(TpPalette p) => p.primary;

/// WCAG relative-luminance contrast ratio between two opaque colours.
double contrastRatio(Color a, Color b) {
  final double la = a.computeLuminance();
  final double lb = b.computeLuminance();
  final double hi = la > lb ? la : lb;
  final double lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}
