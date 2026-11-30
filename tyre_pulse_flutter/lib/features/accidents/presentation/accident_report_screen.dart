library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tyre_pulse/app/localization/tp_localizations.dart';
import 'package:tyre_pulse/app/router/back_navigation.dart';
import 'package:tyre_pulse/app/router/routes.dart';
import 'package:tyre_pulse/app/router/tp_back.dart';
import 'package:tyre_pulse/app/theme/tp_colors.dart';
import 'package:tyre_pulse/app/theme/tp_spacing.dart';
import 'package:tyre_pulse/core/design_system/design_system.dart';
import 'package:tyre_pulse/core/workspace/workspace_context.dart';
import 'package:tyre_pulse/core/workspace/workspace_providers.dart';
import 'package:tyre_pulse/features/accidents/accidents_providers.dart';
import 'package:tyre_pulse/features/accidents/data/accident_photo_capture.dart';
import 'package:tyre_pulse/features/accidents/data/accident_report_draft_store.dart';
import 'package:tyre_pulse/features/accidents/data/accident_report_repository.dart';
import 'package:tyre_pulse/features/accidents/domain/accident_damage_map.dart';
import 'package:tyre_pulse/features/accidents/domain/accident_report_intake.dart';
import 'package:tyre_pulse/features/accidents/presentation/accident_copy.dart';
import 'package:tyre_pulse/features/accidents/presentation/accident_report_issue_text.dart';
import 'package:tyre_pulse/features/accidents/presentation/accident_ui.dart';
import 'package:tyre_pulse/features/accidents/presentation/widgets/accident_damage_map_section.dart';
import 'package:tyre_pulse/features/accidents/presentation/widgets/accident_report_intake_widgets.dart';
import 'package:tyre_pulse/features/assets/data/vehicle_fleet_repository.dart';
import 'package:tyre_pulse/features/assets/domain/vehicle_asset.dart';
import 'package:tyre_pulse/features/assets/presentation/vehicle_fleet_providers.dart';
import 'package:uuid/uuid.dart';

class AccidentReportScreen extends ConsumerStatefulWidget {
  const AccidentReportScreen({required this.route, super.key});

  final AccidentReportRoute route;

  @override
  ConsumerState<AccidentReportScreen> createState() =>
      _AccidentReportScreenState();
}

enum _DraftState { ready, dirty, saving, saved, failed, restoring }

class _AccidentReportScreenState extends ConsumerState<AccidentReportScreen> {
  AppLocalizations get _l10n => AppLocalizations.of(context);

  final List<TextEditingController> _ownedControllers =
      <TextEditingController>[];
  late final TextEditingController _asset;
  late final TextEditingController _incidentSite;
  late final TextEditingController _incidentLocation;
  late final TextEditingController _meterAtIncident;
  late final TextEditingController _narrative;
  late final TextEditingController _driverName;
  late final TextEditingController _driverId;
  late final TextEditingController _passengerCount;
  late final TextEditingController _passengerDetails;
  late final TextEditingController _injuryCount;
  late final TextEditingController _injuryDetails;
  late final TextEditingController _emergencyDetails;
  late final TextEditingController _thirdPartyName;
  late final TextEditingController _thirdPartyVehicle;
  late final TextEditingController _thirdPartyPlate;
  late final TextEditingController _thirdPartyContact;
  late final TextEditingController _thirdPartyInsurer;
  late final TextEditingController _thirdPartyInvoiceNumber;
  late final TextEditingController _najmReference;
  late final TextEditingController _witnessDetails;
  late final TextEditingController _immediateAction;
  late final TextEditingController _notes;

  final String _sessionKey = const Uuid().v4();
  final Map<String, String> _evidencePaths = <String, String>{};
  final ScrollController _pageScrollController = ScrollController();

  VehicleAsset? _selectedVehicle;
  AccidentDamageMap _damageMap = const AccidentDamageMap.empty();
  DateTime _incidentAt = DateTime.now();
  String _severity = 'minor';
  String _type = '';
  bool? _passengersInvolved;
  bool? _injuries;
  bool? _emergencyServices;
  bool? _vehicleMovable;
  bool? _recoveryRequired;
  bool? _safeToOperate;
  bool? _thirdPartyInvolved;
  bool? _thirdPartyInvoiceAvailable;
  bool? _najmNotified;

  AccidentIntakePage _currentStep = AccidentIntakePage.identifyAsset;
  String _assetQuery = '';

  /// The fleet search box. Deliberately NOT a draft field: a search term is
  /// not part of the report, so typing it never marks the draft dirty.
  final TextEditingController _assetSearch = TextEditingController();

  _DraftState _draftState = _DraftState.ready;
  DateTime? _draftSavedAt;
  Timer? _saveDebounce;
  String? _restoredScope;
  String? _busyEvidenceKey;
  String? _error;

  /// Set after a failed Save & Continue: required fields then show their own
  /// message under the field (and clear as they are filled). The banner above
  /// is the one summary; there is no validation snackbar on top of it.
  bool _showFieldErrors = false;

  String? _fieldError(AccidentReportIssueCode code) {
    if (!_showFieldErrors) return null;
    for (final AccidentReportIssue issue in _snapshot().allValidationIssues) {
      if (issue.code == code) return accidentReportIssueText(_l10n, issue);
    }
    return null;
  }

