/// The building blocks of the full handover wizard: the previous-shift card,
/// one walk-around row, one equipment row and one document row. Stateless -
/// the wizard owns every value and passes changes back up.
library;

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:tyre_pulse/app/localization/tp_direction.dart';
import 'package:tyre_pulse/app/theme/tp_colors.dart';
import 'package:tyre_pulse/app/theme/tp_spacing.dart';
import 'package:tyre_pulse/core/design_system/design_system.dart';
import 'package:tyre_pulse/features/handover/data/handover_remote_repository.dart';
import 'package:tyre_pulse/features/handover/domain/handover_inspection.dart';
import 'package:tyre_pulse/features/handover/presentation/handover_full_copy.dart';
import 'package:tyre_pulse/features/handover/presentation/handover_ui.dart';

String _num(double v) =>
    v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();

/// Three-way OK / Defect / N/A, or any small choice where "nothing picked
/// yet" must look different from a pick.
///
/// The options share one row when every label fits its share of the width.
/// When a label would be cut (a long Arabic or Urdu word, a 320 dp phone, a
/// large text size), the options are split into rows of two, and as a last
/// resort one per row, so no label is ever shortened to "Excell...".
class HandoverChoice<T> extends StatelessWidget {
  const HandoverChoice({
    required this.value,
    required this.options,
    required this.onChanged,
    super.key,
  });

  final T? value;
  final List<(T, String, IconData?)> options;
  final ValueChanged<T> onChanged;

  /// Width one segment needs to show its label on one line: the label, the
  /// icon and gap, the segment's own side padding, plus a share of the
  /// track's 3 px inset on each side.
  static double _segmentWidth(
    BuildContext context,
    String label,
    bool hasIcon,
  ) {
    final TextStyle? base = Theme.of(context).textTheme.labelMedium;
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: label,
        style: base?.copyWith(fontWeight: FontWeight.w700),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final double icon = hasIcon ? TpSizing.iconSm + TpSpace.xs : 0;
    return painter.width + icon + TpSpace.lg * 2 + 2;
  }

  /// How many options go on one row so that every label fits.
  int _perRow(BuildContext context, double maxWidth) {
    final double needed = options
        .map(
          ((T, String, IconData?) o) =>
              _segmentWidth(context, o.$2, o.$3 != null),
        )
        .fold<double>(0, (double a, double b) => a > b ? a : b);
    // 6 = the track's 3 px inset on both sides.
    final double usable = maxWidth - 6;
    if (needed * options.length <= usable) return options.length;
    // Rows of two read as a grid; one per row is the last resort.
    if (options.length > 2 && needed * 2 <= usable) return 2;
    return 1;
  }

