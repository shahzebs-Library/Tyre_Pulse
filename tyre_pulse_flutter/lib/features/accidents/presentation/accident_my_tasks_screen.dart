/// My accident tasks (C1): the open case steps owned by me ("Assigned to me")
/// and by my role in my country and site ("For my team"), overdue first.
///
/// The same `accident_my_tasks()` read the web inbox uses, so the phone and the
/// web list the same tasks. A tap opens the case workstream screen.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tyre_pulse/app/localization/tp_direction.dart';
import 'package:tyre_pulse/app/localization/tp_localizations.dart';
import 'package:tyre_pulse/app/router/routes.dart';
import 'package:tyre_pulse/app/theme/tp_colors.dart';
import 'package:tyre_pulse/app/theme/tp_spacing.dart';
import 'package:tyre_pulse/core/design_system/design_system.dart';
import 'package:tyre_pulse/core/permissions/roles.dart';
import 'package:tyre_pulse/features/accidents/accidents_providers.dart';
import 'package:tyre_pulse/features/accidents/data/accident_tasks_repository.dart';
import 'package:tyre_pulse/features/accidents/presentation/accident_copy.dart';
import 'package:tyre_pulse/features/accidents/presentation/accident_ui.dart';
import 'package:tyre_pulse/features/approvals/presentation/widgets/queue_list_kit.dart';

abstract final class AccidentMyTasksScreenKeys {
  static Key row(String workstreamId) =>
      Key('accident.tasks.row.$workstreamId');
  static const Key mine = Key('accident.tasks.mine');
  static const Key team = Key('accident.tasks.team');
}

class AccidentMyTasksScreen extends ConsumerWidget {
  const AccidentMyTasksScreen({required this.route, super.key});
  final AccidentTasksRoute route;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<AccidentTasksResult> tasks =
        ref.watch(accidentMyTasksProvider);
    return TpScaffold(
      backgroundColor: TpPalette.of(context).background,
      appBar: TpAppBar(title: l10n.accidentTasksTitle),
      body: switch (tasks) {
        AsyncData<AccidentTasksResult>(:final AccidentTasksResult value) =>
          _List(result: value),
        AsyncError<AccidentTasksResult>(:final Object error) => TpErrorState(
            error: accidentAppError(error, AccidentCopy.of(context)),
            onRetry: () => ref.invalidate(accidentMyTasksProvider),
          ),
        _ => TpLoadingState(message: l10n.accidentTasksLoading),
      },
    );
  }
}

class _List extends ConsumerWidget {
  const _List({required this.result});
  final AccidentTasksResult result;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (!result.available) {
      return TpEmptyState(
        icon: Icons.assignment_late_outlined,
        title: l10n.accidentTasksTitle,
        message: l10n.accidentTasksNotOn,
      );
    }
    if (result.tasks.isEmpty) {
      return RefreshIndicator(
        onRefresh: () async => ref.invalidate(accidentMyTasksProvider),
        child: ListView(
          children: <Widget>[
            SizedBox(
              height: 420,
              child: TpEmptyState(
                icon: Icons.task_alt_outlined,
                title: l10n.accidentTasksTitle,
                message: l10n.accidentTasksEmpty,
              ),
            ),
          ],
        ),
      );
    }
    final List<AccidentTask> mine =
        result.tasks.where((AccidentTask t) => t.assignedToMe).toList();
    final List<AccidentTask> team =
        result.tasks.where((AccidentTask t) => !t.assignedToMe).toList();
    final TpPalette palette = TpPalette.of(context);
    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(accidentMyTasksProvider),
      child: ListView(
        padding: const EdgeInsets.only(bottom: TpSpace.xxxl),
        children: <Widget>[
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              TpSpace.lg,
              TpSpace.md,
              TpSpace.lg,
              0,
            ),
            child: Text(
              l10n.accidentTasksSummary(
                '${result.tasks.length}',
                '${result.overdueCount}',
              ),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: result.overdueCount > 0
                        ? palette.forStatus(TpStatus.critical).base
                        : palette.textSecondary,
                  ),
            ),
          ),
          // The totals are said once, in the line above; the groups only
          // name who the work is for (owner, 2026-11-29).
          if (mine.isNotEmpty) ...<Widget>[
            QueueSectionHeader(
              key: AccidentMyTasksScreenKeys.mine,
              title: l10n.accidentTasksAssignedToMe,
              padding: _sectionPadding,
            ),
            ..._cards(mine),
          ],
          if (team.isNotEmpty) ...<Widget>[
            QueueSectionHeader(
              key: AccidentMyTasksScreenKeys.team,
              title: l10n.accidentTasksForMyTeam,
              padding: _sectionPadding,
            ),
            ..._cards(team),
          ],
        ],
      ),
    );
  }

  static const EdgeInsetsGeometry _sectionPadding =
      EdgeInsetsDirectional.fromSTEB(
    TpSpace.lg,
    TpSpace.xl,
    TpSpace.lg,
    TpSpace.sm,
  );

  /// One card per task with space between (owner, 2026-11-29).
  static List<Widget> _cards(List<AccidentTask> tasks) => <Widget>[
        for (int i = 0; i < tasks.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(height: TpSpace.sm),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: TpSpace.lg),
            child: _TaskRow(task: tasks[i]),
          ),
        ],
      ];
}

