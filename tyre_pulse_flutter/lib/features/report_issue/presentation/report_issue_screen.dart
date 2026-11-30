library;

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tyre_pulse/app/router/back_navigation.dart';
import 'package:tyre_pulse/app/router/routes.dart';
import 'package:tyre_pulse/app/theme/tp_colors.dart';
import 'package:tyre_pulse/app/theme/tp_spacing.dart';
import 'package:tyre_pulse/core/database/app_database.dart';
import 'package:tyre_pulse/core/database/database_constants.dart';
import 'package:tyre_pulse/core/design_system/design_system.dart';
import 'package:tyre_pulse/core/permissions/module_registry.dart';
import 'package:tyre_pulse/core/permissions/permission_providers.dart';
import 'package:tyre_pulse/core/sync/command_registry.dart';
import 'package:tyre_pulse/core/workspace/workspace_context.dart';
import 'package:tyre_pulse/core/workspace/workspace_providers.dart';
import 'package:tyre_pulse/features/report_issue/data/report_issue_draft_store.dart';
import 'package:tyre_pulse/features/report_issue/data/report_issue_photo_capture.dart';
import 'package:tyre_pulse/features/report_issue/presentation/report_issue_copy.dart';
import 'package:tyre_pulse/features/report_issue/report_issue_providers.dart';
import 'package:tyre_pulse/features/tyre_diagram/data/tyre_defect_report_repository.dart';
import 'package:tyre_pulse/features/tyre_diagram/tyre_diagram_providers.dart';

class ReportIssueScreen extends ConsumerStatefulWidget {
  const ReportIssueScreen({required this.route, super.key});

  final ReportIssueRoute route;

  @override
  ConsumerState<ReportIssueScreen> createState() => _ReportIssueScreenState();
}

class _ReportIssueScreenState extends ConsumerState<ReportIssueScreen> {
  late final TextEditingController _title;
  late final TextEditingController _site;
  late final TextEditingController _asset;
  late final TextEditingController _details;
  late final TextEditingController _restriction;
  final List<String> _photos = <String>[];
  final String _sessionKey = DateTime.now().microsecondsSinceEpoch.toString();
  String _priority = CorrectiveActionPriority.medium;
  String _category = 'mechanical';
  String _operation = 'restricted';
  bool _requestWorkOrder = true;
  bool _draftSaved = false;
  bool _savingDraft = false;
  bool _restoringDraft = false;
  bool _saving = false;

  /// Set once an issue is queued, so the screen can follow that command and
  /// say plainly if the server refuses it.
  DateTime? _submittedAt;

