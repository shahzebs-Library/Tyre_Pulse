/// One concern: what was written and the answer, both shown exactly as written
/// (never machine-translated), the mandatory
/// "I have seen this" step, then a signature and Accept / Not accepted.
/// Not accepted moves the case up a level; the driver keeps the right to go to
/// the labour office and the screen says so. Withdraw and reopen (inside the
/// window) are here too. A fleet pool role sees the minimal handler actions.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show Supabase;
import 'package:tyre_pulse/app/theme/tp_colors.dart';
import 'package:tyre_pulse/app/theme/tp_spacing.dart';
import 'package:tyre_pulse/core/design_system/design_system.dart';
import 'package:tyre_pulse/features/driver_concerns/data/driver_concern_repository.dart';
import 'package:tyre_pulse/features/driver_concerns/domain/driver_concern_rules.dart';
import 'package:tyre_pulse/features/driver_concerns/presentation/driver_concerns_copy.dart';
import 'package:tyre_pulse/features/driver_concerns/presentation/driver_list_ui.dart';
import 'package:tyre_pulse/features/inspections/presentation/widgets/inspection_signature_pad.dart';

abstract final class ConcernDetailKeys {
  static const Key seen = Key('dc.detail.seen');
  static const Key accept = Key('dc.detail.accept');
  static const Key notAccept = Key('dc.detail.notAccept');
  static const Key withdraw = Key('dc.detail.withdraw');
  static const Key reopen = Key('dc.detail.reopen');
}

class ConcernDetailScreen extends ConsumerStatefulWidget {
  const ConcernDetailScreen({required this.concernId, super.key});
  final String concernId;

  @override
  ConsumerState<ConcernDetailScreen> createState() =>
      _ConcernDetailScreenState();
}

class _ConcernDetailScreenState extends ConsumerState<ConcernDetailScreen> {
  ConcernDetail? _detail;
  Object? _error;
  bool _busy = false;
  String? _signature;
  bool _driverPresent = false;
  final TextEditingController _reason = TextEditingController();
  final TextEditingController _note = TextEditingController();
  List<String> _photoUrls = const <String>[];

