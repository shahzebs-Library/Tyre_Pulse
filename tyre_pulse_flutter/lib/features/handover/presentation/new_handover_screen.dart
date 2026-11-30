/// The vehicle handover capture wizard.
///
/// Ten steps: Vehicle (type, shift, vehicle, drivers, site) -> Previous shift
/// (what the last driver left, "I reviewed these") -> Meters -> Walk-around
/// checklist -> Equipment -> Documents -> Damage -> Outcome (condition, fit or
/// unfit, photos, notes) -> Signatures -> Review & submit. An in-progress
/// draft is auto-saved to a durable device store so a half-filled handover
/// survives the app being killed (`HandoverDraftStore`); on a successful
/// submit the draft is cleared. Submit goes through `HandoverSyncEngine`,
/// which queues the handover durably FIRST and then tries to deliver it - so
/// a handover captured offline is never lost. The draft carries ONE
/// `client_uuid` from the moment it starts, so every retry writes the same
/// row.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tyre_pulse/app/localization/tp_direction.dart'
    show TpDirection, TpIdentifierText;
import 'package:tyre_pulse/app/localization/tp_localizations.dart';
import 'package:tyre_pulse/app/router/back_navigation.dart';
import 'package:tyre_pulse/app/router/routes.dart';
import 'package:tyre_pulse/app/router/tp_back.dart';
import 'package:tyre_pulse/app/theme/tp_colors.dart';
import 'package:tyre_pulse/app/theme/tp_spacing.dart';
import 'package:tyre_pulse/core/design_system/design_system.dart';
import 'package:tyre_pulse/core/errors/app_error.dart';
import 'package:tyre_pulse/core/workspace/workspace_providers.dart';
import 'package:tyre_pulse/features/assets/data/vehicle_fleet_repository.dart';
import 'package:tyre_pulse/features/assets/domain/vehicle_asset.dart';
import 'package:tyre_pulse/features/assets/domain/vehicle_type_display.dart';
import 'package:tyre_pulse/features/assets/presentation/vehicle_fleet_providers.dart';
import 'package:tyre_pulse/features/handover/data/handover_photo_capture.dart';
import 'package:tyre_pulse/features/handover/data/handover_remote_repository.dart';
import 'package:tyre_pulse/features/handover/data/handover_sync_engine.dart';
import 'package:tyre_pulse/features/handover/domain/handover_damage_marker.dart';
import 'package:tyre_pulse/features/handover/domain/handover_draft.dart';
import 'package:tyre_pulse/features/handover/domain/handover_inspection.dart';
import 'package:tyre_pulse/features/handover/domain/handover_payload.dart';
import 'package:tyre_pulse/features/handover/domain/handover_record.dart';
import 'package:tyre_pulse/features/handover/domain/handover_signing.dart';
import 'package:tyre_pulse/features/handover/handover_providers.dart';
import 'package:tyre_pulse/features/handover/presentation/handover_copy.dart';
import 'package:tyre_pulse/features/handover/presentation/handover_full_copy.dart';
import 'package:tyre_pulse/features/handover/presentation/handover_ui.dart';
import 'package:tyre_pulse/features/handover/presentation/widgets/handover_damage_sheet.dart';
import 'package:tyre_pulse/features/handover/presentation/widgets/handover_photo_grid.dart';
import 'package:tyre_pulse/features/handover/presentation/widgets/handover_type_picker.dart';
import 'package:tyre_pulse/features/handover/presentation/widgets/handover_wizard_parts.dart';
import 'package:uuid/uuid.dart';

enum _HandoverStep {
  vehicle,
  previous,
  meters,
  checklist,
  equipment,
  documents,
  damage,
  outcome,
  signatures,
  review,
}

/// Widest the step content grows on a tablet or a desktop window; beyond
/// this the lines get too long to scan.
const double _maxContentWidth = 760;

class NewHandoverScreen extends ConsumerStatefulWidget {
  const NewHandoverScreen({required this.route, super.key});

  final NewHandoverRoute route;

  @override
  ConsumerState<NewHandoverScreen> createState() => _NewHandoverScreenState();
}

class _NewHandoverScreenState extends ConsumerState<NewHandoverScreen> {
  static const Uuid _uuid = Uuid();
  final String _sessionKey = _uuid.v4();

  /// The idempotency key of THIS draft. Generated once, restored with the
  /// draft, reused on every submit attempt.
  String _clientUuid = _uuid.v4();

  _HandoverStep _step = _HandoverStep.vehicle;

  String _assetNo = '';
  HandoverType _handoverType = HandoverType.shiftChange;
  HandoverShift? _shift;
  final TextEditingController _fromDriver = TextEditingController();
  final TextEditingController _toDriver = TextEditingController();
  final TextEditingController _odometer = TextEditingController();
  final TextEditingController _fuel = TextEditingController();
  final TextEditingController _adblue = TextEditingController();
  final TextEditingController _notes = TextEditingController();
  final TextEditingController _assetSearch = TextEditingController();
  final TextEditingController _toSite = TextEditingController();
  HandoverConditionRating? _condition;
  HandoverCleanliness? _cleanliness;
  bool? _fitToDrive;
  List<HandoverDamageMarker> _damages = <HandoverDamageMarker>[];
  List<String> _photos = <String>[];
  final TextEditingController _hourMeter = TextEditingController();
  final TextEditingController _site = TextEditingController();
  Map<HandoverCheckItem, HandoverCheckEntry> _checks =
      <HandoverCheckItem, HandoverCheckEntry>{};
  Map<HandoverEquipmentItem, HandoverEquipmentEntry> _equipment =
      <HandoverEquipmentItem, HandoverEquipmentEntry>{};
  Map<HandoverDocumentItem, bool> _documents = <HandoverDocumentItem, bool>{};
  bool _openIssuesReviewed = false;

  /// The previous handover's open issues for [_issuesAsset].
  HandoverOpenIssuesResult? _issues;
  String? _issuesAsset;
  bool _loadingIssues = false;

  /// The latest engine-hours reading on record for [_hoursAsset], or null.
  double? _registerHours;
  String? _hoursAsset;

  /// Driver register ids of the two parties. Cleared as soon as the typed
  /// name no longer matches the picked driver, so a stale id can never sign
  /// for somebody else.
  String? _fromDriverId;
  String? _toDriverId;
  String? _fromPickedName;
  String? _toPickedName;
  List<HandoverDriverOption> _drivers = const <HandoverDriverOption>[];
  List<String> _sites = const <String>[];

  bool _restoring = true;
  bool _submitting = false;
  bool _capturing = false;
  HandoverCheckItem? _capturingItem;
  Timer? _saveDebounce;

  @override
  void initState() {
    super.initState();
    final AssetNo? preset = widget.route.assetNo;
    if (preset != null && preset.value.trim().isNotEmpty) {
      _assetNo = preset.value.trim().toUpperCase();
    }
    for (final TextEditingController c in <TextEditingController>[
      _fromDriver,
      _toDriver,
      _hourMeter,
      _site,
      _toSite,
      _odometer,
      _fuel,
      _adblue,
      _notes,
    ]) {
      c.addListener(_scheduleSave);
    }
    _fromDriver.addListener(_syncPickedIds);
    _toDriver.addListener(_syncPickedIds);
    unawaited(_restore());
    unawaited(_loadDrivers());
    unawaited(_loadSites());
  }

  Future<void> _loadDrivers() async {
    final List<HandoverDriverOption> drivers = await ref
        .read(handoverRemoteRepositoryProvider)
        .listDrivers(country: ref.read(activeCountryProvider));
    if (mounted) setState(() => _drivers = drivers);
  }

  Future<void> _loadSites() async {
    final List<String> sites = await ref
        .read(handoverRemoteRepositoryProvider)
        .listSites(country: ref.read(activeCountryProvider));
    if (mounted) setState(() => _sites = sites);
  }

  Future<void> _loadIssues() async {
    final String asset = _assetNo.trim();
    if (asset.isEmpty) return;
    setState(() {
      _loadingIssues = true;
      _issuesAsset = asset;
    });
    unawaited(_loadRegisterHours(asset));
    final HandoverOpenIssuesResult result =
        await ref.read(handoverRemoteRepositoryProvider).openIssues(asset);
    if (!mounted || _assetNo.trim() != asset) return;
    setState(() {
      _issues = result;
      _loadingIssues = false;
    });
  }

