/// Read-only detail for ONE inspection - whichever of the two places it
/// might live: still sitting in this device's own submission queue, or
/// already a confirmed `inspections` row on the server.
///
/// [InspectionDetailRoute.inspectionId] carries either id transparently:
/// a queued entry's client-generated idempotency key, or a synced row's
/// server id. [_load] tries the queue first (cheap, local, and the only
/// place a `failed`/`pending` item's live status can be read from) and
/// falls back to the remote repository - the same "local truth first"
/// preference [InspectionWizardController.resumeOrStart] already applies
/// to drafts.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tyre_pulse/app/localization/tp_localizations.dart';
import 'package:tyre_pulse/app/router/back_navigation.dart';
import 'package:tyre_pulse/app/router/routes.dart';
import 'package:tyre_pulse/app/theme/tp_colors.dart';
import 'package:tyre_pulse/app/theme/tp_spacing.dart';
import 'package:tyre_pulse/core/design_system/design_system.dart';
import 'package:tyre_pulse/core/errors/app_error.dart';
import 'package:tyre_pulse/features/assets/domain/vehicle_type_display.dart';
import 'package:tyre_pulse/features/inspections/data/inspection_action_repository.dart';
import 'package:tyre_pulse/features/inspections/domain/inspection_action_plan.dart';
import 'package:tyre_pulse/features/inspections/domain/inspection_payload.dart';
import 'package:tyre_pulse/features/inspections/domain/inspection_record.dart';
import 'package:tyre_pulse/features/inspections/domain/queued_inspection.dart';
import 'package:tyre_pulse/features/inspections/domain/tyre_position_reading.dart';
import 'package:tyre_pulse/features/inspections/inspections_providers.dart';
import 'package:tyre_pulse/features/inspections/presentation/widgets/inspection_photo_viewer.dart';
import 'package:tyre_pulse/features/inspections/presentation/widgets/inspection_signature_pad.dart';
import 'package:tyre_pulse/features/inspections/presentation/widgets/raise_inspection_action_sheet.dart';
import 'package:tyre_pulse/features/tyre_diagram/domain/tyre_diagram_layouts.dart';
import 'package:tyre_pulse/features/tyre_diagram/domain/tyre_position_display.dart';
import 'package:tyre_pulse/features/tyre_diagram/presentation/tyre_detail_screen.dart';
import 'package:tyre_pulse/features/tyre_diagram/presentation/tyre_diagram_board.dart';

/// One shape both sources ([QueuedInspection] and [InspectionRecord]) are
/// normalised into, so the render half of this screen does not need to
/// branch on where the data came from more than once.
@immutable
class _InspectionView {
  const _InspectionView({
    required this.assetNo,
    required this.vehicleType,
    required this.site,
    required this.inspector,
    required this.inspectionDate,
    required this.status,
    required this.tyreConditions,
    this.approvalStatus,
    this.notes,
    this.findings,
    this.odometerKm,
    this.hourMeter,
    this.signature,
    this.gpsLat,
    this.gpsLng,
    this.gpsAccuracy,
    this.isLocalOnly = false,
    this.queueStatus,
    this.queueError,
    this.serverId,
    this.country,
  });

  factory _InspectionView.fromQueued(QueuedInspection q) {
    final InspectionPayload p = q.payload;
    return _InspectionView(
      assetNo: p.assetNo,
      vehicleType: p.vehicleType,
      site: p.site,
      inspector: p.inspector,
      inspectionDate: p.inspectionDate,
      status: p.status,
      tyreConditions: p.tyreConditions,
      approvalStatus: p.approvalStatus,
      notes: p.notes,
      findings: p.findings,
      odometerKm: p.odometerKm,
      hourMeter: p.hourMeter,
      signature: p.inspectorSignature,
      gpsLat: p.gpsFix?.latitude,
      gpsLng: p.gpsFix?.longitude,
      gpsAccuracy: p.gpsFix?.accuracyMeters,
      isLocalOnly: true,
      queueStatus: q.status,
      queueError: q.error,
    );
  }