  int _draftRevision = 0;
  bool _suppressDraftChanges = false;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _asset = _controller();
    _incidentSite = _controller();
    _incidentLocation = _controller();
    _meterAtIncident = _controller();
    _narrative = _controller();
    _driverName = _controller();
    _driverId = _controller();
    _passengerCount = _controller();
    _passengerDetails = _controller();
    _injuryCount = _controller();
    _injuryDetails = _controller();
    _emergencyDetails = _controller();
    _thirdPartyName = _controller();
    _thirdPartyVehicle = _controller();
    _thirdPartyPlate = _controller();
    _thirdPartyContact = _controller();
    _thirdPartyInsurer = _controller();
    _thirdPartyInvoiceNumber = _controller();
    _najmReference = _controller();
    _witnessDetails = _controller();
    _immediateAction = _controller();
    _notes = _controller();
  }

  TextEditingController _controller() {
    final TextEditingController controller = TextEditingController();
    controller.addListener(_markDraftDirty);
    _ownedControllers.add(controller);
    return controller;
  }

  @override
  void dispose() {
    _saveDebounce?.cancel();
    _pageScrollController.dispose();
    _assetSearch.dispose();
    for (final TextEditingController controller in _ownedControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  List<VehicleAsset> _assetsFrom(VehicleFleetListOutcome outcome) =>
      switch (outcome) {
        VehicleFleetListLoaded(assets: final List<VehicleAsset> assets) =>
          assets,
        VehicleFleetListFromCache(assets: final List<VehicleAsset> assets) =>
          assets,
        _ => const <VehicleAsset>[],
      };

  String? _draftScope(WorkspaceContext? workspace) {
    if (workspace == null) return null;
    final String workspaceId =
        (workspace.companyId ?? workspace.tenantId ?? '').trim();
    if (workspaceId.isEmpty || workspace.userId.trim().isEmpty) return null;
    return AccidentReportDraftStore.scopeKey(
      workspaceId: workspaceId,
      userId: workspace.userId,
      country: workspace.activeCountry,
    );
  }

  void _scheduleDraftRestore(WorkspaceContext? workspace) {
    final String? scope = _draftScope(workspace);
    if (scope == null || scope == _restoredScope) return;
    _restoredScope = scope;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_restoreDraft(scope));
    });
  }

  Future<void> _restoreDraft(String scope) async {
    setState(() => _draftState = _DraftState.restoring);
    try {
      final AccidentReportIntakeDraft? draft =
          await ref.read(accidentReportDraftStoreProvider).load(scope);
      if (!mounted || scope != _restoredScope) return;
      if (draft == null) {
        setState(() => _draftState = _DraftState.ready);
        return;
      }
      _applyDraft(draft);
    } on Object {
      if (!mounted) return;
      setState(() {
        _draftState = _DraftState.failed;
        _error = _l10n.accReportDraftRestoreFailed;
      });
    }
  }

  void _applyDraft(AccidentReportIntakeDraft draft) {
    _suppressDraftChanges = true;
    _selectedVehicle = draft.vehicle;
    _asset.text = draft.manualAssetNo.isNotEmpty
        ? draft.manualAssetNo
        : draft.effectiveAssetNo;
    _incidentAt = draft.incidentAt;
    _incidentSite.text = draft.incidentSite;
    _incidentLocation.text = draft.incidentLocation;
    _meterAtIncident.text = draft.meterAtIncident;
    _type = draft.accidentType;
    _severity = draft.severity;
    _narrative.text = draft.narrative;
    _driverName.text = draft.driverName;
    _driverId.text = draft.driverId;
    _passengersInvolved = draft.passengersInvolved;
    _passengerCount.text = draft.passengerCount;
    _passengerDetails.text = draft.passengerDetails;
    _injuries = draft.injuries;
    _injuryCount.text = draft.injuryCount;
    _injuryDetails.text = draft.injuryDetails;
    _emergencyServices = draft.emergencyServices;
    _emergencyDetails.text = draft.emergencyDetails;
    _vehicleMovable = draft.vehicleMovable;
    _recoveryRequired = draft.recoveryRequired;
    _safeToOperate = draft.safeToOperate;
    _thirdPartyInvolved = draft.thirdPartyInvolved;
    _thirdPartyName.text = draft.thirdPartyName;
    _thirdPartyVehicle.text = draft.thirdPartyVehicle;
    _thirdPartyPlate.text = draft.thirdPartyPlate;
    _thirdPartyContact.text = draft.thirdPartyContact;
    _thirdPartyInsurer.text = draft.thirdPartyInsurer;
    _thirdPartyInvoiceAvailable = draft.thirdPartyInvoiceAvailable;
    _thirdPartyInvoiceNumber.text = draft.thirdPartyInvoiceNumber;
    _najmNotified = draft.najmNotified;
    _najmReference.text = draft.najmReference;
    _witnessDetails.text = draft.witnessDetails;
    _immediateAction.text = draft.immediateAction;
    _notes.text = draft.notes;
    _damageMap = draft.damageMap;
    _evidencePaths
      ..clear()
      ..addAll(draft.evidencePaths);
    _draftSavedAt = draft.savedAt;
    _suppressDraftChanges = false;
    setState(() {
      _draftState = _DraftState.saved;
      _error = null;
    });
  }

  void _markDraftDirty() {
    if (_suppressDraftChanges || !mounted) return;
    _draftRevision++;
    setState(() {
      _draftState = _DraftState.dirty;
      _error = null;
    });
    _saveDebounce?.cancel();
    _saveDebounce = Timer(
      const Duration(milliseconds: 700),
      () => unawaited(_saveDraft()),
    );
  }

  void _change(VoidCallback mutation) {
    setState(mutation);
    _markDraftDirty();
  }

  Future<bool> _saveDraft({bool surfaceError = false}) async {
    _saveDebounce?.cancel();
    final WorkspaceContext? workspace = ref.read(workspaceContextProvider);
    final String? scope = _draftScope(workspace);
    if (scope == null) {
      if (surfaceError && mounted) {
        setState(() => _error = _l10n.accWorkspaceLoading);
      }
      return false;
    }
    final int savingRevision = _draftRevision;
    final DateTime savedAt = DateTime.now();
    if (mounted) setState(() => _draftState = _DraftState.saving);
    try {
      await ref.read(accidentReportDraftStoreProvider).save(
            scope,
            _snapshot(savedAt: savedAt),
          );
      if (!mounted) return true;
      if (_draftRevision == savingRevision) {
        setState(() {
          _draftSavedAt = savedAt;
          _draftState = _DraftState.saved;
        });
      } else {
        setState(() => _draftState = _DraftState.dirty);
        _saveDebounce = Timer(
          const Duration(milliseconds: 300),
          () => unawaited(_saveDraft()),
        );
      }
      return true;
    } on Object {
      if (!mounted) return false;
      setState(() {
        _draftState = _DraftState.failed;
        if (surfaceError) {
          _error = _l10n.accReportDraftSaveFailed;
        }
      });
      return false;
    }
  }

  AccidentReportIntakeDraft _snapshot({DateTime? savedAt}) =>
      AccidentReportIntakeDraft(
        vehicle: _selectedVehicle,
        manualAssetNo: _selectedVehicle == null ? _asset.text : '',
        incidentAt: _incidentAt,
        incidentSite: _incidentSite.text,
        incidentLocation: _incidentLocation.text,
        meterAtIncident: _meterAtIncident.text,
        accidentType: _type,
        severity: _severity,
        narrative: _narrative.text,
        driverName: _driverName.text,
        driverId: _driverId.text,
        passengersInvolved: _passengersInvolved,
        passengerCount: _passengerCount.text,
        passengerDetails: _passengerDetails.text,
        injuries: _injuries,
        injuryCount: _injuryCount.text,
        injuryDetails: _injuryDetails.text,
        emergencyServices: _emergencyServices,
        emergencyDetails: _emergencyDetails.text,
        vehicleMovable: _vehicleMovable,
        recoveryRequired: _recoveryRequired,
        safeToOperate: _safeToOperate,
        thirdPartyInvolved: _thirdPartyInvolved,
        thirdPartyName: _thirdPartyName.text,
        thirdPartyVehicle: _thirdPartyVehicle.text,
        thirdPartyPlate: _thirdPartyPlate.text,
        thirdPartyContact: _thirdPartyContact.text,
        thirdPartyInsurer: _thirdPartyInsurer.text,
        thirdPartyInvoiceAvailable: _thirdPartyInvoiceAvailable,
        thirdPartyInvoiceNumber: _thirdPartyInvoiceNumber.text,
        najmNotified: _najmNotified,
        najmReference: _najmReference.text,
        witnessDetails: _witnessDetails.text,
        immediateAction: _immediateAction.text,
        notes: _notes.text,
        damageMap: _damageMap,
        evidencePaths: Map<String, String>.unmodifiable(_evidencePaths),
        savedAt: savedAt ?? _draftSavedAt,
      );

  Future<void> _pickVehicle(List<VehicleAsset> assets) async {
    final AccidentCopy copy = AccidentCopy.of(context);
    final VehicleAsset? selected = await showModalBottomSheet<VehicleAsset>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext context) => _VehiclePickerSheet(
        assets: assets,
        copy: copy,
      ),
    );
    if (selected == null || !mounted) return;
    _selectVehicle(selected);
  }

  void _selectVehicle(VehicleAsset selected) {
    final VehicleAsset? previous = _selectedVehicle;
    _suppressDraftChanges = true;
    _selectedVehicle = selected;
    _asset.text = selected.assetNo ?? selected.fleetNumber ?? '';
    // The incident site starts from the asset's own site so the reporter does
    // not retype it, and stays freely editable: a reporter's own entry (or a
    // different site picked later) is never overwritten by choosing an asset.
    final String previousSite = previous?.site?.trim() ?? '';
    final String currentSite = _incidentSite.text.trim();
    if (currentSite.isEmpty || currentSite == previousSite) {
      _incidentSite.text = selected.site?.trim() ?? '';
    }
    final String previousDriver = previous?.operatorName?.trim() ?? '';
    if (_driverName.text.trim().isEmpty ||
        _driverName.text.trim() == previousDriver) {
      _driverName.text = selected.operatorName?.trim() ?? '';
    }
    if (previous?.id != selected.id) {
      _damageMap = const AccidentDamageMap.empty();
      _meterAtIncident.clear();
      _evidencePaths.clear();
    }
    _suppressDraftChanges = false;
    _change(() {});
  }

  Future<void> _openScanner(List<VehicleAsset> assets) async {
    final String? code = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (BuildContext context) => const AccidentAssetScanSheet(),
    );
    if (!mounted || code == null || code.trim().isEmpty) return;
    final VehicleAsset? match = matchScannedAsset(assets, code);
    if (match != null) {
      _assetSearch.text = code.trim();
      setState(() => _assetQuery = code.trim());
      _selectVehicle(match);
      return;
    }
    // Not uniquely in the loaded register: show what the search finds for
    // the code and say so, rather than guessing a vehicle.
    _assetSearch.text = code.trim();
    setState(() => _assetQuery = code.trim());
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_l10n.accRptScanNotFound(code.trim()))),
    );
  }

  Future<void> _selectIncidentDate() async {
    final DateTime now = DateTime.now();
    final DateTime? selected = await showDatePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
      initialDate: _incidentAt.isAfter(now) ? now : _incidentAt,
    );
    if (selected == null || !mounted) return;
    _change(() {
      _incidentAt = DateTime(
        selected.year,
        selected.month,
        selected.day,
        _incidentAt.hour,
        _incidentAt.minute,
      );
    });
  }

  Future<void> _selectIncidentTime() async {
    final TimeOfDay? selected = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_incidentAt),
    );
    if (selected == null || !mounted) return;
    _change(() {
      _incidentAt = DateTime(
        _incidentAt.year,
        _incidentAt.month,
        _incidentAt.day,
        selected.hour,
        selected.minute,
      );
    });
  }

  Future<void> _capture(
    AccidentEvidenceRequirement requirement,
    AccidentPhotoSource source,
  ) async {
    setState(() {
      _busyEvidenceKey = requirement.key;
      _error = null;
    });
    try {
      final String? path = await ref.read(accidentPhotoCaptureProvider).capture(
            sessionKey: '${_sessionKey}_${requirement.key}',
            source: source,
          );
      if (!mounted || path == null) return;
      _change(() {
        _evidencePaths[requirement.key] = path;
        _syncDamagePhoto(requirement, path);
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        _error = AccidentCopy.of(context)('photoFailed');
      });
    } finally {
      if (mounted) setState(() => _busyEvidenceKey = null);
    }
  }

  void _removeEvidence(AccidentEvidenceRequirement requirement) {
    _change(() {
      _evidencePaths.remove(requirement.key);
      _syncDamagePhoto(requirement, null);
    });
  }

  void _syncDamagePhoto(
    AccidentEvidenceRequirement requirement,
    String? path,
  ) {
    final String? zoneId = requirement.damageZoneId;
    if (zoneId == null) return;
    final AccidentDamageMark? mark = _damageMap.markFor(zoneId);
    if (mark == null) return;
    _damageMap = _damageMap.withMark(
      mark.copyWith(
        photoReferences: path == null ? const <String>[] : <String>[path],
      ),
    );
  }

  Future<List<String>?> _editDamagePhotos(AccidentDamageMark mark) async {
    final AccidentEvidenceRequirement requirement =
        damageEvidenceRequirementFor(mark);
    final AccidentPhotoSource? source =
        await showModalBottomSheet<AccidentPhotoSource>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext context) => SafeArea(
        child: Padding(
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
              Text(
                AppLocalizations.of(context).accReportAddCloseUpPhoto,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: TpSpace.md),
              TpButton.primary(
                label: AppLocalizations.of(context).accReportTakePhoto,
                icon: Icons.camera_alt_outlined,
                onPressed: () =>
                    Navigator.of(context).pop(AccidentPhotoSource.camera),
                isFullWidth: true,
              ),
              const SizedBox(height: TpSpace.sm),
              TpButton.secondary(
                label: AppLocalizations.of(context).accReportChooseGallery,
                icon: Icons.photo_library_outlined,
                onPressed: () =>
                    Navigator.of(context).pop(AccidentPhotoSource.gallery),
                isFullWidth: true,
              ),
            ],
          ),
        ),
      ),
    );
    if (source == null || !mounted) return null;
    await _capture(requirement, source);
    final String? path = _evidencePaths[requirement.key];
    return path == null ? const <String>[] : <String>[path];
  }

  void _goToStep(AccidentIntakePage step) {
    if (_submitting) return;
    setState(() {
      _currentStep = step;
      _error = null;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_pageScrollController.hasClients) {
        unawaited(
          _pageScrollController.animateTo(
            0,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          ),
        );
      }
    });
  }

  List<String> _validationForPage(
    AccidentReportIntakeDraft draft,
    AccidentIntakePage page,
  ) =>
      accidentReportIssueTexts(
        AppLocalizations.of(context),
        draft.validationIssuesFor(page),
      );

  Future<void> _saveAndExit() async {
    if (_submitting) return;
    setState(() => _submitting = true);
    final bool saved = await _saveDraft(surfaceError: true);
    if (!mounted) return;
    setState(() => _submitting = false);
    if (!saved) return;
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      context.go(TpBackFallbacks.forRoute(widget.route));
    }
  }

  Future<void> _saveAndContinue() async {
    final List<String> messages = _validationForPage(_snapshot(), _currentStep);
    if (messages.isNotEmpty) {
      _goToStep(_currentStep);
      setState(() {
        _error = messages.join('\n');
        _showFieldErrors = true;
      });
      return;
    }
    final bool saved = await _saveDraft(surfaceError: true);
    if (!mounted) return;
    if (!saved) return;
    final AccidentIntakePage? next = _currentStep.next;
    if (next != null) _goToStep(next);
  }

  void _backStep() {
    final AccidentIntakePage? previous = _currentStep.previous;
    if (previous != null) _goToStep(previous);
  }

  Future<void> _submit() async {
    final AccidentReportIntakeDraft draft = _snapshot();
    final List<String> missing = accidentReportIssueTexts(
      AppLocalizations.of(context),
      draft.allValidationIssues,
    );
    if (missing.isNotEmpty) {
      _goToStep(
        draft.firstBlockingStep ?? AccidentIntakePage.identifyAsset,
      );
      setState(() {
        _error = missing.join('\n');
        _showFieldErrors = true;
      });
      return;
    }
    final WorkspaceContext? workspace = ref.read(workspaceContextProvider);
    if (workspace == null) {
      setState(() => _error = AccidentCopy.of(context)('workspaceLoading'));
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final List<AccidentEvidenceRequirement> required =
          evidenceRequirementsFor(draft);
      final List<String> photoPaths = <String>[
        for (final AccidentEvidenceRequirement item in required)
          if (_evidencePaths[item.key]?.trim().isNotEmpty == true)
            _evidencePaths[item.key]!.trim(),
        for (final AccidentEvidenceRequirement item
            in accidentOptionalDocuments)
          if (_evidencePaths[item.key]?.trim().isNotEmpty == true)
            _evidencePaths[item.key]!.trim(),
      ];
      final Set<String> dropped =
          await ref.read(accidentReportRepositoryProvider).submit(
                workspace: workspace,
                input: SubmitAccidentReportInput(
                  assetNo: draft.effectiveAssetNo,
                  vehicleId: draft.vehicle?.id,
                  vehicleType: draft.vehicle?.vehicleType,
                  plateNumber: draft.vehicle?.registrationNo,
                  site: draft.incidentSite,
                  location: draft.incidentLocation,
                  incidentAt: draft.incidentAt,
                  description: draft.narrative,
                  severity: draft.severity,
                  accidentType: draft.accidentType,
                  driverName: draft.driverName,
                  injuries: draft.injuries,
                  injuryCount: int.tryParse(draft.injuryCount.trim()),
                  thirdPartyInvolved: draft.thirdPartyInvolved,
                  policeReportNo: null,
                  najmStatus: draft.najmNotified == null
                      ? null
                      : draft.najmNotified!
                          ? 'Najm report'
                          : 'No Najm',
                  photoLocalPaths: photoPaths,
                  damageMap: draft.damageMap,
                  notes: draft.composeSubmissionNotes(),
                ),
              );
      if (!mounted) return;
      final String? scope = _draftScope(workspace);
      if (scope != null) {
        try {
          await ref.read(accidentReportDraftStoreProvider).clear(scope);
        } on Object {
          // The report is already durably queued. A stale local draft is safer
          // than claiming the queue failed or issuing the same report twice.
        }
      }
      if (!mounted) return;
      ref.invalidate(accidentRepositoryProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            dropped.isEmpty
                ? _l10n.accReportQueued
                : _l10n.accReportQueuedWithNotes,
          ),
        ),
      );
      context.go(const AccidentDashboardRoute().location);
    } on Object {
      if (mounted) {
        setState(() => _error = AccidentCopy.of(context)('saveFailed'));
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final String fallback = TpBackFallbacks.forRoute(widget.route);
    final AccidentCopy copy = AccidentCopy.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final WorkspaceContext? workspace = ref.watch(workspaceContextProvider);
    _scheduleDraftRestore(workspace);
    final AsyncValue<VehicleFleetListOutcome> fleet =
        ref.watch(vehicleFleetListProvider);
    final List<VehicleAsset> assets = fleet.value == null
        ? const <VehicleAsset>[]
        : _assetsFrom(fleet.value!);
    final AccidentReportIntakeDraft snapshot = _snapshot();
    final List<AccidentEvidenceRequirement> evidenceRequirements =
        evidenceRequirementsFor(snapshot);

    return TpScaffold(
      backFallback: fallback,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: TpPalette.of(context).surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleSpacing: 0,
        toolbarHeight: 64,
        leading: IconButton(
          key: const ValueKey<String>('accident.report.back'),
          tooltip: l10n.actionBack,
          icon: Icon(
            Icons.arrow_back_rounded,
            color: TpPalette.of(context).primary,
          ),
          onPressed: () => backTo(TpBack.of(context), fallback: fallback),
        ),
        title: const TpBrandLockup(),
        actions: <Widget>[
          // 172 dp (was 136) so "Draft saved on device · 5:52 PM" wraps to two
          // whole lines instead of ending in "5:52 ...".
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 172),
            child: Center(child: _draftStatus()),
          ),
          if (_currentStep.index > 0)
            PopupMenuButton<String>(
              key: const ValueKey<String>('accident.report.moreActions'),
              tooltip: MaterialLocalizations.of(context).moreButtonTooltip,
              enabled: !_submitting && _busyEvidenceKey == null,
              onSelected: (String action) {
                if (action == 'saveAndExit') unawaited(_saveAndExit());
              },
              itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                PopupMenuItem<String>(
                  key: const ValueKey<String>(
                    'accident.report.saveAndExit.menu',
                  ),
                  value: 'saveAndExit',
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.save_outlined),
                    title: Text(l10n.accReportSaveAndExit),
                  ),
                ),
              ],
            )
          else
            const SizedBox(width: TpSpace.sm),
        ],
      ),
      bottomNavigationBar: _bottomBar(),
      body: AbsorbPointer(
        absorbing: _submitting,
        child: ListView(
          controller: _pageScrollController,
          padding: const EdgeInsets.fromLTRB(
            TpSpace.lg,
            TpSpace.md,
            TpSpace.lg,
            TpSpace.xxxl,
          ),
          children: <Widget>[
            Semantics(
              header: true,
              child: Text(
                l10n.accRptTitle,
                key: AccidentReportIntakeKeys.reportTitle,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ),
            const SizedBox(height: TpSpace.xs),
            AccidentReportProgress(
              current: _currentStep,
              onSelect: _goToStep,
            ),
            if (_error != null) ...<Widget>[
              const SizedBox(height: TpSpace.md),
              _ValidationBanner(message: _error!),
            ],
            const SizedBox(height: TpSpace.lg),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: KeyedSubtree(
                key: ValueKey<String>(
                  'accident.report.body.${_currentStep.name}',
                ),
                child: _activeStep(
                  fleet: fleet,
                  assets: assets,
                  copy: copy,
                  snapshot: snapshot,
                  evidenceRequirements: evidenceRequirements,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _activeStep({
    required AsyncValue<VehicleFleetListOutcome> fleet,
    required List<VehicleAsset> assets,
    required AccidentCopy copy,
    required AccidentReportIntakeDraft snapshot,
    required List<AccidentEvidenceRequirement> evidenceRequirements,
  }) =>
      switch (_currentStep) {
        // Mock M1: the progress eyebrow already names the step, so Step 1
        // goes straight into the scan / search / asset cards.
        AccidentIntakePage.identifyAsset => _identifyStep(fleet, assets, copy),
        AccidentIntakePage.incident => AccidentSection(
            title: accidentReportStepLabel(context, _currentStep),
            subtitle: _l10n.accReportStepIncidentSubtitle,
            icon: Icons.event_note_outlined,
            child: _incidentStep(),
          ),
        AccidentIntakePage.peopleAuthority => AccidentSection(
            title: accidentReportStepLabel(context, _currentStep),
            subtitle: _l10n.accReportStepPeopleSubtitle,
            icon: Icons.people_outline,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _peopleStep(),
                const SizedBox(height: TpSpace.lg),
                const Divider(),
                const SizedBox(height: TpSpace.lg),
                _authorityStep(),
              ],
            ),
          ),
        AccidentIntakePage.damage => AccidentIntakeCanvas(
            title: accidentReportStepLabel(context, _currentStep),
            subtitle: <String?>[
              _selectedVehicle?.displayIdentity,
              _selectedVehicle?.vehicleType,
            ].whereType<String>().join(' · '),
            icon: Icons.car_crash_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (_selectedVehicle != null) ...<Widget>[
                  AccidentAssetMatchRow(
                    asset: _selectedVehicle!,
                    unavailableLabel: copy('unrecordedAsset'),
                    onTap: () => _goToStep(AccidentIntakePage.identifyAsset),
                  ),
                  const SizedBox(height: TpSpace.md),
                ],
                AccidentDamageMapSection(
                  map: _damageMap,
                  vehicle: _selectedVehicle,
                  photoEditor: _editDamagePhotos,
                  onChanged: (AccidentDamageMap next) =>
                      _change(() => _damageMap = next),
                ),
              ],
            ),
          ),
        AccidentIntakePage.evidence => AccidentSection(
            title: accidentReportStepLabel(context, _currentStep),
            subtitle: _l10n.accReportStepEvidenceSubtitle,
            icon: Icons.fact_check_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                AccidentEvidenceChecklist(
                  requirements: evidenceRequirements,
                  paths: _evidencePaths,
                  busyKey: _busyEvidenceKey,
                  onCamera: (AccidentEvidenceRequirement item) =>
                      _capture(item, AccidentPhotoSource.camera),
                  onGallery: (AccidentEvidenceRequirement item) =>
                      _capture(item, AccidentPhotoSource.gallery),
                  onRemove: _removeEvidence,
                ),
              ],
            ),
          ),
        AccidentIntakePage.documents => AccidentSection(
            title: accidentReportStepLabel(context, _currentStep),
            subtitle: _l10n.accReportStepDocumentsSubtitle,
            icon: Icons.folder_copy_outlined,
            child: AccidentOptionalDocumentList(
              paths: _evidencePaths,
              busyKey: _busyEvidenceKey,
              onAdd: (AccidentEvidenceRequirement item) =>
                  _capture(item, AccidentPhotoSource.gallery),
              onRemove: _removeEvidence,
            ),
          ),
        AccidentIntakePage.review => AccidentSection(
            title: accidentReportStepLabel(context, _currentStep),
            subtitle: _l10n.accReportStepReviewSubtitle,
            icon: Icons.assignment_turned_in_outlined,
            child: _reviewStep(snapshot, evidenceRequirements),
          ),
      };

  Widget _identifyStep(
    AsyncValue<VehicleFleetListOutcome> fleet,
    List<VehicleAsset> assets,
    AccidentCopy copy,
  ) {
    final VehicleFleetListOutcome? outcome = fleet.value;
    final bool fleetReady = outcome is VehicleFleetListLoaded ||
        outcome is VehicleFleetListFromCache;
    final AccidentAssetMatchPage matches = matchAssetsForReport(
      assets,
      _assetQuery,
      matches: vehicleMatchesSearch,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            TpButton.secondary(
              key: AccidentReportIntakeKeys.scanAsset,
              label: _l10n.accRptScanAsset,
              icon: Icons.qr_code_2_rounded,
              onPressed: () => _openScanner(assets),
              isFullWidth: true,
            ),
            const SizedBox(height: TpSpace.sm),
            TpNumberField(
              key: const ValueKey<String>('accident.report.assetSearch'),
              search: TpSearchPad.mixed,
              controller: _assetSearch,
              decoration: InputDecoration(
                hintText: copy('assetSearch'),
                hintMaxLines: 1,
                filled: true,
                fillColor: TpPalette.of(context).surface,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: TpSpace.lg,
                  vertical: TpSpace.md,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(TpRadius.md),
                  borderSide: BorderSide(
                    color: TpPalette.of(context).controlBorder,
                    width: TpBorderWidth.hairline,
                  ),
                ),
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _assetQuery.isEmpty
                    ? null
                    : IconButton(
                        key: AccidentReportIntakeKeys.clearAssetSearch,
                        tooltip: MaterialLocalizations.of(context)
                            .clearButtonTooltip,
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _assetSearch.clear();
                          setState(() => _assetQuery = '');
                        },
                      ),
              ),
              onChanged: (String value) => setState(() => _assetQuery = value),
            ),
            const SizedBox(height: TpSpace.sm),
            if (fleetReady)
              Text(
                _l10n.accReportMatchingAssets(matches.total),
                key: AccidentReportIntakeKeys.matchCount,
                style: Theme.of(context).textTheme.labelLarge,
              ),
            if (fleetReady && matches.total == 0)
              Text(_l10n.accReportNoMatchingAsset),
            for (final VehicleAsset asset in matches.shown) ...<Widget>[
              const SizedBox(height: TpSpace.sm),
              AccidentAssetMatchRow(
                asset: asset,
                selected: asset.id == _selectedVehicle?.id,
                unavailableLabel: copy('unrecordedAsset'),
                onTap: () {
                  FocusManager.instance.primaryFocus?.unfocus();
                  _selectVehicle(asset);
                },
              ),
            ],
            if (matches.isTruncated) ...<Widget>[
              const SizedBox(height: TpSpace.sm),
              Text(
                _l10n.accReportMatchOverflow(
                  matches.limit,
                  matches.total,
                  matches.hiddenCount,
                ),
                key: AccidentReportIntakeKeys.matchOverflow,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            // Once an asset is loaded the fleet-master card below carries the
            // single "Change asset" action (mock M1); a second change button
            // here would offer the same thing twice.
            if (_selectedVehicle == null) ...<Widget>[
              const SizedBox(height: TpSpace.sm),
              TpButton.secondary(
                key: AccidentReportIntakeKeys.browseFleet,
                label: copy('selectAsset'),
                icon: Icons.search,
                onPressed: assets.isEmpty ? null : () => _pickVehicle(assets),
                isFullWidth: true,
              ),
            ],
          ],
        ),
        if (outcome is VehicleFleetListFromCache) ...<Widget>[
          const SizedBox(height: TpSpace.sm),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TpStatusChip(
              status: TpStatus.info,
              label: _l10n.accReportSavedFleetData,
              icon: Icons.offline_bolt_outlined,
              isCompact: true,
            ),
          ),
        ],
        if (fleet.isLoading) ...<Widget>[
          const SizedBox(height: TpSpace.md),
          const LinearProgressIndicator(),
        ],
        if (fleet.hasError || outcome is VehicleFleetListFailed) ...<Widget>[
          const SizedBox(height: TpSpace.md),
          Text(
            copy('fleetUnavailable'),
            style: TextStyle(color: TpPalette.of(context).critical.base),
          ),
        ],
        const SizedBox(height: TpSpace.md),
        if (_selectedVehicle != null)
          AccidentFleetMasterCard(
            asset: _selectedVehicle!,
            onChange: () => _pickVehicle(assets),
            changeLabel: _l10n.accReportChangeAsset,
            unavailableLabel: copy('notRecorded'),
          )
        else
          TpInput(
            label: _l10n.accReportManualAsset,
            controller: _asset,
            errorText: _fieldError(AccidentReportIssueCode.assetMissing),
            isRequired: true,
            hint: _l10n.accReportManualAssetHint,
            searchPad: TpSearchPad.mixed,
            prefixIcon: Icons.pin_outlined,
            textCapitalization: TextCapitalization.characters,
          ),
        const SizedBox(height: TpSpace.md),
        AccidentIncidentSiteSelector(
          value: _incidentSite.text,
          knownSites: knownSitesFrom(assets, limit: 200),
          homeSite: _selectedVehicle?.site,
          onSiteChosen: (String site) =>
              _change(() => _incidentSite.text = site),
        ),
      ],
    );
  }

  Widget _incidentStep() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: _PickerField(
                  label: _l10n.accReportIncidentDate,
                  value: MaterialLocalizations.of(context).formatMediumDate(
                    _incidentAt,
                  ),
                  icon: Icons.calendar_today_outlined,
                  onTap: _selectIncidentDate,
                ),
              ),
              const SizedBox(width: TpSpace.sm),
              Expanded(
                child: _PickerField(
                  label: _l10n.accReportIncidentTime,
                  value: MaterialLocalizations.of(context).formatTimeOfDay(
                    TimeOfDay.fromDateTime(_incidentAt),
                  ),
                  icon: Icons.schedule_outlined,
                  onTap: _selectIncidentTime,
                ),
              ),
            ],
          ),
          const SizedBox(height: TpSpace.md),
          TpInput(
            label: _l10n.accReportMeterAtIncident,
            controller: _meterAtIncident,
            useNumberPad: true,
            hint: _selectedVehicle?.currentKm == null
                ? _l10n.accReportMeterHint
                : _l10n.accReportMeterFleetMaster(
                    formatVehicleOdometer(_selectedVehicle!.currentKm!),
                  ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            prefixIcon: Icons.speed_outlined,
          ),
          const SizedBox(height: TpSpace.md),
          TpInput(
            label: _l10n.accReportIncidentSite,
            controller: _incidentSite,
            errorText: _fieldError(AccidentReportIssueCode.siteRequired),
            isRequired: true,
            prefixIcon: Icons.business_outlined,
            helperText: _l10n.accReportIncidentSiteHelper,
          ),
          const SizedBox(height: TpSpace.md),
          TpInput(
            label: _l10n.accReportRoadLocation,
            controller: _incidentLocation,
            prefixIcon: Icons.location_on_outlined,
            hint: _l10n.accReportRoadLocationHint,
          ),
          const SizedBox(height: TpSpace.md),
          _DropdownField(
            label: _l10n.accReportEventType,
            value: _type,
            hint: _l10n.accReportSelectEventType,
            items: accidentTypeOptions(_l10n),
            onChanged: (String value) => _change(() => _type = value),
          ),
          const SizedBox(height: TpSpace.md),
          _DropdownField(
            label: _l10n.accReportInitialSeverity,
            value: _severity,
            items: <String, String>{
              'minor': _l10n.accSeverityMinor,
              'moderate': _l10n.accSeverityModerate,
              'severe': _l10n.accSeverityMajorSevere,
              'fatal': _l10n.accSeverityFatal,
            },
            onChanged: (String value) => _change(() => _severity = value),
          ),
          const SizedBox(height: TpSpace.md),
          TpInput(
            label: _l10n.accReportWhatHappened,
            controller: _narrative,
            errorText: _fieldError(AccidentReportIssueCode.narrativeRequired),
            isRequired: true,
            maxLines: 5,
            textCapitalization: TextCapitalization.sentences,
            hint: _l10n.accReportWhatHappenedHint,
          ),
        ],
      );

  Widget _peopleStep() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          TpInput(
            label: _l10n.accReportDriverName,
            controller: _driverName,
            errorText: _fieldError(AccidentReportIssueCode.driverNameRequired),
            isRequired: true,
            prefixIcon: Icons.badge_outlined,
          ),
          const SizedBox(height: TpSpace.md),
          TpInput(
            label: _l10n.accReportDriverId,
            controller: _driverId,
            prefixIcon: Icons.credit_card_outlined,
          ),
          const SizedBox(height: TpSpace.lg),
          AccidentYesNoField(
            label: _l10n.accReportPassengersInvolved,
            value: _passengersInvolved,
            onChanged: (bool value) =>
                _change(() => _passengersInvolved = value),
          ),
          if (_passengersInvolved == true) ...<Widget>[
            const SizedBox(height: TpSpace.md),
            TpInput(
              label: _l10n.accReportPassengerCount,
              controller: _passengerCount,
              useNumberPad: true,
              errorText: _fieldError(AccidentReportIssueCode.passengerCount),
              isRequired: true,
              keyboardType: TextInputType.number,
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.digitsOnly,
              ],
            ),
            const SizedBox(height: TpSpace.md),
            TpInput(
              label: _l10n.accReportPassengerDetails,
              controller: _passengerDetails,
              maxLines: 3,
            ),
          ],
          const SizedBox(height: TpSpace.lg),
          AccidentYesNoField(
            label: _l10n.accReportInjuries,
            value: _injuries,
            onChanged: (bool value) => _change(() => _injuries = value),
          ),
          if (_injuries == true) ...<Widget>[
            const SizedBox(height: TpSpace.md),
            TpInput(
              label: _l10n.accReportInjuryCount,
              controller: _injuryCount,
              useNumberPad: true,
              errorText: _fieldError(AccidentReportIssueCode.injuryDetails),
              isRequired: true,
              keyboardType: TextInputType.number,
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.digitsOnly,
              ],
            ),
            const SizedBox(height: TpSpace.md),
            TpInput(
              label: _l10n.accReportInjuryDetails,
              controller: _injuryDetails,
              errorText: _fieldError(AccidentReportIssueCode.injuryDetails),
              isRequired: true,
              maxLines: 3,
            ),
          ],
          const SizedBox(height: TpSpace.lg),
          AccidentYesNoField(
            label: _l10n.accReportEmergencyServices,
            value: _emergencyServices,
            onChanged: (bool value) =>
                _change(() => _emergencyServices = value),
          ),
          if (_emergencyServices == true) ...<Widget>[
            const SizedBox(height: TpSpace.md),
            TpInput(
              label: _l10n.accReportEmergencyDetails,
              controller: _emergencyDetails,
              errorText: _fieldError(AccidentReportIssueCode.emergencyDetails),
              isRequired: true,
              maxLines: 3,
            ),
          ],
          const SizedBox(height: TpSpace.lg),
          AccidentYesNoField(
            label: _l10n.accReportVehicleMovable,
            value: _vehicleMovable,
            onChanged: (bool value) => _change(() => _vehicleMovable = value),
          ),
          const SizedBox(height: TpSpace.md),
          AccidentYesNoField(
            label: _l10n.accReportRecoveryRequired,
            value: _recoveryRequired,
            onChanged: (bool value) => _change(() => _recoveryRequired = value),
          ),
          const SizedBox(height: TpSpace.md),
          AccidentYesNoField(
            label: _l10n.accReportSafeToOperate,
            value: _safeToOperate,
            onChanged: (bool value) => _change(() => _safeToOperate = value),
          ),
        ],
      );

  Widget _authorityStep() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AccidentYesNoField(
            label: _l10n.accReportThirdPartyInvolved,
            value: _thirdPartyInvolved,
            onChanged: (bool value) =>
                _change(() => _thirdPartyInvolved = value),
          ),
          if (_thirdPartyInvolved == true) ...<Widget>[
            const SizedBox(height: TpSpace.md),
            TpInput(
              label: _l10n.accReportThirdPartyName,
              controller: _thirdPartyName,
              errorText: _fieldError(AccidentReportIssueCode.thirdPartyDetails),
              isRequired: true,
            ),
            const SizedBox(height: TpSpace.md),
            TpInput(
              label: _l10n.accReportThirdPartyVehicle,
              controller: _thirdPartyVehicle,
            ),
            const SizedBox(height: TpSpace.md),
            TpInput(
              label: _l10n.accReportThirdPartyPlate,
              controller: _thirdPartyPlate,
            ),
            const SizedBox(height: TpSpace.md),
            TpInput(
              label: _l10n.accReportThirdPartyContact,
              controller: _thirdPartyContact,
              errorText: _fieldError(AccidentReportIssueCode.thirdPartyDetails),
              isRequired: true,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: TpSpace.md),
            TpInput(
              label: _l10n.accReportThirdPartyInsurer,
              controller: _thirdPartyInsurer,
            ),
            const SizedBox(height: TpSpace.lg),
            AccidentYesNoField(
              label: _l10n.accReportThirdPartyInvoice,
              value: _thirdPartyInvoiceAvailable,
              helper: _l10n.accReportThirdPartyInvoiceHelper,
              onChanged: (bool value) =>
                  _change(() => _thirdPartyInvoiceAvailable = value),
            ),
            if (_thirdPartyInvoiceAvailable == true) ...<Widget>[
              const SizedBox(height: TpSpace.md),
              TpInput(
                label: _l10n.accReportThirdPartyInvoiceNumber,
                controller: _thirdPartyInvoiceNumber,
                errorText:
                    _fieldError(AccidentReportIssueCode.thirdPartyInvoice),
                isRequired: true,
              ),
            ],
          ],
          const SizedBox(height: TpSpace.lg),
          AccidentYesNoField(
            label: _l10n.accReportNajmOpened,
            value: _najmNotified,
            helper: _l10n.accReportNajmHelper,
            onChanged: (bool value) => _change(() => _najmNotified = value),
          ),
          if (_najmNotified == true) ...<Widget>[
            const SizedBox(height: TpSpace.md),
            TpInput(
              label: _l10n.accReportNajmReference,
              controller: _najmReference,
              errorText: _fieldError(AccidentReportIssueCode.najmReference),
              isRequired: true,
            ),
          ],
        ],
      );

  Widget _reviewStep(
    AccidentReportIntakeDraft snapshot,
    List<AccidentEvidenceRequirement> requirements,
  ) {
    final List<String> missing = accidentReportIssueTexts(
      AppLocalizations.of(context),
      snapshot.allValidationIssues,
    );
    final int photos = snapshot.completedEvidenceCount(requirements);
    final int documents = accidentOptionalDocuments
        .where(
          (AccidentEvidenceRequirement item) =>
              _evidencePaths[item.key]?.trim().isNotEmpty == true,
        )
        .length;
    final MaterialLocalizations material = MaterialLocalizations.of(context);
    final String incidentWhen =
        '${material.formatMediumDate(snapshot.incidentAt)} · '
        '${material.formatTimeOfDay(TimeOfDay.fromDateTime(snapshot.incidentAt))}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        TpInput(
          label: _l10n.accReportWitnessDetails,
          controller: _witnessDetails,
          maxLines: 3,
        ),
        const SizedBox(height: TpSpace.md),
        TpInput(
          label: _l10n.accReportImmediateAction,
          controller: _immediateAction,
          maxLines: 3,
        ),
        const SizedBox(height: TpSpace.md),
        TpInput(
          label: _l10n.accReportAdditionalNotes,
          controller: _notes,
          maxLines: 3,
        ),
        const SizedBox(height: TpSpace.lg),
        TpCard(
          borderColor: missing.isEmpty
              ? TpPalette.of(context).ok.base
              : TpPalette.of(context).warning.base,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(
                    missing.isEmpty
                        ? Icons.check_circle_outline
                        : Icons.rule_folder_outlined,
                  ),
                  const SizedBox(width: TpSpace.sm),
                  Expanded(
                    child: Text(
                      missing.isEmpty
                          ? _l10n.accReportReadyToSubmit
                          : _l10n.accReportMissingBeforeSubmit,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  TpStatusChip(
                    status: missing.isEmpty ? TpStatus.ok : TpStatus.warning,
                    label: missing.isEmpty
                        ? _l10n.accReportComplete
                        : '${missing.length}',
                    isCompact: true,
                  ),
                ],
              ),
              if (missing.isNotEmpty) ...<Widget>[
                const SizedBox(height: TpSpace.sm),
                for (final String message in missing)
                  Padding(
                    padding: const EdgeInsets.only(bottom: TpSpace.xs),
                    child: Text('• $message'),
                  ),
              ],
            ],
          ),
        ),
        const SizedBox(height: TpSpace.md),
        TpCard(
          child: Column(
            children: <Widget>[
              AccidentReviewRow(
                label: _l10n.accReportReviewAsset,
                value: snapshot.effectiveAssetNo.isEmpty
                    ? _l10n.accNotRecorded
                    : snapshot.effectiveAssetNo,
                icon: Icons.local_shipping_outlined,
              ),
              AccidentReviewRow(
                label: _l10n.accReportReviewIncident,
                value: '${_eventTypeLabel(_l10n, snapshot.accidentType)} · '
                    '${_severityLabel(_l10n, snapshot.severity)}',
                icon: Icons.warning_amber_rounded,
              ),
              AccidentReviewRow(
                label: _l10n.accReportReviewDateTime,
                value: incidentWhen,
                icon: Icons.event_outlined,
              ),
              AccidentReviewRow(
                label: _l10n.accReportReviewSiteLocation,
                value: <String>[
                  snapshot.incidentSite.trim(),
                  snapshot.incidentLocation.trim(),
                ].where((String value) => value.isNotEmpty).join(' · '),
                icon: Icons.location_on_outlined,
              ),
              AccidentReviewRow(
                label: _l10n.accReportReviewWhatHappened,
                value: snapshot.narrative.trim().isEmpty
                    ? _l10n.accNotRecorded
                    : snapshot.narrative.trim(),
                icon: Icons.notes_outlined,
              ),
              AccidentReviewRow(
                label: _l10n.accReportReviewPeople,
                value: _l10n.accReportReviewPeopleValue(
                  snapshot.driverName.trim().isEmpty
                      ? _l10n.accNotRecorded
                      : snapshot.driverName.trim(),
                  _yesNo(_l10n, snapshot.injuries),
                ),
                icon: Icons.people_outline,
              ),
              AccidentReviewRow(
                label: _l10n.accReportReviewDamageMarks,
                value: '${snapshot.damageMap.count}',
                icon: Icons.car_crash_outlined,
              ),
              AccidentReviewRow(
                label: _l10n.accReportReviewFocusedPhotos,
                value: _l10n.accReportReviewPhotosValue(
                  photos,
                  requirements.length,
                ),
                icon: Icons.photo_library_outlined,
              ),
              AccidentReviewRow(
                label: _l10n.accReportReviewOptionalDocuments,
                value: _l10n.accReportReviewAttachedValue(documents),
                icon: Icons.description_outlined,
              ),
            ],
          ),
        ),
        const SizedBox(height: TpSpace.md),
        TpCard(
          isDashed: true,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Icon(Icons.schedule_send_outlined),
              const SizedBox(width: TpSpace.sm),
              Expanded(
                child: Text(_l10n.accReportWorkflowResolvesOnSync),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _draftStatus() {
    final String statusLabel = switch (_draftState) {
      _DraftState.ready => _l10n.accReportDraftAutoSaves,
      _DraftState.dirty => _l10n.accReportDraftUnsaved,
      _DraftState.saving => _l10n.accReportDraftSaving,
      _DraftState.saved => _draftSavedAt == null
          ? _l10n.accReportDraftSaved
          : _l10n.accReportDraftSavedAt(
              MaterialLocalizations.of(context).formatTimeOfDay(
                TimeOfDay.fromDateTime(_draftSavedAt!),
              ),
            ),
      _DraftState.failed => _l10n.accReportDraftSaveFailedShort,
      _DraftState.restoring => _l10n.accReportDraftRestoring,
    };
    return AccidentDraftStatus(
      key: const ValueKey<String>('accident.report.draftStatus'),
      label: statusLabel,
      saving: _draftState == _DraftState.saving ||
          _draftState == _DraftState.restoring,
      failed: _draftState == _DraftState.failed,
      maxLines: 2,
    );
  }

  /// One action row, as in the mock. Step 1 has no Back, so Save and exit
  /// takes that slot as the secondary action; from step 2 it lives in the
  /// app-bar overflow menu and Back takes the slot.
  /// Whether [label] prints in full on a shared button [width] wide. The
  /// button never wraps or shrinks its text, so this measures it the way the
  /// button lays it out: label, icon, gap and horizontal padding.
  bool _footerLabelFits(BuildContext context, String label, double width) {
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: label,
        style: Theme.of(context).textTheme.labelLarge ??
            const TextStyle(fontWeight: FontWeight.w700),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final double needed =
        painter.width + TpSizing.iconMd + TpSpace.sm + 2 * TpSpace.lg + 4;
    painter.dispose();
    return needed <= width;
  }

  Widget _bottomBar() {
    final bool firstStep = _currentStep.index == 0;
    final String secondaryLabel =
        firstStep ? _l10n.accReportSaveAndExit : _l10n.accReportBack;
    final String primaryLabel = _currentStep == AccidentIntakePage.review
        ? _l10n.accReportSubmit
        : _currentStep == AccidentIntakePage.identifyAsset
            ? _l10n.accReportContinueToIncident
            : _currentStep == AccidentIntakePage.damage
                ? _l10n.accReportContinueToEvidence
                : _l10n.accReportSaveAndContinue;
    final Widget secondary = firstStep
        ? TpButton.secondary(
            key: const ValueKey<String>('accident.report.saveAndExit'),
            label: secondaryLabel,
            icon: Icons.save_outlined,
            onPressed:
                _submitting || _busyEvidenceKey != null ? null : _saveAndExit,
            isFullWidth: true,
          )
        : TpButton.secondary(
            label: secondaryLabel,
            icon: Icons.arrow_back_rounded,
            onPressed: _submitting ? null : _backStep,
            isFullWidth: true,
          );
    final Widget primary = TpButton.primary(
      key: const ValueKey<String>('accident.report.continue'),
      label: primaryLabel,
      icon: _currentStep == AccidentIntakePage.review
          ? Icons.check_circle_outline
          : Icons.arrow_forward_rounded,
      isBusy: _submitting,
      onPressed: _submitting
          ? null
          : _currentStep == AccidentIntakePage.review
              ? _submit
              : _saveAndContinue,
      isFullWidth: true,
    );
    // One row, as in the mock, whenever both labels print in full. The
    // shared button never wraps, so on a phone a third-width "Save and
    // exit" printed as "Save a..."; there the pair stacks (secondary above,
    // primary nearest the thumb).
    final Widget actions = LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final double third = (box.maxWidth - TpSpace.sm) / 3;
        if (_footerLabelFits(context, secondaryLabel, third) &&
            _footerLabelFits(context, primaryLabel, third * 2)) {
          return Row(
            children: <Widget>[
              Expanded(child: secondary),
              const SizedBox(width: TpSpace.sm),
              Expanded(flex: 2, child: primary),
            ],
          );
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            secondary,
            const SizedBox(height: TpSpace.sm),
            primary,
          ],
        );
      },
    );
    // A hairline, not a shadow, separates the bar from the form (spec
    // section 53: shadow is invisible in sun and drew a dark band here).
    return DecoratedBox(
      decoration: BoxDecoration(
        color: TpPalette.of(context).surface,
        border: Border(
          top: BorderSide(
            color: TpPalette.of(context).border,
            width: TpBorderWidth.hairline,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            TpSpace.lg,
            TpSpace.sm,
            TpSpace.lg,
            TpSpace.sm,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: actions,
            ),
          ),
        ),
      ),
    );
  }
}

