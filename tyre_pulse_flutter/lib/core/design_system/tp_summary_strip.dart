/// One short strip of counts at the top of a list screen.
///
/// The look the owner approved on Stock Count (2026-11-29): one card, the
/// counts side by side divided by hairlines, each a number and a one-line
/// label. When [TpSummaryStrip.onSelect] is set the strip is the screen's
/// only filter and the chosen count is tinted and underlined; without it the
/// strip only reports.
///
/// The number is coloured only when its segment carries a [TpSummarySegment.
/// tone] (a real status such as Missed or Low); everything else is plain ink.
library;

import 'package:flutter/material.dart';
import 'package:tyre_pulse/app/theme/tp_colors.dart';
import 'package:tyre_pulse/app/theme/tp_spacing.dart';
import 'package:tyre_pulse/core/design_system/tp_card.dart';

/// One count in a [TpSummaryStrip].
@immutable
class TpSummarySegment<T> {
  const TpSummarySegment({
    required this.value,
    required this.label,
    this.id,
    this.tone,
    this.key,
  });

  /// The number (or short word, e.g. an asset code) shown large.
  final String value;

  /// The short label after the value.
  final String label;

  /// What selecting this segment means (a filter value). Only read when the
  /// strip has an `onSelect`.
  final T? id;

  /// Colours the value when it needs attention (`null` = normal ink).
  final TpStatus? tone;

  final Key? key;
}

class TpSummaryStrip<T> extends StatelessWidget {
  const TpSummaryStrip({
    required this.segments,
    this.selected,
    this.onSelect,
    super.key,
  });

  final List<TpSummarySegment<T>> segments;
  final T? selected;
  final ValueChanged<T?>? onSelect;

  @override
  Widget build(BuildContext context) {
    final TpPalette palette = TpPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    return TpCard(
      padding: EdgeInsets.zero,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (int i = 0; i < segments.length; i++) ...<Widget>[
              if (i > 0)
                VerticalDivider(
                  width: TpBorderWidth.hairline,
                  thickness: TpBorderWidth.hairline,
                  color: palette.border,
                ),
              Expanded(child: _segment(context, palette, text, segments[i])),
            ],
          ],
        ),
      ),
    );
  }

  Widget _segment(
    BuildContext context,
    TpPalette palette,
    TextTheme text,
    TpSummarySegment<T> s,
  ) {
    final bool isSelected = onSelect != null && s.id == selected;
    final Widget label = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: TpSpace.xs,
        vertical: TpSpace.md,
      ),
      // Scales down rather than wrapping or clipping when a label is long or
      // the text is very large.
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text.rich(
            TextSpan(
              children: <InlineSpan>[
                TextSpan(
                  text: s.value,
                  style: text.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: s.tone == null
                        ? palette.text
                        : palette.forStatus(s.tone!).base,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
                TextSpan(
                  text: ' ${s.label}',
                  style: text.bodySmall?.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
            maxLines: 1,
          ),
        ),
      ),
    );
    final Widget body = DecoratedBox(
      decoration: isSelected
          ? BoxDecoration(
              color: palette.primary.withValues(alpha: 0.10),
              border: Border(
                bottom: BorderSide(
                  color: palette.primary,
                  width: TpBorderWidth.strong,
                ),
              ),
            )
          : const BoxDecoration(),
      child: label,
    );
    return Semantics(
      key: s.key,
      button: onSelect != null,
      selected: isSelected,
      label: '${s.value} ${s.label}',
      excludeSemantics: true,
      child: onSelect == null
          ? body
          : InkWell(
              // A second tap on the chosen count clears the filter.
              onTap: () => onSelect!(isSelected ? null : s.id),
              child: body,
            ),
    );
  }
}
