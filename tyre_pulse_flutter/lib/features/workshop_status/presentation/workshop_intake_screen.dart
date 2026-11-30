/// Workshop Status -> Vehicle intake on the phone.
///
/// Two views, each only when the server allows it:
/// - Waiting for me (intake_confirm): vehicles the server routed to me (the
///   on-shift supervisor of the site). Confirm or Return with a reason. My
///   own entries are shown but cannot be confirmed (the database refuses it
///   too).
/// - Add vehicle (intake): one vehicle, auto-filled from the fleet register
///   by the server, routed to the supervisor on shift.
///
/// The list refreshes every 20 s while open (polling, no realtime channel).
/// Same rules and RPCs as the web Vehicle intake tab.
library;

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tyre_pulse/app/localization/tp_direction.dart';
import 'package:tyre_pulse/app/router/routes.dart';
import 'package:tyre_pulse/app/theme/tp_colors.dart';
import 'package:tyre_pulse/app/theme/tp_spacing.dart';
import 'package:tyre_pulse/core/design_system/design_system.dart';
import 'package:tyre_pulse/core/errors/app_error.dart';
import 'package:tyre_pulse/core/network/supabase_error_mapper.dart';
import 'package:tyre_pulse/core/workspace/workspace_providers.dart';
import 'package:tyre_pulse/features/workshop_status/domain/workshop_intake.dart';
import 'package:tyre_pulse/features/workshop_status/presentation/workshop_intake_copy.dart';
import 'package:tyre_pulse/features/workshop_status/workshop_status_providers.dart';

abstract final class WorkshopIntakeKeys {
  static const Key view = ValueKey<String>('workshopIntake.view');
  static const Key asset = ValueKey<String>('workshopIntake.asset');
  static const Key send = ValueKey<String>('workshopIntake.send');
  static const Key openItem = ValueKey<String>('workshopIntake.openItem');
  static const Key reason = ValueKey<String>('workshopIntake.reason');
  static Key row(String id) => ValueKey<String>('workshopIntake.row.$id');
  static Key confirm(String id) =>
      ValueKey<String>('workshopIntake.confirm.$id');
  static Key returnButton(String id) =>
      ValueKey<String>('workshopIntake.return.$id');
}

enum WorkshopIntakeView { waiting, add }

class WorkshopIntakeScreen extends ConsumerStatefulWidget {
  const WorkshopIntakeScreen({super.key});

  @override
  ConsumerState<WorkshopIntakeScreen> createState() =>
      _WorkshopIntakeScreenState();
}

class _WorkshopIntakeScreenState extends ConsumerState<WorkshopIntakeScreen> {
  WorkshopIntakeView? _view;
  Timer? _poll;