class _TaskRow extends StatelessWidget {
  const _TaskRow({required this.task});
  final AccidentTask task;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ({String label, TpStatus status}) sla = accidentTaskSla(l10n, task);
    final String? due = task.dueAt == null
        ? null
        : MaterialLocalizations.of(context).formatShortMonthDay(task.dueAt!);
    final String step =
        workstreamLabel(AccidentCopy.of(context), task.workstreamKey);
    // A step with no target is a plain fact: said in quiet text, not a tag.
    final bool tagged = sla.status != TpStatus.unknown;
    final TpPalette palette = TpPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final TextStyle? muted =
        text.bodySmall?.copyWith(color: palette.textSecondary);
    final String where = <String>[
      if (task.assetNo != null) TpDirection.isolateLtr(task.assetNo!),
      if (task.site != null) TpDirection.isolateLtr(task.site!),
    ].join(' • ');
    final List<String> lines = <String>[
      if (tagged) step else '$step • ${sla.label}',
      if (where.isNotEmpty) where,
      // Its own line: a Latin asset code in the same line would let the
      // bidi algorithm split "2 days" apart in Arabic.
      l10n.accidentTasksInStep(accidentTaskDaysLabel(l10n, task.daysInStep)),
      if (!task.assignedToMe && task.ownerRole != null)
        accidentTaskRoleLabel(l10n, task.ownerRole!),
    ];
    // Same card shape as the accident register (owner, 2026-11-29): title
    // and due date, quiet facts, then the one chip line at the bottom.
    return Material(
      key: AccidentMyTasksScreenKeys.row(task.workstreamId),
      color: palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(TpRadius.lg),
        side: BorderSide(color: palette.border, width: TpBorderWidth.hairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(
          AccidentCaseRoute(accidentId: AccidentId(task.accidentId)).location,
        ),
        child: Padding(
          padding: const EdgeInsets.all(TpSpace.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            task.referenceNo == null
                                ? step
                                : l10n.accidentTasksCase(
                                    TpDirection.isolateLtr(task.referenceNo!),
                                  ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: text.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              height: 1.2,
                            ),
                          ),
                        ),
                        if (due != null) ...<Widget>[
                          const SizedBox(width: TpSpace.sm),
                          Text(l10n.accidentTasksDue(due), style: muted),
                        ],
                      ],
                    ),
                    for (final String line in lines) ...<Widget>[
                      const SizedBox(height: TpSpace.xs),
                      Text(line, style: muted),
                    ],
                    if (tagged) ...<Widget>[
                      const SizedBox(height: TpSpace.sm),
                      QueueStatusTag(label: sla.label, status: sla.status),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: TpSpace.xs),
              Padding(
                padding: const EdgeInsets.only(top: TpSpace.xs),
                child: Icon(Icons.chevron_right, color: palette.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The stored role name ("Fleet Supervisor") in the reader's language. A role
/// the catalog does not carry (a custom role) shows exactly as stored.
String accidentTaskRoleLabel(AppLocalizations l10n, String stored) {
  final RoleId? id = UserRole.fromDatabase(stored).id;
  if (id == null) return stored;
  for (final String pair in l10n.accidentTasksRoleNames.split('~')) {
    final int eq = pair.indexOf('=');
    if (eq > 0 && pair.substring(0, eq) == id.token) {
      return pair.substring(eq + 1);
    }
  }
  return stored;
}

/// SLA badge label + tone for one task. Mirrors the web slaStateLabel().
({String label, TpStatus status}) accidentTaskSla(
  AppLocalizations l10n,
  AccidentTask task,
) {
  if (task.overdue || task.slaState == 'breached') {
    return (label: l10n.accidentTasksOverdue, status: TpStatus.critical);
  }
  return switch (task.slaState) {
    'warning' => (label: l10n.accidentTasksDueSoon, status: TpStatus.warning),
    'running' || 'met' => (
        label: l10n.accidentTasksOnTime,
        status: TpStatus.ok
      ),
    _ => (label: l10n.accidentTasksNoTarget, status: TpStatus.unknown),
  };
}

/// "today" / "3.5 days".
String accidentTaskDaysLabel(AppLocalizations l10n, num? days) {
  if (days == null || days < 1) return l10n.accidentTasksToday;
  final num rounded = (days * 10).round() / 10;
  // A whole number is passed as an int so it reads "3 days", not "3.0".
  return l10n.accidentTasksDays(
    rounded == rounded.roundToDouble() ? rounded.toInt() : rounded,
  );
}