  factory _InspectionView.fromRecord(InspectionRecord r) {
    final DateTime? parsedDate = DateTime.tryParse(r.inspectionDate);
    return _InspectionView(
      assetNo: r.assetNo,
      vehicleType: r.vehicleType,
      site: r.site,
      inspector: r.inspector,
      inspectionDate: parsedDate ?? DateTime.now(),
      status: r.status,
      tyreConditions: r.typedTyreConditions(),
      approvalStatus: r.approvalStatus,
      notes: r.notes,
      findings: r.findings,
      odometerKm: r.odometerKm,
      hourMeter: r.hourMeter,
      signature: r.inspectorSignature,
      gpsLat: r.gpsLat,
      gpsLng: r.gpsLng,
      gpsAccuracy: r.gpsAccuracy,
      serverId: r.id,
      country: r.country,
    );
  }

  final String assetNo;
  final String vehicleType;
  final String site;
  final String inspector;
  final DateTime inspectionDate;
  final String status;
  final Map<String, TyrePositionReading> tyreConditions;
  final String? approvalStatus;
  final String? notes;
  final String? findings;
  final num? odometerKm;
  final double? hourMeter;
  final String? signature;
  final double? gpsLat;
  final double? gpsLng;
  final double? gpsAccuracy;

  /// True when this view was built from the on-device queue rather than
  /// a confirmed server row.
  final bool isLocalOnly;
  final InspectionQueueStatus? queueStatus;
  final String? queueError;

  /// The confirmed `inspections.id`; null while only in the device queue.
  /// A corrective action can only point at a server row.
  final String? serverId;
  final String? country;

  bool get hasGps => gpsLat != null && gpsLng != null;

  /// The engine's view of THIS inspection - its own vehicle, never another.
  ActionInspectionFacts? get actionFacts {
    final String? id = serverId;
    if (id == null || id.isEmpty) return null;
    return ActionInspectionFacts(
      id: id,
      assetNo: assetNo,
      vehicleType: vehicleType,
      site: site,
      inspector: inspector,
      inspectionDate: inspectionDate,
      tyreConditions: tyreConditions,
      country: country,
      findings: findings,
      notes: notes,
      odometerKm: odometerKm,
      hourMeter: hourMeter,
    );
  }
}

class InspectionDetailScreen extends ConsumerStatefulWidget {
  const InspectionDetailScreen({required this.route, super.key});

  final InspectionDetailRoute route;

  @override
  ConsumerState<InspectionDetailScreen> createState() =>
      _InspectionDetailScreenState();
}