  @override
  void initState() {
    super.initState();
    final WorkspaceContext? workspace = ref.read(workspaceContextProvider);
    _title = TextEditingController();
    _site = TextEditingController(
      text: widget.route.siteName?.value ?? workspace?.legacySite ?? '',
    );
    _asset = TextEditingController(text: widget.route.assetNo?.value ?? '');
    _details = TextEditingController();
    _restriction = TextEditingController();
    for (final TextEditingController controller in <TextEditingController>[
      _title,
      _site,
      _asset,
      _details,
      _restriction,
    ]) {
      controller.addListener(_markDraftDirty);
    }
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => unawaited(_restoreDraft()),
    );
  }

  @override
  void dispose() {
    _title.dispose();
    _site.dispose();
    _asset.dispose();
    _details.dispose();
    _restriction.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ReportIssueCopy copy = ReportIssueCopy.of(context);
    final String fallback = TpBackFallbacks.forRoute(widget.route);
    final String lockedAsset =
        widget.route.assetNo == null ? '' : _asset.text.trim();
    final String lockedSite =
        widget.route.siteName == null ? '' : _site.text.trim();
    int sectionNo = 0;
    // In Arabic the dot sits to the left of the number (".1"), the normal
    // right-to-left list order.
    String section(String label) => '${++sectionNo}. $label';
    return TpScaffold(
      backFallback: fallback,
      appBar: TpAppBar(
        title: copy('title'),
        backFallback: fallback,
        actions: <Widget>[
          if (_draftSaved)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: TpSpace.md),
              child: TpSyncLabel(label: copy('draftSaved')),
            ),
        ],
      ),
      bottomNavigationBar: TpBottomActionRail(
        secondaryLabel: copy('saveDraft'),
        primaryLabel: copy('submit'),
        onSecondary:
            _savingDraft || _saving ? null : () => unawaited(_saveDraft(copy)),
        onPrimary:
            _savingDraft || _saving ? null : () => unawaited(_submit(copy)),
        primaryBusy: _saving,
        secondaryKey: const Key('reportIssue.saveDraft'),
        primaryKey: const Key('reportIssue.submit'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          TpSpace.lg,
          TpSpace.md,
          TpSpace.lg,
          TpSpace.xxxl,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (_submittedAt != null) ...<Widget>[
                  _SubmittedSyncStatus(
                    since: _submittedAt!,
                    userId: ref.read(workspaceContextProvider)?.userId ?? '',
                    copy: copy,
                  ),
                  const SizedBox(height: TpSpace.lg),
                ],
                // The asset and site the route locked are said once, in
                // this card; their read-only fields are not repeated below
                // (owner, 2026-11-29: each fact once per screen).
                if (lockedAsset.isNotEmpty ||
                    lockedSite.isNotEmpty) ...<Widget>[
                  _SelectedAssetSummary(
                    key: const Key('reportIssue.lockedContext'),
                    label: copy('asset'),
                    assetNo: lockedAsset,
                    site: lockedSite,
                  ),
                  const SizedBox(height: TpSpace.xl),
                ],
                // One numbered section per question, one field per line.
                _SectionHeader(section(copy('category')), first: true),
                _IssueCategoryGrid(
                  selected: _category,
                  copy: copy,
                  onSelected: (String value) =>
                      _change(() => _category = value),
                ),
                _SectionHeader(section(copy('problem'))),
                TextField(
                  key: const Key('reportIssue.title'),
                  controller: _title,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(hintText: copy('problemHint')),
                ),
                _SectionHeader(section(copy('priority'))),
                _PriorityChoice(
                  value: _priority,
                  copy: copy,
                  onChanged: (String priority) =>
                      _change(() => _priority = priority),
                ),
                _SectionHeader(section(copy('operation'))),
                _OperationChoice(
                  value: _operation,
                  copy: copy,
                  onChanged: (String value) =>
                      _change(() => _operation = value),
                ),
                if (_operation == 'restricted') ...<Widget>[
                  const SizedBox(height: TpSpace.md),
                  // The words were both the label and the hint; said once.
                  TextField(
                    key: const Key('reportIssue.restriction'),
                    controller: _restriction,
                    decoration: InputDecoration(hintText: copy('restriction')),
                  ),
                ],
                if (widget.route.siteName == null) ...<Widget>[
                  _SectionHeader(section(copy('site'))),
                  TextField(
                    key: const Key('reportIssue.site'),
                    controller: _site,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(hintText: copy('siteHint')),
                  ),
                ],
                if (widget.route.assetNo == null) ...<Widget>[
                  _SectionHeader(section(copy('asset'))),
                  TpNumberField(
                    key: const Key('reportIssue.asset'),
                    search: TpSearchPad.mixed,
                    controller: _asset,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(hintText: copy('assetHint')),
                  ),
                ],
                _SectionHeader(
                  section('${copy('details')} ${copy('optional')}'),
                ),
                TextField(
                  key: const Key('reportIssue.details'),
                  controller: _details,
                  minLines: 4,
                  maxLines: 7,
                  decoration: InputDecoration(hintText: copy('detailsHint')),
                ),
                _SectionHeader(
                  section('${copy('photos')} ${copy('optional')}'),
                ),
                _PhotoStrip(
                  photos: _photos,
                  addLabel: copy('addPhoto'),
                  onAdd: _photos.length >= ReportIssuePhotoCapture.maxPhotos
                      ? null
                      : () => unawaited(_choosePhotoSource(copy)),
                  onRemove: (int index) =>
                      _change(() => _photos.removeAt(index)),
                ),
                const SizedBox(height: TpSpace.xl),
                // Who is told is quiet help text under the switch, not a
                // second card.
                // A Material card (not a DecoratedBox) so the tile's ink
                // shows; same radius and hairline as TpCard.
                Material(
                  color: TpPalette.of(context).surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(TpRadius.lg),
                    side: BorderSide(
                      color: TpPalette.of(context).border,
                      width: TpBorderWidth.hairline,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: SwitchListTile.adaptive(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: TpSpace.md),
                    key: const Key('reportIssue.createWorkOrder'),
                    title: Text(
                      copy('requestWorkOrder'),
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    subtitle: Text(
                      copy('notifyTeam'),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: TpPalette.of(context).textSecondary,
                          ),
                    ),
                    value: _requestWorkOrder,
                    onChanged: (bool value) =>
                        _change(() => _requestWorkOrder = value),
                  ),
                ),
                const SizedBox(height: TpSpace.xxl),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _choosePhotoSource(ReportIssueCopy copy) async {
    final ReportIssuePhotoSource? source =
        await TpBottomSheet.show<ReportIssuePhotoSource>(
      context: context,
      title: copy('addPhoto'),
      builder: (BuildContext context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(copy('camera')),
              onTap: () =>
                  Navigator.pop(context, ReportIssuePhotoSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(copy('gallery')),
              onTap: () =>
                  Navigator.pop(context, ReportIssuePhotoSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;
    try {
      final String? path =
          await ref.read(reportIssuePhotoCaptureProvider).captureAndStore(
                sessionKey: _sessionKey,
                orderIndex: _photos.length,
                source: source,
              );
      if (path != null && mounted) {
        _change(() => _photos.add(path));
      }
    } on Object {
      if (mounted) _message(copy('photoFailed'));
    }
  }

  Future<void> _submit(ReportIssueCopy copy) async {
    if (_title.text.trim().isEmpty) {
      _message(copy('titleRequired'));
      return;
    }
    final WorkspaceContext? workspace = ref.read(workspaceContextProvider);
    if (workspace == null) {
      _message(copy('workspaceUnavailable'));
      return;
    }
    setState(() => _saving = true);
    final DateTime submittedAt = DateTime.now();
    try {
      await ref.read(tyreDefectReportRepositoryProvider).submitDefectReport(
            workspace: workspace,
            input: SubmitTyreDefectReportInput(
              title: _title.text,
              description: _submissionDescription(copy),
              assetNo: _asset.text,
              tyreSerial: widget.route.tyreSerial?.value,
              site: _site.text,
              priority: _priority,
              rootCause: _category,
              country: workspace.activeCountry,
              // Not the reporter: a driver reporting a fault is not the one who
              // fixes it. Triage assigns the action.
              assignedTo: null,
              dueDate: null,
              photoLocalPaths: List<String>.unmodifiable(_photos),
            ),
          );
      final String? scope = _draftScope(workspace);
      if (scope != null) {
        try {
          await ref.read(reportIssueDraftStoreProvider).clear(scope);
        } on Object {
          // Submission is already safely queued. A stale local draft must not
          // misreport that successful operational write as a failed submit.
        }
      }
      if (!mounted) return;
      setState(() {
        _saving = false;
        _submittedAt = submittedAt;
      });
      // A driver has no My Work; sending them there is an access refusal.
      bool canSeeTasks;
      try {
        canSeeTasks = ref.read(canAccessModuleProvider(ModuleKey.tasks));
      } on Object {
        // Access not resolvable: Home is always reachable, My Work may not be.
        canSeeTasks = false;
      }
      await showDialog<void>(
        context: context,
        builder: (BuildContext dialogContext) => AlertDialog(
          title: Text(copy('savedTitle')),
          content: Text(
            canSeeTasks ? copy('savedBody') : copy('savedBodyNoTasks'),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(copy('stay')),
            ),
            FilledButton(
              key: const Key('reportIssue.afterSave'),
              onPressed: () {
                Navigator.pop(dialogContext);
                context.go(
                  canSeeTasks
                      ? const TasksRoute().location
                      : const HomeRoute().location,
                );
              },
              child: Text(canSeeTasks ? copy('viewTasks') : copy('backHome')),
            ),
          ],
        ),
      );
    } on Object {
      if (mounted) _message(copy('saveFailed'));
    } finally {
      if (mounted && _saving) setState(() => _saving = false);
    }
  }

  String _submissionDescription(ReportIssueCopy copy) {
    final List<String> lines = <String>[
      _details.text.trim(),
      '${copy('operation')}: ${copy(_operation)}',
      if (_operation == 'restricted' && _restriction.text.trim().isNotEmpty)
        '${copy('restriction')}: ${_restriction.text.trim()}',
      if (_requestWorkOrder) copy('requestWorkOrder'),
    ].where((String value) => value.isNotEmpty).toList(growable: false);
    return lines.join('\n');
  }

  void _markDraftDirty() {
    if (_restoringDraft || !mounted || !_draftSaved) return;
    setState(() => _draftSaved = false);
  }

  void _change(VoidCallback change) {
    setState(() {
      change();
      _draftSaved = false;
    });
  }

  String? _draftScope(WorkspaceContext? workspace) {
    if (workspace == null) return null;
    final String organisation =
        (workspace.tenantId ?? workspace.companyId ?? '').trim();
    if (organisation.isEmpty) return null;
    return <String>[
      organisation,
      workspace.activeCountry?.trim() ?? '',
      workspace.userId.trim(),
    ].join('|');
  }

  Future<void> _restoreDraft() async {
    final WorkspaceContext? workspace = ref.read(workspaceContextProvider);
    final String? scope = _draftScope(workspace);
    if (scope == null) return;
    try {
      final ReportIssueDraft? draft =
          await ref.read(reportIssueDraftStoreProvider).load(scope);
      if (draft == null || !mounted) return;
      _restoringDraft = true;
      _title.text = draft.title;
      if (_site.text.trim().isEmpty) _site.text = draft.site;
      if (_asset.text.trim().isEmpty) _asset.text = draft.assetNo;
      _details.text = draft.description;
      _restriction.text = draft.restriction;
      _photos
        ..clear()
        ..addAll(
          draft.photoLocalPaths.where((String path) => File(path).existsSync()),
        );
      setState(() {
        _priority = CorrectiveActionPriority.all.contains(draft.priority)
            ? draft.priority
            : CorrectiveActionPriority.medium;
        _category = <String>{
          'mechanical',
          'electrical',
          'hydraulic',
          'tyre',
          'body',
          'washing',
          'safety',
          'other',
        }.contains(draft.category)
            ? draft.category
            : 'mechanical';
        _operation =
            <String>{'yes', 'restricted', 'no'}.contains(draft.operation)
                ? draft.operation
                : 'restricted';
        _requestWorkOrder = draft.requestWorkOrder;
        _draftSaved = true;
      });
    } on Object {
      // A damaged or unavailable device draft never blocks a new report.
    } finally {
      _restoringDraft = false;
    }
  }

  Future<void> _saveDraft(ReportIssueCopy copy) async {
    final WorkspaceContext? workspace = ref.read(workspaceContextProvider);
    final String? scope = _draftScope(workspace);
    if (scope == null) {
      _message(copy('workspaceUnavailable'));
      return;
    }
    setState(() => _savingDraft = true);
    try {
      await ref.read(reportIssueDraftStoreProvider).save(
            scope,
            ReportIssueDraft(
              title: _title.text,
              site: _site.text,
              assetNo: _asset.text,
              description: _details.text,
              restriction: _restriction.text,
              priority: _priority,
              category: _category,
              operation: _operation,
              requestWorkOrder: _requestWorkOrder,
              photoLocalPaths: List<String>.unmodifiable(_photos),
              savedAt: DateTime.now(),
            ),
          );
      if (!mounted) return;
      setState(() => _draftSaved = true);
      _message(copy('draftSaved'));
    } on Object {
      if (mounted) _message(copy('saveFailed'));
    } finally {
      if (mounted) setState(() => _savingDraft = false);
    }
  }

  void _message(String value) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(value)));
  }
}

/// Follows the issue just submitted through the offline queue: waiting,
/// sent, or refused (with the server's own safe sentence). A refusal must
/// never look like "saved".
class _SubmittedSyncStatus extends ConsumerWidget {
  const _SubmittedSyncStatus({
    required this.since,
    required this.userId,
    required this.copy,
  });

  final DateTime since;
  final String userId;
  final ReportIssueCopy copy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<PendingCommand>? rows =
        ref.watch(reportIssueQueueProvider).value;
    if (rows == null) return const SizedBox.shrink();
    final String wire = CommandType.reportIssue.wireName;
    final DateTime from = since.subtract(const Duration(seconds: 5));
    PendingCommand? mine;
    for (final PendingCommand c in rows) {
      if (c.commandType == wire &&
          c.createdBy == userId &&
          !c.createdAt.isBefore(from)) {
        mine = c;
        break; // newest first
      }
    }
    final PendingCommand? command = mine;
    if (command == null) return const SizedBox.shrink();
    final bool synced = command.status == CommandStatus.synced;
    final bool refused = !synced &&
        (command.status == CommandStatus.failed ||
            (command.lastError?.trim().isNotEmpty ?? false));
    final String headline = synced
        ? copy('syncSent')
        : (refused ? copy('syncFailed') : copy('syncWaiting'));
    final TextTheme text = Theme.of(context).textTheme;
    final TpPalette palette = TpPalette.of(context);
    final Color color = synced
        ? palette.ok.base
        : (refused ? palette.critical.base : palette.textSecondary);
    final IconData icon = synced
        ? Icons.cloud_done_outlined
        : (refused ? Icons.error_outline : Icons.cloud_upload_outlined);
    return TpCard(
      key: const Key('reportIssue.syncStatus'),
      borderColor: refused ? palette.critical.base : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, color: color),
          const SizedBox(width: TpSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  headline,
                  style: text.titleSmall?.copyWith(color: color),
                ),
                if (refused) ...<Widget>[
                  if (command.lastError?.trim().isNotEmpty ??
                      false) ...<Widget>[
                    const SizedBox(height: TpSpace.xs),
                    Text(command.lastError!.trim(), style: text.bodyMedium),
                  ],
                  const SizedBox(height: TpSpace.xs),
                  Text(copy('syncFailedHint'), style: text.bodySmall),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.text, {this.first = false});
  final String text;
  final bool first;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(
          top: first ? 0 : TpSpace.xl,
          bottom: TpSpace.sm,
        ),
        child: Text(
          text,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: TpPalette.of(context).text,
                fontWeight: FontWeight.w700,
              ),
        ),
      );
}

