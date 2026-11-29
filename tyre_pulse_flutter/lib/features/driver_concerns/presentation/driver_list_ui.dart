/// The two shapes the driver screens (Driver Concerns and the Driver
/// Workspace) use, so lists, forms and cases read alike (layout pass, owner 2026-11-29, Stock Count
/// as the reference):
///
/// * [DriverListCard]: one card per item. Title and date first, then one
///   quiet meta line, then one chip line at the bottom. The same order on
///   every card, so the eye finds the same fact in the same place.
/// * [DriverSectionHeader]: titleSmall bold, xl above (none for the first),
///   sm below. No upper-case eyebrows.
library;

import 'package:flutter/material.dart';
import 'package:tyre_pulse/app/theme/tp_colors.dart';
import 'package:tyre_pulse/app/theme/tp_spacing.dart';

class DriverListCard extends StatelessWidget {
  const DriverListCard({
    this.icon,
    required this.title,
    this.date,
    this.trailing,
    this.meta,
    this.note,
    this.chips = const <Widget>[],
    this.actions = const <Widget>[],
    this.onTap,
    super.key,
  });

  /// Optional leading icon (neutral; colour is kept for status).
  final IconData? icon;
  final String title;
  final String? date;

  /// A strong value at the end of the title line (an amount, a count).
  final Widget? trailing;
  final String? meta;

  /// A second quiet line, e.g. why a send failed.
  final String? note;

  /// Status chips (only the ones that ask for action or are good news).
  final List<Widget> chips;

  /// Icon buttons at the end of the chip line (Retry / Discard).
  final List<Widget> actions;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final TpPalette palette = TpPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final TextStyle? muted =
        text.bodySmall?.copyWith(color: palette.textSecondary);
    final bool hasBottom = chips.isNotEmpty || actions.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.only(bottom: TpSpace.sm),
      child: Material(
        color: palette.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(TpRadius.lg),
          side: BorderSide(
            color: palette.border,
            width: TpBorderWidth.hairline,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(TpSpace.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (icon != null) ...<Widget>[
                  Icon(
                    icon,
                    size: TpSizing.iconLg,
                    color: palette.textSecondary,
                  ),
                  const SizedBox(width: TpSpace.md),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              title,
                              style: text.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                                height: 1.2,
                              ),
                            ),
                          ),
                          if (date != null) ...<Widget>[
                            const SizedBox(width: TpSpace.sm),
                            Text(date!, style: muted),
                          ],
                          if (trailing != null) ...<Widget>[
                            const SizedBox(width: TpSpace.sm),
                            trailing!,
                          ],
                        ],
                      ),
                      if (meta != null && meta!.isNotEmpty) ...<Widget>[
                        const SizedBox(height: TpSpace.xs),
                        Text(meta!, style: muted),
                      ],
                      if (note != null && note!.isNotEmpty) ...<Widget>[
                        const SizedBox(height: TpSpace.xs),
                        Text(note!, style: muted),
                      ],
                      if (hasBottom) ...<Widget>[
                        const SizedBox(height: TpSpace.sm),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Wrap(
                                spacing: TpSpace.sm,
                                runSpacing: TpSpace.xs,
                                children: chips,
                              ),
                            ),
                            ...actions,
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DriverSectionHeader extends StatelessWidget {
  const DriverSectionHeader(this.label, {this.first = false, super.key});

  final String label;

  /// The first header on a screen has no space above it.
  final bool first;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(
          top: first ? 0 : TpSpace.xl,
          bottom: TpSpace.sm,
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: TpPalette.of(context).text,
              ),
        ),
      );
}