class _InspectionDetailScreenState
    extends ConsumerState<InspectionDetailScreen> {
  bool _didStartInitialLoad = false;
  bool _loading = true;
  AppError? _error;
  _InspectionView? _view;
  bool _isRetrying = false;

  /// Bumped on every load so a slow read of a PREVIOUS inspection can never
  /// paint over the one this screen now names.
  int _loadGeneration = 0;

  String get _inspectionId => widget.route.inspectionId.value;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didStartInitialLoad) return;
    _didStartInitialLoad = true;
    unawaited(_load());
  }

  @override
  void didUpdateWidget(covariant InspectionDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // go_router keys this page by its route PATTERN, so a `go` to another
    // inspection's detail (global search, a link) reuses this State and the
    // initial load does not run again. Without this the screen kept showing
    // the PREVIOUS inspection - another vehicle - under the new id. Same fix
    // as `InspectionApprovalReviewScreen.didUpdateWidget`.
    if (oldWidget.route.inspectionId.value == _inspectionId) return;
    _loadGeneration++;
    _view = null;
    _error = null;
    _loading = true;
    Future<void>.microtask(() {
      if (mounted) unawaited(_load());
    });
  }

  Future<void> _load() async {
    final int generation = ++_loadGeneration;
    final String id = _inspectionId;
    bool stale() =>
        !mounted || generation != _loadGeneration || id != _inspectionId;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final QueuedInspection? queued =
          await ref.read(inspectionSubmissionQueueProvider).byId(id);
      if (stale()) return;
      if (queued != null) {
        setState(() {
          _view = _InspectionView.fromQueued(queued);
          _loading = false;
        });
        return;
      }

      final InspectionRecord? record =
          await ref.read(inspectionRemoteRepositoryProvider).byId(id);
      if (stale()) return;
      setState(() {
        _view = record == null ? null : _InspectionView.fromRecord(record);
        _loading = false;
      });
    } on Object {
      if (!mounted || stale()) return;
      final AppLocalizations l10n = AppLocalizations.of(context);
      setState(() {
        _error = AppError(
          kind: AppErrorKind.unknown,
          message: l10n.inspectionDetailLoadErrorMessage,
          technical: 'InspectionDetailScreen._load failed',
          isRetryable: true,
        );
        _loading = false;
      });
    }
  }

  Future<void> _retry() async {
    setState(() => _isRetrying = true);
    try {
      await ref.read(inspectionSyncEngineProvider).flushQueue();
    } on Object {
      // Best-effort - the queue entry's own status (re-read below) already
      // says whether it is still pending, failed again, or gone because it
      // finally synced. Nothing further to report here.
    } finally {
      if (mounted) {
        setState(() => _isRetrying = false);
      }
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String fallback = TpBackFallbacks.forRoute(widget.route);

    return TpScaffold(
      backFallback: fallback,
      appBar: TpAppBar(
        title: l10n.inspectionDetailTitle,
        backFallback: fallback,
      ),
      body: _body(l10n),
    );
  }

  Widget _body(AppLocalizations l10n) {
    if (_loading) return const TpLoadingState();
    if (_error != null) {
      return TpErrorState(error: _error!, onRetry: _load);
    }
    final _InspectionView? view = _view;
    if (view == null) {
      return TpEmptyState(
        title: l10n.inspectionNotFoundTitle,
        message: l10n.inspectionNotFoundMessage,
      );
    }
    return _DetailBody(
      view: view,
      isRetrying: _isRetrying,
      onRetry: _retry,
      onRaiseAction: view.actionFacts == null ? null : _raiseAction,
    );
  }

  Future<void> _raiseAction() async {
    final ActionInspectionFacts? facts = _view?.actionFacts;
    if (facts == null) return;
    final RaiseActionsResult? result =
        await showRaiseInspectionActionSheet(context, inspection: facts);
    if (result == null || !mounted) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(
          l10n.inspectionRaiseActionDone(
            result.created,
            result.skipped,
            result.failedMessages.length,
          ),
        ),
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({
    required this.view,
    required this.isRetrying,
    required this.onRetry,
    this.onRaiseAction,
  });

  final _InspectionView view;
  final bool isRetrying;
  final VoidCallback onRetry;

  /// Null while the inspection is only in the device queue: an action must
  /// point at a confirmed server row.
  final Future<void> Function()? onRaiseAction;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TpPalette palette = TpPalette.of(context);
    final List<String> positions = diagramPositions(
      view.vehicleType,
      view.assetNo,
    );

    return ListView(
      padding: const EdgeInsets.all(TpSpace.lg),
      children: <Widget>[
        if (view.isLocalOnly)
          _QueueBanner(view: view, onRetry: onRetry, isRetrying: isRetrying),
        TpCard(
          margin: const EdgeInsets.only(bottom: TpSpace.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      view.assetNo,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  // The approval sits beside the status, in words people use,
                  // never the raw database value (`pending_approval`).
                  if (view.approvalStatus != null) ...<Widget>[
                    TpStatusChip(
                      status: _approvalTone(view.approvalStatus!),
                      label: _approvalLabel(l10n, view.approvalStatus!),
                      isCompact: true,
                    ),
                    const SizedBox(width: TpSpace.xs),
                  ],
                  TpStatusChip(
                    status: _statusTone(view.status),
                    label: view.status.isEmpty
                        ? l10n.inspectionStatusUnknown
                        : view.status,
                    isCompact: true,
                  ),
                ],
              ),
              if ((vehicleTypeDisplay(view.vehicleType) ?? '').isNotEmpty)
                Text(
                  vehicleTypeDisplay(view.vehicleType)!,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: palette.textSecondary),
                ),
              const SizedBox(height: TpSpace.sm),
              _InfoRow(icon: Icons.place_outlined, text: view.site),
              _InfoRow(
                icon: Icons.person_outline,
                text: view.inspector.isEmpty
                    ? l10n.inspectionInspectorUnknown
                    : view.inspector,
              ),
              _InfoRow(
                icon: Icons.event_outlined,
                text: _formatDate(view.inspectionDate),
              ),

            ],
          ),
        ),
        if ((view.odometerKm != null) || (view.hourMeter != null))
          TpCard(
            margin: const EdgeInsets.only(bottom: TpSpace.lg),
            child: Row(
              children: <Widget>[
                if (view.odometerKm != null)
                  Expanded(
                    child: _MetricTile(
                      label: l10n.inspectionOdometerLabel,
                      value: '${_meterText(view.odometerKm!)} km',
                    ),
                  ),
                if (view.hourMeter != null)
                  Expanded(
                    child: _MetricTile(
                      label: l10n.inspectionHourMeterLabel,
                      value: '${view.hourMeter} h',
                    ),
                  ),
              ],
            ),
          ),
        Text(
          l10n.inspectionTyrePositionsTitle,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: TpSpace.sm),
        TyreDiagramBoard(
          vehicleType: view.vehicleType,
          assetNo: view.assetNo,
          positions: positions,
          tyreData: <String, Map<String, Object?>>{
            for (final entry in view.tyreConditions.entries)
              entry.key: entry.value.toEntry(),
          },
          onPositionTap: (String position) => unawaited(
            pushTyreDetailScreen(
              context,
              positionCode: position,
              vehicleType: view.vehicleType,
              entry: view.tyreConditions[position]?.toEntry(),
              assetNo: view.assetNo,
              siteName: view.site,
              // This is a read, already-recorded inspection - there is no
              // live draft to write a corrected reading back into, so
              // "Adjust reading" renders honestly disabled on Take Action.
            ),
          ),
          width: MediaQuery.sizeOf(context).width - (TpSpace.lg * 2),
          // Same composition as the capture screen: vehicle artwork with
          // the recorded tyres on both sides.
          compact: true,
          captureMode: true,
        ),
        ..._observations(context, l10n, palette),
        const SizedBox(height: TpSpace.lg),
        if (onRaiseAction != null)
          TpButton.primary(
            label: l10n.inspectionRaiseActionButton,
            icon: Icons.assignment_late_outlined,
            isFullWidth: true,
            onPressed: () => unawaited(onRaiseAction!()),
          )
        else
          Text(
            l10n.inspectionRaiseActionNeedsSync,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: palette.textMuted),
          ),
        const SizedBox(height: TpSpace.lg),
        Text(
          l10n.inspectionInspectorSignatureLabel,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: TpSpace.sm),
        if (view.signature != null && view.signature!.isNotEmpty)
          InspectionSignaturePad(
            value: view.signature,
            readOnly: true,
          )
        else
          Text(
            l10n.inspectionSignatureMissing,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: palette.textMuted),
          ),
        const SizedBox(height: TpSpace.lg),
        Text(
          l10n.inspectionGpsSectionTitle,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: TpSpace.sm),
        if (view.hasGps)
          TpCard(
            child: Text(
              l10n.inspectionGpsCoordinates(
                view.gpsLat!.toStringAsFixed(5),
                view.gpsLng!.toStringAsFixed(5),
              ),
            ),
          )
        else
          Text(
            l10n.inspectionGpsUnavailable,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: palette.textMuted),
          ),
      ],
    );
  }

  /// The inspector's findings: the overall remark, then every tyre that
  /// carries a fault, a note or a photo - each with its OWN photo inline.
  List<Widget> _observations(
    BuildContext context,
    AppLocalizations l10n,
    TpPalette palette,
  ) {
    final String remark = (view.findings ?? view.notes ?? '').trim();
    final List<String> keys = view.tyreConditions.keys.toList()..sort();
    final List<String> findingKeys = <String>[
      for (final String k in keys)
        if (isActionFaultCondition(view.tyreConditions[k]!.condition) ||
            (view.tyreConditions[k]!.notes ?? '').trim().isNotEmpty ||
            view.tyreConditions[k]!.hasPhoto)
          k,
    ];
    if (remark.isEmpty && findingKeys.isEmpty) return const <Widget>[];
    final TextTheme text = Theme.of(context).textTheme;
    return <Widget>[
      const SizedBox(height: TpSpace.lg),
      Text(l10n.inspectionObservationsLabel, style: text.titleMedium),
      const SizedBox(height: TpSpace.sm),
      if (remark.isNotEmpty)
        TpCard(
          margin: const EdgeInsets.only(bottom: TpSpace.sm),
          child: Text(remark),
        ),
      for (final String k in findingKeys)
        _FindingRow(
          assetNo: view.assetNo,
          positionLabel: tyrePositionDisplayCode(
            view.vehicleType,
            k,
            assetNo: view.assetNo,
          ),
          reading: view.tyreConditions[k]!,
        ),
    ];
  }

  static String _formatDate(DateTime d) {
    final DateTime local = d.toLocal();
    final String y = local.year.toString().padLeft(4, '0');
    final String m = local.month.toString().padLeft(2, '0');
    final String day = local.day.toString().padLeft(2, '0');
    final String hh = local.hour.toString().padLeft(2, '0');
    final String mm = local.minute.toString().padLeft(2, '0');
    return '$y-$m-$day $hh:$mm';
  }

  static TpStatus _statusTone(String status) {
    final String s = status.toLowerCase();
    if (s.contains('done') || s.contains('complete')) return TpStatus.ok;
    if (s.contains('overdue') || s.contains('cancel')) {
      return TpStatus.critical;
    }
    if (s.contains('progress') || s.contains('pending')) {
      return TpStatus.info;
    }
    return TpStatus.neutral;
  }

  static String _approvalLabel(AppLocalizations l10n, String approval) {
    final String a = approval.toLowerCase();
    if (a.contains('approved')) return l10n.inspectionApprovalsApprovedTab;
    if (a.contains('reject') || a.contains('return')) {
      return l10n.inspectionApprovalsReturnedTab;
    }
    if (a.contains('pending')) return l10n.inspectionApprovalsPendingBadge;
    return approval;
  }

  static TpStatus _approvalTone(String approval) {
    final String a = approval.toLowerCase();
    if (a.contains('approved')) return TpStatus.ok;
    if (a.contains('reject')) return TpStatus.critical;
    if (a.contains('pending')) return TpStatus.warning;
    return TpStatus.neutral;
  }
}