class _IssueCategoryGrid extends StatelessWidget {
  const _IssueCategoryGrid({
    required this.selected,
    required this.copy,
    required this.onSelected,
  });

  final String selected;
  final ReportIssueCopy copy;
  final ValueChanged<String> onSelected;

  static const List<(String, IconData)> _items = <(String, IconData)>[
    ('mechanical', Icons.build_outlined),
    ('electrical', Icons.bolt_outlined),
    ('hydraulic', Icons.water_drop_outlined),
    ('tyre', Icons.tire_repair_outlined),
    ('body', Icons.directions_car_outlined),
    ('washing', Icons.water_outlined),
    ('safety', Icons.shield_outlined),
    ('other', Icons.more_horiz_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final TpPalette palette = TpPalette.of(context);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final int columns = constraints.maxWidth >= 360 ? 4 : 2;
        final double width =
            (constraints.maxWidth - TpSpace.sm * (columns - 1)) / columns;
        return Wrap(
          spacing: TpSpace.sm,
          runSpacing: TpSpace.sm,
          children: <Widget>[
            for (final (String key, IconData icon) in _items)
              SizedBox(
                width: width,
                child: Semantics(
                  selected: selected == key,
                  button: true,
                  child: InkWell(
                    onTap: () => onSelected(key),
                    borderRadius: BorderRadius.circular(TpRadius.md),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 140),
                      constraints: const BoxConstraints(minHeight: 64),
                      padding: const EdgeInsets.symmetric(
                        horizontal: TpSpace.sm,
                        vertical: TpSpace.md,
                      ),
                      decoration: BoxDecoration(
                        color: selected == key
                            ? palette.primarySoft
                            : palette.surface,
                        border: Border.all(
                          color: selected == key
                              ? palette.primary
                              : palette.borderStrong,
                          width: selected == key ? 2 : 1,
                        ),
                        borderRadius: BorderRadius.circular(TpRadius.md),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          TpIcon(icon, color: palette.primary, size: 25),
                          const SizedBox(height: 5),
                          Flexible(
                            child: Text(
                              copy(key),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(color: palette.text),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _PriorityChoice extends StatelessWidget {
  const _PriorityChoice({
    required this.value,
    required this.copy,
    required this.onChanged,
  });

  final String value;
  final ReportIssueCopy copy;
  final ValueChanged<String> onChanged;

  static const List<(String, IconData, TpStatus)> _items =
      <(String, IconData, TpStatus)>[
    (CorrectiveActionPriority.low, Icons.arrow_downward_rounded, TpStatus.ok),
    (CorrectiveActionPriority.medium, Icons.remove_rounded, TpStatus.warning),
    (
      CorrectiveActionPriority.high,
      Icons.priority_high_rounded,
      TpStatus.warning
    ),
    (
      CorrectiveActionPriority.critical,
      Icons.priority_high_rounded,
      TpStatus.critical
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final TpPalette palette = TpPalette.of(context);
    return Row(
      children: <Widget>[
        for (int index = 0; index < _items.length; index++) ...<Widget>[
          if (index > 0) const SizedBox(width: 2),
          Expanded(
            child: InkWell(
              key: Key('reportIssue.priority.${_items[index].$1}'),
              onTap: () => onChanged(_items[index].$1),
              borderRadius: BorderRadius.circular(TpRadius.md),
              child: Container(
                constraints: const BoxConstraints(minHeight: 58),
                padding: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: value == _items[index].$1
                      ? palette.forStatus(_items[index].$3).soft
                      : palette.surface,
                  border: Border.all(
                    color: value == _items[index].$1
                        ? palette.forStatus(_items[index].$3).base
                        : palette.borderStrong,
                  ),
                  borderRadius: BorderRadius.circular(TpRadius.md),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Icon(
                      _items[index].$2,
                      size: 21,
                      color: palette.forStatus(_items[index].$3).base,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      copy(_items[index].$1.toLowerCase()),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: palette.forStatus(_items[index].$3).base,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _OperationChoice extends StatelessWidget {
  const _OperationChoice({
    required this.value,
    required this.copy,
    required this.onChanged,
  });

  final String value;
  final ReportIssueCopy copy;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final TpPalette palette = TpPalette.of(context);
    const List<(String, IconData, TpStatus)> options =
        <(String, IconData, TpStatus)>[
      ('yes', Icons.check_circle_outline, TpStatus.ok),
      ('restricted', Icons.remove_circle_outline, TpStatus.warning),
      ('no', Icons.cancel_outlined, TpStatus.critical),
    ];
    return Row(
      children: <Widget>[
        for (int index = 0; index < options.length; index++) ...<Widget>[
          if (index > 0) const SizedBox(width: TpSpace.xs),
          Expanded(
            child: InkWell(
              onTap: () => onChanged(options[index].$1),
              borderRadius: BorderRadius.circular(TpRadius.md),
              child: Container(
                constraints: const BoxConstraints(minHeight: 58),
                padding: const EdgeInsets.symmetric(horizontal: TpSpace.xs),
                decoration: BoxDecoration(
                  color: value == options[index].$1
                      ? palette.forStatus(options[index].$3).soft
                      : palette.surface,
                  border: Border.all(
                    color: value == options[index].$1
                        ? palette.forStatus(options[index].$3).base
                        : palette.borderStrong,
                  ),
                  borderRadius: BorderRadius.circular(TpRadius.md),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Icon(
                      options[index].$2,
                      size: 20,
                      color: palette.forStatus(options[index].$3).base,
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        copy(options[index].$1),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _SelectedAssetSummary extends StatelessWidget {
  const _SelectedAssetSummary({
    super.key,
    required this.label,
    required this.assetNo,
    required this.site,
  });

  /// Read aloud with the card ("Asset"); the card itself shows only the
  /// asset (bold) and the site (quiet) with a lock: they cannot change here.
  final String label;
  final String assetNo;
  final String site;

  @override
  Widget build(BuildContext context) {
    final TpPalette palette = TpPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    return Semantics(
      label: label,
      child: TpCard(
        padding: const EdgeInsets.all(TpSpace.md),
        child: Row(
          children: <Widget>[
            Icon(
              Icons.directions_car_filled_outlined,
              size: TpSizing.iconLg,
              color: palette.textSecondary,
            ),
            const SizedBox(width: TpSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (assetNo.isNotEmpty)
                    Text(
                      assetNo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyLarge?.copyWith(
                        color: palette.text,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                  if (assetNo.isNotEmpty && site.isNotEmpty)
                    const SizedBox(height: TpSpace.xs),
                  if (site.isNotEmpty)
                    Text(
                      site,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: TpSpace.sm),
            Icon(
              Icons.lock_outline_rounded,
              size: TpSizing.iconMd,
              color: palette.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoStrip extends StatelessWidget {
  const _PhotoStrip({
    required this.photos,
    required this.addLabel,
    required this.onAdd,
    required this.onRemove,
  });

  final List<String> photos;
  final String addLabel;
  final VoidCallback? onAdd;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    final TpPalette palette = TpPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Material(
          color: palette.surfaceAlt,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            key: const Key('reportIssue.addPhoto'),
            onTap: onAdd,
            borderRadius: BorderRadius.circular(14),
            child: CustomPaint(
              painter: _UploadBorderPainter(
                color: onAdd == null ? palette.border : palette.borderStrong,
              ),
              child: SizedBox(
                height: 132,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Icon(
                      Icons.add_rounded,
                      color:
                          onAdd == null ? palette.textMuted : palette.primary,
                      size: 32,
                    ),
                    const SizedBox(height: TpSpace.sm),
                    Text(
                      addLabel,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: palette.text,
                            fontWeight: FontWeight.w700,
                            height: 22 / 16,
                          ),
                    ),
                    const SizedBox(height: TpSpace.sm),
                    Text(
                      '${photos.length}/${ReportIssuePhotoCapture.maxPhotos}',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: palette.textMuted,
                            fontWeight: FontWeight.w600,
                            height: 16 / 12,
                            letterSpacing: 0.2,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (photos.isNotEmpty) ...<Widget>[
          const SizedBox(height: TpSpace.sm),
          Wrap(
            spacing: TpSpace.sm,
            runSpacing: TpSpace.sm,
            children: <Widget>[
              for (int i = 0; i < photos.length; i++)
                Stack(
                  children: <Widget>[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(TpRadius.sm),
                      child: Image.file(
                        File(photos[i]),
                        width: 88,
                        height: 88,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 88,
                          height: 88,
                          color: palette.surfaceSunken,
                          child: const Icon(Icons.broken_image_outlined),
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      top: 2,
                      end: 2,
                      child: IconButton.filled(
                        visualDensity: VisualDensity.compact,
                        iconSize: 16,
                        onPressed: () => onRemove(i),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _UploadBorderPainter extends CustomPainter {
  const _UploadBorderPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final Path path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          const Radius.circular(14),
        ),
      );
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final double end = (distance + 6).clamp(0.0, metric.length).toDouble();
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance = end + 4;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _UploadBorderPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
