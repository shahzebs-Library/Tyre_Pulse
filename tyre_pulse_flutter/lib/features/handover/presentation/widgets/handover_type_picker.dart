/// The "what kind of handover?" picker: one card per handover type with a
/// one-line hint, and the day / night shift chips when the type is a shift
/// change. Two cards per row on a phone, more on a wide screen; the labels
/// wrap rather than clip, so it stays usable on the smallest phones and at a
/// large text size.
library;

import 'package:flutter/material.dart';
import 'package:tyre_pulse/app/theme/tp_colors.dart';
import 'package:tyre_pulse/app/theme/tp_spacing.dart';
import 'package:tyre_pulse/core/design_system/design_system.dart';
import 'package:tyre_pulse/features/handover/domain/handover_inspection.dart';
import 'package:tyre_pulse/features/handover/domain/handover_payload.dart';
import 'package:tyre_pulse/features/handover/presentation/handover_full_copy.dart';

IconData handoverTypeIcon(HandoverType type) => switch (type) {
      HandoverType.shiftChange => Icons.schedule,
      HandoverType.reassignment => Icons.people_alt_outlined,
      HandoverType.toWorkshop => Icons.build_outlined,
      HandoverType.fromWorkshop => Icons.build_circle_outlined,
      HandoverType.siteTransfer => Icons.alt_route,
      HandoverType.yardIn => Icons.local_parking,
      HandoverType.yardOut => Icons.exit_to_app,
      HandoverType.checkout => Icons.logout,
      HandoverType.checkin => Icons.login,
    };

class HandoverTypePicker extends StatelessWidget {
  const HandoverTypePicker({
    required this.value,
    required this.onTypeChanged,
    required this.onShiftChanged,
    this.shift,
    super.key,
  });

  final HandoverType value;
  final HandoverShift? shift;
  final ValueChanged<HandoverType> onTypeChanged;
  final ValueChanged<HandoverShift> onShiftChanged;

  @override
  Widget build(BuildContext context) {
    final HandoverFullCopy copy = HandoverFullCopy.of(context);
    final List<HandoverType> types = <HandoverType>[
      ...HandoverType.offered,
      // An old draft keeps its old type visible so it is not silently changed.
      if (value.isLegacy) value,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(copy('typeTitle'), style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: TpSpace.sm),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final int columns = constraints.maxWidth >= 720
                ? 4
                : constraints.maxWidth >= 480
                    ? 3
                    : 2;
            const double gap = TpSpace.sm;
            final double width =
                (constraints.maxWidth - gap * (columns - 1)) / columns;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: <Widget>[
                for (final HandoverType t in types)
                  SizedBox(
                    width: width,
                    child: _TypeCard(
                      key: Key('handover.type.${t.key}'),
                      type: t,
                      label: copy.type(t),
                      hint: copy.typeHint(t),
                      selected: t == value,
                      onTap: () => onTypeChanged(t),
                    ),
                  ),
              ],
            );
          },
        ),
        if (value.needsShift) ...<Widget>[
          const SizedBox(height: TpSpace.md),
          Text(copy('shift'), style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: TpSpace.xs),
          TpSegmented<HandoverShift?>(
            key: const Key('handover.shift'),
            expanded: true,
            value: shift,
            options: <TpSegmentedOption<HandoverShift?>>[
              TpSegmentedOption<HandoverShift?>(
                value: HandoverShift.day,
                label: copy.shift(HandoverShift.day),
                icon: Icons.wb_sunny_outlined,
              ),
              TpSegmentedOption<HandoverShift?>(
                value: HandoverShift.night,
                label: copy.shift(HandoverShift.night),
                icon: Icons.nightlight_outlined,
              ),
            ],
            onChanged: (HandoverShift? s) {
              if (s != null) onShiftChanged(s);
            },
          ),
        ],
      ],
    );
  }
}

class _TypeCard extends StatelessWidget {
  const _TypeCard({
    required this.type,
    required this.label,
    required this.hint,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final HandoverType type;
  final String label;
  final String hint;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final TpPalette palette = TpPalette.of(context);
    return Semantics(
      selected: selected,
      button: true,
      child: TpCard(
        onTap: onTap,
        padding: const EdgeInsets.all(TpSpace.md),
        background: selected ? palette.primarySoft : null,
        borderColor: selected ? palette.primary : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  handoverTypeIcon(type),
                  color: selected ? palette.primary : palette.textMuted,
                ),
                const Spacer(),
                if (selected)
                  Icon(Icons.check_circle, color: palette.primary, size: 20),
              ],
            ),
            const SizedBox(height: TpSpace.xs),
            Text(
              label,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            if (hint.isNotEmpty)
              Text(
                hint,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: palette.textMuted),
              ),
          ],
        ),
      ),
    );
  }
}