class _QueueBanner extends StatelessWidget {
  const _QueueBanner({
    required this.view,
    required this.onRetry,
    required this.isRetrying,
  });

  final _InspectionView view;
  final VoidCallback onRetry;
  final bool isRetrying;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TpPalette palette = TpPalette.of(context);
    final bool failed = view.queueStatus == InspectionQueueStatus.failed;
    final TpStatus tone = failed ? TpStatus.critical : TpStatus.info;
    final TpStatusColors colors = palette.forStatus(tone);

    return Container(
      margin: const EdgeInsets.only(bottom: TpSpace.lg),
      padding: const EdgeInsets.all(TpSpace.md),
      decoration: BoxDecoration(
        color: colors.soft,
        borderRadius: BorderRadius.circular(TpRadius.md),
        border: Border.all(color: colors.base),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            failed ? Icons.error_outline : Icons.cloud_upload_outlined,
            color: colors.onSoft,
          ),
          const SizedBox(width: TpSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  failed
                      ? l10n.inspectionQueueFailedLabel
                      : l10n.inspectionQueuePendingLabel,
                  style: Theme.of(context)
                      .textTheme
                      .labelLarge
                      ?.copyWith(color: colors.onSoft),
                ),
                if (failed && view.queueError != null)
                  Text(
                    view.queueError!,
                    style: Theme.of(context)
                        .textTheme
                        .labelSmall
                        ?.copyWith(color: colors.onSoft),
                  ),
              ],
            ),
          ),
          TpButton.text(
            label: l10n.inspectionRetrySyncButton,
            isBusy: isRetrying,
            onPressed: isRetrying ? null : onRetry,
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: TpSpace.xs),
      child: Row(
        children: <Widget>[
          TpIcon(icon, size: TpSizing.iconSm),
          const SizedBox(width: TpSpace.xs),
          Text(text, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label, style: Theme.of(context).textTheme.labelSmall),
        Text(value, style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }
}

/// A whole reading without a trailing `.0`; a decimal one as stored.
String _meterText(num value) =>
    value == value.roundToDouble() ? value.toInt().toString() : '$value';

/// One tyre finding: position, condition, the inspector's remark, and that
/// tyre's own photo beside it ("No photo taken" when none was).
class _FindingRow extends StatelessWidget {
  const _FindingRow({
    required this.assetNo,
    required this.positionLabel,
    required this.reading,
  });

  final String assetNo;
  final String positionLabel;
  final TyrePositionReading reading;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final TpPalette palette = TpPalette.of(context);
    final String note = (reading.notes ?? '').trim();
    return TpCard(
      margin: const EdgeInsets.only(bottom: TpSpace.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          InspectionFindingPhoto(
            value: reading.photoUrl ?? reading.photoLocalPath,
            fileNameStem: '${assetNo}_$positionLabel',
          ),
          const SizedBox(width: TpSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '$positionLabel - ${reading.condition}',
                  style: text.titleSmall,
                ),
                if ((reading.serialNumber ?? '').trim().isNotEmpty)
                  Text(
                    reading.serialNumber!.trim(),
                    style: text.bodySmall?.copyWith(color: palette.textMuted),
                  ),
                if (note.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: TpSpace.xs),
                    child: Text(note, style: text.bodyMedium),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
