/// The list of concerns. For a driver: their own cases plus anything still
/// waiting on the phone to be sent. For a fleet pool role: the cases in their
/// area that are NOT sensitive (the database never returns a sensitive one to
/// them). Same screen; the row-level security decides the rows.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tyre_pulse/app/theme/tp_colors.dart';
import 'package:tyre_pulse/app/theme/tp_spacing.dart';
import 'package:tyre_pulse/core/design_system/design_system.dart';
import 'package:tyre_pulse/features/driver_concerns/data/driver_concern_repository.dart';
import 'package:tyre_pulse/features/driver_concerns/domain/driver_concern_rules.dart';
import 'package:tyre_pulse/features/driver_concerns/presentation/concern_detail_screen.dart';
import 'package:tyre_pulse/features/driver_concerns/presentation/driver_concerns_copy.dart';
import 'package:tyre_pulse/features/driver_concerns/presentation/driver_list_ui.dart';
import 'package:tyre_pulse/features/driver_concerns/presentation/raise_concern_screen.dart';

abstract final class MyConcernsKeys {
  static const Key raise = Key('dc.list.raise');
  static Key row(String id) => Key('dc.list.row.$id');
}

class MyConcernsScreen extends ConsumerStatefulWidget {
  const MyConcernsScreen({this.handlerView = false, super.key});

  /// True for the fleet pool roles: no Raise button, a different title.
  final bool handlerView;

  @override
  ConsumerState<MyConcernsScreen> createState() => _MyConcernsScreenState();
}