  Future<void> _loadRegisterHours(String asset) async {
    final double? hours = await ref
        .read(handoverRemoteRepositoryProvider)
        .latestEngineHours(asset, country: ref.read(activeCountryProvider));
    if (!mounted || _assetNo.trim() != asset) return;
    setState(() {
      _registerHours = hours;
      _hoursAsset = asset;
    });
  }

  void _syncPickedIds() {
    if (_fromDriverId != null && _fromDriver.text.trim() != _fromPickedName) {
      _fromDriverId = null;
      _fromPickedName = null;
    }
    if (_toDriverId != null && _toDriver.text.trim() != _toPickedName) {
      _toDriverId = null;
      _toPickedName = null;
    }
  }

  Future<void> _pickDriver({required bool handing}) async {
    final HandoverDriverOption? picked =
        await showModalBottomSheet<HandoverDriverOption>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (BuildContext context) => FractionallySizedBox(
        heightFactor: 0.85,
        child: _DriverPickerSheet(drivers: _drivers),
      ),
    );
    if (!mounted || picked == null) return;
    _mutate(() {
      if (handing) {
        _fromPickedName = picked.name;
        _fromDriver.text = picked.name;
        _fromDriverId = picked.id;
      } else {
        _toPickedName = picked.name;
        _toDriver.text = picked.name;
        _toDriverId = picked.id;
      }
      if (_site.text.trim().isEmpty && (picked.site ?? '').trim().isNotEmpty) {
        _site.text = picked.site!.trim();
      }
    });
  }

  @override
  void dispose() {
    _saveDebounce?.cancel();
    for (final TextEditingController c in <TextEditingController>[
      _fromDriver,
      _toDriver,
      _odometer,
      _fuel,
      _adblue,
      _notes,
      _assetSearch,
      _toSite,
      _hourMeter,
      _site,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String get _userKey => ref.read(workspaceContextProvider)?.userId ?? '';

  Future<void> _restore() async {
    final String userKey = _userKey;
    final HandoverDraft? draft = userKey.isEmpty
        ? null
        : await ref.read(handoverDraftStoreProvider).read(userKey);
    if (!mounted) return;
    setState(() {
      if (draft != null && !draft.isEmpty) {
        // A preset asset from the route wins over a stale draft's asset.
        _assetNo = _assetNo.isNotEmpty ? _assetNo : draft.assetNo;
        _handoverType = draft.handoverType;
        _shift = draft.shift;
        _fromDriver.text = draft.fromDriver;
        _toDriver.text = draft.toDriver;
        _odometer.text = draft.odometerText;
        _fuel.text = draft.fuelText;
        _adblue.text = draft.adblueText;
        _condition = draft.conditionRating;
        _cleanliness = draft.cleanliness;
        _fitToDrive = draft.fitToDrive;
        _damages = List<HandoverDamageMarker>.of(draft.damages);
        _photos = List<String>.of(draft.photos);
        _notes.text = draft.notes;
        _hourMeter.text = draft.hourMeterText;
        _site.text = draft.site;
        _toSite.text = draft.toSite;
        _fromDriverId = draft.fromDriverId;
        _fromPickedName = draft.fromDriverId == null ? null : draft.fromDriver;
        _toDriverId = draft.toDriverId;
        _toPickedName = draft.toDriverId == null ? null : draft.toDriver;
        _checks = <HandoverCheckItem, HandoverCheckEntry>{
          for (final HandoverCheckEntry e in draft.checklist) e.item: e,
        };
        _equipment = <HandoverEquipmentItem, HandoverEquipmentEntry>{
          for (final HandoverEquipmentEntry e in draft.equipment) e.item: e,
        };
        _documents = <HandoverDocumentItem, bool>{
          for (final HandoverDocumentEntry e in draft.documents)
            if (e.carried != null) e.item: e.carried!,
        };
        _openIssuesReviewed = draft.openIssuesReviewed;
        if (draft.clientUuid != null && draft.clientUuid!.isNotEmpty) {
          _clientUuid = draft.clientUuid!;
        }
      }
      _restoring = false;
    });
  }

  HandoverDraft get _currentDraft => HandoverDraft(
        assetNo: _assetNo,
        handoverType: _handoverType,
        fromDriver: _fromDriver.text,
        toDriver: _toDriver.text,
        odometerText: _odometer.text,
        fuelText: _fuel.text,
        conditionRating: _condition,
        cleanliness: _cleanliness,
        damages: _damages,
        photos: _photos,
        notes: _notes.text,
        fromDriverId: _fromDriverId,
        toDriverId: _toDriverId,
        hourMeterText: _hourMeter.text,
        site: _site.text,
        clientUuid: _clientUuid,
        shift: _shift,
        toSite: _toSite.text,
        adblueText: _adblue.text,
        checklist: _checks.values.toList(),
        equipment: _equipment.values.toList(),
        documents: _documentEntries,
        fitToDrive: _fitToDrive,
        openIssuesReviewed: _openIssuesReviewed,
        previousHandoverId: _previousHandoverId,
      );

  List<HandoverDocumentEntry> get _documentEntries => <HandoverDocumentEntry>[
        for (final MapEntry<HandoverDocumentItem, bool> e in _documents.entries)
          HandoverDocumentEntry(item: e.key, carried: e.value),
      ];

  String? get _previousHandoverId =>
      _issuesAsset == _assetNo.trim() ? _issues?.issues?.handoverId : null;

  void _scheduleSave() {
    _saveDebounce?.cancel();
    _saveDebounce = Timer(const Duration(milliseconds: 400), _saveNow);
  }

  Future<void> _saveNow() async {
    final String userKey = _userKey;
    if (userKey.isEmpty) return;
    try {
      await ref.read(handoverDraftStoreProvider).save(userKey, _currentDraft);
    } on Object {
      // A failed draft save is non-fatal: the submission queue is the durable
      // path for completed work. Never block the wizard on it.
    }
  }

  void _mutate(VoidCallback change) {
    setState(change);
    _scheduleSave();
  }

  /// The fleet-register record of the picked asset, or null.
  VehicleAsset? get _asset =>
      _assetFor(_assetNo, ref.read(vehicleFleetListProvider));

  /// The fleet-register site of the picked asset, or null.
  String? get _registerSite {
    final String trimmed = (_asset?.site ?? '').trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  String? get _resolvedSite =>
      resolveHandoverSite(registerSite: _registerSite, typedSite: _site.text);

  HandoverVehicleClass get _vehicleClass =>
      handoverVehicleClassFor(_asset?.vehicleType, _assetNo);

  List<HandoverCheckItem> get _checkItems =>
      handoverChecklistFor(_vehicleClass);

  /// The answers for the items this vehicle's class actually has.
  List<HandoverCheckEntry> get _checklist => <HandoverCheckEntry>[
        for (final HandoverCheckItem i in _checkItems)
          if (_checks[i] case final HandoverCheckEntry e) e,
      ];

  static double? _parseNumber(String text) {
    final String trimmed = text.trim();
    if (trimmed.isEmpty) return null;
    return double.tryParse(trimmed.replaceAll(',', '.'));
  }

  static String _num(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();

  HandoverOpenIssues? get _previous =>
      _issuesAsset == _assetNo.trim() ? _issues?.issues : null;

  bool get _odometerJumped => handoverOdometerJumped(
        current: _parseNumber(_odometer.text),
        previous: _previous?.odometerKm,
      );

  /// The highest reading on record: the last handover or the fleet
  /// register, whichever is higher (web `previousReadings`).
  static ({double value, bool fromRegister})? _floor(
    double? lastHandover,
    double? register,
  ) {
    if (lastHandover == null && register == null) return null;
    if (register != null && (lastHandover == null || register > lastHandover)) {
      return (value: register, fromRegister: true);
    }
    return (value: lastHandover!, fromRegister: false);
  }

  ({double value, bool fromRegister})? get _odometerFloor =>
      _floor(_previous?.odometerKm, _asset?.currentKm?.toDouble());

  ({double value, bool fromRegister})? get _hourMeterFloor => _floor(
        _previous?.hourMeter,
        _hoursAsset == _assetNo.trim() ? _registerHours : null,
      );

  bool get _odometerLower => handoverMeterIsLower(
        current: _parseNumber(_odometer.text),
        previous: _odometerFloor?.value,
      );

  bool get _hourMeterLower => handoverMeterIsLower(
        current: _parseNumber(_hourMeter.text),
        previous: _hourMeterFloor?.value,
      );

  String _belowFloor(
    HandoverFullCopy copy,
    ({double value, bool fromRegister}) floor,
    String unit,
  ) {
    final String value = '${_num(floor.value)} $unit';
    return floor.fromRegister
        ? copy('meterBelowRegister').replaceAll('%v%', value)
        : copy.meterLower(value);
  }

  // --- navigation -----------------------------------------------------------

  /// Why the driver cannot leave the current step, or null.
  String? _stepIssue(
    AppLocalizations l10n,
    HandoverFullCopy copy, [
    _HandoverStep? step,
  ]) {
    switch (step ?? _step) {
      case _HandoverStep.vehicle:
        if (_assetNo.trim().isEmpty) return l10n.handoverNeedsVehicle;
        if (_handoverType.needsShift && _shift == null) {
          return copy('needShift');
        }
        if (_fromDriver.text.trim().isEmpty && _toDriver.text.trim().isEmpty) {
          return l10n.handoverNeedsDriver;
        }
        if (_resolvedSite == null) return l10n.handoverAuthSiteRequired;
        if (_handoverType.needsToSite && _toSite.text.trim().isEmpty) {
          return copy('needToSite');
        }
        if (_handoverType.needsToSite &&
            _toSite.text.trim().toUpperCase() ==
                (_resolvedSite ?? '').toUpperCase()) {
          return copy('toSiteSame');
        }
        return null;
      case _HandoverStep.previous:
        if ((_previous?.hasIssues ?? false) && !_openIssuesReviewed) {
          return copy('needReviewed');
        }
        return null;
      case _HandoverStep.meters:
        final List<HandoverMeterIssue> meter = validateHandoverMeters(
          odometerText: _odometer.text,
          hourMeterText: _hourMeter.text,
          fuelText: _fuel.text,
          adblueText: _adblue.text,
          previousOdometer: _odometerFloor?.value,
          previousHourMeter: _hourMeterFloor?.value,
        );
        if (meter.isEmpty) return null;
        return switch (meter.first) {
          HandoverMeterIssue.invalidNumber => l10n.handoverInvalidNumber,
          HandoverMeterIssue.odometerLower =>
            _belowFloor(copy, _odometerFloor!, 'km'),
          HandoverMeterIssue.hourMeterLower =>
            _belowFloor(copy, _hourMeterFloor!, 'h'),
          HandoverMeterIssue.fuelOutOfRange => l10n.handoverInvalidFuel,
          HandoverMeterIssue.adblueOutOfRange => copy('invalidAdblue'),
        };
      case _HandoverStep.checklist:
        if (_checklist.length < _checkItems.length) {
          return copy('needAllChecks');
        }
        final Iterable<HandoverCheckEntry> defects =
            _checklist.where((HandoverCheckEntry e) => e.isDefect);
        if (defects.any((HandoverCheckEntry e) => !e.hasPhoto)) {
          return copy('defectNeedsPhoto');
        }
        if (defects.any((HandoverCheckEntry e) => !e.hasNote)) {
          return copy('defectNeedsNote');
        }
        return null;
      case _HandoverStep.outcome:
        if (_condition == null) return l10n.handoverNeedsCondition;
        if (!_handoverType.isLegacy && _fitToDrive == null) {
          return copy('needFit');
        }
        if (_fitToDrive == false && _notes.text.trim().isEmpty) {
          return copy('unfitNeedsNote');
        }
        return null;
      case _HandoverStep.equipment:
        return switch (validateHandoverInventory(
          equipment: _equipment.values.toList(),
          documents: HandoverDocumentItem.values
              .map(
                (HandoverDocumentItem i) =>
                    HandoverDocumentEntry(item: i, carried: true),
              )
              .toList(),
        ).firstOrNull) {
          HandoverInventoryIssue.equipmentUnanswered => copy('equipUnanswered'),
          HandoverInventoryIssue.keysCount => copy('keysCount'),
          _ => null,
        };
      case _HandoverStep.documents:
        return _documents.length < HandoverDocumentItem.values.length
            ? copy('docsUnanswered')
            : null;
      case _HandoverStep.damage:
      case _HandoverStep.signatures:
      case _HandoverStep.review:
        return null;
    }
  }

  void _next() {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? issue = _stepIssue(l10n, HandoverFullCopy.of(context));
    if (issue != null) {
      unawaited(
        showHandoverInfoDialog(
          context,
          title: l10n.handoverNewTitle,
          message: issue,
        ),
      );
      return;
    }
    final int index = _step.index;
    if (index < _HandoverStep.values.length - 1) {
      final _HandoverStep next = _HandoverStep.values[index + 1];
      setState(() => _step = next);
      if (next == _HandoverStep.previous &&
          (_issues == null || _issuesAsset != _assetNo.trim())) {
        // A different vehicle than the one reviewed: the tick no longer
        // applies. A restored draft keeps its own tick.
        if (_issuesAsset != null && _issuesAsset != _assetNo.trim()) {
          _openIssuesReviewed = false;
        }
        unawaited(_loadIssues());
      }
    }
  }

  void _back() {
    final int index = _step.index;
    if (index > 0) {
      setState(() => _step = _HandoverStep.values[index - 1]);
    } else {
      TpBack.pop(context, fallback: TpBackFallbacks.forRoute(widget.route));
    }
  }

  // --- submit ---------------------------------------------------------------

  Future<void> _submit() async {
    if (_submitting) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final HandoverFullCopy copy = HandoverFullCopy.of(context);

    // Re-check every step; a restored draft may skip straight to the end.
    for (final _HandoverStep s in _HandoverStep.values) {
      final String? issue = _stepIssue(l10n, copy, s);
      if (issue != null) {
        setState(() => _step = s);
        await showHandoverInfoDialog(
          context,
          title: l10n.handoverNewTitle,
          message: issue,
        );
        return;
      }
    }

    // Site is always written: the asset's fleet-register site wins, else the
    // typed site; none at all refuses the save (web resolveHandoverSite).
    final String site = _resolvedSite!;

    final String notes = _notes.text.trim();

    final String userId = _userKey;
    final HandoverPayload payload = HandoverPayload(
      assetNo: _assetNo.trim(),
      handoverType: _handoverType,
      fromDriver:
          _fromDriver.text.trim().isEmpty ? null : _fromDriver.text.trim(),
      toDriver: _toDriver.text.trim().isEmpty ? null : _toDriver.text.trim(),
      handoverAt: DateTime.now().toUtc(),
      odometerKm: _parseNumber(_odometer.text),
      fuelLevelPct: _parseNumber(_fuel.text),
      conditionRating: _condition,
      cleanliness: _cleanliness,
      damages: _damages,
      photos: _photos,
      notes: notes,
      createdBy: userId.isEmpty ? null : userId,
      country: ref.read(activeCountryProvider),
      // A draft: both drivers sign it online through `sign_handover`, which
      // moves it to `pending_supervisor` after the receiving signature.
      approvalStatus: 'draft',
      fromDriverId: _fromDriverId,
      toDriverId: _toDriverId,
      hourMeter: _parseNumber(_hourMeter.text),
      site: site,
      shift: _handoverType.needsShift ? _shift : null,
      adbluePct: _parseNumber(_adblue.text),
      checklist: _checklist,
      equipment: _equipment.values.toList(),
      documents: _documentEntries,
      fitToDrive: _fitToDrive,
      toSite: _handoverType.needsToSite ? _toSite.text.trim() : null,
      openIssuesReviewed: _openIssuesReviewed,
      previousHandoverId: _previousHandoverId,
    );

    final List<HandoverSubmitIssue> issues = validateHandoverForSubmit(
      payload,
      previousHasIssues: _previous?.hasIssues ?? false,
    );
    if (issues.isNotEmpty) {
      await showHandoverInfoDialog(
        context,
        title: l10n.handoverNewTitle,
        message: _issueMessage(l10n, copy, issues.first),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final HandoverSubmitResult result =
          await ref.read(handoverSyncEngineProvider).submitNow(
                payload: payload,
                clientUuid: _clientUuid,
              );
      // Work is durable now - clear the in-progress draft.
      if (userId.isNotEmpty) {
        await ref.read(handoverDraftStoreProvider).clear(userId);
      }
      ref
        ..invalidate(handoverPendingCountProvider)
        ..invalidate(handoverQueueSummaryProvider)
        ..invalidate(myHandoversProvider)
        ..invalidate(pendingHandoversProvider);
      if (!mounted) return;

      final (String title, String message) = switch (result.outcome) {
        HandoverSubmitOutcome.deliveredNow => (
            l10n.handoverSubmittedTitle,
            result.photosWaiting > 0
                ? copy.savedPhotosLater(result.photosWaiting)
                : l10n.handoverSubmittedMessage,
          ),
        HandoverSubmitOutcome.queued => (
            l10n.handoverQueuedTitle,
            l10n.handoverQueuedMessage,
          ),
        HandoverSubmitOutcome.queuedWithWarning => (
            l10n.handoverQueuedWarningTitle,
            result.warning?.message ?? l10n.handoverQueuedWarningMessage,
          ),
      };
      if (result.outcome == HandoverSubmitOutcome.deliveredNow) {
        // Delivered: open the saved draft so both drivers sign it now.
        HandoverRecord? saved;
        try {
          saved = await ref
              .read(handoverRemoteRepositoryProvider)
              .byClientUuid(result.clientUuid);
        } on Object {
          saved = null;
        }
        if (!mounted) return;
        if (saved != null) {
          await showHandoverInfoDialog(
            context,
            title: title,
            message: result.photosWaiting > 0
                ? '$message\n\n${l10n.handoverAuthOpenToSign}'
                : l10n.handoverAuthOpenToSign,
          );
          if (!mounted) return;
          context.pushReplacement(
            HandoverDetailRoute(handoverId: HandoverId(saved.id)).location,
          );
          return;
        }
        // Saved on the server, but the row could not be read back yet: say
        // it is saved and where it will appear, not that it is already with
        // the supervisor (it still needs both signatures).
        await showHandoverInfoDialog(
          context,
          title: copy('savedTitle'),
          message: result.photosWaiting > 0
              ? '$message\n\n${copy('savedNotOpened')}'
              : copy('savedNotOpened'),
        );
        if (mounted) {
          TpBack.pop(context, fallback: TpBackFallbacks.forRoute(widget.route));
        }
        return;
      }
      await showHandoverInfoDialog(context, title: title, message: message);
      if (mounted) {
        TpBack.pop(context, fallback: TpBackFallbacks.forRoute(widget.route));
      }
    } on Object catch (error) {
      if (!mounted) return;
      final AppError appError =
          handoverAsAppError(error, l10n.handoverSubmitFailedMessage);
      await showHandoverInfoDialog(
        context,
        title: l10n.handoverSubmitFailedTitle,
        message: appError.message,
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  String _issueMessage(
    AppLocalizations l10n,
    HandoverFullCopy copy,
    HandoverSubmitIssue issue,
  ) {
    return switch (issue) {
      HandoverSubmitIssue.missingVehicle => l10n.handoverNeedsVehicle,
      HandoverSubmitIssue.missingHandoverType => l10n.handoverNeedsType,
      HandoverSubmitIssue.missingDriver => l10n.handoverNeedsDriver,
      HandoverSubmitIssue.missingShift => copy('needShift'),
      HandoverSubmitIssue.missingToSite => copy('needToSite'),
      HandoverSubmitIssue.openIssuesNotReviewed => copy('needReviewed'),
      HandoverSubmitIssue.defectNeedsPhoto => copy('defectNeedsPhoto'),
      HandoverSubmitIssue.defectNeedsNote => copy('defectNeedsNote'),
      HandoverSubmitIssue.missingConditionRating => l10n.handoverNeedsCondition,
      HandoverSubmitIssue.missingFitToDrive => copy('needFit'),
      HandoverSubmitIssue.unfitNeedsNote => copy('unfitNeedsNote'),
      HandoverSubmitIssue.toSiteSameAsSite => copy('toSiteSame'),
      HandoverSubmitIssue.equipmentUnanswered => copy('equipUnanswered'),
      HandoverSubmitIssue.keysCount => copy('keysCount'),
      HandoverSubmitIssue.documentsUnanswered => copy('docsUnanswered'),
      HandoverSubmitIssue.invalidMeterReading => l10n.handoverInvalidNumber,
      HandoverSubmitIssue.missingSignature => l10n.handoverNeedsSignature,
    };
  }

  // --- build ----------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final HandoverFullCopy copy = HandoverFullCopy.of(context);
    final String fallback = TpBackFallbacks.forRoute(widget.route);
    return TpScaffold(
      backFallback: fallback,
      appBar: TpAppBar(
        title: l10n.handoverNewTitle,
        subtitle: '${copy.stepOf(_step.index + 1, _HandoverStep.values.length)}'
            ' · ${_stepLabel(copy, _step)}',
        backFallback: fallback,
        onBack: _back,
      ),
      bottomNavigationBar: _restoring ? null : _bottomBar(l10n),
      body: _restoring
          ? const TpLoadingState()
          : SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _StepTrack(step: _step),
                  Expanded(child: _stepBody(l10n, copy)),
                ],
              ),
            ),
    );
  }

  String _stepLabel(HandoverFullCopy copy, _HandoverStep step) =>
      copy('step_${switch (step) {
        _HandoverStep.vehicle => 'vehicle',
        _HandoverStep.previous => 'previous',
        _HandoverStep.meters => 'meters',
        _HandoverStep.checklist => 'checklist',
        _HandoverStep.equipment => 'equipment',
        _HandoverStep.documents => 'documents',
        _HandoverStep.damage => 'damage',
        _HandoverStep.outcome => 'outcome',
        _HandoverStep.signatures => 'signatures',
        _HandoverStep.review => 'review',
      }}');

  Widget _bottomBar(AppLocalizations l10n) {
    final TpPalette palette = TpPalette.of(context);
    final bool isReview = _step == _HandoverStep.review;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(top: BorderSide(color: palette.border)),
      ),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxContentWidth),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                TpSpace.lg,
                TpSpace.sm,
                TpSpace.lg,
                TpSpace.sm,
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: TpButton.secondary(
                      label: l10n.actionBack,
                      icon: Icons.arrow_back,
                      onPressed: _submitting ? null : _back,
                    ),
                  ),
                  const SizedBox(width: TpSpace.md),
                  Expanded(
                    child: isReview
                        ? TpButton.primary(
                            key: const Key('handover.submit'),
                            label: l10n.handoverSubmit,
                            icon: Icons.check_circle_outline,
                            isBusy: _submitting,
                            onPressed:
                                _submitting ? null : () => unawaited(_submit()),
                          )
                        : TpButton.primary(
                            key: const Key('handover.next'),
                            label: l10n.handoverNext,
                            icon: Icons.arrow_forward,
                            onPressed: _next,
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// One step's scrolling page, centred and width-capped on a wide screen.
  Widget _page(List<Widget> children) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        TpSpace.lg,
        TpSpace.lg,
        TpSpace.lg,
        TpSpace.xxl,
      ),
      children: <Widget>[
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxContentWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ],
    );
  }

  Widget _intro(String text) => Padding(
        padding: const EdgeInsets.only(bottom: TpSpace.md),
        child: Text(
          text,
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(color: TpPalette.of(context).textMuted),
        ),
      );

  Widget _stepBody(AppLocalizations l10n, HandoverFullCopy copy) {
    return switch (_step) {
      _HandoverStep.vehicle => _vehicleStep(l10n, copy),
      _HandoverStep.previous => _previousStep(copy),
      _HandoverStep.meters => _metersStep(l10n, copy),
      _HandoverStep.checklist => _checklistStep(copy),
      _HandoverStep.equipment => _equipmentStep(copy),
      _HandoverStep.documents => _documentsStep(copy),
      _HandoverStep.damage => _damageStep(l10n, copy),
      _HandoverStep.outcome => _outcomeStep(l10n, copy),
      _HandoverStep.signatures => _signaturesStep(l10n, copy),
      _HandoverStep.review => _reviewStep(l10n, copy),
    };
  }

  // --- step 1: vehicle, type and drivers ------------------------------------

  Future<void> _scanAsset() async {
    final String? scanned = await context.push<String>(
      const ScannerRoute().location,
    );
    if (!mounted || scanned == null || scanned.trim().isEmpty) return;
    _mutate(() => _assetNo = scanned.trim().toUpperCase());
  }

  Widget _vehicleStep(AppLocalizations l10n, HandoverFullCopy copy) {
    final AsyncValue<VehicleFleetListOutcome> fleet =
        ref.watch(vehicleFleetListProvider);
    final String? registerSite = _registerSiteWatched(ref);
    return _page(<Widget>[
      HandoverTypePicker(
        value: _handoverType,
        shift: _shift,
        onTypeChanged: (HandoverType t) => _mutate(() => _handoverType = t),
        onShiftChanged: (HandoverShift s) => _mutate(() => _shift = s),
      ),
      const SizedBox(height: TpSpace.lg),
      Text(
        l10n.handoverVehicleLabel,
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: TpSpace.sm),
      if (_assetNo.isNotEmpty) ...<Widget>[
        _SelectedAssetCard(
          assetNo: _assetNo,
          asset: _assetFor(_assetNo, fleet),
          onClear: () => _mutate(() => _assetNo = ''),
        ),
        const SizedBox(height: TpSpace.md),
      ] else ...<Widget>[
        TpButton.secondary(
          label: l10n.handoverScanAsset,
          icon: Icons.qr_code_scanner_rounded,
          onPressed: () => unawaited(_scanAsset()),
        ),
        const SizedBox(height: TpSpace.md),
        TpSearchField(
          controller: _assetSearch,
          hint: l10n.handoverVehicleSearchHint,
          pad: TpSearchPad.mixed,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: TpSpace.md),
        _AssetResults(
          outcome: fleet,
          query: _assetSearch.text,
          selected: _assetNo,
          onPick: (String code) => _mutate(() => _assetNo = code),
        ),
        const SizedBox(height: TpSpace.md),
      ],
      Text(copy('people'), style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: TpSpace.sm),
      TpInput(
        label: copy('giverLabel'),
        controller: _fromDriver,
        hint: l10n.handoverDriverHint,
        textCapitalization: TextCapitalization.words,
      ),
      _RegisterPickButton(
        linked: _fromDriverId != null,
        enabled: _drivers.isNotEmpty,
        onPressed: () => unawaited(_pickDriver(handing: true)),
      ),
      const SizedBox(height: TpSpace.sm),
      TpInput(
        label: copy('receiverLabel'),
        controller: _toDriver,
        hint: l10n.handoverDriverHint,
        textCapitalization: TextCapitalization.words,
      ),
      _RegisterPickButton(
        linked: _toDriverId != null,
        enabled: _drivers.isNotEmpty,
        onPressed: () => unawaited(_pickDriver(handing: false)),
      ),
      const SizedBox(height: TpSpace.sm),
      if (registerSite != null)
        TpCard(
          child: Text(
            '${l10n.handoverAuthSite}: ${registerSite.toUpperCase()}\n'
            '${l10n.handoverAuthSiteFromRegister}',
          ),
        )
      else
        TpInput(
          label: l10n.handoverAuthSite,
          controller: _site,
          hint: l10n.handoverAuthSiteRequired,
          textCapitalization: TextCapitalization.characters,
        ),
      if (_handoverType.needsToSite) ...<Widget>[
        const SizedBox(height: TpSpace.md),
        TpInput(
          key: const Key('handover.toSite'),
          label: copy('toSite'),
          controller: _toSite,
          hint: copy('toSiteHint'),
          textCapitalization: TextCapitalization.characters,
        ),
        if (_sites.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: TpSpace.xs),
            child: Wrap(
              spacing: TpSpace.xs,
              runSpacing: TpSpace.xs,
              children: <Widget>[
                for (final String s in _sites.take(12))
                  if (s.toUpperCase() != (_resolvedSite ?? '').toUpperCase())
                    ChoiceChip(
                      label: Text(s),
                      selected:
                          _toSite.text.trim().toUpperCase() == s.toUpperCase(),
                      onSelected: (_) => _mutate(() => _toSite.text = s),
                    ),
              ],
            ),
          ),
      ],
    ]);
  }

  VehicleAsset? _assetFor(
    String code,
    AsyncValue<VehicleFleetListOutcome> fleet,
  ) {
    final List<VehicleAsset> assets = _assetsOf(fleet.value);
    final String wanted = code.trim().toUpperCase();
    for (final VehicleAsset a in assets) {
      if ((a.assetNo ?? '').trim().toUpperCase() == wanted) return a;
    }
    return null;
  }

  String? _registerSiteWatched(WidgetRef ref) {
    final String? site =
        _assetFor(_assetNo, ref.watch(vehicleFleetListProvider))?.site;
    final String trimmed = (site ?? '').trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  // --- step 2: previous shift -------------------------------------------------

  Widget _previousStep(HandoverFullCopy copy) {
    return _page(<Widget>[
      Text(copy('prevTitle'), style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: TpSpace.sm),
      HandoverPreviousIssuesCard(
        loading: _loadingIssues,
        result: _issuesAsset == _assetNo.trim() ? _issues : null,
        reviewed: _openIssuesReviewed,
        onReviewed: (bool v) => _mutate(() => _openIssuesReviewed = v),
        onRetry: () => unawaited(_loadIssues()),
      ),
    ]);
  }

  // --- step 3: meters ---------------------------------------------------------

  Widget _metersStep(AppLocalizations l10n, HandoverFullCopy copy) {
    final HandoverOpenIssues? prev = _previous;
    Widget? hint(
      bool lower,
      ({double value, bool fromRegister})? floor,
      String unit,
    ) {
      if (floor == null) return null;
      final String value = '${_num(floor.value)} $unit'.trim();
      final TpStatusColors warn =
          TpPalette.of(context).forStatus(TpStatus.critical);
      return Padding(
        padding: const EdgeInsets.only(top: TpSpace.xs),
        child: Text(
          lower ? _belowFloor(copy, floor, unit) : copy.lastReading(value),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: lower ? warn.base : TpPalette.of(context).textMuted,
              ),
        ),
      );
    }

    return _page(<Widget>[
      TpInput(
        key: const Key('handover.odometer'),
        label: l10n.handoverOdometerLabel,
        controller: _odometer,
        useNumberPad: true,
        padUnit: 'km',
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        onChanged: (_) => setState(() {}),
      ),
      if (hint(_odometerLower, _odometerFloor, 'km') case final Widget w) w,
      if (_odometerJumped)
        Padding(
          padding: const EdgeInsets.only(top: TpSpace.xs),
          child: Text(
            key: const Key('handover.odometerJump'),
            copy.odometerJump(
              _num(_parseNumber(_odometer.text)! - prev!.odometerKm!),
            ),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: TpPalette.of(context).forStatus(TpStatus.warning).base,
                ),
          ),
        ),
      const SizedBox(height: TpSpace.md),
      TpInput(
        label: l10n.handoverAuthHourMeter,
        controller: _hourMeter,
        useNumberPad: true,
        padUnit: l10n.numberPadUnitHours,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        onChanged: (_) => setState(() {}),
      ),
      if (hint(_hourMeterLower, _hourMeterFloor, 'h') case final Widget w) w,
      const SizedBox(height: TpSpace.md),
      Row(
        children: <Widget>[
          Expanded(
            child: TpInput(
              label: l10n.handoverFuelLabel,
              controller: _fuel,
              useNumberPad: true,
              padUnit: '%',
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
            ),
          ),
          const SizedBox(width: TpSpace.md),
          Expanded(
            child: TpInput(
              label: copy('adblue'),
              controller: _adblue,
              useNumberPad: true,
              padUnit: '%',
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
            ),
          ),
        ],
      ),
    ]);
  }

  // --- step 4: walk-around checklist ----------------------------------------

  Future<void> _captureDefectPhoto(HandoverCheckItem item) async {
    if (_capturing) return;
    setState(() {
      _capturing = true;
      _capturingItem = item;
    });
    try {
      final String? path = await ref.read(handoverPhotoCaptureProvider).capture(
            sessionKey: _sessionKey,
            source: HandoverPhotoSource.camera,
          );
      if (!mounted || path == null) return;
      _mutate(() {
        final HandoverCheckEntry current = _checks[item] ??
            HandoverCheckEntry(item: item, result: HandoverCheckResult.defect);
        _checks = <HandoverCheckItem, HandoverCheckEntry>{
          ..._checks,
          item: current.copyWith(photoLocalPath: path, clearPhotoUrl: true),
        };
      });
    } on Object {
      // A declined capture is a no-op.
    } finally {
      if (mounted) {
        setState(() {
          _capturing = false;
          _capturingItem = null;
        });
      }
    }
  }

  void _setCheck(HandoverCheckItem item, HandoverCheckEntry entry) {
    _mutate(
      () => _checks = <HandoverCheckItem, HandoverCheckEntry>{
        ..._checks,
        item: entry,
      },
    );
  }

  Widget _checklistStep(HandoverFullCopy copy) {
    final List<HandoverCheckItem> items = _checkItems;
    return _page(<Widget>[
      _intro(copy('checkIntro')),
      Row(
        children: <Widget>[
          Expanded(
            child: Text(
              copy.checklistFor(copy.vehicleClass(_vehicleClass)),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          TpStatusChip(
            status: _checklist.length == items.length
                ? TpStatus.ok
                : TpStatus.neutral,
            label: copy.checkProgress(_checklist.length, items.length),
            isCompact: true,
          ),
        ],
      ),
      const SizedBox(height: TpSpace.sm),
      for (final HandoverCheckItem item in items)
        Padding(
          padding: const EdgeInsets.only(bottom: TpSpace.sm),
          child: HandoverChecklistRow(
            item: item,
            entry: _checks[item],
            photoBusy: _capturingItem == item,
            onResult: (HandoverCheckResult r) => _setCheck(
              item,
              (_checks[item] ?? HandoverCheckEntry(item: item, result: r))
                  .copyWith(result: r),
            ),
            onNote: (String note) {
              final HandoverCheckEntry? current = _checks[item];
              if (current == null) return;
              _setCheck(item, current.copyWith(note: note));
            },
            onPhoto: () => unawaited(_captureDefectPhoto(item)),
          ),
        ),
    ]);
  }

  // --- step 5: equipment ------------------------------------------------------

  Future<void> _pickExpiry(HandoverEquipmentItem item) async {
    final HandoverEquipmentEntry current =
        _equipment[item] ?? HandoverEquipmentEntry(item: item);
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(current.expiry ?? '') ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 10),
    );
    if (!mounted || picked == null) return;
    String two(int v) => v.toString().padLeft(2, '0');
    _setEquipment(
      current.copyWith(
        expiry: '${picked.year}-${two(picked.month)}-${two(picked.day)}',
        present: current.present ?? true,
      ),
    );
  }

  void _setEquipment(HandoverEquipmentEntry entry) {
    _mutate(
      () => _equipment = <HandoverEquipmentItem, HandoverEquipmentEntry>{
        ..._equipment,
        entry.item: entry,
      },
    );
  }

  Widget _equipmentStep(HandoverFullCopy copy) {
    final DateTime today = DateTime.now();
    return _page(<Widget>[
      _intro(copy('equipIntro')),
      for (final HandoverEquipmentItem item in HandoverEquipmentItem.values)
        Padding(
          padding: const EdgeInsets.only(bottom: TpSpace.sm),
          child: HandoverEquipmentRow(
            item: item,
            entry: _equipment[item],
            today: today,
            onChanged: _setEquipment,
            onPickExpiry: () => unawaited(_pickExpiry(item)),
          ),
        ),
    ]);
  }

  // --- step 6: documents ------------------------------------------------------

  Widget _documentsStep(HandoverFullCopy copy) {
    return _page(<Widget>[
      _intro(copy('docIntro')),
      for (final HandoverDocumentItem item in HandoverDocumentItem.values)
        Padding(
          padding: const EdgeInsets.only(bottom: TpSpace.sm),
          child: HandoverDocumentRow(
            item: item,
            carried: _documents[item],
            onChanged: (bool v) => _mutate(
              () => _documents = <HandoverDocumentItem, bool>{
                ..._documents,
                item: v,
              },
            ),
          ),
        ),
    ]);
  }

  // --- step 7: damage ---------------------------------------------------------

  Widget _damageStep(AppLocalizations l10n, HandoverFullCopy copy) {
    final int previousDamage = _previous?.damageCount ?? 0;
    return _page(<Widget>[
      _intro(copy('damageIntro')),
      if (previousDamage > 0)
        Padding(
          padding: const EdgeInsets.only(bottom: TpSpace.md),
          child: TpCard(
            background: TpPalette.of(context).forStatus(TpStatus.info).soft,
            child: Text(
              '${copy('prevDamage')}: ${copy.prevDamageCount(previousDamage)}',
            ),
          ),
        ),
      Row(
        children: <Widget>[
          Expanded(
            child: Text(
              l10n.handoverDamageSectionTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          TpStatusChip(
            status: _damages.isEmpty ? TpStatus.neutral : TpStatus.warning,
            label: '${_damages.length}',
            isCompact: true,
          ),
        ],
      ),
      const SizedBox(height: TpSpace.sm),
      if (_damages.isEmpty)
        TpCard(
          child: Text(
            l10n.handoverNoDamage,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        )
      else
        for (int i = 0; i < _damages.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: TpSpace.sm),
            child: _DamageRow(
              marker: _damages[i],
              onEdit: () => unawaited(_editDamage(i)),
              onToggleCarried: (bool v) => _mutate(
                () => _damages = <HandoverDamageMarker>[
                  for (int j = 0; j < _damages.length; j++)
                    if (j == i)
                      _damages[j].copyWith(carriedOver: v)
                    else
                      _damages[j],
                ],
              ),
              onRemove: () => _mutate(
                () => _damages = <HandoverDamageMarker>[
                  ..._damages,
                ]..removeAt(i),
              ),
            ),
          ),
      const SizedBox(height: TpSpace.sm),
      TpButton.secondary(
        label: l10n.handoverAddDamage,
        icon: Icons.add,
        onPressed: () => unawaited(_addDamage()),
      ),
    ]);
  }

  Future<void> _addDamage() async {
    final HandoverDamageMarker? marker =
        await showHandoverDamageSheet(context, sessionKey: _sessionKey);
    if (!mounted || marker == null) return;
    _mutate(() => _damages = <HandoverDamageMarker>[..._damages, marker]);
  }

  Future<void> _editDamage(int index) async {
    final HandoverDamageMarker? marker = await showHandoverDamageSheet(
      context,
      sessionKey: _sessionKey,
      initial: _damages[index],
    );
    if (!mounted || marker == null) return;
    final bool carried = _damages[index].carriedOver;
    _mutate(
      () => _damages = <HandoverDamageMarker>[
        for (int i = 0; i < _damages.length; i++)
          if (i == index)
            marker.copyWith(carriedOver: carried)
          else
            _damages[i],
      ],
    );
  }

  // --- step 8: outcome, photos and notes --------------------------------------

  Future<void> _addPhoto(HandoverPhotoSource source) async {
    if (_capturing) return;
    setState(() => _capturing = true);
    try {
      final String? path = await ref.read(handoverPhotoCaptureProvider).capture(
            sessionKey: _sessionKey,
            source: source,
          );
      if (!mounted || path == null) return;
      _mutate(() => _photos = <String>[..._photos, path]);
    } on Object {
      // A declined pick is a no-op.
    } finally {
      if (mounted) setState(() => _capturing = false);
    }
  }

  Future<void> _choosePhotoSource() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final HandoverPhotoSource? source =
        await TpBottomSheet.show<HandoverPhotoSource>(
      context: context,
      title: l10n.handoverPhotosLabel,
      builder: (BuildContext sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(
          TpSpace.lg,
          0,
          TpSpace.lg,
          TpSpace.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            TpButton.primary(
              label: l10n.handoverPhotoCamera,
              icon: Icons.photo_camera_outlined,
              onPressed: () =>
                  Navigator.of(sheetContext).pop(HandoverPhotoSource.camera),
            ),
            const SizedBox(height: TpSpace.sm),
            TpButton.secondary(
              label: l10n.handoverPhotoGallery,
              icon: Icons.photo_library_outlined,
              onPressed: () =>
                  Navigator.of(sheetContext).pop(HandoverPhotoSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source != null) await _addPhoto(source);
  }

  Widget _outcomeStep(AppLocalizations l10n, HandoverFullCopy copy) {
    final TpStatusColors critical =
        TpPalette.of(context).forStatus(TpStatus.critical);
    return _page(<Widget>[
      Text(copy('fitTitle'), style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: TpSpace.sm),
      HandoverChoice<bool>(
        key: const Key('handover.fit'),
        value: _fitToDrive,
        options: <(bool, String, IconData?)>[
          (true, copy('fit'), Icons.verified_outlined),
          (false, copy('unfit'), Icons.block),
        ],
        onChanged: (bool v) => _mutate(() => _fitToDrive = v),
      ),
      if (_fitToDrive == false)
        Padding(
          padding: const EdgeInsets.only(top: TpSpace.sm),
          child: TpCard(
            background: critical.soft,
            borderColor: critical.base,
            child: Text(
              copy('unfitWarn'),
              style: TextStyle(color: critical.onSoft),
            ),
          ),
        ),
      const SizedBox(height: TpSpace.lg),
      Text(
        l10n.handoverConditionLabel,
        style: Theme.of(context).textTheme.labelLarge,
      ),
      const SizedBox(height: TpSpace.sm),
      HandoverChoice<HandoverConditionRating>(
        value: _condition,
        options: <(HandoverConditionRating, String, IconData?)>[
          for (final HandoverConditionRating r
              in HandoverConditionRating.values)
            (r, handoverConditionLabel(l10n, r), null),
        ],
        onChanged: (HandoverConditionRating r) => _mutate(() => _condition = r),
      ),
      const SizedBox(height: TpSpace.md),
      Text(
        l10n.handoverCleanlinessLabel,
        style: Theme.of(context).textTheme.labelLarge,
      ),
      const SizedBox(height: TpSpace.sm),
      HandoverChoice<HandoverCleanliness>(
        value: _cleanliness,
        options: <(HandoverCleanliness, String, IconData?)>[
          for (final HandoverCleanliness c in HandoverCleanliness.values)
            (c, handoverCleanlinessLabel(l10n, c), null),
        ],
        onChanged: (HandoverCleanliness c) => _mutate(() => _cleanliness = c),
      ),
      const SizedBox(height: TpSpace.lg),
      Text(
        l10n.handoverPhotosLabel,
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: TpSpace.sm),
      HandoverPhotoGrid(
        references: _photos,
        onAdd: _capturing ? null : () => unawaited(_choosePhotoSource()),
        onRemove: (int i) =>
            _mutate(() => _photos = <String>[..._photos]..removeAt(i)),
      ),
      const SizedBox(height: TpSpace.lg),
      TpInput(
        label: l10n.handoverNotesLabel,
        controller: _notes,
        hint: l10n.handoverNotesHint,
        maxLines: 4,
        textCapitalization: TextCapitalization.sentences,
      ),
    ]);
  }

  // --- step 9: signatures -----------------------------------------------------

  Widget _signaturesStep(AppLocalizations l10n, HandoverFullCopy copy) {
    // Signing is a legal act recorded online by `sign_handover` with server
    // time and location, once per party, on the saved draft. A wizard that is
    // often finished offline must not hold it.
    Widget party(IconData icon, String role, String name) => TpCard(
          child: Row(
            children: <Widget>[
              Icon(icon, color: TpPalette.of(context).primary),
              const SizedBox(width: TpSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(role, style: Theme.of(context).textTheme.titleSmall),
                    Text(
                      name.isEmpty ? l10n.valueUnavailable : name,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              TpStatusChip(
                status: TpStatus.neutral,
                label: l10n.handoverAuthNotSigned,
                isCompact: true,
              ),
            ],
          ),
        );
    return _page(<Widget>[
      Text(
        l10n.handoverAuthSignaturesTitle,
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: TpSpace.sm),
      _intro(copy('sigIntro')),
      party(
        Icons.looks_one_outlined,
        copy('sigGiver'),
        _fromDriver.text.trim(),
      ),
      const SizedBox(height: TpSpace.sm),
      party(
        Icons.looks_two_outlined,
        copy('sigReceiver'),
        _toDriver.text.trim(),
      ),
      const SizedBox(height: TpSpace.md),
      TpCard(
        background: TpPalette.of(context).forStatus(TpStatus.info).soft,
        child: Text(copy('sigWitness')),
      ),
    ]);
  }

  // --- step 10: review ---------------------------------------------------------

  Widget _reviewStep(AppLocalizations l10n, HandoverFullCopy copy) {
    final AsyncValue<VehicleFleetListOutcome> fleet =
        ref.watch(vehicleFleetListProvider);
    final VehicleAsset? asset = _assetFor(_assetNo, fleet);
    final List<HandoverCheckEntry> defects =
        _checklist.where((HandoverCheckEntry e) => e.isDefect).toList();
    final List<String> missingEquipment = <String>[
      for (final HandoverEquipmentEntry e in _equipment.values)
        if (e.isMissing) copy.equipment(e.item),
    ];
    final List<String> missingDocs = <String>[
      for (final MapEntry<HandoverDocumentItem, bool> e in _documents.entries)
        if (!e.value) copy.document(e.key),
    ];
    final List<(String, String)> rows = <(String, String)>[
      (l10n.handoverTypeLabel, handoverTypeLabel(l10n, _handoverType)),
      if (_handoverType.needsShift && _shift != null)
        (copy('shift'), copy.shift(_shift!)),
      (
        l10n.handoverVehicleLabel,
        _assetNo.isEmpty
            ? l10n.valueUnavailable
            : TpDirection.isolateLtr(_assetNo)
      ),
      if (_fromDriver.text.trim().isNotEmpty)
        (copy('giverLabel'), _fromDriver.text.trim()),
      if (_toDriver.text.trim().isNotEmpty)
        (copy('receiverLabel'), _toDriver.text.trim()),
      if (_resolvedSite != null) (l10n.handoverAuthSite, _resolvedSite!),
      if (_handoverType.needsToSite && _toSite.text.trim().isNotEmpty)
        (copy('toSite'), _toSite.text.trim().toUpperCase()),
      if (_previous != null)
        (
          copy('reviewReviewed'),
          _openIssuesReviewed ? copy('yes') : copy('no')
        ),
      if (_odometer.text.trim().isNotEmpty)
        (
          l10n.handoverOdometerLabel,
          TpDirection.isolateLtr('${_odometer.text.trim()} km')
        ),
      if (_hourMeter.text.trim().isNotEmpty)
        (l10n.handoverAuthHourMeter, _hourMeter.text.trim()),
      if (_fuel.text.trim().isNotEmpty)
        (
          l10n.handoverFuelLabel,
          TpDirection.isolateLtr('${_fuel.text.trim()}%')
        ),
      if (_adblue.text.trim().isNotEmpty)
        (copy('adblue'), TpDirection.isolateLtr('${_adblue.text.trim()}%')),
      (
        copy('step_checklist'),
        copy.checkProgress(_checklist.length, _checkItems.length)
      ),
      (
        copy('reviewDefects'),
        defects.isEmpty
            ? copy('none')
            : defects
                .map((HandoverCheckEntry e) => copy.checkItem(e.item))
                .join(', ')
      ),
      (
        copy('reviewEquipmentMissing'),
        missingEquipment.isEmpty ? copy('none') : missingEquipment.join(', ')
      ),
      (
        copy('reviewDocsMissing'),
        missingDocs.isEmpty ? copy('none') : missingDocs.join(', ')
      ),
      (l10n.handoverDamageSectionTitle, '${_damages.length}'),
      if (_condition != null)
        (
          l10n.handoverConditionLabel,
          handoverConditionLabel(l10n, _condition!)
        ),
      if (_cleanliness != null)
        (
          l10n.handoverCleanlinessLabel,
          handoverCleanlinessLabel(l10n, _cleanliness!)
        ),
      if (_fitToDrive != null)
        (copy('reviewFit'), _fitToDrive! ? copy('fit') : copy('unfit')),
      (l10n.handoverPhotosLabel, '${_photos.length}'),
      (l10n.handoverAuthSignaturesTitle, l10n.handoverAuthNotSigned),
    ];
    return _page(<Widget>[
      if (_issues?.status == HandoverOpenIssuesStatus.offline)
        Padding(
          padding: const EdgeInsets.only(bottom: TpSpace.md),
          child: TpCard(
            background: TpPalette.of(context).forStatus(TpStatus.warning).soft,
            child: Text(copy('offlineBanner')),
          ),
        ),
      if (asset != null && (asset.make != null || asset.model != null))
        Padding(
          padding: const EdgeInsets.only(bottom: TpSpace.sm),
          child: Text(
            <String?>[asset.make, asset.model]
                .where((String? v) => v != null && v.trim().isNotEmpty)
                .join(' '),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: TpPalette.of(context).textMuted,
                ),
          ),
        ),
      TpCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (int i = 0; i < rows.length; i++) ...<Widget>[
              if (i > 0) const Divider(height: TpSpace.lg),
              _ReviewRow(label: rows[i].$1, value: rows[i].$2),
            ],
          ],
        ),
      ),
      if (_notes.text.trim().isNotEmpty) ...<Widget>[
        const SizedBox(height: TpSpace.md),
        Text(
          l10n.handoverNotesLabel,
          style: Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(height: TpSpace.xs),
        TpCard(child: Text(_notes.text.trim())),
      ],
    ]);
  }

  List<VehicleAsset> _assetsOf(VehicleFleetListOutcome? outcome) {
    return switch (outcome) {
      VehicleFleetListLoaded(assets: final List<VehicleAsset> a) => a,
      VehicleFleetListFromCache(assets: final List<VehicleAsset> a) => a,
      _ => const <VehicleAsset>[],
    };
  }
}

// ---------------------------------------------------------------------------

class _StepTrack extends StatelessWidget {
  const _StepTrack({required this.step});

  final _HandoverStep step;

  @override
  Widget build(BuildContext context) {
    final TpPalette palette = TpPalette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        TpSpace.lg,
        TpSpace.sm,
        TpSpace.lg,
        0,
      ),
      child: Row(
        children: <Widget>[
          for (int i = 0; i < _HandoverStep.values.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  color:
                      i <= step.index ? palette.primary : palette.borderStrong,
                  borderRadius: BorderRadius.circular(TpRadius.pill),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SelectedAssetCard extends StatelessWidget {
  const _SelectedAssetCard({
    required this.assetNo,
    required this.asset,
    required this.onClear,
  });

  final String assetNo;
  final VehicleAsset? asset;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TpPalette palette = TpPalette.of(context);
    final String? sub = asset == null
        ? null
        : <String?>[
            asset!.make,
            asset!.model,
            vehicleTypeDisplay(asset!.vehicleType),
          ]
            .where((String? v) => v != null && v.trim().isNotEmpty)
            .map((String? v) => v!.trim())
            .join(' - ');
    return TpCard(
      background: palette.primarySoft,
      borderColor: palette.primary.withValues(alpha: 0.28),
      child: Row(
        children: <Widget>[
          Icon(Icons.directions_car_filled_outlined, color: palette.primary),
          const SizedBox(width: TpSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  l10n.handoverSelectedAsset,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: palette.textMuted,
                      ),
                ),
                TpIdentifierText(
                  assetNo,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                if (sub != null && sub.isNotEmpty)
                  Text(sub, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          IconButton(
            onPressed: onClear,
            icon: const Icon(Icons.close),
            tooltip: l10n.actionClear,
          ),
        ],
      ),
    );
  }
}

class _AssetResults extends StatelessWidget {
  const _AssetResults({
    required this.outcome,
    required this.query,
    required this.selected,
    required this.onPick,
  });

  final AsyncValue<VehicleFleetListOutcome> outcome;
  final String query;
  final String selected;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return outcome.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: TpSpace.lg),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (_, __) => TpCard(
        child: Text(
          l10n.handoverVehicleLoadFailed,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ),
      data: (VehicleFleetListOutcome value) {
        final List<VehicleAsset> all = switch (value) {
          VehicleFleetListLoaded(assets: final List<VehicleAsset> a) => a,
          VehicleFleetListFromCache(assets: final List<VehicleAsset> a) => a,
          _ => const <VehicleAsset>[],
        };
        final String q = query.trim().toLowerCase();
        final List<VehicleAsset> matches = q.isEmpty
            ? all.take(20).toList()
            : all.where((VehicleAsset a) => _matches(a, q)).take(30).toList();
        if (matches.isEmpty) {
          return TpCard(
            child: Text(
              q.isEmpty
                  ? l10n.handoverVehicleStartTyping
                  : l10n.handoverVehicleNoMatch,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (final VehicleAsset a in matches)
              Padding(
                padding: const EdgeInsets.only(bottom: TpSpace.xs),
                child: TpCard(
                  onTap: () => onPick((a.assetNo ?? '').trim().toUpperCase()),
                  padding: const EdgeInsets.all(TpSpace.md),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            TpIdentifierText(
                              a.assetNo ?? '',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            Text(
                              <String?>[
                                a.make,
                                a.model,
                                vehicleTypeDisplay(a.vehicleType),
                              ]
                                  .where(
                                    (String? v) =>
                                        v != null && v.trim().isNotEmpty,
                                  )
                                  .map((String? v) => v!.trim())
                                  .join(' - '),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      if ((a.assetNo ?? '').trim().toUpperCase() ==
                          selected.trim().toUpperCase())
                        Icon(
                          Icons.check_circle,
                          color: TpPalette.of(context).primary,
                        ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  static bool _matches(VehicleAsset a, String q) {
    bool has(String? v) => v != null && v.toLowerCase().contains(q);
    return has(a.assetNo) || has(a.make) || has(a.model) || has(a.vehicleType);
  }
}

class _DamageRow extends StatelessWidget {
  const _DamageRow({
    required this.marker,
    required this.onEdit,
    required this.onRemove,
    required this.onToggleCarried,
  });

  final HandoverDamageMarker marker;
  final VoidCallback onEdit;
  final VoidCallback onRemove;
  final ValueChanged<bool> onToggleCarried;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final HandoverFullCopy copy = HandoverFullCopy.of(context);
    return TpCard(
      onTap: onEdit,
      padding: const EdgeInsets.all(TpSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      '${handoverDamageViewLabel(l10n, marker.view)} - '
                      '${handoverDamageTypeLabel(l10n, marker.type)}',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    if (marker.note != null && marker.note!.trim().isNotEmpty)
                      Text(
                        marker.note!.trim(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: TpSpace.sm),
              TpStatusChip(
                status: handoverDamageLevelTone(marker.level),
                label: handoverDamageLevelLabel(l10n, marker.level),
                isCompact: true,
              ),
              IconButton(
                onPressed: onRemove,
                icon: const Icon(Icons.close),
                tooltip: l10n.actionClear,
              ),
            ],
          ),
          const SizedBox(height: TpSpace.xs),
          HandoverChoice<bool>(
            value: marker.carriedOver,
            options: <(bool, String, IconData?)>[
              (false, copy('newDamage'), Icons.fiber_new_outlined),
              (true, copy('carriedOver'), Icons.history),
            ],
            onChanged: onToggleCarried,
          ),
        ],
      ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final TpPalette palette = TpPalette.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: palette.textMuted),
          ),
        ),
        const SizedBox(width: TpSpace.md),
        Expanded(
          flex: 3,
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}

class _RegisterPickButton extends StatelessWidget {
  const _RegisterPickButton({
    required this.linked,
    required this.enabled,
    required this.onPressed,
  });

  final bool linked;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton.icon(
        onPressed: enabled ? onPressed : null,
        icon:
            Icon(linked ? Icons.verified_user_outlined : Icons.badge_outlined),
        label: Text(l10n.handoverAuthDriverRegister),
      ),
    );
  }
}

class _DriverPickerSheet extends StatefulWidget {
  const _DriverPickerSheet({required this.drivers});
  final List<HandoverDriverOption> drivers;

  @override
  State<_DriverPickerSheet> createState() => _DriverPickerSheetState();
}

class _DriverPickerSheetState extends State<_DriverPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String q = _query.trim().toLowerCase();
    final List<HandoverDriverOption> matches = <HandoverDriverOption>[
      for (final HandoverDriverOption d in widget.drivers)
        if (q.isEmpty ||
            '${d.name} ${d.employeeId ?? ''} ${d.site ?? ''}'
                .toLowerCase()
                .contains(q))
          d,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.handoverAuthDriverRegister)),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(TpSpace.md),
            child: TextField(
              autofocus: true,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                labelText: l10n.handoverDriverHint,
              ),
              onChanged: (String v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: matches.isEmpty
                ? Center(child: Text(l10n.handoverAuthDriverNotListed))
                : ListView.builder(
                    itemCount: matches.length,
                    itemBuilder: (BuildContext context, int i) => ListTile(
                      title: Text(matches[i].label),
                      subtitle: matches[i].site == null
                          ? null
                          : Text(matches[i].site!),
                      onTap: () => Navigator.of(context).pop(matches[i]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