  Widget _track(List<(T, String, IconData?)> slice) {
    return TpSegmented<T?>(
      expanded: true,
      value: value,
      options: <TpSegmentedOption<T?>>[
        for (final (T v, String label, IconData? icon) in slice)
          TpSegmentedOption<T?>(value: v, label: label, icon: icon),
      ],
      onChanged: (T? v) {
        if (v != null) onChanged(v);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final int perRow = constraints.hasBoundedWidth
            ? _perRow(context, constraints.maxWidth)
            : options.length;
        if (perRow >= options.length) return _track(options);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (int i = 0; i < options.length; i += perRow) ...<Widget>[
              if (i > 0) const SizedBox(height: TpSpace.xs),
              _track(
                options.sublist(
                  i,
                  i + perRow > options.length ? options.length : i + perRow,
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// What the last handover of the vehicle left behind, and the receiver's
/// "I reviewed these" tick.
class HandoverPreviousIssuesCard extends StatelessWidget {
  const HandoverPreviousIssuesCard({
    required this.loading,
    required this.result,
    required this.reviewed,
    required this.onReviewed,
    required this.onRetry,
    super.key,
  });

  final bool loading;
  final HandoverOpenIssuesResult? result;
  final bool reviewed;
  final ValueChanged<bool> onReviewed;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final HandoverFullCopy copy = HandoverFullCopy.of(context);
    final TpPalette palette = TpPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    if (loading) {
      return TpCard(
        child: Row(
          children: <Widget>[
            const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: TpSpace.md),
            Expanded(child: Text(copy('prevLoading'))),
          ],
        ),
      );
    }
    final HandoverOpenIssuesResult? r = result;
    if (r == null || r.status != HandoverOpenIssuesStatus.loaded) {
      final String message = switch (r?.status) {
        HandoverOpenIssuesStatus.unavailable => copy('prevUnavailable'),
        HandoverOpenIssuesStatus.offline => copy('prevOffline'),
        null => copy('prevNeedVehicle'),
        _ => copy('prevFailed'),
      };
      return TpCard(
        key: const Key('handover.previous.notLoaded'),
        background: palette.forStatus(TpStatus.info).soft,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(message),
            if (r != null &&
                r.status != HandoverOpenIssuesStatus.unavailable) ...<Widget>[
              const SizedBox(height: TpSpace.sm),
              TpButton.secondary(
                label: copy('prevRetry'),
                icon: Icons.refresh,
                onPressed: onRetry,
              ),
            ],
          ],
        ),
      );
    }
    final HandoverOpenIssues? issues = r.issues;
    if (issues == null) {
      return TpCard(
        key: const Key('handover.previous.none'),
        child: Text(copy('prevNone')),
      );
    }
    final List<String> readings = <String>[
      if (issues.odometerKm != null) '${_num(issues.odometerKm!)} km',
      if (issues.hourMeter != null) '${_num(issues.hourMeter!)} h',
      if (issues.fuelLevelPct != null) '${_num(issues.fuelLevelPct!)}%',
    ];
    final String? when = formatHandoverDateTime(issues.handoverAt);
    final TpStatusColors critical = palette.forStatus(TpStatus.critical);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        TpCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (issues.fromDriver != null)
                Text(copy.prevBy(issues.fromDriver!), style: text.titleSmall),
              if (when != null)
                Text(
                  copy.prevAt(when),
                  style: text.bodySmall?.copyWith(color: palette.textMuted),
                ),
              if (issues.fitToDrive == false) ...<Widget>[
                const SizedBox(height: TpSpace.sm),
                TpCard(
                  background: critical.soft,
                  borderColor: critical.base,
                  padding: const EdgeInsets.all(TpSpace.sm),
                  child: Row(
                    children: <Widget>[
                      Icon(Icons.report_problem_outlined, color: critical.base),
                      const SizedBox(width: TpSpace.sm),
                      Expanded(
                        child: Text(
                          copy('prevUnfit'),
                          style:
                              text.bodyMedium?.copyWith(color: critical.onSoft),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: TpSpace.sm),
              Text(copy('prevDefects'), style: text.labelLarge),
              if (issues.defects.isEmpty)
                Text(copy('none'), style: text.bodySmall)
              else
                for (final Map<String, Object?> d in issues.defects)
                  Padding(
                    padding: const EdgeInsets.only(top: TpSpace.xs),
                    child: Text(
                      '• ${copy.itemKey('${d['key'] ?? d['item'] ?? ''}')}'
                      '${(d['note'] ?? '').toString().trim().isEmpty ? '' : ' - ${d['note']}'}',
                      style: text.bodyMedium,
                    ),
                  ),
              if (issues.missingEquipment.isNotEmpty) ...<Widget>[
                const SizedBox(height: TpSpace.sm),
                Text(copy('reviewEquipmentMissing'), style: text.labelLarge),
                Text(
                  issues.missingEquipment.map(copy.itemKey).join(', '),
                  style: text.bodyMedium,
                ),
              ],
              const SizedBox(height: TpSpace.sm),
              Text(copy('prevDamage'), style: text.labelLarge),
              Text(
                issues.damageCount == 0
                    ? copy('none')
                    : copy.prevDamageCount(issues.damageCount),
                style: text.bodySmall,
              ),
              if (readings.isNotEmpty) ...<Widget>[
                const SizedBox(height: TpSpace.sm),
                Text(copy('prevReadings'), style: text.labelLarge),
                Text(
                  readings.map(TpDirection.isolateLtr).join('  ·  '),
                  style: text.bodyMedium,
                ),
              ],
              if (issues.notes != null) ...<Widget>[
                const SizedBox(height: TpSpace.sm),
                Text(copy('prevNotes'), style: text.labelLarge),
                Text(issues.notes!, style: text.bodySmall),
              ],
              if (!issues.hasIssues) ...<Widget>[
                const SizedBox(height: TpSpace.sm),
                Text(
                  copy('prevNoIssues'),
                  style: text.bodySmall?.copyWith(color: palette.textMuted),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: TpSpace.sm),
        TpCard(
          padding: EdgeInsets.zero,
          borderColor: reviewed ? palette.primary : null,
          child: Material(
            type: MaterialType.transparency,
            child: CheckboxListTile(
              key: const Key('handover.previous.reviewed'),
              value: reviewed,
              onChanged: (bool? v) => onReviewed(v ?? false),
              title: Text(copy('prevReviewed')),
              controlAffinity: ListTileControlAffinity.leading,
            ),
          ),
        ),
      ],
    );
  }
}

/// One walk-around item: OK / Defect / N/A, and for a defect the note and
/// the photo it needs.
class HandoverChecklistRow extends StatelessWidget {
  const HandoverChecklistRow({
    required this.item,
    required this.entry,
    required this.onResult,
    required this.onNote,
    required this.onPhoto,
    this.photoBusy = false,
    super.key,
  });

  final HandoverCheckItem item;
  final HandoverCheckEntry? entry;
  final ValueChanged<HandoverCheckResult> onResult;
  final ValueChanged<String> onNote;
  final VoidCallback onPhoto;
  final bool photoBusy;

  @override
  Widget build(BuildContext context) {
    final HandoverFullCopy copy = HandoverFullCopy.of(context);
    final TpPalette palette = TpPalette.of(context);
    final HandoverCheckEntry? e = entry;
    final bool defect = e?.isDefect ?? false;
    final TpStatusColors critical = palette.forStatus(TpStatus.critical);
    final String? localPath = e?.photoLocalPath;
    return TpCard(
      padding: const EdgeInsets.all(TpSpace.md),
      borderColor: defect ? critical.base : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            copy.checkItem(item),
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: TpSpace.sm),
          HandoverChoice<HandoverCheckResult>(
            key: Key('handover.check.${item.key}'),
            value: e?.result,
            options: <(HandoverCheckResult, String, IconData?)>[
              (HandoverCheckResult.ok, copy('check_ok'), Icons.check),
              (
                HandoverCheckResult.defect,
                copy('check_defect'),
                Icons.warning_amber_rounded
              ),
              (HandoverCheckResult.notApplicable, copy('check_na'), null),
            ],
            onChanged: onResult,
          ),
          if (defect) ...<Widget>[
            const SizedBox(height: TpSpace.sm),
            TextFormField(
              key: Key('handover.check.${item.key}.note'),
              initialValue: e?.note ?? '',
              onChanged: onNote,
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: copy('defectNote'),
                errorText:
                    (e?.hasNote ?? false) ? null : copy('defectNeedsNote'),
              ),
            ),
            const SizedBox(height: TpSpace.sm),
            Row(
              children: <Widget>[
                if (localPath != null && File(localPath).existsSync())
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: TpSpace.sm),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(TpRadius.sm),
                      child: Image.file(
                        File(localPath),
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                        cacheWidth: 168,
                      ),
                    ),
                  ),
                Expanded(
                  child: TpButton.secondary(
                    label: (e?.hasPhoto ?? false)
                        ? copy('defectPhotoRetake')
                        : copy('defectPhoto'),
                    icon: Icons.photo_camera_outlined,
                    isBusy: photoBusy,
                    onPressed: photoBusy ? null : onPhoto,
                  ),
                ),
              ],
            ),
            if (!(e?.hasPhoto ?? false))
              Padding(
                padding: const EdgeInsets.only(top: TpSpace.xs),
                child: Text(
                  copy('defectNeedsPhoto'),
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: critical.base),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// One equipment item: present / missing, a count for keys, an expiry date
/// for the fire extinguisher.
class HandoverEquipmentRow extends StatelessWidget {
  const HandoverEquipmentRow({
    required this.item,
    required this.entry,
    required this.onChanged,
    required this.onPickExpiry,
    required this.today,
    super.key,
  });

  final HandoverEquipmentItem item;
  final HandoverEquipmentEntry? entry;
  final ValueChanged<HandoverEquipmentEntry> onChanged;
  final VoidCallback onPickExpiry;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final HandoverFullCopy copy = HandoverFullCopy.of(context);
    final TpPalette palette = TpPalette.of(context);
    final HandoverEquipmentEntry current =
        entry ?? HandoverEquipmentEntry(item: item);
    final TextTheme text = Theme.of(context).textTheme;
    final bool expired = current.isExpired(today);
    return TpCard(
      padding: const EdgeInsets.all(TpSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(copy.equipment(item), style: text.titleSmall),
          const SizedBox(height: TpSpace.sm),
          if (item.isCounted)
            Row(
              children: <Widget>[
                Expanded(child: Text(copy('count'))),
                IconButton.outlined(
                  key: Key('handover.equipment.${item.key}.minus'),
                  tooltip: '-',
                  onPressed: (current.count ?? 0) <= 0
                      ? null
                      : () => onChanged(
                            current.copyWith(
                              count: (current.count ?? 0) - 1,
                              present: (current.count ?? 0) - 1 > 0,
                            ),
                          ),
                  icon: const Icon(Icons.remove),
                ),
                SizedBox(
                  width: 48,
                  child: Text(
                    current.count == null ? '-' : '${current.count}',
                    textAlign: TextAlign.center,
                    style: text.titleMedium,
                  ),
                ),
                IconButton.outlined(
                  key: Key('handover.equipment.${item.key}.plus'),
                  tooltip: '+',
                  onPressed: () => onChanged(
                    current.copyWith(
                      count: (current.count ?? 0) + 1,
                      present: true,
                    ),
                  ),
                  icon: const Icon(Icons.add),
                ),
              ],
            )
          else
            HandoverChoice<bool>(
              key: Key('handover.equipment.${item.key}'),
              value: current.present,
              options: <(bool, String, IconData?)>[
                (true, copy('present'), Icons.check),
                (false, copy('missing'), Icons.close),
              ],
              onChanged: (bool v) => onChanged(current.copyWith(present: v)),
            ),
          if (item.hasExpiry && current.present != false) ...<Widget>[
            const SizedBox(height: TpSpace.sm),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    '${copy('expiry')}: ${current.expiry ?? '-'}',
                    style: text.bodyMedium?.copyWith(
                      color: expired
                          ? palette.forStatus(TpStatus.critical).base
                          : null,
                    ),
                  ),
                ),
                if (expired)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: TpSpace.sm),
                    child: TpStatusChip(
                      status: TpStatus.critical,
                      label: copy('expired'),
                      isCompact: true,
                    ),
                  ),
                TextButton.icon(
                  onPressed: onPickExpiry,
                  icon: const Icon(Icons.event_outlined),
                  label: Text(copy('pickDate')),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// One document: in the vehicle or not.
class HandoverDocumentRow extends StatelessWidget {
  const HandoverDocumentRow({
    required this.item,
    required this.carried,
    required this.onChanged,
    super.key,
  });

  final HandoverDocumentItem item;
  final bool? carried;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final HandoverFullCopy copy = HandoverFullCopy.of(context);
    return TpCard(
      padding: const EdgeInsets.all(TpSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            copy.document(item),
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: TpSpace.sm),
          HandoverChoice<bool>(
            key: Key('handover.document.${item.key}'),
            value: carried,
            options: <(bool, String, IconData?)>[
              (true, copy('carried'), Icons.check),
              (false, copy('notCarried'), Icons.close),
            ],
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
