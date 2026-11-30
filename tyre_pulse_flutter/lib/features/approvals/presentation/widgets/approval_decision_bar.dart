/// The one decision row both approval review screens end with.
///
/// Return for correction is an OUTLINED critical button and Approve is the
/// single primary. Two saturated buttons side by side compete for the eye;
/// the approver's main action must be the only filled one. Both the
/// inspection and the checklist review render this widget so the two pages
/// can never drift apart again.
///
/// The widget carries no decision logic: each screen still decides when a
/// button is enabled, busy or blocked, and passes the callbacks in.
library;

import 'package:flutter/material.dart';
import 'package:tyre_pulse/app/theme/tp_colors.dart';
import 'package:tyre_pulse/app/theme/tp_spacing.dart';
import 'package:tyre_pulse/core/design_system/design_system.dart';

class ApprovalDecisionBar extends StatelessWidget {
  const ApprovalDecisionBar({
    required this.returnLabel,
    required this.approveLabel,
    required this.onReturn,
    required this.onApprove,
    this.returnKey,
    this.approveKey,
    this.returnIcon = Icons.undo_rounded,
    this.approveIcon = Icons.check_circle_outline,
    this.isReturning = false,
    this.isApproving = false,
    this.showReturn = true,
    super.key,
  });

  /// False hides Return entirely (the server would refuse it for this
  /// approver). A refused action is hidden, not greyed out: a disabled
  /// button reads as "try again later", which is wrong here. Approve then
  /// takes the full width.
  final bool showReturn;

  final String returnLabel;
  final String approveLabel;

  /// Null disables the button (for example while a decision is in flight).
  final VoidCallback? onReturn;
  final VoidCallback? onApprove;

  /// Test keys placed on the actual tappable buttons.
  final Key? returnKey;
  final Key? approveKey;

  final IconData returnIcon;
  final IconData approveIcon;

  /// Shows a spinner in place of the matching icon.
  final bool isReturning;
  final bool isApproving;

  /// The primary control height ([TpButton] uses the same 52).
  static const double buttonHeight = 52;

  /// Horizontal space a button spends on its icon, gap and padding.
  static const double _buttonChrome = TpSizing.iconSm + TpSpace.sm + 48;

  bool _fits(BuildContext context, String label, double width) {
    final TextStyle style = Theme.of(context).textTheme.labelLarge ??
        const TextStyle(fontSize: 14, fontWeight: FontWeight.w600);
    final TextPainter painter = TextPainter(
      text: TextSpan(text: label, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    // A margin for glyph shaping (Arabic/Urdu run wider than the painter's
    // estimate on device): a label that only just fits was cut on a phone
    // ("Approve and ..."), so such a pair stacks instead.
    final bool fits = painter.width * 1.08 + _buttonChrome + 8 <= width;
    painter.dispose();
    return fits;
  }

  @override
  Widget build(BuildContext context) {
    final TpPalette palette = TpPalette.of(context);
    final Color critical = palette.critical.base;
    final Widget approve = TpButton.primary(
      key: approveKey,
      label: approveLabel,
      icon: approveIcon,
      isBusy: isApproving,
      onPressed: onApprove,
    );
    if (!showReturn) {
      return SizedBox(width: double.infinity, child: approve);
    }
    final Widget returnButton = SizedBox(
      height: buttonHeight,
      child: OutlinedButton.icon(
        key: returnKey,
        onPressed: onReturn,
        style: OutlinedButton.styleFrom(
          foregroundColor: critical,
          side: BorderSide(
            color: onReturn == null ? palette.border : critical,
            width: 1.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(TpRadius.md),
          ),
        ),
        icon: isReturning
            ? SizedBox(
                width: TpSizing.iconSm,
                height: TpSizing.iconSm,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: critical,
                ),
              )
            : TpIcon(returnIcon),
        label: Text(
          returnLabel,
          textAlign: TextAlign.center,
        ),
      ),
    );
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double half = (constraints.maxWidth - TpSpace.md) / 2;
        final bool sideBySide = _fits(context, approveLabel, half) &&
            _fits(context, returnLabel, half);
        if (!sideBySide) {
          // Narrow phones (320-390 dp) or long labels such as "Approve and
          // close": stack so neither label is cut. Approve stays on top.
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              approve,
              const SizedBox(height: TpSpace.sm),
              returnButton,
            ],
          );
        }
        return Row(
          children: <Widget>[
            Expanded(child: returnButton),
            const SizedBox(width: TpSpace.md),
            Expanded(child: approve),
          ],
        );
      },
    );
  }
}