  DriverConcernRepository get _repo =>
      ref.read(driverConcernRepositoryProvider);

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _reason.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final ConcernDetail d = await _repo.get(widget.concernId);
      final List<String?> urls = await Future.wait(
        d.concern.photos.map(_repo.signedPhotoUrl),
      );
      if (!mounted) return;
      setState(() {
        _detail = d;
        _error = null;
        _photoUrls = urls.whereType<String>().toList();
      });
    } on Object catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  void _snack(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _run(
    String action, [
    Map<String, Object?> payload = const <String, Object?>{},
  ]) async {
    final DriverConcernsCopy c = DriverConcernsCopy.of(context);
    final ConcernDetail? d = _detail;
    if (d == null) return;
    setState(() => _busy = true);
    try {
      await _repo.command(
        d.concern.id,
        action,
        payload: payload,
        expectedVersion: d.concern.version,
      );
      _snack(c('done'));
      _signature = null;
      _reason.clear();
      _note.clear();
    } on ConcernStaleFailure {
      _snack(c('stale'));
    } on ConcernOfflineFailure {
      _snack(c('error'));
    } on ConcernRefused catch (e) {
      _snack(e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
      await _load();
    }
  }

  Future<void> _sign(String decision) async {
    final DriverConcernsCopy c = DriverConcernsCopy.of(context);
    if (_signature == null) {
      _snack(c('signFirst'));
      return;
    }
    await _run('sign', <String, Object?>{
      'decision': decision,
      'signature': _signature,
      if (!(_detail?.isDriver ?? true)) 'driver_present': _driverPresent,
      'text': _reason.text.trim().isEmpty ? null : _reason.text.trim(),
      'lang': c.language,
    });
  }

  Future<void> _withdraw() async {
    final DriverConcernsCopy c = DriverConcernsCopy.of(context);
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        content: Text(c('withdrawConfirm')),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(c('withdraw')),
          ),
        ],
      ),
    );
    if (ok == true) await _run('withdraw');
  }

  Future<void> _reopen() async {
    final DriverConcernsCopy c = DriverConcernsCopy.of(context);
    final TextEditingController reason = TextEditingController();
    final String? text = await showDialog<String>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(c('reopenReason')),
        content: TextField(controller: reason, maxLines: 4, autofocus: true),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, reason.text.trim()),
            child: Text(c('reopen')),
          ),
        ],
      ),
    );
    reason.dispose();
    if (text != null && text.isNotEmpty) {
      await _run('reopen', <String, Object?>{'text': text, 'lang': c.language});
    }
  }

  @override
  Widget build(BuildContext context) {
    final DriverConcernsCopy c = DriverConcernsCopy.of(context);
    final ThemeData theme = Theme.of(context);
    final TpPalette palette = TpPalette.of(context);
    final TextStyle? muted =
        theme.textTheme.bodySmall?.copyWith(color: palette.textSecondary);
    final ConcernDetail? d = _detail;
    if (d == null) {
      return TpScaffold(
        appBar: TpAppBar(
          title: c('title'),
          onBack: () => Navigator.of(context).maybePop(),
        ),
        body: Center(
          child: _error == null
              ? const CircularProgressIndicator()
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(c('error')),
                    TextButton(onPressed: _load, child: Text(c('retry'))),
                  ],
                ),
        ),
      );
    }
    final DriverConcern k = d.concern;
    final Set<String> can = allowedActions(
      d,
      DateTime.now(),
      userId: _currentUserId(),
    );
    final String lang = c.language;
    final String? outcomeShown = k.outcomeText;
    final String status = c('status.${k.status}');
    // The status is a chip only when it asks something (an answer to see and
    // sign) or is good news; otherwise it is quiet text in the header.
    final TpStatus? statusTone = switch (k.status) {
      'outcome_shared' when d.isDriver => TpStatus.warning,
      'proposed' when !d.isDriver => TpStatus.warning,
      'accepted' => TpStatus.ok,
      _ => null,
    };

    // Each part of the case is its own card under a plain header.
    Widget section(String title, List<Widget> children) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            DriverSectionHeader(title),
            TpCard(
              padding: const EdgeInsets.all(TpSpace.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ],
        );

    return TpScaffold(
      appBar: TpAppBar(
        title: c.fill('caseLabel', <String, String>{'case': k.caseNo}),
        onBack: () => Navigator.of(context).maybePop(),
      ),
      body: AbsorbPointer(
        absorbing: _busy,
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(
            TpSpace.lg,
            TpSpace.md,
            TpSpace.lg,
            TpSpace.xxxl,
          ),
          children: <Widget>[
            // What the case is about, said once (the case number is in the
            // app bar).
            TpCard(
              padding: const EdgeInsets.all(TpSpace.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(
                    categoryFor(k.category)?.icon ?? Icons.help_outline,
                    color: palette.textSecondary,
                  ),
                  const SizedBox(width: TpSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          c('subtype.${k.subtype}'),
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: TpSpace.xs),
                        Text(
                          <String>[
                            c('category.${k.category}'),
                            if (!d.isDriver) c('level.${k.level}'),
                            if (statusTone == null) status,
                          ].join(' · '),
                          style: muted,
                        ),
                        if (statusTone != null || k.sensitive) ...<Widget>[
                          const SizedBox(height: TpSpace.sm),
                          Wrap(
                            spacing: TpSpace.sm,
                            runSpacing: TpSpace.xs,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: <Widget>[
                              if (statusTone != null)
                                TpStatusChip(
                                  status: statusTone,
                                  label: status,
                                  isCompact: true,
                                ),
                              // Private (HR only): a quiet lock, not a second
                              // "Treatment" label.
                              if (k.sensitive)
                                Icon(
                                  Icons.lock_outline,
                                  size: TpSizing.iconSm,
                                  color: palette.textSecondary,
                                  semanticLabel: c('sensitiveNote'),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            section(c('youWrote'), <Widget>[
              Text(
                k.originalText ?? '',
                textDirection: _dirOf(k.originalText),
              ),
              if (_photoUrls.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: TpSpace.sm),
                  child: Wrap(
                    spacing: TpSpace.sm,
                    runSpacing: TpSpace.sm,
                    children: <Widget>[
                      for (final String u in _photoUrls)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(TpRadius.sm),
                          child: Image.network(
                            u,
                            width: 88,
                            height: 88,
                            fit: BoxFit.cover,
                          ),
                        ),
                    ],
                  ),
                ),
            ]),
            if (k.outcomeText != null)
              section(c('answer'), <Widget>[
                Text(
                  outcomeShown ?? '',
                  style: theme.textTheme.bodyLarge,
                  textDirection: _dirOf(outcomeShown),
                ),
                if (can.contains('view_outcome') && k.outcomeSeenAt == null)
                  Padding(
                    padding: const EdgeInsets.only(top: TpSpace.md),
                    child: FilledButton.tonalIcon(
                      key: ConcernDetailKeys.seen,
                      onPressed: () => _run('view_outcome'),
                      icon: const Icon(Icons.visibility_outlined),
                      label: Text(c('seenConfirm')),
                    ),
                  ),
                if (k.status == 'outcome_shared' &&
                    k.outcomeSeenAt == null &&
                    d.isDriver)
                  Padding(
                    padding: const EdgeInsets.only(top: TpSpace.xs),
                    child: Text(c('mustSee'), style: muted),
                  ),
              ]),
            if (k.outcomeText == null &&
                can.contains('view_outcome') &&
                k.outcomeSeenAt == null)
              Padding(
                padding: const EdgeInsets.only(top: TpSpace.md),
                child: FilledButton.tonalIcon(
                  key: ConcernDetailKeys.seen,
                  onPressed: () => _run('view_outcome'),
                  icon: const Icon(Icons.visibility_outlined),
                  label: Text(c('seenConfirm')),
                ),
              ),
            if (k.outcomeText == null &&
                k.status == 'outcome_shared' &&
                k.outcomeSeenAt == null &&
                d.isDriver)
              Padding(
                padding: const EdgeInsets.only(top: TpSpace.xs),
                child: Text(c('mustSee'), style: muted),
              ),
            if (can.contains('sign'))
              section(c('signHere'), <Widget>[
                if (!d.isDriver)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _driverPresent,
                    onChanged: (bool? v) =>
                        setState(() => _driverPresent = v ?? false),
                    title: Text(c('driverPresent')),
                  ),
                // A hairline around the pad: on a white card the white pad
                // otherwise has no visible edge.
                DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: palette.border,
                      width: TpBorderWidth.hairline,
                    ),
                    borderRadius: BorderRadius.circular(TpRadius.sm),
                  ),
                  child: InspectionSignaturePad(
                    height: 160,
                    onChanged: (InspectionSignatureCapture? s) =>
                        setState(() => _signature = s?.dataUrl),
                  ),
                ),
                const SizedBox(height: TpSpace.sm),
                TextField(
                  controller: _reason,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: c('reason'),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: TpSpace.sm),
                Text(c('notAcceptHint'), style: muted),
                const SizedBox(height: TpSpace.md),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: FilledButton(
                        key: ConcernDetailKeys.accept,
                        onPressed: () => _sign('accepted'),
                        child: Text(c('accept')),
                      ),
                    ),
                    const SizedBox(width: TpSpace.sm),
                    Expanded(
                      child: OutlinedButton(
                        key: ConcernDetailKeys.notAccept,
                        onPressed: () => _sign('not_accepted'),
                        child: Text(c('notAccept')),
                      ),
                    ),
                  ],
                ),
              ]),
            if (can.contains('reopen') && k.reopenDeadline != null)
              Padding(
                padding: const EdgeInsets.only(top: TpSpace.md),
                child: TpCard(
                  padding: const EdgeInsets.all(TpSpace.md),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          c.fill('reopenUntil', <String, String>{
                            'date': MaterialLocalizations.of(context)
                                .formatMediumDate(k.reopenDeadline!.toLocal()),
                          }),
                        ),
                      ),
                      const SizedBox(width: TpSpace.sm),
                      OutlinedButton(
                        key: ConcernDetailKeys.reopen,
                        onPressed: _reopen,
                        child: Text(c('reopen')),
                      ),
                    ],
                  ),
                ),
              ),
            if (!d.isDriver &&
                (can.contains('acknowledge') ||
                    can.contains('escalate') ||
                    can.contains('propose')))
              section(c('handlerTitle'), <Widget>[
                Wrap(
                  spacing: TpSpace.sm,
                  runSpacing: TpSpace.sm,
                  children: <Widget>[
                    if (can.contains('acknowledge'))
                      OutlinedButton(
                        onPressed: () => _run('acknowledge'),
                        child: Text(c('acknowledge')),
                      ),
                    if (can.contains('escalate'))
                      OutlinedButton(
                        onPressed: () => _run('escalate'),
                        child: Text(c('escalate')),
                      ),
                  ],
                ),
                if (can.contains('propose')) ...<Widget>[
                  const SizedBox(height: TpSpace.md),
                  TextField(
                    controller: _reason,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: c('proposeHint'),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: TpSpace.sm),
                  FilledButton(
                    onPressed: () {
                      if (_reason.text.trim().isNotEmpty) {
                        _run('propose', <String, Object?>{
                          'text': _reason.text.trim(),
                          'lang': lang,
                        });
                      }
                    },
                    child: Text(c('propose')),
                  ),
                ],
              ]),
            if (can.contains('note'))
              section(c('note'), <Widget>[
                TextField(
                  controller: _note,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: c('noteHint'),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: TpSpace.sm),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: OutlinedButton(
                    onPressed: () {
                      if (_note.text.trim().isNotEmpty) {
                        _run('note', <String, Object?>{
                          'text': _note.text.trim(),
                          'lang': lang,
                        });
                      }
                    },
                    child: Text(c('save')),
                  ),
                ),
              ]),
            if (d.events.isNotEmpty)
              section(c('timeline'), <Widget>[
                for (int i = 0; i < d.events.length; i++) ...<Widget>[
                  if (i > 0) const SizedBox(height: TpSpace.md),
                  _EventRow(event: d.events[i], copy: c),
                ],
              ]),
            if (d.isDriver)
              Padding(
                padding: const EdgeInsets.only(top: TpSpace.xl),
                child: Text(c('labourOffice'), style: muted),
              ),
            if (can.contains('withdraw'))
              Padding(
                padding: const EdgeInsets.only(top: TpSpace.md),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    key: ConcernDetailKeys.withdraw,
                    onPressed: _withdraw,
                    icon: const Icon(Icons.undo),
                    label: Text(c('withdraw')),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  static String? _currentUserId() {
    try {
      return Supabase.instance.client.auth.currentUser?.id;
    } on Object {
      return null; // not initialised (tests)
    }
  }

  /// Text is shown exactly as written, so its direction follows its own
  /// script, not the interface language.
  static TextDirection? _dirOf(String? t) {
    if (t == null || t.trim().isEmpty) return null;
    return RegExp(r'[֐-ࣿﭐ-﻿]').hasMatch(t)
        ? TextDirection.rtl
        : TextDirection.ltr;
  }
}

/// One step of the case history: what happened, then when (and any note) on
/// a quiet line.
class _EventRow extends StatelessWidget {
  const _EventRow({required this.event, required this.copy});
  final ConcernEvent event;
  final DriverConcernsCopy copy;

  @override
  Widget build(BuildContext context) {
    final TpPalette palette = TpPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final String when = <String>[
      if (event.at != null)
        MaterialLocalizations.of(context).formatShortDate(event.at!.toLocal()),
      if (event.note != null) event.note!,
    ].join(' · ');
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: TpSpace.xs),
          child: Icon(
            Icons.circle,
            size: TpSpace.sm,
            color: palette.textSecondary,
          ),
        ),
        const SizedBox(width: TpSpace.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                copy('event.${event.type}'),
                style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              if (when.isNotEmpty) ...<Widget>[
                const SizedBox(height: TpSpace.xs),
                Text(
                  when,
                  style: text.bodySmall?.copyWith(color: palette.textSecondary),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