class _MyConcernsScreenState extends ConsumerState<MyConcernsScreen> {
  List<DriverConcern> _rows = const <DriverConcern>[];
  List<ConcernDraft> _pending = const <ConcernDraft>[];
  bool _loading = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final DriverConcernRepository repo =
        ref.read(driverConcernRepositoryProvider);
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      if (!widget.handlerView) await repo.flushOutbox();
      final List<DriverConcern> rows = await repo.list();
      final List<ConcernDraft> pending =
          widget.handlerView ? const <ConcernDraft>[] : await repo.pending();
      if (!mounted) return;
      setState(() {
        _rows = rows;
        _pending = pending;
        _loading = false;
      });
    } on Object catch (e) {
      final List<ConcernDraft> pending =
          widget.handlerView ? const <ConcernDraft>[] : await repo.pending();
      if (!mounted) return;
      setState(() {
        _error = e;
        _pending = pending;
        _loading = false;
      });
    }
  }

  Future<void> _raise() async {
    final bool? sent = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => const RaiseConcernScreen()),
    );
    if (sent == true) unawaited(_load());
  }

  @override
  Widget build(BuildContext context) {
    final DriverConcernsCopy c = DriverConcernsCopy.of(context);
    final TpPalette palette = TpPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final MaterialLocalizations dates = MaterialLocalizations.of(context);
    final DateTime now = DateTime.now();
    String? day(DateTime? at) =>
        at == null ? null : dates.formatShortDate(at.toLocal());
    return TpScaffold(
      appBar: TpAppBar(
        title: widget.handlerView ? c('handlerTitle') : c('title'),
        onBack: () => Navigator.of(context).maybePop(),
      ),
      floatingActionButton: widget.handlerView
          ? null
          : FloatingActionButton.extended(
              key: MyConcernsKeys.raise,
              onPressed: _raise,
              icon: const Icon(Icons.add_comment_outlined),
              label: Text(c('raise')),
            ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          // Bottom room so the last card clears the Raise button.
          padding: const EdgeInsetsDirectional.fromSTEB(
            TpSpace.lg,
            TpSpace.md,
            TpSpace.lg,
            TpSpace.huge * 2,
          ),
          children: <Widget>[
            if (_loading && _rows.isEmpty)
              const Padding(
                padding: EdgeInsets.all(TpSpace.xxxl),
                child: Center(child: CircularProgressIndicator()),
              ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: TpSpace.sm),
                child: TpCard(
                  padding: const EdgeInsets.all(TpSpace.md),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.cloud_off_outlined,
                        color: palette.textSecondary,
                      ),
                      const SizedBox(width: TpSpace.md),
                      Expanded(child: Text(c('error'))),
                      TextButton(onPressed: _load, child: Text(c('retry'))),
                    ],
                  ),
                ),
              ),
            // Waiting on this phone: the same card as a sent case, with
            // Retry / Discard on its status line.
            for (final ConcernDraft d in _pending)
              DriverListCard(
                icon: categoryFor(d.category)?.icon ?? Icons.help_outline,
                title: c('subtype.${d.subtype}'),
                date: day(d.createdAt),
                meta: c('category.${d.category}'),
                chips: <Widget>[
                  TpStatusChip(
                    status:
                        d.error == null ? TpStatus.warning : TpStatus.critical,
                    label: d.error == null ? c('pending') : c('failed'),
                    isCompact: true,
                  ),
                ],
                note: d.error == null
                    ? null
                    : d.error == 'photo_missing'
                        ? c('photoMissing')
                        : d.error,
                actions: <Widget>[
                  IconButton(
                    tooltip: c('retry'),
                    icon: const Icon(Icons.refresh),
                    onPressed: () async {
                      await ref
                          .read(driverConcernRepositoryProvider)
                          .retry(d.clientUuid);
                      unawaited(_load());
                    },
                  ),
                  IconButton(
                    tooltip: c('discard'),
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      await ref
                          .read(driverConcernRepositoryProvider)
                          .discard(d.clientUuid);
                      unawaited(_load());
                    },
                  ),
                ],
              ),
            if (!_loading &&
                _error == null &&
                _rows.isEmpty &&
                _pending.isEmpty)
              Padding(
                padding: const EdgeInsets.all(TpSpace.xxxl),
                child: Center(
                  child: Text(
                    widget.handlerView ? c('emptyHandler') : c('emptyMine'),
                    textAlign: TextAlign.center,
                    style:
                        text.bodyMedium?.copyWith(color: palette.textSecondary),
                  ),
                ),
              ),
            for (final DriverConcern r in _rows) _row(context, c, r, now, day),
            if (!widget.handlerView)
              Padding(
                padding: const EdgeInsets.only(top: TpSpace.md),
                child: Text(
                  c('labourOffice'),
                  style: text.bodySmall?.copyWith(color: palette.textSecondary),
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// One case. The status is a chip only when it asks something of the
  /// reader (an answer to see and sign, a late deadline) or is good news
  /// (accepted); any other status is quiet text on the meta line.
  Widget _row(
    BuildContext context,
    DriverConcernsCopy c,
    DriverConcern r,
    DateTime now,
    String? Function(DateTime?) day,
  ) {
    final String status = c('status.${r.status}');
    final TpStatus? statusTone = switch (r.status) {
      'outcome_shared' when !widget.handlerView => TpStatus.warning,
      'proposed' when widget.handlerView => TpStatus.warning,
      'accepted' => TpStatus.ok,
      _ => null,
    };
    final ConcernDeadline? due = deadlineState(r, now);
    return DriverListCard(
      key: MyConcernsKeys.row(r.id),
      icon: categoryFor(r.category)?.icon ?? Icons.help_outline,
      title: c('subtype.${r.subtype}'),
      date: day(r.createdAt),
      meta: <String>[
        r.caseNo,
        c('category.${r.category}'),
        if (widget.handlerView) c('level.${r.level}'),
        if (statusTone == null) status,
      ].join(' · '),
      chips: <Widget>[
        if (statusTone != null)
          TpStatusChip(status: statusTone, label: status, isCompact: true),
        if (due == ConcernDeadline.overdue)
          TpStatusChip(
            status: TpStatus.critical,
            label: c('overdue'),
            isCompact: true,
          )
        else if (due == ConcernDeadline.dueSoon)
          TpStatusChip(
            status: TpStatus.warning,
            label: c('dueSoon'),
            isCompact: true,
          ),
      ],
      onTap: () async {
        await Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (_) => ConcernDetailScreen(concernId: r.id),
          ),
        );
        unawaited(_load());
      },
    );
  }
}
