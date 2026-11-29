/// A small status badge.
///
/// [TpStatus.unknown] ("no data": not measured, not recorded) is a quiet
/// grey soft chip with no glyph (owner, 2026-11-29): it is the absence of a
/// status, not a status colour. Its word says what is missing, so it is
/// never read from colour alone.
library;

import 'package:flutter/material.dart';
import 'package:tyre_pulse/app/localization/tp_localizations.dart';
import 'package:tyre_pulse/app/theme/tp_colors.dart';
import 'package:tyre_pulse/app/theme/tp_spacing.dart';

class TpStatusChip extends StatelessWidget {
  const TpStatusChip({
    required this.status,
    this.label,
    this.icon,
    this.isCompact = false,
    super.key,
  });

  final TpStatus status;

  /// Overrides the default wording. The default is the status name in the
  /// user's language, so a chip is never blank.
  final String? label;

  final IconData? icon;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final TpPalette palette = TpPalette.of(context);
    final TpStatusColors colors = palette.forStatus(status);
    final AppLocalizations l10n = AppLocalizations.of(context);

    final String text = label ?? _defaultLabel(l10n, status);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.soft,
        borderRadius: BorderRadius.circular(TpRadius.pill),
        border: Border.all(
          color: colors.base,
          width: TpBorderWidth.hairline,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isCompact ? TpSpace.sm : TpSpace.md,
          vertical: isCompact ? 2 : TpSpace.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(
                icon,
                size: TpSizing.iconSm,
                color: colors.onSoft,
              ),
              const SizedBox(width: TpSpace.xs),
            ],
            // A chip is a single line by definition. When a host hands it a
            // width narrower than its label (a Wrap on a 400px phone, a
            // ListTile trailing slot) it trims with an ellipsis instead of
            // painting an overflow stripe across the card.
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context)
                    .textTheme
                    .labelMedium
                    ?.copyWith(color: colors.onSoft),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _defaultLabel(AppLocalizations l10n, TpStatus status) {
    return switch (status) {
      TpStatus.ok => l10n.statusOk,
      TpStatus.warning => l10n.statusWarning,
      TpStatus.critical => l10n.statusCritical,
      TpStatus.info => l10n.statusInfo,
      TpStatus.neutral => l10n.statusNeutral,
      TpStatus.unknown => l10n.statusUnknown,
    };
  }
}