  @override
  void initState() {
    super.initState();
    _poll = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted) ref.invalidate(workshopIntakeWaitingProvider);
    });
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final WorkshopIntakeCopy copy = WorkshopIntakeCopy.of(context);
    final AsyncValue<WorkshopIntakePermissions> perms =
        ref.watch(workshopIntakePermissionsProvider);
    return TpScaffold(
      appBar: TpAppBar(
        title: copy('title'),
        subtitle: copy('subtitle'),
        backFallback: TpRoutePaths.home,
      ),
      backFallback: TpRoutePaths.home,
      body: perms.when(
        loading: () => const TpLoadingState(),
        error: (Object _, StackTrace __) =>
            TpPermissionDeniedState(reason: copy('noAccess')),
        data: (WorkshopIntakePermissions p) {
          if (!p.any) return TpPermissionDeniedState(reason: copy('noAccess'));
          final List<WorkshopIntakeView> views = <WorkshopIntakeView>[
            if (p.intakeConfirm) WorkshopIntakeView.waiting,
            if (p.intake) WorkshopIntakeView.add,
          ];
          final WorkshopIntakeView view =
              views.contains(_view) ? _view! : views.first;
          return Column(
            children: <Widget>[
              if (views.length > 1)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    TpSpace.lg,
                    TpSpace.md,
                    TpSpace.lg,
                    0,
                  ),
                  child: TpSegmented<WorkshopIntakeView>(
                    key: WorkshopIntakeKeys.view,
                    expanded: true,
                    value: view,
                    onChanged: (WorkshopIntakeView v) =>
                        setState(() => _view = v),
                    options: <TpSegmentedOption<WorkshopIntakeView>>[
                      TpSegmentedOption<WorkshopIntakeView>(
                        value: WorkshopIntakeView.waiting,
                        label: copy('tabWaiting'),
                        icon: Icons.inbox_outlined,
                      ),
                      TpSegmentedOption<WorkshopIntakeView>(
                        value: WorkshopIntakeView.add,
                        label: copy('tabAdd'),
                        icon: Icons.add_circle_outline,
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: view == WorkshopIntakeView.waiting
                    ? _WaitingList(copy: copy)
                    : _AddVehicleForm(copy: copy),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _WaitingList extends ConsumerStatefulWidget {
  const _WaitingList({required this.copy});
  final WorkshopIntakeCopy copy;

  @override
  ConsumerState<_WaitingList> createState() => _WaitingListState();
}

class _WaitingListState extends ConsumerState<_WaitingList> {
  final Set<String> _busy = <String>{};

  WorkshopIntakeCopy get copy => widget.copy;

  void _toast(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _refresh() async {
    ref.invalidate(workshopIntakeWaitingProvider);
    try {
      await ref.read(workshopIntakeWaitingProvider.future);
    } on Object {
      // Shown by the error state.
    }
  }

  Future<void> _confirm(WorkshopIntakeRecord r) async {
    setState(() => _busy.add(r.id));
    try {
      final Object? res = await ref
          .read(workshopIntakeRepositoryProvider)
          .confirm(<String>[r.id]);
      final String outcome = intakeConfirmOutcome(res, r.id);
      final String message = switch (outcome) {
        'confirmed' => copy('confirmed'),
        'already_confirmed' => copy('alreadyConfirmed'),
        'not_routed_to_you' => copy('notRouted'),
        'refused' => copy('refused'),
        _ => copy('confirmFailed'),
      };
      _toast(message);
      ref.invalidate(workshopIntakeWaitingProvider);
    } on Object {
      if (mounted) _toast(copy('confirmFailed'));
    } finally {
      if (mounted) setState(() => _busy.remove(r.id));
    }
  }

  Future<void> _return(WorkshopIntakeRecord r) async {
    final String? reason = await showDialog<String>(
      context: context,
      builder: (BuildContext ctx) => _ReasonDialog(copy: copy),
    );
    if (reason == null || !mounted) return;
    setState(() => _busy.add(r.id));
    try {
      await ref
          .read(workshopIntakeRepositoryProvider)
          .returnToSender(id: r.id, reason: reason);
      _toast(copy('returned'));
      ref.invalidate(workshopIntakeWaitingProvider);
    } on Object {
      if (mounted) _toast(copy('returnFailed'));
    } finally {
      if (mounted) setState(() => _busy.remove(r.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<WorkshopIntakeRecord>> data =
        ref.watch(workshopIntakeWaitingProvider);
    final String me = ref.watch(workshopStatusUserIdProvider);
    return data.when(
      loading: () => TpLoadingState(message: copy('loading')),
      error: (Object e, StackTrace _) => TpErrorState(
        error: _asAppError(e, copy('loadFailed')),
        onRetry: () => unawaited(_refresh()),
      ),
      data: (List<WorkshopIntakeRecord> rows) => RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            TpSpace.lg,
            TpSpace.md,
            TpSpace.lg,
            TpSpace.xxxl,
          ),
          children: <Widget>[
            if (rows.isEmpty)
              TpEmptyState(
                icon: Icons.inbox_outlined,
                title: copy('emptyTitle'),
                message: copy('emptyMessage'),
              )
            else ...<Widget>[
              Text(
                copy.waiting(rows.length),
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: TpSpace.md),
              for (final WorkshopIntakeRecord r in rows)
                Padding(
                  padding: const EdgeInsets.only(bottom: TpSpace.sm),
                  child: _WaitingTile(
                    record: r,
                    copy: copy,
                    busy: _busy.contains(r.id),
                    canConfirm: r.canConfirm(me),
                    own: r.isOwnEntry(me),
                    onConfirm: () => unawaited(_confirm(r)),
                    onReturn: () => unawaited(_return(r)),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _WaitingTile extends StatelessWidget {
  const _WaitingTile({
    required this.record,
    required this.copy,
    required this.busy,
    required this.canConfirm,
    required this.own,
    required this.onConfirm,
    required this.onReturn,
  });

  final WorkshopIntakeRecord record;
  final WorkshopIntakeCopy copy;
  final bool busy;
  final bool canConfirm;
  final bool own;
  final VoidCallback onConfirm;
  final VoidCallback onReturn;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final TpPalette palette = TpPalette.of(context);
    // High / Critical priority needs action, so it keeps a badge; a normal
    // priority and where the entry came from are quiet facts on the meta
    // line.
    final bool urgent =
        record.priority == 'Critical' || record.priority == 'High';
    final String meta = <String>[
      copy.source(record.source),
      if (record.priority != null && !urgent) copy.priority(record.priority!),
      if ((record.site ?? '').isNotEmpty) TpDirection.isolateLtr(record.site!),
      if ((record.regNo ?? '').isNotEmpty)
        TpDirection.isolateLtr(record.regNo!),
      if ((record.jobCardRef ?? '').isNotEmpty)
        '${copy('jobCard')}: ${TpDirection.isolateLtr(record.jobCardRef!)}',
    ].join(' · ');
    return TpCard(
      key: WorkshopIntakeKeys.row(record.id),
      padding: const EdgeInsets.all(TpSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Wrap(
            spacing: TpSpace.sm,
            runSpacing: TpSpace.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Text(
                record.assetNo,
                textDirection: TextDirection.ltr,
                style: text.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
              if (urgent)
                TpStatusChip(
                  status: record.priority == 'Critical'
                      ? TpStatus.critical
                      : TpStatus.warning,
                  label: copy.priority(record.priority!),
                  isCompact: true,
                ),
            ],
          ),
          if (meta.isNotEmpty) ...<Widget>[
            const SizedBox(height: TpSpace.xs),
            Text(
              meta,
              style: text.bodySmall?.copyWith(color: palette.textSecondary),
            ),
          ],
          if ((record.complaint ?? '').isNotEmpty) ...<Widget>[
            const SizedBox(height: TpSpace.xs),
            Text(record.complaint!, style: text.bodyMedium),
          ],
          const SizedBox(height: TpSpace.xs),
          Text(
            copy.enteredBy(record.submittedByName ?? copy('system')),
            style: text.bodySmall?.copyWith(color: palette.textMuted),
          ),
          if (own) ...<Widget>[
            const SizedBox(height: TpSpace.xs),
            Text(
              copy('ownEntry'),
              style: text.bodySmall?.copyWith(
                color: palette.forStatus(TpStatus.warning).base,
              ),
            ),
          ],
          if (!own) ...<Widget>[
            const SizedBox(height: TpSpace.sm),
            Wrap(
              spacing: TpSpace.sm,
              runSpacing: TpSpace.sm,
              children: <Widget>[
                TpButton.primary(
                  key: WorkshopIntakeKeys.confirm(record.id),
                  label: copy('confirm'),
                  icon: Icons.check_circle_outline,
                  isBusy: busy,
                  isCompact: true,
                  onPressed: canConfirm && !busy ? onConfirm : null,
                ),
                TpButton.secondary(
                  key: WorkshopIntakeKeys.returnButton(record.id),
                  label: copy('return'),
                  icon: Icons.undo,
                  isCompact: true,
                  onPressed: busy ? null : onReturn,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ReasonDialog extends StatefulWidget {
  const _ReasonDialog({required this.copy});
  final WorkshopIntakeCopy copy;

  @override
  State<_ReasonDialog> createState() => _ReasonDialogState();
}

class _ReasonDialogState extends State<_ReasonDialog> {
  final TextEditingController _reason = TextEditingController();
  bool _tried = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final WorkshopIntakeCopy copy = widget.copy;
    final bool ok = intakeReasonOk(_reason.text);
    return AlertDialog(
      title: Text(copy('returnTitle')),
      content: TpInput(
        key: WorkshopIntakeKeys.reason,
        label: copy('reason'),
        hint: copy('reasonHint'),
        controller: _reason,
        maxLines: 3,
        isRequired: true,
        errorText: _tried && !ok ? copy('reasonShort') : null,
        onChanged: (_) => setState(() {}),
      ),
      actions: <Widget>[
        TpButton.text(
          label: copy('cancel'),
          onPressed: () => Navigator.of(context).pop(),
        ),
        TpButton.primary(
          label: copy('return'),
          onPressed: () {
            if (!ok) {
              setState(() => _tried = true);
              return;
            }
            Navigator.of(context).pop(_reason.text.trim());
          },
        ),
      ],
    );
  }
}

class _AddVehicleForm extends ConsumerStatefulWidget {
  const _AddVehicleForm({required this.copy});
  final WorkshopIntakeCopy copy;

  @override
  ConsumerState<_AddVehicleForm> createState() => _AddVehicleFormState();
}

class _AddVehicleFormState extends ConsumerState<_AddVehicleForm> {
  // Only the asset code is typed. Plate, type, make and site come from the
  // fleet register; complaint, job card, work type and priority from the
  // vehicle's newest open item (repair request, defect or work order). They
  // are typed only when the vehicle has no open item, or the person says so.
  final TextEditingController _asset = TextEditingController();
  final TextEditingController _complaint = TextEditingController();
  final TextEditingController _jobCard = TextEditingController();
  String? _workType;
  String? _priority;
  String? _site;
  IntakeVehicleLookup? _lookup;
  String _lookedUp = '';
  String _lookupState = 'idle'; // idle | loading | error | done
  IntakeOpenItem? _item;
  Timer? _debounce;
  bool _busy = false;
  bool _tried = false;
  // One key per entry: a retry after a lost reply updates instead of duplicating.
  String _clientKey = _newKey();

  static String _newKey() {
    final Random r = Random.secure();
    return List<String>.generate(
      16,
      (_) => r.nextInt(16).toRadixString(16),
    ).join();
  }

  WorkshopIntakeCopy get copy => widget.copy;

  @override
  void dispose() {
    _debounce?.cancel();
    _asset.dispose();
    _complaint.dispose();
    _jobCard.dispose();
    super.dispose();
  }

  void _useItem(IntakeOpenItem? item) {
    setState(() {
      _item = item;
      _complaint.text = item?.complaint ?? '';
      _jobCard.text = item?.jobCard ?? '';
      _workType = item?.workType;
      _priority = item?.priority;
    });
  }

  void _onAssetChanged(String country) {
    _debounce?.cancel();
    final String key = intakeAssetKey(_asset.text);
    setState(() {
      if (key != _lookedUp) {
        _lookup = null;
        _lookupState = key.isEmpty ? 'idle' : 'loading';
      }
    });
    if (key.isEmpty || key == _lookedUp) return;
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      try {
        final IntakeVehicleLookup res = await ref
            .read(workshopIntakeRepositoryProvider)
            .lookupVehicle(country: country, assetNo: key);
        if (!mounted || intakeAssetKey(_asset.text) != key) return;
        setState(() {
          _lookup = res;
          _lookedUp = key;
          _lookupState = 'done';
          _site =
              res.vehicle?.site.isNotEmpty ?? false ? res.vehicle!.site : null;
        });
        _useItem(res.items.isEmpty ? null : res.items.first);
      } on Object {
        if (mounted) setState(() => _lookupState = 'error');
      }
    });
  }

  String _fromLabel(IntakeOpenItem i) =>
      copy('from_${i.source}').replaceAll('%ref%', i.ref);

  Future<void> _send(String country) async {
    setState(() => _tried = true);
    final IntakeFleetVehicle? v = _lookup?.vehicle;
    if (intakeAssetKey(_asset.text).isEmpty || v == null) return;
    setState(() => _busy = true);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    try {
      final Object? res =
          await ref.read(workshopIntakeRepositoryProvider).addVehicle(
        country: country,
        clientKey: 'phone-$_clientKey',
        fields: <String, String>{
          'asset_no': intakeAssetKey(_asset.text),
          // Left at the register site, the server fills it itself.
          if (_site != null && _site != v.site) 'site': _site!,
          if (_complaint.text.trim().isNotEmpty)
            'complaint': _complaint.text.trim(),
          if (_jobCard.text.trim().isNotEmpty)
            'job_card_ref': _jobCard.text.trim(),
          if (_workType != null) 'work_type': _workType!,
          if (_priority != null) 'priority': _priority!,
          'production_out_at': DateTime.now().toUtc().toIso8601String(),
        },
      );
      final IntakeOutcome outcome = intakeOutcomeOf(res);
      final String message = switch (outcome) {
        IntakeOutcome.added => copy('sent'),
        IntakeOutcome.updated => copy('updatedRow'),
        IntakeOutcome.unchanged => copy('sameRow'),
        IntakeOutcome.alreadyListed => copy('listedRow'),
        IntakeOutcome.invalid => copy('invalidRow'),
        IntakeOutcome.released => copy('releasedRow'),
        IntakeOutcome.unknown => copy('sendFailed'),
      };
      messenger.showSnackBar(SnackBar(content: Text(message)));
      if (outcome == IntakeOutcome.added || outcome == IntakeOutcome.updated) {
        _asset.clear();
        _complaint.clear();
        _jobCard.clear();
        setState(() {
          _workType = null;
          _priority = null;
          _site = null;
          _item = null;
          _lookup = null;
          _lookedUp = '';
          _lookupState = 'idle';
          _tried = false;
          _clientKey = _newKey();
        });
        ref.invalidate(workshopIntakeWaitingProvider);
      }
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(copy('sendFailed'))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final String country = (ref.watch(activeCountryProvider) ?? '').trim();
    if (country.isEmpty || country == 'All') {
      return TpEmptyState(
        icon: Icons.public,
        title: copy('pickCountry'),
        message: '',
      );
    }
    final TextTheme text = Theme.of(context).textTheme;
    final String key = intakeAssetKey(_asset.text);
    final IntakeFleetVehicle? v = _lookup?.vehicle;
    final bool notInRegister =
        _lookupState == 'done' && v == null && key.isNotEmpty;
    final String? assetError = _tried && key.isEmpty
        ? copy('assetRequired')
        : notInRegister
            ? copy('notInRegister')
            : _lookupState == 'error'
                ? copy('lookupFailed')
                : null;
    final bool locked = _item != null;
    final List<String> sites = <String>{
      ...?_lookup?.sites,
      if (v != null && v.site.isNotEmpty) v.site,
    }.toList(growable: false);
    final List<IntakeOpenItem> items =
        _lookup?.items ?? const <IntakeOpenItem>[];
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        TpSpace.lg,
        TpSpace.md,
        TpSpace.lg,
        TpSpace.xxxl,
      ),
      children: <Widget>[
        TpInput(
          key: WorkshopIntakeKeys.asset,
          searchPad: TpSearchPad.mixed,
          label: copy('assetCode'),
          controller: _asset,
          isRequired: true,
          textCapitalization: TextCapitalization.characters,
          textDirection: TextDirection.ltr,
          errorText: assetError,
          helperText: _lookupState == 'loading' ? copy('lookingUp') : null,
          onChanged: (_) => _onAssetChanged(country),
        ),
        if (v != null) ...<Widget>[
          const SizedBox(height: TpSpace.md),
          TpCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '${copy('plate')}: ${v.plate.isEmpty ? copy('plateMissing') : TpDirection.isolateLtr(v.plate)}',
                  style: text.bodyMedium,
                ),
                Text(
                  '${copy('vehicleType')}: ${v.type.isEmpty ? copy('typeMissing') : TpDirection.isolateLtr(v.type)}',
                  style: text.bodyMedium,
                ),
                if (v.make.isNotEmpty)
                  Text(
                    '${copy('make')}: ${TpDirection.isolateLtr(v.make)}',
                    style: text.bodyMedium,
                  ),
              ],
            ),
          ),
          const SizedBox(height: TpSpace.md),
          TpDropdown<String>(
            label: copy('site'),
            value: _site,
            hint: copy('notSet'),
            items: <TpDropdownItem<String>>[
              for (final String s in sites)
                TpDropdownItem<String>(value: s, label: s),
            ],
            onChanged: (String? s) => setState(() => _site = s),
          ),
          if (_site != null && _site != v.site && v.site.isNotEmpty)
            Text(
              copy('siteChanged').replaceAll('%site%', v.site),
              style: text.bodySmall,
            ),
          const SizedBox(height: TpSpace.md),
          if (items.isNotEmpty)
            TpDropdown<String>(
              key: WorkshopIntakeKeys.openItem,
              label: copy('openItem'),
              value: _item?.id ?? '',
              items: <TpDropdownItem<String>>[
                for (final IntakeOpenItem i in items)
                  TpDropdownItem<String>(value: i.id, label: _fromLabel(i)),
                TpDropdownItem<String>(value: '', label: copy('noItem')),
              ],
              onChanged: (String? id) {
                IntakeOpenItem? found;
                for (final IntakeOpenItem i in items) {
                  if (i.id == id) found = i;
                }
                _useItem(found);
              },
            )
          else
            Text(copy('noOpenItems'), style: text.bodySmall),
          const SizedBox(height: TpSpace.md),
          TpInput(
            label: copy('complaint'),
            controller: _complaint,
            maxLines: 3,
            enabled: !locked,
          ),
          const SizedBox(height: TpSpace.md),
          TpInput(
            label: copy('jobCardNo'),
            controller: _jobCard,
            textDirection: TextDirection.ltr,
            enabled: !locked,
          ),
          const SizedBox(height: TpSpace.md),
          TpDropdown<String>(
            label: copy('workType'),
            value: _workType,
            hint: copy('notSet'),
            enabled: !locked,
            items: <TpDropdownItem<String>>[
              for (final String w in kIntakeWorkTypes)
                TpDropdownItem<String>(value: w, label: copy.workType(w)),
            ],
            onChanged: (String? w) => setState(() => _workType = w),
          ),
          const SizedBox(height: TpSpace.md),
          TpDropdown<String>(
            label: copy('priority'),
            value: _priority,
            hint: copy('notSet'),
            enabled: !locked,
            items: <TpDropdownItem<String>>[
              for (final String p in kIntakePriorities)
                TpDropdownItem<String>(value: p, label: copy.priority(p)),
            ],
            onChanged: (String? p) => setState(() => _priority = p),
          ),
        ],
        const SizedBox(height: TpSpace.lg),
        TpButton.primary(
          key: WorkshopIntakeKeys.send,
          label: copy('send'),
          icon: Icons.send,
          isBusy: _busy,
          isFullWidth: true,
          onPressed: _busy ? null : () => unawaited(_send(country)),
        ),
      ],
    );
  }
}

AppError _asAppError(Object error, String fallback) {
  if (error is AppError) return error;
  if (error is SupabaseFailure) return error.error;
  return AppError(
    kind: AppErrorKind.unknown,
    message: fallback,
    technical: error.toString(),
    cause: error,
    isRetryable: true,
  );
}
