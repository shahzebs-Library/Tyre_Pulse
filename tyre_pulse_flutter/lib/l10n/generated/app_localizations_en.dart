// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Tyre Pulse';

  @override
  String get actionBack => 'Back';

  @override
  String get actionRetry => 'Try again';

  @override
  String get actionClose => 'Close';

  @override
  String get inspectionTyreEditorSave => 'Save';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionSignIn => 'Sign in';

  @override
  String get actionSignOut => 'Sign out';

  @override
  String get actionOpenStore => 'Open the store';

  @override
  String get actionClear => 'Clear';

  @override
  String get valueUnavailable => 'Unavailable';

  @override
  String get valueNotMeasured => '-';

  @override
  String get stateLoading => 'Loading';

  @override
  String get stateEmptyTitle => 'Nothing here yet';

  @override
  String get stateEmptyMessage =>
      'When there is something to show, it will appear here.';

  @override
  String get stateErrorTitle => 'Something went wrong';

  @override
  String get stateErrorMessage =>
      'The last action did not finish. Nothing was changed.';

  @override
  String get stateOfflineCachedTitle => 'Showing saved data';

  @override
  String get stateOfflineCachedMessage =>
      'You are offline. This is the copy saved on this device, so it may be out of date.';

  @override
  String stateOfflineCachedAt(String timestamp) {
    return 'Saved $timestamp';
  }

  @override
  String get stateBackendUnavailableTitle => 'The server is not responding';

  @override
  String get stateBackendUnavailableMessage =>
      'Your work is safe on this device. It will be sent when the connection comes back.';

  @override
  String get stateNotConfiguredTitle => 'Not set up';

  @override
  String get stateNotConfiguredMessage =>
      'This part of the app has not been set up for your organisation. Your administrator can turn it on.';

  @override
  String get stateScreenNotAvailableTitle => 'This screen is not built yet';

  @override
  String get stateScreenNotAvailableMessage =>
      'The navigation to it works, but the screen itself has not been written. This is a build in progress, not a fault with your account.';

  @override
  String get deniedTitle => 'No access to this screen';

  @override
  String get deniedNotGranted =>
      'You do not have access to this module. Contact your administrator.';

  @override
  String get deniedAdminOnly => 'This screen is for administrators only.';

  @override
  String get deniedSuperAdminOnly =>
      'This screen is for the platform owner only.';

  @override
  String get deniedPermissionsUnavailable =>
      'Your permissions could not be read, so this screen is closed until they can be. Everything else still works.';

  @override
  String get offlineTitle => 'Offline';

  @override
  String get offlineMessage =>
      'You can keep working. Everything is saved on this device.';

  @override
  String syncPendingChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes waiting to sync',
      one: '1 change waiting to sync',
      zero: 'No changes waiting',
    );
    return '$_temp0';
  }

  @override
  String syncInProgress(int completed, int total) {
    return 'Syncing $completed of $total';
  }

  @override
  String get syncAllSynced => 'All changes synced';

  @override
  String syncNeedsAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items need attention',
      one: '1 item needs attention',
      zero: 'Nothing needs attention',
    );
    return '$_temp0';
  }

  @override
  String get syncStatusUnknown => 'Connection status unknown';

  @override
  String get sessionRestoringTitle => 'Opening Tyre Pulse';

  @override
  String get sessionTimedOutTitle => 'This is taking longer than usual';

  @override
  String get sessionTimedOutMessage =>
      'We could not open your saved sign in. You can try again, or sign in from the start.';

  @override
  String get updateRequiredTitle => 'Update required';

  @override
  String get updateRequiredMessage =>
      'This version of Tyre Pulse is too old to keep using. Install the update to carry on.';

  @override
  String get updateRequiredMessageAppStore =>
      'This version of Tyre Pulse is too old to keep using. Update Tyre Pulse from the App Store to carry on.';

  @override
  String get profileUnavailableTitle => 'We could not load your profile';

  @override
  String get profileUnavailableMessage =>
      'Your account details did not load, so the app cannot tell what you are allowed to do. Try again, or sign out and back in.';

  @override
  String get accessBlockedTitle => 'Your account is not active';

  @override
  String get accessBlockedMessage =>
      'Your account is waiting for approval or has been locked. Your administrator can put this right.';

  @override
  String get accessBlockedCheckAgain => 'Check again';

  @override
  String get accessBlockedStillWaiting =>
      'Your account is still not active. Ask your administrator to approve it.';

  @override
  String get routeNotFoundTitle => 'That screen does not exist';

  @override
  String get routeNotFoundMessage =>
      'The link you followed does not point anywhere in this app.';

  @override
  String get tabHome => 'Home';

  @override
  String get tabInspect => 'Inspect';

  @override
  String get tabAccidents => 'Accidents';

  @override
  String get tabMeter => 'Meter';

  @override
  String get tabWashing => 'Washing';

  @override
  String get tabProfile => 'Profile';

  @override
  String get tabHistory => 'History';

  @override
  String get tabChecklists => 'Checklists';

  @override
  String get tabApprovals => 'Approvals';

  @override
  String get searchHint => 'Search';

  @override
  String get dropdownHint => 'Select';

  @override
  String get fieldRequired => 'Required';

  @override
  String get statusOk => 'OK';

  @override
  String get statusWarning => 'Attention';

  @override
  String get statusCritical => 'Critical';

  @override
  String get statusInfo => 'Info';

  @override
  String get statusNeutral => 'Neutral';

  @override
  String get statusUnknown => 'Not measured';

  @override
  String get vehiclesTitle => 'Vehicles';

  @override
  String vehiclesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vehicles in fleet',
      one: '1 vehicle in fleet',
      zero: 'No vehicles in fleet',
    );
    return '$_temp0';
  }

  @override
  String get vehiclesSearchHint => 'Search asset, serial, make, type or site';

  @override
  String get vehiclesTyreAssetsFilter => 'Tyre assets';

  @override
  String get vehiclesAllFilter => 'All';

  @override
  String get vehiclesEmptyTitle => 'No vehicles found';

  @override
  String get vehiclesEmptySearchMessage => 'Try a different search term.';

  @override
  String get vehiclesDetailSubtitle => 'Vehicle 360°';

  @override
  String get vehiclesMultiViewTitle => 'Vehicle views';

  @override
  String get vehiclesMultiViewHint => 'Front · Rear · Top · Left · Right';

  @override
  String get vehiclesMultiViewZoom => 'Tap to zoom';

  @override
  String get vehiclesUnknownAsset => 'Unknown vehicle';

  @override
  String get vehiclesFieldFleetNo => 'Fleet number';

  @override
  String get vehiclesFieldType => 'Type';

  @override
  String get vehiclesFieldMakeModel => 'Make and model';

  @override
  String get vehiclesFieldYear => 'Year';

  @override
  String get vehiclesFieldCurrentKm => 'Current odometer';

  @override
  String get vehiclesFieldOperator => 'Operator';

  @override
  String get vehiclesFieldDepartment => 'Department';

  @override
  String get vehiclesFieldSite => 'Site';

  @override
  String get vehiclesFieldRegion => 'Region';

  @override
  String get vehiclesFieldCountry => 'Country';

  @override
  String get vehiclesFieldTyreSize => 'Tyre size';

  @override
  String get vehiclesFieldRegistration => 'Registration';

  @override
  String get vehiclesFieldSerialNo => 'Equipment serial';

  @override
  String get vehiclesFieldEngineNo => 'Engine number';

  @override
  String get vehiclesFieldCapacity => 'Capacity';

  @override
  String get vehiclesFieldOperationalStatus => 'Operational status';

  @override
  String get vehiclesStartInspection => 'Start inspection';

  @override
  String get vehiclesNotFoundTitle => 'Vehicle not found';

  @override
  String get vehiclesNotFoundMessage =>
      'This vehicle could not be found in the fleet register. It may have been removed or reassigned to another country.';

  @override
  String get vehiclesTruncatedNotice =>
      'Showing part of the fleet. Narrow your search to find a specific vehicle.';

  @override
  String get serialSearchTitle => 'Serial Number Search';

  @override
  String get serialSearchSubtitle => 'Find a tyre by its serial number';

  @override
  String get serialSearchLabel => 'Tyre serial number';

  @override
  String get serialSearchPlaceholder => 'Type or paste a serial number';

  @override
  String get serialSearchHelp =>
      'Scanned labels, links and QR text are unwrapped automatically.';

  @override
  String get serialSearchSearching => 'Searching for tyre...';

  @override
  String get serialSearchFound => 'Tyre found';

  @override
  String get serialSearchBrand => 'Brand';

  @override
  String get serialSearchSize => 'Size';

  @override
  String get serialSearchPosition => 'Position';

  @override
  String get serialSearchAsset => 'Asset';

  @override
  String get serialSearchSite => 'Site';

  @override
  String get serialSearchLastReading => 'Last reading';

  @override
  String get serialSearchInspectThis => 'Inspect this tyre';

  @override
  String get serialSearchNoAssetNote =>
      'This tyre is not fitted to an asset, so an inspection cannot be started from here.';

  @override
  String get serialSearchEmptyTitle => 'No tyre found for that serial';

  @override
  String get serialSearchEmptyMessage =>
      'Check the serial number and try again. It may belong to another site, or it may not be recorded yet.';

  @override
  String get serialSearchIdleTitle => 'Search a tyre serial number';

  @override
  String get serialSearchIdleMessage =>
      'Enter a serial number above to see the tyre\'s brand, size, fitted position and last reading.';

  @override
  String get serialSearchScrappedBadge => 'Scrapped';

  @override
  String get serialSearchScrapReasonLabel => 'Reason';

  @override
  String get serialSearchScrapReasonPlaceholder =>
      'Why is this tyre being scrapped?';

  @override
  String get serialSearchMarkScrap => 'Mark as scrap';

  @override
  String get serialSearchUndoScrap => 'Undo scrap';

  @override
  String get serialSearchScrapModalTitle => 'Scrap this tyre';

  @override
  String get serialSearchConfirmScrap => 'Confirm scrap';

  @override
  String get serialSearchUndoConfirmTitle => 'Undo this scrap?';

  @override
  String get serialSearchUndoConfirmMessage =>
      'This tyre will be marked active again.';

  @override
  String get scannerTitle => 'Scan';

  @override
  String get scannerCameraUnavailableTitle =>
      'Camera scanning is not available in this build';

  @override
  String get scannerCameraUnavailableMessage =>
      'Type or paste the code from the label instead. Everything below works the same as a scan.';

  @override
  String get scannerCameraPermissionDeniedReason =>
      'Camera access was declined. Type or paste the code from the label instead.';

  @override
  String get scannerManualEntryLabel => 'Enter a code';

  @override
  String get scannerCodeFieldLabel => 'Asset or tyre code';

  @override
  String get scannerCodeFieldHint => 'e.g. TM514 or a tyre serial';

  @override
  String get scannerLookUpAction => 'Look up';

  @override
  String get scannerNoMatchTitle => 'No match for that code';

  @override
  String get scannerNoMatchMessage =>
      'Check the code and try again, or open Serial Search to look further.';

  @override
  String get scannerOpenSerialSearchAction => 'Open Serial Search';

  @override
  String get scannerScanAnotherAction => 'Look up another';

  @override
  String get scannerViewAssetAction => 'View asset';

  @override
  String get scannerStartInspectionAction => 'Start inspection';

  @override
  String get scannerViewTyreAction => 'View tyre';

  @override
  String get recordsTitle => 'Tyre Records';

  @override
  String recordsShownCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tyre records shown',
      one: '1 tyre record shown',
      zero: 'No tyre records',
    );
    return '$_temp0';
  }

  @override
  String get recordsSearchHint => 'Search asset, serial or brand';

  @override
  String get recordsEmptyTitle => 'No records found';

  @override
  String get recordsEmptyMessage =>
      'Try a different search or clear your filters.';

  @override
  String get recordsLoadMoreError => 'Could not load more records.';

  @override
  String get recordsEndOfList => 'You have reached the end of the list.';

  @override
  String get recordsFilterTitle => 'Filter records';

  @override
  String get recordsRiskLevel => 'Risk level';

  @override
  String get recordsSite => 'Site';

  @override
  String get recordsApplyFilters => 'Apply filters';

  @override
  String get recordsClearFilters => 'Clear filters';

  @override
  String recordsActiveFilters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active filters',
      one: '1 active filter',
      zero: 'No active filters',
    );
    return '$_temp0';
  }

  @override
  String get recordsSerialNo => 'Serial number';

  @override
  String get recordsIssueDate => 'Issue date';

  @override
  String get recordsCategory => 'Category';

  @override
  String get recordsCostPerTyre => 'Cost per tyre';

  @override
  String get recordsKmFitment => 'Km at fitment';

  @override
  String get recordsKmRemoval => 'Km at removal';

  @override
  String get recordsTyreLife => 'Tyre life (km)';

  @override
  String get recordsCountry => 'Country';

  @override
  String get recordsDescription => 'Description';

  @override
  String get recordsRemarks => 'Remarks';

  @override
  String get recordsDetailFallbackTitle => 'Tyre record';

  @override
  String get tyreDiagramFrontLabel => 'FRONT';

  @override
  String get tyreDiagramTapHint => 'Tap a tyre to record its condition';

  @override
  String tyreDiagramTyreCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tyres',
      one: '1 tyre',
      zero: 'No tyres',
    );
    return '$_temp0';
  }

  @override
  String tyreDiagramPendingLeadIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tyres still need details',
      one: '1 tyre still needs details',
    );
    return '$_temp0';
  }

  @override
  String get tyreDiagramTyrelessMessage =>
      'Stationary equipment, no tyres to inspect.';

  @override
  String get tyreDiagramEmptyMessage => 'No tyre positions to display.';

  @override
  String tyreDiagramPressureDetail(String value) {
    return 'pressure $value psi';
  }

  @override
  String get tyreConditionGood => 'Good';

  @override
  String get tyreConditionWorn => 'Worn';

  @override
  String get tyreConditionDamaged => 'Damaged';

  @override
  String get tyreConditionPuncture => 'Puncture';

  @override
  String get tyreConditionFlat => 'Flat';

  @override
  String get tyreConditionMissing => 'Missing';

  @override
  String get tyreConditionNotChecked => 'Not checked';

  @override
  String get inspectionNavTitle => 'New inspection';

  @override
  String get inspectionStep1Label => '1';

  @override
  String get inspectionStep2Label => '2';

  @override
  String get inspectionStep3Label => '3';

  @override
  String get inspectionResumeTitle => 'Continue unfinished work';

  @override
  String inspectionResumeProgress(int filled, int total) {
    return '$filled of $total checked';
  }

  @override
  String get inspectionWorkflowNotStarted => 'Not started';

  @override
  String get inspectionWorkflowInProgress => 'In progress';

  @override
  String get inspectionWorkflowReadyForReview => 'Ready for review';

  @override
  String inspectionWorkflowResumeSummary(String status, String progress) {
    return '$status • $progress';
  }

  @override
  String get inspectionWorkflowTapTyre =>
      'Tap a tyre to add inspection details.';

  @override
  String get inspectionWorkflowContinueChecking =>
      'Continue checking tyre positions until each has enough detail.';

  @override
  String get inspectionWorkflowAllChecked =>
      'All tyre positions are checked. Review and sign is ready.';

  @override
  String get inspectionChangeVehicleButton => 'Change';

  @override
  String get inspectionSiteLabel => 'Site';

  @override
  String get inspectionTypeSiteName => 'Type the site name';

  @override
  String get inspectionOdometerLabel => 'Odometer (km)';

  @override
  String get inspectionOdometerHint => 'Optional';

  @override
  String get inspectionHourMeterLabel => 'Hour meter';

  @override
  String get inspectionHourMeterHint => 'Optional';

  @override
  String get inspectionNextButton => 'Next: tyre positions';

  @override
  String get inspectionVehicleSearchPlaceholder =>
      'Search by asset number or type';

  @override
  String get inspectionSearchToBeginHint => 'Start typing to search the fleet.';

  @override
  String get inspectionVehicleNoMatch => 'No vehicle matches that search.';

  @override
  String get inspectionEnterAssetManually => 'Enter an asset number manually';

  @override
  String get inspectionManualAssetLabel => 'Asset number';

  @override
  String get inspectionManualUseButton => 'Use this asset';

  @override
  String get inspectionTyrePositionsTitle => 'Tyre positions';

  @override
  String get inspectionDraftLabel => 'Draft';

  @override
  String inspectionTyreConfiguration(int count) {
    return '$count-Tyre Configuration';
  }

  @override
  String inspectionStepOfTotal(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get inspectionRearLabel => 'REAR';

  @override
  String get inspectionSelectedTyre => 'Selected Tyre';

  @override
  String get inspectionPressureShort => 'Pressure';

  @override
  String get inspectionTreadDepthShort => 'Tread Depth';

  @override
  String get inspectionAddEvidencePhoto => 'Add Evidence (Photo)';

  @override
  String get inspectionSaveAndNext => 'Save & Next';

  @override
  String get inspectionFrontLeft => 'Front Left';

  @override
  String get inspectionFrontRight => 'Front Right';

  @override
  String get inspectionInnerLeft => 'Inner Left';

  @override
  String get inspectionOuterLeft => 'Outer Left';

  @override
  String get inspectionInnerRight => 'Inner Right';

  @override
  String get inspectionOuterRight => 'Outer Right';

  @override
  String get inspectionRearLeft => 'Rear Left';

  @override
  String get inspectionRearRight => 'Rear Right';

  @override
  String get inspectionTyrePositionFallback => 'Tyre position';

  @override
  String get inspectionNotRecordedYet => 'Not recorded yet';

  @override
  String get inspectionValidationRecordTyre =>
      'Record at least one tyre before continuing.';

  @override
  String inspectionTyresIncompleteLead(int count, int total) {
    return '$count of $total tyres still need details before you can continue.';
  }

  @override
  String get inspectionReviewButton => 'Review and sign';

  @override
  String get inspectionGpsCaptured => 'Location captured';

  @override
  String get inspectionGpsCapturing => 'Getting location...';

  @override
  String get inspectionGpsUnavailable => 'Location not available';

  @override
  String get inspectionGpsRetry => 'Retry';

  @override
  String get inspectionReviewTitle => 'Review';

  @override
  String inspectionPositionsRecorded(int touched, int total) {
    return '$touched of $total tyre positions recorded';
  }

  @override
  String get inspectionObservationsLabel => 'Observations';

  @override
  String get inspectionObservationsPlaceholder =>
      'Anything else worth noting about this inspection';

  @override
  String get inspectionInspectorSignatureLabel => 'Inspector signature';

  @override
  String get inspectionSubmitForApproval => 'Submit for approval';

  @override
  String get inspectionSignatureRequiredMsg =>
      'A signature is required before this inspection can be submitted.';

  @override
  String get inspectionSubmittedForApprovalTitle => 'Submitted for approval';

  @override
  String get inspectionQueuedTitle => 'Saved on this device';

  @override
  String get inspectionQueuedWithWarningTitle =>
      'Saved, but the server did not accept it yet';

  @override
  String get inspectionBackHome => 'Back to Home';

  @override
  String get inspectionNewInspection => 'New inspection';

  @override
  String get inspectionConditionLabel => 'Condition';

  @override
  String get inspectionPressureLabel => 'Pressure (psi)';

  @override
  String get inspectionPressureHint => 'e.g. 110';

  @override
  String get inspectionTreadLabel => 'Tread depth (mm)';

  @override
  String get inspectionTreadHint => 'e.g. 8.5';

  @override
  String get inspectionSerialLabel => 'Tyre serial number';

  @override
  String get inspectionPhotoLabel => 'Photo';

  @override
  String get inspectionPhotoNone => 'No photo taken';

  @override
  String get inspectionPhotoCamera => 'Camera';

  @override
  String get inspectionPhotoGallery => 'Gallery';

  @override
  String get inspectionNotesLabel => 'Notes';

  @override
  String get inspectionSignatureSavedLabel => 'Signature saved';

  @override
  String get inspectionSignatureRedraw => 'Draw a new signature';

  @override
  String get inspectionDetailTitle => 'Inspection';

  @override
  String get inspectionDetailLoadErrorMessage =>
      'This inspection could not be loaded. Check your connection and try again.';

  @override
  String get inspectionNotFoundTitle => 'Inspection not found';

  @override
  String get inspectionNotFoundMessage =>
      'This inspection could not be found on this device or on the server.';

  @override
  String get inspectionStatusUnknown => 'Unknown';

  @override
  String get inspectionInspectorUnknown => 'Inspector not recorded';

  @override
  String get inspectionSignatureMissing => 'No signature recorded';

  @override
  String get inspectionGpsSectionTitle => 'Location';

  @override
  String inspectionGpsCoordinates(String lat, String lng) {
    return '$lat, $lng';
  }

  @override
  String get inspectionQueueFailedLabel => 'Sync failed';

  @override
  String get inspectionQueuePendingLabel => 'Waiting to sync';

  @override
  String get inspectionRetrySyncButton => 'Retry';

  @override
  String get inspectionStatusSynced => 'Synced';

  @override
  String get inspectionHistoryTitle => 'My Inspections';

  @override
  String get inspectionHistoryQueueReadErrorMessage =>
      'Some queued inspections could not be read from this device. They have not been lost—try again shortly.';

  @override
  String get inspectionHistoryLoadErrorMessage =>
      'Your inspections could not be loaded. Pull down to try again.';

  @override
  String get inspectionHistoryEmptyTitle => 'No inspections yet';

  @override
  String get inspectionHistoryEmptyMessage =>
      'Inspections you start or submit will appear here.';

  @override
  String get inspectionHistoryInProgressSection => 'In progress';

  @override
  String get inspectionHistorySubmittedSection => 'Submitted';

  @override
  String get checklistAddPhotoTitle => 'Add a photo';

  @override
  String get checklistPhotoSourceCamera => 'Take a photo';

  @override
  String get checklistPhotoSourceGallery => 'Choose from gallery';

  @override
  String get checklistNoteRequiredLabel => 'Remark (required)';

  @override
  String get checklistNoteLabel => 'Remark';

  @override
  String get checklistYes => 'Yes';

  @override
  String get checklistNo => 'No';

  @override
  String get checklistSignatureSavedLabel => 'Signature saved';

  @override
  String get checklistSignatureRedraw => 'Draw a new signature';

  @override
  String get checklistsHomeTitle => 'Checklists';

  @override
  String get checklistWorkspaceLoadingMessage =>
      'Your workspace is still loading. Try again in a moment.';

  @override
  String get checklistsLoadErrorMessage =>
      'Checklists could not be loaded. Pull down to try again.';

  @override
  String get checklistsLibraryTitle => 'Inspection library';

  @override
  String get checklistsLibrarySubtitle =>
      'Choose the correct workflow for the asset';

  @override
  String get checklistsAssetSearchHint => 'Scan QR or enter asset number';

  @override
  String get checklistsLanguageStorageHint =>
      'Answers are stored consistently across languages';

  @override
  String get checklistsRequiredForAsset => 'Required for this asset';

  @override
  String get checklistsGeneralLibraryTitle => 'General checklist library';

  @override
  String get checklistsGeneralLibrarySubtitle =>
      'Safety, shift, equipment and washing checklists';

  @override
  String get checklistsTyreInspectionTitle => 'Tyre inspection';

  @override
  String get checklistsTyreInspectionSubtitle =>
      'Dedicated axle/inner/outer tyre workflow';

  @override
  String checklistsAssetHistoryTitle(String assetNo) {
    return 'Checklist history for $assetNo';
  }

  @override
  String get checklistsMasterDataVerified => 'Master data verified';

  @override
  String checklistsAvailableCount(int count) {
    return '$count available';
  }

  @override
  String checklistItemCount(int count) {
    return '$count items';
  }

  @override
  String checklistPositionCount(int count) {
    return '$count positions';
  }

  @override
  String get checklistPhotosOnFailure => 'Photos required on failed items';

  @override
  String get checklistStartAction => 'Start';

  @override
  String get checklistResumeAction => 'Resume';

  @override
  String get checklistsHistoryAction => 'My checklist history';

  @override
  String get checklistsEmptyTitle => 'Nothing to fill yet';

  @override
  String get checklistsEmptyMessage =>
      'No checklists, assignments or unfinished sheets are available for you right now.';

  @override
  String get checklistsUnfinishedSection => 'Unfinished work';

  @override
  String get checklistsAssignmentsSection => 'Assignments due';

  @override
  String get checklistsAvailableSection => 'Available checklists';

  @override
  String get checklistNoAssetLabel => 'No asset picked yet';

  @override
  String checklistResumeProgress(int filled, int total) {
    return '$filled of $total answered';
  }

  @override
  String get checklistHistoryTitle => 'Checklist history';

  @override
  String get myPlansNavTitle => 'My plans';

  @override
  String get myPlansSubtitle => 'Inspections assigned to you';

  @override
  String get myPlansLoadingMessage => 'Loading your plans';

  @override
  String get myPlansEmptyTitle => 'Nothing planned for you';

  @override
  String get myPlansEmptyMessage =>
      'When a supervisor schedules an inspection for you, it will appear here. You can still start an inspection at any time without a plan.';

  @override
  String get myPlansTruncatedNotice =>
      'This list may not be complete. The server returned as many plans as it will send at once, so some may be missing. Check with your supervisor before treating this as your full workload.';

  @override
  String get myPlansStateMissed => 'Missed';

  @override
  String get myPlansStateDue => 'Due now';

  @override
  String get myPlansStateStarted => 'Started';

  @override
  String get myPlansStateUpcoming => 'Upcoming';

  @override
  String get myPlansStateDone => 'Done';

  @override
  String get myPlansStateCancelled => 'Cancelled';

  @override
  String get myPlansStateUnknown => 'Not recognised';

  @override
  String get myPlansNoLocation => 'No location recorded';

  @override
  String myPlansCoveredBy(String name) {
    return 'Covered by $name';
  }

  @override
  String get myPlansCompleted => 'Completed';

  @override
  String myPlansCompletedOn(String date) {
    return 'Completed $date';
  }

  @override
  String myPlansOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days overdue - it still needs doing',
      one: '1 day overdue - it still needs doing',
    );
    return '$_temp0';
  }

  @override
  String get checklistHistoryLoadErrorMessage =>
      'Your checklist history could not be loaded. Pull down to try again.';

  @override
  String get checklistHistorySearchHint =>
      'Search by document, template, asset or site';

  @override
  String get checklistHistoryFilterAll => 'All';

  @override
  String get checklistHistoryFilterWaiting => 'Waiting';

  @override
  String get checklistHistoryFilterClosed => 'Closed';

  @override
  String get checklistHistoryFilterSentBack => 'Sent back';

  @override
  String get checklistHistoryEmptyTitle => 'No checklist history yet';

  @override
  String get checklistHistoryEmptyMessage =>
      'Sheets you fill in will appear here, whether they are still on their way to the server or already confirmed.';

  @override
  String get checklistHistoryQueuedSection => 'Still on this device';

  @override
  String get checklistHistoryCompletedSection => 'Confirmed';

  @override
  String get checklistQueueFailedLabel => 'Needs attention';

  @override
  String get checklistQueuePendingLabel => 'Waiting to sync';

  @override
  String get checklistHistoryStatusClosed => 'Closed';

  @override
  String get checklistHistoryStatusSentBack => 'Sent back';

  @override
  String get checklistHistoryStatusWaiting => 'Waiting for approval';

  @override
  String get checklistHistoryStatusNoApproval => 'No approval needed';

  @override
  String get checklistFillLoadingTitle => 'Checklist';

  @override
  String get checklistFillNotFoundMessage =>
      'This checklist could not be found. It may have been unpublished.';

  @override
  String get checklistFillSaveFailedMessage =>
      'This checklist could not be saved. It has not been lost—try again.';

  @override
  String get checklistSubmittedTitle => 'Checklist submitted';

  @override
  String get checklistSubmittedMessage =>
      'Your sheet is saved. It will reach the server as soon as this device is online.';

  @override
  String get checklistLastSubmissionKnown =>
      'This machine has a previous submission for this checklist.';

  @override
  String checklistLastSubmissionDaysAgo(int daysAgo) {
    return 'This machine was last checked $daysAgo day(s) ago on this checklist.';
  }

  @override
  String get checklistPrimarySignatureLabel => 'Sign-off signature';

  @override
  String get checklistSubmitAction => 'Submit checklist';

  @override
  String get checklistSiteLabel => 'Site';

  @override
  String get checklistPrintedNameLabel => 'Printed name';

  @override
  String get checklistPrintedNamePlaceholder => 'Type your full name';

  @override
  String checklistGateFieldErrors(int count) {
    return '$count field(s) need attention';
  }

  @override
  String checklistGateSignatureErrors(int count) {
    return '$count signature(s) are required';
  }

  @override
  String checklistGateMissingNotes(int count) {
    return '$count item(s) need a remark explaining the mark';
  }

  @override
  String checklistGateUnsatisfiedGroups(int count) {
    return '$count reading group(s) need at least one value';
  }

  @override
  String get checklistGatePrimarySignature =>
      'A signature is required to submit this sheet';

  @override
  String get inspectionApprovalsTitle => 'Inspection Approvals';

  @override
  String inspectionApprovalsAwaitingCount(int count) {
    return '$count awaiting sign-off';
  }

  @override
  String get inspectionApprovalsEmptyTitle => 'Nothing awaiting approval';

  @override
  String get inspectionApprovalsEmptyMessage =>
      'Every inspection has been reviewed. Pull down to check again.';

  @override
  String get inspectionApprovalsEmptyApprovedTitle => 'Nothing approved yet';

  @override
  String get inspectionApprovalsEmptyApprovedMessage =>
      'Inspections you approve will appear here. Pull down to check again.';

  @override
  String get inspectionApprovalsEmptyReturnedTitle => 'Nothing returned yet';

  @override
  String get inspectionApprovalsEmptyReturnedMessage =>
      'Inspections you return to the field will appear here. Pull down to check again.';

  @override
  String get inspectionApprovalConfirmApproveTitle =>
      'Approve this inspection?';

  @override
  String get inspectionApprovalConfirmApproveMessage =>
      'This records your approval and signature on the inspection and locks it. It cannot be undone.';

  @override
  String get inspectionApprovalConfirmReturnTitle => 'Return this inspection?';

  @override
  String get inspectionApprovalConfirmReturnMessage =>
      'This sends the inspection back to the field with your reason.';

  @override
  String get inspectionApprovalsLoadErrorMessage =>
      'Approvals could not be loaded. Check your connection and try again.';

  @override
  String get inspectionApprovalsPendingBadge => 'Pending';

  @override
  String get inspectionApprovalsApprovedTab => 'Approved';

  @override
  String get inspectionApprovalsReturnedTab => 'Returned';

  @override
  String get dateGroupToday => 'Today';

  @override
  String get dateGroupTomorrow => 'Tomorrow';

  @override
  String get dateGroupYesterday => 'Yesterday';

  @override
  String get inspectionApprovalFallbackTitle => 'Inspection';

  @override
  String get inspectionApprovalReviewTitle => 'Approval';

  @override
  String get inspectionApprovalLoadErrorMessage =>
      'This inspection could not be loaded. Check your connection and try again.';

  @override
  String get inspectionApprovalNotFoundMessage =>
      'This inspection could not be found. It may already have been reviewed or removed.';

  @override
  String inspectionApprovalTyreConditionsTitle(int count) {
    return 'Tyre conditions ($count)';
  }

  @override
  String get inspectionApprovalNoTyreConditions =>
      'No tyre conditions recorded.';

  @override
  String get inspectionApprovalYourDecisionTitle => 'Your decision';

  @override
  String get inspectionApprovalDecisionTitle => 'Decision';

  @override
  String get inspectionApprovalDecisionApproved => 'Approved';

  @override
  String get inspectionApprovalDecisionReturned => 'Returned to the field';

  @override
  String inspectionApprovalApprovedBy(String name) {
    return 'Approved by $name';
  }

  @override
  String inspectionApprovalReturnedBy(String name) {
    return 'Returned by $name';
  }

  @override
  String get inspectionApprovalApproverSignatureLabel => 'Approver signature';

  @override
  String inspectionApprovalSigningAs(String name) {
    return 'Signing as $name';
  }

  @override
  String get inspectionApprovalNoteLabel => 'Note (required to return)';

  @override
  String get inspectionApprovalNoteHint =>
      'Reason if returning to the inspector';

  @override
  String get inspectionApprovalApproveButton => 'Approve';

  @override
  String get inspectionApprovalReturnButton => 'Return';

  @override
  String get inspectionApprovalSignatureRequiredTitle => 'Signature required';

  @override
  String get inspectionApprovalSignatureRequiredMessage =>
      'Sign in the approver box to approve this inspection.';

  @override
  String get inspectionApprovalReasonRequiredTitle => 'Reason required';

  @override
  String get inspectionApprovalReasonRequiredMessage =>
      'Add a short note so the inspector knows what to fix.';

  @override
  String get inspectionApprovalApprovedOutcomeTitle => 'Inspection approved';

  @override
  String get inspectionApprovalReturnedOutcomeTitle => 'Inspection returned';

  @override
  String get inspectionApprovalApprovedOutcomeMessage =>
      'The inspection has been approved. You can review it here, or go back to the list.';

  @override
  String get inspectionApprovalReturnedOutcomeMessage =>
      'The inspection has been returned to the field. You can review it here, or go back to the list.';

  @override
  String get inspectionApprovalStayHereAction => 'Stay here';

  @override
  String get inspectionApprovalBackToListAction => 'Back to list';

  @override
  String get inspectionApprovalSaveFailedTitle => 'Could not save decision';

  @override
  String get inspectionApprovalDecideGenericError => 'Please try again.';

  @override
  String get inspectionApprovalSignatureSavedLabel => 'Signature saved';

  @override
  String get inspectionApprovalSignatureRedraw => 'Draw a new signature';

  @override
  String get checklistApprovalsTitle => 'Checklist Approvals';

  @override
  String checklistApprovalsAwaitingCount(int count) {
    return '$count awaiting sign-off';
  }

  @override
  String get checklistApprovalsLoadErrorMessage =>
      'Approvals could not be loaded. Check your connection and try again.';

  @override
  String get checklistApprovalsEmptyTitle => 'Nothing awaiting approval';

  @override
  String get checklistApprovalsEmptyMessage =>
      'Every checklist has been reviewed. Pull down to check again.';

  @override
  String get checklistApprovalsEmptyMineTitle => 'Nothing needs you right now';

  @override
  String get checklistApprovalsEmptyMineMessage =>
      'No checklist in this queue is waiting on your signature at the moment.';

  @override
  String get checklistApprovalsFilterAll => 'All';

  @override
  String get checklistApprovalsFilterMine => 'Needs me';

  @override
  String get checklistApprovalsYourTurn => 'Your turn';

  @override
  String get checklistApprovalFallbackTitle => 'Checklist';

  @override
  String checklistApprovalsBlockedTitle(int count) {
    return '$count decision(s) need attention';
  }

  @override
  String get checklistApprovalsBlockedMessage =>
      'These decisions could not be delivered and will not be tried again automatically. Try again below, or reopen the checklist to decide again.';

  @override
  String get checklistApprovalsStatusClosed => 'Closed';

  @override
  String get checklistApprovalsStatusSentBack => 'Sent back';

  @override
  String get checklistApprovalsStatusWaitingAreaManager =>
      'Waiting for the area manager';

  @override
  String get checklistApprovalsStatusWaitingSupervisor =>
      'Waiting for a supervisor';

  @override
  String get checklistApprovalsStatusWaitingApproval => 'Waiting for approval';

  @override
  String get checklistApprovalsStatusNoApproval => 'No approval needed';

  @override
  String get checklistApprovalReviewTitle => 'Checklist approval';

  @override
  String get checklistApprovalLoadErrorMessage =>
      'This checklist could not be loaded. Check your connection and try again.';

  @override
  String get checklistApprovalNotFoundTitle => 'Checklist not found';

  @override
  String get checklistApprovalNotFoundMessage =>
      'This checklist could not be found. It may already have been reviewed or removed.';

  @override
  String get checklistApprovalSignOffsTitle => 'Sign-offs';

  @override
  String get checklistApprovalResponsesTitle => 'Responses';

  @override
  String get checklistApprovalNoResponses => 'No responses recorded.';

  @override
  String get checklistApprovalStageFilledBy => 'Filled by';

  @override
  String get checklistApprovalStageSupervisor => 'Supervisor sign-off';

  @override
  String get checklistApprovalStageAreaManager => 'Area manager approval';

  @override
  String get checklistApprovalStageApproval => 'Approval';

  @override
  String get checklistApprovalNotSignedYet => 'Not signed yet';

  @override
  String get checklistApprovalYourDecisionTitle => 'Your decision';

  @override
  String get checklistApprovalSupervisorSignatureLabel =>
      'Supervisor signature';

  @override
  String get checklistApprovalAreaManagerSignatureLabel =>
      'Area manager signature';

  @override
  String get checklistApprovalYourNameLabel => 'Your name';

  @override
  String get checklistApprovalYourNamePlaceholder => 'Type your name';

  @override
  String get checklistApprovalNoteLabel => 'Note (required to send back)';

  @override
  String get checklistApprovalNoteHint => 'Reason if sending this back';

  @override
  String get checklistApprovalReturnButton => 'Send back';

  @override
  String get checklistApprovalSignOffButton => 'Sign off';

  @override
  String get checklistApprovalApproveAndCloseButton => 'Approve and close';

  @override
  String get checklistApprovalRequirementTitle => 'Cannot sign off';

  @override
  String get checklistApprovalCannotCloseTitle =>
      'This sheet cannot be closed yet';

  @override
  String get checklistApprovalCannotCloseMessage =>
      'Some items are still recorded as a fault. Send the sheet back to have them fixed, then close it.';

  @override
  String get checklistApprovalReasonRequiredTitle => 'Reason required';

  @override
  String get checklistApprovalReasonRequiredMessage =>
      'Add a short note so the person who filled this in knows what to fix.';

  @override
  String get checklistApprovalNameRequiredMessage =>
      'Enter your name to sign this off.';

  @override
  String get checklistApprovalSignatureRequiredMessage =>
      'Sign in the box above to sign this off.';

  @override
  String get checklistApprovalNothingToDecide =>
      'This checklist has nothing left to decide.';

  @override
  String checklistApprovalNotYourRung(String status) {
    return 'This is not for you to decide. $status';
  }

  @override
  String get checklistApprovalSaveFailedTitle => 'Could not save decision';

  @override
  String get checklistApprovalDecideGenericError => 'Please try again.';

  @override
  String get checklistApprovalSentBackTitle => 'Checklist sent back';

  @override
  String get checklistApprovalSentBackMessage =>
      'This checklist has been sent back to the field. You can review it here, or go back to the list.';

  @override
  String get checklistApprovalSignedOffTitle => 'Signed off';

  @override
  String get checklistApprovalSignedOffMessage =>
      'Your signature has been recorded. This checklist now waits for the area manager. You can review it here, or go back to the list.';

  @override
  String get checklistApprovalApprovedTitle => 'Checklist approved';

  @override
  String get checklistApprovalApprovedMessage =>
      'This checklist has been approved and closed. You can review it here, or go back to the list.';

  @override
  String get checklistApprovalStayHereAction => 'Stay here';

  @override
  String get checklistApprovalBackToListAction => 'Back to list';

  @override
  String get checklistApprovalQueuedTitle => 'Saved';

  @override
  String get checklistApprovalQueuedOffline =>
      'Your decision is saved on this device and will be sent when you are back online.';

  @override
  String checklistApprovalScoreLine(int pct, String status) {
    return 'Score: $pct% ($status)';
  }

  @override
  String get checklistApprovalScorePassed => 'Passed';

  @override
  String get checklistApprovalScoreFailed => 'Failed';

  @override
  String get checklistApprovalSignatureSavedLabel => 'Signature saved';

  @override
  String get checklistApprovalSignatureRedraw => 'Draw a new signature';

  @override
  String get meterLogNavTitle => 'Record meter reading';

  @override
  String get meterLogWorkspaceLoadingMessage =>
      'Your workspace is still loading. Try again in a moment.';

  @override
  String get meterLogAssetLabel => 'Asset';

  @override
  String get meterLogAssetHint => 'Asset number or scan';

  @override
  String get meterLogSiteLabel => 'Site';

  @override
  String get meterLogSiteHint => 'Where this reading was taken';

  @override
  String get meterLogSiteHelp =>
      'Filled in automatically from the fleet record. Change it if this reading is from a different site.';

  @override
  String get meterLogLastReadingChecking => 'Checking the last reading...';

  @override
  String get meterLogLastReadingUnknown =>
      'No previous reading is recorded for this asset.';

  @override
  String meterLogLastReadingKnown(String km, String date) {
    return 'Last reading: $km km on $date';
  }

  @override
  String get meterLogOdometerLabel => 'Odometer (km)';

  @override
  String get meterLogOdometerHint => 'Enter the reading';

  @override
  String get meterLogEngineHoursLabel => 'Engine hours';

  @override
  String get meterLogEngineHoursHint => 'Optional';

  @override
  String get meterLogEngineHoursHelpWithHours =>
      'A photo of the hour meter will be requested on the next step.';

  @override
  String get meterLogEngineHoursHelpWithoutHours =>
      'Leave this blank if the vehicle has no hour meter.';

  @override
  String get meterLogNotesLabel => 'Notes';

  @override
  String get meterLogNotesHint => 'Anything worth recording';

  @override
  String get meterLogSignatureLabel => 'Signature';

  @override
  String get meterLogSignatureSavedLabel => 'Signature saved';

  @override
  String get meterLogSignatureRedraw => 'Draw a new signature';

  @override
  String get meterLogContinueAction => 'Review & Save';

  @override
  String get meterLogAssetRequiredTitle => 'Asset needed';

  @override
  String get meterLogAssetRequiredMessage =>
      'Enter the asset before continuing.';

  @override
  String get meterLogReadingRequiredTitle => 'Reading needed';

  @override
  String get meterLogReadingRequiredMessage =>
      'Enter the odometer reading before continuing.';

  @override
  String get meterLogInvalidReadingTitle => 'That reading does not look right';

  @override
  String get meterLogInvalidReadingMessage =>
      'The odometer reading cannot be a negative number.';

  @override
  String get meterLogBelowLastTitle =>
      'This reading is lower than the last one';

  @override
  String meterLogBelowLastMessage(String km) {
    return 'The last reading recorded for this asset was $km km. Saving this reading will flag it for admin review.';
  }

  @override
  String get meterLogRecheckAction => 'Re-check';

  @override
  String get meterLogSaveAndFlagAction => 'Save anyway';

  @override
  String get meterLogBigJumpTitle => 'That is a large jump';

  @override
  String meterLogBigJumpMessage(String km) {
    return 'This is $km km more than the last reading.';
  }

  @override
  String get meterLogLogAnywayAction => 'Log anyway';

  @override
  String get meterLogReviewTitle => 'Confirm reading';

  @override
  String get meterLogPhotographGaugeLabel => 'Photograph the gauge';

  @override
  String get meterLogPhotoCamera => 'Camera';

  @override
  String get meterLogPhotoGallery => 'Gallery';

  @override
  String get meterLogPhotoNone => 'No photo taken';

  @override
  String get meterLogPhotoRequiredTitle => 'Photo needed';

  @override
  String get meterLogPhotoRequiredMessage =>
      'A photo of the odometer is required before saving.';

  @override
  String get meterLogSaveReadingAction => 'Save Reading';

  @override
  String get meterLogFlaggedNote =>
      'This reading is below the last one and will be flagged for admin review.';

  @override
  String get meterLogSavedMessage =>
      'Reading saved. It will sync automatically.';

  @override
  String get meterLogSavedAndFlaggedMessage =>
      'Reading saved and flagged for admin review because it is below the last one.';

  @override
  String get meterLogTryAgainFallback => 'Something went wrong. Try again.';

  @override
  String get meterLogRecentTitle => 'Recent readings';

  @override
  String get meterLogRecentEmptyMessage => 'No readings recorded yet.';

  @override
  String get meterLogRecentLoadErrorMessage =>
      'Recent readings could not be loaded.';

  @override
  String meterLogRecentKmValue(String km) {
    return '$km km';
  }

  @override
  String get washNavTitle => 'Log vehicle wash';

  @override
  String get washWorkspaceLoadingMessage =>
      'Your workspace is still loading. Try again in a moment.';

  @override
  String get washDueTitle => 'Due for wash';

  @override
  String get washDueNone => 'Nothing is due for a wash.';

  @override
  String get washDueToday => 'Due today';

  @override
  String washDueOverdue(int days) {
    return '$days days overdue';
  }

  @override
  String get washDueLoadErrorMessage =>
      'The due list could not be checked right now.';

  @override
  String get washAssetLabel => 'Asset';

  @override
  String get washAssetHint => 'Type or scan the asset number';

  @override
  String washMasterFleetNumber(String fleetNo) {
    return 'Fleet $fleetNo';
  }

  @override
  String get washSiteLabel => 'Site';

  @override
  String get washSiteHint => 'Where the vehicle is washed';

  @override
  String get washSiteHelp =>
      'Filled in automatically from the fleet record. Change it if this wash happened at a different site.';

  @override
  String get washDateLabel => 'Date';

  @override
  String washDateTodayLine(String date) {
    return 'Today · $date';
  }

  @override
  String get washTypeLabel => 'Wash type';

  @override
  String get washTypeExterior => 'Exterior';

  @override
  String get washTypeInterior => 'Interior';

  @override
  String get washTypeFull => 'Full';

  @override
  String get washTypeEngineBay => 'Engine Bay';

  @override
  String get washTypeUndercarriage => 'Undercarriage';

  @override
  String get washTypeSteam => 'Steam';

  @override
  String get washTypeWaterless => 'Waterless';

  @override
  String get washStatusLabel => 'Status';

  @override
  String get washPhotosLabel => 'Photos';

  @override
  String get washAddPhoto => 'Add photo';

  @override
  String get washPhotoCamera => 'Camera';

  @override
  String get washPhotoGallery => 'Gallery';

  @override
  String get washDetailsLabel => 'Details';

  @override
  String get washOperatorLabel => 'Operator name';

  @override
  String get washOperatorHint => 'Who washed the vehicle';

  @override
  String get washNotesLabel => 'Notes';

  @override
  String get washNotesHint => 'Anything worth recording';

  @override
  String get washTypeRequiredTitle => 'Wash type needed';

  @override
  String get washTypeRequiredMessage => 'Choose a wash type before saving.';

  @override
  String get washAssetRequiredTitle => 'Asset needed';

  @override
  String get washAssetRequiredMessage => 'Enter the asset before saving.';

  @override
  String get washSaveAction => 'Save Wash';

  @override
  String get washSavedMessage => 'Wash logged. It will sync automatically.';

  @override
  String get washSaveFailedTitle => 'Could not save the wash';

  @override
  String get washTryAgainFallback => 'Something went wrong. Try again.';

  @override
  String get washRecentTitle => 'Recent washes';

  @override
  String get washRecentEmptyMessage => 'No washes recorded yet.';

  @override
  String get washRecentLoadErrorMessage => 'Recent washes could not be loaded.';

  @override
  String get homeNavTitle => 'Home';

  @override
  String get homeGreeting => 'Welcome back';

  @override
  String get homeGoodMorning => 'Good morning,';

  @override
  String get homeGoodAfternoon => 'Good afternoon,';

  @override
  String get homeGoodEvening => 'Good evening,';

  @override
  String get homeFallbackUser => 'Team member';

  @override
  String get homeSearchAssetsHint => 'Search asset, tyre, job...';

  @override
  String get homeAttentionRequired => 'Attention required';

  @override
  String get homeViewAll => 'View all';

  @override
  String get homeApprovalsMetric => 'Approvals';

  @override
  String get homeOverdueMetric => 'Overdue';

  @override
  String get homeCriticalMetric => 'Critical';

  @override
  String get homeTyreIssueDetected => 'Tyre issue detected';

  @override
  String get homeNoCriticalIssueTitle => 'No critical tyre issue';

  @override
  String get homeNoCriticalIssueMessage =>
      'No active critical tyre alert was found.';

  @override
  String get homeReviewAction => 'Review';

  @override
  String get homeMyWork => 'My work';

  @override
  String get homeQuickActions => 'Quick actions';

  @override
  String get homeInspectAction => 'Inspect';

  @override
  String get homeAssetAction => 'Asset';

  @override
  String get homeReportIssueAction => 'Report issue';

  @override
  String get homeOpenAction => 'Open';

  @override
  String get homeNoUrgentWorkTitle => 'No urgent work';

  @override
  String get homeNoUrgentWorkMessage =>
      'No overdue or high-priority task is assigned.';

  @override
  String get homeMoreAction => 'More';

  @override
  String get homeAlertsAction => 'Alerts';

  @override
  String get homeMenuTooltip => 'Open services';

  @override
  String get homeMenuButton => 'Menu';

  @override
  String get homeServicesTitle => 'All services';

  @override
  String get homeServicesSearchHint => 'Search services';

  @override
  String get homeServicesClearSearch => 'Clear search';

  @override
  String get homeServicesEmpty => 'No services match';

  @override
  String get homeServicesSectionField => 'Field work';

  @override
  String get homeServicesSectionFleet => 'Fleet';

  @override
  String get homeServicesSectionMaintenance => 'Maintenance and workshop';

  @override
  String get homeServicesSectionManagement => 'Management';

  @override
  String get homeServicesSectionApprovals => 'Approvals';

  @override
  String get homeNotificationsTooltip => 'Open tyre alerts';

  @override
  String get homeSiteSelectorTooltip => 'View current site';

  @override
  String get homeReportIssueSheetTitle => 'Report an issue';

  @override
  String get homeReportAccidentAction => 'Report an accident';

  @override
  String get homeFieldSectionHeading => 'Field';

  @override
  String get homeFleetSectionHeading => 'Fleet';

  @override
  String get homeMaintenanceSectionHeading => 'Maintenance';

  @override
  String get homeSyncStatLabel => 'Pending sync';

  @override
  String get homeSiteStatLabel => 'Site';

  @override
  String get homeSiteStatUnavailable => 'No site on file';

  @override
  String get homeSiteAllSites => 'All sites';

  @override
  String get homeAccessLoadFailedTitle => 'Your access could not be loaded';

  @override
  String get homeAccessLoadFailedBody =>
      'Some sections may be hidden until it loads. Tap to retry.';

  @override
  String get homeFleetSizeStatLabel => 'Fleet size';

  @override
  String get homeStatLoadingCaption => 'Checking';

  @override
  String get homeStatUnavailableCaption => 'Could not check';

  @override
  String get homeRoleCopyCatalog =>
      'meterTitle=Log today\'s meter~meterNotLogged=Not logged today~meterLogged=Logged %time%~problemTitle=Report a problem or breakdown~problemHint=Tell the workshop what is wrong~exceptionsTitle=Today\'s exceptions~offRoad=Off road~openAccidents=Open accidents~maintenanceOverdue=Maintenance overdue~tyresAttention=Tyres need attention~handoverTitle=Handovers awaiting your sign-off~reportAccident=Report an accident~approvalsTitle=Approvals waiting on you~approvalsSplit=%a% inspections • %b% checklists~issueTitle=Report an issue~issueHint=Something broken or unsafe~teamTitle=Team now~working=Working~waiting=Waiting~free=Free~teamNote=Free means checked in and not working. Absent cannot be counted: no attendance is recorded.~assignTitle=Assign jobs~assignHint=%count% open job cards with nobody assigned~assignGap=Opens the job card list. Assigning from the phone is not built yet.~myJobsTitle=My jobs~myJobsCount=%count% open~myJobsNone=No open jobs~plantTitle=Today\'s plant checks~sheetsDue=%count% sheets due~allDone=All done today~dailyTitle=Workshop Daily~dueToday=Due today~signTitle=Approvals to sign~signHint=%count% awaiting your signature~tyresDueTitle=Tyres due for replacement~myVehicle=My vehicle~noVehicle=No meter logged yet~wash=Record a wash~washDays=Last washed %count% days ago~washToday=Washed today~washNever=No wash recorded~dailyChecklist=Daily checklist~charges=My fines & charges~chargesHint=Fines, charges and your own sign-offs~summary=Daily summary & reports~alerts=Alerts~plan=Today\'s plan~planOpen=%count% open today~repair=Repair request~meter=Meter log~inspectionsDue=Inspections due today~checklistsToSign=Checklists to sign~waitingParts=Waiting for parts~blocked=Blocked over 30 minutes~requestParts=Request parts~recent=Recent inspections~reorder=Stock to reorder~sync=Pending sync~more=More~open=Open';

  @override
  String get homeNoQuickActionsMessage =>
      'Nothing is available to you here yet. Contact your administrator if you need access to a feature.';

  @override
  String get workOrdersNavTitle => 'Work Orders';

  @override
  String workOrdersActiveCount(int count) {
    return '$count active';
  }

  @override
  String get workOrdersFilterActive => 'Active';

  @override
  String get workOrdersFilterAll => 'All';

  @override
  String get workOrdersEmptyTitle => 'No work orders';

  @override
  String get workOrdersEmptyMessage =>
      'Work orders logged for this fleet will appear here.';

  @override
  String get workOrdersLoadErrorMessage =>
      'Work orders could not be loaded right now.';

  @override
  String get workOrdersStatusOpenFallback => 'Open';

  @override
  String get workOrdersWorkTypeFallback => 'General work';

  @override
  String get workOrderNewTitle => 'New work order';

  @override
  String get workOrderAssetLabel => 'Asset';

  @override
  String get workOrderAssetHint => 'e.g. TM514';

  @override
  String get workOrderAssetRequiredMessage => 'Enter the asset before saving.';

  @override
  String get workOrderWorkTypeLabel => 'Work type';

  @override
  String get workOrderPriorityLabel => 'Priority';

  @override
  String get workOrderDescriptionLabel => 'Details';

  @override
  String get workOrderDescriptionHint => 'Anything worth recording';

  @override
  String get workOrderCreateAction => 'Create work order';

  @override
  String get workOrderSavedMessage =>
      'Work order logged. It will sync automatically.';

  @override
  String get workOrderSaveFailedMessage => 'Could not save. Try again.';

  @override
  String get workOrderWorkspaceLoadingMessage =>
      'Your workspace is still loading. Try again in a moment.';

  @override
  String get workOrderWorkTypeTyreChange => 'Tyre Change';

  @override
  String get workOrderWorkTypeRepair => 'Repair';

  @override
  String get workOrderWorkTypeRotation => 'Rotation';

  @override
  String get workOrderWorkTypeAlignment => 'Alignment';

  @override
  String get workOrderWorkTypeInspection => 'Inspection';

  @override
  String get workOrderWorkTypeOther => 'Other';

  @override
  String get workOrderPriorityLow => 'Low';

  @override
  String get workOrderPriorityMedium => 'Medium';

  @override
  String get workOrderPriorityHigh => 'High';

  @override
  String get workOrderPriorityCritical => 'Critical';

  @override
  String get workOrderAdvanceToInProgress => 'In Progress';

  @override
  String get workOrderAdvanceToCompleted => 'Completed';

  @override
  String get workOrderMarkComplete => 'Mark complete';

  @override
  String get workOrderStatusQueuedMessage =>
      'Status update saved. It will sync automatically.';

  @override
  String get workOrderDetailTitle => 'Work order';

  @override
  String get workOrderNotFoundTitle => 'Work order not found';

  @override
  String get workOrderNotFoundMessage =>
      'This work order could not be found, or you no longer have access to it.';

  @override
  String get workOrderLoadErrorMessage =>
      'This work order could not be loaded right now.';

  @override
  String get workOrderFieldWorkOrderNo => 'Work order no.';

  @override
  String get workOrderFieldWorkType => 'Work type';

  @override
  String get workOrderFieldSite => 'Site';

  @override
  String get workOrderFieldCountry => 'Country';

  @override
  String get workOrderFieldOpened => 'Opened';

  @override
  String get workOrderFieldStarted => 'Started';

  @override
  String get workOrderFieldCompleted => 'Completed';

  @override
  String get workOrderFieldDescription => 'Description';

  @override
  String get tyreReplaceNavTitle => 'Tyre Replacement';

  @override
  String get tyreReplaceWorkspaceLoadingMessage =>
      'Your workspace is still loading. Try again in a moment.';

  @override
  String get tyreReplaceAssetLabel => 'Asset';

  @override
  String get tyreReplaceAssetHint => 'Type or scan the asset number';

  @override
  String tyreReplaceMasterFleetNumber(String fleetNo) {
    return 'Fleet $fleetNo';
  }

  @override
  String get tyreReplaceSiteLabel => 'Site';

  @override
  String get tyreReplaceSiteHint => 'Where the tyre was replaced';

  @override
  String get tyreReplaceSiteHelp =>
      'Filled in automatically from the fleet record. Change it if this replacement happened at a different site.';

  @override
  String get tyreReplacePositionLabel => 'Position';

  @override
  String get tyreReplacePositionHint =>
      'Tap a position for this vehicle, or type your own below.';

  @override
  String get tyreReplacePositionInputLabel => 'Position code';

  @override
  String get tyreReplaceBrandLabel => 'Brand';

  @override
  String get tyreReplaceBrandHint => 'Optional';

  @override
  String get tyreReplaceSizeLabel => 'Size';

  @override
  String get tyreReplaceSizeHint => 'e.g. 315/80R22.5';

  @override
  String get tyreReplaceSerialLabel => 'Serial number';

  @override
  String get tyreReplaceSerialHint => 'Optional';

  @override
  String get tyreReplaceCostLabel => 'Cost';

  @override
  String get tyreReplaceCostHint => 'Optional';

  @override
  String get tyreReplaceOdometerLabel => 'Odometer (km)';

  @override
  String get tyreReplaceOdometerHint => 'Optional';

  @override
  String get tyreReplaceTreadLabel => 'Tread depth (mm)';

  @override
  String get tyreReplaceTreadHint => 'Optional';

  @override
  String get tyreReplaceReasonLabel => 'Reason for removal';

  @override
  String get tyreReplaceReasonHint => 'Optional - why the old tyre came off';

  @override
  String get tyreReplacePhotosLabel => 'Photos';

  @override
  String get tyreReplaceAddPhoto => 'Add photo';

  @override
  String get tyreReplacePhotoCamera => 'Camera';

  @override
  String get tyreReplacePhotoGallery => 'Gallery';

  @override
  String get tyreReplaceSaveAction => 'Save Tyre Replacement';

  @override
  String get tyreReplaceAssetRequiredTitle => 'Asset needed';

  @override
  String get tyreReplaceAssetRequiredMessage =>
      'Enter the asset before saving.';

  @override
  String get tyreReplacePositionRequiredTitle => 'Position needed';

  @override
  String get tyreReplacePositionRequiredMessage =>
      'Choose or type a position before saving.';

  @override
  String get tyreReplaceSavedTitle => 'Tyre replacement saved';

  @override
  String get tyreReplaceSavedMessage => 'It will sync automatically.';

  @override
  String get tyreReplaceAddAnotherAction => 'Add another';

  @override
  String get tyreReplaceDoneAction => 'Done';

  @override
  String get tyreReplaceSaveFailedTitle =>
      'Could not save the tyre replacement';

  @override
  String get tyreReplaceTryAgainFallback => 'Something went wrong. Try again.';

  @override
  String get tyreDiagramModeLayout => 'Layout view';

  @override
  String get tyreDiagramModeList => 'List view';

  @override
  String get tyreDiagramStatTotal => 'Total tyres';

  @override
  String get tyreDiagramStatOk => 'OK';

  @override
  String get tyreDiagramStatMonitor => 'Monitor';

  @override
  String get tyreDiagramStatCritical => 'Critical';

  @override
  String tyreDiagramStatUnrecordedCaption(int count) {
    return '$count not yet recorded';
  }

  @override
  String tyreDiagramListPressureValue(String value) {
    return '$value psi';
  }

  @override
  String tyreDiagramListTreadValue(String value) {
    return '$value mm';
  }

  @override
  String get tyreDiagramListNotRecorded => 'Not recorded';

  @override
  String get tyreDiagramListEmptyTitle => 'Nothing recorded yet';

  @override
  String get tyreDiagramListEmptyMessage =>
      'Switch to Layout view and tap a tyre to record its condition.';

  @override
  String get tyreDetailTitle => 'Tyre detail';

  @override
  String get tyreDetailStatTread => 'Tread depth';

  @override
  String get tyreDetailStatPressure => 'Pressure';

  @override
  String get tyreDetailStatTemperature => 'Temperature';

  @override
  String get tyreDetailFieldNotRecorded => 'Not recorded';

  @override
  String get tyreDetailNotRecordedCaption => 'Not recorded for this inspection';

  @override
  String get tyreDetailSectionOverview => 'Overview';

  @override
  String get tyreDetailSectionAdditionalInfo => 'Additional info';

  @override
  String get tyreDetailBrandLabel => 'Brand / pattern';

  @override
  String get tyreDetailSizeLabel => 'Size';

  @override
  String get tyreDetailInstalledKmLabel => 'Installed at';

  @override
  String get tyreDetailRunningKmLabel => 'Running distance';

  @override
  String get tyreDetailAssetLabel => 'Asset';

  @override
  String get tyreDetailSiteLabel => 'Site';

  @override
  String get tyreDetailTakeActionButton => 'Take action';

  @override
  String get tyreDetailAddDetailsButton => 'Add details';

  @override
  String get tyreDetailEditDetailsButton => 'Edit details';

  @override
  String get tyreDetailRemainingKmLabel => 'Remaining life';

  @override
  String get tyreDetailRemainingKmCaption => 'Fleet life projection';

  @override
  String get tyreDetailRemainingKmUnavailable => 'No measured life projection';

  @override
  String get tyreDetailNoEvidenceMessage =>
      'Nobody has recorded anything for this wheel yet.';

  @override
  String get takeActionTitle => 'Take action';

  @override
  String get takeActionReplaceTyre => 'Replace tyre';

  @override
  String get takeActionReplaceTyreSubtitle =>
      'Record the new tyre fitted to this wheel';

  @override
  String get takeActionReportDefect => 'Repair (Puncture / Damage)';

  @override
  String get takeActionReportDefectSubtitle =>
      'File a repair job for this tyre';

  @override
  String get takeActionAdjustReading => 'Adjust reading';

  @override
  String get takeActionAdjustReadingSubtitle =>
      'Update pressure, tread depth or condition';

  @override
  String get takeActionAdjustReadingUnavailableCaption =>
      'Only available while filling in this inspection';

  @override
  String get takeActionRotateTyre => 'Rotate tyre';

  @override
  String get takeActionRemoveTyre => 'Remove tyre';

  @override
  String get takeActionSendToRetread => 'Send to retread';

  @override
  String get takeActionMarkAsSpare => 'Mark as spare';

  @override
  String get takeActionComingSoonCaption => 'Not available in this build yet';

  @override
  String get reportDefectTitle => 'Report a defect';

  @override
  String get reportDefectTitleFieldLabel => 'Title';

  @override
  String get reportDefectTitleFieldHint => 'e.g. Puncture on outer rear tyre';

  @override
  String get reportDefectDescriptionLabel => 'Description';

  @override
  String get reportDefectDescriptionHint => 'What is wrong with this tyre?';

  @override
  String get reportDefectDamageReasonLabel => 'Damage reason';

  @override
  String get reportDefectDamageReasonHint => 'Optional';

  @override
  String get reportDefectPriorityLabel => 'Priority';

  @override
  String get reportDefectSubmitAction => 'Submit repair request';

  @override
  String get reportDefectTitleRequiredTitle => 'Title needed';

  @override
  String get reportDefectTitleRequiredMessage =>
      'Add a short title before saving.';

  @override
  String get reportDefectSavedTitle => 'Repair request saved';

  @override
  String get reportDefectSavedMessage => 'It will sync automatically.';

  @override
  String get reportDefectSaveFailedTitle => 'Could not save the repair request';

  @override
  String get damageReasonPuncture => 'Puncture';

  @override
  String get damageReasonSidewall => 'Sidewall damage';

  @override
  String get damageReasonTreadWear => 'Tread wear';

  @override
  String get damageReasonBlowout => 'Blowout';

  @override
  String get damageReasonImpact => 'Impact damage';

  @override
  String get damageReasonOther => 'Other';

  @override
  String get globalSearchTitle => 'Search';

  @override
  String get globalSearchSubtitle =>
      'Find an asset, tyre, work order or inspection';

  @override
  String get globalSearchPlaceholder =>
      'Asset, registration, chassis, fleet no, serial, work order...';

  @override
  String get globalSearchHelp =>
      'Matches asset number, registration, chassis number, fleet number, tyre serial, work order number or inspection reference.';

  @override
  String get globalSearchSearching => 'Searching...';

  @override
  String get globalSearchIdleTitle => 'Search across your fleet';

  @override
  String get globalSearchIdleMessage =>
      'Type an asset number, registration, chassis number, fleet number, tyre serial, work order number or inspection reference to search everything at once.';

  @override
  String get globalSearchEmptyTitle => 'No matches found';

  @override
  String get globalSearchEmptyMessage =>
      'Nothing matched that term across assets, tyres, work orders or inspections. Check the spelling and try again.';

  @override
  String get globalSearchRecentSectionTitle => 'Recent searches';

  @override
  String globalSearchResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results',
      one: '1 result',
      zero: 'No results',
    );
    return '$_temp0';
  }

  @override
  String get globalSearchSectionAssets => 'Assets';

  @override
  String get globalSearchSectionTyres => 'Tyres';

  @override
  String get globalSearchSectionWorkOrders => 'Work orders';

  @override
  String get globalSearchSectionInspections => 'Inspections';

  @override
  String get globalSearchSourceFailedNotice =>
      'Some results could not be checked right now. Pull to refresh or try again.';

  @override
  String get loginAppSubtitle => 'Inspector App';

  @override
  String get loginTagline => 'Fleet · Workshop · Inspections · Tyres · Safety';

  @override
  String get loginCardTitle => 'Sign In';

  @override
  String get loginCardSubtitle => 'Use your email, username, or Employee ID';

  @override
  String get loginIdentifierLabel => 'Employee ID or email';

  @override
  String get loginIdentifierPlaceholder => 'Enter email, username, or ID';

  @override
  String get loginPasswordLabel => 'Password';

  @override
  String get loginPasswordPlaceholder => 'Enter password';

  @override
  String get loginShowPassword => 'Show password';

  @override
  String get loginHidePassword => 'Hide password';

  @override
  String get loginErrorRequired => 'Please enter your login and password.';

  @override
  String loginErrorLocked(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Too many failed attempts. Try again in $minutes minutes.',
      one: 'Too many failed attempts. Try again in 1 minute.',
    );
    return '$_temp0';
  }

  @override
  String get loginOperationsTitle => 'One platform for every PMV asset';

  @override
  String get loginWelcomeTitle => 'Welcome back';

  @override
  String get loginWelcomeSubtitle =>
      'Access your assigned fleet, workshop and field tasks';

  @override
  String get loginSelectCountryTitle => 'Select your country';

  @override
  String get loginSelectCountrySubtitle =>
      'Choose the country for your assigned operations.';

  @override
  String get loginChangeCountryAction => 'Change country';

  @override
  String get loginCountrySaudiArabia => 'Saudi Arabia';

  @override
  String get loginCountryUnitedArabEmirates => 'United Arab Emirates';

  @override
  String get loginCountryEgypt => 'Egypt';

  @override
  String get loginCountrySelectorSemantics => 'Country selector';

  @override
  String loginSelectedCountrySemantics(String country) {
    return 'Selected country: $country';
  }

  @override
  String get loginScopeFleetAssets => 'Fleet & assets';

  @override
  String get loginScopeInspectionsChecklists => 'Inspections & checklists';

  @override
  String get loginScopeMaintenanceWorkshop => 'Maintenance & workshop';

  @override
  String get loginSecurityCopyCatalog =>
      'secure=Secure company workspace · %country%~forgot=Forgot password?~access=Need access? Contact your administrator~or=or~biometric=Use device biometrics~authorized=Sign in with the account your company gave you~audited=Activity is audited~version=Version %version%~biometricReason=Confirm your identity to sign in to Tyre Pulse~biometricUnavailable=Device biometrics are unavailable or not enrolled.~biometricLocked=Device biometrics are temporarily locked. Use your password.~biometricFailed=Device verification could not be completed.~credentialsRequired=Enter your email or employee ID and password before using device biometrics.~helpTitle=Sign-in help~forgotHelp=Password resets are managed by your Tyre Pulse administrator. Contact your administrator to restore access.~accessHelp=Your Tyre Pulse administrator manages mobile access and account approval.';

  @override
  String get profileNavTitle => 'Profile';

  @override
  String get profileRoleLabel => 'Role';

  @override
  String get profileSuperAdminBadge => 'Platform administrator';

  @override
  String get accidentReportCaptureSubtitle => 'Private evidence capture';

  @override
  String get accidentSubmitUnavailable =>
      'Submission is unavailable until the protected sync pipeline guarantees every private evidence photo is uploaded before the accident row. Captured photos remain on this device.';

  @override
  String get accidentOverviewAppBarTitle => 'Accident';

  @override
  String get accidentCaseAppBarTitle => 'Case Details';

  @override
  String get accidentViewCaseDetailsAction => 'View Case Details';

  @override
  String get accidentUpdateCaseAction => 'Update Case';

  @override
  String get accidentReportedOnLabel => 'Reported on';

  @override
  String get accidentProgressSection => 'Progress';

  @override
  String get accidentDueDateLabel => 'Due Date';

  @override
  String get accidentCaseInfoSection => 'Case Info';

  @override
  String get accidentCaseAssetLabel => 'Asset';

  @override
  String get accidentCaseLocationLabel => 'Location';

  @override
  String get accidentCaseReportedByLabel => 'Reported By';

  @override
  String get tasksCopyCatalog =>
      'title=My Work~today=Today~assignedTab=Assigned~dueToday=Due today~inProgress=In Progress~completed=Completed~urgent=Urgent~upcoming=Upcoming~open=open~emptyTitle=No tasks~emptyMessage=No work matches this view.~loadError=My work could not be loaded right now.~due=Due~assigned=Assigned to~unassigned=Unassigned~normal=Normal~overdue=Overdue~details=Task details~description=Description~site=Site~asset=Asset~priority=Priority~status=Status~view=View~reportIssue=Report an issue~retry=Retry~wfTitle=Company assignments~wfLoadError=Could not load assigned work.~wfEmpty=No company assignments recorded.~wfOffline=Offline cached assignments. Status changes require a connection.~wfSiteUnspecified=Site unspecified~wfAcknowledge=Acknowledge~wfStart=Start~wfSubmit=Submit~wfRefresh=Refresh~wfRejected=The server did not accept this update. The assignment may have moved on or been closed. Refresh to see its current status.~wfConflict=This assignment changed or is no longer yours. Refresh and try again.~wfDenied=You are not allowed to change this assignment.~wfNetwork=No connection. The update was not sent. Try again when you are online.~wfS_assigned=Assigned~wfS_acknowledged=Acknowledged~wfS_in_progress=In progress~wfS_blocked=Blocked~wfS_submitted=Submitted~wfS_verified=Verified~wfS_cancelled=Cancelled~wfP_low=Low~wfP_normal=Normal~wfP_high=High~wfP_critical=Critical';

  @override
  String get alertsCopyCatalog =>
      'title=Tyre Alerts~all=All~critical=Critical~warnings=Warnings~info=Info~flagged=flagged~criticalCount=critical~emptyTitle=No active alerts~emptyFilter=No alerts match this filter.~loadError=Could not load alerts. Pull down to retry.~unknownAsset=Unknown asset~pressureLow=Tyre pressure is low~treadLow=Tread depth is low~position=Position~serial=Serial~tread=Tread~retry=Retry~acknowledge=Acknowledge~ackTitle=Acknowledge alert~ackBody=Mark this alert as reviewed? It will be removed from the list.~ackFailed=Could not acknowledge. Please try again.~cancel=Cancel';

  @override
  String get alertsEmptyMessage =>
      'Pressure and tread alerts appear here as soon as one is raised.';

  @override
  String get notificationInboxCopyCatalog =>
      'title=Notifications~markAll=Mark all read~fallbackTitle=Notification~emptyTitle=You\'re all caught up~emptyBody=Assignments, approvals and operational updates will appear here.~loadFailed=Could not load notifications. Pull down to retry.~markFailed=Could not mark this notification as read.~markAllFailed=Could not mark all notifications as read.~justNow=Just now~minutesAgo=%count%m ago~hoursAgo=%count%h ago~daysAgo=%count%d ago~messageUnavailable=This message is no longer available or was not sent to your account.';

  @override
  String get reportIssueCopyCatalog =>
      'title=Report an issue~problem=What is wrong?~problemHint=Briefly describe the issue~priority=Priority~low=Low~medium=Medium~high=High~critical=Critical~site=Site~siteHint=Where the issue was found~asset=Asset~assetHint=Asset number~due=Due in~noDate=No date~threeDays=3 days~oneWeek=1 week~twoWeeks=2 weeks~details=Description~detailsHint=Add symptoms, exact location and any immediate action taken~photos=Evidence~optional=(optional)~addPhoto=Add photo~camera=Camera~gallery=From gallery~photoFailed=The photo could not be added.~submit=Submit issue~titleRequired=Enter what is wrong before saving.~workspaceUnavailable=Your workspace is still loading. Try again in a moment.~savedTitle=Issue saved~savedBody=The issue is in My Work and will sync automatically.~stay=Stay here~viewTasks=View My Work~saveFailed=The issue could not be saved. Try again.~category=Issue category~mechanical=Mechanical~electrical=Electrical~hydraulic=Hydraulic~tyre=Tyre~body=Body~washing=Washing~safety=Safety~other=Other~operation=Can the asset operate safely?~yes=Yes~restricted=Restricted~no=No~restriction=Operating restriction~saveDraft=Save draft~draftSaved=Draft saved~createWorkOrder=Create work order after supervisor review~notifyTeam=Will notify Fleet Supervisor and Workshop team';

  @override
  String get rcaCopyCatalog =>
      'title=Root Cause Analysis~records=records~newRecord=New RCA~none=No RCA records~noneBody=Completed root-cause records will appear here.~unknown=Unknown asset~asset=Asset~serial=Tyre serial~brand=Brand~site=Site~km=Kilometres at failure~factors=Contributing factors~rootCause=Root cause~photos=Evidence photos~photo=Photo~addPhoto=Add photo~camera=Camera~gallery=Gallery~photoFailed=The photo could not be added.~save=Save RCA~missingCause=Enter the root cause before saving.~invalidKm=Enter a valid kilometre reading.~loadFailed=The RCA records could not be loaded.~saveFailed=The RCA could not be saved. Try again.';

  @override
  String get pmCopyCatalog =>
      'title=Maintenance Control Center~subtitle=Control today\'s maintenance workload~createWorkOrder=Create work order~pmDue=PM due~priorityQueue=Priority work queue~viewAll=View all~allWorkOrders=View all work orders~quickAccess=Quick access~workOrders=Work orders~workOrdersHint=Create & manage~pmSchedule=PM schedule~pmScheduleHint=Plan & track PM~inspections=Inspections~inspectionsHint=Check & report~parts=Parts~partsHint=Stock & requests~tyres=Tyres~tyresHint=Records, rotation & replacements~overdue=Overdue~dueSoon=Due soon~active=Active plans~due=Due now~all=All plans~empty=No maintenance plans~emptyDue=No preventive maintenance is due in the next 14 days.~emptyAll=No active preventive maintenance plans are available.~plan=Maintenance plan~daysOverdue=days overdue~daysLeft=days left~noDate=No due date~record=Record service~meter=Meter reading~performedBy=Performed by~workshop=Workshop~partsCost=Parts cost~labourCost=Labour cost~outcome=Outcome~findings=Findings~completed=Completed~partial=Partially completed~deferred=Deferred~failed=Failed~save=Save service~invalidNumber=Enter valid numeric values.~loadFailed=The maintenance plans could not be loaded.~saveFailed=The service record could not be saved. Try again.~openBreakdowns=Open breakdowns~activeWorkOrders=Active work orders~breakdown=Breakdown~workOrder=Work order~dueToday=Due today~since=Since~opened=Opened~queueEmpty=Nothing needs attention~woLoadFailed=Open work orders could not be loaded.~retry=Retry~countFailed=This count could not be loaded. Tap to retry.~saveMeterBelow=The meter reading is lower than the last recorded reading. Check it and try again.~saveNotAllowed=Your account cannot record a service on this plan (it needs the Admin, Manager or Director role in the plan\'s workspace).';

  @override
  String get stockCountCopyCatalog =>
      'title=Stock Count~items=Items~reorder=Need reorder~notToday=Not counted~search=Search description or site~all=All~low=Low stock~stale=Not counted today~empty=No stock items~emptyBody=No stock records match these filters.~count=Count~stockItem=Stock item~physicalCount=Physical count~reason=Reason (optional)~cancel=Cancel~save=Save count~invalid=Enter a count of zero or more.~offlineSaved=Count saved offline and queued for sync.~saveFailed=The stock count could not be saved.~loadFailed=Stock records could not be loaded.~Critical=Critical~Low=Low~OK=OK~onHand=on hand~add=Add stock~addTitle=Add stock~size=Tyre size~description=Description (optional)~site=Location (site)~quantity=Quantity~minLevel=Minimum level~criticalLevel=Critical level~sizeRequired=Enter a tyre size for this stock.~siteRequired=Enter a location (site) for this stock.~addFailed=Could not add stock. Please try again.~increase=Increase~decrease=Decrease~myCounts=My counts~transfers=Transfers~needsApproval=A count difference needs approval. Use Count to record what is on the shelf; an approver posts the change.~countNote=Your count is recorded for review. The stock balance changes only when an approver posts the difference.~countRecorded=Count recorded for review.~countSavedOnPhone=Count saved on this phone. It is sent when the connection is back.~countNoPlace=This stock line has no store or country, so the count cannot be recorded.~countNeedsConnection=The first count in this store needs a connection to open a count session.~countRefused=The count was not accepted:~matches=Matches~notMatch=Doesn\'t match~matchesRecorded=Recorded: the shelf matches the system.~matchesSavedOnPhone=Saved on this phone: the shelf matches the system. It is sent when the connection is back.~genuineQuestion=Is the part genuine?~genuine=Genuine~notGenuine=Not genuine~genuineNote=Note on the part (optional)~countedToday=Counted today~bin=Bin~code=Code~offlineShowingLast=Offline - showing last loaded data~refreshFailedShowingLast=Could not refresh - showing last loaded data~movementsOffline=Movements cannot load while offline. They show when the connection is back.~refreshing=Refreshing~aftermarket=Aftermarket~unchecked=Unchecked~countedItem=Counted:~undo=Undo~countUndone=Count removed. Nothing was sent.~undoTooLate=Already sent, so it stays for review.~markMatches=Mark as matches~searchCodes=Search item, tyre size, serial or barcode~clearSearch=Clear search~scanCode=Scan a barcode or serial~lookingUpCode=Looking up serials and barcodes...~codeLookupOffline=Serial and barcode search needs a connection. Showing text matches only.~noCodeMatch=No stock line matches this search, tyre size, serial or barcode.~addNote=New stock is recorded for approval. The stock balance changes only after a reviewer identifies the item and an approver posts the quantity.~addRecorded=Recorded for approval. A reviewer identifies the item, then an approver posts the quantity to stock.~addSavedOnPhone=Saved on this phone for approval. It is sent when the connection is back.~addNoCountry=Pick one country before adding stock; a store belongs to one country.~addRefused=The new stock line was not accepted:';

  @override
  String get storeItemCopyCatalog =>
      'title=Store item~addPhoto=Add photo~camera=Take photo~gallery=Choose from photos~noPhoto=No photo yet~photoAdded=Photo added. Everyone in the company can see it.~photoNeedsConnection=Needs a connection. The photo was not saved; try again when online.~photoFailed=The photo could not be added.~photoUnavailable=Could not load photo~companySku=Company SKU~itemCode=ERP code~brand=Brand~noBrand=No brand recorded~category=Category~pendingApproval=Pending approval~verified=Verified~notLinked=Not in the company catalogue yet~notLinkedBody=Part numbers, barcodes and photos are shared through the company catalogue. Propose this item and a reviewer links it.~propose=Propose to catalogue~proposeTitle=Propose to the company catalogue~proposeSent=Sent for review. A reviewer adds it to the catalogue and links this item.~description=Description~whereItIs=Where it is~bin=Bin~noBin=No bin recorded~total=Total~reserved=Reserved~available=Available~onHand=On hand~condition=Condition~partNumbers=Part numbers~noPartNumbers=No part numbers yet~addPartNumber=Add part number~partNumber=Part number~manufacturer=Manufacturer (optional)~partNumberSent=Part number sent for approval. Once approved everyone in the company sees it.~barcodes=Barcodes and other numbers~noBarcodes=No barcodes yet~addBarcode=Add barcode~barcode=Barcode or number~numberType=Type~typeBarcode=Barcode~typeOem=OEM part number~typeAlternative=Other number~scan=Scan~barcodeSent=Sent for approval. It is added once a reviewer approves it.~setBrand=Correct brand~brandSent=Brand change sent for approval.~reason=Reason~reasonRequired=Give a short reason (at least 3 letters).~searchBrand=Search brands~newBrand=Add new brand~newBrandName=New brand name~brandRequired=Pick or type a brand.~partNumberRequired=Type the part number.~valueRequired=Type the number.~descriptionRequired=Type a description.~send=Send~cancel=Cancel~needsConnection=Needs a connection. Nothing was sent; try again when online.~failed=Not sent:~moveBin=Move to another bin~pendingChanges=Waiting for approval~recent=Recent movements~loadFailed=Could not load this item.~brandsFailed=Could not load the brand list. You can still type a new brand.~defaultReason=Added from the store~unit=Unit~levelsReceive=Levels and receive stock~incoming=On order and on the way~incomingNone=Nothing on order or on the way.~incomingOffline=No connection. Orders and transfers show when you are back online.~incomingFailed=Orders and transfers could not be loaded.~retry=Retry~onOrder=On order~onTheWay=On the way~nextArrival=Next expected~ordered=Ordered~expected=Expected~overdue=Late~noExpectedDate=No expected date recorded~dispatched=Sent~noExpectedArrival=No expected arrival recorded~fromTo=%a to %b~fitsVehicle=Fits vehicle~neededAt=Needed at';

  @override
  String get calendarCopyCatalog =>
      'title=Today\'s field plan~scheduled=scheduled~overdue=Overdue~today=Due today~week=This week~later=Later~inspection=Inspection~maintenance=Maintenance~task=Corrective task~empty=Nothing scheduled~emptyBody=Upcoming inspections, maintenance and corrective tasks will appear here.~loadFailed=The schedule could not be loaded.';

  @override
  String get managementCopyCatalog =>
      'overviewTitle=Fleet Overview~analyticsTitle=Fleet Analytics~reportsTitle=Financial report~reportsSubtitle=Live executive cost and performance~teamTitle=Team~last=Last~days=days~days30=30 days~days90=90 days~year1=1 year~allSites=All sites~tyres=Tyres~vehicles=Vehicles~critical=Critical~openActions=Open actions~highRisk=High risk~inspections30=Inspections (last 30 days)~tyreSpend=Tyre spend~risk=Risk distribution~sites=Top sites~brands=Top brands~analyticsFailed=Analytics could not be loaded.~reportsFailed=Report data could not be loaded.~reportUnavailable=Live report unavailable~reportUnavailableBody=The authoritative server snapshot is not available. No figures were fabricated.~retry=Retry~generated=Generated~costPerformance=Cost and performance~fleet=Fleet~tyre_spend=Tyre spend~accidents=Accidents~open_accidents=Open accidents~claims_claimed=Claims submitted~claims_recovered=Claims recovered~inspections=Inspections~work_orders_open=Open work orders~tyre_cost=Tyre cost~maintenance_cost=Maintenance cost~total_cost=Total cost~km=Kilometres~engine_hours=Engine hours~m3=Production m3~cost_per_km=Cost per km~cost_per_hour=Cost per hour~cost_per_m3=Cost per m3~tyre_cpk=Tyre CPK~severity=Accident severity~accidents_by_site=Accidents by site~tyres_by_site=Tyres by site~claim_status=Claim status~members=members~manage=Manage team~active=Active~pending=Pending~teamSearch=Search name, role or site~noMembers=No team members~trySearch=Try a different search.~teamFailed=The team directory could not be loaded.';

  @override
  String get profileSignOutConfirmTitle => 'Sign out?';

  @override
  String get profileSignOutConfirmMessage =>
      'You will need to sign in again to continue working. Anything already saved on this device stays saved.';

  @override
  String get accidentCopyCatalog =>
      'loadFailed=The accident record could not be loaded. Try again.~notRecorded=Not recorded~dashboardTitle=Accident command centre~dashboardSubtitle=Live register • permission-scoped~reportAction=Report accident~reportShort=Report~loadingRegister=Loading accident register…~dashboardEyebrow=Accident register~dashboardHeroTitle=Every case, one accountable trail~dashboardHeroMessage=Fleet, insurance, workshop, QC, handover and recovery remain visible without invented KPIs.~searchHint=Search asset, reference, site or location~allCases=All cases~reportedByMe=Reported by me~anyStatus=Any status~open=Open~closed=Closed~noMatches=No matching cases~noMatchesMessage=Change the filters or create a new accident report.~loadMore=Load more cases~loading=Loading…~detailTitle=Accident detail~loadingFacts=Loading case facts…~notFound=Accident not found~notFoundMessage=This record is outside your access scope or no longer exists.~openFlow=Open accountable case flow~incidentFacts=Incident facts~incidentFactsHint=Reporter evidence and vehicle identity~liability=Liability & payment~liabilityHint=Who was at fault, liable and expected to pay~insurance=Insurance & recovery~insuranceHint=Claim and recovery remain distinct from closure~workshopRelease=Workshop & release~workshopReleaseHint=Assessment, repair, QC and vehicle return~closure=Closure controls~closureHint=Legacy approval and modern case status remain separate~vehicleType=Vehicle type~plate=Plate / fleet number~type=Accident type~severity=Severity~reporter=Reporter~evidenceFiles=Evidence files~description=Description~damage=Damage~fault=Fault status~responsible=Responsible party~liable=Liable party~payer=Payer~insurer=Insurer~policy=Policy~claimNo=Claim number~claimStatus=Claim status~claimed=Claimed amount~approved=Approved amount~recoveryStatus=Recovery status~recovered=Recovered amount~repairType=Repair type~workshop=Workshop~repairCost=Repair cost~expectedRelease=Expected release~actualRelease=Actual release~nextAction=Next action~workflowStage=Workflow stage~caseStatus=Case status~closureRequest=Closure request~closureLevel=Closure level~caseTitle=Case accountability~caseId=Case ID~incidentDateLabel=Incident date~damageMapTitle=Damage map~damageMapHint=Tap a zone to mark damage~damageMapZonesLabel=zone(s) marked~damageMapNoneMarked=No zones marked yet~damageViewFront=Front~damageViewRear=Rear~damageViewLeft=Left side~damageViewRight=Right side~damageViewTop=Top~zoneFrontBumper=Front bumper~zoneHood=Hood~zoneWindshield=Windshield~zoneLeftHeadlight=Left headlight~zoneRightHeadlight=Right headlight~zoneRearBumper=Rear bumper~zoneTailgate=Tailgate~zoneRearWindshield=Rear glass~zoneLeftTailLight=Left tail light~zoneRightTailLight=Right tail light~zoneFrontFender=Front fender~zoneFrontDoor=Front door~zoneRearDoor=Rear door~zoneRearFender=Rear fender~zoneMirror=Side mirror~zoneRoof=Roof~damageMarkSeverityLabel=Severity~damageMarkNoteLabel=Note (optional)~damageMarkSave=Save mark~damageMarkRemove=Remove mark~loadingWorkstreams=Loading case workstreams…~caseNotFound=Case not found~caseNotFoundMessage=This accident is outside your permission scope or no longer exists.~endToEnd=End-to-end case flow~notActivated=Case workflow not activated~notActivatedMessage=The incident exists, but the workstream model is not provisioned. No progress was inferred.~noWorkstreams=No workstreams assigned~noWorkstreamsMessage=The case model is available, but this accident has no routed workstreams yet.~timeline=Accountable timeline~timelineHint=Read-only truth from the case workstream ledger~boundary=Control boundary~boundaryHint=Actions are intentionally not fabricated~boundaryMessage=Insurance, assessment, repair, QC, handover, closure and recovery decisions require verified server actions. This view offers no unsafe direct edits.~done=Done~inProgress=In progress~pending=Pending~notRequired=Not required~reason=Reason~wsIncident=Incident & evidence~wsFleet=Fleet validation~wsLiability=Liability & safety~wsInsurance=Insurance claim~wsAssessment=Workshop assessment~wsRepair=Repair execution~wsQc=Workshop QC~wsHandover=Vehicle handover~wsFinance=Recovery & finance~wsCorrective=Corrective actions~selectAsset=Select fleet asset~changeAsset=Change fleet asset~assetSearch=Asset, fleet number, plate or model~unrecordedAsset=Unrecorded asset~photoFailed=The evidence photo could not be saved. Try again.~workspaceLoading=Your workspace is still loading. Try again.~required=Asset, site, description and at least one evidence photo are required.~fieldsDropped=The report could not preserve every field. Nothing was presented as submitted.~saveFailed=The report could not be saved on this device. Try again.~saved=Report saved~savedTitle=Accident report saved safely~savedMessage=The report and evidence are in the device sync queue and will upload under the active workspace.~backRegister=Back to accident register~reportTitle=Report an accident~reportSubtitle=Offline-safe evidence capture~firstResponse=First response~captureFacts=Capture facts at the scene~captureFactsMessage=Select the asset first so PMV master data can fill its site and identity. At least one evidence photo is mandatory.~assetLocation=1. Asset & location~assetLocationHint=Fleet master is authoritative when available~fleetUnavailable=Fleet lookup is unavailable. Manual entry remains available.~assetNo=Asset number~site=Site~exactLocation=Exact incident location~classification=2. Classification~classificationHint=Initial field classification can be reviewed later~minor=Minor~moderate=Moderate~severe=Severe~fatal=Fatal~collision=Collision~rollover=Rollover~propertyDamage=Property damage~other=Other~whatHappened=What happened?~notes=Immediate notes~evidence=3. Evidence~evidenceAttached=evidence photo(s) attached • minimum 1~camera=Camera~gallery=Gallery~evidencePhoto=Evidence photo~removePhoto=Remove photo~saveReport=Save accident report';

  @override
  String get washEvidenceTitle => 'Checklist and chemicals';

  @override
  String get washEnteredByLabel => 'Entered by';

  @override
  String get washChemicalUseLabel => 'Chemicals used';

  @override
  String get washNotRecorded => 'Not recorded';

  @override
  String get washNoChemical => 'No chemical used';

  @override
  String get washChemicalUsed => 'Chemical used';

  @override
  String get washProductName => 'Product name';

  @override
  String get washManufacturer => 'Manufacturer';

  @override
  String get washQuantity => 'Quantity and unit';

  @override
  String get washDilution => 'Dilution used (per product label)';

  @override
  String get washAddProduct => 'Add product';

  @override
  String get washRemoveProduct => 'Remove product';

  @override
  String get washChecklistTitle => 'Wash checklist';

  @override
  String get washCheckExterior => 'Exterior surfaces';

  @override
  String get washCheckGlass => 'Windows, mirrors and lights';

  @override
  String get washCheckWheels => 'Wheels and wheel arches';

  @override
  String get washCheckCab => 'Cab interior';

  @override
  String get washCheckRinse => 'Final rinse and visible residue';

  @override
  String get washNotChecked => 'Not checked';

  @override
  String get washChecked => 'Checked';

  @override
  String get washIssueFound => 'Issue found';

  @override
  String get washNotApplicable => 'Not applicable';

  @override
  String get washEvidenceRequired =>
      'Enter product names and describe any checklist issues.';

  @override
  String get washViewRecord => 'View wash record';

  @override
  String get washReceivedAt => 'Received at';

  @override
  String get washSearchHistory => 'Search vehicle, person or site';

  @override
  String get washMyEntries => 'My entries';

  @override
  String get washAllEntries => 'All entries';

  @override
  String get washSavedOnDevice =>
      'Saved on this device. Upload status is available in Sync.';

  @override
  String get washHistoryLimit =>
      'History is too large to load completely. Use the web report.';

  @override
  String get workshopCopyCatalog =>
      'title=My Jobs~onDuty=On duty~offDuty=Off duty~checkIn=Check In~checkOut=Check Out~checkInHint=Check in for your shift before recording work.~myJobs=My jobs~emptyTitle=No open jobs~emptyMessage=No open job is assigned to you right now.~loadError=Your jobs could not be loaded right now.~selectJobTitle=Select a job~selectJobMsg=Pick one of your jobs first.~checkInFirstTitle=Check in first~selectTaskTitle=Select a task~selectTaskMsg=Pick the task you are working on first.~tasks=Tasks~confirmTitle=Complete task?~confirmMsg=This records the task as complete and sends it for inspection.~cancel=Cancel~noteHint=Add a note (optional)~record=Record~queued=Saved on this device. It will sync automatically.~saveFailed=The activity could not be saved on this device. Try again.~todayTitle=My productivity today~productive=Productive~blocked=Blocked~unassigned=Unassigned~breakTime=Break~completed=Tasks completed~due=Due~ok=OK~a_start_job=Start Job~a_pause_job=Pause Job~a_resume_job=Resume Job~a_complete_task=Complete Task~a_request_parts=Request Parts~a_request_assistance=Request Assistance~a_waiting_approval=Waiting for Approval~a_waiting_vehicle=Waiting for Vehicle~a_waiting_tools=Waiting for Tools~a_start_break=Start Break~a_end_break=End Break~a_report_problem=Report Problem~s_working=Working~s_available=Available~s_waiting_parts=Waiting for Parts~s_waiting_approval=Waiting for Approval~s_waiting_tools=Waiting for Tools~s_waiting_vehicle=Waiting for Vehicle~s_on_break=On Break~s_training=Training~s_awaiting_inspection=Awaiting Inspection~s_off_duty=Off Duty~s_absent=Absent~photoLabel=Photo (optional)~takePhoto=Camera~pickPhoto=Gallery~removePhoto=Remove photo~photoLimit=Up to 3 photos~photoNotAttached=Recorded. The photo could not be attached without a connection.~c_whatDone=What was done~c_parts=Parts used~c_meters=Meter readings~c_km=Odometer (km)~c_hours=Hour meter~c_before=Before photos (optional)~c_after=After photos~c_signature=Your signature~returned=Returned by supervisor~waitingApproval=Waiting for supervisor approval~notAccepted=Not accepted:~c_queued=Saved on this phone. It is sent to the supervisor as soon as there is signal.~c_stateQueued=Queued on this phone~c_stateFailed=Failed, not sent~c_stateSynced=Sent, waiting for supervisor approval~jc_title=Jobs to check~jc_tabToCheck=To check~jc_tabReturned=Returned~jc_emptyToCheck=No finished job is waiting for you.~jc_emptyReturned=No returned job.~jc_loadError=The jobs could not be loaded.~jc_extra=Extra evidence~jc_waiting=Waiting for you~jc_by=Finished by~jc_returnReason=Returned because:~jc_noParts=No parts recorded~jc_noMeters=No meter reading~jc_photoUnavailable=Photo not available~jc_pass=Pass and close~jc_return=Return the job~jc_returnTitle=Why is it returned?~jc_returnHint=Tell them what still needs fixing~jc_returnSend=Return the job~jc_passed=Job passed and closed.~jc_returnedOk=Job returned. The data desk will reassign it.~jc_decideError=This could not be saved. Try again.~jc_signature=Technician\'s signature';

  @override
  String get homeTodaysWork => 'Today\'s work';

  @override
  String get homeAwaitingSignatureTag => 'Awaiting signature';

  @override
  String get homeResumeInspection => 'Resume inspection';

  @override
  String get homeTyreIssueNeedsAttention => 'Tyre issue needs attention';

  @override
  String get profileSectionWorkspace => 'Workspace';

  @override
  String get profileEmployeeIdLabel => 'Employee ID';

  @override
  String get profileLanguageLabel => 'App language';

  @override
  String get profileSectionDisplay => 'Language & display';

  @override
  String get profileThemeLabel => 'Theme';

  @override
  String get profileThemeLight => 'Light';

  @override
  String get profileThemeDark => 'Dark';

  @override
  String get profileThemeSystem => 'System default';

  @override
  String get profileSectionOffline => 'Offline & data';

  @override
  String get profileUnsyncedFooter =>
      'Unsynced drafts remain safely on this device';

  @override
  String get loginHeroTitle => 'Complete PMV Operations';

  @override
  String get loginSignInSubtitle => 'Sign in to your assigned operations';

  @override
  String get vehiclesInspectNow => 'Inspect now';

  @override
  String get inspectionPreviousTyre => 'Previous';

  @override
  String get inspectionNextTyre => 'Next';

  @override
  String get inspectionProgressTitle => 'Inspection progress';

  @override
  String inspectionPercentComplete(int percent) {
    return '$percent% complete';
  }

  @override
  String inspectionAxleNumber(int number) {
    return 'Axle $number';
  }

  @override
  String get inspectionTyresLabel => 'Tyres';

  @override
  String get inspectionScanAssetButton => 'Scan asset';

  @override
  String get inspectionSelectedAssetTitle => 'Selected asset';

  @override
  String get profileSyncUnknownFooter =>
      'Pending sync could not be checked. Unsynced work may still be on this device';

  @override
  String get homeRecentInspectionsTitle => 'Your recent inspections';

  @override
  String get homeAssetNotChecked => 'Not checked';

  @override
  String get homeNothingForRoleTitle => 'Nothing to check for your role';

  @override
  String get tyreActionRotateSubtitle =>
      'Record that this tyre was moved to another position';

  @override
  String get tyreActionRotateFromLabel => 'Current position';

  @override
  String get tyreActionRotateToLabel => 'New position';

  @override
  String get tyreActionRotateToHint => 'For example RHF1';

  @override
  String get tyreActionRotateNotesLabel => 'Notes (optional)';

  @override
  String get tyreActionRotateNotesHint =>
      'Anything the next fitter should know';

  @override
  String get tyreActionRotateOnlineNote =>
      'Needs a connection. Rotations are saved straight to the server.';

  @override
  String get tyreActionRotateSubmit => 'Record rotation';

  @override
  String get tyreActionRotateToRequiredTitle => 'New position needed';

  @override
  String get tyreActionRotateToRequiredMessage =>
      'Enter the position this tyre was moved to.';

  @override
  String get tyreActionRotateSamePositionMessage =>
      'The new position must be different from the current one.';

  @override
  String get tyreActionRotateSavedTitle => 'Rotation recorded';

  @override
  String get tyreActionRotateSavedMessage =>
      'The rotation is saved in this tyre\'s service history. It does not change the position shown in the tyre register.';

  @override
  String get tyreActionRotateFailedTitle => 'Rotation not saved';

  @override
  String get tyreActionRotateOfflineMessage =>
      'No connection. Rotations are saved online only, so this one was not recorded. Try again when you are connected.';

  @override
  String get tyreActionRotateFailedMessage =>
      'The rotation could not be saved. Try again.';

  @override
  String driverWsTerm(String term) {
    String _temp0 = intl.Intl.selectLogic(
      term,
      {
        'create_driver': 'Add verified driver',
        'link_account': 'Link login account',
        'assign_team': 'Assign team and vehicle',
        'create_fine': 'Issue traffic fine',
        'link_record': 'Link work record',
        'respond_fine': 'Review and sign',
        'review_fine': 'Review response / payment',
        'correct_fine': 'Correct fine',
        'reassign_fine': 'Reassign fine',
        'direct_payment': 'I will pay directly',
        'already_paid': 'Already paid',
        'dispute': 'Dispute / incorrect assignment',
        'company_recovery': 'Request company payment / recovery',
        'instalments': 'Request instalments',
        'approve': 'Approve request',
        'return': 'Return to driver',
        'payment': 'Record verified payment',
        'cancel': 'Cancel fine',
        'reopen': 'Reopen',
        'open': 'Open',
        'settled': 'Settled',
        'cancelled': 'Cancelled',
        'awaiting_response': 'Awaiting response',
        'submitted': 'Response submitted',
        'returned': 'Returned to driver',
        'approved': 'Approved',
        'driver_documents': 'Driver documents',
        'driver_training': 'Driver training',
        'driver_coaching': 'Driver coaching',
        'driver_safety_events': 'Driver safety events',
        'driver_expenses': 'Driver expenses',
        'tyre_records': 'Tyre records',
        'accidents': 'Accidents',
        'wo_tasks': 'Work order tasks',
        'checklist_submissions': 'Checklist submissions',
        'odometer_logs': 'Odometer readings',
        'wash_records': 'Wash records',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String driverWsRecordField(String field) {
    String _temp0 = intl.Intl.selectLogic(
      field,
      {
        'country': 'Country',
        'site': 'Site',
        'asset_no': 'Asset number',
        'driver_name': 'Driver name',
        'title': 'Title',
        'doc_type': 'Document type',
        'doc_number': 'Document number',
        'expiry_date': 'Expiry date',
        'course_name': 'Course name',
        'result': 'Result',
        'completed_date': 'Completed date',
        'coaching_status': 'Coaching status',
        'period': 'Period',
        'event_type': 'Event type',
        'severity': 'Severity',
        'event_at': 'Event time',
        'category': 'Category',
        'amount': 'Amount',
        'currency': 'Currency',
        'expense_date': 'Expense date',
        'status': 'Status',
        'incident_date': 'Incident date',
        'accident_type': 'Accident type',
        'due_date': 'Due date',
        'created_at': 'Created at',
        'reading_date': 'Reading date',
        'odometer_km': 'Odometer (km)',
        'wash_date': 'Wash date',
        'template_name': 'Checklist name',
        'approval_status': 'Approval status',
        'brand': 'Brand',
        'serial_no': 'Serial number',
        'issue_date': 'Issue date',
        'qty': 'Quantity',
        'cost_per_tyre': 'Cost per tyre',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String driverWsEvidenceKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'payment': 'Payment receipt',
        'supporting': 'Supporting photo',
        'notice': 'Official notice',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String get driverWsTitle => 'Driver workspace';

  @override
  String get driverWsEntrySubtitle =>
      'My fines, team assignments and verified work';

  @override
  String get driverWsLoadError =>
      'Workspace unavailable. Check connection, account linking and access, then refresh.';

  @override
  String get driverWsRefresh => 'Refresh';

  @override
  String get driverWsSignInRequired => 'Sign in to view your workspace.';

  @override
  String get driverWsOfflineNotice =>
      'Offline cached view. Connect and refresh before responding or reviewing.';

  @override
  String get driverWsTruncatedNotice =>
      'This view is incomplete because it reached the record limit. Export is disabled.';

  @override
  String get driverWsSearchDrivers => 'Search drivers';

  @override
  String get driverWsNoDrivers =>
      'No linked driver or assigned team is available. Ask an authorized manager to verify your account and assignment.';

  @override
  String get driverWsSharePdf => 'Share fine statement PDF';

  @override
  String get driverWsReportShareError =>
      'Report could not be shared. Try again.';

  @override
  String get driverWsTrafficFines => 'Traffic fines';

  @override
  String get driverWsNoFines => 'No fines recorded.';

  @override
  String get driverWsAssignmentHistory => 'Team and vehicle assignment history';

  @override
  String get driverWsNoAssignment => 'No assignment recorded.';

  @override
  String get driverWsAssignmentCurrent => 'Current';

  @override
  String get driverWsAssignmentPrevious => 'Previous';

  @override
  String get driverWsNoVehicle => 'No vehicle';

  @override
  String get driverWsNotAssigned => 'Not assigned';

  @override
  String get driverWsPresent => 'Present';

  @override
  String get driverWsAssignedWork => 'Assigned work';

  @override
  String get driverWsNotSupplied => 'Not supplied';

  @override
  String get driverWsVerifiedRecords => 'Verified work and driver records';

  @override
  String get driverWsUnmatchedNotice =>
      'Unmatched historical records require identity review before they appear here.';

  @override
  String get driverWsRecordUnavailable => 'Record no longer available';

  @override
  String get driverWsActivityHistory => 'Activity history';

  @override
  String get driverWsRecordedUser => 'Recorded user';

  @override
  String get driverWsPhotoError =>
      'Photo could not be attached. Your local photo has not been deleted.';

  @override
  String get driverWsAcknowledgeRespond => 'Acknowledge and respond';

  @override
  String get driverWsReviewPayment => 'Review / record payment';

  @override
  String get driverWsEvidenceOpenError => 'Evidence could not be opened.';

  @override
  String get driverWsAttachReceipt => 'Attach receipt photo';

  @override
  String get driverWsAttachSupporting => 'Attach supporting photo';

  @override
  String get driverWsAttachNotice => 'Attach official notice photo';

  @override
  String get driverWsSignatureUnavailable => 'Signature unavailable.';

  @override
  String get driverWsViewSignature => 'View signed acknowledgment';

  @override
  String get driverWsSignatureDisplayError =>
      'Signature could not be displayed.';

  @override
  String get driverWsReceiptStatement =>
      'I acknowledge receipt and review of this notice and submit the response shown above. Receipt does not mean admission of responsibility. A payment or recovery request does not authorize an automatic payment or payroll deduction.';

  @override
  String get driverWsDraftReadError =>
      'Saved draft could not be read. Nothing has been overwritten.';

  @override
  String get driverWsSubmitError =>
      'Could not submit. Check the required fields and connection. Refresh if the notice changed.';

  @override
  String get driverWsConnectionRequired =>
      'Submission requires a connection so the current notice and your access can be checked.';

  @override
  String get driverWsDraftSaved => 'Draft saved. It has not been submitted.';

  @override
  String get driverWsDraftSaveError => 'Draft could not be saved.';

  @override
  String get driverWsSaveDraft => 'Save draft on this device';

  @override
  String get driverWsReviewDisclaimer =>
      'Approval records the reviewed arrangement. It does not execute payment or payroll deduction. Record only verified payments.';

  @override
  String get driverWsSaving => 'Saving...';

  @override
  String get driverWsSubmit => 'Submit';

  @override
  String get driverWsErrResolution => 'Choose a resolution.';

  @override
  String get driverWsErrExplanation =>
      'Explain your request, including the proposed arrangement.';

  @override
  String get driverWsErrPaymentReference => 'Enter your payment reference.';

  @override
  String get driverWsErrProposedDate => 'Choose your proposed payment date.';

  @override
  String get driverWsErrSignature =>
      'Review the statement and sign before submitting.';

  @override
  String get driverWsOptionsError => 'Options unavailable. Try again.';

  @override
  String get driverWsSearch => 'Search';

  @override
  String get driverWsClearSelection => 'None / clear selection';

  @override
  String get driverWsPreviousOptions => 'Previous options';

  @override
  String get driverWsMoreOptions => 'More options';

  @override
  String get driverWsFieldEmployeeId => 'Employee ID';

  @override
  String get driverWsFieldDriverName => 'Driver name';

  @override
  String get driverWsFieldCountry => 'Country';

  @override
  String get driverWsFieldSite => 'Site';

  @override
  String get driverWsFieldLoginAccount => 'Login account (none removes link)';

  @override
  String get driverWsFieldIdentityReason => 'Identity verification / reason';

  @override
  String get driverWsFieldSupervisor => 'Supervisor';

  @override
  String get driverWsFieldManager => 'Manager';

  @override
  String get driverWsFieldVehicle => 'Vehicle';

  @override
  String get driverWsFieldAssignmentReason => 'Assignment reason';

  @override
  String get driverWsFieldAuthority => 'Issuing authority';

  @override
  String get driverWsFieldNoticeReference => 'Notice reference';

  @override
  String get driverWsFieldIncidentAt =>
      'Incident date and time (YYYY-MM-DDTHH:mm)';

  @override
  String get driverWsFieldDueDate => 'Due date (YYYY-MM-DD)';

  @override
  String get driverWsFieldAmount => 'Fine amount';

  @override
  String get driverWsFieldCurrency => 'Currency code';

  @override
  String get driverWsFieldNoticeDetails => 'Notice details';

  @override
  String get driverWsFieldAssignmentEvidence =>
      'Evidence confirming driver assignment';

  @override
  String get driverWsFieldRecordType => 'Record type';

  @override
  String get driverWsFieldExistingRecord => 'Existing record';

  @override
  String get driverWsFieldIdentityMethod => 'How driver identity was verified';

  @override
  String get driverWsFieldResolution => 'Preferred resolution';

  @override
  String get driverWsFieldExplanation => 'Explanation / proposed arrangement';

  @override
  String get driverWsFieldPaymentReference => 'Payment reference (if paid)';

  @override
  String get driverWsFieldProposedDate => 'Proposed payment date (YYYY-MM-DD)';

  @override
  String get driverWsFieldDecision => 'Decision';

  @override
  String get driverWsFieldReviewReason =>
      'Review reason / approved arrangement';

  @override
  String get driverWsFieldVerifiedReference => 'Verified payment reference';

  @override
  String get driverWsFieldVerifiedAmount => 'Verified payment amount';

  @override
  String get driverWsPdfColNotice => 'Notice';

  @override
  String get driverWsPdfColCurrency => 'Currency';

  @override
  String get driverWsPdfColAmount => 'Amount';

  @override
  String get driverWsPdfColPaid => 'Paid';

  @override
  String get driverWsPdfColStatus => 'Status';

  @override
  String get driverWsPdfColResponse => 'Response';

  @override
  String driverWsDriverSubtitle(String site, String open, String awaiting) {
    return '$site · $open open fines · $awaiting awaiting response';
  }

  @override
  String driverWsOutstanding(String amount, String currency) {
    return 'Outstanding: $amount $currency';
  }

  @override
  String driverWsSupervisorLine(String name) {
    return 'Supervisor: $name';
  }

  @override
  String driverWsManagerLine(String name) {
    return 'Manager: $name';
  }

  @override
  String driverWsAssignmentPeriod(String start, String end) {
    return '$start to $end';
  }

  @override
  String driverWsAssignmentLine(String reason) {
    return 'Assignment: $reason';
  }

  @override
  String driverWsDueLine(String due, String paid) {
    return 'Due: $due · Paid: $paid';
  }

  @override
  String driverWsPdfTitle(String name) {
    return 'Driver statement: $name';
  }

  @override
  String driverWsPdfEmployeeId(String id) {
    return 'Employee ID: $id';
  }

  @override
  String get vehicleClassTransitMixer => 'Transit mixer';

  @override
  String get vehicleClassConcretePump => 'Concrete pump';

  @override
  String get vehicleClassLinePump => 'Truck-mounted line pump';

  @override
  String get vehicleClassStaffBus => 'Staff bus';

  @override
  String get vehicleClassStaffVan => 'Staff van';

  @override
  String get vehicleClassDoubleCabPickup => 'Double-cab pickup';

  @override
  String get vehicleClassWheelLoader => 'Wheel loader';

  @override
  String get vehicleClassSkidSteerLoader => 'Skid-steer loader';

  @override
  String get vehicleClassTowablePump => 'Towable concrete pump';

  @override
  String get vehicleClassStationaryPump => 'Stationary concrete pump';

  @override
  String get vehicleClassGenerator => 'Enclosed generator';

  @override
  String get vehicleClassChiller => 'Industrial chiller';

  @override
  String get vehicleClassWaterChiller => 'Industrial water chiller';

  @override
  String get vehicleClassBatchingPlant => 'Concrete batching plant';

  @override
  String get vehicleClassPlacingBoom => 'Freestanding placing boom';

  @override
  String vehicleClassConcretePumpAxles(int axles) {
    return 'Concrete pump · $axles axle';
  }

  @override
  String vehicleClassLinePumpAxles(int axles) {
    return 'Truck-mounted line pump · $axles axle';
  }

  @override
  String get scannerCameraStartFailedTitle => 'The camera could not start';

  @override
  String get scannerCameraStartFailedMessage =>
      'Another app may be using it, or it stopped unexpectedly. Try again, or type the code below.';

  @override
  String get managementOverviewSiteRollup => 'Sites at a glance';

  @override
  String get managementOverviewSiteRollupEmpty =>
      'No site has recorded tyres in this period.';

  @override
  String get managementOverviewAtRiskShare => 'Tyres at high or critical risk';

  @override
  String get managementReportsShare => 'Share report PDF';

  @override
  String get managementReportsShareError =>
      'The report could not be shared. Try again.';

  @override
  String get managementReportsPdfMetric => 'Metric';

  @override
  String get managementReportsPdfValue => 'Value';

  @override
  String get managementReportsPdfShare => 'Share';

  @override
  String get managementTeamRole => 'Role';

  @override
  String get managementTeamUsername => 'Username';

  @override
  String get managementTeamSite => 'Site';

  @override
  String get managementTeamCountry => 'Country';

  @override
  String get managementTeamPhone => 'Phone';

  @override
  String get managementTeamEmail => 'Email';

  @override
  String get managementTeamStatus => 'Status';

  @override
  String get managementTeamApproved => 'Approved';

  @override
  String get managementTeamLastLogin => 'Last sign-in';

  @override
  String get managementTeamNotRecorded => 'Not recorded';

  @override
  String get managementTeamCall => 'Call';

  @override
  String get managementTeamSendEmail => 'Send email';

  @override
  String get managementTeamActionError =>
      'This action is not available on this device.';

  @override
  String managementOverviewSiteTyres(String count) {
    return '$count tyres';
  }

  @override
  String managementOverviewSiteShare(String percent) {
    return '$percent% of fleet tyres';
  }

  @override
  String managementReportsPdfPeriod(int days) {
    return 'Period: last $days days';
  }

  @override
  String managementReportsPdfCurrency(String code) {
    return 'Currency: $code';
  }

  @override
  String get adminHubTitle => 'Admin console';

  @override
  String get adminHubSubtitle => 'Users, access, approvals and sites';

  @override
  String get adminHubPendingApprovals => 'Pending approvals';

  @override
  String get adminHubPendingSignups => 'Pending sign-ups';

  @override
  String get adminHubLockedUsers => 'Locked users';

  @override
  String get adminHubCountUnavailable => 'Could not load';

  @override
  String get adminHubSectionManage => 'Manage';

  @override
  String get adminHubSectionMore => 'Reports and team';

  @override
  String get adminHubUsersTitle => 'Users';

  @override
  String get adminHubUsersSubtitle => 'Approve, lock and change roles';

  @override
  String get adminHubAccessTitle => 'Mobile access';

  @override
  String get adminHubAccessSubtitle => 'Allow or deny app modules per person';

  @override
  String get adminHubApprovalsTitle => 'Approvals';

  @override
  String get adminHubApprovalsSubtitle =>
      'Inspections and checklists waiting for sign-off';

  @override
  String get adminHubSitesTitle => 'Sites';

  @override
  String get adminHubSitesSubtitle => 'Regions and active status';

  @override
  String get adminHubAiTitle => 'Fleet AI chat';

  @override
  String get adminHubAiSubtitle => 'Ask questions about fleet management';

  @override
  String get adminHubOpenModule => 'Open this module';

  @override
  String get adminModuleInspect => 'New Inspection';

  @override
  String get adminModuleScan => 'Scan';

  @override
  String get adminModuleSerial => 'Serial Search';

  @override
  String get adminModuleTyreChange => 'Tyre Change';

  @override
  String get adminModuleChecklists => 'Checklists';

  @override
  String get adminModuleMeter => 'Meter Log';

  @override
  String get adminModuleWashing => 'Vehicle Washing';

  @override
  String get adminModuleReportIssue => 'Report Issue';

  @override
  String get adminModuleRepairRequest => 'Repair Request';

  @override
  String get adminModuleRecords => 'Tyre Records';

  @override
  String get adminModuleVehicles => 'Vehicles';

  @override
  String get adminModuleHistory => 'History';

  @override
  String get adminModuleAlerts => 'Alerts';

  @override
  String get adminModuleCalendar => 'Calendar';

  @override
  String get adminModuleAccidents => 'Accidents';

  @override
  String get adminModuleReportAccident => 'File Accident';

  @override
  String get adminModuleWorkorders => 'Work Orders';

  @override
  String get adminModuleRca => 'Root Cause';

  @override
  String get adminModuleTasks => 'Tasks';

  @override
  String get adminModuleStock => 'Stock Count';

  @override
  String get adminModulePm => 'Maintenance Due';

  @override
  String get adminModuleWorkshop => 'My Jobs';

  @override
  String get adminModuleWorkshopStatus => 'Workshop Status';

  @override
  String get adminModuleOverview => 'Overview';

  @override
  String get adminModuleReports => 'Reports';

  @override
  String get adminModuleAnalytics => 'Analytics';

  @override
  String get adminModuleStockManage => 'Stock Management';

  @override
  String get adminModuleAi => 'Fleet AI';

  @override
  String get adminModuleTeam => 'Team';

  @override
  String get adminModuleApprovals => 'Approvals';

  @override
  String get adminModuleAdmin => 'Admin Console';

  @override
  String get adminModuleUsers => 'User Management';

  @override
  String get adminUsersTitle => 'Users';

  @override
  String adminUsersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count users',
      one: '1 user',
    );
    return '$_temp0';
  }

  @override
  String get adminUsersSearchHint => 'Search name, username or employee ID';

  @override
  String get adminUsersFilterAll => 'All';

  @override
  String get adminUsersStatusPending => 'Pending';

  @override
  String get adminUsersStatusActive => 'Active';

  @override
  String get adminUsersStatusLocked => 'Locked';

  @override
  String get adminUsersAllRoles => 'All roles';

  @override
  String get adminUsersEmptyTitle => 'No users match';

  @override
  String get adminUsersEmptyMessage => 'Try another search or filter.';

  @override
  String get adminUsersLoadFailed => 'Could not load users.';

  @override
  String get adminUsersReadOnlyNote =>
      'Only a super admin can change users. You can view the list.';

  @override
  String get adminUsersSelfNote =>
      'This is your own account. You cannot lock it or change its role.';

  @override
  String get adminUsersNoName => 'Unnamed user';

  @override
  String get adminUsersNoRole => 'No role assigned';

  @override
  String get adminUsersSuperAdminBadge => 'Super admin';

  @override
  String get adminUsersFieldRole => 'Role';

  @override
  String get adminUsersFieldUsername => 'Username';

  @override
  String get adminUsersFieldEmployeeId => 'Employee ID';

  @override
  String get adminUsersFieldEmail => 'Email';

  @override
  String get adminUsersFieldSite => 'Site';

  @override
  String get adminUsersFieldCountry => 'Country';

  @override
  String get adminUsersFieldJoined => 'Joined';

  @override
  String get adminUsersFieldPendingReason => 'Sign-up note';

  @override
  String get adminUsersActionApprove => 'Approve';

  @override
  String get adminUsersActionLock => 'Lock';

  @override
  String get adminUsersActionUnlock => 'Unlock';

  @override
  String get adminUsersActionDeactivate => 'Deactivate';

  @override
  String get adminUsersActionSetRole => 'Change role';

  @override
  String get adminUsersConfirmApproveTitle => 'Approve this user?';

  @override
  String adminUsersConfirmApproveMessage(String name) {
    return '$name will be able to sign in and use the app.';
  }

  @override
  String get adminUsersConfirmLockTitle => 'Lock this user?';

  @override
  String adminUsersConfirmLockMessage(String name) {
    return '$name will not be able to sign in until unlocked.';
  }

  @override
  String get adminUsersConfirmUnlockTitle => 'Unlock this user?';

  @override
  String adminUsersConfirmUnlockMessage(String name) {
    return '$name will be able to sign in again.';
  }

  @override
  String get adminUsersDeactivateTitle => 'Deactivate this user';

  @override
  String adminUsersDeactivateMessage(String name) {
    return '$name will lose access and be locked. A reason is required.';
  }

  @override
  String get adminUsersSetRoleTitle => 'Change role';

  @override
  String adminUsersSetRoleMessage(String name) {
    return 'Choose the new role for $name. A reason is required.';
  }

  @override
  String get adminUsersReasonLabel => 'Reason';

  @override
  String get adminUsersReasonRequired => 'Enter a reason.';

  @override
  String get adminUsersRoleRequired => 'Choose a role.';

  @override
  String get adminUsersActionDone => 'Saved.';

  @override
  String get adminUsersActionFailed => 'Could not save the change.';

  @override
  String get adminAccessTitle => 'Mobile access';

  @override
  String get adminAccessPickUser => 'Choose a person';

  @override
  String get adminAccessChangeUser => 'Change person';

  @override
  String get adminAccessIntro =>
      'Overrides apply to this person\'s mobile app only. Default follows their role.';

  @override
  String get adminAccessDefault => 'Default';

  @override
  String get adminAccessAllow => 'Allow';

  @override
  String get adminAccessDeny => 'Deny';

  @override
  String get adminAccessRoleDefaultAllowed => 'Role default: allowed';

  @override
  String get adminAccessRoleDefaultDenied => 'Role default: not allowed';

  @override
  String get adminAccessRoleDefaultAdminOnly => 'Admins only by default';

  @override
  String get adminAccessAdminNote =>
      'Admins and super admins always keep full access.';

  @override
  String get adminAccessReadOnlyNote => 'Only a super admin can change access.';

  @override
  String get adminAccessLoadFailed => 'Could not load this person\'s access.';

  @override
  String get adminAccessSaveFailed => 'Could not update access.';

  @override
  String get adminAccessSaved => 'Access updated.';

  @override
  String get adminAccessGroupField => 'Field';

  @override
  String get adminAccessGroupFleet => 'Fleet';

  @override
  String get adminAccessGroupMaintenance => 'Maintenance';

  @override
  String get adminAccessGroupManagement => 'Management';

  @override
  String get adminAccessGroupAdmin => 'Admin';

  @override
  String get adminApprovalsTabInspections => 'Inspections';

  @override
  String get adminApprovalsTabChecklists => 'Checklists';

  @override
  String get adminSitesTitle => 'Sites';

  @override
  String adminSitesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sites',
      one: '1 site',
    );
    return '$_temp0';
  }

  @override
  String get adminSitesSearchHint => 'Search site, region or code';

  @override
  String get adminSitesActive => 'Active';

  @override
  String get adminSitesInactive => 'Inactive';

  @override
  String get adminSitesNoRegion => 'No region';

  @override
  String get adminSitesEmptyTitle => 'No sites';

  @override
  String get adminSitesEmptyMessage =>
      'No sites are registered for your organisation yet.';

  @override
  String get adminSitesLoadFailed => 'Could not load sites.';

  @override
  String get adminSitesReadOnlyNote =>
      'Only an Admin or Manager can edit sites.';

  @override
  String get adminSitesEditTitle => 'Edit site';

  @override
  String get adminSitesRegionLabel => 'Region';

  @override
  String get adminSitesActiveLabel => 'Active site';

  @override
  String get adminSitesSave => 'Save';

  @override
  String get adminSitesSaved => 'Site updated.';

  @override
  String get adminSitesSaveFailed => 'Could not update the site.';

  @override
  String get adminAiTitle => 'Fleet AI chat';

  @override
  String get adminAiSubtitle =>
      'Answers come from the AI service. Check important figures in the app.';

  @override
  String get adminAiHint => 'Ask about fleet management';

  @override
  String get adminAiSend => 'Send';

  @override
  String get adminAiClear => 'Clear chat';

  @override
  String get adminAiEmptyTitle => 'Ask a question';

  @override
  String get adminAiEmptyMessage =>
      'For example, how to reduce tyre cost per kilometre.';

  @override
  String get adminAiThinking => 'Thinking';

  @override
  String get adminAiYou => 'You';

  @override
  String get adminAiAssistant => 'Fleet AI';

  @override
  String get adminAiErrorDisabled =>
      'AI features are turned off by your administrator.';

  @override
  String get adminAiErrorBudget => 'The monthly AI budget has been reached.';

  @override
  String get adminAiErrorRateLimit =>
      'Too many requests. Wait a moment and try again.';

  @override
  String get adminAiErrorEmpty => 'The AI service returned no answer.';

  @override
  String get adminAiErrorUnavailable =>
      'The AI service is unavailable right now. Try again shortly.';

  @override
  String get extrasFleetAiTitle => 'Fleet AI';

  @override
  String get extrasFleetAiSubtitle => 'Answers from your live fleet data';

  @override
  String get extrasFleetAiSnapshotLoading => 'Reading live fleet data';

  @override
  String get extrasFleetAiNoData =>
      'Live fleet data could not be read, so the assistant cannot answer from your records right now.';

  @override
  String extrasFleetAiGroundedOn(int n) {
    return 'Based on $n of 5 live fleet counts';
  }

  @override
  String get extrasFleetAiEmptyTitle => 'Ask about your fleet';

  @override
  String get extrasFleetAiEmptyMessage =>
      'The assistant answers only from live counts of your fleet. It will say when something is not available here.';

  @override
  String get extrasFleetAiSuggestedTitle => 'Try asking';

  @override
  String get extrasFleetAiSuggestOverview => 'Give me a fleet health overview';

  @override
  String get extrasFleetAiSuggestRisk =>
      'How many tyres are at critical or high risk?';

  @override
  String get extrasFleetAiSuggestActions => 'What needs my attention first?';

  @override
  String get extrasFleetAiSuggestAccidents =>
      'How many accidents were reported in the last 30 days?';

  @override
  String get extrasFleetAiInputHint => 'Ask a question about your fleet';

  @override
  String get extrasFleetAiSend => 'Send';

  @override
  String get extrasFleetAiThinking => 'Thinking';

  @override
  String get extrasFleetAiClear => 'Clear conversation';

  @override
  String get extrasFleetAiDisclaimer =>
      'AI answers can be wrong. Check important figures in the app before acting.';

  @override
  String get extrasFleetAiYou => 'You';

  @override
  String get extrasFleetAiErrDisabled =>
      'AI features are switched off by your administrator.';

  @override
  String get extrasFleetAiErrBudget =>
      'The monthly AI budget has been reached. Contact your administrator.';

  @override
  String get extrasFleetAiErrRateLimited =>
      'Too many questions in a short time. Wait a moment and try again.';

  @override
  String get extrasFleetAiErrOffline =>
      'No connection. Your question was not sent.';

  @override
  String get extrasFleetAiErrUnavailable =>
      'The assistant is unavailable right now. Try again shortly.';

  @override
  String get repairReqCatEngine => 'Engine';

  @override
  String get repairReqCatTransmission => 'Transmission';

  @override
  String get repairReqCatBrakes => 'Brakes';

  @override
  String get repairReqCatTyres => 'Tyres';

  @override
  String get repairReqCatHydraulics => 'Hydraulics';

  @override
  String get repairReqCatElectrical => 'Electrical';

  @override
  String get repairReqCatBody => 'Body';

  @override
  String get repairReqCatDrumMixer => 'Drum / Mixer';

  @override
  String get repairReqCatPump => 'Pump';

  @override
  String get repairReqCatAirSystem => 'Air system';

  @override
  String get repairReqCatCooling => 'Cooling';

  @override
  String get repairReqCatOther => 'Other';

  @override
  String get repairReqTitle => 'Repair request';

  @override
  String get repairReqSubtitle => 'Report a fault to the workshop';

  @override
  String get repairReqMachine => 'Machine';

  @override
  String get repairReqChooseAsset => 'Choose the machine';

  @override
  String get repairReqSelect => 'Select';

  @override
  String get repairReqChange => 'Change';

  @override
  String repairReqPlate(String plate) {
    return 'Plate $plate';
  }

  @override
  String get repairReqErrAsset => 'Choose the machine that has the fault.';

  @override
  String get repairReqSite => 'Site';

  @override
  String get repairReqSiteHint => 'Filled from the machine\'s registered site';

  @override
  String get repairReqCategory => 'What is wrong';

  @override
  String get repairReqDescription => 'Describe the fault';

  @override
  String get repairReqDescriptionHint => 'What happened, what you see or hear';

  @override
  String get repairReqErrDescription => 'Describe the fault before sending.';

  @override
  String get repairReqPriority => 'Priority';

  @override
  String get repairReqOdometer => 'Odometer (km)';

  @override
  String get repairReqEngineHours => 'Engine hours';

  @override
  String get repairReqOptional => 'Optional';

  @override
  String get repairReqErrMeter =>
      'Enter a number of zero or more, or leave it blank.';

  @override
  String get repairReqOnlineNote =>
      'This request is sent straight to the workshop and needs a connection. The office issues the RFR number.';

  @override
  String get repairReqSubmit => 'Send repair request';

  @override
  String get repairReqErrNoProfile =>
      'Your profile is not loaded yet. Try again in a moment.';

  @override
  String get repairReqErrOffline =>
      'No connection. Nothing was sent. Your entries are kept, send again when you have signal.';

  @override
  String get repairReqErrPermission =>
      'Your account is not allowed to raise repair requests. Contact your administrator.';

  @override
  String get repairReqErrFailed =>
      'The request could not be sent. Your entries are kept, try again.';

  @override
  String get repairReqSentTitle => 'Repair request sent';

  @override
  String repairReqSentWithNumber(String rfr) {
    return 'The workshop has it as $rfr.';
  }

  @override
  String get repairReqSentNoNumber =>
      'The workshop has it. The office will issue the RFR number.';

  @override
  String get repairReqAnother => 'Raise another';

  @override
  String get repairReqDone => 'Done';

  @override
  String get repairReqSearchHint => 'Search by asset, plate, type or site';

  @override
  String get repairReqNoAssets => 'No machines are registered for your scope.';

  @override
  String get repairReqNoMatch => 'No machine matches that search.';

  @override
  String repairReqRefineSearch(int n) {
    return '$n machines match. Type more to narrow the list.';
  }

  @override
  String get repairReqCachedList =>
      'Offline: showing the fleet saved on this device.';

  @override
  String get registerTitle => 'Create account';

  @override
  String get registerChecking => 'Checking whether registration is open';

  @override
  String get registerUnreachableTitle => 'Cannot reach the server';

  @override
  String get registerUnreachableMessage =>
      'Registration needs a connection. Check your signal and try again.';

  @override
  String get registerClosedTitle => 'Registration is closed';

  @override
  String get registerClosedMessage =>
      'Accounts are created by your administrator. Contact your administrator to be invited.';

  @override
  String get registerBackToSignIn => 'Back to sign in';

  @override
  String get registerDoneTitle => 'Account created';

  @override
  String get registerDoneMessage =>
      'Your account is waiting for approval. Your administrator will assign your role and site, then you can sign in.';

  @override
  String get registerIntro =>
      'Request an account with your username and employee ID. An administrator approves it and sets your role and site.';

  @override
  String get registerFullName => 'Full name';

  @override
  String get registerOptional => 'Optional';

  @override
  String get registerUsername => 'Username';

  @override
  String get registerUsernameHelp =>
      'At least 3 characters: letters, numbers, dot, underscore or hyphen';

  @override
  String get registerEmployeeId => 'Employee ID';

  @override
  String get registerPassword => 'Password';

  @override
  String registerPasswordHelp(int n) {
    return 'At least $n characters';
  }

  @override
  String get registerConfirm => 'Confirm password';

  @override
  String get registerShowPassword => 'Show password';

  @override
  String get registerHidePassword => 'Hide password';

  @override
  String get registerApprovalNote =>
      'You cannot choose a role or site here. New accounts start pending until an administrator approves them.';

  @override
  String get registerSubmit => 'Request account';

  @override
  String get registerHaveAccount => 'Already have an account? Sign in';

  @override
  String get registerErrUsernameShort =>
      'Enter a username of at least 3 characters.';

  @override
  String get registerErrUsernameChars =>
      'Use only letters, numbers, dot, underscore or hyphen.';

  @override
  String get registerErrEmployeeId => 'Enter your employee ID.';

  @override
  String registerErrPasswordShort(int n) {
    return 'The password needs at least $n characters.';
  }

  @override
  String get registerErrMismatch => 'The passwords do not match.';

  @override
  String get registerErrTaken =>
      'That username or employee ID is already taken. Choose another.';

  @override
  String get registerErrOffline =>
      'No connection. Your account was not created. Try again when you have signal.';

  @override
  String get registerErrFailed =>
      'Your account could not be created. Try again.';

  @override
  String get loginCreateAccount => 'Create an account';

  @override
  String get loginCompanyCodeHelp =>
      'Joined another company through an invitation? Sign in with its company code, a slash and your username, for example ACME/ali.';

  @override
  String get accAssessmentLoadFailed => 'The assessment could not be loaded';

  @override
  String get accSafetyAndMobility => 'Safety and mobility';

  @override
  String get accSafeToMove => 'Safe to move';

  @override
  String get accRecoveryTowRequired => 'Recovery / tow required';

  @override
  String get accVehicleOffRoad => 'Vehicle off road (VOR)';

  @override
  String get accDamageAssessment => 'Damage assessment';

  @override
  String accDamageAreaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count areas',
      one: '1 area',
    );
    return '$_temp0';
  }

  @override
  String get accNoDamageAreas =>
      'No damage areas have been marked on this case yet.';

  @override
  String get accLabourAndPartsEstimate => 'Labour and parts estimate';

  @override
  String get accLabourHours => 'Labour hours';

  @override
  String get accLabourEstimate => 'Labour estimate';

  @override
  String get accPartsEstimate => 'Parts estimate';

  @override
  String get accTotalPreliminaryEstimate => 'Total preliminary estimate';

  @override
  String get accPartsAvailable => 'Parts available';

  @override
  String get accSpecialOrder => 'Special order';

  @override
  String get accPartsAvailability => 'Parts availability';

  @override
  String get accRepairRouteRecommendation => 'Repair route recommendation';

  @override
  String get accTotalLossPossible => 'Total loss possible';

  @override
  String get accSelectedWorkshop => 'Selected workshop';

  @override
  String get accCity => 'City';

  @override
  String get accExpectedDurationDays => 'Expected duration (days)';

  @override
  String get accQuotationStatus => 'Quotation status';

  @override
  String accRequiredAttachments(int count) {
    return 'Required attachments ($count)';
  }

  @override
  String get accAttachVendorQuotation =>
      'Attach vendor quotation to enable submission to External Workshop.';

  @override
  String get accAfterSubmitNotify => 'After submit notify';

  @override
  String get accSaveAssessment => 'Save assessment';

  @override
  String get accAssessmentSubmitted => 'Assessment submitted';

  @override
  String get accSubmitAssessment => 'Submit assessment and route';

  @override
  String get accSubmissionNeedsQuotation =>
      'Submission needs the vendor quotation for an external route.';

  @override
  String accFieldsNotStored(String fields) {
    return 'These fields could not be stored on the server: $fields.';
  }

  @override
  String accAssessmentRouted(String route) {
    return 'Assessment submitted and routed to $route.';
  }

  @override
  String get accAssessmentSaved => 'Assessment saved.';

  @override
  String accDocumentAttached(String document) {
    return '$document attached.';
  }

  @override
  String get accKm => 'KM';

  @override
  String accKmValue(String km) {
    return '$km km';
  }

  @override
  String get accPlate => 'Plate';

  @override
  String get accSiteLocation => 'Site · location';

  @override
  String accViewDamageMap(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'View damage map · $count areas',
      one: 'View damage map · 1 area',
    );
    return '$_temp0';
  }

  @override
  String get accActionNotAssessed => 'Action: not yet assessed';

  @override
  String accActionValue(String value) {
    return 'Action: $value';
  }

  @override
  String get accRecommended => 'Recommended';

  @override
  String accUploadNamedDocument(String document) {
    return 'Upload $document';
  }

  @override
  String get accClaimLoadFailed => 'The claim could not be loaded';

  @override
  String get accClaimExternalRepairBanner => 'External repair assessment';

  @override
  String get accClaimDocumentPackage => 'Claim document package';

  @override
  String get accClaimRegistrationLocked =>
      'Claim registration unlocks when all required documents are complete.';

  @override
  String accRequestDocument(String document) {
    return 'Request $document';
  }

  @override
  String get accUploadDocument => 'Upload document';

  @override
  String get accClaimRegistration => 'Claim registration';

  @override
  String get accInsurer => 'Insurer';

  @override
  String get accPolicyNo => 'Policy no.';

  @override
  String get accClaimNumber => 'Claim number';

  @override
  String get accClaimNumberAuto => 'Auto-generated after registration';

  @override
  String get accLiability => 'Liability';

  @override
  String get accGccLiabilityPct => 'GCC liability %';

  @override
  String get accClaimAmount => 'Claim amount';

  @override
  String get accDeductible => 'Deductible';

  @override
  String get accNetClaimable => 'Net claimable';

  @override
  String get accClaimRegistered => 'Claim registered with insurer';

  @override
  String get accRegisterClaim => 'Register claim with insurer';

  @override
  String get accClaimEnableWhenComplete =>
      'Enable once all required documents are complete.';

  @override
  String get accPaymentAndRecovery => 'Payment and recovery';

  @override
  String get accApprovedAmount => 'Approved amount';

  @override
  String get accRecoveredAmount => 'Recovered amount';

  @override
  String get accOutstanding => 'Outstanding';

  @override
  String get accRecoverySource => 'Recovery source';

  @override
  String get accRecoverySourceHint => 'Insurer, third party, driver';

  @override
  String get accLastUpdated => 'Last updated';

  @override
  String get accSaveRecovery => 'Save recovery';

  @override
  String get accUpdateRecovery => 'Update recovery amount';

  @override
  String get accRegisterClaimFirst => 'Register the claim first.';

  @override
  String get accRecoveryEditableNote =>
      'Recovery amounts remain editable after operational case closure. Every adjustment is timestamped and audited.';

  @override
  String get accAfterRegistrationNotify => 'After registration notify';

  @override
  String get accClaimNotificationIncludes =>
      'Notification includes the claim number, document status, claim amount and next action.';

  @override
  String get accSaveClaimDraft => 'Save claim draft';

  @override
  String get accCompleteDocuments => 'Complete documents';

  @override
  String accCommandCenterMonitoring(String owner) {
    return '$owner is monitoring SLA and missing documents.';
  }

  @override
  String accCommandCenterRole(String role) {
    return '$role (Command Center)';
  }

  @override
  String get accClaimDraftSaved =>
      'Claim draft saved on this device. Nothing was sent.';

  @override
  String accDocumentRequestLogged(String document) {
    return 'Request for $document logged on the case.';
  }

  @override
  String get accWhichDocument => 'Which document is this?';

  @override
  String accDocumentUploaded(String document) {
    return '$document uploaded to the claim package.';
  }

  @override
  String get accClaimRegisterMissing =>
      'Enter the insurer, policy number and claim amount first.';

  @override
  String accRegisterClaimConfirm(
      String claimNo, String insurer, String policyNo) {
    return 'Claim $claimNo for $insurer under policy $policyNo will be registered on the case. This cannot be undone from the app.';
  }

  @override
  String get accRegister => 'Register';

  @override
  String accClaimRegisteredSnack(String claimNo) {
    return 'Claim $claimNo registered with the insurer.';
  }

  @override
  String get accRecoveryMissing => 'Enter the recovered amount and its source.';

  @override
  String get accRecoveryRecorded => 'Recovery recorded.';

  @override
  String accOptionalSuffix(String label) {
    return '$label (Optional)';
  }

  @override
  String get accIntakeFleetMasterLockNote =>
      'These details are sourced from fleet master and cannot be edited here. If any detail is incorrect, please update it in the fleet system.';

  @override
  String get accIntakeIncidentSiteHelp =>
      'Select the site/location of this incident. This may be different from the asset\'s home site.';

  @override
  String get accIntakeAssetNo => 'Asset no';

  @override
  String get accIntakeVehicleType => 'Vehicle type';

  @override
  String get accIntakeMakeModel => 'Make / model';

  @override
  String get accIntakeHomeSite => 'Site (home)';

  @override
  String get accIntakeCountry => 'Country';

  @override
  String get accIntakeCurrentMeter => 'Current meter';

  @override
  String get accIntakeStatus => 'Status';

  @override
  String get accIntakeAssetLoaded => 'Asset loaded from fleet master';

  @override
  String get accIntakeAutoFilled => 'Auto-filled from fleet master';

  @override
  String get accIntakeWhereOccurred => 'Where did the incident occur?';

  @override
  String get accIntakeSiteHint => 'Site or location name';

  @override
  String accIntakeHomeSiteChip(String site) {
    return '$site (home)';
  }

  @override
  String accIntakeRequiredPhotos(int done, int total) {
    return '$done of $total required photos';
  }

  @override
  String accIntakeMissingCount(int count) {
    return '$count missing';
  }

  @override
  String get accIntakeAttachedOnDevice => 'Attached on this device';

  @override
  String accIntakeRequiredCategory(String category) {
    return '$category · Required';
  }

  @override
  String get accIntakeRemovePhoto => 'Remove photo';

  @override
  String get accIntakeSupportingDocuments => 'Supporting documents';

  @override
  String get accIntakeSupportingDocumentsHelp =>
      'Attach what is available now. Route and country rules may require more during case review.';

  @override
  String get accIntakeOptionalAtIntake => 'Optional at intake';

  @override
  String get accIntakeRemoveAttachment => 'Remove attachment';

  @override
  String get accIntakeAttachDocumentPhoto => 'Attach document photo';

  @override
  String get accYes => 'Yes';

  @override
  String get accNo => 'No';

  @override
  String get accCaseSummaryTitle => 'Accident case summary';

  @override
  String accCaseSummaryGenerated(String date) {
    return 'Generated $date';
  }

  @override
  String get accCaseSummaryWorkstreams => 'Case workstreams';

  @override
  String get accCaseSummaryWorkstreamColumn => 'Workstream';

  @override
  String get accCaseSummaryTeamColumn => 'Team';

  @override
  String get accCaseSummaryStatusColumn => 'Status';

  @override
  String get accCaseSummaryProgressColumn => 'Progress';

  @override
  String get accCaseSummaryOverallCompletion => 'Overall completion';

  @override
  String get accCaseSummaryEvidencePhotos => 'Evidence photos';

  @override
  String get accCaseSummaryShare => 'Share case summary PDF';

  @override
  String get accCaseSummaryShareFailed =>
      'The case summary could not be shared. Try again.';

  @override
  String get accCaseSummarySharedInEnglish =>
      'The Arabic font could not be loaded, so the summary was shared in English.';

  @override
  String get accReportDraftRestoreFailed =>
      'The saved report draft could not be restored. Your existing saved data was not overwritten.';

  @override
  String get accWorkspaceLoading =>
      'Your workspace is still loading. Try again.';

  @override
  String get accReportDraftSaveFailed =>
      'This device could not save the draft. Nothing previously saved was overwritten. Try again.';

  @override
  String get accReportUseScannedAsset =>
      'Use the scanned asset number to select the matching fleet record.';

  @override
  String get accReportAddCloseUpPhoto => 'Add close-up photo';

  @override
  String get accReportTakePhoto => 'Take photo';

  @override
  String get accReportChooseGallery => 'Choose from gallery';

  @override
  String get accReportQueued => 'Report saved to the offline queue.';

  @override
  String get accReportQueuedWithNotes =>
      'Report queued. Some unsupported optional fields were kept in the intake notes.';

  @override
  String get accReportStepAssetSubtitle =>
      'Select the fleet asset involved in this incident.';

  @override
  String get accReportStepIncidentSubtitle =>
      'Record when, where and what happened.';

  @override
  String get accReportStepPeopleSubtitle =>
      'Record only the people, safety, Najm and third-party facts needed at the scene.';

  @override
  String get accReportStepEvidenceSubtitle =>
      'Add one scene overview and one close-up for each marked damage area. Supporting documents are optional at intake.';

  @override
  String get accReportStepDocumentsSubtitle =>
      'Add available supporting documents. Optional at intake.';

  @override
  String get accReportStepReviewSubtitle =>
      'Check the exact report and send it to Fleet validation. Optional documents never block this submission.';

  @override
  String get accReportScanCode => 'Scan QR / barcode';

  @override
  String accReportMatchingAssets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count matching assets',
      one: '1 matching asset',
    );
    return '$_temp0';
  }

  @override
  String get accReportNoMatchingAsset => 'No matching fleet asset';

  @override
  String accReportMatchOverflow(int shown, int total, int hidden) {
    return 'Showing the first $shown of $total matches. $hidden more results, refine your search.';
  }

  @override
  String get accReportSavedFleetData => 'Showing saved fleet data';

  @override
  String get accReportChangeAsset => 'Change asset';

  @override
  String get accReportManualAsset => 'Asset number (manual fallback)';

  @override
  String get accReportManualAssetHint =>
      'Use only when a fleet match is unavailable';

  @override
  String get accReportMeterAtIncident => 'Meter at incident';

  @override
  String get accReportMeterHint => 'Odometer or hour-meter reading';

  @override
  String accReportMeterFleetMaster(String km) {
    return 'Fleet master: $km km';
  }

  @override
  String get accReportRoadLocation => 'Road / exact location';

  @override
  String get accReportIncidentDate => 'Incident date';

  @override
  String get accReportIncidentTime => 'Incident time';

  @override
  String get accReportIncidentSite => 'Incident site';

  @override
  String get accReportIncidentSiteHelper =>
      'Editable incident site; independent of the locked fleet home site.';

  @override
  String get accReportRoadLocationHint =>
      'Gate, road, project area or GPS description';

  @override
  String get accReportEventType => 'Event type';

  @override
  String get accReportSelectEventType => 'Select event type';

  @override
  String get accReportInitialSeverity => 'Initial severity';

  @override
  String get accSeverityMinor => 'Minor';

  @override
  String get accSeverityModerate => 'Moderate';

  @override
  String get accSeverityMajorSevere => 'Major / severe';

  @override
  String get accSeverityFatal => 'Fatal';

  @override
  String get accReportWhatHappened => 'What happened?';

  @override
  String get accReportWhatHappenedHint =>
      'Describe the sequence of events and immediate conditions';

  @override
  String get accReportDriverName => 'Driver name';

  @override
  String get accReportDriverId => 'Driver employee / licence ID';

  @override
  String get accReportPassengersInvolved => 'Were passengers involved?';

  @override
  String get accReportPassengerCount => 'Passenger count';

  @override
  String get accReportPassengerDetails => 'Passenger details';

  @override
  String get accReportInjuries => 'Were there injuries?';

  @override
  String get accReportInjuryCount => 'Injury count';

  @override
  String get accReportInjuryDetails => 'Injury details';

  @override
  String get accReportEmergencyServices => 'Were emergency services contacted?';

  @override
  String get accReportEmergencyDetails => 'Emergency response details';

  @override
  String get accReportVehicleMovable => 'Is the vehicle movable?';

  @override
  String get accReportRecoveryRequired => 'Is recovery / towing required?';

  @override
  String get accReportSafeToOperate => 'Is the vehicle safe to operate?';

  @override
  String get accReportThirdPartyInvolved => 'Was a third party involved?';

  @override
  String get accReportThirdPartyName => 'Third-party name';

  @override
  String get accReportThirdPartyVehicle => 'Third-party vehicle';

  @override
  String get accReportThirdPartyPlate => 'Third-party plate';

  @override
  String get accReportThirdPartyContact => 'Third-party contact';

  @override
  String get accReportThirdPartyInsurer => 'Third-party insurer';

  @override
  String get accReportThirdPartyInvoice =>
      'Is a third-party invoice available?';

  @override
  String get accReportThirdPartyInvoiceHelper =>
      'This is optional. If available, record only the invoice number; the Insurance team can request the file later.';

  @override
  String get accReportThirdPartyInvoiceNumber => 'Third-party invoice number';

  @override
  String get accReportNajmOpened => 'Was a Najm case opened?';

  @override
  String get accReportNajmHelper =>
      'Record only when Najm applies to this incident.';

  @override
  String get accReportNajmReference => 'Najm reference';

  @override
  String get accReportWitnessDetails => 'Witness details';

  @override
  String get accReportImmediateAction => 'Immediate action taken';

  @override
  String get accReportAdditionalNotes => 'Additional notes';

  @override
  String get accReportReadyToSubmit => 'Ready to submit';

  @override
  String get accReportMissingBeforeSubmit => 'Missing before submission';

  @override
  String get accReportComplete => 'Complete';

  @override
  String get accNotRecorded => 'Not recorded';

  @override
  String get accNotAnswered => 'Not answered';

  @override
  String get accReportReviewAsset => 'Asset';

  @override
  String get accReportReviewIncident => 'Incident';

  @override
  String get accReportReviewDateTime => 'Date and time';

  @override
  String get accReportReviewSiteLocation => 'Site / location';

  @override
  String get accReportReviewWhatHappened => 'What happened';

  @override
  String get accReportReviewPeople => 'People';

  @override
  String accReportReviewPeopleValue(String driver, String injuries) {
    return 'Driver $driver · Injuries $injuries';
  }

  @override
  String get accReportReviewDamageMarks => 'Damage marks';

  @override
  String get accReportReviewFocusedPhotos => 'Focused photos';

  @override
  String accReportReviewPhotosValue(int done, int total) {
    return '$done of $total';
  }

  @override
  String get accReportReviewOptionalDocuments => 'Optional documents';

  @override
  String accReportReviewAttachedValue(int count) {
    return '$count attached';
  }

  @override
  String get accReportWorkflowResolvesOnSync =>
      'Recipients, route and initial SLA are resolved by the configured accident workflow when this queued report syncs.';

  @override
  String get accReportDraftAutoSaves => 'Draft auto-saves on device';

  @override
  String get accReportDraftUnsaved => 'Unsaved changes';

  @override
  String get accReportDraftSaving => 'Saving draft…';

  @override
  String get accReportDraftSaved => 'Draft saved on device';

  @override
  String accReportDraftSavedAt(String time) {
    return 'Draft saved on device · $time';
  }

  @override
  String get accReportDraftSaveFailedShort => 'Draft save failed';

  @override
  String get accReportDraftRestoring => 'Restoring saved draft…';

  @override
  String get accReportSaveAndExit => 'Save and exit';

  @override
  String get accReportBack => 'Back';

  @override
  String get accReportSubmit => 'Submit accident';

  @override
  String get accReportContinueToIncident => 'Continue to incident details';

  @override
  String get accReportContinueToEvidence => 'Continue to evidence';

  @override
  String get accReportSaveAndContinue => 'Save & Continue';

  @override
  String accReportFleetResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count fleet results · search asset, fleet, plate, type, make, model or site',
      one:
          '1 fleet result · search asset, fleet, plate, type, make, model or site',
    );
    return '$_temp0';
  }

  @override
  String get accTypeCollision => 'Collision';

  @override
  String get accTypeRollover => 'Rollover';

  @override
  String get accTypeRearEnd => 'Rear-end';

  @override
  String get accTypeSideSwipe => 'Side-swipe';

  @override
  String get accTypeReversing => 'Reversing';

  @override
  String get accTypeFire => 'Fire';

  @override
  String get accTypeVandalism => 'Vandalism';

  @override
  String get accTypeWeather => 'Weather';

  @override
  String get accTypeTyreFailure => 'Tyre failure';

  @override
  String get accTypeMechanical => 'Mechanical';

  @override
  String get accTypeNearMiss => 'Near miss';

  @override
  String get accTypePropertyDamage => 'Property damage';

  @override
  String get accTypeOther => 'Other';

  @override
  String get accNotSet => 'Not set';

  @override
  String get accErrorFileUnsupported => 'That file is not supported.';

  @override
  String get accErrorCheckValues => 'Check the values and try again.';

  @override
  String get accErrorGeneric => 'Something went wrong. Please try again.';

  @override
  String accNotifyForVisibility(String role) {
    return '$role (for visibility)';
  }

  @override
  String get accTakePhoto => 'Take a photo';

  @override
  String get accChooseDeviceFile => 'Choose a file from the device';

  @override
  String get accDhDispatchHandover => 'Dispatch & Handover';

  @override
  String get accDhRepairRoute => 'Repair route';

  @override
  String get accDhDispatchStatus => 'Dispatch status';

  @override
  String get accDhTransitElapsed => 'Transit elapsed';

  @override
  String get accDhVendorRepairSla => 'Vendor repair SLA';

  @override
  String get accDhSlaUnavailable => 'SLA unavailable';

  @override
  String get accDhVendorSlaStartsOnlyAfterSigned =>
      'Vendor SLA starts only after signed vehicle acceptance.';

  @override
  String get accDhTheSlaClockStartsWhenThe =>
      'The SLA clock starts when the workshop signs vehicle acceptance.';

  @override
  String get accDhRetry => 'Retry';

  @override
  String get accDhDispatchLegsAreNotProvisionedOn =>
      'Dispatch legs are not provisioned on this database yet. Dispatch details, handover condition and the workshop receipt cannot be recorded until the migration is applied.';

  @override
  String get accDhVendorContactFieldsAreNotProvisioned =>
      'Vendor contact fields are not provisioned yet; only the workshop name is stored.';

  @override
  String get accDhAfterAcceptanceVendorCanAddInspection =>
      'After acceptance, vendor can add inspection details, quotation, parts, schedule and progress in its own workspace. PO is created only after quotation review and approval.';

  @override
  String get accDhOpenCaseTimeline => 'Open case timeline';

  @override
  String get accDhOpenWorkshopAssessment => 'Open workshop assessment';

  @override
  String get accDhNotStarted => 'Not started';

  @override
  String get accDhMet => 'Met';

  @override
  String get accDhBreached => 'Breached';

  @override
  String get accDhPaused => 'Paused';

  @override
  String get accDhRunning => 'Running';

  @override
  String get accDhCancelled => 'Cancelled';

  @override
  String get accDhStartedNoSlaTarget => 'Started, no SLA target';

  @override
  String get accDhDestinationAndVendor => 'Destination and vendor';

  @override
  String get accDhWorkshopName => 'Workshop name';

  @override
  String get accDhCity => 'City';

  @override
  String get accDhVendorContactName => 'Vendor contact name';

  @override
  String get accDhPhone => 'Phone';

  @override
  String get accDhEmail => 'Email';

  @override
  String get accDhWorkshopRegistrationTaxNo =>
      'Workshop registration / tax no.';

  @override
  String get accDhAssignedVendorInspector => 'Assigned vendor inspector';

  @override
  String get accDhUnassigned => 'Unassigned';

  @override
  String get accDhEditVendorDetails => 'Edit vendor details';

  @override
  String get accDhContactWorkshop => 'Contact workshop';

  @override
  String get accDhCancel => 'Cancel';

  @override
  String get accDhSaveVendor => 'Save vendor';

  @override
  String get accDhDispatchDetails => 'Dispatch details';

  @override
  String get accDhSentBy => 'Sent by';

  @override
  String get accDhDeparture => 'Departure';

  @override
  String get accDhCarrier => 'Carrier';

  @override
  String get accDhDriver => 'Driver';

  @override
  String get accDhRecoveryVehicle => 'Recovery vehicle';

  @override
  String get accDhOrigin => 'Origin';

  @override
  String get accDhDestination => 'Destination';

  @override
  String get accDhEstimatedArrival => 'Estimated arrival';

  @override
  String get accDhLiveStatus => 'Live status';

  @override
  String get accDhRecordDispatch => 'Record dispatch';

  @override
  String get accDhOdometerKm => 'Odometer (km)';

  @override
  String get accDhEngineHours => 'Engine hours';

  @override
  String get accDhFuel => 'Fuel %';

  @override
  String get accDhKeys => 'Keys';

  @override
  String get accDhDocumentsSentOnePerLine => 'Documents sent (one per line)';

  @override
  String get accDhAccessoriesChecklistOnePerLine =>
      'Accessories / checklist (one per line)';

  @override
  String get accDhOutgoingDamagePhotos => 'Outgoing damage photos';

  @override
  String get accDhOutgoingConditionSignedBy => 'Outgoing condition signed by';

  @override
  String get accDhOutgoingSignature => 'Outgoing signature';

  @override
  String get accDhSaveDispatch => 'Save dispatch';

  @override
  String get accDhVehicleHandoverCondition => 'Vehicle handover condition';

  @override
  String get accDhOdometer => 'Odometer';

  @override
  String get accDhFuel2 => 'Fuel';

  @override
  String get accDhDocumentsSent => 'Documents sent';

  @override
  String get accDhDocuments => 'documents';

  @override
  String get accDhAccessoriesChecklist => 'Accessories / checklist';

  @override
  String get accDhItems => 'items';

  @override
  String get accDhPhotos => 'photos';

  @override
  String get accDhWorkshopReceipt => 'Workshop receipt';

  @override
  String get accDhCompletedByVendor => 'Completed by vendor';

  @override
  String get accDhArrived => 'Arrived';

  @override
  String get accDhReceivedBy => 'Received by';

  @override
  String get accDhIncomingOdometer => 'Incoming odometer';

  @override
  String get accDhIncomingEngineHours => 'Incoming engine hours';

  @override
  String get accDhIncomingFuel => 'Incoming fuel';

  @override
  String get accDhConditionMatchesDispatch => 'Condition matches dispatch';

  @override
  String get accDhYes => 'Yes';

  @override
  String get accDhNo => 'No';

  @override
  String get accDhAdditionalDamageRemarks => 'Additional damage / remarks';

  @override
  String get accDhReceivingPhotos => 'Receiving photos';

  @override
  String get accDhCustodyAccepted => 'Custody accepted';

  @override
  String get accDhVendorReceiverSignature => 'Vendor receiver signature';

  @override
  String get accDhSenderDriverSignature => 'Sender / driver signature';

  @override
  String get accDhCompletedByVendor2 => 'Completed by vendor';

  @override
  String get accDhNoDispatchLegIsRecordedYet =>
      'No dispatch leg is recorded yet. Record the dispatch first; the receipt is signed against it.';

  @override
  String get accDhArrivedDateTime => 'Arrived date / time *';

  @override
  String get accDhReceivedByName => 'Received by (name) *';

  @override
  String get accDhDesignation => 'Designation *';

  @override
  String get accDhIncomingOdometerKm => 'Incoming odometer (km)';

  @override
  String get accDhIncomingFuel2 => 'Incoming fuel %';

  @override
  String get accDhUploadReceivingPhotos => 'Upload receiving photos *';

  @override
  String get accDhUploadSignedHandoverPaper => 'Upload signed handover paper *';

  @override
  String get accDhVendorReceiverSignature2 => 'Vendor receiver signature *';

  @override
  String get accDhSenderDriverSignatureCaptured =>
      'Sender / driver signature (captured)';

  @override
  String get accDhIAcceptCustodyOfThisVehicle =>
      'I accept custody of this vehicle';

  @override
  String get accDhSignAndAcceptVehicle => 'Sign and accept vehicle';

  @override
  String get accDhCompleteAllRequiredFieldsToEnable =>
      'Complete all required fields to enable';

  @override
  String get accDhMissing => 'Missing';

  @override
  String get accDhArrivedDateTime2 => 'Arrived date / time';

  @override
  String get accDhDesignation2 => 'Designation';

  @override
  String get accDhSignedHandoverPaper => 'Signed handover paper';

  @override
  String get accDhVendorReceiverSignature3 => 'Vendor receiver signature';

  @override
  String get accDhCustodyCheckbox => 'Custody checkbox';

  @override
  String get accDhComplete => 'Complete';

  @override
  String get accDhNext => 'Next';

  @override
  String get accDhPending => 'Pending';

  @override
  String get accDhDispatched => 'Dispatched';

  @override
  String get accDhArrived2 => 'Arrived';

  @override
  String get accDhSignedAcceptance => 'Signed acceptance';

  @override
  String get accDhVendorAssessmentQuotationStarts =>
      'Vendor assessment / quotation starts';

  @override
  String get accDhPick => 'Pick';

  @override
  String get accDhUseNow => 'Use now';

  @override
  String get accDhAttached => 'attached';

  @override
  String get accDhCamera => 'Camera';

  @override
  String get accDhGallery => 'Gallery';

  @override
  String get accTlAddTimelineNote => 'Add timeline note';

  @override
  String get accTlNote => 'Note';

  @override
  String get accTlSaveNote => 'Save note';

  @override
  String get accTlNotifyParticipants => 'Notify participants';

  @override
  String get accTlThisLogsTheNotificationOnThe =>
      'This logs the notification on the case ledger. Delivery to people is done by the server notification engine.';

  @override
  String get accTlSubject => 'Subject';

  @override
  String get accTlMessage => 'Message';

  @override
  String get accTlLogNotification => 'Log notification';

  @override
  String get accTlManageRecipientGroups => 'Manage recipient groups';

  @override
  String get accTlRecipientsAreSetByAdminPer =>
      'Recipients are set by Admin per event and role. The groups below are the roles each event reaches; membership comes from user profiles.';

  @override
  String get accTlVisibility => 'Visibility';

  @override
  String get accTlTime => 'Time';

  @override
  String get accTlBy => 'By';

  @override
  String get accTlTo => 'To';

  @override
  String get accTlStatus => 'Status';

  @override
  String get accTlElapsed => 'Elapsed';

  @override
  String get accTlCaseTimelineNotifications => 'Case timeline & notifications';

  @override
  String get accTlOpen => 'Open';

  @override
  String get accTlCurrentOwner => 'Current owner';

  @override
  String get accTlNextSla => 'Next SLA';

  @override
  String get accTlDueIn => 'Due in';

  @override
  String get accTlAddTimelineNote2 => 'Add timeline note';

  @override
  String get accTlNotifyParticipants2 => 'Notify participants';

  @override
  String get accTlNotProvisionedYetOnThisDatabase =>
      'not provisioned yet on this database';

  @override
  String get accTlCouldNotBeReadTheFeed =>
      'could not be read; the feed omits it';

  @override
  String get accTlCommunications => 'Communications';

  @override
  String get accTlEvidence => 'Evidence';

  @override
  String get accTlSlaClocks => 'SLA clocks';

  @override
  String get accTlDispatchLeg => 'Dispatch leg';

  @override
  String get accTlGpsFix => 'GPS fix';

  @override
  String get accTlTimeline => 'Timeline';

  @override
  String get accTlNotifications => 'Notifications';

  @override
  String get accTlParticipants => 'Participants';

  @override
  String get accTlAll => 'All';

  @override
  String get accTlActions => 'Actions';

  @override
  String get accTlDocuments => 'Documents';

  @override
  String get accTlSla => 'SLA';

  @override
  String get accTlEmails => 'Emails';

  @override
  String get accTlCompleted => 'Completed';

  @override
  String get accTlInTransit => 'In transit';

  @override
  String get accTlNoRecordedEventsForThisFilter =>
      'No recorded events for this filter.';

  @override
  String get accTlNotificationDeliveryLog => 'Notification delivery log';

  @override
  String get accTlNoNotificationsRecordedForThisCase =>
      'No notifications recorded for this case.';

  @override
  String get accTlTrigger => 'Trigger';

  @override
  String get accTlRecipients => 'Recipients';

  @override
  String get accTlChannel => 'Channel';

  @override
  String get accTlShowStatus => 'Show status';

  @override
  String get accTlViewAllNotifications => 'View all notifications';

  @override
  String get accTlManageRecipientGroups2 => 'Manage recipient groups';

  @override
  String get accTlRecipientsAreSetByAdminPer2 =>
      'Recipients are set by Admin per event and role.';

  @override
  String get accTlParticipantsAndOwnership => 'Participants and ownership';

  @override
  String get accTlBy2 => 'by';

  @override
  String get accTlTo2 => 'to';

  @override
  String get accTlSlaMet => 'SLA met';

  @override
  String get accDhChangeNotSaved => 'The change could not be saved. Try again.';

  @override
  String get accDhContactOpenFailed =>
      'The workshop contact could not be opened on this device.';

  @override
  String get accDhRecordDepartureFirst => 'Record the departure time first.';

  @override
  String get accTlLoadFailed => 'The timeline could not be loaded. Try again.';

  @override
  String accTlOverdueBy(String elapsed) {
    return 'Overdue $elapsed';
  }

  @override
  String tyreMockRecordsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tyres',
      one: '1 tyre',
      zero: 'No tyres',
    );
    return '$_temp0';
  }

  @override
  String get tyreMockTabAll => 'All';

  @override
  String get tyreMockTabInstalled => 'Installed';

  @override
  String get tyreMockTabRemoved => 'Removed';

  @override
  String get tyreMockTabScrapped => 'Scrapped';

  @override
  String get tyreMockShowingInstalled => 'Showing installed tyres';

  @override
  String get tyreMockShowingRemoved => 'Showing removed tyres';

  @override
  String get tyreMockShowingScrapped => 'Showing scrapped tyres';

  @override
  String get tyreMockShowingAll => 'Showing all tyres';

  @override
  String tyreMockLoadedAt(String time) {
    return 'Loaded $time';
  }

  @override
  String get tyreMockSortTooltip => 'Sort';

  @override
  String get tyreMockSortNewest => 'Newest fitted';

  @override
  String get tyreMockSortOldest => 'Oldest fitted';

  @override
  String tyreMockSitePill(String value) {
    return 'Site: $value';
  }

  @override
  String tyreMockRiskPill(String value) {
    return 'Risk: $value';
  }

  @override
  String get tyreMockMetricFitted => 'Fitted';

  @override
  String get tyreMockMetricRemoved => 'Removed';

  @override
  String get tyreMockMetricTread => 'Tread';

  @override
  String get tyreMockMetricKmRun => 'Km run';

  @override
  String tyreMockKmValue(String value) {
    return '$value km';
  }

  @override
  String tyreMockHoursValue(String value) {
    return '$value h';
  }

  @override
  String get tyreMockScanSerial => 'Scan tyre serial';

  @override
  String get tyreMockInspectionTitle => 'Tyre inspection';

  @override
  String get tyreMockInspectionProgress => 'Inspection progress';

  @override
  String tyreMockProgressComplete(int percent) {
    return '$percent% complete';
  }

  @override
  String get tyreMockMachineMeter => 'Machine meter';

  @override
  String get tyreMockPreviousTyre => 'Previous tyre';

  @override
  String get tyreMockNextTyre => 'Next tyre';

  @override
  String get fleetMockClassVehicles => 'Vehicles';

  @override
  String get fleetMockClassPlant => 'Plant and equipment';

  @override
  String get fleetMockClassStationary => 'Stationary';

  @override
  String fleetMockActiveAssets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active assets',
      one: '1 active asset',
      zero: 'No active assets',
    );
    return '$_temp0';
  }

  @override
  String get fleetMockScopeAllSites => 'All authorized sites';

  @override
  String get fleetMockScopeAllCountries => 'All countries';

  @override
  String get fleetMockScanAssetQr => 'Scan asset QR';

  @override
  String get fleetMockTabTimeline => 'Timeline';

  @override
  String get fleetMockTabCosts => 'Costs';

  @override
  String get fleetMockPeriodYtd => 'This year to date';

  @override
  String get fleetMockPeriod12m => 'Last 12 months';

  @override
  String get fleetMockPeriod90d => 'Last 90 days';

  @override
  String get fleetMockPeriod30d => 'Last 30 days';

  @override
  String get fleetMockTimelineAll => 'All events';

  @override
  String get fleetMockTimelineWorkOrders => 'Work orders';

  @override
  String get fleetMockTimelineInspections => 'Inspections';

  @override
  String get fleetMockTimelineWashes => 'Washes';

  @override
  String get fleetMockTimelineTyres => 'Tyres';

  @override
  String get fleetMockTimelineAccidents => 'Accidents';

  @override
  String get fleetMockEventWorkOrder => 'Job card opened';

  @override
  String get fleetMockEventInspection => 'Tyre inspection';

  @override
  String get fleetMockEventWash => 'Vehicle wash';

  @override
  String get fleetMockEventTyreFitted => 'Tyre fitted';

  @override
  String get fleetMockEventTyreRemoved => 'Tyre removed';

  @override
  String get fleetMockEventAccident => 'Accident reported';

  @override
  String fleetMockEventPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '1 photo',
    );
    return '$_temp0';
  }

  @override
  String get fleetMockTimelineEmptyTitle => 'No history in this period';

  @override
  String get fleetMockTimelineEmptyBody =>
      'Nothing was recorded for this asset in the selected period.';

  @override
  String get fleetMockTimelinePartial =>
      'Some history could not be loaded. The list may be incomplete.';

  @override
  String get fleetMockSnapshotTitle => 'Financial snapshot';

  @override
  String get fleetMockOpenFinReport => 'Open full financial report';

  @override
  String get fleetMockFinReportTitle => 'Financial report';

  @override
  String fleetMockFinScopeNote(String currency) {
    return 'Single-asset report, values shown only in $currency';
  }

  @override
  String fleetMockFinVsYear(String year) {
    return 'vs same period $year';
  }

  @override
  String get fleetMockFinTotalOperating => 'Total operating cost';

  @override
  String get fleetMockFinMaintenance => 'Maintenance';

  @override
  String get fleetMockFinCostPerKm => 'Cost per km';

  @override
  String get fleetMockFinCostPerHour => 'Cost per engine hour';

  @override
  String get fleetMockFinDowntime => 'Downtime';

  @override
  String fleetMockFinHours(String hours) {
    return '$hours hours';
  }

  @override
  String get fleetMockFinNotMeasurable => 'Not measurable';

  @override
  String get fleetMockFinNoKmReadings =>
      'Needs two odometer readings in the period';

  @override
  String get fleetMockFinNotRecorded => 'Not recorded';

  @override
  String get fleetMockFinNoComparison => 'No data for comparison';

  @override
  String get fleetMockFinCostTrend => 'Cost trend';

  @override
  String fleetMockFinMonthlyCost(String currency) {
    return 'Monthly cost ($currency)';
  }

  @override
  String get fleetMockFinComposition => 'Cost composition';

  @override
  String get fleetMockFinBucketParts => 'Spare parts';

  @override
  String get fleetMockFinBucketLubricants => 'Oil and lubricants';

  @override
  String get fleetMockFinBucketTyres => 'Tyres';

  @override
  String get fleetMockFinBucketLabour => 'Labour';

  @override
  String get fleetMockFinRecentEntries => 'Recent cost entries';

  @override
  String fleetMockFinViewAll(int count) {
    return 'View all cost entries ($count)';
  }

  @override
  String get fleetMockFinShowFewer => 'Show fewer';

  @override
  String fleetMockFinLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lines',
      one: '1 line',
    );
    return '$_temp0';
  }

  @override
  String get fleetMockFinExport => 'Export report';

  @override
  String get fleetMockFinExportError =>
      'The report could not be exported. Try again.';

  @override
  String get fleetMockFinNoCostTitle => 'No cost recorded';

  @override
  String get fleetMockFinNoCostBody =>
      'No expense lines or job card labour were recorded for this asset in the selected period.';

  @override
  String get fleetMockFinMixedTitle => 'More than one currency';

  @override
  String fleetMockFinMixedBody(String currencies) {
    return 'This asset\'s cost lines use $currencies. Totals are never added across currencies. Choose one country to see its figures.';
  }

  @override
  String get fleetMockFinLabourMissing =>
      'Labour from job cards is not included.';

  @override
  String get fleetMockFinSourceNote =>
      'Parts, oil and tyres from the expense grid. Labour and downtime from job cards. No budget is recorded for this asset.';

  @override
  String get fleetMockFinMeters => 'Meters in period';

  @override
  String get fleetMockFinDistance => 'Distance';

  @override
  String get fleetMockFinRunningHours => 'Engine hours';

  @override
  String get myWorkAllSites => 'All assigned sites';

  @override
  String myWorkAnswered(int answered, int total) {
    return '$answered/$total answered';
  }

  @override
  String get myWorkApprovalQueues => 'Approval queues';

  @override
  String get myWorkAssignedTo => 'Assigned to';

  @override
  String get myWorkChecklistApprovals => 'General checklist approvals';

  @override
  String get myWorkCompletedEmpty => 'No completed work yet';

  @override
  String myWorkContentAvailable(String languages) {
    return '$languages content available';
  }

  @override
  String get myWorkContentLanguage => 'Checklist content language';

  @override
  String get myWorkDayEmpty => 'Nothing planned for this day';

  @override
  String get myWorkDraftSaved => 'Draft saved';

  @override
  String myWorkDueOn(String date) {
    return 'Due $date';
  }

  @override
  String get myWorkDueToday => 'Due today';

  @override
  String get myWorkEmptyBody =>
      'Work assigned to you or your role appears here.';

  @override
  String get myWorkEmptyFiltered => 'No work matches this filter';

  @override
  String get myWorkEmptyTitle => 'Nothing assigned';

  @override
  String get myWorkFieldPlanTitle => 'Today\'s field plan';

  @override
  String get myWorkFilterAll => 'All types';

  @override
  String get myWorkFilterTooltip => 'Filter by type';

  @override
  String get myWorkHistory => 'View my work history';

  @override
  String get myWorkInspectionApprovals => 'Tyre inspection approvals';

  @override
  String get myWorkKindChecklist => 'Checklist';

  @override
  String get myWorkKindCorrective => 'Corrective action';

  @override
  String get myWorkKindDraft => 'Checklist draft';

  @override
  String get myWorkKindInspection => 'Tyre inspection';

  @override
  String get myWorkKindWorkOrder => 'Work order';

  @override
  String myWorkLateDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String myWorkLateHours(int count) {
    return '$count h';
  }

  @override
  String myWorkLateMinutes(int count) {
    return '$count min';
  }

  @override
  String get myWorkLoadError => 'My work could not be loaded right now.';

  @override
  String get myWorkNoDueDate => 'No due date';

  @override
  String get myWorkNotRecorded => 'Not recorded';

  @override
  String get myWorkOverdueBy => 'Overdue by';

  @override
  String myWorkPartial(String sources) {
    return 'Some work could not be checked: $sources.';
  }

  @override
  String get myWorkPriority => 'Priority';

  @override
  String get myWorkReportIssue => 'Report an issue';

  @override
  String get myWorkResume => 'Resume';

  @override
  String get myWorkRetry => 'Retry';

  @override
  String get myWorkSearchHint => 'Search task, asset or site';

  @override
  String get myWorkSearchTooltip => 'Search';

  @override
  String get myWorkSectionComingUp => 'Coming up';

  @override
  String get myWorkSectionCompleted => 'Completed';

  @override
  String get myWorkSectionDueToday => 'Due today';

  @override
  String get myWorkSectionInProgress => 'In progress';

  @override
  String get myWorkSectionOverdue => 'Overdue';

  @override
  String get myWorkSectionWorkOrders => 'Work orders';

  @override
  String get myWorkSourceApprovals => 'approval queues';

  @override
  String get myWorkSourceChecklists => 'checklists';

  @override
  String get myWorkSourceCorrective => 'corrective actions';

  @override
  String get myWorkSourceDrafts => 'drafts on this device';

  @override
  String get myWorkSourcePlans => 'inspection plans';

  @override
  String get myWorkSourceWorkOrders => 'work orders';

  @override
  String get myWorkStart => 'Start';

  @override
  String get myWorkStartInspection => 'Start inspection';

  @override
  String get myWorkStatAssigned => 'Assigned';

  @override
  String get myWorkStatCompleted => 'Completed';

  @override
  String get myWorkStatDueToday => 'Due today';

  @override
  String get myWorkStatOverdue => 'Overdue';

  @override
  String get myWorkStatTasks => 'Tasks';

  @override
  String get myWorkStateCompleted => 'Completed';

  @override
  String get myWorkStateDueToday => 'Due today';

  @override
  String get myWorkStateInProgress => 'In progress';

  @override
  String get myWorkStateOverdue => 'Overdue';

  @override
  String get myWorkStateUpcoming => 'Upcoming';

  @override
  String get myWorkStatus => 'Status';

  @override
  String myWorkSyncPending(int count) {
    return '$count waiting to sync';
  }

  @override
  String get myWorkTabAssigned => 'Assigned';

  @override
  String get myWorkTabCompleted => 'Completed';

  @override
  String get myWorkTabInProgress => 'In progress';

  @override
  String get myWorkTasksTitle => 'My tasks';

  @override
  String get myWorkTyreWorkflowTag => 'Specialised tyre workflow';

  @override
  String get myWorkView => 'View';

  @override
  String get clMockDueNow => 'Due now';

  @override
  String get clMockDueTomorrow => 'Due tomorrow';

  @override
  String clMockDueOn(String date) {
    return 'Due $date';
  }

  @override
  String get clMockCadenceDaily => 'Daily';

  @override
  String get clMockCadenceWeekly => 'Weekly';

  @override
  String get clMockCadenceMonthly => 'Monthly';

  @override
  String clMockCadenceEveryDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count days',
      one: 'Every day',
    );
    return '$_temp0';
  }

  @override
  String get clMockMeterRowTitle => 'Odometer & hour-meter reading';

  @override
  String clMockMeterLastRecorded(String date) {
    return 'Last recorded $date';
  }

  @override
  String get clMockMeterNoReading => 'No reading recorded yet';

  @override
  String get clMockMeterRecord => 'Record';

  @override
  String get clMockPendingApproval => 'Pending approval';

  @override
  String get clMockAwaitingYourApproval => 'Awaiting your approval';

  @override
  String get clMockReviewerLabel => 'Reviewer';

  @override
  String clMockSubmittedOn(String date) {
    return 'Submitted $date';
  }

  @override
  String clMockFilledBy(String name) {
    return 'Filled by $name';
  }

  @override
  String get clMockOperatorSignatureCaptured => 'Operator signature captured';

  @override
  String get clMockOperatorSignatureMissing => 'No operator signature';

  @override
  String get clMockRungInProgress => 'In progress';

  @override
  String get clMockRungPending => 'Pending';

  @override
  String get clMockInspectionOutcome => 'Inspection outcome';

  @override
  String get clMockPass => 'Pass';

  @override
  String get clMockFail => 'Fail';

  @override
  String get clMockNotApplicable => 'N/A';

  @override
  String get clMockNoChecksScored => 'This sheet has no pass or fail checks';

  @override
  String get clMockRequiredFields => 'Required fields';

  @override
  String get clMockPhotos => 'Photos';

  @override
  String get clMockSignatures => 'Signatures';

  @override
  String get clMockFindingsTitle => 'Findings requiring review';

  @override
  String clMockFindingNote(String note) {
    return 'Note: $note';
  }

  @override
  String clMockPhotosAttached(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos attached',
      one: '1 photo attached',
      zero: 'No photos attached',
    );
    return '$_temp0';
  }

  @override
  String get clMockSectionGeneral => 'General';

  @override
  String clMockSectionFindings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count findings',
      one: '1 finding',
    );
    return '$_temp0';
  }

  @override
  String clMockSectionPassed(int passed, int total) {
    return '$passed/$total passed';
  }

  @override
  String get clMockSectionComplete => 'Complete';

  @override
  String clMockSectionAnswered(int answered, int total) {
    return '$answered/$total answered';
  }

  @override
  String get clMockViewAllAnswers => 'View all checklist answers';

  @override
  String get clMockHideAllAnswers => 'Hide checklist answers';

  @override
  String get clMockReviewerAction => 'Reviewer action';

  @override
  String get clMockDecisionNote => 'Decision note';

  @override
  String get clMockDecisionNoteHint => 'Required when returning for correction';

  @override
  String get clMockReturnForCorrection => 'Return for correction';

  @override
  String get clMockApprove => 'Approve';

  @override
  String get clMockApproveNeeds => 'Sign and enter your name to approve';

  @override
  String get clMockDecisionRecorded =>
      'Decision, note, signature and time are recorded.';

  @override
  String get clMockSavedSignatureApplied =>
      'Your saved signature is filled in. Approving still needs your press.';

  @override
  String get clMockProfileVerified => 'Verified account';

  @override
  String get clMockPendingDrafts => 'Pending drafts';

  @override
  String get clMockActiveSite => 'Active site';

  @override
  String get clMockCountryCurrency => 'Country & currency';

  @override
  String get clMockRolesAccess => 'My roles & access';

  @override
  String clMockModuleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modules',
      one: '1 module',
    );
    return '$_temp0';
  }

  @override
  String get clMockChecklistLanguage => 'Checklist content language';

  @override
  String get clMockChecklistLanguageCaption => 'Independent from app language';

  @override
  String get clMockSectionSecurity => 'Security & identity';

  @override
  String get clMockSavedSignature => 'My saved signature';

  @override
  String get clMockSignatureNotSaved => 'Not saved';

  @override
  String get clMockSignatureCaptured => 'Captured';

  @override
  String clMockSignatureCapturedOn(String date) {
    return 'Captured · updated $date';
  }

  @override
  String get clMockSignatureSheetHint =>
      'Approval screens fill this in for you. You still press Approve yourself.';

  @override
  String get clMockSignatureSave => 'Save as my signature';

  @override
  String get clMockSignatureRemove => 'Remove saved signature';

  @override
  String get clMockSignatureRemoveTitle => 'Remove your saved signature?';

  @override
  String get clMockSignatureRemoveMessage =>
      'Approvals will start with a blank signature box until you save a new one.';

  @override
  String get clMockSignatureSaveFailed =>
      'Could not update your signature. Check your connection and try again.';

  @override
  String get clMockOfflineDrafts => 'Offline drafts';

  @override
  String clMockDraftsStored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stored on this device',
      one: '1 stored on this device',
      zero: 'None',
    );
    return '$_temp0';
  }

  @override
  String myWorkFixIncomplete(String sources) {
    return 'Only part of your $sources could be loaded, so some work may be missing.';
  }

  @override
  String get assetsFixFinIncompleteTitle => 'Figures are incomplete';

  @override
  String assetsFixFinIncompleteBody(int n) {
    return 'Figures are incomplete: more than $n entries were recorded for this asset in this window, so totals are not shown. Choose a shorter period.';
  }

  @override
  String get clFixMeterUnreadable => 'Could not check last reading';

  @override
  String get assetsFixFinUnlabelledTitle => 'Currency not recorded';

  @override
  String assetsFixFinUnlabelledBody(int n) {
    return 'Cost lines without a currency in this period: $n. Totals are not shown because their currency is unknown.';
  }

  @override
  String assetsFixChartSummary(int months, String month, String value) {
    return 'Monthly cost chart, $months months. Highest month: $month, $value.';
  }

  @override
  String assetsFixChartSummaryEmpty(int months) {
    return 'Monthly cost chart, $months months. No cost recorded.';
  }

  @override
  String get profileFixSignatureCouldNotCheck => 'Could not check';

  @override
  String get profileFixSignatureRemoveFailed =>
      'Could not remove your signature. Check your connection and try again.';

  @override
  String get designAccZoneArea => 'Area';

  @override
  String get designAccZoneDamageType => 'Damage type';

  @override
  String get designAccZoneLevel => 'Level';

  @override
  String get designAccZoneCorrectionNote => 'Correction note (optional)';

  @override
  String get designAccZoneNote => 'Note (optional)';

  @override
  String get designAccZonePhotoUpdateFailed =>
      'The close-up damage photos could not be updated.';

  @override
  String get designAccZoneSelectedArea => 'Selected area';

  @override
  String designAccZoneSelectedAreaNumber(int number) {
    return 'Selected area $number';
  }

  @override
  String get designAccZoneFinderSuggestion => 'Finder suggestion';

  @override
  String get designAccZoneConfirm => 'Confirm';

  @override
  String get designAccZoneCorrect => 'Correct';

  @override
  String get designAccZoneConfirmedByReporter => 'Confirmed by reporter';

  @override
  String get designAccZoneCorrectedByReporter => 'Corrected by reporter';

  @override
  String get designAccZoneCloseUpPhotos => 'Close-up damage photos';

  @override
  String get designAccZoneAddedFromEvidence => 'Added from the evidence step';

  @override
  String designAccZoneAttachedCount(int count) {
    return '$count attached';
  }

  @override
  String get designAccZoneAddCloseUp => 'Add close-up photo';

  @override
  String get designAccZoneAddAnother => 'Add another';

  @override
  String get designAccZoneSaveAndContinue => 'Save area and continue';

  @override
  String get designAccZoneRemove => 'Remove';

  @override
  String get designAccZoneSaveMarked => 'Save marked area';

  @override
  String get designAccDamageTypeDent => 'Dent';

  @override
  String get designAccDamageTypeScratch => 'Scratch';

  @override
  String get designAccDamageTypeCracked => 'Cracked';

  @override
  String get designAccDamageTypeBroken => 'Broken';

  @override
  String get designAccDamageTypeMissing => 'Missing';

  @override
  String get designAccDamageTypeBent => 'Bent';

  @override
  String get designAccDamageTypeOther => 'Other';

  @override
  String designAccReportStepLead(int step) {
    return 'Step $step';
  }

  @override
  String designAccReportStepTail(int total, String label) {
    return ' of $total: $label';
  }

  @override
  String get designAccReportStepIdentifyAsset => 'Identify asset';

  @override
  String get designAccReportStepIncident => 'Incident details';

  @override
  String get designAccReportStepPeople => 'People and authority';

  @override
  String get designAccReportStepDamage => 'Mark damage';

  @override
  String get designAccReportStepEvidence => 'Evidence';

  @override
  String get designAccReportStepDocuments => 'Documents';

  @override
  String get designAccReportStepReview => 'Review and submit';

  @override
  String get designAccReportStepDone => 'Completed';

  @override
  String get designAccReportStepCurrent => 'Current step';

  @override
  String get designAccReportStepTodo => 'Not started';

  @override
  String get accClaimTitle => 'Register insurance claim';

  @override
  String get accClaimRouteInternal => 'Internal workshop repair assessment';

  @override
  String get accClaimRouteOnSite => 'On-site repair assessment';

  @override
  String get accClaimDocAccidentReport => 'Accident report PDF';

  @override
  String get accClaimDocFleetValidation => 'Fleet validation';

  @override
  String get accClaimDocWorkshopAssessment => 'Workshop assessment PDF';

  @override
  String get accClaimDocDamagePhotos => 'Damage photographs';

  @override
  String get accClaimDocPoliceNajm => 'Police / Najm report';

  @override
  String get accClaimDocRegistration => 'Vehicle registration';

  @override
  String get accClaimDocLicence => 'Driving licence';

  @override
  String get accClaimDocPolicy => 'Policy document';

  @override
  String get accClaimDocReceived => 'Received';

  @override
  String get accClaimDocMissing => 'Missing';

  @override
  String accClaimDocCount(int count) {
    return '$count received';
  }

  @override
  String accClaimProgress(int received, int total) {
    return '$received of $total required documents';
  }

  @override
  String get accClaimLockedHint => 'Complete all required documents to enable';

  @override
  String get accClaimNumberPending => 'Added when the insurer issues it';

  @override
  String get accClaimNumberOptional => 'Insurer claim number (optional)';

  @override
  String get accClaimEditDetails => 'Edit claim details';

  @override
  String get accClaimDoneEditing => 'Done editing';

  @override
  String get accClaimStatus => 'Claim status';

  @override
  String get accClaimStatusNotRegistered => 'Not registered';

  @override
  String get accClaimStatusRegistered => 'Registered';

  @override
  String get accClaimUpdateRecoveryLink => 'Update recovery amount';

  @override
  String get accClaimSourceInsurer => 'Insurer';

  @override
  String get accClaimSourceThirdParty => 'Third party';

  @override
  String get accClaimSourceDriver => 'Driver';

  @override
  String get accClaimSourceOther => 'Other';

  @override
  String accClaimNotifyPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
    );
    return '$_temp0';
  }

  @override
  String get accClaimNotifyVisibility => 'For visibility';

  @override
  String get accClaimTeamFleet => 'Fleet';

  @override
  String get accClaimTeamWorkshop => 'Workshop';

  @override
  String get accClaimTeamInsurance => 'Insurance';

  @override
  String get accClaimTeamCommandCenter => 'Command Center';

  @override
  String get accClaimTeamPmvManager => 'PMV Manager';

  @override
  String get accClaimRegisterShort => 'Register claim';

  @override
  String accClaimRegisterConfirmNoNumber(String insurer, String policyNo) {
    return 'The claim for $insurer under policy $policyNo will be registered on the case. Add the insurer\'s claim number when it is issued. This cannot be undone from the app.';
  }

  @override
  String get accClaimRegisteredNoNumberSnack =>
      'Claim registered with the insurer.';

  @override
  String accRptPlateChip(String plate) {
    return 'Plate $plate';
  }

  @override
  String get accRptSelectedAsset => 'Selected asset';

  @override
  String get accRptReadOnly => 'Read-only';

  @override
  String get accRptIncidentSiteInfo =>
      'The incident site is where the accident happened. It is recorded separately and is never copied from the asset\'s home site.';

  @override
  String get accRptSelectIncidentSite => 'Select incident site / location';

  @override
  String get accRptSiteSheetTitle => 'Incident site / location';

  @override
  String get accRptSiteSheetHint => 'Search a fleet site or type a location';

  @override
  String accRptUseTypedSite(String site) {
    return 'Use \"$site\"';
  }

  @override
  String get accRptFleetSites => 'Fleet sites';

  @override
  String get accRptNoFleetSites =>
      'No fleet site matches. Type the site or location above.';

  @override
  String get accRptScanAsset => 'Scan asset QR / barcode';

  @override
  String get accRptScanHint =>
      'Point the camera at the QR code or barcode on the asset.';

  @override
  String get accRptScanCameraUnavailable =>
      'The camera is not available. Type the asset code below instead.';

  @override
  String get accRptScanTypeCode => 'Or type the asset code';

  @override
  String get accRptScanFindAsset => 'Find asset';

  @override
  String accRptScanNotFound(String code) {
    return '$code is not a single fleet asset. Pick it from the matches below.';
  }

  @override
  String get accRptTitle => 'Report Accident';

  @override
  String get accountDeletionCopyCatalog =>
      'title=Delete my account~subtitle=Request deletion of your account and personal data~intro=This submits a request for an administrator to delete your account and the personal data associated with it. It does not delete your account instantly.~what=Your access to the app is revoked on request. Personal profile data is deleted; some fleet records created for your organisation may be retained as business or audit records and de-identified from your profile.~timeline=Verified requests are completed within about 30 days.~reason=Reason (optional)~confirm=Type DELETE to confirm~word=DELETE~submit=Submit deletion request~cancel=Cancel~successTitle=Request submitted~successBody=Your account deletion request has been recorded. An administrator will action it within about 30 days.~errorTitle=Could not submit request~mismatch=Type DELETE exactly to confirm.~unavailable=Account deletion is not available right now. Please email us to request deletion.~failed=Could not submit your request. Please try again.~ok=OK';

  @override
  String get homeOperationalSummary => 'Operational summary';

  @override
  String get homeInspectionsDue => 'Inspections due';

  @override
  String get homeTyresNeedAttention => 'Tyres need attention';

  @override
  String get homeApprovalsAwaitingYou => 'Approvals awaiting you';

  @override
  String homePlanMoreToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more today',
      one: '1 more today',
    );
    return '$_temp0';
  }

  @override
  String get profileAssignedTasks => 'Assigned tasks';

  @override
  String get profileMyActivity => 'My activity';

  @override
  String get tyreRecordsExportAction => 'Export';

  @override
  String get tyreRecordsExportStatus => 'Status';

  @override
  String tyreRecordsExportNote(int shown, int total) {
    return '$shown of $total tyre records loaded on this device';
  }

  @override
  String get tyreRecordsExportError =>
      'Could not create the export. Please try again.';

  @override
  String get fleet360TabDocuments => 'Documents';

  @override
  String fleet360AlertServiceDueKm(String km) {
    return 'Service due in $km km';
  }

  @override
  String fleet360AlertServiceDueHours(String hours) {
    return 'Service due in $hours h';
  }

  @override
  String fleet360AlertServiceDueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Service due in $days days',
      one: 'Service due tomorrow',
      zero: 'Service due today',
    );
    return '$_temp0';
  }

  @override
  String get fleet360AlertServiceOverdue => 'Service overdue';

  @override
  String fleet360AlertTyreActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tyre actions',
      one: '1 tyre action',
    );
    return '$_temp0';
  }

  @override
  String get fleet360EventInspectionDone => 'Tyre inspection completed';

  @override
  String get fleet360EventWashDone => 'Wash completed';

  @override
  String fleet360EventTyreFittedAt(String position) {
    return 'Tyre fitted at $position';
  }

  @override
  String fleet360EventTyreRemovedFrom(String position) {
    return 'Tyre removed from $position';
  }

  @override
  String fleet360EventSerial(String serial) {
    return 'Serial: $serial';
  }

  @override
  String fleet360EventAccidentCase(String reference) {
    return 'Accident case $reference';
  }

  @override
  String fleet360EventAccidentCaseClosed(String reference) {
    return 'Accident case $reference closed';
  }

  @override
  String fleet360SnapshotTitle(String year) {
    return 'Financial snapshot, $year year to date';
  }

  @override
  String get fleet360TotalMaintenance => 'Total maintenance';

  @override
  String get fleet360BucketExternal => 'External repairs';

  @override
  String get fleet360ShareError =>
      'The summary could not be shared. Try again.';

  @override
  String get fleet360DocRegistration => 'Registration';

  @override
  String get fleet360DocInsurance => 'Insurance';

  @override
  String get fleet360DocOperatingCard => 'Operating card';

  @override
  String get fleet360DocDriverLicence => 'Driver licence';

  @override
  String fleet360DocIssued(String date) {
    return 'Issued $date';
  }

  @override
  String fleet360DocExpires(String date) {
    return 'Expires $date';
  }

  @override
  String get fleet360DocExpired => 'Expired';

  @override
  String get fleet360DocExpiringSoon => 'Expiring soon';

  @override
  String get fleet360DocValid => 'Valid';

  @override
  String get fleet360DocNoExpiry => 'No expiry recorded';

  @override
  String get fleet360DocsEmptyTitle => 'No documents recorded';

  @override
  String get fleet360DocsEmptyBody =>
      'No registration, insurance, operating card or licence details are recorded for this asset.';

  @override
  String get inspectionModuleTyre => 'Tyre inspection';

  @override
  String get inspectionModuleMachine => 'Machine inspection';

  @override
  String get fleetListDueSoon => 'Due soon';

  @override
  String get fleetListDueSoonUnavailable => 'Due items could not be checked';

  @override
  String get fleetListFiltersTitle => 'Filters';

  @override
  String fleetListFiltersActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filters, $count active',
      one: 'Filters, 1 active',
      zero: 'Filters',
    );
    return '$_temp0';
  }

  @override
  String get fleetListSortAssetNo => 'Asset number';

  @override
  String get fleetListSortServiceDue => 'Service due first';

  @override
  String get fleetListSortTyreActions => 'Most tyre actions';

  @override
  String get pushNotificationOpen => 'Open';

  @override
  String get pushNotificationFallbackTitle => 'New notification';

  @override
  String get pmWoStatusNew => 'New';

  @override
  String get pmWoStatusAssigned => 'Assigned';

  @override
  String get pmWoStatusInProgress => 'In Progress';

  @override
  String get pmWoStatusWaitingForParts => 'Waiting for Parts';

  @override
  String get pmWoStatusQualityInspection => 'Quality Inspection';

  @override
  String get pmWoStatusCompleted => 'Completed';

  @override
  String get pmWoStatusClosed => 'Closed';

  @override
  String get pmWoStatusCancelled => 'Cancelled';

  @override
  String get pmWoStatusOverdue => 'Overdue';

  @override
  String get pmWoStatusOnHold => 'On Hold';

  @override
  String get pmWoStatusOpen => 'Open';

  @override
  String get recordsRiskLow => 'Low';

  @override
  String get recordsRiskMedium => 'Medium';

  @override
  String get recordsRiskHigh => 'High';

  @override
  String get recordsRiskCritical => 'Critical';

  @override
  String get problemReportAction => 'Report a problem';

  @override
  String get problemReportSectionHelp => 'Help';

  @override
  String get problemReportIntro =>
      'Tell us in one sentence what went wrong. The app version, your phone model and this screen are sent with it automatically.';

  @override
  String get problemReportDescriptionLabel => 'What went wrong?';

  @override
  String get problemReportDescriptionHint =>
      'For example: the tyre list stays empty after I choose a site';

  @override
  String get problemReportDescriptionTooShort =>
      'Write at least 10 characters so the team can understand the problem.';

  @override
  String get problemReportDescriptionTooLong =>
      'Keep it under 2000 characters.';

  @override
  String get problemReportTypeLabel => 'Type of problem';

  @override
  String get problemReportTypeRequired => 'Choose the type of problem.';

  @override
  String get problemReportTypeBug => 'Something is broken';

  @override
  String get problemReportTypeData => 'The data looks wrong';

  @override
  String get problemReportTypeAccess => 'I cannot open something';

  @override
  String get problemReportTypeSlow => 'It is too slow';

  @override
  String get problemReportTypeOther => 'Something else';

  @override
  String get problemReportSeverityLabel =>
      'How much does it block you? (optional)';

  @override
  String get problemReportSeverityLow => 'Low: a small annoyance';

  @override
  String get problemReportSeverityMedium => 'Medium: slows my work';

  @override
  String get problemReportSeverityHigh => 'High: I cannot finish my work';

  @override
  String get problemReportSeverityCritical =>
      'Critical: many people are blocked';

  @override
  String get problemReportAttachedTitle => 'Sent with your report';

  @override
  String get problemReportAttachedVersion => 'App version';

  @override
  String get problemReportAttachedDevice => 'Phone';

  @override
  String get problemReportAttachedScreen => 'Screen';

  @override
  String get problemReportSend => 'Send report';

  @override
  String get problemReportSentTitle => 'Report sent';

  @override
  String get problemReportSentMessage =>
      'Thank you. The team will look at it, and you will get a message in the app when it is fixed.';

  @override
  String get problemReportNeedsSignal =>
      'No signal. Your report was not sent. Send it again when you have signal.';

  @override
  String get problemReportSignedOut => 'Please sign in again to send a report.';

  @override
  String get problemReportNotAllowed =>
      'Your account cannot send reports. Please speak to your administrator.';

  @override
  String get problemReportTooMany =>
      'You have sent many reports in the last hour. Please try again later.';

  @override
  String get problemReportInvalid =>
      'The report could not be accepted. Check the description and try again.';

  @override
  String get problemReportUnavailable =>
      'Reporting is not available on this server yet.';

  @override
  String get problemReportFailed =>
      'Your report could not be sent. Please try again.';

  @override
  String get qrLoginAction => 'Sign in on a computer';

  @override
  String get qrLoginScanIntro =>
      'On the computer, open the TyrePulse sign-in page and choose the phone code. Then point this camera at the code on the screen.';

  @override
  String get qrLoginConfirmTitle => 'Sign in on this computer?';

  @override
  String qrLoginConfirmMessage(String name) {
    return 'Sign in to TyrePulse on this computer as $name?';
  }

  @override
  String get qrLoginYourAccount => 'your account';

  @override
  String get qrLoginApprove => 'Approve';

  @override
  String get qrLoginSending => 'Sending your answer...';

  @override
  String get qrLoginWaiting => 'Waiting for your answer';

  @override
  String get qrLoginApprovedTitle => 'Computer signed in';

  @override
  String get qrLoginApprovedMessage =>
      'TyrePulse will open on the computer in a few seconds. If you did not mean to do this, sign out on the computer.';

  @override
  String get qrLoginDeclinedTitle => 'Sign-in declined';

  @override
  String get qrLoginDeclinedMessage =>
      'The computer was not signed in, and this code cannot be used again.';

  @override
  String get qrLoginFailedTitle => 'Computer not signed in';

  @override
  String get qrLoginNotACodeTitle => 'Not a sign-in code';

  @override
  String get qrLoginNotACodeMessage =>
      'This is not a TyrePulse computer sign-in code. Scan the code shown on the TyrePulse sign-in page.';

  @override
  String get qrLoginExpired =>
      'This code has expired. Codes last two minutes. Refresh the code on the computer and scan again.';

  @override
  String get qrLoginInvalid =>
      'This code was not recognised. Refresh the code on the computer and scan again.';

  @override
  String get qrLoginConsumed =>
      'This code was already used to sign in. Refresh the code on the computer if you need to sign in again.';

  @override
  String get qrLoginAlreadyDecided =>
      'This code was already answered. Refresh the code on the computer and scan again.';

  @override
  String get qrLoginNotAllowed =>
      'Your account is not approved or is locked, so it cannot sign in a computer. Please speak to your administrator.';

  @override
  String get qrLoginSignedOut =>
      'You are signed out on this phone. Sign in here first, then scan the code again.';

  @override
  String get qrLoginNeedsSignal =>
      'No connection. Move to an area with signal and scan the code again before it expires.';

  @override
  String get qrLoginUnavailable =>
      'Computer sign-in is not available on this server yet.';

  @override
  String get qrLoginFailed =>
      'Something went wrong. Refresh the code on the computer and try again.';

  @override
  String get qrLoginScanAgain => 'Scan another code';

  @override
  String get qrLoginChecking => 'Checking the code...';

  @override
  String qrLoginBrowserOnOs(String browser, String os) {
    return '$browser on $os';
  }

  @override
  String get qrLoginUnknownBrowser => 'Unknown browser';

  @override
  String qrLoginIpAddress(String ip) {
    return 'IP address: $ip';
  }

  @override
  String qrLoginRequestedAgo(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Requested $seconds seconds ago',
      one: 'Requested 1 second ago',
    );
    return '$_temp0';
  }

  @override
  String get qrLoginWarning =>
      'Only approve if you are signing in on this computer yourself right now.';

  @override
  String get qrLoginPickNumber => 'Tap the number shown on the computer';

  @override
  String qrLoginApproveNumber(String number) {
    return 'Approve with number $number';
  }

  @override
  String get qrLoginDecline => 'Decline';

  @override
  String get qrLoginMismatch =>
      'That number did not match. The code is cancelled; make a new one on the computer.';

  @override
  String get qrLoginAdmin =>
      'QR sign-in is not available for administrator accounts. Sign in with your password.';

  @override
  String get checklistDetailTitle => 'Checklist details';

  @override
  String checklistDetailSubmittedOn(String date) {
    return 'Submitted $date';
  }

  @override
  String get checklistDetailReviewNote => 'Reviewer note';

  @override
  String get checklistDetailOpen => 'Open checklist';

  @override
  String checklistDetailScoreOnly(int pct) {
    return 'Score: $pct%';
  }

  @override
  String get checklistDetailPhotoUnavailable =>
      'Photo not available on this device';

  @override
  String get workshopStatusCopyCatalog =>
      'title=Workshop Status~subtitle=Vehicles in the daily workshop report~noAccess=You do not have access to Workshop Status. Ask your administrator.~loading=Loading workshop vehicles~loadFailed=The workshop vehicles could not be loaded.~searchHint=Search asset, site, stage, MR or PO~mine=Mine~all=All~vehicles=Vehicles~notUpdatedToday=Not updated today~neverUpdated=Never updated~truncated=Only part of the report could be loaded. Narrow the search or try again later.~emptyMineTitle=No vehicles assigned to you~emptyMineMessage=No vehicle in the current report names you as responsible.~emptyTitle=No vehicles to show~emptyMessage=No vehicle in the current report matches.~showAll=Show all vehicles~noAsset=No asset code~assignedToYou=Assigned to you~assignedToSomeone=Assigned to someone else~unassigned=Not assigned~responsible=Responsible~assignToMe=Assign to me~noStage=No stage~daysUnknown=Days down not known~daysDown=days down~released=Released~nothingChanged=Nothing has changed.~saved=Vehicle updated.~saveFailed=The update could not be saved. Try again.~staleTitle=Updated by someone else~staleMessage=This vehicle was updated by someone else after you opened it. Reload to see the latest details, then make your change again.~cancel=Cancel~reload=Reload~goneMessage=This vehicle is no longer in the report you can see.~discardTitle=Discard changes?~discardMessage=Your changes to this vehicle have not been saved.~keepEditing=Keep editing~discard=Discard~readOnly=You can view this vehicle but not update it.~stage=Current stage~delayReason=Delay reason~detailedReason=Detailed reason~partsStatus=Parts status~mrNumber=MR number~poNumber=PO number~expectedPartDate=Expected part date~expectedReleaseDate=Expected release date~workDone=Work done~actionTaken=Action taken~nextAction=Next action~blocker=Blocker~remarks=Remarks~save=Save update~notSet=Not set~clearDate=Clear date~complaint=Complaint~lastUpdatedBy=Last updated by~nobody=No one yet~err_detailRequired=Write the detailed reason when the delay reason is Other.~err_notInList=Choose a value from the list.~err_invalidDate=Enter a valid date.~err_dateRange=Enter a realistic date.~err_releaseBeforePart=The release date cannot be before the part date.~err_tooLong=This text is too long.~sec_stage=Stage and delay~sec_parts=Parts~sec_work=Work and release';

  @override
  String get workshopStatusVocabCatalog =>
      'newly_reported=Newly Reported~waiting_for_diagnosis=Waiting for Diagnosis~diagnosis_in_progress=Diagnosis in Progress~repair_in_progress=Repair in Progress~waiting=Waiting~waiting_for_parts=Waiting for Parts~waiting_for_approval=Waiting for Approval~waiting_for_manpower=Waiting for Manpower~waiting_for_external_vendor=Waiting for External Vendor~external_repair=External Repair~testing=Testing~road_test=Road Test~qc_inspection=QC / Inspection~ready_for_release=Ready for Release~operational_hold=Operational Hold~waiting_for_spare_parts=Waiting for Spare Parts~spare_parts_not_available=Spare Parts Not Available~mr_pending=MR Pending~po_pending=PO Pending~supplier_delivery_pending=Supplier Delivery Pending~technician_not_available=Technician Not Available~specialist_technician_required=Specialist Technician Required~waiting_for_workshop_bay=Waiting for Workshop Bay~waiting_for_tools_equipment=Waiting for Tools / Equipment~sent_to_external_workshop=Sent to External Workshop~waiting_for_budget_approval=Waiting for Budget Approval~waiting_for_vehicle_recovery_towing=Waiting for Vehicle Recovery / Towing~waiting_for_site_to_release_vehicle=Waiting for Site to Release Vehicle~waiting_for_testing=Waiting for Testing~waiting_for_road_test=Waiting for Road Test~waiting_for_qc_inspection=Waiting for QC / Inspection~accident_repair=Accident Repair~warranty_claim=Warranty Claim~major_engine_repair=Major Engine Repair~major_gearbox_repair=Major Gearbox Repair~electrical_issue=Electrical Issue~hydraulic_issue=Hydraulic Issue~tyre_related=Tyre Related~body_repair=Body Repair~no_operator_driver=No Operator / Driver~other=Other~not_required=Not Required~required=Required~checking_store=Checking Store~available_in_store=Available in Store~mr_raised=MR Raised~mr_approved=MR Approved~po_issued=PO Issued~supplier_confirmed=Supplier Confirmed~in_transit=In Transit~partially_received=Partially Received~received=Received~not_available=Not Available~alternative_part_under_review=Alternative Part Under Review';

  @override
  String inspectionMeterBelowPreviousOdometer(String value) {
    return 'Lower than the last recorded reading ($value km). Saved anyway - check it is correct.';
  }

  @override
  String inspectionMeterBelowPreviousHours(String value) {
    return 'Lower than the last recorded reading ($value h). Saved anyway - check it is correct.';
  }

  @override
  String get inspectionPhotoUnavailable => 'Photo not available on this device';

  @override
  String get inspectionPhotoOpenLabel => 'Open photo';

  @override
  String get inspectionPhotoSaveAction => 'Save photo';

  @override
  String get inspectionPhotoShareAction => 'Share';

  @override
  String get inspectionPhotoSaved => 'Photo saved';

  @override
  String get inspectionPhotoActionFailed =>
      'Could not get the photo. Check your connection and try again.';

  @override
  String get inspectionRaiseActionButton => 'Raise action';

  @override
  String get inspectionRaiseActionNeedsSync =>
      'An action can be raised once this inspection has synced.';

  @override
  String inspectionRaiseActionTitle(String assetNo) {
    return 'Raise action for $assetNo';
  }

  @override
  String inspectionRaiseActionVehicle(String assetNo) {
    return 'Vehicle $assetNo. Actions are raised for this vehicle only.';
  }

  @override
  String inspectionRaiseActionAlreadyRaised(int count) {
    return '$count already raised from this inspection.';
  }

  @override
  String get inspectionRaiseActionNothingTitle => 'Nothing left to raise';

  @override
  String get inspectionRaiseActionNothingMessage =>
      'Every finding on this inspection already has an action.';

  @override
  String get inspectionActionInstructionLabel => 'How it should be done';

  @override
  String get inspectionActionCommentLabel => 'Remark or comment';

  @override
  String get inspectionActionCommentHint => 'Anything the person should know';

  @override
  String inspectionActionDueDate(String date) {
    return 'Due $date';
  }

  @override
  String get inspectionAssignToLabel => 'Assign to';

  @override
  String get inspectionAssigneeNone => 'Not assigned yet';

  @override
  String get inspectionAssigneeTyreMen => 'Tyre men';

  @override
  String get inspectionAssigneeDrivers => 'Drivers';

  @override
  String get inspectionAssigneeSupervisors => 'Supervisors';

  @override
  String get inspectionAssigneeEveryone => 'Everyone';

  @override
  String get inspectionAssigneeSearchHint => 'Search by name';

  @override
  String get inspectionAssigneeLoadFailed => 'Could not load people.';

  @override
  String get inspectionAssigneeNoMatch => 'No one matches.';

  @override
  String inspectionRaiseActionSubmit(int count) {
    return 'Raise $count action(s)';
  }

  @override
  String get inspectionRaiseActionFailed =>
      'Could not raise the action. Try again.';

  @override
  String get inspectionRaiseActionLoadFailed =>
      'Could not check which actions already exist.';

  @override
  String inspectionRaiseActionDone(int created, int skipped, int failed) {
    return 'Raised $created, already raised $skipped, failed $failed.';
  }

  @override
  String get loginForgotTitle => 'Reset your password';

  @override
  String get loginForgotPrompt =>
      'Enter your username or employee ID. Your company\'s admin will set a new password for you.';

  @override
  String get loginForgotIdentifierLabel => 'Username or employee ID';

  @override
  String get loginForgotIdentifierRequired =>
      'Enter your username or employee ID.';

  @override
  String get loginForgotSubmit => 'Send request';

  @override
  String get loginForgotSent =>
      'Your request was sent to your company\'s admin. They will set a new password for you.';

  @override
  String get loginForgotFailed =>
      'The request could not be sent. Check your connection and try again.';

  @override
  String get wfBlockCauseTitle => 'Why is this work blocked?';

  @override
  String get wfBlockCauseWaitingStock => 'Waiting for stock or parts';

  @override
  String get wfBlockCauseWaitingEquipment => 'Waiting for tools or equipment';

  @override
  String get wfBlockCauseVehicleUnavailable => 'Vehicle not available';

  @override
  String get wfBlockCauseSafetyHold => 'Safety hold';

  @override
  String get wfBlockCauseWaitingApproval => 'Waiting for approval';

  @override
  String get wfBlockCauseWaitingManpower => 'Waiting for more people';

  @override
  String get wfBlockCauseOther => 'Other';

  @override
  String get wfBlockCauseNotRecorded => 'Cause not recorded';

  @override
  String get wfBlockCauseRequired => 'Choose why the work is blocked.';

  @override
  String get wfBlockNoteLabel => 'Details (required)';

  @override
  String get wfDialogCancel => 'Cancel';

  @override
  String get wfRefusedInvalidTransition =>
      'The assignment had already moved on when this update arrived.';

  @override
  String get wfRefusedNotFound =>
      'This assignment is no longer available to you.';

  @override
  String get wfRefusedForbidden => 'Only the assigned employee can do this.';

  @override
  String get wfRefusedNoteRequired => 'A note is required for this update.';

  @override
  String get wfRefusedKeyReuse =>
      'This update conflicted with an earlier one. Refresh and try again.';

  @override
  String get wfRefusedSelfReview =>
      'You cannot review work you were assigned to.';

  @override
  String get wfRefusedEvidenceRequired =>
      'This work needs evidence before it can be completed. Attach a photo or document, then try again.';

  @override
  String get wfRefusedRecordRequired =>
      'This work must be linked to its record before it can be verified.';

  @override
  String get wfRefusedReviewNoteRequired =>
      'A review note is required to verify this work.';

  @override
  String get wfRefusedRecordNotFound => 'The linked record could not be found.';

  @override
  String get wfRefusedAssetMismatch =>
      'The record belongs to a different asset.';

  @override
  String get wfRefusedRecordAlreadyLinked =>
      'That record is already linked to another assignment.';

  @override
  String get wfRefusedRecordTypeMismatch =>
      'That record is not the type this work needs.';

  @override
  String get wfRefusedUnknown => 'The server did not accept this update.';

  @override
  String wfRefusedCurrentStatus(String status) {
    return 'Current status: $status.';
  }

  @override
  String wfAssetLine(String asset) {
    return 'Asset $asset';
  }

  @override
  String wfTyreLine(String serial) {
    return 'Tyre $serial';
  }

  @override
  String wfTyrePositionLine(String position) {
    return 'Position $position';
  }

  @override
  String wfRecordNeeded(String record) {
    return 'Needs a linked $record before review';
  }

  @override
  String wfRecordLinked(String record) {
    return 'Linked $record';
  }

  @override
  String get wfRecordTyreRecord => 'tyre record';

  @override
  String get wfRecordTyreServiceEvent => 'tyre service event';

  @override
  String get wfRecordWorkOrder => 'work order';

  @override
  String get wfRecordInspection => 'inspection';

  @override
  String wfEvidenceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count evidence files',
      one: '1 evidence file',
      zero: 'No evidence yet',
    );
    return '$_temp0';
  }

  @override
  String get wfEvidenceCountUnavailable => 'Evidence count unavailable';

  @override
  String get wfEvidenceAdd => 'Add evidence';

  @override
  String get wfEvidenceTakePhoto => 'Take a photo';

  @override
  String get wfEvidenceChoosePhoto => 'Choose a photo';

  @override
  String get wfEvidenceChoosePdf => 'Choose a PDF';

  @override
  String get wfEvidenceUploading => 'Uploading evidence...';

  @override
  String get wfEvidenceUploaded => 'Evidence uploaded.';

  @override
  String get wfEvidenceFailed =>
      'The evidence could not be uploaded. Check your connection and try again.';

  @override
  String get wfEvidenceTooLarge => 'Evidence must be between 1 byte and 10 MB.';

  @override
  String get wfEvidenceUnsupported =>
      'Only JPG, PNG or PDF files can be attached.';

  @override
  String get wfEvidenceOnlineOnly =>
      'Evidence is uploaded straight away and needs a connection. It is not saved for later.';

  @override
  String get wfEvidenceNotAllowed =>
      'Evidence can be added only while the work is accepted, in progress or blocked.';

  @override
  String get wfEvidenceUnavailable =>
      'Evidence cannot be added from saved data. Refresh while online and try again.';

  @override
  String get handoverNavTitle => 'Vehicle handover';

  @override
  String get handoverNewAction => 'New handover';

  @override
  String get handoverTabMine => 'My handovers';

  @override
  String get handoverTabToSign => 'To sign';

  @override
  String get handoverPendingSync => 'Some handovers are waiting to sync.';

  @override
  String get handoverEmptyMineTitle => 'No handovers yet';

  @override
  String get handoverEmptyMineMessage =>
      'Start a vehicle handover to record a check-out or check-in.';

  @override
  String get handoverEmptyToSignTitle => 'Nothing to sign';

  @override
  String get handoverEmptyToSignMessage =>
      'Handovers awaiting your sign-off will appear here.';

  @override
  String get handoverListLoadFailed => 'The handovers could not be loaded.';

  @override
  String get handoverDetailTitle => 'Handover';

  @override
  String get handoverNotFoundTitle => 'Handover not found';

  @override
  String get handoverNotFoundMessage => 'This handover is no longer available.';

  @override
  String get handoverDocumentNoLabel => 'Document no.';

  @override
  String get handoverFromDriverLabel => 'From driver';

  @override
  String get handoverToDriverLabel => 'To driver';

  @override
  String get handoverOdometerLabel => 'Odometer';

  @override
  String get handoverFuelLabel => 'Fuel level';

  @override
  String get handoverConditionLabel => 'Condition';

  @override
  String get handoverCleanlinessLabel => 'Cleanliness';

  @override
  String get handoverCapturedLabel => 'Captured';

  @override
  String get handoverTypeLabel => 'Handover type';

  @override
  String get handoverTypeCheckout => 'Check-out';

  @override
  String get handoverTypeCheckin => 'Check-in';

  @override
  String get handoverConditionExcellent => 'Excellent';

  @override
  String get handoverConditionGood => 'Good';

  @override
  String get handoverConditionFair => 'Fair';

  @override
  String get handoverConditionPoor => 'Poor';

  @override
  String get handoverCleanlinessClean => 'Clean';

  @override
  String get handoverCleanlinessAcceptable => 'Acceptable';

  @override
  String get handoverCleanlinessDirty => 'Dirty';

  @override
  String get handoverPhotosLabel => 'Photos';

  @override
  String get handoverNotesLabel => 'Notes';

  @override
  String get handoverNotesHint => 'Anything worth recording about the handover';

  @override
  String get handoverSignatureLabel => 'Driver signature';

  @override
  String get handoverSignatureMissing => 'No driver signature recorded.';

  @override
  String get handoverReviewNoteLabel => 'Review note';

  @override
  String get handoverStatusColumn => 'Status';

  @override
  String get handoverSignoffTitle => 'Sign-off';

  @override
  String get handoverRungDriver => 'Driver';

  @override
  String get handoverRungSupervisor => 'Fleet supervisor';

  @override
  String get handoverRungIncharge => 'Fleet incharge';

  @override
  String get handoverRungSigned => 'Signed';

  @override
  String get handoverRungWaiting => 'Waiting';

  @override
  String get handoverRungPending => 'Pending';

  @override
  String get handoverYourDecisionTitle => 'Your decision';

  @override
  String get handoverSignatureSignLabel => 'Sign below';

  @override
  String get handoverSigningAs => 'Signing as';

  @override
  String get handoverSignNoteLabel => 'Note (optional)';

  @override
  String get handoverSignNoteHint => 'Add a note for this decision';

  @override
  String get handoverSignApprove => 'Approve';

  @override
  String get handoverSignReturn => 'Return';

  @override
  String get handoverSignNeededTitle => 'Signature needed';

  @override
  String get handoverSignNeededMessage =>
      'Draw your signature before approving.';

  @override
  String get handoverReasonNeededTitle => 'Reason needed';

  @override
  String get handoverReasonNeededMessage =>
      'Add a note explaining why this handover is returned.';

  @override
  String get handoverSignedTitle => 'Signed';

  @override
  String get handoverSignedMessage => 'Your sign-off has been recorded.';

  @override
  String get handoverReturnedTitle => 'Returned';

  @override
  String get handoverReturnedMessage =>
      'This handover has been returned for correction.';

  @override
  String get handoverSignFailedTitle => 'Could not record';

  @override
  String get handoverSignFailedMessage =>
      'The decision could not be recorded. Try again.';

  @override
  String get handoverStayHere => 'Stay here';

  @override
  String get handoverBackToList => 'Back to list';

  @override
  String get handoverStatusDraft => 'Draft';

  @override
  String get handoverStatusPendingSupervisor => 'Awaiting supervisor';

  @override
  String get handoverStatusPendingIncharge => 'Awaiting incharge';

  @override
  String get handoverStatusApproved => 'Approved';

  @override
  String get handoverStatusRejected => 'Returned';

  @override
  String get handoverDamageSectionTitle => 'Damage';

  @override
  String get handoverNoDamage => 'No damage recorded';

  @override
  String get handoverAddDamage => 'Add damage';

  @override
  String get handoverDamageAddTitle => 'Add damage';

  @override
  String get handoverDamageEditTitle => 'Edit damage';

  @override
  String get handoverDamageViewLabel => 'View';

  @override
  String get handoverDamageTypeLabel => 'Damage type';

  @override
  String get handoverDamageLevelLabel => 'Severity';

  @override
  String get handoverDamageNoteLabel => 'Note';

  @override
  String get handoverDamageNoteHint => 'Describe the damage';

  @override
  String get handoverDamagePhotoLabel => 'Damage photo';

  @override
  String get handoverDamagePhotoStored => 'Photo attached';

  @override
  String get handoverDamageSave => 'Save damage';

  @override
  String get handoverViewFront => 'Front';

  @override
  String get handoverViewRear => 'Rear';

  @override
  String get handoverViewLeft => 'Left';

  @override
  String get handoverViewRight => 'Right';

  @override
  String get handoverViewTop => 'Top';

  @override
  String get handoverDamageScratch => 'Scratch';

  @override
  String get handoverDamageDent => 'Dent';

  @override
  String get handoverDamageCrack => 'Crack';

  @override
  String get handoverDamageChip => 'Chip';

  @override
  String get handoverDamageBroken => 'Broken';

  @override
  String get handoverDamageMissing => 'Missing';

  @override
  String get handoverDamageRust => 'Rust';

  @override
  String get handoverDamageOther => 'Other';

  @override
  String get handoverLevelMinor => 'Minor';

  @override
  String get handoverLevelModerate => 'Moderate';

  @override
  String get handoverLevelSevere => 'Major';

  @override
  String get handoverViewColumn => 'View';

  @override
  String get handoverDamageColumn => 'Damage';

  @override
  String get handoverLevelColumn => 'Severity';

  @override
  String get handoverAddPhoto => 'Add photo';

  @override
  String get handoverPhotoCamera => 'Camera';

  @override
  String get handoverPhotoGallery => 'Gallery';

  @override
  String get handoverNewTitle => 'New handover';

  @override
  String get handoverStepVehicle => 'Vehicle';

  @override
  String get handoverStepCondition => 'Condition';

  @override
  String get handoverStepPhotos => 'Photos';

  @override
  String get handoverStepSignature => 'Signature';

  @override
  String get handoverStepReview => 'Review';

  @override
  String get handoverVehicleLabel => 'Vehicle';

  @override
  String get handoverScanAsset => 'Scan asset';

  @override
  String get handoverSelectedAsset => 'Selected vehicle';

  @override
  String get handoverVehicleSearchHint => 'Search by asset number';

  @override
  String get handoverVehicleStartTyping =>
      'Type at least two characters to search.';

  @override
  String get handoverVehicleNoMatch => 'No vehicle matches that search.';

  @override
  String get handoverVehicleLoadFailed => 'Vehicles could not be loaded.';

  @override
  String get handoverDriverHint => 'Driver name';

  @override
  String get handoverSignatureHint => 'Ask the driver to sign.';

  @override
  String get handoverNext => 'Next';

  @override
  String get handoverSubmit => 'Submit handover';

  @override
  String get handoverNeedsVehicle => 'Select a vehicle first.';

  @override
  String get handoverNeedsDriver =>
      'Enter the driver handing over or receiving.';

  @override
  String get handoverNeedsType => 'Choose a handover type.';

  @override
  String get handoverNeedsCondition => 'Set the vehicle condition.';

  @override
  String get handoverNeedsSignature => 'Capture the driver signature.';

  @override
  String get handoverInvalidNumber => 'Enter a valid number.';

  @override
  String get handoverInvalidFuel => 'Fuel level must be between 0 and 100.';

  @override
  String get handoverSubmittedTitle => 'Handover submitted';

  @override
  String get handoverSubmittedMessage => 'The handover was sent for sign-off.';

  @override
  String get handoverQueuedTitle => 'Saved offline';

  @override
  String get handoverQueuedMessage =>
      'The handover will sync when you are back online.';

  @override
  String get handoverQueuedWarningTitle => 'Saved, photos pending';

  @override
  String get handoverQueuedWarningMessage =>
      'The handover was saved but some photos are still waiting to upload.';

  @override
  String get handoverSubmitFailedTitle => 'Could not submit';

  @override
  String get handoverSubmitFailedMessage =>
      'The handover could not be submitted. It has been saved and will retry.';

  @override
  String get handoverSharePdf => 'Share PDF';

  @override
  String get handoverPdfTitle => 'Vehicle Handover Report';

  @override
  String get handoverPdfDetailsTitle => 'Handover details';

  @override
  String get handoverPdfSignaturesTitle => 'Signatures';

  @override
  String get handoverPdfSignaturePending => 'Pending';

  @override
  String get handoverPdfShareFailed => 'The report could not be shared.';

  @override
  String get handoverSignatureSaved => 'Signature saved';

  @override
  String get handoverSignatureRedraw => 'Draw a new signature';

  @override
  String handoverPdfGenerated(String date) {
    return 'Generated $date';
  }

  @override
  String get mfaTitle => 'Two-step verification';

  @override
  String get mfaMessage =>
      'Enter the 6-digit code from your authenticator app to finish signing in.';

  @override
  String get mfaCodeLabel => 'Verification code';

  @override
  String get mfaVerifyAction => 'Verify';

  @override
  String get mfaCodeIncomplete => 'Enter all 6 digits of the code.';

  @override
  String get mfaCodeInvalid =>
      'That code was not accepted. Check your authenticator app and try again.';

  @override
  String get mfaVerifyUnavailable =>
      'The code could not be checked right now. Check your connection and try again.';

  @override
  String get wfOfflineNote =>
      'Offline: showing saved assignments. Updates you make are kept and sent when you reconnect.';

  @override
  String get wfPendingSync => 'Pending sync: will be sent when you are online.';

  @override
  String get wfSignInRequired => 'Sign in to update assignments.';

  @override
  String get wfUpdated => 'Updated.';

  @override
  String get wfSavedOffline =>
      'Saved on this device. It will be sent when you are online.';

  @override
  String get wfUpdateUnavailable =>
      'That update is not available for this assignment right now.';

  @override
  String wfNotAccepted(String action) {
    return 'Not accepted: $action';
  }

  @override
  String get wfDismiss => 'Dismiss';

  @override
  String get wfActionAccept => 'Accept';

  @override
  String get wfActionStart => 'Start';

  @override
  String get wfActionBlock => 'Block';

  @override
  String get wfActionResume => 'Resume';

  @override
  String get wfActionComplete => 'Complete';

  @override
  String get teamActionTitle => 'Assigned follow-up';

  @override
  String get teamActionFallbackTitle => 'Action';

  @override
  String teamActionStatusDue(String status, String due) {
    return 'Status: $status · Due: $due';
  }

  @override
  String get teamActionDueNotSet => 'Not set';

  @override
  String get teamActionBlockReason => 'Block reason';

  @override
  String get teamActionCompletionDetails => 'Completion details';

  @override
  String teamActionEvidenceCount(int count) {
    return 'Evidence ($count)';
  }

  @override
  String get teamActionEvidenceFallback => 'Evidence';

  @override
  String teamActionResolution(String text) {
    return 'Resolution: $text';
  }

  @override
  String get teamActionUploading => 'Uploading...';

  @override
  String get teamActionSelectPhoto => 'Add a photo';

  @override
  String get teamActionAttachFile => 'Attach PDF or file';

  @override
  String get teamActionStartWork => 'Start work';

  @override
  String get teamActionBlocked => 'Blocked';

  @override
  String get teamActionStatusOpen => 'Open';

  @override
  String get teamActionStatusAcknowledged => 'Accepted';

  @override
  String get teamActionStatusInProgress => 'In progress';

  @override
  String get teamActionStatusEscalated => 'Escalated';

  @override
  String get teamActionStatusPendingApproval => 'Awaiting approval';

  @override
  String get teamActionStatusResolved => 'Completed';

  @override
  String get teamActionStatusDismissed => 'Dismissed';

  @override
  String get teamActionSignIn => 'Sign in to view this assignment.';

  @override
  String get teamActionNotYours =>
      'This action is not assigned to your account.';

  @override
  String get teamActionBlockTooShort =>
      'Enter at least five characters explaining what is blocking the work.';

  @override
  String get teamActionResolutionTooShort =>
      'Describe the completed work in at least ten characters.';

  @override
  String get teamActionPhotoTooLarge => 'The photo must be smaller than 10 MB.';

  @override
  String get teamActionFileType =>
      'Only PDF, JPG, PNG or WEBP files can be attached.';

  @override
  String get teamActionFileSize => 'The file must be 10 MB or smaller.';

  @override
  String get teamActionPhotoUploaded => 'Photo uploaded.';

  @override
  String get teamActionOpenFailed =>
      'The attachment could not be opened. Try again.';

  @override
  String get teamActionLoadFailed =>
      'This assignment could not be loaded. Check your connection and try again.';

  @override
  String get teamActionSaveFailed =>
      'The change was not saved. Check your connection and try again.';

  @override
  String get teamActionUploadFailed =>
      'The file could not be uploaded. Check your connection and try again.';

  @override
  String get teamMessageTitle => 'Team message';

  @override
  String get teamMessageSignIn => 'Sign in to view this message.';

  @override
  String get teamMessageUnavailable =>
      'This message is not available to this account.';

  @override
  String get teamMessageLoadFailed =>
      'This message could not be loaded. Please try again.';

  @override
  String get teamMessageActionFailed =>
      'That did not go through. Check your connection and try again.';

  @override
  String get teamMessageAcknowledged => 'Acknowledged';

  @override
  String get teamMessageAckRequired => 'Acknowledgement required';

  @override
  String get teamMessageAcknowledge => 'Acknowledge';

  @override
  String get teamMessageReplyLabel => 'Reply to team';

  @override
  String get teamMessageSend => 'Send reply';

  @override
  String get inventoryCopyCatalog =>
      'myAuditsTitle=My counts~audit=Inventory audit~noAudits=No counts assigned~noAuditsBody=No inventory count is assigned to you right now.~draftsUnreadable=Counts saved on this phone could not be read just now. Nothing was changed. Try again.~unsyncedLines=%n counted lines are saved on this phone and not yet sent. Tap to open.~unsyncedLines_one=1 counted line is saved on this phone and not yet sent. Tap to open.~pendingN=%n not sent~overdue=Overdue~due=Due~notCounting=This audit is not open for counting.~notProvisionedTitle=Inventory counts are not set up yet~notProvisionedBody=The server does not have inventory counting switched on yet. Your administrator needs to finish the inventory setup.~loadFailed=This could not be loaded.~countTitle=Blind count~resumed=Resumed: %n lines from your earlier session.~noLocations=No locations are in this audit.~progress=Locations counted: %a of %b~linesDone=%n lines counted~linesDone_one=1 line counted~unexpectedN=%n unexpected~scanLocation=Scan the location label first~scanItem=Scan an item, serial or barcode~scanCamera=Scan with camera~locations=Locations~atLocation=Counting at~scanningSerialsOf=Scanning serials of~stopSerials=Stop~serialTracked=Serial tracked~linesN=%n lines~linesN_one=1 line~myLines=My counts here~noLinesHere=Nothing counted at this location yet.~confirmedZero=Zero (confirmed)~notCountedYet=Not counted yet~unexpected=Unexpected item~unexpectedHint=Not in this location\'s list. It will be reviewed.~photosN=%n photos~photosN_one=1 photo~submitN=Send %n counted lines~submitN_one=Send 1 counted line~submitDone=%n lines sent.~submitDone_one=1 line sent.~submitNothing=Finish a line before sending.~submitOffline=No connection. Your counts are safe on this phone; send again when you have signal.~submitQueued=No connection. %n counted lines will be sent automatically when the connection returns.~submitQueued_one=No connection. 1 counted line will be sent automatically when the connection returns.~submitPartial=Some lines were not accepted or their photos could not be uploaded. Check the lines marked.~submitFailed=The counts could not be sent. They are still saved on this phone.~draftSaveFailed=This phone could not save the count just now. Do not close the app; try again.~serialCounted=Serial counted.~scan_locationSelected=Location selected.~scan_serialItemSelected=Now scan each unit\'s serial.~scan_locationOutOfScope=That location is not part of this audit.~scan_duplicateSerial=That serial is already counted in this audit.~scan_needsLocation=Scan the location label before counting items.~countedQty=Counted quantity~confirmZero=None found here~confirmZeroHint=Tick only after looking: an empty box is not a count of zero.~serialOne=One serialised unit.~condition=Condition~condition_good=Good~condition_damaged=Damaged~condition_repairable=Repairable~condition_quarantine=Quarantine~condition_scrap=Scrap~remarks=Remarks (optional)~photo=Photo~addPhoto=Add photo~photoFailed=The photo could not be taken.~removeLine=Remove~saveLine=Save~enterQty=Enter the counted quantity, or tick None found here.~invalidQty=Quantities cannot be negative.~confirmZeroFirst=For zero, tick None found here.~state_draft=On phone~state_submitted=Sent~state_rejected=Not accepted~status_draft=Draft~status_scheduled=Scheduled~status_assigned=Assigned~status_in_progress=In progress~status_counting_completed=Counting completed~status_reconciliation=Reconciliation~status_recount=Recount~status_investigation=Investigation~status_approval=Awaiting approval~status_adjustment_posted=Adjustment posted~status_closed=Closed~status_cancelled=Cancelled~status_rejected=Rejected~status_unknown=Status not recorded~type_full=Full count~type_partial=Partial count~type_cycle=Cycle count~type_category=Category count~type_high_value=High-value count~type_surprise=Surprise count~type_bin=Bin count~type_tyre_serial=Tyre serial count~type_vehicle_tyre=Vehicle tyre count~transfersTitle=Stock transfers~transfer=Transfer~noTransfers=No transfers~noTransfersBody=No stock transfers are visible to you.~tstatus_dispatched=Dispatched~tstatus_in_transit=In transit~tstatus_partially_received=Partly received~tstatus_completed=Completed~tstatus_cancelled=Cancelled~tstatus_unknown=Status not recorded~dispatchTitle=Dispatch stock~scanFrom=Scan the FROM location label~scanTo=Scan the TO location label~from=From~to=To~items=Items~noItemsScanned=No items scanned yet.~needFrom=Scan the location the stock leaves from.~needTo=Scan the location the stock goes to.~sameLocation=From and To must be different locations.~needLines=Add at least one line.~dispatchSend=Dispatch~dispatchDone=Transfer dispatched.~transferOffline=No connection. Nothing was sent; try again when you have signal.~transferFailed=The transfer could not be saved.~receiveTitle=Receive transfer~noLines=This transfer has no lines.~outstanding=Still to arrive~outstandingUnknown=Quantity sent not recorded~receiveSend=Confirm receipt~receiveDone=Receipt recorded.~manualSendNote=Your counts stay on this phone until the server confirms them. Without signal, finished lines (with their photos) are sent automatically when the connection returns. Tap Send to send them now.~finishCounting=Finish counting~finishNote=When every location is counted and sent, finish counting so the audit can be reconciled. You cannot add counts afterwards.~finishUnsent=%n lines are still on this phone. Send them before you finish counting.~finishUnsent_one=1 line is still on this phone. Send it before you finish counting.~finishNotOpen=Counting is not open on this audit, so it cannot be finished.~finishOffline=No connection. Finishing counting needs signal; nothing was changed.~finishConfirmTitle=Finish counting?~finishConfirmBody=The audit moves to reconciliation and no more counts can be added. Make sure every location has been counted.~finishCancel=Keep counting~finishDone=Counting finished. The audit is ready for reconciliation.~finishFailed=Counting could not be finished. Try again.~pi_title=Physical inventory~pi_entry=Physical inventory~pi_pendingN=%n waiting to send~pi_startLead=Register what is on the shelves. Nothing here changes official stock; a manager approves the opening balance later.~pi_store=Store~pi_start=Start physical inventory~pi_pickStore=Choose a store first.~pi_scanHint=Scan a bin label, barcode, SKU, OEM or aftermarket number~pi_scanned=Scanned~pi_change=Change~pi_variantUnknown=Material (variant not known)~pi_describe=Not found? Describe the item~pi_ref_description=Description~pi_ref_manufacturer=Manufacturer~pi_ref_oem=OEM part number~pi_ref_aftermarket=Aftermarket part number~pi_ref_company_sku=Company SKU~pi_unidentifiedHint=No price or purchase order needed. Unidentified items get a temporary reference and cannot be issued until reviewed.~pi_qty=Quantity~pi_uom=Unit~pi_condition=Condition~pi_ownership=Ownership~pi_locationHint=Rack, shelf or bin~pi_remarks=Remarks~pi_photoRole=Photo shows~pi_takePhoto=Take photo~pi_photosN=%n photos~pi_saveNext=Save and next~pi_leave=Back to sessions~pi_ledgerRule=Saved items wait on this phone until they are sent. Official stock changes only after another person approves the opening balance.~pi_noMatch=No approved material matches. Describe the item and save it.~pi_searchOffline=Offline: describe the item; it will be sent later.~pi_qtyInvalid=Enter a quantity of zero or more.~pi_savedLocal=Saved. Ready for the next item.~pi_saveFailed=This phone could not save the item. Nothing was lost; try again.~pi_cls_genuine=Genuine~pi_cls_oes=OES~pi_cls_aftermarket=Aftermarket~pi_cls_unknown=Not verified~pi_cond_new=New~pi_cond_used=Used~pi_cond_refurbished=Refurbished~pi_cond_repairable=Repairable~pi_cond_damaged=Damaged~pi_cond_scrap=Scrap~pi_cond_unknown=Unknown~pi_own_owned=Company owned~pi_own_consignment=Consignment~pi_own_supplier=Supplier owned~pi_own_customer=Customer owned~pi_own_unknown=Unknown~pi_role_item=Item~pi_role_label=Label~pi_role_location=Location~pi_role_packaging=Packaging~pi_role_damage=Damage~pi_role_other=Other~pi_attention=Item needs attention~pi_dismiss=Dismiss~pi_err_photo_missing=A photo file was removed from this phone before it was sent. The item itself is saved; dismiss to accept the missing photo.~pi_err_photo_read_failed=A photo could not be read just now. It stays on this phone and will be sent later.~pi_noStores=No store is set up for you yet. Ask an administrator to add the store on the web.~pi_scanStoreLabel=Or scan a store or bin label~pi_bin=Bin~pi_clearBin=Clear bin~pi_binUnknown=This label was not found. Pick the store from the list.~pi_binOtherStore=This bin belongs to another store.~pi_binOffline=Offline: bin kept. It is checked when the item is sent.~pi_captureTitle=Initial Physical Inventory~pi_online=Online~pi_offline=Offline~pi_location=Location~pi_chooseBin=Tap to choose a bin~pi_scanBin=Scan a bin label~pi_searchHint=Scan barcode / Search SKU, OEM, part no...~pi_ref_part_number=Manufacturer part number~pi_classification=Classification~pi_clsPick_genuine=Genuine OEM~pi_clsPick_aftermarket=Aftermarket~pi_clsPick_unknown=Unknown~pi_clsFromCatalog=Set by the approved material~pi_photoEvidence=Photo evidence (min. 1 required)~pi_slot_label=Part number~pi_photoRequired=Take at least one photo before saving.~pi_removePhoto=Remove photo~pi_saveCountNext=Save & count next item~pi_moreDetails=More details~pi_qtyMinus=Decrease quantity (hold for 10)~pi_qtyPlus=Increase quantity (hold for 10)~jc_menu=Issue or return~jc_issueTitle=Issue to job card~jc_returnTitle=Return from job card~jc_stockLine=Stock line~jc_jobCard=Job card number~jc_find=Check job card~jc_asset=Asset~jc_status=Status~jc_notFound=No job card with this number that you can see.~jc_lookupFailed=The job card could not be checked. Check the connection and try again.~jc_checkFirst=Check the job card before sending.~jc_closed=This job card is closed. Material cannot be issued to it.~jc_qty=Quantity~jc_reason=Reason~jc_reasonOptional=Reason (optional)~jc_onHand=On hand~jc_available=Available~jc_send=Issue stock~jc_sendReturn=Return stock~jc_needStock=Choose a stock line.~jc_needJobCard=Enter the job card number.~jc_needQty=Enter a quantity above zero.~jc_moreThanOnHand=That is more than is available on this line.~jc_needReason=Give a reason for the return.~jc_issued=Stock issued to the job card.~jc_returned=Stock returned from the job card.~jc_alreadyPosted=This was already recorded. Nothing was posted twice.~jc_shortage=Not enough stock: %n available. Nothing was posted.~jc_reserved=Reserved for this job card: %n. The issue uses this reservation.~jc_reservedOldest=(%n reservations, the oldest is used first.)~jc_noReservation=No open reservation for this job card on this stock line.~jc_reservationFailed=Could not check reservations. The issue can still be sent.~jc_offline=No connection. Nothing was posted; try again when online.~jc_failed=The stock could not be moved. Please try again.~jc_onlineNote=Needs a connection. The stock moves only when the server confirms it.~jc_returnNote=A return is limited to what this job card took from this line, and comes back at the cost it was issued at.~sr_entry=Receive goods~sr_title=Receive goods~sr_intro=Record what arrived against an approved purchase order. Stock goes in only after a second person approves.~sr_noLines=No open purchase order lines~sr_noLinesBody=Nothing is open to receive at your sites. The purchase order must be approved or ordered and have lines, and your sites must be assigned to you by name.~sr_search=Search PO, item code or name~sr_open=Open %n~sr_ordered=Ordered %n~sr_mine=My recent receipts~sr_status_pending=Waiting for approval~sr_status_approved=Approved, in stock~sr_status_rejected=Rejected~sr_status_cancelled=Withdrawn~sr_formTitle=Record delivery~sr_qtyReceived=Quantity received~sr_qtyRejected=Quantity rejected~sr_rejectionReason=Why rejected~sr_location=Receiving location~sr_noLocation=No receiving location at this site. Ask an admin to add one.~sr_deliveryNoteNo=Delivery note number (optional)~sr_notes=Notes (optional)~sr_photo=Photo of delivery note (optional)~sr_photoTaken=Photo attached~sr_photoRemove=Remove photo~sr_noPrice=The unit price and cost come from the purchase order. You cannot change them.~sr_send=Send for approval~sr_sent=Receipt sent for approval~sr_alreadySent=This receipt was already sent~sr_withdraw=Withdraw~sr_withdrawn=Receipt withdrawn~sr_offline=No connection. Nothing was sent. Try again when online; the same receipt will not be recorded twice.~sr_failed=The receipt could not be sent. Try again.~sr_photoFailed=The photo could not be uploaded. Nothing was sent. Try again, or remove the photo.~sr_qtyRequired=Enter the quantity received.~sr_qtyPositive=The quantity must be above zero.~sr_qtyTooLarge=That quantity is too large.~sr_rejectedRange=Rejected cannot be negative or more than received.~sr_reasonRequired=Say why goods were rejected.~sr_overOpen=More than is still open on this line.~sr_locationRequired=Choose a receiving location.~sr_noteTooLong=The delivery note number is too long.~sr_onlineNote=Online only. Stock does not change until a second person approves.~sr_qtyInvalid=Type the quantity as a plain number, for example 12 or 2.5. Do not use commas.~sr_rejectedInvalid=Type the rejected quantity as a plain number, or leave it empty.~sr_photoOffline=No connection. Connect before taking the photo; it is uploaded with the receipt.~sr_withdrawTitle=Withdraw this receipt?~sr_withdrawBody=It will not go for approval and no stock will change. You can record the delivery again.~sr_keep=Keep it~sr_errSite=This site is not assigned to you by name. Ask an admin to add it to your sites.~sr_errPoStatus=This purchase order is not approved or ordered yet.~sr_errLineClosed=This purchase order line is already closed.~sr_errNotKeeper=Only an approved store keeper can record goods received.~sr_more=More~sr_noMatch=No open line matches your search.~removePhoto=Remove photo~sr_photoKept=The photo is kept on this phone. Send again when there is a connection.~corr_action=Correct stock here~corr_title=Correct stock here~corr_note=The stock is not changed now. A different person reviews your request and photos; only after approval is the stock corrected.~corr_inSystem=In the system~corr_countedShort=Counted now~corr_difference=Difference~corr_countedNow=Quantity at this location now~corr_reasonPick=Why is it different?~corr_r_miscounted=Miscounted~corr_r_found_elsewhere=Found at another location~corr_r_damaged=Damaged~corr_r_missing=Missing~corr_r_wrong_item=Wrong item~corr_r_entry_error=Entry error~corr_r_other=Other~corr_noteOptional=Note (optional)~corr_noteRequired=Say what is wrong~corr_photos=Photos (at least 1)~corr_photoHint=Photograph the shelf or bin showing what is there. Up to 6 photos.~corr_moveToggle=Some were found at another location~corr_moveHint=The quantity found there is added to that location when approved.~corr_moveTo=Found at~corr_moveQty=Quantity found there~corr_blindNote=Blind count: the system quantity is not shown. Enter what you counted.~corr_send=Send for approval~corr_sent=Sent for approval.~corr_savedOffline=Saved on this phone. It is sent automatically when the connection returns.~corr_saveFailed=This phone could not save the request. Try again.~corr_currentFailed=The quantity at this location could not be read. Check the connection and try again.~corr_qtyRequired=Enter the quantity at this location now.~corr_reasonRequired=Say what is wrong (at least 3 characters).~corr_reasonTooLong=Keep the note under 1000 characters.~corr_qtyInvalid=The quantity must be a number, zero or more.~corr_moveQtyInvalid=Enter how many were found at the other location.~corr_moveSame=The other location must be different.~corr_movePick=Pick the location where they were found.~corr_noChange=The quantity is the same as the system. Nothing to correct.~corr_photoRequired=Take at least one photo.~corr_photoTooMany=Up to 6 photos.~corr_photoFailed=A photo could not be taken or uploaded. Try again.~corr_photoLost=A photo was removed from this phone before it was sent. Make the request again.~corr_failed=The request could not be sent. Try again.~corr_notSetUp=Stock corrections are not set up on the server yet.~corr_offline=No connection. It will be sent when you are back online.~corr_alreadyOpen=A correction is already waiting for this location.~corr_notYours=Only the person who recorded this entry can ask for a correction from it.~corr_notFound=This entry or location was not found.~corr_changed=The stock here changed since you opened it. Refresh and count again.~corr_stale=Stock changed since this request. Ask for a recount.~corr_ownRequest=You cannot decide your own request.~corr_adminOnly=Only an Admin can post a stock correction.~corr_noApprove=You need the stock adjustment approval permission.~corr_alreadyDecided=This request was already decided.~corr_rejectNote=Say why it is rejected.~corr_scope=This location is outside your sites.~corr_itemSection=Corrections~corr_reviewOpen=Review requests~corr_reviewTitle=Stock corrections to review~corr_reviewEmpty=No correction requests are waiting.~corr_search=Search item code, name or location~corr_noMatch=No waiting request matches your search.~corr_none=No corrections for this item.~corr_waitingPhone=Waiting on this phone to be sent.~corr_movedLine=%q found at %l~corr_by=Asked by %n~corr_decidedBy=Decided by %n~corr_yours=Your request: a different person decides it.~corr_approve=Approve and correct~corr_reject=Reject~corr_rejectTitle=Reject this correction?~corr_rejectWhy=Why is it rejected?~corr_cancel=Cancel~corr_approved=Approved. The stock was corrected.~corr_rejected=Rejected. The stock was not changed.~corr_s_submitted=Waiting~corr_s_approved=Approved~corr_s_rejected=Rejected~corr_s_cancelled=Withdrawn~corr_lastCounted=Counted %d~corr_lastMoved=Moved %d~corr_locationsN=%n locations~retry=Try again~pi_fitsVehicle=Fits vehicle~pi_neededAt=Needed at~pi_useUnread=Vehicle and site details could not be loaded.~home_storeTools=More store tools~pi_noAccess=Physical inventory cannot be opened: Stock Count access is off for your account. Ask an administrator to turn it on.';

  @override
  String get captchaSemanticLabel => 'Security check';

  @override
  String get captchaLoading => 'Loading the security check...';

  @override
  String get captchaPrompt => 'Complete the security check to continue.';

  @override
  String get captchaSolved => 'Security check complete.';

  @override
  String get captchaExpired => 'The security check expired. Try it again.';

  @override
  String get captchaLoadFailed =>
      'The security check could not load. Check your connection and try again.';

  @override
  String get captchaTimedOut =>
      'The security check is taking too long. Check your connection and try again.';

  @override
  String get captchaRefused =>
      'The security check was not accepted. Complete it again and retry.';

  @override
  String vehicle360TyreMapFrom(String date) {
    return 'From the inspection on $date';
  }

  @override
  String get vehicle360TyreMapLoadFailed => 'Tyre readings could not be loaded';

  @override
  String get inspectionMeterLooksLikeDate =>
      'This is a date, not a reading. Leave it blank if the machine has no meter.';

  @override
  String get approvalsBulkSelect => 'Select';

  @override
  String get approvalsBulkSelectAll => 'Select all';

  @override
  String approvalsBulkApproveSelected(int count) {
    return 'Approve $count selected';
  }

  @override
  String get approvalsBulkNoSignatureTitle => 'Save your signature first';

  @override
  String get approvalsBulkNoSignatureMessage =>
      'Approving several at once signs each one with your saved signature. Draw and save your signature in Profile, then try again.';

  @override
  String get approvalsBulkSignatureUnavailable =>
      'Your saved signature could not be checked. Check your connection and try again.';

  @override
  String approvalsBulkConfirmTitle(int count) {
    return 'Approve $count inspections?';
  }

  @override
  String get approvalsBulkConfirmMessage =>
      'Each one is signed with your saved signature. Inspections with missing tyre readings are skipped and stay pending.';

  @override
  String get approvalsBulkResultTitle => 'Bulk approval finished';

  @override
  String approvalsBulkResultMessage(
      int approved, int skipped, int decided, int failed) {
    return 'Approved: $approved\nSkipped, tyre readings incomplete: $skipped\nAlready decided by someone else: $decided\nFailed: $failed';
  }

  @override
  String approvalsBulkProgress(int done, int total) {
    return 'Approving $done of $total';
  }

  @override
  String get driverChargeSectionTitle => 'My charges';

  @override
  String get driverChargeNone => 'No charges recorded for this driver.';

  @override
  String driverChargeOutstanding(String amount) {
    return 'Outstanding: $amount';
  }

  @override
  String get driverChargeFilterAll => 'All';

  @override
  String get driverChargeLoadError =>
      'Charges could not be loaded. Check your connection and try again.';

  @override
  String get driverChargeLoadMore => 'Load more';

  @override
  String driverChargeDetailTitle(String number) {
    return 'Charge $number';
  }

  @override
  String get driverChargeAmount => 'Amount';

  @override
  String get driverChargeDeducted => 'Deducted so far';

  @override
  String get driverChargeStatusLabel => 'Status';

  @override
  String get driverChargeCategoryLabel => 'Category';

  @override
  String get driverChargeLinkedRecord => 'Linked record';

  @override
  String get driverChargeVehicle => 'Vehicle';

  @override
  String get driverChargeIncident => 'Incident date and time';

  @override
  String get driverChargeIssuedAt => 'Issued at';

  @override
  String get driverChargeNotifiedAt => 'You were notified at';

  @override
  String get driverChargeBasis => 'Written basis for the charge';

  @override
  String get driverChargeEvidence => 'Evidence';

  @override
  String get driverChargeNoEvidence =>
      'No evidence listed. The charge relies on the linked record.';

  @override
  String get driverChargeSignatures => 'Signatures';

  @override
  String driverChargeSignedBy(String name, String time) {
    return 'Signed by $name at $time (server time)';
  }

  @override
  String get driverChargeSignatureHidden =>
      'The signature image is not shown for your access level.';

  @override
  String get driverChargeDecisions => 'Reviews and decisions';

  @override
  String get driverChargeNoDecisions => 'No review recorded yet.';

  @override
  String get driverChargeSchedule => 'Deduction schedule';

  @override
  String get driverChargeNoSchedule => 'No deduction scheduled.';

  @override
  String driverChargeInstalmentLine(
      String month, String amount, String status) {
    return '$month: $amount ($status)';
  }

  @override
  String driverChargeCapLine(String percent) {
    return 'No monthly instalment may exceed $percent% of the wage.';
  }

  @override
  String get driverChargeAppealTitle => 'Appeal';

  @override
  String get driverChargeNoAppeal => 'No appeal filed.';

  @override
  String driverChargeAppealFiled(String time) {
    return 'Appeal filed at $time';
  }

  @override
  String driverChargeAppealOutcome(String outcome) {
    return 'Outcome: $outcome';
  }

  @override
  String get driverChargeAppealPending =>
      'Waiting for a decision by someone who did not issue or review this charge.';

  @override
  String get driverChargeTimeline => 'Full timeline';

  @override
  String get driverChargeSharePdf => 'Share notice PDF';

  @override
  String get driverChargePdfFailed =>
      'The notice PDF could not be created. Try again.';

  @override
  String get driverChargeRespond => 'Respond to this charge';

  @override
  String get driverChargeAccept => 'Accept';

  @override
  String get driverChargeDispute => 'Dispute';

  @override
  String get driverChargeStatementTitle => 'Statement you are signing';

  @override
  String get driverChargeStatementLanguage =>
      'Language of the statement you sign';

  @override
  String get driverChargeStatementReadAloud =>
      'If you cannot read this, ask your supervisor to read it to you before you sign.';

  @override
  String get driverChargePhotosTitle => 'Photos of this charge';

  @override
  String get driverChargePhotosNone => 'No photos attached to this charge.';

  @override
  String get driverChargePhotoUnavailable => 'Photo could not be loaded.';

  @override
  String get driverChargePhotosSeen => 'Look at the photos before you answer.';

  @override
  String get driverChargeKsaRule =>
      'Saudi Labour Law applies to this charge. Damage or loss: only when caused by your own fault or by not following the company\'s instructions, never by another person or force majeure, and at most 5 days of wage each month. Any other charge, including a traffic fine: only with your written consent. All deductions together: at most half the wage. You have 15 working days from the day you received this charge to object.';

  @override
  String get driverChargeOtherRule =>
      'The company limit applies to this charge. This rule still needs legal confirmation for this country.';

  @override
  String get driverChargeBlockNoFault =>
      'Saudi Labour Law (Article 91): the damage was caused by a third party or force majeure, so it can never be deducted from the driver.';

  @override
  String get driverChargeFaultForceMajeure =>
      'Force majeure (cannot be deducted)';

  @override
  String get driverChargeFaultThirdParty =>
      'Another person\'s fault (cannot be deducted)';

  @override
  String get driverChargeFaultInstruction =>
      'Did not follow the company\'s instructions';

  @override
  String get driverChargeFaultDriver => 'Driver\'s own fault';

  @override
  String get driverChargeFaultNone => 'Not recorded';

  @override
  String get driverChargeFaultTitle => 'Fault finding (Article 91)';

  @override
  String get driverChargePdfFontFailed =>
      'The Arabic and Urdu letters could not be loaded, so the paper was not made. Check the internet connection and try again.';

  @override
  String get driverChargePhotoOpen => 'Open the photo larger';

  @override
  String get driverChargePhotoRetry => 'Retry';

  @override
  String get driverChargePhotosWait =>
      'Wait until every photo has loaded before you sign.';

  @override
  String get driverChargePhotosBlocked =>
      'A photo could not be loaded. You must see every photo before you sign. Tap Retry.';

  @override
  String get driverChargeOtherRuleDriver =>
      'The company deduction limit applies to this charge.';

  @override
  String driverChargeObjectionUntil(String date) {
    return 'You can object until $date.';
  }

  @override
  String get driverChargeLangEnglish => 'English';

  @override
  String get driverChargeLangArabic => 'العربية';

  @override
  String get driverChargeLangUrdu => 'اردو';

  @override
  String driverChargeStatementConsent(String amount) {
    return 'I am the driver named on this paper. I have seen this charge: the reason, the evidence and the photos. I agree that I must pay $amount in total for this charge. I agree that the company may take this amount from my salary in monthly parts. The amount taken in any one month will never be more than the legal monthly limit, and I will be shown the amount for each month before it is taken. This agreement is only for this charge. I can still object within the time written on this paper.';
  }

  @override
  String get driverChargeStatementDispute =>
      'I am the driver named on this paper. I have received this charge and I have seen the reason, the evidence and the photos. I do not agree with this charge, for the reasons I wrote. My signature only shows that I received this paper. It does not mean that I agree. I can object within the time written on this paper.';

  @override
  String get driverChargeStatementWitness =>
      'I saw this charge paper given to the driver named on it. The driver did not want to sign it or answer. The date and time of this record are set by the system.';

  @override
  String get driverChargeBlockTitle => 'Deduction cannot be scheduled yet';

  @override
  String get driverChargeBlockConsent =>
      'Saudi Labour Law (Article 92): this charge can be taken from the salary only with the driver’s written consent. The driver did not agree, so it cannot be deducted.';

  @override
  String get driverChargeBlockObjection =>
      'An objection is open. It must be decided first.';

  @override
  String driverChargeBlockWindow(String date) {
    return 'The driver can still object until $date. Nothing can be scheduled before then.';
  }

  @override
  String driverChargeBlockWindowKsa(String date) {
    return 'Saudi Labour Law (Article 91): the driver has 15 working days to object, until $date. Nothing can be scheduled before then.';
  }

  @override
  String get driverChargeStatementMissing =>
      'The statement could not be loaded. Refresh before signing.';

  @override
  String get driverChargeAcknowledge =>
      'I have read this statement and I agree to sign it.';

  @override
  String get driverChargeExplanation => 'Why do you dispute this charge?';

  @override
  String get driverChargeSignBelow => 'Sign below';

  @override
  String get driverChargeSubmit => 'Sign and submit';

  @override
  String get driverChargeAppealAction => 'Appeal this charge';

  @override
  String get driverChargeAppealReason => 'Grounds for your appeal';

  @override
  String get driverChargeAppealSubmit => 'Submit appeal';

  @override
  String get driverChargeAppealOnce =>
      'You can appeal a charge only once. The appeal is decided by someone who did not issue or approve it.';

  @override
  String get driverChargeIssueExplanation =>
      'Write at least 10 characters explaining why you dispute the charge.';

  @override
  String get driverChargeIssueAck =>
      'Confirm that you have read the statement.';

  @override
  String get driverChargeIssueSignature => 'Sign before submitting.';

  @override
  String get driverChargeIssueReason =>
      'Write at least 10 characters for the appeal.';

  @override
  String get driverChargeOffline =>
      'You are offline. A charge response is recorded only online, so nothing was saved. Connect and try again.';

  @override
  String get driverChargeSaved =>
      'Your response was recorded with the server time.';

  @override
  String get driverChargeAppealSaved => 'Your appeal was recorded.';

  @override
  String get driverChargeStaffReadOnly =>
      'Notices, reviews, scheduling and deductions are recorded on the web. This screen shows them read only.';

  @override
  String get driverChargeNoActions =>
      'No action is waiting for you on this charge.';

  @override
  String get driverChargeStatusIssued => 'Issued, not yet sent to you';

  @override
  String get driverChargeStatusNotified => 'Waiting for your response';

  @override
  String get driverChargeStatusAccepted => 'Accepted by driver';

  @override
  String get driverChargeStatusDisputed => 'Disputed by driver';

  @override
  String get driverChargeStatusRefused => 'Refusal recorded with a witness';

  @override
  String get driverChargeStatusSupervisorApproved => 'Approved by supervisor';

  @override
  String get driverChargeStatusFinanceApproved => 'Approved by finance';

  @override
  String get driverChargeStatusUnderAppeal => 'Under appeal';

  @override
  String get driverChargeStatusScheduled => 'Deduction scheduled';

  @override
  String get driverChargeStatusDeducted => 'Fully deducted';

  @override
  String get driverChargeStatusWaived => 'Waived';

  @override
  String get driverChargeStatusCancelled => 'Cancelled, wrongly issued';

  @override
  String get driverChargeCatTrafficFine => 'Traffic fine';

  @override
  String get driverChargeCatAccidentDamage => 'Accident damage';

  @override
  String get driverChargeCatTyreDamage => 'Tyre damage';

  @override
  String get driverChargeCatMissingItem => 'Missing item';

  @override
  String get driverChargeCatHandoverDamage => 'Handover damage';

  @override
  String get driverChargeCatOther => 'Other';

  @override
  String get driverChargeSrcAccident => 'Accident case';

  @override
  String get driverChargeSrcHandover => 'Vehicle handover';

  @override
  String get driverChargeSrcInspection => 'Inspection';

  @override
  String get driverChargeSrcChecklist => 'Checklist';

  @override
  String get driverChargeSrcTyre => 'Tyre record';

  @override
  String get driverChargeSrcFine => 'Traffic fine record';

  @override
  String get driverChargeSrcNone => 'No linked record';

  @override
  String get driverChargeReplaced =>
      'This charge was cancelled as wrongly issued and replaced by another charge.';

  @override
  String get handoverAuthSignaturesTitle => 'Driver signatures';

  @override
  String get handoverAuthHanding => 'Handing over';

  @override
  String get handoverAuthReceiving => 'Receiving';

  @override
  String get handoverAuthNotSigned => 'Not signed';

  @override
  String handoverAuthSignedLine(String name, String time) {
    return '$name, signed $time (server time)';
  }

  @override
  String get handoverAuthSignHanding => 'Sign as the handing driver';

  @override
  String get handoverAuthSignReceiving => 'Sign as the receiving driver';

  @override
  String get handoverAuthSignerName => 'Name of the person signing';

  @override
  String get handoverAuthSignerHint =>
      'Needed only when the driver was not picked from the driver register.';

  @override
  String get handoverAuthHandingFirst =>
      'The handing driver signs first, then the receiving driver.';

  @override
  String get handoverAuthFrozen =>
      'Signed record. The content is locked and can no longer be changed.';

  @override
  String get handoverAuthLocation => 'Handover location';

  @override
  String handoverAuthLocationCaptured(String coords) {
    return 'Recorded by the device: $coords';
  }

  @override
  String get handoverAuthLocationDenied => 'Location permission was refused.';

  @override
  String get handoverAuthLocationUnavailable => 'Location could not be read.';

  @override
  String get handoverAuthLocationNone =>
      'No location recorded yet. It is recorded with each signature.';

  @override
  String get handoverAuthOpenMap => 'Open in map';

  @override
  String get handoverAuthReadingLocation => 'Reading the device location...';

  @override
  String get handoverAuthSignSubmit => 'Record signature';

  @override
  String get handoverAuthOffline =>
      'You are offline. A handover signature is recorded only online, so nothing was saved. Connect and try again.';

  @override
  String get handoverAuthSigned => 'Signature recorded with the server time.';

  @override
  String handoverAuthDocumentNo(String number) {
    return 'Document no. $number';
  }

  @override
  String get handoverAuthHourMeter => 'Hour meter (hours)';

  @override
  String get handoverAuthSite => 'Site';

  @override
  String get handoverAuthDriverRegister => 'Pick from the driver register';

  @override
  String get handoverAuthDriverNotListed => 'Not in the register';

  @override
  String get handoverAuthSigningStepInfo =>
      'Both drivers sign on the handover page after you save it, while online. Each signature is stamped with the server time and the device location, and the record is locked after the first signature.';

  @override
  String get handoverAuthOpenToSign =>
      'The handover is saved as a draft. Open it now to collect both signatures.';

  @override
  String get handoverAuthLegacySignature =>
      'Driver signature recorded before two-party signing';

  @override
  String get handoverAuthNotAvailable =>
      'Two-party signing is not available on the server yet. Ask an administrator.';

  @override
  String get storeHistoryCopyCatalog =>
      'historyTitle=Store history~itemTitle=Stock item~onHand=On hand~reserved=Reserved~available=Available~minLevel=Minimum~criticalLevel=Critical~levelsNote=Reorder levels are set on the web by an admin.~recent=Recent movements~fullHistory=Full history~loadMore=Load more~noMovements=No movements yet~noMovementsBody=Receipts, issues, transfers and counts for this item appear here once they are posted.~noMatch=No movements match these filters~noMatchBody=Widen the dates or clear a filter.~balanceAfter=Balance~by=By~ref=Ref~unknownUser=Not recorded~cat_receipt=Receipt~cat_issue=Issue~cat_returned=Return~cat_transfer=Transfer~cat_adjustment=Adjustment~cat_count=Count~cat_opening=Opening balance~cat_erpLedger=ERP ledger~cat_other=Other~filter_all=All types~dateRange=Dates~anyDate=Any date~allLocations=All locations~location=Location~searchItem=Search item~clearFilters=Clear filters~type=Type~stockIn=Stock in~stockOut=Stock out~net=Net change~openingsNote=Opening balances are not counted as stock in.~byMonth=By month~summaryFailed=Totals could not be loaded.~summaryCapped=Too many movements to total. Narrow the dates.~receive=Receive stock~type_receipt=Receipt (new stock)~type_returned=Return to store~quantity=Quantity~reference=Reference (GRN, job card)~reason=Note~post=Post~cancel=Cancel~postedTitle=Stock posted~postedBody=New balance~done=Done~receiveNote=Posted straight to the stock ledger. The server checks that you are allowed to post this type.~qtyRequired=Enter a quantity~qtyPositive=Quantity must be more than zero~qtyWhole=Use a whole number~qtyTooLarge=That quantity is too large~refTooLong=The reference is too long~postOffline=No connection. Nothing was posted; try again when you are online.~postFailed=The movement could not be posted.~loadFailed=Stock history could not be loaded.~openItem=Open item details';

  @override
  String handoverAuthOnBehalf(String name) {
    return 'I am signing on behalf of $name';
  }

  @override
  String get handoverAuthOnBehalfRequired =>
      'Confirm that you are signing on behalf of this person.';

  @override
  String get handoverAuthBlocked =>
      'Your account is linked to the other driver on this handover, so you cannot sign for this party. Leave this signature for the driver or a supervisor.';

  @override
  String get handoverAuthSignedOnBehalf =>
      'Signed on their behalf by a supervisor';

  @override
  String get handoverAuthSentBack =>
      'Sent back for correction. The signatures were cleared. Correct the handover and sign again.';

  @override
  String get handoverAuthBadSignature =>
      'The signature could not be read. Clear it and sign again.';

  @override
  String get driverChargeWitnessConfirm => 'Confirm the refusal you witnessed';

  @override
  String get driverChargeWitnessIntro =>
      'You were named as the witness to the driver refusing to sign this notice. Confirm only what you saw yourself.';

  @override
  String get driverChargeWitnessPending =>
      'Refusal recorded. Waiting for the named witness to confirm it from their own account.';

  @override
  String get driverChargeWitnessSaved =>
      'Your witness confirmation was recorded with the server time.';

  @override
  String get handoverAuthReceivingOtherAccount =>
      'You gave the handing signature on this device account. The receiving signature must come from another person: the receiving driver\'s own account or a different supervisor.';

  @override
  String get handoverAuthSiteRequired =>
      'Enter the site. This vehicle has no site in the fleet register.';

  @override
  String get handoverAuthSiteFromRegister =>
      'Taken from the fleet register for this vehicle.';

  @override
  String get signatureSignAgain =>
      'The signature is too short to be read. Please sign again with your full signature.';

  @override
  String get driverChargeLinkUnverified =>
      'Link to source not confirmed by record';

  @override
  String get driverChargeAppealClosedDeducted =>
      'Deductions have started, so this charge can no longer be appealed here. A manager or finance can waive the remainder.';

  @override
  String get profileSyncQueueTitle => 'Sync queue';

  @override
  String get syncQueueStatPending => 'Pending';

  @override
  String get syncQueueStatAttention => 'Needs attention';

  @override
  String get syncQueueStatSent => 'Sent';

  @override
  String get syncQueueStatSentCaption => 'Still on this device';

  @override
  String syncQueueLastAttempt(String time) {
    return 'Last sync attempt: $time';
  }

  @override
  String get syncQueueNoAttempt =>
      'No sync attempt recorded on this device yet';

  @override
  String get syncQueueRunning => 'A sync is running now';

  @override
  String get syncQueueSyncNow => 'Sync now';

  @override
  String get syncQueueOfflineReason =>
      'You are offline. Your work is safe on this phone and will be sent when you are back online.';

  @override
  String get syncQueueNothingToSend => 'Nothing is waiting to be sent.';

  @override
  String get syncQueueRequested =>
      'Sync requested. This list updates as items are sent.';

  @override
  String get syncQueueRequestFailed => 'Could not start a sync. Try again.';

  @override
  String get syncQueueEmptyTitle => 'Everything is synced';

  @override
  String get syncQueueEmptyMessage =>
      'Nothing from this device is waiting to be sent.';

  @override
  String get syncQueueLoadFailedTitle => 'Could not read the sync queue';

  @override
  String get syncQueueLoadFailedMessage =>
      'Your queued work is still on this phone. Try again.';

  @override
  String get syncQueueSectionItems => 'Queued items';

  @override
  String syncTypeInspection(String asset) {
    return 'Inspection $asset';
  }

  @override
  String syncQueueItemQueued(String time) {
    return 'Queued $time';
  }

  @override
  String syncQueueAttempts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attempts',
      one: '1 attempt',
      zero: 'Not tried yet',
    );
    return '$_temp0';
  }

  @override
  String syncQueueNextAttempt(String time) {
    return 'Next try $time';
  }

  @override
  String get syncQueueStateWaiting => 'Waiting to send';

  @override
  String get syncQueueStateSending => 'Sending now';

  @override
  String get syncQueueStateRetrying => 'Will try again';

  @override
  String get syncQueueStateOnHold => 'On hold';

  @override
  String get syncQueueStateNeedsAttention => 'Needs attention';

  @override
  String get syncQueueStateSent => 'Sent';

  @override
  String get syncQueueRetry => 'Retry';

  @override
  String get syncQueueRetried => 'Put back in the queue.';

  @override
  String get syncQueueRetryNotNeeded =>
      'This item is no longer waiting for a retry.';

  @override
  String get syncQueueRetryFailed => 'Could not retry this item. Try again.';

  @override
  String get syncQueueErrorFallback => 'This item could not be sent.';

  @override
  String get syncTypeTyreChange => 'Tyre change';

  @override
  String get syncTypeWorkOrder => 'Work order';

  @override
  String get syncTypeRca => 'Root cause analysis';

  @override
  String get syncTypeReportIssue => 'Reported issue';

  @override
  String get syncTypeStockAdjust => 'Stock count';

  @override
  String get syncTypeWorkOrderStatus => 'Work order status';

  @override
  String get syncTypeCorrectiveActionStatus => 'Corrective action status';

  @override
  String get syncTypeChecklistSubmission => 'Checklist';

  @override
  String get syncTypeChecklistAssignmentStatus => 'Checklist assignment';

  @override
  String get syncTypeOdometerLog => 'Odometer reading';

  @override
  String get syncTypeEngineHoursLog => 'Engine hours reading';

  @override
  String get syncTypeReportAccident => 'Accident report';

  @override
  String get syncTypeWashRecord => 'Vehicle wash';

  @override
  String get syncTypeWorkshopEvent => 'Workshop activity';

  @override
  String get syncTypeInventoryCountLine => 'Inventory count line';

  @override
  String get syncTypeUnknown => 'Unrecognised entry';

  @override
  String get profileDraftsTitle => 'Drafts';

  @override
  String get profileDraftsEmptyTitle => 'No drafts';

  @override
  String get profileDraftsEmptyMessage =>
      'Unfinished checklists and inspections you start on this phone appear here.';

  @override
  String get profileDraftsLoadFailedTitle => 'Could not read your drafts';

  @override
  String get profileDraftsLoadFailedMessage =>
      'Your drafts are still on this phone. Try again.';

  @override
  String get profileDraftKindChecklist => 'Checklist';

  @override
  String get profileDraftKindInspection => 'Inspection';

  @override
  String profileDraftEdited(String time) {
    return 'Last edited $time';
  }

  @override
  String get profileDraftNoAsset => 'No asset picked yet';

  @override
  String get profileDraftResume => 'Resume';

  @override
  String get profileDraftDiscard => 'Discard';

  @override
  String get profileDraftDiscardTitle => 'Discard this draft?';

  @override
  String get profileDraftDiscardMessage =>
      'Everything recorded in this draft, including its photos and signatures, is removed from this phone. This cannot be undone.';

  @override
  String get profileDraftDiscarded => 'Draft discarded.';

  @override
  String get profileDraftDiscardFailed =>
      'Could not discard the draft. Try again.';

  @override
  String get syncQueueInspectionRetried =>
      'Tried to send your inspections again. The status below is up to date.';

  @override
  String get accidentTasksTitle => 'My accident tasks';

  @override
  String get accidentTasksAssignedToMe => 'Assigned to me';

  @override
  String get accidentTasksForMyTeam => 'For my team';

  @override
  String get accidentTasksEmpty => 'Nothing waiting for you on accident cases.';

  @override
  String get accidentTasksNotOn =>
      'Accident task tracking is not switched on yet.';

  @override
  String get accidentTasksLoading => 'Loading your tasks...';

  @override
  String get accidentTasksOverdue => 'Overdue';

  @override
  String get accidentTasksDueSoon => 'Due soon';

  @override
  String get accidentTasksOnTime => 'On time';

  @override
  String get accidentTasksNoTarget => 'No target';

  @override
  String accidentTasksCase(String ref) {
    return 'Case $ref';
  }

  @override
  String accidentTasksInStep(String days) {
    return '$days in this step';
  }

  @override
  String accidentTasksDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get accidentTasksToday => 'today';

  @override
  String accidentTasksDue(String time) {
    return 'Due $time';
  }

  @override
  String accidentTasksSummary(String open, String overdue) {
    return '$open open, $overdue overdue';
  }

  @override
  String get accidentRegisterMine => 'Mine';

  @override
  String get accidentTasksRoleNames =>
      'admin=Admin~manager=Manager~director=Director~inspector=Inspector~tyre_man=Tyre Technician~reporter=Reporter~driver=Driver~mechanic=Mechanic~electrician=Electrician~maintenance_supervisor=Maintenance Supervisor~workshop_supervisor=Workshop Supervisor~tyre_data_collector=Tyre Data Collector~pmv_manager=PMV Manager~workshop_area_manager=Workshop Area Manager~workshop_maintenance_area_manager=Workshop Maintenance Area Manager~fleet_supervisor=Fleet Supervisor~fleet_incharge=Fleet Incharge~store_keeper=Store Keeper';

  @override
  String get devicesTitle => 'Devices';

  @override
  String get devicesProfileRowValue => 'Gauges, scanners, printers';

  @override
  String get devicesIntro =>
      'Gauges, handheld scanners and label printers added on this phone. Only you see this list.';

  @override
  String get devicesEmptyTitle => 'No devices yet';

  @override
  String get devicesEmptyMessage =>
      'Add a tread or pressure gauge, a handheld scanner or a label printer.';

  @override
  String get devicesLoadFailed =>
      'The saved devices could not be read on this phone.';

  @override
  String get devicesAdd => 'Add device';

  @override
  String get devicesKindTread => 'Tread depth gauge';

  @override
  String get devicesKindPressure => 'Tyre pressure gauge';

  @override
  String get devicesKindCombined => 'Tread and pressure gauge';

  @override
  String get devicesKindScanner => 'Barcode or RFID handheld';

  @override
  String get devicesKindRfid => 'UHF RFID reader';

  @override
  String get devicesKindPrinter => 'Label printer';

  @override
  String get devicesTransportBle => 'Bluetooth';

  @override
  String get devicesTransportHid => 'Keyboard mode';

  @override
  String get devicesTransportNetwork => 'Network';

  @override
  String get devicesTransportSimulator => 'Simulator (testing only)';

  @override
  String get devicesBluetoothOff =>
      'Bluetooth is off. Turn it on to add or use a Bluetooth device.';

  @override
  String get devicesPermissionDenied =>
      'Tyre Pulse is not allowed to use Bluetooth. Allow it, or turn it on in the phone settings.';

  @override
  String get devicesBluetoothUnsupported =>
      'This phone has no Bluetooth LE. Keyboard-mode and network devices still work.';

  @override
  String get devicesAllowBluetooth => 'Allow Bluetooth';

  @override
  String get devicesScanning => 'Looking for nearby devices…';

  @override
  String get devicesScanNone =>
      'No devices found. Wake the device and keep it close to the phone.';

  @override
  String get devicesScanAgain => 'Scan again';

  @override
  String get devicesUnnamed => 'Unnamed device';

  @override
  String get devicesChooseKind => 'What is this device?';

  @override
  String get devicesChooseConnection => 'How does it connect?';

  @override
  String get devicesNameLabel => 'Device name';

  @override
  String get devicesHostLabel => 'Printer IP address';

  @override
  String get devicesPortLabel => 'Port';

  @override
  String get devicesLanguageLabel => 'Printer language';

  @override
  String get devicesLabelSizeLabel => 'Label size';

  @override
  String get devicesSave => 'Save device';

  @override
  String get devicesFieldRequired => 'Fill in this field.';

  @override
  String get devicesHidHint =>
      'First pair the device with the phone as a keyboard in the phone\'s Bluetooth settings, then save it here.';

  @override
  String get devicesTest => 'Test';

  @override
  String get devicesTestRead => 'Read once';

  @override
  String get devicesTestPrint => 'Print test label';

  @override
  String get devicesTestLabelName => 'Tyre Pulse test label';

  @override
  String devicesTestReading(String value) {
    return 'Read $value';
  }

  @override
  String get devicesTestPrinted => 'Test label sent to the printer.';

  @override
  String get devicesForget => 'Forget';

  @override
  String devicesForgetConfirm(String name) {
    return 'Forget $name? You can add it again later.';
  }

  @override
  String devicesBattery(int level) {
    return 'Battery $level%';
  }

  @override
  String get devicesErrorNotConnected =>
      'The device did not connect. Check it is switched on and close by.';

  @override
  String get devicesErrorTimeout => 'The device did not answer in time.';

  @override
  String get devicesErrorNoReading =>
      'No reading arrived. Take the measurement on the gauge and try again.';

  @override
  String get devicesErrorUnreadable =>
      'The device sent data this app cannot read. Its settings need the maker\'s specification.';

  @override
  String get devicesErrorNotConfigured =>
      'This device is missing its connection settings.';

  @override
  String get devicesErrorPrintFailed =>
      'The label could not be printed. Check the printer has paper and is on.';

  @override
  String get devicesErrorUnsupported => 'This device cannot do that.';

  @override
  String get devicesErrorVendorSdk =>
      'This reader needs its maker\'s software, which is not installed yet. Use it in keyboard mode for now.';

  @override
  String get gaugeReadPressure => 'Read pressure from gauge';

  @override
  String get gaugeReadTread => 'Read tread from gauge';

  @override
  String get gaugeNoGauge =>
      'No gauge is set up for this reading. Add one under Profile > Devices.';

  @override
  String get gaugePickTitle => 'Choose a gauge';

  @override
  String gaugeReadingFrom(String device) {
    return 'Reading from $device…';
  }

  @override
  String get gaugeConfirmTitle => 'Use this reading?';

  @override
  String gaugeConfirmBody(String device, String value, String position) {
    return '$device measured $value on $position.';
  }

  @override
  String gaugeConfirmReplace(String old) {
    return 'This replaces the value already entered ($old).';
  }

  @override
  String get gaugeUseReading => 'Use reading';

  @override
  String get gaugeHidTitle => 'Send the reading';

  @override
  String gaugeHidMessage(String device) {
    return 'Press the send button on $device. The value appears below.';
  }

  @override
  String get gaugeHidField => 'Value from the gauge';

  @override
  String gaugeValuePsi(String value) {
    return '$value psi';
  }

  @override
  String gaugeValueMm(String value) {
    return '$value mm';
  }

  @override
  String get hidScannerReady =>
      'Handheld scanner ready: press the trigger to look up a tyre or asset.';

  @override
  String get labelPrint => 'Print label';

  @override
  String get labelChoosePrinter => 'Print label on';

  @override
  String get labelPrintPdf => 'System printer or PDF';

  @override
  String labelPrinted(String printer) {
    return 'Label sent to $printer.';
  }

  @override
  String get labelUnicodeNote =>
      'Arabic or Urdu text on this label prints correctly only through the system printer or PDF.';

  @override
  String syncQueuePhotoFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos could not upload',
      one: 'A photo could not upload',
    );
    return '$_temp0';
  }

  @override
  String get syncQueuePhotoRetry => 'Retry photo';

  @override
  String get syncQueuePhotoRetried =>
      'The photo will be tried again on the next sync.';

  @override
  String get syncQueuePhotoRemove => 'Send without this photo';

  @override
  String get syncQueuePhotoRemoveTitle => 'Send without this photo?';

  @override
  String get syncQueuePhotoRemoveMessage =>
      'This photo is evidence for the record. If you remove it, the record is sent without it and the photo cannot be recovered from the queue. Retake it from the record if you can.';

  @override
  String get syncQueuePhotoRemoveConfirm => 'Remove photo';

  @override
  String get syncQueuePhotoRemoved =>
      'Photo removed. The record will be sent without it.';

  @override
  String get syncQueuePhotoActionFailed => 'That did not work. Try again.';

  @override
  String get fleetListOffRoadFilter => 'Off road';

  @override
  String inspectionPickerCollapsedNote(int assets, int rows) {
    return '$assets asset numbers from $rows register rows. A number used in more than one country is listed once: choose a country to inspect the right machine.';
  }

  @override
  String get workshopIntakeCopyCatalog =>
      'title=Vehicle intake~subtitle=Add vehicles and confirm the ones sent to you~open=Vehicle intake~waitingBanner=%n% vehicles waiting for you to confirm~waitingBannerOne=1 vehicle waiting for you to confirm~tabWaiting=Waiting for me~tabAdd=Add vehicle~noAccess=You need the Add workshop vehicles or Confirm workshop vehicles permission. Ask your administrator.~loading=Loading vehicles~loadFailed=The vehicles could not be loaded.~emptyTitle=Nothing is waiting for you~emptyMessage=New vehicles routed to you appear here. Pull down to check again.~enteredBy=Entered by %name%~system=System~jobCard=Job card~ownEntry=You entered this one. Another supervisor confirms it.~confirm=Confirm~return=Return~confirmed=Vehicle confirmed.~confirmFailed=The vehicle could not be confirmed.~notRouted=This vehicle is not routed to you.~alreadyConfirmed=Someone already confirmed this vehicle.~refused=You cannot confirm a vehicle you entered.~returnTitle=Return to the person who entered it~reason=Reason~reasonHint=What needs fixing?~reasonShort=Write at least 5 characters.~returned=Vehicle returned.~returnFailed=The vehicle could not be returned.~cancel=Cancel~assetCode=Asset code~assetRequired=Enter the asset code.~site=Workshop site~siteHint=From the fleet register. Change only if the vehicle is at another site.~complaint=Complaint~jobCardNo=Job card no (optional)~workType=Work type~priority=Priority~notSet=Not set~send=Send to supervisor~sent=Sent. The supervisor on shift gets a notice.~updatedRow=Updated.~sameRow=Nothing changed.~listedRow=This vehicle is already in the workshop list.~invalidRow=Check the asset code.~releasedRow=This vehicle was already released.~sendFailed=The vehicle could not be sent. Check the signal and try again.~pickCountry=Choose one country first. Vehicles are entered per country.~wt_Repair=Repair~wt_Emergency=Breakdown~wt_Preventive Maintenance=Preventive maintenance~wt_Service=Service~wt_Tyre Change=Tyre change~wt_Inspection=Inspection~wt_Other=Other~pr_Low=Low~pr_Medium=Medium~pr_High=High~pr_Critical=Critical~src_sheet=Shared sheet~src_phone=Phone~src_manual=Typed~src_erp=ERP job card~src_excel_upload=Daily Excel~plate=Plate~vehicleType=Type~make=Make~plateMissing=Plate missing in fleet register~typeMissing=Type missing in fleet register~notInRegister=Not in the fleet register~lookupFailed=The vehicle could not be looked up. Check the network.~lookingUp=Looking up the vehicle...~siteChanged=Changed from register site %site%~openItem=Fill from open item~noItem=None, type it~noOpenItems=No open repair request, defect or work order. Type the complaint.~from_repair_request=Repair request %ref%~from_corrective_action=Defect: %ref%~from_work_order=Work order %ref%';

  @override
  String get washStepVehicle => 'Vehicle';

  @override
  String get washStepType => 'Wash type';

  @override
  String get washStepPhotos => 'Photos';

  @override
  String get washStepReview => 'Review and save';

  @override
  String get washStepOptional => 'Optional';

  @override
  String washStepProgress(int done, int total) {
    return '$done of $total steps done';
  }

  @override
  String washLoggedBy(String name, String time) {
    return 'Logged by $name · today $time';
  }

  @override
  String get washLoggedByNote =>
      'Recorded automatically from your sign-in. It cannot be changed.';

  @override
  String get washLoggedBySelf => 'you';

  @override
  String get washMissingVehicle => 'Pick a vehicle';

  @override
  String get washMissingType => 'Choose a wash type';

  @override
  String get washMissingEvidence => 'Finish the chemical details';

  @override
  String washLastWash(String date) {
    return 'Last wash $date';
  }

  @override
  String washDaysSince(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
      zero: 'Washed today',
    );
    return '$_temp0';
  }

  @override
  String get washNoHistoryForAsset => 'No wash recorded yet';

  @override
  String get washDueBadge => 'Due for wash';

  @override
  String washOverdueBadge(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days overdue',
      one: '1 day overdue',
    );
    return '$_temp0';
  }

  @override
  String get washUpToDateBadge => 'Up to date';

  @override
  String get washHistoryChecking => 'Checking wash history...';

  @override
  String get washHistoryUnavailable => 'Wash history could not be checked';

  @override
  String get washTypeExteriorDesc => 'Body wash';

  @override
  String get washTypeInteriorDesc => 'Cab cleaning';

  @override
  String get washTypeFullDesc => 'Inside and out';

  @override
  String get washTypeEngineBayDesc => 'Engine compartment degrease';

  @override
  String get washTypeUndercarriageDesc => 'Chassis and wheels';

  @override
  String get washTypeSteamDesc => 'Steam clean';

  @override
  String get washTypeWaterlessDesc => 'Spray and wipe, no water';

  @override
  String washProductsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products',
      one: '1 product',
      zero: 'No products',
    );
    return '$_temp0';
  }

  @override
  String get washPhotosBefore => 'Before washing';

  @override
  String get washPhotosAfter => 'After washing';

  @override
  String washPhotosCount(int count, int max) {
    return '$count of $max photos';
  }

  @override
  String get washPhotosOptional =>
      'Optional. Before and after photos prove the wash was done.';

  @override
  String get washReviewTitle => 'Check before saving';

  @override
  String get washSavedTitle => 'Wash saved';

  @override
  String get washSavedOfflineMessage =>
      'You are offline. The wash is saved on this phone and uploads automatically when there is a signal.';

  @override
  String get washSavedOnlineMessage =>
      'Saved on this phone and uploading now. Check Sync if it does not appear.';

  @override
  String get washLogAnother => 'Log another wash';

  @override
  String get washHistoryTitle => 'Wash history';

  @override
  String get washStatLastSevenDays => 'Last 7 days';

  @override
  String get washStatThisMonth => 'This month';

  @override
  String get washStatTopAsset => 'Most washed this month';

  @override
  String get washStatNone => 'None yet';

  @override
  String washCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count washes',
      one: '1 wash',
      zero: 'No washes',
    );
    return '$_temp0';
  }

  @override
  String get washFilterAllDates => 'All dates';

  @override
  String get washFilterSevenDays => '7 days';

  @override
  String get washFilterThirtyDays => '30 days';

  @override
  String get washFilterPickDates => 'Pick dates';

  @override
  String get washFilterAllTypes => 'All types';

  @override
  String get washFilterClear => 'Clear filters';

  @override
  String get washHistoryNoMatch => 'No washes match these filters';

  @override
  String washPhotoCountShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '1 photo',
    );
    return '$_temp0';
  }

  @override
  String get washChangeVehicle => 'Change vehicle';

  @override
  String get washTypeHint =>
      'A wash always covers the whole vehicle. Choose Full when the cabin was cleaned inside too.';

  @override
  String get washTypeExteriorHint => 'Outside of the whole vehicle';

  @override
  String get washTypeFullHint =>
      'Outside of the whole vehicle and the cabin inside';

  @override
  String get washCostLabel => 'Cost';

  @override
  String get washCostNoCharge => 'No charge · washed in-house';

  @override
  String washRecordedAsType(String type) {
    return 'Recorded as $type';
  }

  @override
  String get washMissingPhotos => 'Take before and after photos';

  @override
  String get washPhotosRequired =>
      'At least one before and one after photo, taken with the camera now. Each photo is stamped with its time and location.';

  @override
  String washPhotoStamp(String time, String place) {
    return '$time · $place';
  }

  @override
  String get washGpsNone => 'No GPS';

  @override
  String get washReadOnlyNote =>
      'This record cannot be changed on the phone. Corrections are made on the web by an administrator, and every change is kept in the audit history.';

  @override
  String get washRecordIdLabel => 'Record ID';

  @override
  String get washCapturedOnDevice => 'Captured on device';

  @override
  String get washSiteFromVehicle =>
      'Taken from the vehicle record. It cannot be changed here.';

  @override
  String get washAuditTitle => 'Audit record';

  @override
  String washNextDue(String date) {
    return 'Next wash due $date';
  }

  @override
  String get washVerificationLabel => 'Supervisor check';

  @override
  String get washVerificationPending => 'Waiting for a supervisor to verify';

  @override
  String washVerificationVerified(String name, String time) {
    return 'Verified by $name on $time';
  }

  @override
  String get washVerificationNotRequired =>
      'No check needed: logged by a supervisor';

  @override
  String get washVerificationUnknown => 'Not set up on this server yet';

  @override
  String get washVerifyAction => 'Verify this wash';

  @override
  String get washVerifyNoteHint => 'Note (optional)';

  @override
  String get washVerifyDone => 'Wash verified';

  @override
  String get washVerifyFailed => 'Could not verify this wash. Try again.';

  @override
  String get washVerifyOwnEntry =>
      'You logged this wash, so another supervisor must verify it.';

  @override
  String get washPendingBadge => 'To verify';

  @override
  String get syncSheetAllSynced => 'All synced';

  @override
  String syncSheetLastAttempt(String ago) {
    return 'last attempt $ago';
  }

  @override
  String get syncSheetNoAttempt => 'no sync attempt yet';

  @override
  String syncSheetWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count waiting',
      one: '1 waiting',
    );
    return '$_temp0';
  }

  @override
  String syncSheetNeedsAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count need attention',
      one: '1 needs attention',
    );
    return '$_temp0';
  }

  @override
  String sheetSeeAll(int count) {
    return 'See all ($count)';
  }

  @override
  String get timeAgoJustNow => 'just now';

  @override
  String timeAgoMinutes(int count) {
    return '$count min ago';
  }

  @override
  String timeAgoHours(int count) {
    return '$count h ago';
  }

  @override
  String timeAgoDays(int count) {
    return '$count d ago';
  }

  @override
  String get tyreEditorEyebrow => 'Tyre position';

  @override
  String tyrePosNameWithRole(String side, String axle, String role) {
    return '$side, $axle, $role';
  }

  @override
  String tyrePosNameNoRole(String side, String axle) {
    return '$side, $axle';
  }

  @override
  String get tyrePosSideLeft => 'Left';

  @override
  String get tyrePosSideRight => 'Right';

  @override
  String tyrePosAxleFront(String number) {
    return 'front axle $number';
  }

  @override
  String tyrePosAxleRearNumbered(String number) {
    return 'rear axle $number';
  }

  @override
  String get tyrePosAxleRear => 'rear axle';

  @override
  String get tyrePosAxleCentre => 'centre axle';

  @override
  String get tyrePosAxleRearCentre => 'rear-centre axle';

  @override
  String get tyrePosAxleRearmost => 'rearmost axle';

  @override
  String get tyrePosRoleInner => 'inner';

  @override
  String get tyrePosRoleOuter => 'outer';

  @override
  String get tyreEditorSectionMeasurements => 'Measurements';

  @override
  String get tyreEditorSectionTyre => 'Tyre';

  @override
  String get tyreEditorFittedTitle => 'Fitted tyre';

  @override
  String tyreEditorFittedOn(String date) {
    return 'Fitted $date';
  }

  @override
  String tyreEditorKmAtFitment(String km) {
    return '$km km at fitment';
  }

  @override
  String tyreEditorKmRun(String km) {
    return '$km km run since fitment';
  }

  @override
  String get tyreEditorFittedSerialMissing => 'Serial not recorded';

  @override
  String get tyreEditorFittedNotLoaded => 'Fitted tyre not loaded';

  @override
  String get tyreEditorFittedNotLoadedHint =>
      'The tyre register could not be read. You can still record this wheel.';

  @override
  String get tyreEditorFittedNone => 'No tyre on record for this position';

  @override
  String tyreEditorSerialDiffers(String serial) {
    return 'Different from the tyre on record ($serial)';
  }

  @override
  String get tyreEditorUnitPsi => 'psi';

  @override
  String get tyreEditorUnitMm => 'mm';

  @override
  String get tyreEditorNumberInvalid => 'Enter a number.';

  @override
  String get tyreEditorPressureRange => 'Enter a pressure from 0 to 200 psi.';

  @override
  String get tyreEditorTreadRange => 'Enter a tread depth from 0 to 30 mm.';

  @override
  String get tyreEditorPressureUnusual =>
      'Unusual pressure for a tyre. Check the reading.';

  @override
  String get tyreEditorTreadUnusual =>
      'Unusual tread depth. Check the reading.';

  @override
  String tyreEditorPreviousReading(String date, String values) {
    return 'Last inspection $date: $values';
  }

  @override
  String tyreEditorPreviousReadingUndated(String values) {
    return 'Last inspection: $values';
  }

  @override
  String get tyreEditorConditionSelected => 'Selected';

  @override
  String get tyreEditorPositionMap => 'Position on the vehicle';

  @override
  String get introTagline => 'FLEET TYRE OPERATIONS';

  @override
  String get introSkip => 'Skip';

  @override
  String get introSkipSemantics => 'Skip the intro';

  @override
  String get profileReplayIntro => 'Replay intro';

  @override
  String get accidentIssueAssetMissing =>
      'Select a fleet asset or enter an asset number.';

  @override
  String get accidentIssueSiteRequired => 'Incident site is required.';

  @override
  String get accidentIssueEventTypeRequired => 'Select an event type.';

  @override
  String get accidentIssueNarrativeRequired => 'Describe what happened.';

  @override
  String get accidentIssueFutureIncident =>
      'Incident date and time cannot be in the future.';

  @override
  String get accidentIssueDriverNameRequired => 'Driver name is required.';

  @override
  String get accidentIssueSafetyQuestions =>
      'Answer every people and safety question.';

  @override
  String get accidentIssuePassengerCount => 'Record the passenger count.';

  @override
  String get accidentIssueInjuryDetails =>
      'Record the injury count and details.';

  @override
  String get accidentIssueEmergencyDetails =>
      'Record the emergency response details.';

  @override
  String get accidentIssueThirdPartyNajmQuestions =>
      'Answer the third-party and Najm questions.';

  @override
  String get accidentIssueThirdPartyDetails =>
      'Record the third party, contact, and vehicle or plate.';

  @override
  String get accidentIssueThirdPartyInvoice =>
      'Record the third-party invoice number.';

  @override
  String get accidentIssueNajmReference => 'Record the Najm reference.';

  @override
  String accidentIssuePhotosMissing(int count) {
    return '$count required photograph(s) are still missing.';
  }

  @override
  String get tyreActionRotateNeedsIdentityMessage =>
      'A rotation needs a tyre serial or an asset number.';

  @override
  String get workOrderStatusClosed => 'Closed';

  @override
  String get workOrderStatusCancelled => 'Cancelled';

  @override
  String get workOrderStatusOnHold => 'On hold';

  @override
  String get workOrderStatusWaitingParts => 'Waiting for parts';

  @override
  String get handoverFullCopyCatalog =>
      'typeTitle=What kind of handover?~type_shift_change=Shift change~type_reassignment=Driver to driver~type_to_workshop=To workshop~type_from_workshop=From workshop~type_site_transfer=Site transfer~type_yard_in=Yard in~type_yard_out=Yard out~type_checkout=Check-out~type_checkin=Check-in~hint_shift_change=Day and night drivers swap the same vehicle~hint_reassignment=The vehicle moves to a new driver~hint_to_workshop=The driver leaves the vehicle at the workshop~hint_from_workshop=The workshop returns the vehicle after repair~hint_site_transfer=The vehicle moves to another site~hint_yard_in=The vehicle is parked in the yard~hint_yard_out=The vehicle leaves the yard~shift=Shift~shift_day=Day~shift_night=Night~needShift=Choose the day or night shift.~toSite=To site~toSiteHint=Site the vehicle is going to~needToSite=Choose the site the vehicle is going to.~people=Drivers~giverLabel=Handing over (giver)~receiverLabel=Taking over (receiver)~step_vehicle=Vehicle~step_previous=Previous shift~step_meters=Meters~step_checklist=Walk-around~step_equipment=Equipment~step_documents=Documents~step_damage=Damage~step_outcome=Outcome~step_signatures=Signatures~step_review=Review~stepOf=Step %i% of %n%~prevTitle=Left by the last driver~prevLoading=Checking the last handover...~prevNone=No earlier handover for this vehicle.~prevUnavailable=The last handover cannot be shown on this server yet. You can continue.~prevOffline=You are offline, so the last handover cannot be checked. You can continue.~prevFailed=The last handover could not be loaded. You can continue.~prevRetry=Try again~prevNeedVehicle=Choose a vehicle first.~prevBy=Handed over by %name%~prevAt=On %date%~prevUnfit=The last driver marked this vehicle unfit to drive.~prevDefects=Defects reported~prevDamage=Damage on record~prevDamageCount=%n% damage marks~prevReadings=Last readings~prevNoIssues=No defects or damage were reported.~prevNotes=Notes~prevReviewed=I reviewed these issues~needReviewed=Tick that you reviewed what the last driver reported.~adblue=AdBlue (%)~invalidAdblue=AdBlue must be a number from 0 to 100.~meterLower=Cannot be lower than the last reading (%v%).~lastReading=Last reading: %v%~checkIntro=Mark each item. A defect needs a photo and a note.~checklistFor=Checklist for: %c%~class_general=Truck~class_mixer=Mixer~class_pump=Concrete pump~check_ok=OK~check_defect=Defect~check_na=N/A~checkProgress=%d% of %n% checked~needAllChecks=Mark every walk-around item.~defectNeedsPhoto=Add a photo for each defect.~defectNeedsNote=Describe each defect.~defectNote=What is wrong?~defectPhoto=Add photo~defectPhotoAdded=Photo added~defectPhotoRetake=Retake photo~ci_tyres_wheel_nuts=Tyres and wheel nuts~ci_lights_indicators=Lights and indicators~ci_mirrors=Mirrors~ci_glass_wipers=Glass and wipers~ci_brakes_air=Brakes and air leaks~ci_fluids_leaks=Fluid levels and leaks~ci_horn=Horn~ci_seat_belt=Seat belt~ci_exhaust_smoke=Exhaust smoke~ci_body_load=Body and load~ci_drum=Drum~ci_chute_pins=Chute and pins~ci_travel_latch=Drum travel latch~ci_water_tank_pump=Water tank and pump~ci_hydraulics_pto=Hydraulics and PTO~ci_boom=Boom~ci_outriggers=Outriggers~ci_hoses_clamps=Hoses and clamps~ci_remote=Remote control~equipIntro=Check what is on the vehicle.~eq_fire_extinguisher=Fire extinguisher~eq_first_aid_kit=First aid kit~eq_warning_triangle=Warning triangle~eq_jack=Jack~eq_spare_tyre=Spare tyre~eq_wheel_spanner=Wheel spanner~eq_keys=Keys~eq_fuel_card=Fuel card~eq_radio_tablet=Radio or tablet~present=Present~missing=Missing~count=Count~expiry=Expiry date~pickDate=Pick date~expired=Expired~docIntro=Which documents are in the vehicle?~doc_registration=Registration (istimara)~doc_insurance=Insurance~doc_operating_card=Operating card~doc_driver_card=Driver card~carried=In vehicle~notCarried=Not in vehicle~damageIntro=Mark the damage you see. Say if it was already on record.~carriedOver=Already on record~newDamage=New~markCarried=Already on record before this handover~fitTitle=Is the vehicle fit to drive?~fit=Fit to drive~unfit=Unfit to drive~needFit=Choose fit or unfit to drive.~unfitWarn=Supervisors are alerted that this vehicle is unfit to drive.~sigIntro=After you submit, the giver and the receiver sign the saved handover. Signing needs a connection.~sigGiver=Giver signs first~sigReceiver=Receiver signs second~sigWitness=If one driver is not here, a supervisor signs for them as a witness on the saved handover.~reviewDefects=Defects~reviewEquipmentMissing=Missing equipment~reviewDocsMissing=Documents not in vehicle~reviewFit=Fit to drive~reviewReviewed=Previous issues reviewed~yes=Yes~no=No~none=None~recvTitle=Your decision~recvIntro=Check the vehicle, then accept or refuse the handover.~accept=Accept~acceptNotes=Accept with notes~refuse=Refuse~recvNote=Your notes~recvReason=Why are you refusing?~needReason=Give a reason for refusing.~needNote=Add your notes.~recvReviewed=I reviewed what the last driver reported~recvSend=Send decision~recvDone=Your decision is saved.~recvFailed=Your decision could not be saved. Try again.~recvUnavailable=Accepting a handover is not available on this server yet.~recvOffline=You are offline. Connect to send your decision.~recvForbidden=Only the receiving driver, the account that signed for them, or a supervisor can decide.~recvAlready=This handover was already decided.~decisionLabel=Receiver~decision_pending=Waiting for receiver~decision_accepted=Accepted~decision_accepted_with_notes=Accepted with notes~decision_refused=Refused~receiverNoteLabel=Receiver note~photosWaiting=%n% photos waiting to upload~photosWaitingOne=1 photo waiting to upload~recordsWaiting=%n% handovers waiting to send~recordsWaitingOne=1 handover waiting to send~savedPhotosLater=The handover is saved. %n% photos will upload when the connection allows.~detailChecklist=Walk-around~detailEquipment=Equipment~detailDocuments=Documents~notChecked=Not checked~offlineBanner=You are offline. The handover is kept on this phone and sent when you reconnect.~odometerJump=The odometer is %v% km above the last reading. Check it before you continue.~unfitNeedsNote=Explain in the notes why the vehicle is not fit to drive.~equipUnanswered=Mark every equipment item as present or missing.~keysCount=Enter how many keys were handed over.~docsUnanswered=Mark every document as in the vehicle or not.~toSiteSame=The site the vehicle moves to must be different from its current site.~photosRefused=%a%: the server refused %n% photos. They are kept on this phone. Ask a supervisor to check this handover.~photosRefusedOne=%a%: the server refused 1 photo. It is kept on this phone. Ask a supervisor to check this handover.~recvNotSignedYet=The driver handing over has not signed yet. You can decide after they sign.~savedNotOpened=The handover is saved. It will appear in your handovers in a moment. Open it there to collect both signatures.~meterBelowRegister=Cannot be lower than the fleet register reading (%v%).~savedTitle=Handover saved';

  @override
  String get stockBrandCopyCatalog =>
      'brandLabel=Brand~brandHint=Search or type the brand on the shelf~brandNew=New brand~brandsFailed=Known brands could not be loaded. You can still type one.~brandNotSet=No brand~brandChange=Change brand~brandDialogTitle=Brand on the shelf~brandNote=A different brand is sent with the count for approval. Nothing changes until it is approved.~brandSent=The brand change was sent for approval.~brandKeptWithCount=The brand is kept with the count for the reviewer.~brandNotSent=The brand change could not be sent. Set it on the item card when you are online.~brandReason=Brand seen on the shelf during a stock count.~genuineUnknown=Unknown~notSure=Not sure~useBrand=Use this brand';

  @override
  String get storeBrandAddNew => 'Add new brand';

  @override
  String get storeBrandAddTitle => 'Add a new brand';

  @override
  String get storeBrandAddHint => 'Brand name as written on the part';

  @override
  String get storeBrandAddTooShort => 'Type at least 2 characters.';

  @override
  String get storeBrandAddTooLong => 'Keep it to 60 characters or fewer.';

  @override
  String storeBrandAddDuplicate(String name) {
    return '$name is already in the list. Pick it instead.';
  }

  @override
  String get storeBrandAddConfirm => 'Add brand';

  @override
  String get piItemDetails => 'Item details';

  @override
  String get piItemDetailsHint =>
      'Brand, condition, up to 3 photos and notes for the reviewer.';

  @override
  String get piBrandLabel => 'Brand';

  @override
  String get piBrandHint => 'Search or type the brand on the part';

  @override
  String get piBrandNew => 'New brand';

  @override
  String get piBrandsFailed =>
      'Known brands could not be loaded. You can still type one.';

  @override
  String get piQtyTypeHint => 'Type the quantity or use - and +';

  @override
  String workshopStatusDaysDown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days down',
      one: '1 day down',
    );
    return '$_temp0';
  }

  @override
  String pmDaysOverdue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days overdue',
      one: '1 day overdue',
    );
    return '$_temp0';
  }

  @override
  String pmDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String handoverSavedPhotosLater(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'The handover is saved. $count photos will upload when the connection allows.',
      one:
          'The handover is saved. 1 photo will upload when the connection allows.',
    );
    return '$_temp0';
  }

  @override
  String get numberPadDone => 'Done';

  @override
  String get numberPadKeyboard => 'Keyboard';

  @override
  String get numberPadOpen => 'Number pad';

  @override
  String get numberPadDecimalPoint => 'Decimal point';

  @override
  String get numberPadBackspace => 'Delete last digit';

  @override
  String get numberPadClearHint => 'Clear all';

  @override
  String get numberPadEmptyValue => 'Nothing entered';

  @override
  String get numberPadUnitHours => 'h';

  @override
  String get numberPadHyphen => 'Hyphen';

  @override
  String get numberPadMinus => 'Minus sign';
}