class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: TpSpace.xs),
          Material(
            color: TpPalette.of(context).surface,
            borderRadius: BorderRadius.circular(TpRadius.md),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(TpRadius.md),
              child: Container(
                constraints: const BoxConstraints(
                  minHeight: TpSizing.controlHeight,
                ),
                padding: const EdgeInsets.symmetric(horizontal: TpSpace.md),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(TpRadius.md),
                  border: Border.all(
                    color: TpPalette.of(context).borderStrong,
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    TpIcon(icon, size: TpSizing.iconMd),
                    const SizedBox(width: TpSpace.sm),
                    Expanded(
                      child: Text(
                        value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Icon(Icons.expand_more),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
}

class _DropdownField extends StatelessWidget {
  const _DropdownField({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.hint,
  });

  final String label;
  final String value;
  final Map<String, String> items;
  final ValueChanged<String> onChanged;
  final String? hint;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: TpSpace.xs),
          DropdownButtonFormField<String>(
            key: ValueKey<String>('$label:$value'),
            initialValue: items.containsKey(value) ? value : null,
            hint: hint == null ? null : Text(hint!),
            decoration: const InputDecoration(),
            isExpanded: true,
            items: <DropdownMenuItem<String>>[
              for (final MapEntry<String, String> item in items.entries)
                DropdownMenuItem<String>(
                  value: item.key,
                  child: Text(item.value),
                ),
            ],
            onChanged: (String? next) {
              if (next != null) onChanged(next);
            },
          ),
        ],
      );
}

class _ValidationBanner extends StatelessWidget {
  const _ValidationBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final TpStatusColors colors = TpPalette.of(context).critical;
    return Semantics(
      liveRegion: true,
      child: TpCard(
        borderColor: colors.base,
        background: colors.soft,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(Icons.error_outline, color: colors.onSoft),
            const SizedBox(width: TpSpace.sm),
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: colors.onSoft),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Owns the search controller for exactly as long as the bottom-sheet route
/// is mounted. The reverse animation may outlive `showModalBottomSheet`'s
/// future, so the caller must not own or eagerly dispose this controller.
class _VehiclePickerSheet extends StatefulWidget {
  const _VehiclePickerSheet({required this.assets, required this.copy});

  final List<VehicleAsset> assets;
  final AccidentCopy copy;

  @override
  State<_VehiclePickerSheet> createState() => _VehiclePickerSheetState();
}

class _VehiclePickerSheetState extends State<_VehiclePickerSheet> {
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String query = _search.text.trim().toLowerCase();
    final List<VehicleAsset> shown = widget.assets
        .where(
          (VehicleAsset asset) =>
              query.isEmpty || vehicleMatchesSearch(asset, query),
        )
        .take(40)
        .toList(growable: false);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: TpSpace.lg,
          right: TpSpace.lg,
          top: TpSpace.lg,
          bottom: MediaQuery.viewInsetsOf(context).bottom + TpSpace.lg,
        ),
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * .76,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      widget.copy('selectAsset'),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    tooltip:
                        MaterialLocalizations.of(context).closeButtonTooltip,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: TpSpace.sm),
              TpSearchField(
                controller: _search,
                hint: widget.copy('assetSearch'),
                pad: TpSearchPad.mixed,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: TpSpace.xs),
              Text(
                AppLocalizations.of(context)
                    .accReportFleetResults(shown.length),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: TpSpace.md),
              Expanded(
                child: shown.isEmpty
                    ? Center(
                        child: Text(
                          AppLocalizations.of(context).accReportNoMatchingAsset,
                        ),
                      )
                    : ListView.separated(
                        itemCount: shown.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: TpSpace.sm),
                        itemBuilder: (BuildContext context, int index) {
                          final VehicleAsset asset = shown[index];
                          return AccidentAssetMatchRow(
                            asset: asset,
                            unavailableLabel: widget.copy('unrecordedAsset'),
                            onTap: () {
                              FocusManager.instance.primaryFocus?.unfocus();
                              Navigator.of(context).pop(asset);
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _yesNo(AppLocalizations l10n, bool? value) => switch (value) {
      true => l10n.accYes,
      false => l10n.accNo,
      null => l10n.accNotAnswered,
    };

String _eventTypeLabel(AppLocalizations l10n, String value) {
  final String token = value.trim();
  if (token.isEmpty) return l10n.accNotRecorded;
  return accidentTypeOptions(l10n)[token] ?? token.replaceAll('_', ' ');
}

String _severityLabel(AppLocalizations l10n, String value) =>
    switch (value.trim()) {
      'minor' => l10n.accSeverityMinor,
      'moderate' => l10n.accSeverityModerate,
      'severe' => l10n.accSeverityMajorSevere,
      'fatal' => l10n.accSeverityFatal,
      final String other => other,
    };
