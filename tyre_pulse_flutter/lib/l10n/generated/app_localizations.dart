import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('ur')
  ];

  /// Application name. Shown in the task switcher.
  ///
  /// In en, this message translates to:
  /// **'Tyre Pulse'**
  String get appTitle;

  /// Leaves the current screen and returns to where the user came from.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get actionBack;

  /// Repeats the operation that just failed.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get actionRetry;

  /// No description provided for @actionClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// No description provided for @inspectionTyreEditorSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get inspectionTyreEditorSave;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get actionSignIn;

  /// No description provided for @actionSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get actionSignOut;

  /// Opens the app store listing so the user can install a newer build.
  ///
  /// In en, this message translates to:
  /// **'Open the store'**
  String get actionOpenStore;

  /// Clears the text typed into a search field.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get actionClear;

  /// Shown where a number would be, when the number was never measured. Spec section 32: never show 0 for something that was not measured.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get valueUnavailable;

  /// The placeholder that stands in for an unmeasured value. A hyphen, not a zero.
  ///
  /// In en, this message translates to:
  /// **'-'**
  String get valueNotMeasured;

  /// The only state that is allowed to show a spinner.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get stateLoading;

  /// No description provided for @stateEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get stateEmptyTitle;

  /// No description provided for @stateEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'When there is something to show, it will appear here.'**
  String get stateEmptyMessage;

  /// No description provided for @stateErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get stateErrorTitle;

  /// No description provided for @stateErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'The last action did not finish. Nothing was changed.'**
  String get stateErrorMessage;

  /// No description provided for @stateOfflineCachedTitle.
  ///
  /// In en, this message translates to:
  /// **'Showing saved data'**
  String get stateOfflineCachedTitle;

  /// No description provided for @stateOfflineCachedMessage.
  ///
  /// In en, this message translates to:
  /// **'You are offline. This is the copy saved on this device, so it may be out of date.'**
  String get stateOfflineCachedMessage;

  /// When the cached copy was taken.
  ///
  /// In en, this message translates to:
  /// **'Saved {timestamp}'**
  String stateOfflineCachedAt(String timestamp);

  /// No description provided for @stateBackendUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'The server is not responding'**
  String get stateBackendUnavailableTitle;

  /// No description provided for @stateBackendUnavailableMessage.
  ///
  /// In en, this message translates to:
  /// **'Your work is safe on this device. It will be sent when the connection comes back.'**
  String get stateBackendUnavailableMessage;

  /// No description provided for @stateNotConfiguredTitle.
  ///
  /// In en, this message translates to:
  /// **'Not set up'**
  String get stateNotConfiguredTitle;

  /// No description provided for @stateNotConfiguredMessage.
  ///
  /// In en, this message translates to:
  /// **'This part of the app has not been set up for your organisation. Your administrator can turn it on.'**
  String get stateNotConfiguredMessage;

  /// No description provided for @stateScreenNotAvailableTitle.
  ///
  /// In en, this message translates to:
  /// **'This screen is not built yet'**
  String get stateScreenNotAvailableTitle;

  /// No description provided for @stateScreenNotAvailableMessage.
  ///
  /// In en, this message translates to:
  /// **'The navigation to it works, but the screen itself has not been written. This is a build in progress, not a fault with your account.'**
  String get stateScreenNotAvailableMessage;

  /// A refusal, never a spinner. The production test deniedIsNotASpinner exists because this was got wrong once.
  ///
  /// In en, this message translates to:
  /// **'No access to this screen'**
  String get deniedTitle;

  /// No description provided for @deniedNotGranted.
  ///
  /// In en, this message translates to:
  /// **'You do not have access to this module. Contact your administrator.'**
  String get deniedNotGranted;

  /// No description provided for @deniedAdminOnly.
  ///
  /// In en, this message translates to:
  /// **'This screen is for administrators only.'**
  String get deniedAdminOnly;

  /// No description provided for @deniedSuperAdminOnly.
  ///
  /// In en, this message translates to:
  /// **'This screen is for the platform owner only.'**
  String get deniedSuperAdminOnly;

  /// Ported from the production rule: sensitive modules fail closed when the permission lookup fails, everything else fails open.
  ///
  /// In en, this message translates to:
  /// **'Your permissions could not be read, so this screen is closed until they can be. Everything else still works.'**
  String get deniedPermissionsUnavailable;

  /// No description provided for @offlineTitle.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offlineTitle;

  /// No description provided for @offlineMessage.
  ///
  /// In en, this message translates to:
  /// **'You can keep working. Everything is saved on this device.'**
  String get offlineMessage;

  /// No description provided for @syncPendingChanges.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No changes waiting} =1{1 change waiting to sync} other{{count} changes waiting to sync}}'**
  String syncPendingChanges(int count);

  /// No description provided for @syncInProgress.
  ///
  /// In en, this message translates to:
  /// **'Syncing {completed} of {total}'**
  String syncInProgress(int completed, int total);

  /// No description provided for @syncAllSynced.
  ///
  /// In en, this message translates to:
  /// **'All changes synced'**
  String get syncAllSynced;

  /// No description provided for @syncNeedsAttention.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing needs attention} =1{1 item needs attention} other{{count} items need attention}}'**
  String syncNeedsAttention(int count);

  /// We could not read connectivity. Different from being offline, and said differently.
  ///
  /// In en, this message translates to:
  /// **'Connection status unknown'**
  String get syncStatusUnknown;

  /// No description provided for @sessionRestoringTitle.
  ///
  /// In en, this message translates to:
  /// **'Opening Tyre Pulse'**
  String get sessionRestoringTitle;

  /// The stored session could not be read in time. Recoverable, and must never be left as a spinner - low end handsets stall on the keystore read.
  ///
  /// In en, this message translates to:
  /// **'This is taking longer than usual'**
  String get sessionTimedOutTitle;

  /// No description provided for @sessionTimedOutMessage.
  ///
  /// In en, this message translates to:
  /// **'We could not open your saved sign in. You can try again, or sign in from the start.'**
  String get sessionTimedOutMessage;

  /// No description provided for @updateRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Update required'**
  String get updateRequiredTitle;

  /// No description provided for @updateRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'This version of Tyre Pulse is too old to keep using. Install the update to carry on.'**
  String get updateRequiredMessage;

  /// Update-required screen on an iPhone when no store button can be shown: tells the user to update from the App Store.
  ///
  /// In en, this message translates to:
  /// **'This version of Tyre Pulse is too old to keep using. Update Tyre Pulse from the App Store to carry on.'**
  String get updateRequiredMessageAppStore;

  /// No description provided for @profileUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'We could not load your profile'**
  String get profileUnavailableTitle;

  /// No description provided for @profileUnavailableMessage.
  ///
  /// In en, this message translates to:
  /// **'Your account details did not load, so the app cannot tell what you are allowed to do. Try again, or sign out and back in.'**
  String get profileUnavailableMessage;

  /// No description provided for @accessBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your account is not active'**
  String get accessBlockedTitle;

  /// No description provided for @accessBlockedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your account is waiting for approval or has been locked. Your administrator can put this right.'**
  String get accessBlockedMessage;

  /// Re-reads the account from the server on the not-active screen, so an account approved meanwhile goes straight in.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get accessBlockedCheckAgain;

  /// No description provided for @accessBlockedStillWaiting.
  ///
  /// In en, this message translates to:
  /// **'Your account is still not active. Ask your administrator to approve it.'**
  String get accessBlockedStillWaiting;

  /// No description provided for @routeNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'That screen does not exist'**
  String get routeNotFoundTitle;

  /// No description provided for @routeNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'The link you followed does not point anywhere in this app.'**
  String get routeNotFoundMessage;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabInspect.
  ///
  /// In en, this message translates to:
  /// **'Inspect'**
  String get tabInspect;

  /// No description provided for @tabAccidents.
  ///
  /// In en, this message translates to:
  /// **'Accidents'**
  String get tabAccidents;

  /// No description provided for @tabMeter.
  ///
  /// In en, this message translates to:
  /// **'Meter'**
  String get tabMeter;

  /// No description provided for @tabWashing.
  ///
  /// In en, this message translates to:
  /// **'Washing'**
  String get tabWashing;

  /// No description provided for @tabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// No description provided for @tabHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get tabHistory;

  /// No description provided for @tabChecklists.
  ///
  /// In en, this message translates to:
  /// **'Checklists'**
  String get tabChecklists;

  /// No description provided for @tabApprovals.
  ///
  /// In en, this message translates to:
  /// **'Approvals'**
  String get tabApprovals;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchHint;

  /// No description provided for @dropdownHint.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get dropdownHint;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get fieldRequired;

  /// No description provided for @statusOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get statusOk;

  /// No description provided for @statusWarning.
  ///
  /// In en, this message translates to:
  /// **'Attention'**
  String get statusWarning;

  /// No description provided for @statusCritical.
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get statusCritical;

  /// No description provided for @statusInfo.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get statusInfo;

  /// No description provided for @statusNeutral.
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get statusNeutral;

  /// Deliberately not the word Unknown on its own. It says that nobody took the reading, which is different from a reading that came back neutral.
  ///
  /// In en, this message translates to:
  /// **'Not measured'**
  String get statusUnknown;

  /// No description provided for @vehiclesTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicles'**
  String get vehiclesTitle;

  /// The fleet register's row count caption.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No vehicles in fleet} =1{1 vehicle in fleet} other{{count} vehicles in fleet}}'**
  String vehiclesCount(int count);

  /// No description provided for @vehiclesSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search asset, serial, make, type or site'**
  String get vehiclesSearchHint;

  /// The default class-filter chip: equipment classes that carry tyres.
  ///
  /// In en, this message translates to:
  /// **'Tyre assets'**
  String get vehiclesTyreAssetsFilter;

  /// Widens the class filter to every equipment class.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get vehiclesAllFilter;

  /// No description provided for @vehiclesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No vehicles found'**
  String get vehiclesEmptyTitle;

  /// No description provided for @vehiclesEmptySearchMessage.
  ///
  /// In en, this message translates to:
  /// **'Try a different search term.'**
  String get vehiclesEmptySearchMessage;

  /// No description provided for @vehiclesDetailSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle 360°'**
  String get vehiclesDetailSubtitle;

  /// Heading above the generated front, rear, top, left and right asset board.
  ///
  /// In en, this message translates to:
  /// **'Vehicle views'**
  String get vehiclesMultiViewTitle;

  /// Explains the five viewpoints represented in the asset board.
  ///
  /// In en, this message translates to:
  /// **'Front · Rear · Top · Left · Right'**
  String get vehiclesMultiViewHint;

  /// Invites the user to open the five-view vehicle board at full size.
  ///
  /// In en, this message translates to:
  /// **'Tap to zoom'**
  String get vehiclesMultiViewZoom;

  /// Shown for a row carrying neither an asset number nor a fleet number.
  ///
  /// In en, this message translates to:
  /// **'Unknown vehicle'**
  String get vehiclesUnknownAsset;

  /// No description provided for @vehiclesFieldFleetNo.
  ///
  /// In en, this message translates to:
  /// **'Fleet number'**
  String get vehiclesFieldFleetNo;

  /// No description provided for @vehiclesFieldType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get vehiclesFieldType;

  /// No description provided for @vehiclesFieldMakeModel.
  ///
  /// In en, this message translates to:
  /// **'Make and model'**
  String get vehiclesFieldMakeModel;

  /// No description provided for @vehiclesFieldYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get vehiclesFieldYear;

  /// No description provided for @vehiclesFieldCurrentKm.
  ///
  /// In en, this message translates to:
  /// **'Current odometer'**
  String get vehiclesFieldCurrentKm;

  /// No description provided for @vehiclesFieldOperator.
  ///
  /// In en, this message translates to:
  /// **'Operator'**
  String get vehiclesFieldOperator;

  /// No description provided for @vehiclesFieldDepartment.
  ///
  /// In en, this message translates to:
  /// **'Department'**
  String get vehiclesFieldDepartment;

  /// No description provided for @vehiclesFieldSite.
  ///
  /// In en, this message translates to:
  /// **'Site'**
  String get vehiclesFieldSite;

  /// No description provided for @vehiclesFieldRegion.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get vehiclesFieldRegion;

  /// No description provided for @vehiclesFieldCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get vehiclesFieldCountry;

  /// No description provided for @vehiclesFieldTyreSize.
  ///
  /// In en, this message translates to:
  /// **'Tyre size'**
  String get vehiclesFieldTyreSize;

  /// No description provided for @vehiclesFieldRegistration.
  ///
  /// In en, this message translates to:
  /// **'Registration'**
  String get vehiclesFieldRegistration;

  /// No description provided for @vehiclesFieldSerialNo.
  ///
  /// In en, this message translates to:
  /// **'Equipment serial'**
  String get vehiclesFieldSerialNo;

  /// No description provided for @vehiclesFieldEngineNo.
  ///
  /// In en, this message translates to:
  /// **'Engine number'**
  String get vehiclesFieldEngineNo;

  /// No description provided for @vehiclesFieldCapacity.
  ///
  /// In en, this message translates to:
  /// **'Capacity'**
  String get vehiclesFieldCapacity;

  /// No description provided for @vehiclesFieldOperationalStatus.
  ///
  /// In en, this message translates to:
  /// **'Operational status'**
  String get vehiclesFieldOperationalStatus;

  /// No description provided for @vehiclesStartInspection.
  ///
  /// In en, this message translates to:
  /// **'Start inspection'**
  String get vehiclesStartInspection;

  /// No description provided for @vehiclesNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle not found'**
  String get vehiclesNotFoundTitle;

  /// No description provided for @vehiclesNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'This vehicle could not be found in the fleet register. It may have been removed or reassigned to another country.'**
  String get vehiclesNotFoundMessage;

  /// Shown when the paged read hit its row cap, so the list may not be the whole fleet. Must never be silently dropped.
  ///
  /// In en, this message translates to:
  /// **'Showing part of the fleet. Narrow your search to find a specific vehicle.'**
  String get vehiclesTruncatedNotice;

  /// No description provided for @serialSearchTitle.
  ///
  /// In en, this message translates to:
  /// **'Serial Number Search'**
  String get serialSearchTitle;

  /// No description provided for @serialSearchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Find a tyre by its serial number'**
  String get serialSearchSubtitle;

  /// No description provided for @serialSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Tyre serial number'**
  String get serialSearchLabel;

  /// No description provided for @serialSearchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Type or paste a serial number'**
  String get serialSearchPlaceholder;

  /// No description provided for @serialSearchHelp.
  ///
  /// In en, this message translates to:
  /// **'Scanned labels, links and QR text are unwrapped automatically.'**
  String get serialSearchHelp;

  /// No description provided for @serialSearchSearching.
  ///
  /// In en, this message translates to:
  /// **'Searching for tyre...'**
  String get serialSearchSearching;

  /// No description provided for @serialSearchFound.
  ///
  /// In en, this message translates to:
  /// **'Tyre found'**
  String get serialSearchFound;

  /// No description provided for @serialSearchBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get serialSearchBrand;

  /// No description provided for @serialSearchSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get serialSearchSize;

  /// No description provided for @serialSearchPosition.
  ///
  /// In en, this message translates to:
  /// **'Position'**
  String get serialSearchPosition;

  /// No description provided for @serialSearchAsset.
  ///
  /// In en, this message translates to:
  /// **'Asset'**
  String get serialSearchAsset;

  /// No description provided for @serialSearchSite.
  ///
  /// In en, this message translates to:
  /// **'Site'**
  String get serialSearchSite;

  /// No description provided for @serialSearchLastReading.
  ///
  /// In en, this message translates to:
  /// **'Last reading'**
  String get serialSearchLastReading;

  /// No description provided for @serialSearchInspectThis.
  ///
  /// In en, this message translates to:
  /// **'Inspect this tyre'**
  String get serialSearchInspectThis;

  /// No description provided for @serialSearchNoAssetNote.
  ///
  /// In en, this message translates to:
  /// **'This tyre is not fitted to an asset, so an inspection cannot be started from here.'**
  String get serialSearchNoAssetNote;

  /// No description provided for @serialSearchEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No tyre found for that serial'**
  String get serialSearchEmptyTitle;

  /// No description provided for @serialSearchEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Check the serial number and try again. It may belong to another site, or it may not be recorded yet.'**
  String get serialSearchEmptyMessage;

  /// No description provided for @serialSearchIdleTitle.
  ///
  /// In en, this message translates to:
  /// **'Search a tyre serial number'**
  String get serialSearchIdleTitle;

  /// No description provided for @serialSearchIdleMessage.
  ///
  /// In en, this message translates to:
  /// **'Enter a serial number above to see the tyre\'s brand, size, fitted position and last reading.'**
  String get serialSearchIdleMessage;

  /// No description provided for @serialSearchScrappedBadge.
  ///
  /// In en, this message translates to:
  /// **'Scrapped'**
  String get serialSearchScrappedBadge;

  /// No description provided for @serialSearchScrapReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get serialSearchScrapReasonLabel;

  /// No description provided for @serialSearchScrapReasonPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Why is this tyre being scrapped?'**
  String get serialSearchScrapReasonPlaceholder;

  /// Opens the scrap confirmation sheet. Does not itself scrap anything - see serialSearchConfirmScrap.
  ///
  /// In en, this message translates to:
  /// **'Mark as scrap'**
  String get serialSearchMarkScrap;

  /// No description provided for @serialSearchUndoScrap.
  ///
  /// In en, this message translates to:
  /// **'Undo scrap'**
  String get serialSearchUndoScrap;

  /// No description provided for @serialSearchScrapModalTitle.
  ///
  /// In en, this message translates to:
  /// **'Scrap this tyre'**
  String get serialSearchScrapModalTitle;

  /// The explicit confirmation step inside the scrap sheet. This is the button that actually performs the scrap.
  ///
  /// In en, this message translates to:
  /// **'Confirm scrap'**
  String get serialSearchConfirmScrap;

  /// No description provided for @serialSearchUndoConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Undo this scrap?'**
  String get serialSearchUndoConfirmTitle;

  /// No description provided for @serialSearchUndoConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This tyre will be marked active again.'**
  String get serialSearchUndoConfirmMessage;

  /// The scanner screen's app bar title.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get scannerTitle;

  /// Shown in place of a live camera preview when this build has no scanning package.
  ///
  /// In en, this message translates to:
  /// **'Camera scanning is not available in this build'**
  String get scannerCameraUnavailableTitle;

  /// Explains that manual entry is the real, working path today.
  ///
  /// In en, this message translates to:
  /// **'Type or paste the code from the label instead. Everything below works the same as a scan.'**
  String get scannerCameraUnavailableMessage;

  /// The reason shown by TpPermissionDeniedState once a real camera package can report a declined permission.
  ///
  /// In en, this message translates to:
  /// **'Camera access was declined. Type or paste the code from the label instead.'**
  String get scannerCameraPermissionDeniedReason;

  /// Heading above the manual code entry field.
  ///
  /// In en, this message translates to:
  /// **'Enter a code'**
  String get scannerManualEntryLabel;

  /// No description provided for @scannerCodeFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Asset or tyre code'**
  String get scannerCodeFieldLabel;

  /// No description provided for @scannerCodeFieldHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. TM514 or a tyre serial'**
  String get scannerCodeFieldHint;

  /// Submits the manually entered code for resolution.
  ///
  /// In en, this message translates to:
  /// **'Look up'**
  String get scannerLookUpAction;

  /// No description provided for @scannerNoMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'No match for that code'**
  String get scannerNoMatchTitle;

  /// No description provided for @scannerNoMatchMessage.
  ///
  /// In en, this message translates to:
  /// **'Check the code and try again, or open Serial Search to look further.'**
  String get scannerNoMatchMessage;

  /// The manual-entry fallback destination for a miss, a failure, or an unresolved code.
  ///
  /// In en, this message translates to:
  /// **'Open Serial Search'**
  String get scannerOpenSerialSearchAction;

  /// Returns the scanner to its idle state after a match was shown.
  ///
  /// In en, this message translates to:
  /// **'Look up another'**
  String get scannerScanAnotherAction;

  /// No description provided for @scannerViewAssetAction.
  ///
  /// In en, this message translates to:
  /// **'View asset'**
  String get scannerViewAssetAction;

  /// No description provided for @scannerStartInspectionAction.
  ///
  /// In en, this message translates to:
  /// **'Start inspection'**
  String get scannerStartInspectionAction;

  /// No description provided for @scannerViewTyreAction.
  ///
  /// In en, this message translates to:
  /// **'View tyre'**
  String get scannerViewTyreAction;

  /// Title of the admin-only tyre records register.
  ///
  /// In en, this message translates to:
  /// **'Tyre Records'**
  String get recordsTitle;

  /// How many rows are currently loaded in the register. Deliberately a loaded count, not a total: the app never requests an exact row count from the server, so it must not imply one.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No tyre records} =1{1 tyre record shown} other{{count} tyre records shown}}'**
  String recordsShownCount(int count);

  /// No description provided for @recordsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search asset, serial or brand'**
  String get recordsSearchHint;

  /// No description provided for @recordsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No records found'**
  String get recordsEmptyTitle;

  /// No description provided for @recordsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Try a different search or clear your filters.'**
  String get recordsEmptyMessage;

  /// Shown in the list footer when a page AFTER the first fails. Distinct from the full-screen error state, which only covers the first page.
  ///
  /// In en, this message translates to:
  /// **'Could not load more records.'**
  String get recordsLoadMoreError;

  /// Shown in the list footer once no further page remains.
  ///
  /// In en, this message translates to:
  /// **'You have reached the end of the list.'**
  String get recordsEndOfList;

  /// No description provided for @recordsFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter records'**
  String get recordsFilterTitle;

  /// No description provided for @recordsRiskLevel.
  ///
  /// In en, this message translates to:
  /// **'Risk level'**
  String get recordsRiskLevel;

  /// No description provided for @recordsSite.
  ///
  /// In en, this message translates to:
  /// **'Site'**
  String get recordsSite;

  /// No description provided for @recordsApplyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply filters'**
  String get recordsApplyFilters;

  /// No description provided for @recordsClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get recordsClearFilters;

  /// Accessibility value announced for the filter button.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No active filters} =1{1 active filter} other{{count} active filters}}'**
  String recordsActiveFilters(int count);

  /// No description provided for @recordsSerialNo.
  ///
  /// In en, this message translates to:
  /// **'Serial number'**
  String get recordsSerialNo;

  /// No description provided for @recordsIssueDate.
  ///
  /// In en, this message translates to:
  /// **'Issue date'**
  String get recordsIssueDate;

  /// No description provided for @recordsCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get recordsCategory;

  /// No description provided for @recordsCostPerTyre.
  ///
  /// In en, this message translates to:
  /// **'Cost per tyre'**
  String get recordsCostPerTyre;

  /// No description provided for @recordsKmFitment.
  ///
  /// In en, this message translates to:
  /// **'Km at fitment'**
  String get recordsKmFitment;

  /// No description provided for @recordsKmRemoval.
  ///
  /// In en, this message translates to:
  /// **'Km at removal'**
  String get recordsKmRemoval;

  /// No description provided for @recordsTyreLife.
  ///
  /// In en, this message translates to:
  /// **'Tyre life (km)'**
  String get recordsTyreLife;

  /// No description provided for @recordsCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get recordsCountry;

  /// No description provided for @recordsDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get recordsDescription;

  /// No description provided for @recordsRemarks.
  ///
  /// In en, this message translates to:
  /// **'Remarks'**
  String get recordsRemarks;

  /// Detail sheet title when the record has no asset number.
  ///
  /// In en, this message translates to:
  /// **'Tyre record'**
  String get recordsDetailFallbackTitle;

  /// Compass label above the vehicle tyre diagram.
  ///
  /// In en, this message translates to:
  /// **'FRONT'**
  String get tyreDiagramFrontLabel;

  /// No description provided for @tyreDiagramTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a tyre to record its condition'**
  String get tyreDiagramTapHint;

  /// Tyre count appended after the vehicle type in the diagram caption.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No tyres} =1{1 tyre} other{{count} tyres}}'**
  String tyreDiagramTyreCount(int count);

  /// Lead-in above the row of chips naming which wheels are outstanding.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 tyre still needs details} other{{count} tyres still need details}}'**
  String tyreDiagramPendingLeadIn(int count);

  /// No description provided for @tyreDiagramTyrelessMessage.
  ///
  /// In en, this message translates to:
  /// **'Stationary equipment, no tyres to inspect.'**
  String get tyreDiagramTyrelessMessage;

  /// No description provided for @tyreDiagramEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No tyre positions to display.'**
  String get tyreDiagramEmptyMessage;

  /// Appended to a wheel's accessibility label when a pressure reading is recorded.
  ///
  /// In en, this message translates to:
  /// **'pressure {value} psi'**
  String tyreDiagramPressureDetail(String value);

  /// No description provided for @tyreConditionGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get tyreConditionGood;

  /// No description provided for @tyreConditionWorn.
  ///
  /// In en, this message translates to:
  /// **'Worn'**
  String get tyreConditionWorn;

  /// No description provided for @tyreConditionDamaged.
  ///
  /// In en, this message translates to:
  /// **'Damaged'**
  String get tyreConditionDamaged;

  /// No description provided for @tyreConditionPuncture.
  ///
  /// In en, this message translates to:
  /// **'Puncture'**
  String get tyreConditionPuncture;

  /// No description provided for @tyreConditionFlat.
  ///
  /// In en, this message translates to:
  /// **'Flat'**
  String get tyreConditionFlat;

  /// No description provided for @tyreConditionMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get tyreConditionMissing;

  /// Picker/legend label for a wheel nobody has checked yet (grey question mark).
  ///
  /// In en, this message translates to:
  /// **'Not checked'**
  String get tyreConditionNotChecked;

  /// App bar title on the header step of the inspection capture wizard.
  ///
  /// In en, this message translates to:
  /// **'New inspection'**
  String get inspectionNavTitle;

  /// Step-track label for the header step (vehicle and site).
  ///
  /// In en, this message translates to:
  /// **'1'**
  String get inspectionStep1Label;

  /// Step-track label for the tyres step.
  ///
  /// In en, this message translates to:
  /// **'2'**
  String get inspectionStep2Label;

  /// Step-track label for the review and submit step.
  ///
  /// In en, this message translates to:
  /// **'3'**
  String get inspectionStep3Label;

  /// Heading above the list of draft inspections that have not yet been submitted.
  ///
  /// In en, this message translates to:
  /// **'Continue unfinished work'**
  String get inspectionResumeTitle;

  /// Truthful count of tyre positions the inspector deliberately checked. This is workflow progress, not an inspection result.
  ///
  /// In en, this message translates to:
  /// **'{filled} of {total} checked'**
  String inspectionResumeProgress(int filled, int total);

  /// Workflow state before the inspector has checked any tyre. Never represents a tyre condition result.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get inspectionWorkflowNotStarted;

  /// Workflow state after at least one but not all required tyre positions have been checked.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get inspectionWorkflowInProgress;

  /// Workflow state once the tyre-position completeness gate permits review.
  ///
  /// In en, this message translates to:
  /// **'Ready for review'**
  String get inspectionWorkflowReadyForReview;

  /// One-line workflow state and checked-position count on a resumable inspection row.
  ///
  /// In en, this message translates to:
  /// **'{status} • {progress}'**
  String inspectionWorkflowResumeSummary(String status, String progress);

  /// Instruction shown before the first tyre position is checked.
  ///
  /// In en, this message translates to:
  /// **'Tap a tyre to add inspection details.'**
  String get inspectionWorkflowTapTyre;

  /// Instruction shown while a tyre inspection is in progress but has not passed its completeness gate.
  ///
  /// In en, this message translates to:
  /// **'Continue checking tyre positions until each has enough detail.'**
  String get inspectionWorkflowContinueChecking;

  /// Confirmation shown when every required tyre position has enough detail to proceed to review.
  ///
  /// In en, this message translates to:
  /// **'All tyre positions are checked. Review and sign is ready.'**
  String get inspectionWorkflowAllChecked;

  /// Lets the inspector pick a different vehicle after one has already been selected.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get inspectionChangeVehicleButton;

  /// No description provided for @inspectionSiteLabel.
  ///
  /// In en, this message translates to:
  /// **'Site'**
  String get inspectionSiteLabel;

  /// Hint shown when no site list could be loaded, so the site is typed by hand instead.
  ///
  /// In en, this message translates to:
  /// **'Type the site name'**
  String get inspectionTypeSiteName;

  /// No description provided for @inspectionOdometerLabel.
  ///
  /// In en, this message translates to:
  /// **'Odometer (km)'**
  String get inspectionOdometerLabel;

  /// No description provided for @inspectionOdometerHint.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get inspectionOdometerHint;

  /// No description provided for @inspectionHourMeterLabel.
  ///
  /// In en, this message translates to:
  /// **'Hour meter'**
  String get inspectionHourMeterLabel;

  /// No description provided for @inspectionHourMeterHint.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get inspectionHourMeterHint;

  /// No description provided for @inspectionNextButton.
  ///
  /// In en, this message translates to:
  /// **'Next: tyre positions'**
  String get inspectionNextButton;

  /// No description provided for @inspectionVehicleSearchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search by asset number or type'**
  String get inspectionVehicleSearchPlaceholder;

  /// No description provided for @inspectionSearchToBeginHint.
  ///
  /// In en, this message translates to:
  /// **'Start typing to search the fleet.'**
  String get inspectionSearchToBeginHint;

  /// No description provided for @inspectionVehicleNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No vehicle matches that search.'**
  String get inspectionVehicleNoMatch;

  /// No description provided for @inspectionEnterAssetManually.
  ///
  /// In en, this message translates to:
  /// **'Enter an asset number manually'**
  String get inspectionEnterAssetManually;

  /// No description provided for @inspectionManualAssetLabel.
  ///
  /// In en, this message translates to:
  /// **'Asset number'**
  String get inspectionManualAssetLabel;

  /// No description provided for @inspectionManualUseButton.
  ///
  /// In en, this message translates to:
  /// **'Use this asset'**
  String get inspectionManualUseButton;

  /// No description provided for @inspectionTyrePositionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tyre positions'**
  String get inspectionTyrePositionsTitle;

  /// No description provided for @inspectionDraftLabel.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get inspectionDraftLabel;

  /// No description provided for @inspectionTyreConfiguration.
  ///
  /// In en, this message translates to:
  /// **'{count}-Tyre Configuration'**
  String inspectionTyreConfiguration(int count);

  /// No description provided for @inspectionStepOfTotal.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String inspectionStepOfTotal(int step, int total);

  /// No description provided for @inspectionRearLabel.
  ///
  /// In en, this message translates to:
  /// **'REAR'**
  String get inspectionRearLabel;

  /// No description provided for @inspectionSelectedTyre.
  ///
  /// In en, this message translates to:
  /// **'Selected Tyre'**
  String get inspectionSelectedTyre;

  /// No description provided for @inspectionPressureShort.
  ///
  /// In en, this message translates to:
  /// **'Pressure'**
  String get inspectionPressureShort;

  /// No description provided for @inspectionTreadDepthShort.
  ///
  /// In en, this message translates to:
  /// **'Tread Depth'**
  String get inspectionTreadDepthShort;

  /// No description provided for @inspectionAddEvidencePhoto.
  ///
  /// In en, this message translates to:
  /// **'Add Evidence (Photo)'**
  String get inspectionAddEvidencePhoto;

  /// No description provided for @inspectionSaveAndNext.
  ///
  /// In en, this message translates to:
  /// **'Save & Next'**
  String get inspectionSaveAndNext;

  /// No description provided for @inspectionFrontLeft.
  ///
  /// In en, this message translates to:
  /// **'Front Left'**
  String get inspectionFrontLeft;

  /// No description provided for @inspectionFrontRight.
  ///
  /// In en, this message translates to:
  /// **'Front Right'**
  String get inspectionFrontRight;

  /// No description provided for @inspectionInnerLeft.
  ///
  /// In en, this message translates to:
  /// **'Inner Left'**
  String get inspectionInnerLeft;

  /// No description provided for @inspectionOuterLeft.
  ///
  /// In en, this message translates to:
  /// **'Outer Left'**
  String get inspectionOuterLeft;

  /// No description provided for @inspectionInnerRight.
  ///
  /// In en, this message translates to:
  /// **'Inner Right'**
  String get inspectionInnerRight;

  /// No description provided for @inspectionOuterRight.
  ///
  /// In en, this message translates to:
  /// **'Outer Right'**
  String get inspectionOuterRight;

  /// No description provided for @inspectionRearLeft.
  ///
  /// In en, this message translates to:
  /// **'Rear Left'**
  String get inspectionRearLeft;

  /// No description provided for @inspectionRearRight.
  ///
  /// In en, this message translates to:
  /// **'Rear Right'**
  String get inspectionRearRight;

  /// No description provided for @inspectionTyrePositionFallback.
  ///
  /// In en, this message translates to:
  /// **'Tyre position'**
  String get inspectionTyrePositionFallback;

  /// Shown on a wheel position row that has not been touched.
  ///
  /// In en, this message translates to:
  /// **'Not recorded yet'**
  String get inspectionNotRecordedYet;

  /// No description provided for @inspectionValidationRecordTyre.
  ///
  /// In en, this message translates to:
  /// **'Record at least one tyre before continuing.'**
  String get inspectionValidationRecordTyre;

  /// No description provided for @inspectionTyresIncompleteLead.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} tyres still need details before you can continue.'**
  String inspectionTyresIncompleteLead(int count, int total);

  /// No description provided for @inspectionReviewButton.
  ///
  /// In en, this message translates to:
  /// **'Review and sign'**
  String get inspectionReviewButton;

  /// No description provided for @inspectionGpsCaptured.
  ///
  /// In en, this message translates to:
  /// **'Location captured'**
  String get inspectionGpsCaptured;

  /// No description provided for @inspectionGpsCapturing.
  ///
  /// In en, this message translates to:
  /// **'Getting location...'**
  String get inspectionGpsCapturing;

  /// No description provided for @inspectionGpsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Location not available'**
  String get inspectionGpsUnavailable;

  /// Retries capturing the GPS fix. Never blocks the wizard when this is not pressed.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get inspectionGpsRetry;

  /// No description provided for @inspectionReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get inspectionReviewTitle;

  /// No description provided for @inspectionPositionsRecorded.
  ///
  /// In en, this message translates to:
  /// **'{touched} of {total} tyre positions recorded'**
  String inspectionPositionsRecorded(int touched, int total);

  /// No description provided for @inspectionObservationsLabel.
  ///
  /// In en, this message translates to:
  /// **'Observations'**
  String get inspectionObservationsLabel;

  /// No description provided for @inspectionObservationsPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Anything else worth noting about this inspection'**
  String get inspectionObservationsPlaceholder;

  /// No description provided for @inspectionInspectorSignatureLabel.
  ///
  /// In en, this message translates to:
  /// **'Inspector signature'**
  String get inspectionInspectorSignatureLabel;

  /// No description provided for @inspectionSubmitForApproval.
  ///
  /// In en, this message translates to:
  /// **'Submit for approval'**
  String get inspectionSubmitForApproval;

  /// No description provided for @inspectionSignatureRequiredMsg.
  ///
  /// In en, this message translates to:
  /// **'A signature is required before this inspection can be submitted.'**
  String get inspectionSignatureRequiredMsg;

  /// No description provided for @inspectionSubmittedForApprovalTitle.
  ///
  /// In en, this message translates to:
  /// **'Submitted for approval'**
  String get inspectionSubmittedForApprovalTitle;

  /// Shown when the inspection could not reach the server immediately (most likely offline) but is safely queued.
  ///
  /// In en, this message translates to:
  /// **'Saved on this device'**
  String get inspectionQueuedTitle;

  /// Shown when the device was online but the server gave a definitive refusal. Still queued for retry.
  ///
  /// In en, this message translates to:
  /// **'Saved, but the server did not accept it yet'**
  String get inspectionQueuedWithWarningTitle;

  /// No description provided for @inspectionBackHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get inspectionBackHome;

  /// No description provided for @inspectionNewInspection.
  ///
  /// In en, this message translates to:
  /// **'New inspection'**
  String get inspectionNewInspection;

  /// No description provided for @inspectionConditionLabel.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get inspectionConditionLabel;

  /// No description provided for @inspectionPressureLabel.
  ///
  /// In en, this message translates to:
  /// **'Pressure (psi)'**
  String get inspectionPressureLabel;

  /// No description provided for @inspectionPressureHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 110'**
  String get inspectionPressureHint;

  /// No description provided for @inspectionTreadLabel.
  ///
  /// In en, this message translates to:
  /// **'Tread depth (mm)'**
  String get inspectionTreadLabel;

  /// No description provided for @inspectionTreadHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 8.5'**
  String get inspectionTreadHint;

  /// No description provided for @inspectionSerialLabel.
  ///
  /// In en, this message translates to:
  /// **'Tyre serial number'**
  String get inspectionSerialLabel;

  /// No description provided for @inspectionPhotoLabel.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get inspectionPhotoLabel;

  /// No description provided for @inspectionPhotoNone.
  ///
  /// In en, this message translates to:
  /// **'No photo taken'**
  String get inspectionPhotoNone;

  /// No description provided for @inspectionPhotoCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get inspectionPhotoCamera;

  /// No description provided for @inspectionPhotoGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get inspectionPhotoGallery;

  /// No description provided for @inspectionNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get inspectionNotesLabel;

  /// No description provided for @inspectionSignatureSavedLabel.
  ///
  /// In en, this message translates to:
  /// **'Signature saved'**
  String get inspectionSignatureSavedLabel;

  /// Replaces a previously-saved signature preview with a live drawing surface. Drawing again is required before the new mark counts.
  ///
  /// In en, this message translates to:
  /// **'Draw a new signature'**
  String get inspectionSignatureRedraw;

  /// No description provided for @inspectionDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Inspection'**
  String get inspectionDetailTitle;

  /// No description provided for @inspectionDetailLoadErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'This inspection could not be loaded. Check your connection and try again.'**
  String get inspectionDetailLoadErrorMessage;

  /// No description provided for @inspectionNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Inspection not found'**
  String get inspectionNotFoundTitle;

  /// No description provided for @inspectionNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'This inspection could not be found on this device or on the server.'**
  String get inspectionNotFoundMessage;

  /// No description provided for @inspectionStatusUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get inspectionStatusUnknown;

  /// No description provided for @inspectionInspectorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Inspector not recorded'**
  String get inspectionInspectorUnknown;

  /// No description provided for @inspectionSignatureMissing.
  ///
  /// In en, this message translates to:
  /// **'No signature recorded'**
  String get inspectionSignatureMissing;

  /// No description provided for @inspectionGpsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get inspectionGpsSectionTitle;

  /// Latitude and longitude, already formatted by the caller.
  ///
  /// In en, this message translates to:
  /// **'{lat}, {lng}'**
  String inspectionGpsCoordinates(String lat, String lng);

  /// No description provided for @inspectionQueueFailedLabel.
  ///
  /// In en, this message translates to:
  /// **'Sync failed'**
  String get inspectionQueueFailedLabel;

  /// No description provided for @inspectionQueuePendingLabel.
  ///
  /// In en, this message translates to:
  /// **'Waiting to sync'**
  String get inspectionQueuePendingLabel;

  /// No description provided for @inspectionRetrySyncButton.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get inspectionRetrySyncButton;

  /// No description provided for @inspectionStatusSynced.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get inspectionStatusSynced;

  /// No description provided for @inspectionHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'My Inspections'**
  String get inspectionHistoryTitle;

  /// No description provided for @inspectionHistoryQueueReadErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Some queued inspections could not be read from this device. They have not been lost—try again shortly.'**
  String get inspectionHistoryQueueReadErrorMessage;

  /// No description provided for @inspectionHistoryLoadErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Your inspections could not be loaded. Pull down to try again.'**
  String get inspectionHistoryLoadErrorMessage;

  /// No description provided for @inspectionHistoryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No inspections yet'**
  String get inspectionHistoryEmptyTitle;

  /// No description provided for @inspectionHistoryEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Inspections you start or submit will appear here.'**
  String get inspectionHistoryEmptyMessage;

  /// No description provided for @inspectionHistoryInProgressSection.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get inspectionHistoryInProgressSection;

  /// No description provided for @inspectionHistorySubmittedSection.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get inspectionHistorySubmittedSection;

  /// No description provided for @checklistAddPhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a photo'**
  String get checklistAddPhotoTitle;

  /// No description provided for @checklistPhotoSourceCamera.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get checklistPhotoSourceCamera;

  /// No description provided for @checklistPhotoSourceGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get checklistPhotoSourceGallery;

  /// Label on a checklist field's remark box when a mark demands one.
  ///
  /// In en, this message translates to:
  /// **'Remark (required)'**
  String get checklistNoteRequiredLabel;

  /// No description provided for @checklistNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Remark'**
  String get checklistNoteLabel;

  /// The affirmative choice on a boolean checklist field.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get checklistYes;

  /// The negative choice on a boolean checklist field.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get checklistNo;

  /// No description provided for @checklistSignatureSavedLabel.
  ///
  /// In en, this message translates to:
  /// **'Signature saved'**
  String get checklistSignatureSavedLabel;

  /// No description provided for @checklistSignatureRedraw.
  ///
  /// In en, this message translates to:
  /// **'Draw a new signature'**
  String get checklistSignatureRedraw;

  /// No description provided for @checklistsHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Checklists'**
  String get checklistsHomeTitle;

  /// No description provided for @checklistWorkspaceLoadingMessage.
  ///
  /// In en, this message translates to:
  /// **'Your workspace is still loading. Try again in a moment.'**
  String get checklistWorkspaceLoadingMessage;

  /// No description provided for @checklistsLoadErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Checklists could not be loaded. Pull down to try again.'**
  String get checklistsLoadErrorMessage;

  /// No description provided for @checklistsLibraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Inspection library'**
  String get checklistsLibraryTitle;

  /// No description provided for @checklistsLibrarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the correct workflow for the asset'**
  String get checklistsLibrarySubtitle;

  /// No description provided for @checklistsAssetSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Scan QR or enter asset number'**
  String get checklistsAssetSearchHint;

  /// No description provided for @checklistsLanguageStorageHint.
  ///
  /// In en, this message translates to:
  /// **'Answers are stored consistently across languages'**
  String get checklistsLanguageStorageHint;

  /// No description provided for @checklistsRequiredForAsset.
  ///
  /// In en, this message translates to:
  /// **'Required for this asset'**
  String get checklistsRequiredForAsset;

  /// No description provided for @checklistsGeneralLibraryTitle.
  ///
  /// In en, this message translates to:
  /// **'General checklist library'**
  String get checklistsGeneralLibraryTitle;

  /// No description provided for @checklistsGeneralLibrarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Safety, shift, equipment and washing checklists'**
  String get checklistsGeneralLibrarySubtitle;

  /// No description provided for @checklistsTyreInspectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Tyre inspection'**
  String get checklistsTyreInspectionTitle;

  /// No description provided for @checklistsTyreInspectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Dedicated axle/inner/outer tyre workflow'**
  String get checklistsTyreInspectionSubtitle;

  /// No description provided for @checklistsAssetHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Checklist history for {assetNo}'**
  String checklistsAssetHistoryTitle(String assetNo);

  /// No description provided for @checklistsMasterDataVerified.
  ///
  /// In en, this message translates to:
  /// **'Master data verified'**
  String get checklistsMasterDataVerified;

  /// No description provided for @checklistsAvailableCount.
  ///
  /// In en, this message translates to:
  /// **'{count} available'**
  String checklistsAvailableCount(int count);

  /// No description provided for @checklistItemCount.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String checklistItemCount(int count);

  /// No description provided for @checklistPositionCount.
  ///
  /// In en, this message translates to:
  /// **'{count} positions'**
  String checklistPositionCount(int count);

  /// No description provided for @checklistPhotosOnFailure.
  ///
  /// In en, this message translates to:
  /// **'Photos required on failed items'**
  String get checklistPhotosOnFailure;

  /// No description provided for @checklistStartAction.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get checklistStartAction;

  /// No description provided for @checklistResumeAction.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get checklistResumeAction;

  /// No description provided for @checklistsHistoryAction.
  ///
  /// In en, this message translates to:
  /// **'My checklist history'**
  String get checklistsHistoryAction;

  /// No description provided for @checklistsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to fill yet'**
  String get checklistsEmptyTitle;

  /// No description provided for @checklistsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No checklists, assignments or unfinished sheets are available for you right now.'**
  String get checklistsEmptyMessage;

  /// No description provided for @checklistsUnfinishedSection.
  ///
  /// In en, this message translates to:
  /// **'Unfinished work'**
  String get checklistsUnfinishedSection;

  /// No description provided for @checklistsAssignmentsSection.
  ///
  /// In en, this message translates to:
  /// **'Assignments due'**
  String get checklistsAssignmentsSection;

  /// No description provided for @checklistsAvailableSection.
  ///
  /// In en, this message translates to:
  /// **'Available checklists'**
  String get checklistsAvailableSection;

  /// No description provided for @checklistNoAssetLabel.
  ///
  /// In en, this message translates to:
  /// **'No asset picked yet'**
  String get checklistNoAssetLabel;

  /// Progress line on a resumable checklist draft row.
  ///
  /// In en, this message translates to:
  /// **'{filled} of {total} answered'**
  String checklistResumeProgress(int filled, int total);

  /// No description provided for @checklistHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Checklist history'**
  String get checklistHistoryTitle;

  /// No description provided for @myPlansNavTitle.
  ///
  /// In en, this message translates to:
  /// **'My plans'**
  String get myPlansNavTitle;

  /// No description provided for @myPlansSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Inspections assigned to you'**
  String get myPlansSubtitle;

  /// No description provided for @myPlansLoadingMessage.
  ///
  /// In en, this message translates to:
  /// **'Loading your plans'**
  String get myPlansLoadingMessage;

  /// No description provided for @myPlansEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned for you'**
  String get myPlansEmptyTitle;

  /// No description provided for @myPlansEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'When a supervisor schedules an inspection for you, it will appear here. You can still start an inspection at any time without a plan.'**
  String get myPlansEmptyMessage;

  /// No description provided for @myPlansTruncatedNotice.
  ///
  /// In en, this message translates to:
  /// **'This list may not be complete. The server returned as many plans as it will send at once, so some may be missing. Check with your supervisor before treating this as your full workload.'**
  String get myPlansTruncatedNotice;

  /// No description provided for @myPlansStateMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get myPlansStateMissed;

  /// No description provided for @myPlansStateDue.
  ///
  /// In en, this message translates to:
  /// **'Due now'**
  String get myPlansStateDue;

  /// No description provided for @myPlansStateStarted.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get myPlansStateStarted;

  /// No description provided for @myPlansStateUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get myPlansStateUpcoming;

  /// No description provided for @myPlansStateDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get myPlansStateDone;

  /// No description provided for @myPlansStateCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get myPlansStateCancelled;

  /// No description provided for @myPlansStateUnknown.
  ///
  /// In en, this message translates to:
  /// **'Not recognised'**
  String get myPlansStateUnknown;

  /// No description provided for @myPlansNoLocation.
  ///
  /// In en, this message translates to:
  /// **'No location recorded'**
  String get myPlansNoLocation;

  /// No description provided for @myPlansCoveredBy.
  ///
  /// In en, this message translates to:
  /// **'Covered by {name}'**
  String myPlansCoveredBy(String name);

  /// No description provided for @myPlansCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get myPlansCompleted;

  /// No description provided for @myPlansCompletedOn.
  ///
  /// In en, this message translates to:
  /// **'Completed {date}'**
  String myPlansCompletedOn(String date);

  /// No description provided for @myPlansOverdue.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day overdue - it still needs doing} other{{days} days overdue - it still needs doing}}'**
  String myPlansOverdue(int days);

  /// No description provided for @checklistHistoryLoadErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Your checklist history could not be loaded. Pull down to try again.'**
  String get checklistHistoryLoadErrorMessage;

  /// No description provided for @checklistHistorySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by document, template, asset or site'**
  String get checklistHistorySearchHint;

  /// No description provided for @checklistHistoryFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get checklistHistoryFilterAll;

  /// No description provided for @checklistHistoryFilterWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get checklistHistoryFilterWaiting;

  /// No description provided for @checklistHistoryFilterClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get checklistHistoryFilterClosed;

  /// No description provided for @checklistHistoryFilterSentBack.
  ///
  /// In en, this message translates to:
  /// **'Sent back'**
  String get checklistHistoryFilterSentBack;

  /// No description provided for @checklistHistoryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No checklist history yet'**
  String get checklistHistoryEmptyTitle;

  /// No description provided for @checklistHistoryEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Sheets you fill in will appear here, whether they are still on their way to the server or already confirmed.'**
  String get checklistHistoryEmptyMessage;

  /// No description provided for @checklistHistoryQueuedSection.
  ///
  /// In en, this message translates to:
  /// **'Still on this device'**
  String get checklistHistoryQueuedSection;

  /// No description provided for @checklistHistoryCompletedSection.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get checklistHistoryCompletedSection;

  /// No description provided for @checklistQueueFailedLabel.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get checklistQueueFailedLabel;

  /// No description provided for @checklistQueuePendingLabel.
  ///
  /// In en, this message translates to:
  /// **'Waiting to sync'**
  String get checklistQueuePendingLabel;

  /// No description provided for @checklistHistoryStatusClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get checklistHistoryStatusClosed;

  /// No description provided for @checklistHistoryStatusSentBack.
  ///
  /// In en, this message translates to:
  /// **'Sent back'**
  String get checklistHistoryStatusSentBack;

  /// No description provided for @checklistHistoryStatusWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for approval'**
  String get checklistHistoryStatusWaiting;

  /// No description provided for @checklistHistoryStatusNoApproval.
  ///
  /// In en, this message translates to:
  /// **'No approval needed'**
  String get checklistHistoryStatusNoApproval;

  /// No description provided for @checklistFillLoadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Checklist'**
  String get checklistFillLoadingTitle;

  /// No description provided for @checklistFillNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'This checklist could not be found. It may have been unpublished.'**
  String get checklistFillNotFoundMessage;

  /// No description provided for @checklistFillSaveFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'This checklist could not be saved. It has not been lost—try again.'**
  String get checklistFillSaveFailedMessage;

  /// No description provided for @checklistSubmittedTitle.
  ///
  /// In en, this message translates to:
  /// **'Checklist submitted'**
  String get checklistSubmittedTitle;

  /// No description provided for @checklistSubmittedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your sheet is saved. It will reach the server as soon as this device is online.'**
  String get checklistSubmittedMessage;

  /// No description provided for @checklistLastSubmissionKnown.
  ///
  /// In en, this message translates to:
  /// **'This machine has a previous submission for this checklist.'**
  String get checklistLastSubmissionKnown;

  /// Advisory shown when the machine was checked on this sheet recently.
  ///
  /// In en, this message translates to:
  /// **'This machine was last checked {daysAgo} day(s) ago on this checklist.'**
  String checklistLastSubmissionDaysAgo(int daysAgo);

  /// No description provided for @checklistPrimarySignatureLabel.
  ///
  /// In en, this message translates to:
  /// **'Sign-off signature'**
  String get checklistPrimarySignatureLabel;

  /// No description provided for @checklistSubmitAction.
  ///
  /// In en, this message translates to:
  /// **'Submit checklist'**
  String get checklistSubmitAction;

  /// No description provided for @checklistSiteLabel.
  ///
  /// In en, this message translates to:
  /// **'Site'**
  String get checklistSiteLabel;

  /// No description provided for @checklistPrintedNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Printed name'**
  String get checklistPrintedNameLabel;

  /// No description provided for @checklistPrintedNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Type your full name'**
  String get checklistPrintedNamePlaceholder;

  /// Submit-gate summary line: how many answers are invalid or missing.
  ///
  /// In en, this message translates to:
  /// **'{count} field(s) need attention'**
  String checklistGateFieldErrors(int count);

  /// No description provided for @checklistGateSignatureErrors.
  ///
  /// In en, this message translates to:
  /// **'{count} signature(s) are required'**
  String checklistGateSignatureErrors(int count);

  /// No description provided for @checklistGateMissingNotes.
  ///
  /// In en, this message translates to:
  /// **'{count} item(s) need a remark explaining the mark'**
  String checklistGateMissingNotes(int count);

  /// No description provided for @checklistGateUnsatisfiedGroups.
  ///
  /// In en, this message translates to:
  /// **'{count} reading group(s) need at least one value'**
  String checklistGateUnsatisfiedGroups(int count);

  /// No description provided for @checklistGatePrimarySignature.
  ///
  /// In en, this message translates to:
  /// **'A signature is required to submit this sheet'**
  String get checklistGatePrimarySignature;

  /// No description provided for @inspectionApprovalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Inspection Approvals'**
  String get inspectionApprovalsTitle;

  /// No description provided for @inspectionApprovalsAwaitingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} awaiting sign-off'**
  String inspectionApprovalsAwaitingCount(int count);

  /// No description provided for @inspectionApprovalsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing awaiting approval'**
  String get inspectionApprovalsEmptyTitle;

  /// No description provided for @inspectionApprovalsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Every inspection has been reviewed. Pull down to check again.'**
  String get inspectionApprovalsEmptyMessage;

  /// No description provided for @inspectionApprovalsEmptyApprovedTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing approved yet'**
  String get inspectionApprovalsEmptyApprovedTitle;

  /// No description provided for @inspectionApprovalsEmptyApprovedMessage.
  ///
  /// In en, this message translates to:
  /// **'Inspections you approve will appear here. Pull down to check again.'**
  String get inspectionApprovalsEmptyApprovedMessage;

  /// No description provided for @inspectionApprovalsEmptyReturnedTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing returned yet'**
  String get inspectionApprovalsEmptyReturnedTitle;

  /// No description provided for @inspectionApprovalsEmptyReturnedMessage.
  ///
  /// In en, this message translates to:
  /// **'Inspections you return to the field will appear here. Pull down to check again.'**
  String get inspectionApprovalsEmptyReturnedMessage;

  /// No description provided for @inspectionApprovalConfirmApproveTitle.
  ///
  /// In en, this message translates to:
  /// **'Approve this inspection?'**
  String get inspectionApprovalConfirmApproveTitle;

  /// No description provided for @inspectionApprovalConfirmApproveMessage.
  ///
  /// In en, this message translates to:
  /// **'This records your approval and signature on the inspection and locks it. It cannot be undone.'**
  String get inspectionApprovalConfirmApproveMessage;

  /// No description provided for @inspectionApprovalConfirmReturnTitle.
  ///
  /// In en, this message translates to:
  /// **'Return this inspection?'**
  String get inspectionApprovalConfirmReturnTitle;

  /// No description provided for @inspectionApprovalConfirmReturnMessage.
  ///
  /// In en, this message translates to:
  /// **'This sends the inspection back to the field with your reason.'**
  String get inspectionApprovalConfirmReturnMessage;

  /// No description provided for @inspectionApprovalsLoadErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Approvals could not be loaded. Check your connection and try again.'**
  String get inspectionApprovalsLoadErrorMessage;

  /// No description provided for @inspectionApprovalsPendingBadge.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get inspectionApprovalsPendingBadge;

  /// No description provided for @inspectionApprovalsApprovedTab.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get inspectionApprovalsApprovedTab;

  /// No description provided for @inspectionApprovalsReturnedTab.
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get inspectionApprovalsReturnedTab;

  /// No description provided for @dateGroupToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dateGroupToday;

  /// No description provided for @dateGroupTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get dateGroupTomorrow;

  /// No description provided for @dateGroupYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get dateGroupYesterday;

  /// No description provided for @inspectionApprovalFallbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Inspection'**
  String get inspectionApprovalFallbackTitle;

  /// No description provided for @inspectionApprovalReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Approval'**
  String get inspectionApprovalReviewTitle;

  /// No description provided for @inspectionApprovalLoadErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'This inspection could not be loaded. Check your connection and try again.'**
  String get inspectionApprovalLoadErrorMessage;

  /// No description provided for @inspectionApprovalNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'This inspection could not be found. It may already have been reviewed or removed.'**
  String get inspectionApprovalNotFoundMessage;

  /// No description provided for @inspectionApprovalTyreConditionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tyre conditions ({count})'**
  String inspectionApprovalTyreConditionsTitle(int count);

  /// No description provided for @inspectionApprovalNoTyreConditions.
  ///
  /// In en, this message translates to:
  /// **'No tyre conditions recorded.'**
  String get inspectionApprovalNoTyreConditions;

  /// No description provided for @inspectionApprovalYourDecisionTitle.
  ///
  /// In en, this message translates to:
  /// **'Your decision'**
  String get inspectionApprovalYourDecisionTitle;

  /// No description provided for @inspectionApprovalDecisionTitle.
  ///
  /// In en, this message translates to:
  /// **'Decision'**
  String get inspectionApprovalDecisionTitle;

  /// No description provided for @inspectionApprovalDecisionApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get inspectionApprovalDecisionApproved;

  /// No description provided for @inspectionApprovalDecisionReturned.
  ///
  /// In en, this message translates to:
  /// **'Returned to the field'**
  String get inspectionApprovalDecisionReturned;

  /// No description provided for @inspectionApprovalApprovedBy.
  ///
  /// In en, this message translates to:
  /// **'Approved by {name}'**
  String inspectionApprovalApprovedBy(String name);

  /// No description provided for @inspectionApprovalReturnedBy.
  ///
  /// In en, this message translates to:
  /// **'Returned by {name}'**
  String inspectionApprovalReturnedBy(String name);

  /// No description provided for @inspectionApprovalApproverSignatureLabel.
  ///
  /// In en, this message translates to:
  /// **'Approver signature'**
  String get inspectionApprovalApproverSignatureLabel;

  /// No description provided for @inspectionApprovalSigningAs.
  ///
  /// In en, this message translates to:
  /// **'Signing as {name}'**
  String inspectionApprovalSigningAs(String name);

  /// No description provided for @inspectionApprovalNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (required to return)'**
  String get inspectionApprovalNoteLabel;

  /// No description provided for @inspectionApprovalNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Reason if returning to the inspector'**
  String get inspectionApprovalNoteHint;

  /// No description provided for @inspectionApprovalApproveButton.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get inspectionApprovalApproveButton;

  /// No description provided for @inspectionApprovalReturnButton.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get inspectionApprovalReturnButton;

  /// No description provided for @inspectionApprovalSignatureRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Signature required'**
  String get inspectionApprovalSignatureRequiredTitle;

  /// No description provided for @inspectionApprovalSignatureRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Sign in the approver box to approve this inspection.'**
  String get inspectionApprovalSignatureRequiredMessage;

  /// No description provided for @inspectionApprovalReasonRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Reason required'**
  String get inspectionApprovalReasonRequiredTitle;

  /// No description provided for @inspectionApprovalReasonRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Add a short note so the inspector knows what to fix.'**
  String get inspectionApprovalReasonRequiredMessage;

  /// No description provided for @inspectionApprovalApprovedOutcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Inspection approved'**
  String get inspectionApprovalApprovedOutcomeTitle;

  /// No description provided for @inspectionApprovalReturnedOutcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Inspection returned'**
  String get inspectionApprovalReturnedOutcomeTitle;

  /// No description provided for @inspectionApprovalApprovedOutcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'The inspection has been approved. You can review it here, or go back to the list.'**
  String get inspectionApprovalApprovedOutcomeMessage;

  /// No description provided for @inspectionApprovalReturnedOutcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'The inspection has been returned to the field. You can review it here, or go back to the list.'**
  String get inspectionApprovalReturnedOutcomeMessage;

  /// No description provided for @inspectionApprovalStayHereAction.
  ///
  /// In en, this message translates to:
  /// **'Stay here'**
  String get inspectionApprovalStayHereAction;

  /// No description provided for @inspectionApprovalBackToListAction.
  ///
  /// In en, this message translates to:
  /// **'Back to list'**
  String get inspectionApprovalBackToListAction;

  /// No description provided for @inspectionApprovalSaveFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not save decision'**
  String get inspectionApprovalSaveFailedTitle;

  /// No description provided for @inspectionApprovalDecideGenericError.
  ///
  /// In en, this message translates to:
  /// **'Please try again.'**
  String get inspectionApprovalDecideGenericError;

  /// No description provided for @inspectionApprovalSignatureSavedLabel.
  ///
  /// In en, this message translates to:
  /// **'Signature saved'**
  String get inspectionApprovalSignatureSavedLabel;

  /// No description provided for @inspectionApprovalSignatureRedraw.
  ///
  /// In en, this message translates to:
  /// **'Draw a new signature'**
  String get inspectionApprovalSignatureRedraw;

  /// No description provided for @checklistApprovalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Checklist Approvals'**
  String get checklistApprovalsTitle;

  /// No description provided for @checklistApprovalsAwaitingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} awaiting sign-off'**
  String checklistApprovalsAwaitingCount(int count);

  /// No description provided for @checklistApprovalsLoadErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Approvals could not be loaded. Check your connection and try again.'**
  String get checklistApprovalsLoadErrorMessage;

  /// No description provided for @checklistApprovalsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing awaiting approval'**
  String get checklistApprovalsEmptyTitle;

  /// No description provided for @checklistApprovalsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Every checklist has been reviewed. Pull down to check again.'**
  String get checklistApprovalsEmptyMessage;

  /// No description provided for @checklistApprovalsEmptyMineTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing needs you right now'**
  String get checklistApprovalsEmptyMineTitle;

  /// No description provided for @checklistApprovalsEmptyMineMessage.
  ///
  /// In en, this message translates to:
  /// **'No checklist in this queue is waiting on your signature at the moment.'**
  String get checklistApprovalsEmptyMineMessage;

  /// No description provided for @checklistApprovalsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get checklistApprovalsFilterAll;

  /// No description provided for @checklistApprovalsFilterMine.
  ///
  /// In en, this message translates to:
  /// **'Needs me'**
  String get checklistApprovalsFilterMine;

  /// No description provided for @checklistApprovalsYourTurn.
  ///
  /// In en, this message translates to:
  /// **'Your turn'**
  String get checklistApprovalsYourTurn;

  /// No description provided for @checklistApprovalFallbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Checklist'**
  String get checklistApprovalFallbackTitle;

  /// No description provided for @checklistApprovalsBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'{count} decision(s) need attention'**
  String checklistApprovalsBlockedTitle(int count);

  /// No description provided for @checklistApprovalsBlockedMessage.
  ///
  /// In en, this message translates to:
  /// **'These decisions could not be delivered and will not be tried again automatically. Try again below, or reopen the checklist to decide again.'**
  String get checklistApprovalsBlockedMessage;

  /// No description provided for @checklistApprovalsStatusClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get checklistApprovalsStatusClosed;

  /// No description provided for @checklistApprovalsStatusSentBack.
  ///
  /// In en, this message translates to:
  /// **'Sent back'**
  String get checklistApprovalsStatusSentBack;

  /// No description provided for @checklistApprovalsStatusWaitingAreaManager.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the area manager'**
  String get checklistApprovalsStatusWaitingAreaManager;

  /// No description provided for @checklistApprovalsStatusWaitingSupervisor.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a supervisor'**
  String get checklistApprovalsStatusWaitingSupervisor;

  /// No description provided for @checklistApprovalsStatusWaitingApproval.
  ///
  /// In en, this message translates to:
  /// **'Waiting for approval'**
  String get checklistApprovalsStatusWaitingApproval;

  /// No description provided for @checklistApprovalsStatusNoApproval.
  ///
  /// In en, this message translates to:
  /// **'No approval needed'**
  String get checklistApprovalsStatusNoApproval;

  /// No description provided for @checklistApprovalReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Checklist approval'**
  String get checklistApprovalReviewTitle;

  /// No description provided for @checklistApprovalLoadErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'This checklist could not be loaded. Check your connection and try again.'**
  String get checklistApprovalLoadErrorMessage;

  /// No description provided for @checklistApprovalNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Checklist not found'**
  String get checklistApprovalNotFoundTitle;

  /// No description provided for @checklistApprovalNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'This checklist could not be found. It may already have been reviewed or removed.'**
  String get checklistApprovalNotFoundMessage;

  /// No description provided for @checklistApprovalSignOffsTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign-offs'**
  String get checklistApprovalSignOffsTitle;

  /// No description provided for @checklistApprovalResponsesTitle.
  ///
  /// In en, this message translates to:
  /// **'Responses'**
  String get checklistApprovalResponsesTitle;

  /// No description provided for @checklistApprovalNoResponses.
  ///
  /// In en, this message translates to:
  /// **'No responses recorded.'**
  String get checklistApprovalNoResponses;

  /// No description provided for @checklistApprovalStageFilledBy.
  ///
  /// In en, this message translates to:
  /// **'Filled by'**
  String get checklistApprovalStageFilledBy;

  /// No description provided for @checklistApprovalStageSupervisor.
  ///
  /// In en, this message translates to:
  /// **'Supervisor sign-off'**
  String get checklistApprovalStageSupervisor;

  /// No description provided for @checklistApprovalStageAreaManager.
  ///
  /// In en, this message translates to:
  /// **'Area manager approval'**
  String get checklistApprovalStageAreaManager;

  /// No description provided for @checklistApprovalStageApproval.
  ///
  /// In en, this message translates to:
  /// **'Approval'**
  String get checklistApprovalStageApproval;

  /// No description provided for @checklistApprovalNotSignedYet.
  ///
  /// In en, this message translates to:
  /// **'Not signed yet'**
  String get checklistApprovalNotSignedYet;

  /// No description provided for @checklistApprovalYourDecisionTitle.
  ///
  /// In en, this message translates to:
  /// **'Your decision'**
  String get checklistApprovalYourDecisionTitle;

  /// No description provided for @checklistApprovalSupervisorSignatureLabel.
  ///
  /// In en, this message translates to:
  /// **'Supervisor signature'**
  String get checklistApprovalSupervisorSignatureLabel;

  /// No description provided for @checklistApprovalAreaManagerSignatureLabel.
  ///
  /// In en, this message translates to:
  /// **'Area manager signature'**
  String get checklistApprovalAreaManagerSignatureLabel;

  /// No description provided for @checklistApprovalYourNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get checklistApprovalYourNameLabel;

  /// No description provided for @checklistApprovalYourNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Type your name'**
  String get checklistApprovalYourNamePlaceholder;

  /// No description provided for @checklistApprovalNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (required to send back)'**
  String get checklistApprovalNoteLabel;

  /// No description provided for @checklistApprovalNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Reason if sending this back'**
  String get checklistApprovalNoteHint;

  /// No description provided for @checklistApprovalReturnButton.
  ///
  /// In en, this message translates to:
  /// **'Send back'**
  String get checklistApprovalReturnButton;

  /// No description provided for @checklistApprovalSignOffButton.
  ///
  /// In en, this message translates to:
  /// **'Sign off'**
  String get checklistApprovalSignOffButton;

  /// No description provided for @checklistApprovalApproveAndCloseButton.
  ///
  /// In en, this message translates to:
  /// **'Approve and close'**
  String get checklistApprovalApproveAndCloseButton;

  /// No description provided for @checklistApprovalRequirementTitle.
  ///
  /// In en, this message translates to:
  /// **'Cannot sign off'**
  String get checklistApprovalRequirementTitle;

  /// No description provided for @checklistApprovalCannotCloseTitle.
  ///
  /// In en, this message translates to:
  /// **'This sheet cannot be closed yet'**
  String get checklistApprovalCannotCloseTitle;

  /// No description provided for @checklistApprovalCannotCloseMessage.
  ///
  /// In en, this message translates to:
  /// **'Some items are still recorded as a fault. Send the sheet back to have them fixed, then close it.'**
  String get checklistApprovalCannotCloseMessage;

  /// No description provided for @checklistApprovalReasonRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Reason required'**
  String get checklistApprovalReasonRequiredTitle;

  /// No description provided for @checklistApprovalReasonRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Add a short note so the person who filled this in knows what to fix.'**
  String get checklistApprovalReasonRequiredMessage;

  /// No description provided for @checklistApprovalNameRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Enter your name to sign this off.'**
  String get checklistApprovalNameRequiredMessage;

  /// No description provided for @checklistApprovalSignatureRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Sign in the box above to sign this off.'**
  String get checklistApprovalSignatureRequiredMessage;

  /// No description provided for @checklistApprovalNothingToDecide.
  ///
  /// In en, this message translates to:
  /// **'This checklist has nothing left to decide.'**
  String get checklistApprovalNothingToDecide;

  /// No description provided for @checklistApprovalNotYourRung.
  ///
  /// In en, this message translates to:
  /// **'This is not for you to decide. {status}'**
  String checklistApprovalNotYourRung(String status);

  /// No description provided for @checklistApprovalSaveFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not save decision'**
  String get checklistApprovalSaveFailedTitle;

  /// No description provided for @checklistApprovalDecideGenericError.
  ///
  /// In en, this message translates to:
  /// **'Please try again.'**
  String get checklistApprovalDecideGenericError;

  /// No description provided for @checklistApprovalSentBackTitle.
  ///
  /// In en, this message translates to:
  /// **'Checklist sent back'**
  String get checklistApprovalSentBackTitle;

  /// No description provided for @checklistApprovalSentBackMessage.
  ///
  /// In en, this message translates to:
  /// **'This checklist has been sent back to the field. You can review it here, or go back to the list.'**
  String get checklistApprovalSentBackMessage;

  /// No description provided for @checklistApprovalSignedOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Signed off'**
  String get checklistApprovalSignedOffTitle;

  /// No description provided for @checklistApprovalSignedOffMessage.
  ///
  /// In en, this message translates to:
  /// **'Your signature has been recorded. This checklist now waits for the area manager. You can review it here, or go back to the list.'**
  String get checklistApprovalSignedOffMessage;

  /// No description provided for @checklistApprovalApprovedTitle.
  ///
  /// In en, this message translates to:
  /// **'Checklist approved'**
  String get checklistApprovalApprovedTitle;

  /// No description provided for @checklistApprovalApprovedMessage.
  ///
  /// In en, this message translates to:
  /// **'This checklist has been approved and closed. You can review it here, or go back to the list.'**
  String get checklistApprovalApprovedMessage;

  /// No description provided for @checklistApprovalStayHereAction.
  ///
  /// In en, this message translates to:
  /// **'Stay here'**
  String get checklistApprovalStayHereAction;

  /// No description provided for @checklistApprovalBackToListAction.
  ///
  /// In en, this message translates to:
  /// **'Back to list'**
  String get checklistApprovalBackToListAction;

  /// No description provided for @checklistApprovalQueuedTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get checklistApprovalQueuedTitle;

  /// No description provided for @checklistApprovalQueuedOffline.
  ///
  /// In en, this message translates to:
  /// **'Your decision is saved on this device and will be sent when you are back online.'**
  String get checklistApprovalQueuedOffline;

  /// No description provided for @checklistApprovalScoreLine.
  ///
  /// In en, this message translates to:
  /// **'Score: {pct}% ({status})'**
  String checklistApprovalScoreLine(int pct, String status);

  /// No description provided for @checklistApprovalScorePassed.
  ///
  /// In en, this message translates to:
  /// **'Passed'**
  String get checklistApprovalScorePassed;

  /// No description provided for @checklistApprovalScoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get checklistApprovalScoreFailed;

  /// No description provided for @checklistApprovalSignatureSavedLabel.
  ///
  /// In en, this message translates to:
  /// **'Signature saved'**
  String get checklistApprovalSignatureSavedLabel;

  /// No description provided for @checklistApprovalSignatureRedraw.
  ///
  /// In en, this message translates to:
  /// **'Draw a new signature'**
  String get checklistApprovalSignatureRedraw;

  /// No description provided for @meterLogNavTitle.
  ///
  /// In en, this message translates to:
  /// **'Record meter reading'**
  String get meterLogNavTitle;

  /// No description provided for @meterLogWorkspaceLoadingMessage.
  ///
  /// In en, this message translates to:
  /// **'Your workspace is still loading. Try again in a moment.'**
  String get meterLogWorkspaceLoadingMessage;

  /// No description provided for @meterLogAssetLabel.
  ///
  /// In en, this message translates to:
  /// **'Asset'**
  String get meterLogAssetLabel;

  /// No description provided for @meterLogAssetHint.
  ///
  /// In en, this message translates to:
  /// **'Asset number or scan'**
  String get meterLogAssetHint;

  /// No description provided for @meterLogSiteLabel.
  ///
  /// In en, this message translates to:
  /// **'Site'**
  String get meterLogSiteLabel;

  /// No description provided for @meterLogSiteHint.
  ///
  /// In en, this message translates to:
  /// **'Where this reading was taken'**
  String get meterLogSiteHint;

  /// No description provided for @meterLogSiteHelp.
  ///
  /// In en, this message translates to:
  /// **'Filled in automatically from the fleet record. Change it if this reading is from a different site.'**
  String get meterLogSiteHelp;

  /// No description provided for @meterLogLastReadingChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking the last reading...'**
  String get meterLogLastReadingChecking;

  /// No description provided for @meterLogLastReadingUnknown.
  ///
  /// In en, this message translates to:
  /// **'No previous reading is recorded for this asset.'**
  String get meterLogLastReadingUnknown;

  /// No description provided for @meterLogLastReadingKnown.
  ///
  /// In en, this message translates to:
  /// **'Last reading: {km} km on {date}'**
  String meterLogLastReadingKnown(String km, String date);

  /// No description provided for @meterLogOdometerLabel.
  ///
  /// In en, this message translates to:
  /// **'Odometer (km)'**
  String get meterLogOdometerLabel;

  /// No description provided for @meterLogOdometerHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the reading'**
  String get meterLogOdometerHint;

  /// No description provided for @meterLogEngineHoursLabel.
  ///
  /// In en, this message translates to:
  /// **'Engine hours'**
  String get meterLogEngineHoursLabel;

  /// No description provided for @meterLogEngineHoursHint.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get meterLogEngineHoursHint;

  /// No description provided for @meterLogEngineHoursHelpWithHours.
  ///
  /// In en, this message translates to:
  /// **'A photo of the hour meter will be requested on the next step.'**
  String get meterLogEngineHoursHelpWithHours;

  /// No description provided for @meterLogEngineHoursHelpWithoutHours.
  ///
  /// In en, this message translates to:
  /// **'Leave this blank if the vehicle has no hour meter.'**
  String get meterLogEngineHoursHelpWithoutHours;

  /// No description provided for @meterLogNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get meterLogNotesLabel;

  /// No description provided for @meterLogNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Anything worth recording'**
  String get meterLogNotesHint;

  /// No description provided for @meterLogSignatureLabel.
  ///
  /// In en, this message translates to:
  /// **'Signature'**
  String get meterLogSignatureLabel;

  /// No description provided for @meterLogSignatureSavedLabel.
  ///
  /// In en, this message translates to:
  /// **'Signature saved'**
  String get meterLogSignatureSavedLabel;

  /// No description provided for @meterLogSignatureRedraw.
  ///
  /// In en, this message translates to:
  /// **'Draw a new signature'**
  String get meterLogSignatureRedraw;

  /// No description provided for @meterLogContinueAction.
  ///
  /// In en, this message translates to:
  /// **'Review & Save'**
  String get meterLogContinueAction;

  /// No description provided for @meterLogAssetRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Asset needed'**
  String get meterLogAssetRequiredTitle;

  /// No description provided for @meterLogAssetRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Enter the asset before continuing.'**
  String get meterLogAssetRequiredMessage;

  /// No description provided for @meterLogReadingRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Reading needed'**
  String get meterLogReadingRequiredTitle;

  /// No description provided for @meterLogReadingRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Enter the odometer reading before continuing.'**
  String get meterLogReadingRequiredMessage;

  /// No description provided for @meterLogInvalidReadingTitle.
  ///
  /// In en, this message translates to:
  /// **'That reading does not look right'**
  String get meterLogInvalidReadingTitle;

  /// No description provided for @meterLogInvalidReadingMessage.
  ///
  /// In en, this message translates to:
  /// **'The odometer reading cannot be a negative number.'**
  String get meterLogInvalidReadingMessage;

  /// No description provided for @meterLogBelowLastTitle.
  ///
  /// In en, this message translates to:
  /// **'This reading is lower than the last one'**
  String get meterLogBelowLastTitle;

  /// No description provided for @meterLogBelowLastMessage.
  ///
  /// In en, this message translates to:
  /// **'The last reading recorded for this asset was {km} km. Saving this reading will flag it for admin review.'**
  String meterLogBelowLastMessage(String km);

  /// No description provided for @meterLogRecheckAction.
  ///
  /// In en, this message translates to:
  /// **'Re-check'**
  String get meterLogRecheckAction;

  /// No description provided for @meterLogSaveAndFlagAction.
  ///
  /// In en, this message translates to:
  /// **'Save anyway'**
  String get meterLogSaveAndFlagAction;

  /// No description provided for @meterLogBigJumpTitle.
  ///
  /// In en, this message translates to:
  /// **'That is a large jump'**
  String get meterLogBigJumpTitle;

  /// No description provided for @meterLogBigJumpMessage.
  ///
  /// In en, this message translates to:
  /// **'This is {km} km more than the last reading.'**
  String meterLogBigJumpMessage(String km);

  /// No description provided for @meterLogLogAnywayAction.
  ///
  /// In en, this message translates to:
  /// **'Log anyway'**
  String get meterLogLogAnywayAction;

  /// No description provided for @meterLogReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm reading'**
  String get meterLogReviewTitle;

  /// No description provided for @meterLogPhotographGaugeLabel.
  ///
  /// In en, this message translates to:
  /// **'Photograph the gauge'**
  String get meterLogPhotographGaugeLabel;

  /// No description provided for @meterLogPhotoCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get meterLogPhotoCamera;

  /// No description provided for @meterLogPhotoGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get meterLogPhotoGallery;

  /// No description provided for @meterLogPhotoNone.
  ///
  /// In en, this message translates to:
  /// **'No photo taken'**
  String get meterLogPhotoNone;

  /// No description provided for @meterLogPhotoRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Photo needed'**
  String get meterLogPhotoRequiredTitle;

  /// No description provided for @meterLogPhotoRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'A photo of the odometer is required before saving.'**
  String get meterLogPhotoRequiredMessage;

  /// No description provided for @meterLogSaveReadingAction.
  ///
  /// In en, this message translates to:
  /// **'Save Reading'**
  String get meterLogSaveReadingAction;

  /// No description provided for @meterLogFlaggedNote.
  ///
  /// In en, this message translates to:
  /// **'This reading is below the last one and will be flagged for admin review.'**
  String get meterLogFlaggedNote;

  /// No description provided for @meterLogSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Reading saved. It will sync automatically.'**
  String get meterLogSavedMessage;

  /// No description provided for @meterLogSavedAndFlaggedMessage.
  ///
  /// In en, this message translates to:
  /// **'Reading saved and flagged for admin review because it is below the last one.'**
  String get meterLogSavedAndFlaggedMessage;

  /// No description provided for @meterLogTryAgainFallback.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get meterLogTryAgainFallback;

  /// No description provided for @meterLogRecentTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent readings'**
  String get meterLogRecentTitle;

  /// No description provided for @meterLogRecentEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No readings recorded yet.'**
  String get meterLogRecentEmptyMessage;

  /// No description provided for @meterLogRecentLoadErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Recent readings could not be loaded.'**
  String get meterLogRecentLoadErrorMessage;

  /// No description provided for @meterLogRecentKmValue.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String meterLogRecentKmValue(String km);

  /// No description provided for @washNavTitle.
  ///
  /// In en, this message translates to:
  /// **'Log vehicle wash'**
  String get washNavTitle;

  /// No description provided for @washWorkspaceLoadingMessage.
  ///
  /// In en, this message translates to:
  /// **'Your workspace is still loading. Try again in a moment.'**
  String get washWorkspaceLoadingMessage;

  /// No description provided for @washDueTitle.
  ///
  /// In en, this message translates to:
  /// **'Due for wash'**
  String get washDueTitle;

  /// No description provided for @washDueNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing is due for a wash.'**
  String get washDueNone;

  /// No description provided for @washDueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get washDueToday;

  /// No description provided for @washDueOverdue.
  ///
  /// In en, this message translates to:
  /// **'{days} days overdue'**
  String washDueOverdue(int days);

  /// No description provided for @washDueLoadErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'The due list could not be checked right now.'**
  String get washDueLoadErrorMessage;

  /// No description provided for @washAssetLabel.
  ///
  /// In en, this message translates to:
  /// **'Asset'**
  String get washAssetLabel;

  /// No description provided for @washAssetHint.
  ///
  /// In en, this message translates to:
  /// **'Type or scan the asset number'**
  String get washAssetHint;

  /// No description provided for @washMasterFleetNumber.
  ///
  /// In en, this message translates to:
  /// **'Fleet {fleetNo}'**
  String washMasterFleetNumber(String fleetNo);

  /// No description provided for @washSiteLabel.
  ///
  /// In en, this message translates to:
  /// **'Site'**
  String get washSiteLabel;

  /// No description provided for @washSiteHint.
  ///
  /// In en, this message translates to:
  /// **'Where the vehicle is washed'**
  String get washSiteHint;

  /// No description provided for @washSiteHelp.
  ///
  /// In en, this message translates to:
  /// **'Filled in automatically from the fleet record. Change it if this wash happened at a different site.'**
  String get washSiteHelp;

  /// No description provided for @washDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get washDateLabel;

  /// No description provided for @washDateTodayLine.
  ///
  /// In en, this message translates to:
  /// **'Today · {date}'**
  String washDateTodayLine(String date);

  /// No description provided for @washTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Wash type'**
  String get washTypeLabel;

  /// No description provided for @washTypeExterior.
  ///
  /// In en, this message translates to:
  /// **'Exterior'**
  String get washTypeExterior;

  /// No description provided for @washTypeInterior.
  ///
  /// In en, this message translates to:
  /// **'Interior'**
  String get washTypeInterior;

  /// No description provided for @washTypeFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get washTypeFull;

  /// No description provided for @washTypeEngineBay.
  ///
  /// In en, this message translates to:
  /// **'Engine Bay'**
  String get washTypeEngineBay;

  /// No description provided for @washTypeUndercarriage.
  ///
  /// In en, this message translates to:
  /// **'Undercarriage'**
  String get washTypeUndercarriage;

  /// No description provided for @washTypeSteam.
  ///
  /// In en, this message translates to:
  /// **'Steam'**
  String get washTypeSteam;

  /// No description provided for @washTypeWaterless.
  ///
  /// In en, this message translates to:
  /// **'Waterless'**
  String get washTypeWaterless;

  /// No description provided for @washStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get washStatusLabel;

  /// No description provided for @washPhotosLabel.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get washPhotosLabel;

  /// No description provided for @washAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get washAddPhoto;

  /// No description provided for @washPhotoCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get washPhotoCamera;

  /// No description provided for @washPhotoGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get washPhotoGallery;

  /// No description provided for @washDetailsLabel.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get washDetailsLabel;

  /// No description provided for @washOperatorLabel.
  ///
  /// In en, this message translates to:
  /// **'Operator name'**
  String get washOperatorLabel;

  /// No description provided for @washOperatorHint.
  ///
  /// In en, this message translates to:
  /// **'Who washed the vehicle'**
  String get washOperatorHint;

  /// No description provided for @washNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get washNotesLabel;

  /// No description provided for @washNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Anything worth recording'**
  String get washNotesHint;

  /// No description provided for @washTypeRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Wash type needed'**
  String get washTypeRequiredTitle;

  /// No description provided for @washTypeRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Choose a wash type before saving.'**
  String get washTypeRequiredMessage;

  /// No description provided for @washAssetRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Asset needed'**
  String get washAssetRequiredTitle;

  /// No description provided for @washAssetRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Enter the asset before saving.'**
  String get washAssetRequiredMessage;

  /// No description provided for @washSaveAction.
  ///
  /// In en, this message translates to:
  /// **'Save Wash'**
  String get washSaveAction;

  /// No description provided for @washSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Wash logged. It will sync automatically.'**
  String get washSavedMessage;

  /// No description provided for @washSaveFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not save the wash'**
  String get washSaveFailedTitle;

  /// No description provided for @washTryAgainFallback.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get washTryAgainFallback;

  /// No description provided for @washRecentTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent washes'**
  String get washRecentTitle;

  /// No description provided for @washRecentEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No washes recorded yet.'**
  String get washRecentEmptyMessage;

  /// No description provided for @washRecentLoadErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Recent washes could not be loaded.'**
  String get washRecentLoadErrorMessage;

  /// No description provided for @homeNavTitle.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeNavTitle;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get homeGreeting;

  /// No description provided for @homeGoodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning,'**
  String get homeGoodMorning;

  /// No description provided for @homeGoodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon,'**
  String get homeGoodAfternoon;

  /// No description provided for @homeGoodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening,'**
  String get homeGoodEvening;

  /// No description provided for @homeFallbackUser.
  ///
  /// In en, this message translates to:
  /// **'Team member'**
  String get homeFallbackUser;

  /// No description provided for @homeSearchAssetsHint.
  ///
  /// In en, this message translates to:
  /// **'Search asset, tyre, job...'**
  String get homeSearchAssetsHint;

  /// No description provided for @homeAttentionRequired.
  ///
  /// In en, this message translates to:
  /// **'Attention required'**
  String get homeAttentionRequired;

  /// No description provided for @homeViewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get homeViewAll;

  /// No description provided for @homeApprovalsMetric.
  ///
  /// In en, this message translates to:
  /// **'Approvals'**
  String get homeApprovalsMetric;

  /// No description provided for @homeOverdueMetric.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get homeOverdueMetric;

  /// No description provided for @homeCriticalMetric.
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get homeCriticalMetric;

  /// No description provided for @homeTyreIssueDetected.
  ///
  /// In en, this message translates to:
  /// **'Tyre issue detected'**
  String get homeTyreIssueDetected;

  /// No description provided for @homeNoCriticalIssueTitle.
  ///
  /// In en, this message translates to:
  /// **'No critical tyre issue'**
  String get homeNoCriticalIssueTitle;

  /// No description provided for @homeNoCriticalIssueMessage.
  ///
  /// In en, this message translates to:
  /// **'No active critical tyre alert was found.'**
  String get homeNoCriticalIssueMessage;

  /// No description provided for @homeReviewAction.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get homeReviewAction;

  /// No description provided for @homeMyWork.
  ///
  /// In en, this message translates to:
  /// **'My work'**
  String get homeMyWork;

  /// No description provided for @homeQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get homeQuickActions;

  /// No description provided for @homeInspectAction.
  ///
  /// In en, this message translates to:
  /// **'Inspect'**
  String get homeInspectAction;

  /// No description provided for @homeAssetAction.
  ///
  /// In en, this message translates to:
  /// **'Asset'**
  String get homeAssetAction;

  /// No description provided for @homeReportIssueAction.
  ///
  /// In en, this message translates to:
  /// **'Report issue'**
  String get homeReportIssueAction;

  /// No description provided for @homeOpenAction.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get homeOpenAction;

  /// No description provided for @homeNoUrgentWorkTitle.
  ///
  /// In en, this message translates to:
  /// **'No urgent work'**
  String get homeNoUrgentWorkTitle;

  /// No description provided for @homeNoUrgentWorkMessage.
  ///
  /// In en, this message translates to:
  /// **'No overdue or high-priority task is assigned.'**
  String get homeNoUrgentWorkMessage;

  /// No description provided for @homeMoreAction.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get homeMoreAction;

  /// No description provided for @homeAlertsAction.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get homeAlertsAction;

  /// No description provided for @homeMenuTooltip.
  ///
  /// In en, this message translates to:
  /// **'Open services'**
  String get homeMenuTooltip;

  /// No description provided for @homeMenuButton.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get homeMenuButton;

  /// No description provided for @homeServicesTitle.
  ///
  /// In en, this message translates to:
  /// **'All services'**
  String get homeServicesTitle;

  /// No description provided for @homeServicesSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search services'**
  String get homeServicesSearchHint;

  /// No description provided for @homeServicesClearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get homeServicesClearSearch;

  /// No description provided for @homeServicesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No services match'**
  String get homeServicesEmpty;

  /// No description provided for @homeServicesSectionField.
  ///
  /// In en, this message translates to:
  /// **'Field work'**
  String get homeServicesSectionField;

  /// No description provided for @homeServicesSectionFleet.
  ///
  /// In en, this message translates to:
  /// **'Fleet'**
  String get homeServicesSectionFleet;

  /// No description provided for @homeServicesSectionMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance and workshop'**
  String get homeServicesSectionMaintenance;

  /// No description provided for @homeServicesSectionManagement.
  ///
  /// In en, this message translates to:
  /// **'Management'**
  String get homeServicesSectionManagement;

  /// No description provided for @homeServicesSectionApprovals.
  ///
  /// In en, this message translates to:
  /// **'Approvals'**
  String get homeServicesSectionApprovals;

  /// No description provided for @homeNotificationsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Open tyre alerts'**
  String get homeNotificationsTooltip;

  /// No description provided for @homeSiteSelectorTooltip.
  ///
  /// In en, this message translates to:
  /// **'View current site'**
  String get homeSiteSelectorTooltip;

  /// No description provided for @homeReportIssueSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Report an issue'**
  String get homeReportIssueSheetTitle;

  /// No description provided for @homeReportAccidentAction.
  ///
  /// In en, this message translates to:
  /// **'Report an accident'**
  String get homeReportAccidentAction;

  /// No description provided for @homeFieldSectionHeading.
  ///
  /// In en, this message translates to:
  /// **'Field'**
  String get homeFieldSectionHeading;

  /// No description provided for @homeFleetSectionHeading.
  ///
  /// In en, this message translates to:
  /// **'Fleet'**
  String get homeFleetSectionHeading;

  /// No description provided for @homeMaintenanceSectionHeading.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get homeMaintenanceSectionHeading;

  /// No description provided for @homeSyncStatLabel.
  ///
  /// In en, this message translates to:
  /// **'Pending sync'**
  String get homeSyncStatLabel;

  /// No description provided for @homeSiteStatLabel.
  ///
  /// In en, this message translates to:
  /// **'Site'**
  String get homeSiteStatLabel;

  /// No description provided for @homeSiteStatUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No site on file'**
  String get homeSiteStatUnavailable;

  /// No description provided for @homeSiteAllSites.
  ///
  /// In en, this message translates to:
  /// **'All sites'**
  String get homeSiteAllSites;

  /// No description provided for @homeAccessLoadFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your access could not be loaded'**
  String get homeAccessLoadFailedTitle;

  /// No description provided for @homeAccessLoadFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Some sections may be hidden until it loads. Tap to retry.'**
  String get homeAccessLoadFailedBody;

  /// No description provided for @homeFleetSizeStatLabel.
  ///
  /// In en, this message translates to:
  /// **'Fleet size'**
  String get homeFleetSizeStatLabel;

  /// No description provided for @homeStatLoadingCaption.
  ///
  /// In en, this message translates to:
  /// **'Checking'**
  String get homeStatLoadingCaption;

  /// No description provided for @homeStatUnavailableCaption.
  ///
  /// In en, this message translates to:
  /// **'Could not check'**
  String get homeStatUnavailableCaption;

  /// Per-role Home tiles and rows, key=value pairs separated by ~. %count% %time% %a% %b% are replaced at runtime.
  ///
  /// In en, this message translates to:
  /// **'meterTitle=Log today\'s meter~meterNotLogged=Not logged today~meterLogged=Logged %time%~problemTitle=Report a problem or breakdown~problemHint=Tell the workshop what is wrong~exceptionsTitle=Today\'s exceptions~offRoad=Off road~openAccidents=Open accidents~maintenanceOverdue=Maintenance overdue~tyresAttention=Tyres need attention~handoverTitle=Handovers awaiting your sign-off~reportAccident=Report an accident~approvalsTitle=Approvals waiting on you~approvalsSplit=%a% inspections • %b% checklists~issueTitle=Report an issue~issueHint=Something broken or unsafe~teamTitle=Team now~working=Working~waiting=Waiting~free=Free~teamNote=Free means checked in and not working. Absent cannot be counted: no attendance is recorded.~assignTitle=Assign jobs~assignHint=%count% open job cards with nobody assigned~assignGap=Opens the job card list. Assigning from the phone is not built yet.~myJobsTitle=My jobs~myJobsCount=%count% open~myJobsNone=No open jobs~plantTitle=Today\'s plant checks~sheetsDue=%count% sheets due~allDone=All done today~dailyTitle=Workshop Daily~dueToday=Due today~signTitle=Approvals to sign~signHint=%count% awaiting your signature~tyresDueTitle=Tyres due for replacement~myVehicle=My vehicle~noVehicle=No meter logged yet~wash=Record a wash~washDays=Last washed %count% days ago~washToday=Washed today~washNever=No wash recorded~dailyChecklist=Daily checklist~charges=My fines & charges~chargesHint=Fines, charges and your own sign-offs~summary=Daily summary & reports~alerts=Alerts~plan=Today\'s plan~planOpen=%count% open today~repair=Repair request~meter=Meter log~inspectionsDue=Inspections due today~checklistsToSign=Checklists to sign~waitingParts=Waiting for parts~blocked=Blocked over 30 minutes~requestParts=Request parts~recent=Recent inspections~reorder=Stock to reorder~sync=Pending sync~more=More~open=Open'**
  String get homeRoleCopyCatalog;

  /// No description provided for @homeNoQuickActionsMessage.
  ///
  /// In en, this message translates to:
  /// **'Nothing is available to you here yet. Contact your administrator if you need access to a feature.'**
  String get homeNoQuickActionsMessage;

  /// No description provided for @workOrdersNavTitle.
  ///
  /// In en, this message translates to:
  /// **'Work Orders'**
  String get workOrdersNavTitle;

  /// No description provided for @workOrdersActiveCount.
  ///
  /// In en, this message translates to:
  /// **'{count} active'**
  String workOrdersActiveCount(int count);

  /// No description provided for @workOrdersFilterActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get workOrdersFilterActive;

  /// No description provided for @workOrdersFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get workOrdersFilterAll;

  /// No description provided for @workOrdersEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No work orders'**
  String get workOrdersEmptyTitle;

  /// No description provided for @workOrdersEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Work orders logged for this fleet will appear here.'**
  String get workOrdersEmptyMessage;

  /// No description provided for @workOrdersLoadErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Work orders could not be loaded right now.'**
  String get workOrdersLoadErrorMessage;

  /// Shown on a status badge when work_orders.status is blank or null.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get workOrdersStatusOpenFallback;

  /// Shown in place of work_orders.work_type when it is blank or null.
  ///
  /// In en, this message translates to:
  /// **'General work'**
  String get workOrdersWorkTypeFallback;

  /// No description provided for @workOrderNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New work order'**
  String get workOrderNewTitle;

  /// No description provided for @workOrderAssetLabel.
  ///
  /// In en, this message translates to:
  /// **'Asset'**
  String get workOrderAssetLabel;

  /// No description provided for @workOrderAssetHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. TM514'**
  String get workOrderAssetHint;

  /// No description provided for @workOrderAssetRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Enter the asset before saving.'**
  String get workOrderAssetRequiredMessage;

  /// No description provided for @workOrderWorkTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Work type'**
  String get workOrderWorkTypeLabel;

  /// No description provided for @workOrderPriorityLabel.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get workOrderPriorityLabel;

  /// No description provided for @workOrderDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get workOrderDescriptionLabel;

  /// No description provided for @workOrderDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Anything worth recording'**
  String get workOrderDescriptionHint;

  /// No description provided for @workOrderCreateAction.
  ///
  /// In en, this message translates to:
  /// **'Create work order'**
  String get workOrderCreateAction;

  /// No description provided for @workOrderSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Work order logged. It will sync automatically.'**
  String get workOrderSavedMessage;

  /// No description provided for @workOrderSaveFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Try again.'**
  String get workOrderSaveFailedMessage;

  /// No description provided for @workOrderWorkspaceLoadingMessage.
  ///
  /// In en, this message translates to:
  /// **'Your workspace is still loading. Try again in a moment.'**
  String get workOrderWorkspaceLoadingMessage;

  /// Create-form work type option. The saved value is this exact English word - see work_order_badges.dart's own library comment.
  ///
  /// In en, this message translates to:
  /// **'Tyre Change'**
  String get workOrderWorkTypeTyreChange;

  /// No description provided for @workOrderWorkTypeRepair.
  ///
  /// In en, this message translates to:
  /// **'Repair'**
  String get workOrderWorkTypeRepair;

  /// No description provided for @workOrderWorkTypeRotation.
  ///
  /// In en, this message translates to:
  /// **'Rotation'**
  String get workOrderWorkTypeRotation;

  /// No description provided for @workOrderWorkTypeAlignment.
  ///
  /// In en, this message translates to:
  /// **'Alignment'**
  String get workOrderWorkTypeAlignment;

  /// No description provided for @workOrderWorkTypeInspection.
  ///
  /// In en, this message translates to:
  /// **'Inspection'**
  String get workOrderWorkTypeInspection;

  /// No description provided for @workOrderWorkTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get workOrderWorkTypeOther;

  /// Create-form priority option. The saved value is this exact English word.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get workOrderPriorityLow;

  /// No description provided for @workOrderPriorityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get workOrderPriorityMedium;

  /// No description provided for @workOrderPriorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get workOrderPriorityHigh;

  /// No description provided for @workOrderPriorityCritical.
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get workOrderPriorityCritical;

  /// The advance button's label when the next status is In Progress - names the state it moves the work order to, matching the reference button's own wording.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get workOrderAdvanceToInProgress;

  /// No description provided for @workOrderAdvanceToCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get workOrderAdvanceToCompleted;

  /// Button that moves an in-progress work order to Completed.
  ///
  /// In en, this message translates to:
  /// **'Mark complete'**
  String get workOrderMarkComplete;

  /// No description provided for @workOrderStatusQueuedMessage.
  ///
  /// In en, this message translates to:
  /// **'Status update saved. It will sync automatically.'**
  String get workOrderStatusQueuedMessage;

  /// Detail screen app bar title fallback, used only when the work order carries no asset number.
  ///
  /// In en, this message translates to:
  /// **'Work order'**
  String get workOrderDetailTitle;

  /// No description provided for @workOrderNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Work order not found'**
  String get workOrderNotFoundTitle;

  /// No description provided for @workOrderNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'This work order could not be found, or you no longer have access to it.'**
  String get workOrderNotFoundMessage;

  /// No description provided for @workOrderLoadErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'This work order could not be loaded right now.'**
  String get workOrderLoadErrorMessage;

  /// No description provided for @workOrderFieldWorkOrderNo.
  ///
  /// In en, this message translates to:
  /// **'Work order no.'**
  String get workOrderFieldWorkOrderNo;

  /// No description provided for @workOrderFieldWorkType.
  ///
  /// In en, this message translates to:
  /// **'Work type'**
  String get workOrderFieldWorkType;

  /// No description provided for @workOrderFieldSite.
  ///
  /// In en, this message translates to:
  /// **'Site'**
  String get workOrderFieldSite;

  /// No description provided for @workOrderFieldCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get workOrderFieldCountry;

  /// No description provided for @workOrderFieldOpened.
  ///
  /// In en, this message translates to:
  /// **'Opened'**
  String get workOrderFieldOpened;

  /// No description provided for @workOrderFieldStarted.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get workOrderFieldStarted;

  /// No description provided for @workOrderFieldCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get workOrderFieldCompleted;

  /// No description provided for @workOrderFieldDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get workOrderFieldDescription;

  /// No description provided for @tyreReplaceNavTitle.
  ///
  /// In en, this message translates to:
  /// **'Tyre Replacement'**
  String get tyreReplaceNavTitle;

  /// No description provided for @tyreReplaceWorkspaceLoadingMessage.
  ///
  /// In en, this message translates to:
  /// **'Your workspace is still loading. Try again in a moment.'**
  String get tyreReplaceWorkspaceLoadingMessage;

  /// No description provided for @tyreReplaceAssetLabel.
  ///
  /// In en, this message translates to:
  /// **'Asset'**
  String get tyreReplaceAssetLabel;

  /// No description provided for @tyreReplaceAssetHint.
  ///
  /// In en, this message translates to:
  /// **'Type or scan the asset number'**
  String get tyreReplaceAssetHint;

  /// No description provided for @tyreReplaceMasterFleetNumber.
  ///
  /// In en, this message translates to:
  /// **'Fleet {fleetNo}'**
  String tyreReplaceMasterFleetNumber(String fleetNo);

  /// No description provided for @tyreReplaceSiteLabel.
  ///
  /// In en, this message translates to:
  /// **'Site'**
  String get tyreReplaceSiteLabel;

  /// No description provided for @tyreReplaceSiteHint.
  ///
  /// In en, this message translates to:
  /// **'Where the tyre was replaced'**
  String get tyreReplaceSiteHint;

  /// No description provided for @tyreReplaceSiteHelp.
  ///
  /// In en, this message translates to:
  /// **'Filled in automatically from the fleet record. Change it if this replacement happened at a different site.'**
  String get tyreReplaceSiteHelp;

  /// No description provided for @tyreReplacePositionLabel.
  ///
  /// In en, this message translates to:
  /// **'Position'**
  String get tyreReplacePositionLabel;

  /// No description provided for @tyreReplacePositionHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a position for this vehicle, or type your own below.'**
  String get tyreReplacePositionHint;

  /// No description provided for @tyreReplacePositionInputLabel.
  ///
  /// In en, this message translates to:
  /// **'Position code'**
  String get tyreReplacePositionInputLabel;

  /// No description provided for @tyreReplaceBrandLabel.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get tyreReplaceBrandLabel;

  /// No description provided for @tyreReplaceBrandHint.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get tyreReplaceBrandHint;

  /// No description provided for @tyreReplaceSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get tyreReplaceSizeLabel;

  /// No description provided for @tyreReplaceSizeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 315/80R22.5'**
  String get tyreReplaceSizeHint;

  /// No description provided for @tyreReplaceSerialLabel.
  ///
  /// In en, this message translates to:
  /// **'Serial number'**
  String get tyreReplaceSerialLabel;

  /// No description provided for @tyreReplaceSerialHint.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get tyreReplaceSerialHint;

  /// No description provided for @tyreReplaceCostLabel.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get tyreReplaceCostLabel;

  /// No description provided for @tyreReplaceCostHint.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get tyreReplaceCostHint;

  /// No description provided for @tyreReplaceOdometerLabel.
  ///
  /// In en, this message translates to:
  /// **'Odometer (km)'**
  String get tyreReplaceOdometerLabel;

  /// No description provided for @tyreReplaceOdometerHint.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get tyreReplaceOdometerHint;

  /// No description provided for @tyreReplaceTreadLabel.
  ///
  /// In en, this message translates to:
  /// **'Tread depth (mm)'**
  String get tyreReplaceTreadLabel;

  /// No description provided for @tyreReplaceTreadHint.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get tyreReplaceTreadHint;

  /// No description provided for @tyreReplaceReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason for removal'**
  String get tyreReplaceReasonLabel;

  /// No description provided for @tyreReplaceReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Optional - why the old tyre came off'**
  String get tyreReplaceReasonHint;

  /// No description provided for @tyreReplacePhotosLabel.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get tyreReplacePhotosLabel;

  /// No description provided for @tyreReplaceAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get tyreReplaceAddPhoto;

  /// No description provided for @tyreReplacePhotoCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get tyreReplacePhotoCamera;

  /// No description provided for @tyreReplacePhotoGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get tyreReplacePhotoGallery;

  /// No description provided for @tyreReplaceSaveAction.
  ///
  /// In en, this message translates to:
  /// **'Save Tyre Replacement'**
  String get tyreReplaceSaveAction;

  /// No description provided for @tyreReplaceAssetRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Asset needed'**
  String get tyreReplaceAssetRequiredTitle;

  /// No description provided for @tyreReplaceAssetRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Enter the asset before saving.'**
  String get tyreReplaceAssetRequiredMessage;

  /// No description provided for @tyreReplacePositionRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Position needed'**
  String get tyreReplacePositionRequiredTitle;

  /// No description provided for @tyreReplacePositionRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Choose or type a position before saving.'**
  String get tyreReplacePositionRequiredMessage;

  /// No description provided for @tyreReplaceSavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Tyre replacement saved'**
  String get tyreReplaceSavedTitle;

  /// No description provided for @tyreReplaceSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'It will sync automatically.'**
  String get tyreReplaceSavedMessage;

  /// No description provided for @tyreReplaceAddAnotherAction.
  ///
  /// In en, this message translates to:
  /// **'Add another'**
  String get tyreReplaceAddAnotherAction;

  /// No description provided for @tyreReplaceDoneAction.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get tyreReplaceDoneAction;

  /// No description provided for @tyreReplaceSaveFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not save the tyre replacement'**
  String get tyreReplaceSaveFailedTitle;

  /// No description provided for @tyreReplaceTryAgainFallback.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get tyreReplaceTryAgainFallback;

  /// No description provided for @tyreDiagramModeLayout.
  ///
  /// In en, this message translates to:
  /// **'Layout view'**
  String get tyreDiagramModeLayout;

  /// No description provided for @tyreDiagramModeList.
  ///
  /// In en, this message translates to:
  /// **'List view'**
  String get tyreDiagramModeList;

  /// No description provided for @tyreDiagramStatTotal.
  ///
  /// In en, this message translates to:
  /// **'Total tyres'**
  String get tyreDiagramStatTotal;

  /// No description provided for @tyreDiagramStatOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get tyreDiagramStatOk;

  /// No description provided for @tyreDiagramStatMonitor.
  ///
  /// In en, this message translates to:
  /// **'Monitor'**
  String get tyreDiagramStatMonitor;

  /// No description provided for @tyreDiagramStatCritical.
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get tyreDiagramStatCritical;

  /// Caption under the Total tyres stat tile - how many of the vehicle's wheels have no reading at all.
  ///
  /// In en, this message translates to:
  /// **'{count} not yet recorded'**
  String tyreDiagramStatUnrecordedCaption(int count);

  /// A pressure reading shown in the tyre position list, already formatted by the caller.
  ///
  /// In en, this message translates to:
  /// **'{value} psi'**
  String tyreDiagramListPressureValue(String value);

  /// A tread depth reading shown in the tyre position list, already formatted by the caller.
  ///
  /// In en, this message translates to:
  /// **'{value} mm'**
  String tyreDiagramListTreadValue(String value);

  /// No description provided for @tyreDiagramListNotRecorded.
  ///
  /// In en, this message translates to:
  /// **'Not recorded'**
  String get tyreDiagramListNotRecorded;

  /// No description provided for @tyreDiagramListEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded yet'**
  String get tyreDiagramListEmptyTitle;

  /// No description provided for @tyreDiagramListEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Switch to Layout view and tap a tyre to record its condition.'**
  String get tyreDiagramListEmptyMessage;

  /// No description provided for @tyreDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Tyre detail'**
  String get tyreDetailTitle;

  /// No description provided for @tyreDetailStatTread.
  ///
  /// In en, this message translates to:
  /// **'Tread depth'**
  String get tyreDetailStatTread;

  /// No description provided for @tyreDetailStatPressure.
  ///
  /// In en, this message translates to:
  /// **'Pressure'**
  String get tyreDetailStatPressure;

  /// No description provided for @tyreDetailStatTemperature.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get tyreDetailStatTemperature;

  /// No description provided for @tyreDetailFieldNotRecorded.
  ///
  /// In en, this message translates to:
  /// **'Not recorded'**
  String get tyreDetailFieldNotRecorded;

  /// No description provided for @tyreDetailNotRecordedCaption.
  ///
  /// In en, this message translates to:
  /// **'Not recorded for this inspection'**
  String get tyreDetailNotRecordedCaption;

  /// No description provided for @tyreDetailSectionOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get tyreDetailSectionOverview;

  /// No description provided for @tyreDetailSectionAdditionalInfo.
  ///
  /// In en, this message translates to:
  /// **'Additional info'**
  String get tyreDetailSectionAdditionalInfo;

  /// No description provided for @tyreDetailBrandLabel.
  ///
  /// In en, this message translates to:
  /// **'Brand / pattern'**
  String get tyreDetailBrandLabel;

  /// No description provided for @tyreDetailSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get tyreDetailSizeLabel;

  /// No description provided for @tyreDetailInstalledKmLabel.
  ///
  /// In en, this message translates to:
  /// **'Installed at'**
  String get tyreDetailInstalledKmLabel;

  /// No description provided for @tyreDetailRunningKmLabel.
  ///
  /// In en, this message translates to:
  /// **'Running distance'**
  String get tyreDetailRunningKmLabel;

  /// No description provided for @tyreDetailAssetLabel.
  ///
  /// In en, this message translates to:
  /// **'Asset'**
  String get tyreDetailAssetLabel;

  /// No description provided for @tyreDetailSiteLabel.
  ///
  /// In en, this message translates to:
  /// **'Site'**
  String get tyreDetailSiteLabel;

  /// No description provided for @tyreDetailTakeActionButton.
  ///
  /// In en, this message translates to:
  /// **'Take action'**
  String get tyreDetailTakeActionButton;

  /// No description provided for @tyreDetailAddDetailsButton.
  ///
  /// In en, this message translates to:
  /// **'Add details'**
  String get tyreDetailAddDetailsButton;

  /// No description provided for @tyreDetailEditDetailsButton.
  ///
  /// In en, this message translates to:
  /// **'Edit details'**
  String get tyreDetailEditDetailsButton;

  /// No description provided for @tyreDetailRemainingKmLabel.
  ///
  /// In en, this message translates to:
  /// **'Remaining life'**
  String get tyreDetailRemainingKmLabel;

  /// No description provided for @tyreDetailRemainingKmCaption.
  ///
  /// In en, this message translates to:
  /// **'Fleet life projection'**
  String get tyreDetailRemainingKmCaption;

  /// No description provided for @tyreDetailRemainingKmUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No measured life projection'**
  String get tyreDetailRemainingKmUnavailable;

  /// No description provided for @tyreDetailNoEvidenceMessage.
  ///
  /// In en, this message translates to:
  /// **'Nobody has recorded anything for this wheel yet.'**
  String get tyreDetailNoEvidenceMessage;

  /// No description provided for @takeActionTitle.
  ///
  /// In en, this message translates to:
  /// **'Take action'**
  String get takeActionTitle;

  /// No description provided for @takeActionReplaceTyre.
  ///
  /// In en, this message translates to:
  /// **'Replace tyre'**
  String get takeActionReplaceTyre;

  /// No description provided for @takeActionReplaceTyreSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Record the new tyre fitted to this wheel'**
  String get takeActionReplaceTyreSubtitle;

  /// No description provided for @takeActionReportDefect.
  ///
  /// In en, this message translates to:
  /// **'Repair (Puncture / Damage)'**
  String get takeActionReportDefect;

  /// No description provided for @takeActionReportDefectSubtitle.
  ///
  /// In en, this message translates to:
  /// **'File a repair job for this tyre'**
  String get takeActionReportDefectSubtitle;

  /// No description provided for @takeActionAdjustReading.
  ///
  /// In en, this message translates to:
  /// **'Adjust reading'**
  String get takeActionAdjustReading;

  /// No description provided for @takeActionAdjustReadingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Update pressure, tread depth or condition'**
  String get takeActionAdjustReadingSubtitle;

  /// No description provided for @takeActionAdjustReadingUnavailableCaption.
  ///
  /// In en, this message translates to:
  /// **'Only available while filling in this inspection'**
  String get takeActionAdjustReadingUnavailableCaption;

  /// No description provided for @takeActionRotateTyre.
  ///
  /// In en, this message translates to:
  /// **'Rotate tyre'**
  String get takeActionRotateTyre;

  /// No description provided for @takeActionRemoveTyre.
  ///
  /// In en, this message translates to:
  /// **'Remove tyre'**
  String get takeActionRemoveTyre;

  /// No description provided for @takeActionSendToRetread.
  ///
  /// In en, this message translates to:
  /// **'Send to retread'**
  String get takeActionSendToRetread;

  /// No description provided for @takeActionMarkAsSpare.
  ///
  /// In en, this message translates to:
  /// **'Mark as spare'**
  String get takeActionMarkAsSpare;

  /// No description provided for @takeActionComingSoonCaption.
  ///
  /// In en, this message translates to:
  /// **'Not available in this build yet'**
  String get takeActionComingSoonCaption;

  /// No description provided for @reportDefectTitle.
  ///
  /// In en, this message translates to:
  /// **'Report a defect'**
  String get reportDefectTitle;

  /// No description provided for @reportDefectTitleFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get reportDefectTitleFieldLabel;

  /// No description provided for @reportDefectTitleFieldHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Puncture on outer rear tyre'**
  String get reportDefectTitleFieldHint;

  /// No description provided for @reportDefectDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get reportDefectDescriptionLabel;

  /// No description provided for @reportDefectDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'What is wrong with this tyre?'**
  String get reportDefectDescriptionHint;

  /// No description provided for @reportDefectDamageReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Damage reason'**
  String get reportDefectDamageReasonLabel;

  /// No description provided for @reportDefectDamageReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get reportDefectDamageReasonHint;

  /// No description provided for @reportDefectPriorityLabel.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get reportDefectPriorityLabel;

  /// No description provided for @reportDefectSubmitAction.
  ///
  /// In en, this message translates to:
  /// **'Submit repair request'**
  String get reportDefectSubmitAction;

  /// No description provided for @reportDefectTitleRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Title needed'**
  String get reportDefectTitleRequiredTitle;

  /// No description provided for @reportDefectTitleRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Add a short title before saving.'**
  String get reportDefectTitleRequiredMessage;

  /// No description provided for @reportDefectSavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Repair request saved'**
  String get reportDefectSavedTitle;

  /// No description provided for @reportDefectSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'It will sync automatically.'**
  String get reportDefectSavedMessage;

  /// No description provided for @reportDefectSaveFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not save the repair request'**
  String get reportDefectSaveFailedTitle;

  /// No description provided for @damageReasonPuncture.
  ///
  /// In en, this message translates to:
  /// **'Puncture'**
  String get damageReasonPuncture;

  /// No description provided for @damageReasonSidewall.
  ///
  /// In en, this message translates to:
  /// **'Sidewall damage'**
  String get damageReasonSidewall;

  /// No description provided for @damageReasonTreadWear.
  ///
  /// In en, this message translates to:
  /// **'Tread wear'**
  String get damageReasonTreadWear;

  /// No description provided for @damageReasonBlowout.
  ///
  /// In en, this message translates to:
  /// **'Blowout'**
  String get damageReasonBlowout;

  /// No description provided for @damageReasonImpact.
  ///
  /// In en, this message translates to:
  /// **'Impact damage'**
  String get damageReasonImpact;

  /// No description provided for @damageReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get damageReasonOther;

  /// No description provided for @globalSearchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get globalSearchTitle;

  /// No description provided for @globalSearchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Find an asset, tyre, work order or inspection'**
  String get globalSearchSubtitle;

  /// No description provided for @globalSearchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Asset, registration, chassis, fleet no, serial, work order...'**
  String get globalSearchPlaceholder;

  /// No description provided for @globalSearchHelp.
  ///
  /// In en, this message translates to:
  /// **'Matches asset number, registration, chassis number, fleet number, tyre serial, work order number or inspection reference.'**
  String get globalSearchHelp;

  /// No description provided for @globalSearchSearching.
  ///
  /// In en, this message translates to:
  /// **'Searching...'**
  String get globalSearchSearching;

  /// No description provided for @globalSearchIdleTitle.
  ///
  /// In en, this message translates to:
  /// **'Search across your fleet'**
  String get globalSearchIdleTitle;

  /// No description provided for @globalSearchIdleMessage.
  ///
  /// In en, this message translates to:
  /// **'Type an asset number, registration, chassis number, fleet number, tyre serial, work order number or inspection reference to search everything at once.'**
  String get globalSearchIdleMessage;

  /// No description provided for @globalSearchEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No matches found'**
  String get globalSearchEmptyTitle;

  /// No description provided for @globalSearchEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Nothing matched that term across assets, tyres, work orders or inspections. Check the spelling and try again.'**
  String get globalSearchEmptyMessage;

  /// No description provided for @globalSearchRecentSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get globalSearchRecentSectionTitle;

  /// Total row count across every matched identifier type.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No results} =1{1 result} other{{count} results}}'**
  String globalSearchResultsCount(int count);

  /// No description provided for @globalSearchSectionAssets.
  ///
  /// In en, this message translates to:
  /// **'Assets'**
  String get globalSearchSectionAssets;

  /// No description provided for @globalSearchSectionTyres.
  ///
  /// In en, this message translates to:
  /// **'Tyres'**
  String get globalSearchSectionTyres;

  /// No description provided for @globalSearchSectionWorkOrders.
  ///
  /// In en, this message translates to:
  /// **'Work orders'**
  String get globalSearchSectionWorkOrders;

  /// No description provided for @globalSearchSectionInspections.
  ///
  /// In en, this message translates to:
  /// **'Inspections'**
  String get globalSearchSectionInspections;

  /// Shown when one of the four identifier-type lookups failed while at least one other succeeded - see GlobalSearchState.failedSources.
  ///
  /// In en, this message translates to:
  /// **'Some results could not be checked right now. Pull to refresh or try again.'**
  String get globalSearchSourceFailedNotice;

  /// Small line under the app name on the sign-in screen.
  ///
  /// In en, this message translates to:
  /// **'Inspector App'**
  String get loginAppSubtitle;

  /// Footer line at the bottom of the sign-in screen.
  ///
  /// In en, this message translates to:
  /// **'Fleet · Workshop · Inspections · Tyres · Safety'**
  String get loginTagline;

  /// No description provided for @loginCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get loginCardTitle;

  /// No description provided for @loginCardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use your email, username, or Employee ID'**
  String get loginCardSubtitle;

  /// No description provided for @loginIdentifierLabel.
  ///
  /// In en, this message translates to:
  /// **'Employee ID or email'**
  String get loginIdentifierLabel;

  /// No description provided for @loginIdentifierPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter email, username, or ID'**
  String get loginIdentifierPlaceholder;

  /// No description provided for @loginPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPasswordLabel;

  /// No description provided for @loginPasswordPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter password'**
  String get loginPasswordPlaceholder;

  /// Icon-button tooltip that reveals the typed password.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get loginShowPassword;

  /// Icon-button tooltip that masks the typed password again.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get loginHidePassword;

  /// Client-side validation before a sign-in attempt is even sent.
  ///
  /// In en, this message translates to:
  /// **'Please enter your login and password.'**
  String get loginErrorRequired;

  /// SignInLocked - the server-enforced account lockout (system_config.max_login_attempts) refused this attempt outright, without checking the credentials just supplied.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{Too many failed attempts. Try again in 1 minute.} other{Too many failed attempts. Try again in {minutes} minutes.}}'**
  String loginErrorLocked(int minutes);

  /// Generic product description on every country-specific login screen. PMV is the product's established operational acronym.
  ///
  /// In en, this message translates to:
  /// **'One platform for every PMV asset'**
  String get loginOperationsTitle;

  /// No description provided for @loginWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginWelcomeTitle;

  /// No description provided for @loginWelcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Access your assigned fleet, workshop and field tasks'**
  String get loginWelcomeSubtitle;

  /// No description provided for @loginSelectCountryTitle.
  ///
  /// In en, this message translates to:
  /// **'Select your country'**
  String get loginSelectCountryTitle;

  /// No description provided for @loginSelectCountrySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the country for your assigned operations.'**
  String get loginSelectCountrySubtitle;

  /// No description provided for @loginChangeCountryAction.
  ///
  /// In en, this message translates to:
  /// **'Change country'**
  String get loginChangeCountryAction;

  /// No description provided for @loginCountrySaudiArabia.
  ///
  /// In en, this message translates to:
  /// **'Saudi Arabia'**
  String get loginCountrySaudiArabia;

  /// No description provided for @loginCountryUnitedArabEmirates.
  ///
  /// In en, this message translates to:
  /// **'United Arab Emirates'**
  String get loginCountryUnitedArabEmirates;

  /// No description provided for @loginCountryEgypt.
  ///
  /// In en, this message translates to:
  /// **'Egypt'**
  String get loginCountryEgypt;

  /// Accessibility label for the control that opens the country selector.
  ///
  /// In en, this message translates to:
  /// **'Country selector'**
  String get loginCountrySelectorSemantics;

  /// Accessibility value announced for the currently selected login country.
  ///
  /// In en, this message translates to:
  /// **'Selected country: {country}'**
  String loginSelectedCountrySemantics(String country);

  /// Concise capability label on the login screen; it names the fleet and asset registers without implying any live count.
  ///
  /// In en, this message translates to:
  /// **'Fleet & assets'**
  String get loginScopeFleetAssets;

  /// Concise capability label on the login screen.
  ///
  /// In en, this message translates to:
  /// **'Inspections & checklists'**
  String get loginScopeInspectionsChecklists;

  /// Concise capability label on the login screen.
  ///
  /// In en, this message translates to:
  /// **'Maintenance & workshop'**
  String get loginScopeMaintenanceWorkshop;

  /// Complete copy catalogue for the security and help controls on the latest login composition.
  ///
  /// In en, this message translates to:
  /// **'secure=Secure company workspace · %country%~forgot=Forgot password?~access=Need access? Contact your administrator~or=or~biometric=Use device biometrics~authorized=Sign in with the account your company gave you~audited=Activity is audited~version=Version %version%~biometricReason=Confirm your identity to sign in to Tyre Pulse~biometricUnavailable=Device biometrics are unavailable or not enrolled.~biometricLocked=Device biometrics are temporarily locked. Use your password.~biometricFailed=Device verification could not be completed.~credentialsRequired=Enter your email or employee ID and password before using device biometrics.~helpTitle=Sign-in help~forgotHelp=Password resets are managed by your Tyre Pulse administrator. Contact your administrator to restore access.~accessHelp=Your Tyre Pulse administrator manages mobile access and account approval.'**
  String get loginSecurityCopyCatalog;

  /// No description provided for @profileNavTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileNavTitle;

  /// No description provided for @profileRoleLabel.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get profileRoleLabel;

  /// Shown on the profile screen only when profiles.is_super_admin is true.
  ///
  /// In en, this message translates to:
  /// **'Platform administrator'**
  String get profileSuperAdminBadge;

  /// No description provided for @accidentReportCaptureSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Private evidence capture'**
  String get accidentReportCaptureSubtitle;

  /// No description provided for @accidentSubmitUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Submission is unavailable until the protected sync pipeline guarantees every private evidence photo is uploaded before the accident row. Captured photos remain on this device.'**
  String get accidentSubmitUnavailable;

  /// No description provided for @accidentOverviewAppBarTitle.
  ///
  /// In en, this message translates to:
  /// **'Accident'**
  String get accidentOverviewAppBarTitle;

  /// No description provided for @accidentCaseAppBarTitle.
  ///
  /// In en, this message translates to:
  /// **'Case Details'**
  String get accidentCaseAppBarTitle;

  /// No description provided for @accidentViewCaseDetailsAction.
  ///
  /// In en, this message translates to:
  /// **'View Case Details'**
  String get accidentViewCaseDetailsAction;

  /// No description provided for @accidentUpdateCaseAction.
  ///
  /// In en, this message translates to:
  /// **'Update Case'**
  String get accidentUpdateCaseAction;

  /// No description provided for @accidentReportedOnLabel.
  ///
  /// In en, this message translates to:
  /// **'Reported on'**
  String get accidentReportedOnLabel;

  /// No description provided for @accidentProgressSection.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get accidentProgressSection;

  /// No description provided for @accidentDueDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Due Date'**
  String get accidentDueDateLabel;

  /// No description provided for @accidentCaseInfoSection.
  ///
  /// In en, this message translates to:
  /// **'Case Info'**
  String get accidentCaseInfoSection;

  /// No description provided for @accidentCaseAssetLabel.
  ///
  /// In en, this message translates to:
  /// **'Asset'**
  String get accidentCaseAssetLabel;

  /// No description provided for @accidentCaseLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get accidentCaseLocationLabel;

  /// No description provided for @accidentCaseReportedByLabel.
  ///
  /// In en, this message translates to:
  /// **'Reported By'**
  String get accidentCaseReportedByLabel;

  /// No description provided for @tasksCopyCatalog.
  ///
  /// In en, this message translates to:
  /// **'title=My Work~today=Today~assignedTab=Assigned~dueToday=Due today~inProgress=In Progress~completed=Completed~urgent=Urgent~upcoming=Upcoming~open=open~emptyTitle=No tasks~emptyMessage=No work matches this view.~loadError=My work could not be loaded right now.~due=Due~assigned=Assigned to~unassigned=Unassigned~normal=Normal~overdue=Overdue~details=Task details~description=Description~site=Site~asset=Asset~priority=Priority~status=Status~view=View~reportIssue=Report an issue~retry=Retry~wfTitle=Company assignments~wfLoadError=Could not load assigned work.~wfEmpty=No company assignments recorded.~wfOffline=Offline cached assignments. Status changes require a connection.~wfSiteUnspecified=Site unspecified~wfAcknowledge=Acknowledge~wfStart=Start~wfSubmit=Submit~wfRefresh=Refresh~wfRejected=The server did not accept this update. The assignment may have moved on or been closed. Refresh to see its current status.~wfConflict=This assignment changed or is no longer yours. Refresh and try again.~wfDenied=You are not allowed to change this assignment.~wfNetwork=No connection. The update was not sent. Try again when you are online.~wfS_assigned=Assigned~wfS_acknowledged=Acknowledged~wfS_in_progress=In progress~wfS_blocked=Blocked~wfS_submitted=Submitted~wfS_verified=Verified~wfS_cancelled=Cancelled~wfP_low=Low~wfP_normal=Normal~wfP_high=High~wfP_critical=Critical'**
  String get tasksCopyCatalog;

  /// No description provided for @alertsCopyCatalog.
  ///
  /// In en, this message translates to:
  /// **'title=Tyre Alerts~all=All~critical=Critical~warnings=Warnings~info=Info~flagged=flagged~criticalCount=critical~emptyTitle=No active alerts~emptyFilter=No alerts match this filter.~loadError=Could not load alerts. Pull down to retry.~unknownAsset=Unknown asset~pressureLow=Tyre pressure is low~treadLow=Tread depth is low~position=Position~serial=Serial~tread=Tread~retry=Retry~acknowledge=Acknowledge~ackTitle=Acknowledge alert~ackBody=Mark this alert as reviewed? It will be removed from the list.~ackFailed=Could not acknowledge. Please try again.~cancel=Cancel'**
  String get alertsCopyCatalog;

  /// No description provided for @alertsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Pressure and tread alerts appear here as soon as one is raised.'**
  String get alertsEmptyMessage;

  /// No description provided for @notificationInboxCopyCatalog.
  ///
  /// In en, this message translates to:
  /// **'title=Notifications~markAll=Mark all read~fallbackTitle=Notification~emptyTitle=You\'re all caught up~emptyBody=Assignments, approvals and operational updates will appear here.~loadFailed=Could not load notifications. Pull down to retry.~markFailed=Could not mark this notification as read.~markAllFailed=Could not mark all notifications as read.~justNow=Just now~minutesAgo=%count%m ago~hoursAgo=%count%h ago~daysAgo=%count%d ago~messageUnavailable=This message is no longer available or was not sent to your account.'**
  String get notificationInboxCopyCatalog;

  /// No description provided for @reportIssueCopyCatalog.
  ///
  /// In en, this message translates to:
  /// **'title=Report an issue~problem=What is wrong?~problemHint=Briefly describe the issue~priority=Priority~low=Low~medium=Medium~high=High~critical=Critical~site=Site~siteHint=Where the issue was found~asset=Asset~assetHint=Asset number~due=Due in~noDate=No date~threeDays=3 days~oneWeek=1 week~twoWeeks=2 weeks~details=Description~detailsHint=Add symptoms, exact location and any immediate action taken~photos=Evidence~optional=(optional)~addPhoto=Add photo~camera=Camera~gallery=From gallery~photoFailed=The photo could not be added.~submit=Submit issue~titleRequired=Enter what is wrong before saving.~workspaceUnavailable=Your workspace is still loading. Try again in a moment.~savedTitle=Issue saved~savedBody=The issue is in My Work and will sync automatically.~stay=Stay here~viewTasks=View My Work~saveFailed=The issue could not be saved. Try again.~category=Issue category~mechanical=Mechanical~electrical=Electrical~hydraulic=Hydraulic~tyre=Tyre~body=Body~washing=Washing~safety=Safety~other=Other~operation=Can the asset operate safely?~yes=Yes~restricted=Restricted~no=No~restriction=Operating restriction~saveDraft=Save draft~draftSaved=Draft saved~createWorkOrder=Create work order after supervisor review~notifyTeam=Will notify Fleet Supervisor and Workshop team'**
  String get reportIssueCopyCatalog;

  /// No description provided for @rcaCopyCatalog.
  ///
  /// In en, this message translates to:
  /// **'title=Root Cause Analysis~records=records~newRecord=New RCA~none=No RCA records~noneBody=Completed root-cause records will appear here.~unknown=Unknown asset~asset=Asset~serial=Tyre serial~brand=Brand~site=Site~km=Kilometres at failure~factors=Contributing factors~rootCause=Root cause~photos=Evidence photos~photo=Photo~addPhoto=Add photo~camera=Camera~gallery=Gallery~photoFailed=The photo could not be added.~save=Save RCA~missingCause=Enter the root cause before saving.~invalidKm=Enter a valid kilometre reading.~loadFailed=The RCA records could not be loaded.~saveFailed=The RCA could not be saved. Try again.'**
  String get rcaCopyCatalog;

  /// No description provided for @pmCopyCatalog.
  ///
  /// In en, this message translates to:
  /// **'title=Maintenance Control Center~subtitle=Control today\'s maintenance workload~createWorkOrder=Create work order~pmDue=PM due~priorityQueue=Priority work queue~viewAll=View all~allWorkOrders=View all work orders~quickAccess=Quick access~workOrders=Work orders~workOrdersHint=Create & manage~pmSchedule=PM schedule~pmScheduleHint=Plan & track PM~inspections=Inspections~inspectionsHint=Check & report~parts=Parts~partsHint=Stock & requests~tyres=Tyres~tyresHint=Records, rotation & replacements~overdue=Overdue~dueSoon=Due soon~active=Active plans~due=Due now~all=All plans~empty=No maintenance plans~emptyDue=No preventive maintenance is due in the next 14 days.~emptyAll=No active preventive maintenance plans are available.~plan=Maintenance plan~daysOverdue=days overdue~daysLeft=days left~noDate=No due date~record=Record service~meter=Meter reading~performedBy=Performed by~workshop=Workshop~partsCost=Parts cost~labourCost=Labour cost~outcome=Outcome~findings=Findings~completed=Completed~partial=Partially completed~deferred=Deferred~failed=Failed~save=Save service~invalidNumber=Enter valid numeric values.~loadFailed=The maintenance plans could not be loaded.~saveFailed=The service record could not be saved. Try again.~openBreakdowns=Open breakdowns~activeWorkOrders=Active work orders~breakdown=Breakdown~workOrder=Work order~dueToday=Due today~since=Since~opened=Opened~queueEmpty=Nothing needs attention~woLoadFailed=Open work orders could not be loaded.~retry=Retry~countFailed=This count could not be loaded. Tap to retry.~saveMeterBelow=The meter reading is lower than the last recorded reading. Check it and try again.~saveNotAllowed=Your account cannot record a service on this plan (it needs the Admin, Manager or Director role in the plan\'s workspace).'**
  String get pmCopyCatalog;

  /// No description provided for @stockCountCopyCatalog.
  ///
  /// In en, this message translates to:
  /// **'title=Stock Count~items=Items~reorder=Need reorder~notToday=Not counted~search=Search description or site~all=All~low=Low stock~stale=Not counted today~empty=No stock items~emptyBody=No stock records match these filters.~count=Count~stockItem=Stock item~physicalCount=Physical count~reason=Reason (optional)~cancel=Cancel~save=Save count~invalid=Enter a count of zero or more.~offlineSaved=Count saved offline and queued for sync.~saveFailed=The stock count could not be saved.~loadFailed=Stock records could not be loaded.~Critical=Critical~Low=Low~OK=OK~onHand=on hand~add=Add stock~addTitle=Add stock~size=Tyre size~description=Description (optional)~site=Location (site)~quantity=Quantity~minLevel=Minimum level~criticalLevel=Critical level~sizeRequired=Enter a tyre size for this stock.~siteRequired=Enter a location (site) for this stock.~addFailed=Could not add stock. Please try again.~increase=Increase~decrease=Decrease~myCounts=My counts~transfers=Transfers~needsApproval=A count difference needs approval. Use Count to record what is on the shelf; an approver posts the change.~countNote=Your count is recorded for review. The stock balance changes only when an approver posts the difference.~countRecorded=Count recorded for review.~countSavedOnPhone=Count saved on this phone. It is sent when the connection is back.~countNoPlace=This stock line has no store or country, so the count cannot be recorded.~countNeedsConnection=The first count in this store needs a connection to open a count session.~countRefused=The count was not accepted:~matches=Matches~notMatch=Doesn\'t match~matchesRecorded=Recorded: the shelf matches the system.~matchesSavedOnPhone=Saved on this phone: the shelf matches the system. It is sent when the connection is back.~genuineQuestion=Is the part genuine?~genuine=Genuine~notGenuine=Not genuine~genuineNote=Note on the part (optional)~countedToday=Counted today~bin=Bin~code=Code~offlineShowingLast=Offline - showing last loaded data~refreshFailedShowingLast=Could not refresh - showing last loaded data~movementsOffline=Movements cannot load while offline. They show when the connection is back.~refreshing=Refreshing~aftermarket=Aftermarket~unchecked=Unchecked~countedItem=Counted:~undo=Undo~countUndone=Count removed. Nothing was sent.~undoTooLate=Already sent, so it stays for review.~markMatches=Mark as matches~searchCodes=Search item, tyre size, serial or barcode~clearSearch=Clear search~scanCode=Scan a barcode or serial~lookingUpCode=Looking up serials and barcodes...~codeLookupOffline=Serial and barcode search needs a connection. Showing text matches only.~noCodeMatch=No stock line matches this search, tyre size, serial or barcode.~addNote=New stock is recorded for approval. The stock balance changes only after a reviewer identifies the item and an approver posts the quantity.~addRecorded=Recorded for approval. A reviewer identifies the item, then an approver posts the quantity to stock.~addSavedOnPhone=Saved on this phone for approval. It is sent when the connection is back.~addNoCountry=Pick one country before adding stock; a store belongs to one country.~addRefused=The new stock line was not accepted:'**
  String get stockCountCopyCatalog;

  /// No description provided for @storeItemCopyCatalog.
  ///
  /// In en, this message translates to:
  /// **'title=Store item~addPhoto=Add photo~camera=Take photo~gallery=Choose from photos~noPhoto=No photo yet~photoAdded=Photo added. Everyone in the company can see it.~photoNeedsConnection=Needs a connection. The photo was not saved; try again when online.~photoFailed=The photo could not be added.~photoUnavailable=Could not load photo~companySku=Company SKU~itemCode=ERP code~brand=Brand~noBrand=No brand recorded~category=Category~pendingApproval=Pending approval~verified=Verified~notLinked=Not in the company catalogue yet~notLinkedBody=Part numbers, barcodes and photos are shared through the company catalogue. Propose this item and a reviewer links it.~propose=Propose to catalogue~proposeTitle=Propose to the company catalogue~proposeSent=Sent for review. A reviewer adds it to the catalogue and links this item.~description=Description~whereItIs=Where it is~bin=Bin~noBin=No bin recorded~total=Total~reserved=Reserved~available=Available~onHand=On hand~condition=Condition~partNumbers=Part numbers~noPartNumbers=No part numbers yet~addPartNumber=Add part number~partNumber=Part number~manufacturer=Manufacturer (optional)~partNumberSent=Part number sent for approval. Once approved everyone in the company sees it.~barcodes=Barcodes and other numbers~noBarcodes=No barcodes yet~addBarcode=Add barcode~barcode=Barcode or number~numberType=Type~typeBarcode=Barcode~typeOem=OEM part number~typeAlternative=Other number~scan=Scan~barcodeSent=Sent for approval. It is added once a reviewer approves it.~setBrand=Correct brand~brandSent=Brand change sent for approval.~reason=Reason~reasonRequired=Give a short reason (at least 3 letters).~searchBrand=Search brands~newBrand=Add new brand~newBrandName=New brand name~brandRequired=Pick or type a brand.~partNumberRequired=Type the part number.~valueRequired=Type the number.~descriptionRequired=Type a description.~send=Send~cancel=Cancel~needsConnection=Needs a connection. Nothing was sent; try again when online.~failed=Not sent:~moveBin=Move to another bin~pendingChanges=Waiting for approval~recent=Recent movements~loadFailed=Could not load this item.~brandsFailed=Could not load the brand list. You can still type a new brand.~defaultReason=Added from the store~unit=Unit~levelsReceive=Levels and receive stock~incoming=On order and on the way~incomingNone=Nothing on order or on the way.~incomingOffline=No connection. Orders and transfers show when you are back online.~incomingFailed=Orders and transfers could not be loaded.~retry=Retry~onOrder=On order~onTheWay=On the way~nextArrival=Next expected~ordered=Ordered~expected=Expected~overdue=Late~noExpectedDate=No expected date recorded~dispatched=Sent~noExpectedArrival=No expected arrival recorded~fromTo=%a to %b~fitsVehicle=Fits vehicle~neededAt=Needed at'**
  String get storeItemCopyCatalog;

  /// No description provided for @calendarCopyCatalog.
  ///
  /// In en, this message translates to:
  /// **'title=Today\'s field plan~scheduled=scheduled~overdue=Overdue~today=Due today~week=This week~later=Later~inspection=Inspection~maintenance=Maintenance~task=Corrective task~empty=Nothing scheduled~emptyBody=Upcoming inspections, maintenance and corrective tasks will appear here.~loadFailed=The schedule could not be loaded.'**
  String get calendarCopyCatalog;

  /// No description provided for @managementCopyCatalog.
  ///
  /// In en, this message translates to:
  /// **'overviewTitle=Fleet Overview~analyticsTitle=Fleet Analytics~reportsTitle=Financial report~reportsSubtitle=Live executive cost and performance~teamTitle=Team~last=Last~days=days~days30=30 days~days90=90 days~year1=1 year~allSites=All sites~tyres=Tyres~vehicles=Vehicles~critical=Critical~openActions=Open actions~highRisk=High risk~inspections30=Inspections (last 30 days)~tyreSpend=Tyre spend~risk=Risk distribution~sites=Top sites~brands=Top brands~analyticsFailed=Analytics could not be loaded.~reportsFailed=Report data could not be loaded.~reportUnavailable=Live report unavailable~reportUnavailableBody=The authoritative server snapshot is not available. No figures were fabricated.~retry=Retry~generated=Generated~costPerformance=Cost and performance~fleet=Fleet~tyre_spend=Tyre spend~accidents=Accidents~open_accidents=Open accidents~claims_claimed=Claims submitted~claims_recovered=Claims recovered~inspections=Inspections~work_orders_open=Open work orders~tyre_cost=Tyre cost~maintenance_cost=Maintenance cost~total_cost=Total cost~km=Kilometres~engine_hours=Engine hours~m3=Production m3~cost_per_km=Cost per km~cost_per_hour=Cost per hour~cost_per_m3=Cost per m3~tyre_cpk=Tyre CPK~severity=Accident severity~accidents_by_site=Accidents by site~tyres_by_site=Tyres by site~claim_status=Claim status~members=members~manage=Manage team~active=Active~pending=Pending~teamSearch=Search name, role or site~noMembers=No team members~trySearch=Try a different search.~teamFailed=The team directory could not be loaded.'**
  String get managementCopyCatalog;

  /// No description provided for @profileSignOutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get profileSignOutConfirmTitle;

  /// Reassures the field worker that signing out does not touch the offline command queue or any draft - see AuthController.signOut's own library comment for exactly what it does and does not clear.
  ///
  /// In en, this message translates to:
  /// **'You will need to sign in again to continue working. Anything already saved on this device stays saved.'**
  String get profileSignOutConfirmMessage;

  /// No description provided for @accidentCopyCatalog.
  ///
  /// In en, this message translates to:
  /// **'loadFailed=The accident record could not be loaded. Try again.~notRecorded=Not recorded~dashboardTitle=Accident command centre~dashboardSubtitle=Live register • permission-scoped~reportAction=Report accident~reportShort=Report~loadingRegister=Loading accident register…~dashboardEyebrow=Accident register~dashboardHeroTitle=Every case, one accountable trail~dashboardHeroMessage=Fleet, insurance, workshop, QC, handover and recovery remain visible without invented KPIs.~searchHint=Search asset, reference, site or location~allCases=All cases~reportedByMe=Reported by me~anyStatus=Any status~open=Open~closed=Closed~noMatches=No matching cases~noMatchesMessage=Change the filters or create a new accident report.~loadMore=Load more cases~loading=Loading…~detailTitle=Accident detail~loadingFacts=Loading case facts…~notFound=Accident not found~notFoundMessage=This record is outside your access scope or no longer exists.~openFlow=Open accountable case flow~incidentFacts=Incident facts~incidentFactsHint=Reporter evidence and vehicle identity~liability=Liability & payment~liabilityHint=Who was at fault, liable and expected to pay~insurance=Insurance & recovery~insuranceHint=Claim and recovery remain distinct from closure~workshopRelease=Workshop & release~workshopReleaseHint=Assessment, repair, QC and vehicle return~closure=Closure controls~closureHint=Legacy approval and modern case status remain separate~vehicleType=Vehicle type~plate=Plate / fleet number~type=Accident type~severity=Severity~reporter=Reporter~evidenceFiles=Evidence files~description=Description~damage=Damage~fault=Fault status~responsible=Responsible party~liable=Liable party~payer=Payer~insurer=Insurer~policy=Policy~claimNo=Claim number~claimStatus=Claim status~claimed=Claimed amount~approved=Approved amount~recoveryStatus=Recovery status~recovered=Recovered amount~repairType=Repair type~workshop=Workshop~repairCost=Repair cost~expectedRelease=Expected release~actualRelease=Actual release~nextAction=Next action~workflowStage=Workflow stage~caseStatus=Case status~closureRequest=Closure request~closureLevel=Closure level~caseTitle=Case accountability~caseId=Case ID~incidentDateLabel=Incident date~damageMapTitle=Damage map~damageMapHint=Tap a zone to mark damage~damageMapZonesLabel=zone(s) marked~damageMapNoneMarked=No zones marked yet~damageViewFront=Front~damageViewRear=Rear~damageViewLeft=Left side~damageViewRight=Right side~damageViewTop=Top~zoneFrontBumper=Front bumper~zoneHood=Hood~zoneWindshield=Windshield~zoneLeftHeadlight=Left headlight~zoneRightHeadlight=Right headlight~zoneRearBumper=Rear bumper~zoneTailgate=Tailgate~zoneRearWindshield=Rear glass~zoneLeftTailLight=Left tail light~zoneRightTailLight=Right tail light~zoneFrontFender=Front fender~zoneFrontDoor=Front door~zoneRearDoor=Rear door~zoneRearFender=Rear fender~zoneMirror=Side mirror~zoneRoof=Roof~damageMarkSeverityLabel=Severity~damageMarkNoteLabel=Note (optional)~damageMarkSave=Save mark~damageMarkRemove=Remove mark~loadingWorkstreams=Loading case workstreams…~caseNotFound=Case not found~caseNotFoundMessage=This accident is outside your permission scope or no longer exists.~endToEnd=End-to-end case flow~notActivated=Case workflow not activated~notActivatedMessage=The incident exists, but the workstream model is not provisioned. No progress was inferred.~noWorkstreams=No workstreams assigned~noWorkstreamsMessage=The case model is available, but this accident has no routed workstreams yet.~timeline=Accountable timeline~timelineHint=Read-only truth from the case workstream ledger~boundary=Control boundary~boundaryHint=Actions are intentionally not fabricated~boundaryMessage=Insurance, assessment, repair, QC, handover, closure and recovery decisions require verified server actions. This view offers no unsafe direct edits.~done=Done~inProgress=In progress~pending=Pending~notRequired=Not required~reason=Reason~wsIncident=Incident & evidence~wsFleet=Fleet validation~wsLiability=Liability & safety~wsInsurance=Insurance claim~wsAssessment=Workshop assessment~wsRepair=Repair execution~wsQc=Workshop QC~wsHandover=Vehicle handover~wsFinance=Recovery & finance~wsCorrective=Corrective actions~selectAsset=Select fleet asset~changeAsset=Change fleet asset~assetSearch=Asset, fleet number, plate or model~unrecordedAsset=Unrecorded asset~photoFailed=The evidence photo could not be saved. Try again.~workspaceLoading=Your workspace is still loading. Try again.~required=Asset, site, description and at least one evidence photo are required.~fieldsDropped=The report could not preserve every field. Nothing was presented as submitted.~saveFailed=The report could not be saved on this device. Try again.~saved=Report saved~savedTitle=Accident report saved safely~savedMessage=The report and evidence are in the device sync queue and will upload under the active workspace.~backRegister=Back to accident register~reportTitle=Report an accident~reportSubtitle=Offline-safe evidence capture~firstResponse=First response~captureFacts=Capture facts at the scene~captureFactsMessage=Select the asset first so PMV master data can fill its site and identity. At least one evidence photo is mandatory.~assetLocation=1. Asset & location~assetLocationHint=Fleet master is authoritative when available~fleetUnavailable=Fleet lookup is unavailable. Manual entry remains available.~assetNo=Asset number~site=Site~exactLocation=Exact incident location~classification=2. Classification~classificationHint=Initial field classification can be reviewed later~minor=Minor~moderate=Moderate~severe=Severe~fatal=Fatal~collision=Collision~rollover=Rollover~propertyDamage=Property damage~other=Other~whatHappened=What happened?~notes=Immediate notes~evidence=3. Evidence~evidenceAttached=evidence photo(s) attached • minimum 1~camera=Camera~gallery=Gallery~evidencePhoto=Evidence photo~removePhoto=Remove photo~saveReport=Save accident report'**
  String get accidentCopyCatalog;

  /// No description provided for @washEvidenceTitle.
  ///
  /// In en, this message translates to:
  /// **'Checklist and chemicals'**
  String get washEvidenceTitle;

  /// No description provided for @washEnteredByLabel.
  ///
  /// In en, this message translates to:
  /// **'Entered by'**
  String get washEnteredByLabel;

  /// No description provided for @washChemicalUseLabel.
  ///
  /// In en, this message translates to:
  /// **'Chemicals used'**
  String get washChemicalUseLabel;

  /// No description provided for @washNotRecorded.
  ///
  /// In en, this message translates to:
  /// **'Not recorded'**
  String get washNotRecorded;

  /// No description provided for @washNoChemical.
  ///
  /// In en, this message translates to:
  /// **'No chemical used'**
  String get washNoChemical;

  /// No description provided for @washChemicalUsed.
  ///
  /// In en, this message translates to:
  /// **'Chemical used'**
  String get washChemicalUsed;

  /// No description provided for @washProductName.
  ///
  /// In en, this message translates to:
  /// **'Product name'**
  String get washProductName;

  /// No description provided for @washManufacturer.
  ///
  /// In en, this message translates to:
  /// **'Manufacturer'**
  String get washManufacturer;

  /// No description provided for @washQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity and unit'**
  String get washQuantity;

  /// No description provided for @washDilution.
  ///
  /// In en, this message translates to:
  /// **'Dilution used (per product label)'**
  String get washDilution;

  /// No description provided for @washAddProduct.
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get washAddProduct;

  /// No description provided for @washRemoveProduct.
  ///
  /// In en, this message translates to:
  /// **'Remove product'**
  String get washRemoveProduct;

  /// No description provided for @washChecklistTitle.
  ///
  /// In en, this message translates to:
  /// **'Wash checklist'**
  String get washChecklistTitle;

  /// No description provided for @washCheckExterior.
  ///
  /// In en, this message translates to:
  /// **'Exterior surfaces'**
  String get washCheckExterior;

  /// No description provided for @washCheckGlass.
  ///
  /// In en, this message translates to:
  /// **'Windows, mirrors and lights'**
  String get washCheckGlass;

  /// No description provided for @washCheckWheels.
  ///
  /// In en, this message translates to:
  /// **'Wheels and wheel arches'**
  String get washCheckWheels;

  /// No description provided for @washCheckCab.
  ///
  /// In en, this message translates to:
  /// **'Cab interior'**
  String get washCheckCab;

  /// No description provided for @washCheckRinse.
  ///
  /// In en, this message translates to:
  /// **'Final rinse and visible residue'**
  String get washCheckRinse;

  /// No description provided for @washNotChecked.
  ///
  /// In en, this message translates to:
  /// **'Not checked'**
  String get washNotChecked;

  /// No description provided for @washChecked.
  ///
  /// In en, this message translates to:
  /// **'Checked'**
  String get washChecked;

  /// No description provided for @washIssueFound.
  ///
  /// In en, this message translates to:
  /// **'Issue found'**
  String get washIssueFound;

  /// No description provided for @washNotApplicable.
  ///
  /// In en, this message translates to:
  /// **'Not applicable'**
  String get washNotApplicable;

  /// No description provided for @washEvidenceRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter product names and describe any checklist issues.'**
  String get washEvidenceRequired;

  /// No description provided for @washViewRecord.
  ///
  /// In en, this message translates to:
  /// **'View wash record'**
  String get washViewRecord;

  /// No description provided for @washReceivedAt.
  ///
  /// In en, this message translates to:
  /// **'Received at'**
  String get washReceivedAt;

  /// No description provided for @washSearchHistory.
  ///
  /// In en, this message translates to:
  /// **'Search vehicle, person or site'**
  String get washSearchHistory;

  /// No description provided for @washMyEntries.
  ///
  /// In en, this message translates to:
  /// **'My entries'**
  String get washMyEntries;

  /// No description provided for @washAllEntries.
  ///
  /// In en, this message translates to:
  /// **'All entries'**
  String get washAllEntries;

  /// No description provided for @washSavedOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Saved on this device. Upload status is available in Sync.'**
  String get washSavedOnDevice;

  /// No description provided for @washHistoryLimit.
  ///
  /// In en, this message translates to:
  /// **'History is too large to load completely. Use the web report.'**
  String get washHistoryLimit;

  /// No description provided for @workshopCopyCatalog.
  ///
  /// In en, this message translates to:
  /// **'title=My Jobs~onDuty=On duty~offDuty=Off duty~checkIn=Check In~checkOut=Check Out~checkInHint=Check in for your shift before recording work.~myJobs=My jobs~emptyTitle=No open jobs~emptyMessage=No open job is assigned to you right now.~loadError=Your jobs could not be loaded right now.~selectJobTitle=Select a job~selectJobMsg=Pick one of your jobs first.~checkInFirstTitle=Check in first~selectTaskTitle=Select a task~selectTaskMsg=Pick the task you are working on first.~tasks=Tasks~confirmTitle=Complete task?~confirmMsg=This records the task as complete and sends it for inspection.~cancel=Cancel~noteHint=Add a note (optional)~record=Record~queued=Saved on this device. It will sync automatically.~saveFailed=The activity could not be saved on this device. Try again.~todayTitle=My productivity today~productive=Productive~blocked=Blocked~unassigned=Unassigned~breakTime=Break~completed=Tasks completed~due=Due~ok=OK~a_start_job=Start Job~a_pause_job=Pause Job~a_resume_job=Resume Job~a_complete_task=Complete Task~a_request_parts=Request Parts~a_request_assistance=Request Assistance~a_waiting_approval=Waiting for Approval~a_waiting_vehicle=Waiting for Vehicle~a_waiting_tools=Waiting for Tools~a_start_break=Start Break~a_end_break=End Break~a_report_problem=Report Problem~s_working=Working~s_available=Available~s_waiting_parts=Waiting for Parts~s_waiting_approval=Waiting for Approval~s_waiting_tools=Waiting for Tools~s_waiting_vehicle=Waiting for Vehicle~s_on_break=On Break~s_training=Training~s_awaiting_inspection=Awaiting Inspection~s_off_duty=Off Duty~s_absent=Absent~photoLabel=Photo (optional)~takePhoto=Camera~pickPhoto=Gallery~removePhoto=Remove photo~photoLimit=Up to 3 photos~photoNotAttached=Recorded. The photo could not be attached without a connection.~c_whatDone=What was done~c_parts=Parts used~c_meters=Meter readings~c_km=Odometer (km)~c_hours=Hour meter~c_before=Before photos (optional)~c_after=After photos~c_signature=Your signature~returned=Returned by supervisor~waitingApproval=Waiting for supervisor approval~notAccepted=Not accepted:~c_queued=Saved on this phone. It is sent to the supervisor as soon as there is signal.~c_stateQueued=Queued on this phone~c_stateFailed=Failed, not sent~c_stateSynced=Sent, waiting for supervisor approval~jc_title=Jobs to check~jc_tabToCheck=To check~jc_tabReturned=Returned~jc_emptyToCheck=No finished job is waiting for you.~jc_emptyReturned=No returned job.~jc_loadError=The jobs could not be loaded.~jc_extra=Extra evidence~jc_waiting=Waiting for you~jc_by=Finished by~jc_returnReason=Returned because:~jc_noParts=No parts recorded~jc_noMeters=No meter reading~jc_photoUnavailable=Photo not available~jc_pass=Pass and close~jc_return=Return the job~jc_returnTitle=Why is it returned?~jc_returnHint=Tell them what still needs fixing~jc_returnSend=Return the job~jc_passed=Job passed and closed.~jc_returnedOk=Job returned. The data desk will reassign it.~jc_decideError=This could not be saved. Try again.~jc_signature=Technician\'s signature'**
  String get workshopCopyCatalog;

  /// Home section heading for the work the signed-in user has today.
  ///
  /// In en, this message translates to:
  /// **'Today\'s work'**
  String get homeTodaysWork;

  /// Tag on a Home work card for an item waiting for the user's signature.
  ///
  /// In en, this message translates to:
  /// **'Awaiting signature'**
  String get homeAwaitingSignatureTag;

  /// Home work card title for an inspection draft that can be resumed.
  ///
  /// In en, this message translates to:
  /// **'Resume inspection'**
  String get homeResumeInspection;

  /// Home work card title when a recorded tyre issue needs follow-up.
  ///
  /// In en, this message translates to:
  /// **'Tyre issue needs attention'**
  String get homeTyreIssueNeedsAttention;

  /// Profile section header for the user's role, country and site access.
  ///
  /// In en, this message translates to:
  /// **'Workspace'**
  String get profileSectionWorkspace;

  /// Label beside the employee ID on the profile identity header.
  ///
  /// In en, this message translates to:
  /// **'Employee ID'**
  String get profileEmployeeIdLabel;

  /// Profile settings row label that opens the language picker.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get profileLanguageLabel;

  /// Profile section header for language and theme settings.
  ///
  /// In en, this message translates to:
  /// **'Language & display'**
  String get profileSectionDisplay;

  /// Profile settings row label that opens the theme picker.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get profileThemeLabel;

  /// Theme picker option: light theme.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get profileThemeLight;

  /// Theme picker option: dark theme.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get profileThemeDark;

  /// Theme picker option: follow the device theme.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get profileThemeSystem;

  /// Profile section header for the offline queue status.
  ///
  /// In en, this message translates to:
  /// **'Offline & data'**
  String get profileSectionOffline;

  /// Shown under Sign out while work is still queued: signing out does not delete it.
  ///
  /// In en, this message translates to:
  /// **'Unsynced drafts remain safely on this device'**
  String get profileUnsyncedFooter;

  /// Login hero headline over the country artwork.
  ///
  /// In en, this message translates to:
  /// **'Complete PMV Operations'**
  String get loginHeroTitle;

  /// Subtitle under the login welcome title.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your assigned operations'**
  String get loginSignInSubtitle;

  /// Vehicle detail primary action that starts an inspection for this vehicle.
  ///
  /// In en, this message translates to:
  /// **'Inspect now'**
  String get vehiclesInspectNow;

  /// Inspection tyre stepper: go to the previous tyre position.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get inspectionPreviousTyre;

  /// Inspection tyre stepper: go to the next tyre position.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get inspectionNextTyre;

  /// Heading of the inspection progress card.
  ///
  /// In en, this message translates to:
  /// **'Inspection progress'**
  String get inspectionProgressTitle;

  /// Inspection completion percentage.
  ///
  /// In en, this message translates to:
  /// **'{percent}% complete'**
  String inspectionPercentComplete(int percent);

  /// Axle heading in the inspection tyre layout.
  ///
  /// In en, this message translates to:
  /// **'Axle {number}'**
  String inspectionAxleNumber(int number);

  /// Label for the tyre count in the inspection progress card.
  ///
  /// In en, this message translates to:
  /// **'Tyres'**
  String get inspectionTyresLabel;

  /// New Inspection asset picker: full-width button that opens the scanner to pick an asset by its code.
  ///
  /// In en, this message translates to:
  /// **'Scan asset'**
  String get inspectionScanAssetButton;

  /// New Inspection asset picker: heading on the card showing the asset chosen for this inspection.
  ///
  /// In en, this message translates to:
  /// **'Selected asset'**
  String get inspectionSelectedAssetTitle;

  /// Shown under Sign out when the offline queue count could not be read: unknown is treated as possibly unsynced work, never as all synced.
  ///
  /// In en, this message translates to:
  /// **'Pending sync could not be checked. Unsynced work may still be on this device'**
  String get profileSyncUnknownFooter;

  /// Home: heading of the strip listing the assets the signed-in user inspected most recently, each with the worst tyre condition that inspection recorded.
  ///
  /// In en, this message translates to:
  /// **'Your recent inspections'**
  String get homeRecentInspectionsTitle;

  /// Home recent-inspection card: status when that inspection recorded no tyre condition with evidence.
  ///
  /// In en, this message translates to:
  /// **'Not checked'**
  String get homeAssetNotChecked;

  /// Home Today's work: shown when no work source (drafts, tyre alerts, sign-offs) applies to the signed-in role, so 'nothing needs you' cannot be claimed.
  ///
  /// In en, this message translates to:
  /// **'Nothing to check for your role'**
  String get homeNothingForRoleTitle;

  /// Take Action: Rotate tyre row subtitle
  ///
  /// In en, this message translates to:
  /// **'Record that this tyre was moved to another position'**
  String get tyreActionRotateSubtitle;

  /// Rotate sheet: read-only current position field
  ///
  /// In en, this message translates to:
  /// **'Current position'**
  String get tyreActionRotateFromLabel;

  /// Rotate sheet: destination position field
  ///
  /// In en, this message translates to:
  /// **'New position'**
  String get tyreActionRotateToLabel;

  /// Rotate sheet: destination position hint
  ///
  /// In en, this message translates to:
  /// **'For example RHF1'**
  String get tyreActionRotateToHint;

  /// Rotate sheet: notes field
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get tyreActionRotateNotesLabel;

  /// Rotate sheet: notes hint
  ///
  /// In en, this message translates to:
  /// **'Anything the next fitter should know'**
  String get tyreActionRotateNotesHint;

  /// Rotate sheet: helper stating the write is online only
  ///
  /// In en, this message translates to:
  /// **'Needs a connection. Rotations are saved straight to the server.'**
  String get tyreActionRotateOnlineNote;

  /// Rotate sheet: submit button
  ///
  /// In en, this message translates to:
  /// **'Record rotation'**
  String get tyreActionRotateSubmit;

  /// Rotate sheet: validation dialog title
  ///
  /// In en, this message translates to:
  /// **'New position needed'**
  String get tyreActionRotateToRequiredTitle;

  /// Rotate sheet: destination missing
  ///
  /// In en, this message translates to:
  /// **'Enter the position this tyre was moved to.'**
  String get tyreActionRotateToRequiredMessage;

  /// Rotate sheet: destination equals current position
  ///
  /// In en, this message translates to:
  /// **'The new position must be different from the current one.'**
  String get tyreActionRotateSamePositionMessage;

  /// Rotate sheet: success dialog title
  ///
  /// In en, this message translates to:
  /// **'Rotation recorded'**
  String get tyreActionRotateSavedTitle;

  /// Rotate sheet: success message, states the register is not rewritten
  ///
  /// In en, this message translates to:
  /// **'The rotation is saved in this tyre\'s service history. It does not change the position shown in the tyre register.'**
  String get tyreActionRotateSavedMessage;

  /// Rotate sheet: failure dialog title
  ///
  /// In en, this message translates to:
  /// **'Rotation not saved'**
  String get tyreActionRotateFailedTitle;

  /// Rotate sheet: network failure, honest not-saved message
  ///
  /// In en, this message translates to:
  /// **'No connection. Rotations are saved online only, so this one was not recorded. Try again when you are connected.'**
  String get tyreActionRotateOfflineMessage;

  /// Rotate sheet: generic failure message
  ///
  /// In en, this message translates to:
  /// **'The rotation could not be saved. Try again.'**
  String get tyreActionRotateFailedMessage;

  /// Driver workspace: display name for a workflow action, fine resolution, review decision, fine status, response status or linked record type. Keys are the server tokens; an unknown token renders empty and the app falls back to the token itself.
  ///
  /// In en, this message translates to:
  /// **'{term, select, create_driver{Add verified driver} link_account{Link login account} assign_team{Assign team and vehicle} create_fine{Issue traffic fine} link_record{Link work record} respond_fine{Review and sign} review_fine{Review response / payment} correct_fine{Correct fine} reassign_fine{Reassign fine} direct_payment{I will pay directly} already_paid{Already paid} dispute{Dispute / incorrect assignment} company_recovery{Request company payment / recovery} instalments{Request instalments} approve{Approve request} return{Return to driver} payment{Record verified payment} cancel{Cancel fine} reopen{Reopen} open{Open} settled{Settled} cancelled{Cancelled} awaiting_response{Awaiting response} submitted{Response submitted} returned{Returned to driver} approved{Approved} driver_documents{Driver documents} driver_training{Driver training} driver_coaching{Driver coaching} driver_safety_events{Driver safety events} driver_expenses{Driver expenses} tyre_records{Tyre records} accidents{Accidents} wo_tasks{Work order tasks} checklist_submissions{Checklist submissions} odometer_logs{Odometer readings} wash_records{Wash records} other{}}'**
  String driverWsTerm(String term);

  /// Driver workspace: label for a column of a linked work record. Unknown columns render empty and the app shows the column name.
  ///
  /// In en, this message translates to:
  /// **'{field, select, country{Country} site{Site} asset_no{Asset number} driver_name{Driver name} title{Title} doc_type{Document type} doc_number{Document number} expiry_date{Expiry date} course_name{Course name} result{Result} completed_date{Completed date} coaching_status{Coaching status} period{Period} event_type{Event type} severity{Severity} event_at{Event time} category{Category} amount{Amount} currency{Currency} expense_date{Expense date} status{Status} incident_date{Incident date} accident_type{Accident type} due_date{Due date} created_at{Created at} reading_date{Reading date} odometer_km{Odometer (km)} wash_date{Wash date} template_name{Checklist name} approval_status{Approval status} brand{Brand} serial_no{Serial number} issue_date{Issue date} qty{Quantity} cost_per_tyre{Cost per tyre} other{}}'**
  String driverWsRecordField(String field);

  /// Driver workspace: kind of evidence attached to a fine.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, payment{Payment receipt} supporting{Supporting photo} notice{Official notice} other{}}'**
  String driverWsEvidenceKind(String kind);

  /// Driver workspace: title.
  ///
  /// In en, this message translates to:
  /// **'Driver workspace'**
  String get driverWsTitle;

  /// Driver workspace: Profile entry subtitle.
  ///
  /// In en, this message translates to:
  /// **'My fines, team assignments and verified work'**
  String get driverWsEntrySubtitle;

  /// Driver workspace: load failure.
  ///
  /// In en, this message translates to:
  /// **'Workspace unavailable. Check connection, account linking and access, then refresh.'**
  String get driverWsLoadError;

  /// Driver workspace: refresh tooltip.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get driverWsRefresh;

  /// Driver workspace: no session.
  ///
  /// In en, this message translates to:
  /// **'Sign in to view your workspace.'**
  String get driverWsSignInRequired;

  /// Driver workspace: offline notice.
  ///
  /// In en, this message translates to:
  /// **'Offline cached view. Connect and refresh before responding or reviewing.'**
  String get driverWsOfflineNotice;

  /// Driver workspace: truncated view notice.
  ///
  /// In en, this message translates to:
  /// **'This view is incomplete because it reached the record limit. Export is disabled.'**
  String get driverWsTruncatedNotice;

  /// Driver workspace: driver search label.
  ///
  /// In en, this message translates to:
  /// **'Search drivers'**
  String get driverWsSearchDrivers;

  /// Driver workspace: empty driver list.
  ///
  /// In en, this message translates to:
  /// **'No linked driver or assigned team is available. Ask an authorized manager to verify your account and assignment.'**
  String get driverWsNoDrivers;

  /// Driver workspace: share statement button.
  ///
  /// In en, this message translates to:
  /// **'Share fine statement PDF'**
  String get driverWsSharePdf;

  /// Driver workspace: PDF share failure.
  ///
  /// In en, this message translates to:
  /// **'Report could not be shared. Try again.'**
  String get driverWsReportShareError;

  /// Driver workspace: section heading.
  ///
  /// In en, this message translates to:
  /// **'Traffic fines'**
  String get driverWsTrafficFines;

  /// Driver workspace: no fines.
  ///
  /// In en, this message translates to:
  /// **'No fines recorded.'**
  String get driverWsNoFines;

  /// Driver workspace: section heading.
  ///
  /// In en, this message translates to:
  /// **'Team and vehicle assignment history'**
  String get driverWsAssignmentHistory;

  /// Driver workspace: no assignments.
  ///
  /// In en, this message translates to:
  /// **'No assignment recorded.'**
  String get driverWsNoAssignment;

  /// Driver workspace: current assignment tag.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get driverWsAssignmentCurrent;

  /// Driver workspace: previous assignment tag.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get driverWsAssignmentPrevious;

  /// Driver workspace: assignment without vehicle.
  ///
  /// In en, this message translates to:
  /// **'No vehicle'**
  String get driverWsNoVehicle;

  /// Driver workspace: no supervisor or manager.
  ///
  /// In en, this message translates to:
  /// **'Not assigned'**
  String get driverWsNotAssigned;

  /// Driver workspace: open-ended assignment end.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get driverWsPresent;

  /// Driver workspace: section heading.
  ///
  /// In en, this message translates to:
  /// **'Assigned work'**
  String get driverWsAssignedWork;

  /// Driver workspace: missing value.
  ///
  /// In en, this message translates to:
  /// **'Not supplied'**
  String get driverWsNotSupplied;

  /// Driver workspace: section heading.
  ///
  /// In en, this message translates to:
  /// **'Verified work and driver records'**
  String get driverWsVerifiedRecords;

  /// Driver workspace: records notice.
  ///
  /// In en, this message translates to:
  /// **'Unmatched historical records require identity review before they appear here.'**
  String get driverWsUnmatchedNotice;

  /// Driver workspace: deleted linked record.
  ///
  /// In en, this message translates to:
  /// **'Record no longer available'**
  String get driverWsRecordUnavailable;

  /// Driver workspace: section heading.
  ///
  /// In en, this message translates to:
  /// **'Activity history'**
  String get driverWsActivityHistory;

  /// Driver workspace: event with no actor name.
  ///
  /// In en, this message translates to:
  /// **'Recorded user'**
  String get driverWsRecordedUser;

  /// Driver workspace: photo upload failure.
  ///
  /// In en, this message translates to:
  /// **'Photo could not be attached. Your local photo has not been deleted.'**
  String get driverWsPhotoError;

  /// Driver workspace: driver response button.
  ///
  /// In en, this message translates to:
  /// **'Acknowledge and respond'**
  String get driverWsAcknowledgeRespond;

  /// Driver workspace: staff review button.
  ///
  /// In en, this message translates to:
  /// **'Review / record payment'**
  String get driverWsReviewPayment;

  /// Driver workspace: evidence open failure.
  ///
  /// In en, this message translates to:
  /// **'Evidence could not be opened.'**
  String get driverWsEvidenceOpenError;

  /// Driver workspace: attach button.
  ///
  /// In en, this message translates to:
  /// **'Attach receipt photo'**
  String get driverWsAttachReceipt;

  /// Driver workspace: attach button.
  ///
  /// In en, this message translates to:
  /// **'Attach supporting photo'**
  String get driverWsAttachSupporting;

  /// Driver workspace: attach button.
  ///
  /// In en, this message translates to:
  /// **'Attach official notice photo'**
  String get driverWsAttachNotice;

  /// Driver workspace: signature load failure.
  ///
  /// In en, this message translates to:
  /// **'Signature unavailable.'**
  String get driverWsSignatureUnavailable;

  /// Driver workspace: view signature.
  ///
  /// In en, this message translates to:
  /// **'View signed acknowledgment'**
  String get driverWsViewSignature;

  /// Driver workspace: signature render failure.
  ///
  /// In en, this message translates to:
  /// **'Signature could not be displayed.'**
  String get driverWsSignatureDisplayError;

  /// Driver workspace: signed receipt statement, version receipt-v1. The wording is a recorded legal statement: do not change it without a new statement_version.
  ///
  /// In en, this message translates to:
  /// **'I acknowledge receipt and review of this notice and submit the response shown above. Receipt does not mean admission of responsibility. A payment or recovery request does not authorize an automatic payment or payroll deduction.'**
  String get driverWsReceiptStatement;

  /// Driver workspace: draft read failure.
  ///
  /// In en, this message translates to:
  /// **'Saved draft could not be read. Nothing has been overwritten.'**
  String get driverWsDraftReadError;

  /// Driver workspace: submit failure.
  ///
  /// In en, this message translates to:
  /// **'Could not submit. Check the required fields and connection. Refresh if the notice changed.'**
  String get driverWsSubmitError;

  /// Driver workspace: form notice.
  ///
  /// In en, this message translates to:
  /// **'Submission requires a connection so the current notice and your access can be checked.'**
  String get driverWsConnectionRequired;

  /// Driver workspace: draft saved.
  ///
  /// In en, this message translates to:
  /// **'Draft saved. It has not been submitted.'**
  String get driverWsDraftSaved;

  /// Driver workspace: draft save failure.
  ///
  /// In en, this message translates to:
  /// **'Draft could not be saved.'**
  String get driverWsDraftSaveError;

  /// Driver workspace: save draft button.
  ///
  /// In en, this message translates to:
  /// **'Save draft on this device'**
  String get driverWsSaveDraft;

  /// Driver workspace: review disclaimer.
  ///
  /// In en, this message translates to:
  /// **'Approval records the reviewed arrangement. It does not execute payment or payroll deduction. Record only verified payments.'**
  String get driverWsReviewDisclaimer;

  /// Driver workspace: submit in progress.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get driverWsSaving;

  /// Driver workspace: submit button.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get driverWsSubmit;

  /// Driver workspace: validation.
  ///
  /// In en, this message translates to:
  /// **'Choose a resolution.'**
  String get driverWsErrResolution;

  /// Driver workspace: validation.
  ///
  /// In en, this message translates to:
  /// **'Explain your request, including the proposed arrangement.'**
  String get driverWsErrExplanation;

  /// Driver workspace: validation.
  ///
  /// In en, this message translates to:
  /// **'Enter your payment reference.'**
  String get driverWsErrPaymentReference;

  /// Driver workspace: validation.
  ///
  /// In en, this message translates to:
  /// **'Choose your proposed payment date.'**
  String get driverWsErrProposedDate;

  /// Driver workspace: validation.
  ///
  /// In en, this message translates to:
  /// **'Review the statement and sign before submitting.'**
  String get driverWsErrSignature;

  /// Driver workspace: picker load failure.
  ///
  /// In en, this message translates to:
  /// **'Options unavailable. Try again.'**
  String get driverWsOptionsError;

  /// Driver workspace: picker search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get driverWsSearch;

  /// Driver workspace: picker clear.
  ///
  /// In en, this message translates to:
  /// **'None / clear selection'**
  String get driverWsClearSelection;

  /// Driver workspace: picker paging.
  ///
  /// In en, this message translates to:
  /// **'Previous options'**
  String get driverWsPreviousOptions;

  /// Driver workspace: picker paging.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get driverWsMoreOptions;

  /// Driver workspace: form field.
  ///
  /// In en, this message translates to:
  /// **'Employee ID'**
  String get driverWsFieldEmployeeId;

  /// Driver workspace: form field.
  ///
  /// In en, this message translates to:
  /// **'Driver name'**
  String get driverWsFieldDriverName;

  /// Driver workspace: form field.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get driverWsFieldCountry;

  /// Driver workspace: form field.
  ///
  /// In en, this message translates to:
  /// **'Site'**
  String get driverWsFieldSite;

  /// Driver workspace: form field.
  ///
  /// In en, this message translates to:
  /// **'Login account (none removes link)'**
  String get driverWsFieldLoginAccount;

  /// Driver workspace: form field.
  ///
  /// In en, this message translates to:
  /// **'Identity verification / reason'**
  String get driverWsFieldIdentityReason;

  /// Driver workspace: form field.
  ///
  /// In en, this message translates to:
  /// **'Supervisor'**
  String get driverWsFieldSupervisor;

  /// Driver workspace: form field.
  ///
  /// In en, this message translates to:
  /// **'Manager'**
  String get driverWsFieldManager;

  /// Driver workspace: form field.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get driverWsFieldVehicle;

  /// Driver workspace: form field.
  ///
  /// In en, this message translates to:
  /// **'Assignment reason'**
  String get driverWsFieldAssignmentReason;

  /// Driver workspace: form field.
  ///
  /// In en, this message translates to:
  /// **'Issuing authority'**
  String get driverWsFieldAuthority;

  /// Driver workspace: form field.
  ///
  /// In en, this message translates to:
  /// **'Notice reference'**
  String get driverWsFieldNoticeReference;

  /// Driver workspace: form field.
  ///
  /// In en, this message translates to:
  /// **'Incident date and time (YYYY-MM-DDTHH:mm)'**
  String get driverWsFieldIncidentAt;

  /// Driver workspace: form field.
  ///
  /// In en, this message translates to:
  /// **'Due date (YYYY-MM-DD)'**
  String get driverWsFieldDueDate;

  /// Driver workspace: form field.
  ///
  /// In en, this message translates to:
  /// **'Fine amount'**
  String get driverWsFieldAmount;

  /// Driver workspace: form field.
  ///
  /// In en, this message translates to:
  /// **'Currency code'**
  String get driverWsFieldCurrency;

  /// Driver workspace: form field.
  ///
  /// In en, this message translates to:
  /// **'Notice details'**
  String get driverWsFieldNoticeDetails;

  /// Driver workspace: form field.
  ///
  /// In en, this message translates to:
  /// **'Evidence confirming driver assignment'**
  String get driverWsFieldAssignmentEvidence;

  /// Driver workspace: form field.
  ///
  /// In en, this message translates to:
  /// **'Record type'**
  String get driverWsFieldRecordType;

  /// Driver workspace: form field.
  ///
  /// In en, this message translates to:
  /// **'Existing record'**
  String get driverWsFieldExistingRecord;

  /// Driver workspace: form field.
  ///
  /// In en, this message translates to:
  /// **'How driver identity was verified'**
  String get driverWsFieldIdentityMethod;

  /// Driver workspace: form field.
  ///
  /// In en, this message translates to:
  /// **'Preferred resolution'**
  String get driverWsFieldResolution;

  /// Driver workspace: form field.
  ///
  /// In en, this message translates to:
  /// **'Explanation / proposed arrangement'**
  String get driverWsFieldExplanation;

  /// Driver workspace: form field.
  ///
  /// In en, this message translates to:
  /// **'Payment reference (if paid)'**
  String get driverWsFieldPaymentReference;

  /// Driver workspace: form field.
  ///
  /// In en, this message translates to:
  /// **'Proposed payment date (YYYY-MM-DD)'**
  String get driverWsFieldProposedDate;

  /// Driver workspace: form field.
  ///
  /// In en, this message translates to:
  /// **'Decision'**
  String get driverWsFieldDecision;

  /// Driver workspace: form field.
  ///
  /// In en, this message translates to:
  /// **'Review reason / approved arrangement'**
  String get driverWsFieldReviewReason;

  /// Driver workspace: form field.
  ///
  /// In en, this message translates to:
  /// **'Verified payment reference'**
  String get driverWsFieldVerifiedReference;

  /// Driver workspace: form field.
  ///
  /// In en, this message translates to:
  /// **'Verified payment amount'**
  String get driverWsFieldVerifiedAmount;

  /// Driver workspace: statement PDF column.
  ///
  /// In en, this message translates to:
  /// **'Notice'**
  String get driverWsPdfColNotice;

  /// Driver workspace: statement PDF column.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get driverWsPdfColCurrency;

  /// Driver workspace: statement PDF column.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get driverWsPdfColAmount;

  /// Driver workspace: statement PDF column.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get driverWsPdfColPaid;

  /// Driver workspace: statement PDF column.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get driverWsPdfColStatus;

  /// Driver workspace: statement PDF column.
  ///
  /// In en, this message translates to:
  /// **'Response'**
  String get driverWsPdfColResponse;

  /// Driver workspace: driver list row subtitle.
  ///
  /// In en, this message translates to:
  /// **'{site} · {open} open fines · {awaiting} awaiting response'**
  String driverWsDriverSubtitle(String site, String open, String awaiting);

  /// Driver workspace: outstanding balance line.
  ///
  /// In en, this message translates to:
  /// **'Outstanding: {amount} {currency}'**
  String driverWsOutstanding(String amount, String currency);

  /// Driver workspace: assignment card.
  ///
  /// In en, this message translates to:
  /// **'Supervisor: {name}'**
  String driverWsSupervisorLine(String name);

  /// Driver workspace: assignment card.
  ///
  /// In en, this message translates to:
  /// **'Manager: {name}'**
  String driverWsManagerLine(String name);

  /// Driver workspace: assignment period.
  ///
  /// In en, this message translates to:
  /// **'{start} to {end}'**
  String driverWsAssignmentPeriod(String start, String end);

  /// Driver workspace: fine assignment evidence.
  ///
  /// In en, this message translates to:
  /// **'Assignment: {reason}'**
  String driverWsAssignmentLine(String reason);

  /// Driver workspace: fine due and paid line.
  ///
  /// In en, this message translates to:
  /// **'Due: {due} · Paid: {paid}'**
  String driverWsDueLine(String due, String paid);

  /// Driver workspace: statement PDF heading.
  ///
  /// In en, this message translates to:
  /// **'Driver statement: {name}'**
  String driverWsPdfTitle(String name);

  /// Driver workspace: statement PDF line.
  ///
  /// In en, this message translates to:
  /// **'Employee ID: {id}'**
  String driverWsPdfEmployeeId(String id);

  /// Vehicle class name for a five-view reference board.
  ///
  /// In en, this message translates to:
  /// **'Transit mixer'**
  String get vehicleClassTransitMixer;

  /// Vehicle class name for a five-view reference board.
  ///
  /// In en, this message translates to:
  /// **'Concrete pump'**
  String get vehicleClassConcretePump;

  /// Vehicle class name for a five-view reference board.
  ///
  /// In en, this message translates to:
  /// **'Truck-mounted line pump'**
  String get vehicleClassLinePump;

  /// Vehicle class name for a five-view reference board.
  ///
  /// In en, this message translates to:
  /// **'Staff bus'**
  String get vehicleClassStaffBus;

  /// Vehicle class name for a five-view reference board.
  ///
  /// In en, this message translates to:
  /// **'Staff van'**
  String get vehicleClassStaffVan;

  /// Vehicle class name for a five-view reference board.
  ///
  /// In en, this message translates to:
  /// **'Double-cab pickup'**
  String get vehicleClassDoubleCabPickup;

  /// Vehicle class name for a five-view reference board.
  ///
  /// In en, this message translates to:
  /// **'Wheel loader'**
  String get vehicleClassWheelLoader;

  /// Vehicle class name for a five-view reference board.
  ///
  /// In en, this message translates to:
  /// **'Skid-steer loader'**
  String get vehicleClassSkidSteerLoader;

  /// Vehicle class name for a five-view reference board.
  ///
  /// In en, this message translates to:
  /// **'Towable concrete pump'**
  String get vehicleClassTowablePump;

  /// Vehicle class name for a five-view reference board.
  ///
  /// In en, this message translates to:
  /// **'Stationary concrete pump'**
  String get vehicleClassStationaryPump;

  /// Vehicle class name for a five-view reference board.
  ///
  /// In en, this message translates to:
  /// **'Enclosed generator'**
  String get vehicleClassGenerator;

  /// Vehicle class name for a five-view reference board.
  ///
  /// In en, this message translates to:
  /// **'Industrial chiller'**
  String get vehicleClassChiller;

  /// Vehicle class name for a five-view reference board.
  ///
  /// In en, this message translates to:
  /// **'Industrial water chiller'**
  String get vehicleClassWaterChiller;

  /// Vehicle class name for a five-view reference board.
  ///
  /// In en, this message translates to:
  /// **'Concrete batching plant'**
  String get vehicleClassBatchingPlant;

  /// Vehicle class name for a five-view reference board.
  ///
  /// In en, this message translates to:
  /// **'Freestanding placing boom'**
  String get vehicleClassPlacingBoom;

  /// Vehicle class name with axle count.
  ///
  /// In en, this message translates to:
  /// **'Concrete pump · {axles} axle'**
  String vehicleClassConcretePumpAxles(int axles);

  /// Vehicle class name with axle count.
  ///
  /// In en, this message translates to:
  /// **'Truck-mounted line pump · {axles} axle'**
  String vehicleClassLinePumpAxles(int axles);

  /// Scanner: camera failed to start for a reason other than permission.
  ///
  /// In en, this message translates to:
  /// **'The camera could not start'**
  String get scannerCameraStartFailedTitle;

  /// Scanner: camera start failure explanation.
  ///
  /// In en, this message translates to:
  /// **'Another app may be using it, or it stopped unexpectedly. Try again, or type the code below.'**
  String get scannerCameraStartFailedMessage;

  /// Management overview: per-site section heading.
  ///
  /// In en, this message translates to:
  /// **'Sites at a glance'**
  String get managementOverviewSiteRollup;

  /// Management overview: empty per-site rollup.
  ///
  /// In en, this message translates to:
  /// **'No site has recorded tyres in this period.'**
  String get managementOverviewSiteRollupEmpty;

  /// Management overview: risk share tile.
  ///
  /// In en, this message translates to:
  /// **'Tyres at high or critical risk'**
  String get managementOverviewAtRiskShare;

  /// Management reports: share action.
  ///
  /// In en, this message translates to:
  /// **'Share report PDF'**
  String get managementReportsShare;

  /// Management reports: share failure.
  ///
  /// In en, this message translates to:
  /// **'The report could not be shared. Try again.'**
  String get managementReportsShareError;

  /// Management reports: PDF column.
  ///
  /// In en, this message translates to:
  /// **'Metric'**
  String get managementReportsPdfMetric;

  /// Management reports: PDF column.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get managementReportsPdfValue;

  /// Management reports: PDF column.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get managementReportsPdfShare;

  /// Team member detail field.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get managementTeamRole;

  /// Team member detail field.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get managementTeamUsername;

  /// Team member detail field.
  ///
  /// In en, this message translates to:
  /// **'Site'**
  String get managementTeamSite;

  /// Team member detail field.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get managementTeamCountry;

  /// Team member detail field.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get managementTeamPhone;

  /// Team member detail field.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get managementTeamEmail;

  /// Team member detail field.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get managementTeamStatus;

  /// Team member approved status.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get managementTeamApproved;

  /// Team member detail field.
  ///
  /// In en, this message translates to:
  /// **'Last sign-in'**
  String get managementTeamLastLogin;

  /// Team member missing value.
  ///
  /// In en, this message translates to:
  /// **'Not recorded'**
  String get managementTeamNotRecorded;

  /// Team member call action.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get managementTeamCall;

  /// Team member email action.
  ///
  /// In en, this message translates to:
  /// **'Send email'**
  String get managementTeamSendEmail;

  /// Team member call/email could not launch.
  ///
  /// In en, this message translates to:
  /// **'This action is not available on this device.'**
  String get managementTeamActionError;

  /// Management overview: tyres at a site.
  ///
  /// In en, this message translates to:
  /// **'{count} tyres'**
  String managementOverviewSiteTyres(String count);

  /// Management overview: site share.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of fleet tyres'**
  String managementOverviewSiteShare(String percent);

  /// Management reports: PDF period line.
  ///
  /// In en, this message translates to:
  /// **'Period: last {days} days'**
  String managementReportsPdfPeriod(int days);

  /// Management reports: PDF currency line.
  ///
  /// In en, this message translates to:
  /// **'Currency: {code}'**
  String managementReportsPdfCurrency(String code);

  /// Admin hub title
  ///
  /// In en, this message translates to:
  /// **'Admin console'**
  String get adminHubTitle;

  /// Admin hub subtitle
  ///
  /// In en, this message translates to:
  /// **'Users, access, approvals and sites'**
  String get adminHubSubtitle;

  /// Hub count label
  ///
  /// In en, this message translates to:
  /// **'Pending approvals'**
  String get adminHubPendingApprovals;

  /// Hub count label
  ///
  /// In en, this message translates to:
  /// **'Pending sign-ups'**
  String get adminHubPendingSignups;

  /// Hub count label
  ///
  /// In en, this message translates to:
  /// **'Locked users'**
  String get adminHubLockedUsers;

  /// Shown when a count query failed
  ///
  /// In en, this message translates to:
  /// **'Could not load'**
  String get adminHubCountUnavailable;

  /// Hub section header
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get adminHubSectionManage;

  /// Hub section header
  ///
  /// In en, this message translates to:
  /// **'Reports and team'**
  String get adminHubSectionMore;

  /// Hub tile
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get adminHubUsersTitle;

  /// Hub tile subtitle
  ///
  /// In en, this message translates to:
  /// **'Approve, lock and change roles'**
  String get adminHubUsersSubtitle;

  /// Hub tile
  ///
  /// In en, this message translates to:
  /// **'Mobile access'**
  String get adminHubAccessTitle;

  /// Hub tile subtitle
  ///
  /// In en, this message translates to:
  /// **'Allow or deny app modules per person'**
  String get adminHubAccessSubtitle;

  /// Hub tile
  ///
  /// In en, this message translates to:
  /// **'Approvals'**
  String get adminHubApprovalsTitle;

  /// Hub tile subtitle
  ///
  /// In en, this message translates to:
  /// **'Inspections and checklists waiting for sign-off'**
  String get adminHubApprovalsSubtitle;

  /// Hub tile
  ///
  /// In en, this message translates to:
  /// **'Sites'**
  String get adminHubSitesTitle;

  /// Hub tile subtitle
  ///
  /// In en, this message translates to:
  /// **'Regions and active status'**
  String get adminHubSitesSubtitle;

  /// Hub tile
  ///
  /// In en, this message translates to:
  /// **'Fleet AI chat'**
  String get adminHubAiTitle;

  /// Hub tile subtitle
  ///
  /// In en, this message translates to:
  /// **'Ask questions about fleet management'**
  String get adminHubAiSubtitle;

  /// Subtitle on links to other modules
  ///
  /// In en, this message translates to:
  /// **'Open this module'**
  String get adminHubOpenModule;

  /// Mobile module label in the admin access editor
  ///
  /// In en, this message translates to:
  /// **'New Inspection'**
  String get adminModuleInspect;

  /// Mobile module label in the admin access editor
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get adminModuleScan;

  /// Mobile module label in the admin access editor
  ///
  /// In en, this message translates to:
  /// **'Serial Search'**
  String get adminModuleSerial;

  /// Mobile module label in the admin access editor
  ///
  /// In en, this message translates to:
  /// **'Tyre Change'**
  String get adminModuleTyreChange;

  /// Mobile module label in the admin access editor
  ///
  /// In en, this message translates to:
  /// **'Checklists'**
  String get adminModuleChecklists;

  /// Mobile module label in the admin access editor
  ///
  /// In en, this message translates to:
  /// **'Meter Log'**
  String get adminModuleMeter;

  /// Mobile module label in the admin access editor
  ///
  /// In en, this message translates to:
  /// **'Vehicle Washing'**
  String get adminModuleWashing;

  /// Mobile module label in the admin access editor
  ///
  /// In en, this message translates to:
  /// **'Report Issue'**
  String get adminModuleReportIssue;

  /// Mobile module label in the admin access editor
  ///
  /// In en, this message translates to:
  /// **'Repair Request'**
  String get adminModuleRepairRequest;

  /// Mobile module label in the admin access editor
  ///
  /// In en, this message translates to:
  /// **'Tyre Records'**
  String get adminModuleRecords;

  /// Mobile module label in the admin access editor
  ///
  /// In en, this message translates to:
  /// **'Vehicles'**
  String get adminModuleVehicles;

  /// Mobile module label in the admin access editor
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get adminModuleHistory;

  /// Mobile module label in the admin access editor
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get adminModuleAlerts;

  /// Mobile module label in the admin access editor
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get adminModuleCalendar;

  /// Mobile module label in the admin access editor
  ///
  /// In en, this message translates to:
  /// **'Accidents'**
  String get adminModuleAccidents;

  /// Mobile module label in the admin access editor
  ///
  /// In en, this message translates to:
  /// **'File Accident'**
  String get adminModuleReportAccident;

  /// Mobile module label in the admin access editor
  ///
  /// In en, this message translates to:
  /// **'Work Orders'**
  String get adminModuleWorkorders;

  /// Mobile module label in the admin access editor
  ///
  /// In en, this message translates to:
  /// **'Root Cause'**
  String get adminModuleRca;

  /// Mobile module label in the admin access editor
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get adminModuleTasks;

  /// Mobile module label in the admin access editor
  ///
  /// In en, this message translates to:
  /// **'Stock Count'**
  String get adminModuleStock;

  /// Mobile module label in the admin access editor
  ///
  /// In en, this message translates to:
  /// **'Maintenance Due'**
  String get adminModulePm;

  /// Mobile module label in the admin access editor
  ///
  /// In en, this message translates to:
  /// **'My Jobs'**
  String get adminModuleWorkshop;

  /// Mobile module label in the admin access editor
  ///
  /// In en, this message translates to:
  /// **'Workshop Status'**
  String get adminModuleWorkshopStatus;

  /// Mobile module label in the admin access editor
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get adminModuleOverview;

  /// Mobile module label in the admin access editor
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get adminModuleReports;

  /// Mobile module label in the admin access editor
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get adminModuleAnalytics;

  /// Mobile module label in the admin access editor
  ///
  /// In en, this message translates to:
  /// **'Stock Management'**
  String get adminModuleStockManage;

  /// Mobile module label in the admin access editor
  ///
  /// In en, this message translates to:
  /// **'Fleet AI'**
  String get adminModuleAi;

  /// Mobile module label in the admin access editor
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get adminModuleTeam;

  /// Mobile module label in the admin access editor
  ///
  /// In en, this message translates to:
  /// **'Approvals'**
  String get adminModuleApprovals;

  /// Mobile module label in the admin access editor
  ///
  /// In en, this message translates to:
  /// **'Admin Console'**
  String get adminModuleAdmin;

  /// Mobile module label in the admin access editor
  ///
  /// In en, this message translates to:
  /// **'User Management'**
  String get adminModuleUsers;

  /// Users screen title
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get adminUsersTitle;

  /// Users count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 user} other{{count} users}}'**
  String adminUsersCount(int count);

  /// Search hint
  ///
  /// In en, this message translates to:
  /// **'Search name, username or employee ID'**
  String get adminUsersSearchHint;

  /// Filter: all
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get adminUsersFilterAll;

  /// User status
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get adminUsersStatusPending;

  /// User status
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get adminUsersStatusActive;

  /// User status
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get adminUsersStatusLocked;

  /// Role filter: all
  ///
  /// In en, this message translates to:
  /// **'All roles'**
  String get adminUsersAllRoles;

  /// Empty state title
  ///
  /// In en, this message translates to:
  /// **'No users match'**
  String get adminUsersEmptyTitle;

  /// Empty state message
  ///
  /// In en, this message translates to:
  /// **'Try another search or filter.'**
  String get adminUsersEmptyMessage;

  /// Load error
  ///
  /// In en, this message translates to:
  /// **'Could not load users.'**
  String get adminUsersLoadFailed;

  /// Read-only note
  ///
  /// In en, this message translates to:
  /// **'Only a super admin can change users. You can view the list.'**
  String get adminUsersReadOnlyNote;

  /// Self note
  ///
  /// In en, this message translates to:
  /// **'This is your own account. You cannot lock it or change its role.'**
  String get adminUsersSelfNote;

  /// Fallback when no name
  ///
  /// In en, this message translates to:
  /// **'Unnamed user'**
  String get adminUsersNoName;

  /// Fallback when no role
  ///
  /// In en, this message translates to:
  /// **'No role assigned'**
  String get adminUsersNoRole;

  /// Badge
  ///
  /// In en, this message translates to:
  /// **'Super admin'**
  String get adminUsersSuperAdminBadge;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get adminUsersFieldRole;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get adminUsersFieldUsername;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Employee ID'**
  String get adminUsersFieldEmployeeId;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get adminUsersFieldEmail;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Site'**
  String get adminUsersFieldSite;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get adminUsersFieldCountry;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get adminUsersFieldJoined;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Sign-up note'**
  String get adminUsersFieldPendingReason;

  /// Action
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get adminUsersActionApprove;

  /// Action
  ///
  /// In en, this message translates to:
  /// **'Lock'**
  String get adminUsersActionLock;

  /// Action
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get adminUsersActionUnlock;

  /// Action
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get adminUsersActionDeactivate;

  /// Action
  ///
  /// In en, this message translates to:
  /// **'Change role'**
  String get adminUsersActionSetRole;

  /// Dialog title
  ///
  /// In en, this message translates to:
  /// **'Approve this user?'**
  String get adminUsersConfirmApproveTitle;

  /// Dialog message
  ///
  /// In en, this message translates to:
  /// **'{name} will be able to sign in and use the app.'**
  String adminUsersConfirmApproveMessage(String name);

  /// Dialog title
  ///
  /// In en, this message translates to:
  /// **'Lock this user?'**
  String get adminUsersConfirmLockTitle;

  /// Dialog message
  ///
  /// In en, this message translates to:
  /// **'{name} will not be able to sign in until unlocked.'**
  String adminUsersConfirmLockMessage(String name);

  /// Dialog title
  ///
  /// In en, this message translates to:
  /// **'Unlock this user?'**
  String get adminUsersConfirmUnlockTitle;

  /// Dialog message
  ///
  /// In en, this message translates to:
  /// **'{name} will be able to sign in again.'**
  String adminUsersConfirmUnlockMessage(String name);

  /// Dialog title
  ///
  /// In en, this message translates to:
  /// **'Deactivate this user'**
  String get adminUsersDeactivateTitle;

  /// Dialog message
  ///
  /// In en, this message translates to:
  /// **'{name} will lose access and be locked. A reason is required.'**
  String adminUsersDeactivateMessage(String name);

  /// Dialog title
  ///
  /// In en, this message translates to:
  /// **'Change role'**
  String get adminUsersSetRoleTitle;

  /// Dialog message
  ///
  /// In en, this message translates to:
  /// **'Choose the new role for {name}. A reason is required.'**
  String adminUsersSetRoleMessage(String name);

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get adminUsersReasonLabel;

  /// Validation
  ///
  /// In en, this message translates to:
  /// **'Enter a reason.'**
  String get adminUsersReasonRequired;

  /// Validation
  ///
  /// In en, this message translates to:
  /// **'Choose a role.'**
  String get adminUsersRoleRequired;

  /// Snack after success
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get adminUsersActionDone;

  /// Snack after failure
  ///
  /// In en, this message translates to:
  /// **'Could not save the change.'**
  String get adminUsersActionFailed;

  /// Access screen title
  ///
  /// In en, this message translates to:
  /// **'Mobile access'**
  String get adminAccessTitle;

  /// Subtitle while no user selected
  ///
  /// In en, this message translates to:
  /// **'Choose a person'**
  String get adminAccessPickUser;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Change person'**
  String get adminAccessChangeUser;

  /// Intro note
  ///
  /// In en, this message translates to:
  /// **'Overrides apply to this person\'s mobile app only. Default follows their role.'**
  String get adminAccessIntro;

  /// Choice
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get adminAccessDefault;

  /// Choice
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get adminAccessAllow;

  /// Choice
  ///
  /// In en, this message translates to:
  /// **'Deny'**
  String get adminAccessDeny;

  /// Role default hint
  ///
  /// In en, this message translates to:
  /// **'Role default: allowed'**
  String get adminAccessRoleDefaultAllowed;

  /// Role default hint
  ///
  /// In en, this message translates to:
  /// **'Role default: not allowed'**
  String get adminAccessRoleDefaultDenied;

  /// Role default hint
  ///
  /// In en, this message translates to:
  /// **'Admins only by default'**
  String get adminAccessRoleDefaultAdminOnly;

  /// Note for admin targets
  ///
  /// In en, this message translates to:
  /// **'Admins and super admins always keep full access.'**
  String get adminAccessAdminNote;

  /// Read-only note
  ///
  /// In en, this message translates to:
  /// **'Only a super admin can change access.'**
  String get adminAccessReadOnlyNote;

  /// Load error
  ///
  /// In en, this message translates to:
  /// **'Could not load this person\'s access.'**
  String get adminAccessLoadFailed;

  /// Save error
  ///
  /// In en, this message translates to:
  /// **'Could not update access.'**
  String get adminAccessSaveFailed;

  /// Save success
  ///
  /// In en, this message translates to:
  /// **'Access updated.'**
  String get adminAccessSaved;

  /// Module group
  ///
  /// In en, this message translates to:
  /// **'Field'**
  String get adminAccessGroupField;

  /// Module group
  ///
  /// In en, this message translates to:
  /// **'Fleet'**
  String get adminAccessGroupFleet;

  /// Module group
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get adminAccessGroupMaintenance;

  /// Module group
  ///
  /// In en, this message translates to:
  /// **'Management'**
  String get adminAccessGroupManagement;

  /// Module group
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get adminAccessGroupAdmin;

  /// Tab
  ///
  /// In en, this message translates to:
  /// **'Inspections'**
  String get adminApprovalsTabInspections;

  /// Tab
  ///
  /// In en, this message translates to:
  /// **'Checklists'**
  String get adminApprovalsTabChecklists;

  /// Sites title
  ///
  /// In en, this message translates to:
  /// **'Sites'**
  String get adminSitesTitle;

  /// Sites count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 site} other{{count} sites}}'**
  String adminSitesCount(int count);

  /// Search hint
  ///
  /// In en, this message translates to:
  /// **'Search site, region or code'**
  String get adminSitesSearchHint;

  /// Site status
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get adminSitesActive;

  /// Site status
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get adminSitesInactive;

  /// Fallback when region is blank
  ///
  /// In en, this message translates to:
  /// **'No region'**
  String get adminSitesNoRegion;

  /// Empty title
  ///
  /// In en, this message translates to:
  /// **'No sites'**
  String get adminSitesEmptyTitle;

  /// Empty message
  ///
  /// In en, this message translates to:
  /// **'No sites are registered for your organisation yet.'**
  String get adminSitesEmptyMessage;

  /// Load error
  ///
  /// In en, this message translates to:
  /// **'Could not load sites.'**
  String get adminSitesLoadFailed;

  /// Read-only note
  ///
  /// In en, this message translates to:
  /// **'Only an Admin or Manager can edit sites.'**
  String get adminSitesReadOnlyNote;

  /// Sheet title
  ///
  /// In en, this message translates to:
  /// **'Edit site'**
  String get adminSitesEditTitle;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get adminSitesRegionLabel;

  /// Switch label
  ///
  /// In en, this message translates to:
  /// **'Active site'**
  String get adminSitesActiveLabel;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get adminSitesSave;

  /// Success
  ///
  /// In en, this message translates to:
  /// **'Site updated.'**
  String get adminSitesSaved;

  /// Error
  ///
  /// In en, this message translates to:
  /// **'Could not update the site.'**
  String get adminSitesSaveFailed;

  /// AI title
  ///
  /// In en, this message translates to:
  /// **'Fleet AI chat'**
  String get adminAiTitle;

  /// AI subtitle
  ///
  /// In en, this message translates to:
  /// **'Answers come from the AI service. Check important figures in the app.'**
  String get adminAiSubtitle;

  /// Input hint
  ///
  /// In en, this message translates to:
  /// **'Ask about fleet management'**
  String get adminAiHint;

  /// Send button tooltip
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get adminAiSend;

  /// Clear tooltip
  ///
  /// In en, this message translates to:
  /// **'Clear chat'**
  String get adminAiClear;

  /// Empty title
  ///
  /// In en, this message translates to:
  /// **'Ask a question'**
  String get adminAiEmptyTitle;

  /// Empty message
  ///
  /// In en, this message translates to:
  /// **'For example, how to reduce tyre cost per kilometre.'**
  String get adminAiEmptyMessage;

  /// Loading label
  ///
  /// In en, this message translates to:
  /// **'Thinking'**
  String get adminAiThinking;

  /// Bubble author
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get adminAiYou;

  /// Bubble author
  ///
  /// In en, this message translates to:
  /// **'Fleet AI'**
  String get adminAiAssistant;

  /// AI error
  ///
  /// In en, this message translates to:
  /// **'AI features are turned off by your administrator.'**
  String get adminAiErrorDisabled;

  /// AI error
  ///
  /// In en, this message translates to:
  /// **'The monthly AI budget has been reached.'**
  String get adminAiErrorBudget;

  /// AI error
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Wait a moment and try again.'**
  String get adminAiErrorRateLimit;

  /// AI error
  ///
  /// In en, this message translates to:
  /// **'The AI service returned no answer.'**
  String get adminAiErrorEmpty;

  /// AI error
  ///
  /// In en, this message translates to:
  /// **'The AI service is unavailable right now. Try again shortly.'**
  String get adminAiErrorUnavailable;

  /// Fleet AI screen title
  ///
  /// In en, this message translates to:
  /// **'Fleet AI'**
  String get extrasFleetAiTitle;

  /// Fleet AI subtitle
  ///
  /// In en, this message translates to:
  /// **'Answers from your live fleet data'**
  String get extrasFleetAiSubtitle;

  /// Shown while grounding counts load
  ///
  /// In en, this message translates to:
  /// **'Reading live fleet data'**
  String get extrasFleetAiSnapshotLoading;

  /// No grounding data could be read
  ///
  /// In en, this message translates to:
  /// **'Live fleet data could not be read, so the assistant cannot answer from your records right now.'**
  String get extrasFleetAiNoData;

  /// How many grounding counts were read
  ///
  /// In en, this message translates to:
  /// **'Based on {n} of 5 live fleet counts'**
  String extrasFleetAiGroundedOn(int n);

  /// Empty conversation title
  ///
  /// In en, this message translates to:
  /// **'Ask about your fleet'**
  String get extrasFleetAiEmptyTitle;

  /// Empty conversation explanation
  ///
  /// In en, this message translates to:
  /// **'The assistant answers only from live counts of your fleet. It will say when something is not available here.'**
  String get extrasFleetAiEmptyMessage;

  /// Suggested questions heading
  ///
  /// In en, this message translates to:
  /// **'Try asking'**
  String get extrasFleetAiSuggestedTitle;

  /// Suggested question
  ///
  /// In en, this message translates to:
  /// **'Give me a fleet health overview'**
  String get extrasFleetAiSuggestOverview;

  /// Suggested question
  ///
  /// In en, this message translates to:
  /// **'How many tyres are at critical or high risk?'**
  String get extrasFleetAiSuggestRisk;

  /// Suggested question
  ///
  /// In en, this message translates to:
  /// **'What needs my attention first?'**
  String get extrasFleetAiSuggestActions;

  /// Suggested question
  ///
  /// In en, this message translates to:
  /// **'How many accidents were reported in the last 30 days?'**
  String get extrasFleetAiSuggestAccidents;

  /// Composer hint
  ///
  /// In en, this message translates to:
  /// **'Ask a question about your fleet'**
  String get extrasFleetAiInputHint;

  /// Send button tooltip
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get extrasFleetAiSend;

  /// Shown while waiting for an answer
  ///
  /// In en, this message translates to:
  /// **'Thinking'**
  String get extrasFleetAiThinking;

  /// Clear conversation action
  ///
  /// In en, this message translates to:
  /// **'Clear conversation'**
  String get extrasFleetAiClear;

  /// Disclaimer under composer
  ///
  /// In en, this message translates to:
  /// **'AI answers can be wrong. Check important figures in the app before acting.'**
  String get extrasFleetAiDisclaimer;

  /// Semantics label for user messages
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get extrasFleetAiYou;

  /// chat-ai 403
  ///
  /// In en, this message translates to:
  /// **'AI features are switched off by your administrator.'**
  String get extrasFleetAiErrDisabled;

  /// chat-ai 402
  ///
  /// In en, this message translates to:
  /// **'The monthly AI budget has been reached. Contact your administrator.'**
  String get extrasFleetAiErrBudget;

  /// chat-ai 429
  ///
  /// In en, this message translates to:
  /// **'Too many questions in a short time. Wait a moment and try again.'**
  String get extrasFleetAiErrRateLimited;

  /// Offline
  ///
  /// In en, this message translates to:
  /// **'No connection. Your question was not sent.'**
  String get extrasFleetAiErrOffline;

  /// Generic AI failure
  ///
  /// In en, this message translates to:
  /// **'The assistant is unavailable right now. Try again shortly.'**
  String get extrasFleetAiErrUnavailable;

  /// Repair request fault category
  ///
  /// In en, this message translates to:
  /// **'Engine'**
  String get repairReqCatEngine;

  /// Repair request fault category
  ///
  /// In en, this message translates to:
  /// **'Transmission'**
  String get repairReqCatTransmission;

  /// Repair request fault category
  ///
  /// In en, this message translates to:
  /// **'Brakes'**
  String get repairReqCatBrakes;

  /// Repair request fault category
  ///
  /// In en, this message translates to:
  /// **'Tyres'**
  String get repairReqCatTyres;

  /// Repair request fault category
  ///
  /// In en, this message translates to:
  /// **'Hydraulics'**
  String get repairReqCatHydraulics;

  /// Repair request fault category
  ///
  /// In en, this message translates to:
  /// **'Electrical'**
  String get repairReqCatElectrical;

  /// Repair request fault category
  ///
  /// In en, this message translates to:
  /// **'Body'**
  String get repairReqCatBody;

  /// Repair request fault category
  ///
  /// In en, this message translates to:
  /// **'Drum / Mixer'**
  String get repairReqCatDrumMixer;

  /// Repair request fault category
  ///
  /// In en, this message translates to:
  /// **'Pump'**
  String get repairReqCatPump;

  /// Repair request fault category
  ///
  /// In en, this message translates to:
  /// **'Air system'**
  String get repairReqCatAirSystem;

  /// Repair request fault category
  ///
  /// In en, this message translates to:
  /// **'Cooling'**
  String get repairReqCatCooling;

  /// Repair request fault category
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get repairReqCatOther;

  /// Screen title
  ///
  /// In en, this message translates to:
  /// **'Repair request'**
  String get repairReqTitle;

  /// Screen subtitle
  ///
  /// In en, this message translates to:
  /// **'Report a fault to the workshop'**
  String get repairReqSubtitle;

  /// Asset section label
  ///
  /// In en, this message translates to:
  /// **'Machine'**
  String get repairReqMachine;

  /// Asset picker prompt
  ///
  /// In en, this message translates to:
  /// **'Choose the machine'**
  String get repairReqChooseAsset;

  /// Select asset action
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get repairReqSelect;

  /// Change asset action
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get repairReqChange;

  /// Plate line
  ///
  /// In en, this message translates to:
  /// **'Plate {plate}'**
  String repairReqPlate(String plate);

  /// Validation
  ///
  /// In en, this message translates to:
  /// **'Choose the machine that has the fault.'**
  String get repairReqErrAsset;

  /// Site field label
  ///
  /// In en, this message translates to:
  /// **'Site'**
  String get repairReqSite;

  /// Site hint
  ///
  /// In en, this message translates to:
  /// **'Filled from the machine\'s registered site'**
  String get repairReqSiteHint;

  /// Fault category label
  ///
  /// In en, this message translates to:
  /// **'What is wrong'**
  String get repairReqCategory;

  /// Description label
  ///
  /// In en, this message translates to:
  /// **'Describe the fault'**
  String get repairReqDescription;

  /// Description hint
  ///
  /// In en, this message translates to:
  /// **'What happened, what you see or hear'**
  String get repairReqDescriptionHint;

  /// Validation
  ///
  /// In en, this message translates to:
  /// **'Describe the fault before sending.'**
  String get repairReqErrDescription;

  /// Priority label
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get repairReqPriority;

  /// Odometer label
  ///
  /// In en, this message translates to:
  /// **'Odometer (km)'**
  String get repairReqOdometer;

  /// Engine hours label
  ///
  /// In en, this message translates to:
  /// **'Engine hours'**
  String get repairReqEngineHours;

  /// Optional hint
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get repairReqOptional;

  /// Meter validation
  ///
  /// In en, this message translates to:
  /// **'Enter a number of zero or more, or leave it blank.'**
  String get repairReqErrMeter;

  /// Online-only note
  ///
  /// In en, this message translates to:
  /// **'This request is sent straight to the workshop and needs a connection. The office issues the RFR number.'**
  String get repairReqOnlineNote;

  /// Submit button
  ///
  /// In en, this message translates to:
  /// **'Send repair request'**
  String get repairReqSubmit;

  /// Missing workspace
  ///
  /// In en, this message translates to:
  /// **'Your profile is not loaded yet. Try again in a moment.'**
  String get repairReqErrNoProfile;

  /// Offline error
  ///
  /// In en, this message translates to:
  /// **'No connection. Nothing was sent. Your entries are kept, send again when you have signal.'**
  String get repairReqErrOffline;

  /// Permission error
  ///
  /// In en, this message translates to:
  /// **'Your account is not allowed to raise repair requests. Contact your administrator.'**
  String get repairReqErrPermission;

  /// Generic error
  ///
  /// In en, this message translates to:
  /// **'The request could not be sent. Your entries are kept, try again.'**
  String get repairReqErrFailed;

  /// Success title
  ///
  /// In en, this message translates to:
  /// **'Repair request sent'**
  String get repairReqSentTitle;

  /// Success with RFR number
  ///
  /// In en, this message translates to:
  /// **'The workshop has it as {rfr}.'**
  String repairReqSentWithNumber(String rfr);

  /// Success without number
  ///
  /// In en, this message translates to:
  /// **'The workshop has it. The office will issue the RFR number.'**
  String get repairReqSentNoNumber;

  /// Start another
  ///
  /// In en, this message translates to:
  /// **'Raise another'**
  String get repairReqAnother;

  /// Finish
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get repairReqDone;

  /// Asset search hint
  ///
  /// In en, this message translates to:
  /// **'Search by asset, plate, type or site'**
  String get repairReqSearchHint;

  /// Empty fleet
  ///
  /// In en, this message translates to:
  /// **'No machines are registered for your scope.'**
  String get repairReqNoAssets;

  /// No search match
  ///
  /// In en, this message translates to:
  /// **'No machine matches that search.'**
  String get repairReqNoMatch;

  /// Too many matches
  ///
  /// In en, this message translates to:
  /// **'{n} machines match. Type more to narrow the list.'**
  String repairReqRefineSearch(int n);

  /// Cached fleet notice
  ///
  /// In en, this message translates to:
  /// **'Offline: showing the fleet saved on this device.'**
  String get repairReqCachedList;

  /// Register screen title
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get registerTitle;

  /// Loading policy
  ///
  /// In en, this message translates to:
  /// **'Checking whether registration is open'**
  String get registerChecking;

  /// Offline title
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the server'**
  String get registerUnreachableTitle;

  /// Offline message
  ///
  /// In en, this message translates to:
  /// **'Registration needs a connection. Check your signal and try again.'**
  String get registerUnreachableMessage;

  /// Closed title
  ///
  /// In en, this message translates to:
  /// **'Registration is closed'**
  String get registerClosedTitle;

  /// Closed message
  ///
  /// In en, this message translates to:
  /// **'Accounts are created by your administrator. Contact your administrator to be invited.'**
  String get registerClosedMessage;

  /// Back to login
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get registerBackToSignIn;

  /// Success title
  ///
  /// In en, this message translates to:
  /// **'Account created'**
  String get registerDoneTitle;

  /// Success message
  ///
  /// In en, this message translates to:
  /// **'Your account is waiting for approval. Your administrator will assign your role and site, then you can sign in.'**
  String get registerDoneMessage;

  /// Intro
  ///
  /// In en, this message translates to:
  /// **'Request an account with your username and employee ID. An administrator approves it and sets your role and site.'**
  String get registerIntro;

  /// Full name label
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get registerFullName;

  /// Optional hint
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get registerOptional;

  /// Username label
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get registerUsername;

  /// Username rules
  ///
  /// In en, this message translates to:
  /// **'At least 3 characters: letters, numbers, dot, underscore or hyphen'**
  String get registerUsernameHelp;

  /// Employee ID label
  ///
  /// In en, this message translates to:
  /// **'Employee ID'**
  String get registerEmployeeId;

  /// Password label
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get registerPassword;

  /// Password rule
  ///
  /// In en, this message translates to:
  /// **'At least {n} characters'**
  String registerPasswordHelp(int n);

  /// Confirm label
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get registerConfirm;

  /// Toggle
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get registerShowPassword;

  /// Toggle
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get registerHidePassword;

  /// Approval note
  ///
  /// In en, this message translates to:
  /// **'You cannot choose a role or site here. New accounts start pending until an administrator approves them.'**
  String get registerApprovalNote;

  /// Submit
  ///
  /// In en, this message translates to:
  /// **'Request account'**
  String get registerSubmit;

  /// Link to login
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get registerHaveAccount;

  /// Validation
  ///
  /// In en, this message translates to:
  /// **'Enter a username of at least 3 characters.'**
  String get registerErrUsernameShort;

  /// Validation
  ///
  /// In en, this message translates to:
  /// **'Use only letters, numbers, dot, underscore or hyphen.'**
  String get registerErrUsernameChars;

  /// Validation
  ///
  /// In en, this message translates to:
  /// **'Enter your employee ID.'**
  String get registerErrEmployeeId;

  /// Validation
  ///
  /// In en, this message translates to:
  /// **'The password needs at least {n} characters.'**
  String registerErrPasswordShort(int n);

  /// Validation
  ///
  /// In en, this message translates to:
  /// **'The passwords do not match.'**
  String get registerErrMismatch;

  /// Duplicate
  ///
  /// In en, this message translates to:
  /// **'That username or employee ID is already taken. Choose another.'**
  String get registerErrTaken;

  /// Offline
  ///
  /// In en, this message translates to:
  /// **'No connection. Your account was not created. Try again when you have signal.'**
  String get registerErrOffline;

  /// Generic
  ///
  /// In en, this message translates to:
  /// **'Your account could not be created. Try again.'**
  String get registerErrFailed;

  /// Login access-help dialog: opens the self-registration screen (the account is created pending administrator approval).
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get loginCreateAccount;

  /// Login access-help dialog: how a member of a company other than the original one signs in (company code / username). A bare username still works for everyone else.
  ///
  /// In en, this message translates to:
  /// **'Joined another company through an invitation? Sign in with its company code, a slash and your username, for example ACME/ali.'**
  String get loginCompanyCodeHelp;

  /// Error title.
  ///
  /// In en, this message translates to:
  /// **'The assessment could not be loaded'**
  String get accAssessmentLoadFailed;

  /// Section title.
  ///
  /// In en, this message translates to:
  /// **'Safety and mobility'**
  String get accSafetyAndMobility;

  /// Yes/no question.
  ///
  /// In en, this message translates to:
  /// **'Safe to move'**
  String get accSafeToMove;

  /// Yes/no question.
  ///
  /// In en, this message translates to:
  /// **'Recovery / tow required'**
  String get accRecoveryTowRequired;

  /// Yes/no question.
  ///
  /// In en, this message translates to:
  /// **'Vehicle off road (VOR)'**
  String get accVehicleOffRoad;

  /// Section title.
  ///
  /// In en, this message translates to:
  /// **'Damage assessment'**
  String get accDamageAssessment;

  /// Number of damage areas.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 area} other{{count} areas}}'**
  String accDamageAreaCount(int count);

  /// Empty state.
  ///
  /// In en, this message translates to:
  /// **'No damage areas have been marked on this case yet.'**
  String get accNoDamageAreas;

  /// Section title.
  ///
  /// In en, this message translates to:
  /// **'Labour and parts estimate'**
  String get accLabourAndPartsEstimate;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Labour hours'**
  String get accLabourHours;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Labour estimate'**
  String get accLabourEstimate;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Parts estimate'**
  String get accPartsEstimate;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Total preliminary estimate'**
  String get accTotalPreliminaryEstimate;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Parts available'**
  String get accPartsAvailable;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Special order'**
  String get accSpecialOrder;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Parts availability'**
  String get accPartsAvailability;

  /// Section title.
  ///
  /// In en, this message translates to:
  /// **'Repair route recommendation'**
  String get accRepairRouteRecommendation;

  /// Checkbox label.
  ///
  /// In en, this message translates to:
  /// **'Total loss possible'**
  String get accTotalLossPossible;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Selected workshop'**
  String get accSelectedWorkshop;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get accCity;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Expected duration (days)'**
  String get accExpectedDurationDays;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Quotation status'**
  String get accQuotationStatus;

  /// Section title with count.
  ///
  /// In en, this message translates to:
  /// **'Required attachments ({count})'**
  String accRequiredAttachments(int count);

  /// Warning.
  ///
  /// In en, this message translates to:
  /// **'Attach vendor quotation to enable submission to External Workshop.'**
  String get accAttachVendorQuotation;

  /// Section title.
  ///
  /// In en, this message translates to:
  /// **'After submit notify'**
  String get accAfterSubmitNotify;

  /// Button.
  ///
  /// In en, this message translates to:
  /// **'Save assessment'**
  String get accSaveAssessment;

  /// Button label after submit.
  ///
  /// In en, this message translates to:
  /// **'Assessment submitted'**
  String get accAssessmentSubmitted;

  /// Button.
  ///
  /// In en, this message translates to:
  /// **'Submit assessment and route'**
  String get accSubmitAssessment;

  /// Hint.
  ///
  /// In en, this message translates to:
  /// **'Submission needs the vendor quotation for an external route.'**
  String get accSubmissionNeedsQuotation;

  /// Appended when the server rejected optional columns.
  ///
  /// In en, this message translates to:
  /// **'These fields could not be stored on the server: {fields}.'**
  String accFieldsNotStored(String fields);

  /// Snackbar.
  ///
  /// In en, this message translates to:
  /// **'Assessment submitted and routed to {route}.'**
  String accAssessmentRouted(String route);

  /// Snackbar.
  ///
  /// In en, this message translates to:
  /// **'Assessment saved.'**
  String get accAssessmentSaved;

  /// Snackbar.
  ///
  /// In en, this message translates to:
  /// **'{document} attached.'**
  String accDocumentAttached(String document);

  /// Odometer label.
  ///
  /// In en, this message translates to:
  /// **'KM'**
  String get accKm;

  /// Odometer value.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String accKmValue(String km);

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Plate'**
  String get accPlate;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Site · location'**
  String get accSiteLocation;

  /// Button to open the damage map.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{View damage map · 1 area} other{View damage map · {count} areas}}'**
  String accViewDamageMap(int count);

  /// Damage row action line.
  ///
  /// In en, this message translates to:
  /// **'Action: not yet assessed'**
  String get accActionNotAssessed;

  /// Damage row action line.
  ///
  /// In en, this message translates to:
  /// **'Action: {value}'**
  String accActionValue(String value);

  /// Chip on the recommended route.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get accRecommended;

  /// Tooltip.
  ///
  /// In en, this message translates to:
  /// **'Upload {document}'**
  String accUploadNamedDocument(String document);

  /// Error title on the insurance claim workspace.
  ///
  /// In en, this message translates to:
  /// **'The claim could not be loaded'**
  String get accClaimLoadFailed;

  /// Banner when the repair route is external.
  ///
  /// In en, this message translates to:
  /// **'External repair assessment'**
  String get accClaimExternalRepairBanner;

  /// Section title.
  ///
  /// In en, this message translates to:
  /// **'Claim document package'**
  String get accClaimDocumentPackage;

  /// Warning under the document package.
  ///
  /// In en, this message translates to:
  /// **'Claim registration unlocks when all required documents are complete.'**
  String get accClaimRegistrationLocked;

  /// Button/tooltip to request a missing document.
  ///
  /// In en, this message translates to:
  /// **'Request {document}'**
  String accRequestDocument(String document);

  /// Button.
  ///
  /// In en, this message translates to:
  /// **'Upload document'**
  String get accUploadDocument;

  /// Section title.
  ///
  /// In en, this message translates to:
  /// **'Claim registration'**
  String get accClaimRegistration;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Insurer'**
  String get accInsurer;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Policy no.'**
  String get accPolicyNo;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Claim number'**
  String get accClaimNumber;

  /// Claim number placeholder before registration.
  ///
  /// In en, this message translates to:
  /// **'Auto-generated after registration'**
  String get accClaimNumberAuto;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Liability'**
  String get accLiability;

  /// Field label for our liability percentage.
  ///
  /// In en, this message translates to:
  /// **'GCC liability %'**
  String get accGccLiabilityPct;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Claim amount'**
  String get accClaimAmount;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Deductible'**
  String get accDeductible;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Net claimable'**
  String get accNetClaimable;

  /// Button label after registration.
  ///
  /// In en, this message translates to:
  /// **'Claim registered with insurer'**
  String get accClaimRegistered;

  /// Button and dialog title.
  ///
  /// In en, this message translates to:
  /// **'Register claim with insurer'**
  String get accRegisterClaim;

  /// Hint under a disabled register button.
  ///
  /// In en, this message translates to:
  /// **'Enable once all required documents are complete.'**
  String get accClaimEnableWhenComplete;

  /// Section title.
  ///
  /// In en, this message translates to:
  /// **'Payment and recovery'**
  String get accPaymentAndRecovery;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Approved amount'**
  String get accApprovedAmount;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Recovered amount'**
  String get accRecoveredAmount;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Outstanding'**
  String get accOutstanding;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Recovery source'**
  String get accRecoverySource;

  /// Input hint.
  ///
  /// In en, this message translates to:
  /// **'Insurer, third party, driver'**
  String get accRecoverySourceHint;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Last updated'**
  String get accLastUpdated;

  /// Button.
  ///
  /// In en, this message translates to:
  /// **'Save recovery'**
  String get accSaveRecovery;

  /// Button.
  ///
  /// In en, this message translates to:
  /// **'Update recovery amount'**
  String get accUpdateRecovery;

  /// Hint under a disabled recovery button.
  ///
  /// In en, this message translates to:
  /// **'Register the claim first.'**
  String get accRegisterClaimFirst;

  /// Info note.
  ///
  /// In en, this message translates to:
  /// **'Recovery amounts remain editable after operational case closure. Every adjustment is timestamped and audited.'**
  String get accRecoveryEditableNote;

  /// Section title.
  ///
  /// In en, this message translates to:
  /// **'After registration notify'**
  String get accAfterRegistrationNotify;

  /// Note under notify chips.
  ///
  /// In en, this message translates to:
  /// **'Notification includes the claim number, document status, claim amount and next action.'**
  String get accClaimNotificationIncludes;

  /// Button.
  ///
  /// In en, this message translates to:
  /// **'Save claim draft'**
  String get accSaveClaimDraft;

  /// Button.
  ///
  /// In en, this message translates to:
  /// **'Complete documents'**
  String get accCompleteDocuments;

  /// Footer line.
  ///
  /// In en, this message translates to:
  /// **'{owner} is monitoring SLA and missing documents.'**
  String accCommandCenterMonitoring(String owner);

  /// Role name with the command center suffix.
  ///
  /// In en, this message translates to:
  /// **'{role} (Command Center)'**
  String accCommandCenterRole(String role);

  /// Snackbar.
  ///
  /// In en, this message translates to:
  /// **'Claim draft saved on this device. Nothing was sent.'**
  String get accClaimDraftSaved;

  /// Snackbar.
  ///
  /// In en, this message translates to:
  /// **'Request for {document} logged on the case.'**
  String accDocumentRequestLogged(String document);

  /// Sheet title when uploading a document.
  ///
  /// In en, this message translates to:
  /// **'Which document is this?'**
  String get accWhichDocument;

  /// Snackbar.
  ///
  /// In en, this message translates to:
  /// **'{document} uploaded to the claim package.'**
  String accDocumentUploaded(String document);

  /// Validation snackbar.
  ///
  /// In en, this message translates to:
  /// **'Enter the insurer, policy number and claim amount first.'**
  String get accClaimRegisterMissing;

  /// Confirmation dialog body.
  ///
  /// In en, this message translates to:
  /// **'Claim {claimNo} for {insurer} under policy {policyNo} will be registered on the case. This cannot be undone from the app.'**
  String accRegisterClaimConfirm(
      String claimNo, String insurer, String policyNo);

  /// Confirm button.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get accRegister;

  /// Snackbar.
  ///
  /// In en, this message translates to:
  /// **'Claim {claimNo} registered with the insurer.'**
  String accClaimRegisteredSnack(String claimNo);

  /// Validation snackbar.
  ///
  /// In en, this message translates to:
  /// **'Enter the recovered amount and its source.'**
  String get accRecoveryMissing;

  /// Snackbar.
  ///
  /// In en, this message translates to:
  /// **'Recovery recorded.'**
  String get accRecoveryRecorded;

  /// Marks an optional document.
  ///
  /// In en, this message translates to:
  /// **'{label} (Optional)'**
  String accOptionalSuffix(String label);

  /// Note under the locked fleet-master fields.
  ///
  /// In en, this message translates to:
  /// **'These details are sourced from fleet master and cannot be edited here. If any detail is incorrect, please update it in the fleet system.'**
  String get accIntakeFleetMasterLockNote;

  /// Help under the incident site question.
  ///
  /// In en, this message translates to:
  /// **'Select the site/location of this incident. This may be different from the asset\'s home site.'**
  String get accIntakeIncidentSiteHelp;

  /// Fleet master field.
  ///
  /// In en, this message translates to:
  /// **'Asset no'**
  String get accIntakeAssetNo;

  /// Fleet master field.
  ///
  /// In en, this message translates to:
  /// **'Vehicle type'**
  String get accIntakeVehicleType;

  /// Fleet master field.
  ///
  /// In en, this message translates to:
  /// **'Make / model'**
  String get accIntakeMakeModel;

  /// Fleet master field.
  ///
  /// In en, this message translates to:
  /// **'Site (home)'**
  String get accIntakeHomeSite;

  /// Fleet master field.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get accIntakeCountry;

  /// Fleet master field.
  ///
  /// In en, this message translates to:
  /// **'Current meter'**
  String get accIntakeCurrentMeter;

  /// Fleet master field.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get accIntakeStatus;

  /// Card title.
  ///
  /// In en, this message translates to:
  /// **'Asset loaded from fleet master'**
  String get accIntakeAssetLoaded;

  /// Card title.
  ///
  /// In en, this message translates to:
  /// **'Auto-filled from fleet master'**
  String get accIntakeAutoFilled;

  /// Section question.
  ///
  /// In en, this message translates to:
  /// **'Where did the incident occur?'**
  String get accIntakeWhereOccurred;

  /// Field hint.
  ///
  /// In en, this message translates to:
  /// **'Site or location name'**
  String get accIntakeSiteHint;

  /// Site chip for the asset's home site.
  ///
  /// In en, this message translates to:
  /// **'{site} (home)'**
  String accIntakeHomeSiteChip(String site);

  /// Evidence progress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} required photos'**
  String accIntakeRequiredPhotos(int done, int total);

  /// Evidence chip.
  ///
  /// In en, this message translates to:
  /// **'{count} missing'**
  String accIntakeMissingCount(int count);

  /// Evidence state.
  ///
  /// In en, this message translates to:
  /// **'Attached on this device'**
  String get accIntakeAttachedOnDevice;

  /// Evidence row subtitle.
  ///
  /// In en, this message translates to:
  /// **'{category} · Required'**
  String accIntakeRequiredCategory(String category);

  /// Tooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get accIntakeRemovePhoto;

  /// Section title.
  ///
  /// In en, this message translates to:
  /// **'Supporting documents'**
  String get accIntakeSupportingDocuments;

  /// Section help.
  ///
  /// In en, this message translates to:
  /// **'Attach what is available now. Route and country rules may require more during case review.'**
  String get accIntakeSupportingDocumentsHelp;

  /// Document state.
  ///
  /// In en, this message translates to:
  /// **'Optional at intake'**
  String get accIntakeOptionalAtIntake;

  /// Tooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove attachment'**
  String get accIntakeRemoveAttachment;

  /// Tooltip.
  ///
  /// In en, this message translates to:
  /// **'Attach document photo'**
  String get accIntakeAttachDocumentPhoto;

  /// Affirmative answer to a yes/no accident fact.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get accYes;

  /// Negative answer to a yes/no accident fact.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get accNo;

  /// Title of the shared accident case summary PDF.
  ///
  /// In en, this message translates to:
  /// **'Accident case summary'**
  String get accCaseSummaryTitle;

  /// PDF header line with the generation date and time.
  ///
  /// In en, this message translates to:
  /// **'Generated {date}'**
  String accCaseSummaryGenerated(String date);

  /// Section title for the workstream table in the case PDF.
  ///
  /// In en, this message translates to:
  /// **'Case workstreams'**
  String get accCaseSummaryWorkstreams;

  /// Table column header.
  ///
  /// In en, this message translates to:
  /// **'Workstream'**
  String get accCaseSummaryWorkstreamColumn;

  /// Table column header.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get accCaseSummaryTeamColumn;

  /// Table column header.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get accCaseSummaryStatusColumn;

  /// Table column header.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get accCaseSummaryProgressColumn;

  /// Label for the server-recorded overall completion.
  ///
  /// In en, this message translates to:
  /// **'Overall completion'**
  String get accCaseSummaryOverallCompletion;

  /// Label for the evidence photo count.
  ///
  /// In en, this message translates to:
  /// **'Evidence photos'**
  String get accCaseSummaryEvidencePhotos;

  /// Button that renders and shares the case summary PDF.
  ///
  /// In en, this message translates to:
  /// **'Share case summary PDF'**
  String get accCaseSummaryShare;

  /// Shown when building or sharing the PDF failed.
  ///
  /// In en, this message translates to:
  /// **'The case summary could not be shared. Try again.'**
  String get accCaseSummaryShareFailed;

  /// Shown when no Arabic-script font was available offline.
  ///
  /// In en, this message translates to:
  /// **'The Arabic font could not be loaded, so the summary was shared in English.'**
  String get accCaseSummarySharedInEnglish;

  /// Draft restore failure.
  ///
  /// In en, this message translates to:
  /// **'The saved report draft could not be restored. Your existing saved data was not overwritten.'**
  String get accReportDraftRestoreFailed;

  /// Shown when the workspace context is not ready.
  ///
  /// In en, this message translates to:
  /// **'Your workspace is still loading. Try again.'**
  String get accWorkspaceLoading;

  /// Draft save failure.
  ///
  /// In en, this message translates to:
  /// **'This device could not save the draft. Nothing previously saved was overwritten. Try again.'**
  String get accReportDraftSaveFailed;

  /// Snackbar after returning from the scanner.
  ///
  /// In en, this message translates to:
  /// **'Use the scanned asset number to select the matching fleet record.'**
  String get accReportUseScannedAsset;

  /// Photo source sheet title.
  ///
  /// In en, this message translates to:
  /// **'Add close-up photo'**
  String get accReportAddCloseUpPhoto;

  /// Button.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get accReportTakePhoto;

  /// Button.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get accReportChooseGallery;

  /// Snackbar after submit.
  ///
  /// In en, this message translates to:
  /// **'Report saved to the offline queue.'**
  String get accReportQueued;

  /// Snackbar after submit with dropped fields.
  ///
  /// In en, this message translates to:
  /// **'Report queued. Some unsupported optional fields were kept in the intake notes.'**
  String get accReportQueuedWithNotes;

  /// Step subtitle.
  ///
  /// In en, this message translates to:
  /// **'Select the fleet asset involved in this incident.'**
  String get accReportStepAssetSubtitle;

  /// Step subtitle.
  ///
  /// In en, this message translates to:
  /// **'Record when, where and what happened.'**
  String get accReportStepIncidentSubtitle;

  /// Step subtitle.
  ///
  /// In en, this message translates to:
  /// **'Record only the people, safety, Najm and third-party facts needed at the scene.'**
  String get accReportStepPeopleSubtitle;

  /// Step subtitle.
  ///
  /// In en, this message translates to:
  /// **'Add one scene overview and one close-up for each marked damage area. Supporting documents are optional at intake.'**
  String get accReportStepEvidenceSubtitle;

  /// Step subtitle.
  ///
  /// In en, this message translates to:
  /// **'Add available supporting documents. Optional at intake.'**
  String get accReportStepDocumentsSubtitle;

  /// Step subtitle.
  ///
  /// In en, this message translates to:
  /// **'Check the exact report and send it to Fleet validation. Optional documents never block this submission.'**
  String get accReportStepReviewSubtitle;

  /// Button.
  ///
  /// In en, this message translates to:
  /// **'Scan QR / barcode'**
  String get accReportScanCode;

  /// Asset search match count.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 matching asset} other{{count} matching assets}}'**
  String accReportMatchingAssets(int count);

  /// Empty search result.
  ///
  /// In en, this message translates to:
  /// **'No matching fleet asset'**
  String get accReportNoMatchingAsset;

  /// Truncated search note.
  ///
  /// In en, this message translates to:
  /// **'Showing the first {shown} of {total} matches. {hidden} more results, refine your search.'**
  String accReportMatchOverflow(int shown, int total, int hidden);

  /// Offline fleet chip.
  ///
  /// In en, this message translates to:
  /// **'Showing saved fleet data'**
  String get accReportSavedFleetData;

  /// Button.
  ///
  /// In en, this message translates to:
  /// **'Change asset'**
  String get accReportChangeAsset;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Asset number (manual fallback)'**
  String get accReportManualAsset;

  /// Field hint.
  ///
  /// In en, this message translates to:
  /// **'Use only when a fleet match is unavailable'**
  String get accReportManualAssetHint;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Meter at incident'**
  String get accReportMeterAtIncident;

  /// Field hint.
  ///
  /// In en, this message translates to:
  /// **'Odometer or hour-meter reading'**
  String get accReportMeterHint;

  /// Field hint with the fleet odometer.
  ///
  /// In en, this message translates to:
  /// **'Fleet master: {km} km'**
  String accReportMeterFleetMaster(String km);

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Road / exact location'**
  String get accReportRoadLocation;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Incident date'**
  String get accReportIncidentDate;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Incident time'**
  String get accReportIncidentTime;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Incident site'**
  String get accReportIncidentSite;

  /// Field helper.
  ///
  /// In en, this message translates to:
  /// **'Editable incident site; independent of the locked fleet home site.'**
  String get accReportIncidentSiteHelper;

  /// Field hint.
  ///
  /// In en, this message translates to:
  /// **'Gate, road, project area or GPS description'**
  String get accReportRoadLocationHint;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Event type'**
  String get accReportEventType;

  /// Dropdown hint.
  ///
  /// In en, this message translates to:
  /// **'Select event type'**
  String get accReportSelectEventType;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Initial severity'**
  String get accReportInitialSeverity;

  /// Severity option.
  ///
  /// In en, this message translates to:
  /// **'Minor'**
  String get accSeverityMinor;

  /// Severity option.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get accSeverityModerate;

  /// Severity option.
  ///
  /// In en, this message translates to:
  /// **'Major / severe'**
  String get accSeverityMajorSevere;

  /// Severity option.
  ///
  /// In en, this message translates to:
  /// **'Fatal'**
  String get accSeverityFatal;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'What happened?'**
  String get accReportWhatHappened;

  /// Field hint.
  ///
  /// In en, this message translates to:
  /// **'Describe the sequence of events and immediate conditions'**
  String get accReportWhatHappenedHint;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Driver name'**
  String get accReportDriverName;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Driver employee / licence ID'**
  String get accReportDriverId;

  /// Yes/no question.
  ///
  /// In en, this message translates to:
  /// **'Were passengers involved?'**
  String get accReportPassengersInvolved;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Passenger count'**
  String get accReportPassengerCount;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Passenger details'**
  String get accReportPassengerDetails;

  /// Yes/no question.
  ///
  /// In en, this message translates to:
  /// **'Were there injuries?'**
  String get accReportInjuries;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Injury count'**
  String get accReportInjuryCount;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Injury details'**
  String get accReportInjuryDetails;

  /// Yes/no question.
  ///
  /// In en, this message translates to:
  /// **'Were emergency services contacted?'**
  String get accReportEmergencyServices;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Emergency response details'**
  String get accReportEmergencyDetails;

  /// Yes/no question.
  ///
  /// In en, this message translates to:
  /// **'Is the vehicle movable?'**
  String get accReportVehicleMovable;

  /// Yes/no question.
  ///
  /// In en, this message translates to:
  /// **'Is recovery / towing required?'**
  String get accReportRecoveryRequired;

  /// Yes/no question.
  ///
  /// In en, this message translates to:
  /// **'Is the vehicle safe to operate?'**
  String get accReportSafeToOperate;

  /// Yes/no question.
  ///
  /// In en, this message translates to:
  /// **'Was a third party involved?'**
  String get accReportThirdPartyInvolved;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Third-party name'**
  String get accReportThirdPartyName;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Third-party vehicle'**
  String get accReportThirdPartyVehicle;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Third-party plate'**
  String get accReportThirdPartyPlate;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Third-party contact'**
  String get accReportThirdPartyContact;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Third-party insurer'**
  String get accReportThirdPartyInsurer;

  /// Yes/no question.
  ///
  /// In en, this message translates to:
  /// **'Is a third-party invoice available?'**
  String get accReportThirdPartyInvoice;

  /// Field helper.
  ///
  /// In en, this message translates to:
  /// **'This is optional. If available, record only the invoice number; the Insurance team can request the file later.'**
  String get accReportThirdPartyInvoiceHelper;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Third-party invoice number'**
  String get accReportThirdPartyInvoiceNumber;

  /// Yes/no question.
  ///
  /// In en, this message translates to:
  /// **'Was a Najm case opened?'**
  String get accReportNajmOpened;

  /// Field helper.
  ///
  /// In en, this message translates to:
  /// **'Record only when Najm applies to this incident.'**
  String get accReportNajmHelper;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Najm reference'**
  String get accReportNajmReference;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Witness details'**
  String get accReportWitnessDetails;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Immediate action taken'**
  String get accReportImmediateAction;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Additional notes'**
  String get accReportAdditionalNotes;

  /// Review card title.
  ///
  /// In en, this message translates to:
  /// **'Ready to submit'**
  String get accReportReadyToSubmit;

  /// Review card title.
  ///
  /// In en, this message translates to:
  /// **'Missing before submission'**
  String get accReportMissingBeforeSubmit;

  /// Review chip.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get accReportComplete;

  /// Blank value read-out.
  ///
  /// In en, this message translates to:
  /// **'Not recorded'**
  String get accNotRecorded;

  /// Unanswered yes/no question.
  ///
  /// In en, this message translates to:
  /// **'Not answered'**
  String get accNotAnswered;

  /// Review row label.
  ///
  /// In en, this message translates to:
  /// **'Asset'**
  String get accReportReviewAsset;

  /// Review row label.
  ///
  /// In en, this message translates to:
  /// **'Incident'**
  String get accReportReviewIncident;

  /// Review row label.
  ///
  /// In en, this message translates to:
  /// **'Date and time'**
  String get accReportReviewDateTime;

  /// Review row label.
  ///
  /// In en, this message translates to:
  /// **'Site / location'**
  String get accReportReviewSiteLocation;

  /// Review row label.
  ///
  /// In en, this message translates to:
  /// **'What happened'**
  String get accReportReviewWhatHappened;

  /// Review row label.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get accReportReviewPeople;

  /// Review row value.
  ///
  /// In en, this message translates to:
  /// **'Driver {driver} · Injuries {injuries}'**
  String accReportReviewPeopleValue(String driver, String injuries);

  /// Review row label.
  ///
  /// In en, this message translates to:
  /// **'Damage marks'**
  String get accReportReviewDamageMarks;

  /// Review row label.
  ///
  /// In en, this message translates to:
  /// **'Focused photos'**
  String get accReportReviewFocusedPhotos;

  /// Review row value.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String accReportReviewPhotosValue(int done, int total);

  /// Review row label.
  ///
  /// In en, this message translates to:
  /// **'Optional documents'**
  String get accReportReviewOptionalDocuments;

  /// Review row value.
  ///
  /// In en, this message translates to:
  /// **'{count} attached'**
  String accReportReviewAttachedValue(int count);

  /// Review note.
  ///
  /// In en, this message translates to:
  /// **'Recipients, route and initial SLA are resolved by the configured accident workflow when this queued report syncs.'**
  String get accReportWorkflowResolvesOnSync;

  /// Draft status.
  ///
  /// In en, this message translates to:
  /// **'Draft auto-saves on device'**
  String get accReportDraftAutoSaves;

  /// Draft status.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes'**
  String get accReportDraftUnsaved;

  /// Draft status.
  ///
  /// In en, this message translates to:
  /// **'Saving draft…'**
  String get accReportDraftSaving;

  /// Draft status.
  ///
  /// In en, this message translates to:
  /// **'Draft saved on device'**
  String get accReportDraftSaved;

  /// Draft status with time.
  ///
  /// In en, this message translates to:
  /// **'Draft saved on device · {time}'**
  String accReportDraftSavedAt(String time);

  /// Draft status.
  ///
  /// In en, this message translates to:
  /// **'Draft save failed'**
  String get accReportDraftSaveFailedShort;

  /// Draft status.
  ///
  /// In en, this message translates to:
  /// **'Restoring saved draft…'**
  String get accReportDraftRestoring;

  /// Button.
  ///
  /// In en, this message translates to:
  /// **'Save and exit'**
  String get accReportSaveAndExit;

  /// Button.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get accReportBack;

  /// Button.
  ///
  /// In en, this message translates to:
  /// **'Submit accident'**
  String get accReportSubmit;

  /// Button.
  ///
  /// In en, this message translates to:
  /// **'Continue to incident details'**
  String get accReportContinueToIncident;

  /// Button.
  ///
  /// In en, this message translates to:
  /// **'Continue to evidence'**
  String get accReportContinueToEvidence;

  /// Button.
  ///
  /// In en, this message translates to:
  /// **'Save & Continue'**
  String get accReportSaveAndContinue;

  /// Vehicle picker result line.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 fleet result · search asset, fleet, plate, type, make, model or site} other{{count} fleet results · search asset, fleet, plate, type, make, model or site}}'**
  String accReportFleetResults(int count);

  /// Accident type.
  ///
  /// In en, this message translates to:
  /// **'Collision'**
  String get accTypeCollision;

  /// Accident type.
  ///
  /// In en, this message translates to:
  /// **'Rollover'**
  String get accTypeRollover;

  /// Accident type.
  ///
  /// In en, this message translates to:
  /// **'Rear-end'**
  String get accTypeRearEnd;

  /// Accident type.
  ///
  /// In en, this message translates to:
  /// **'Side-swipe'**
  String get accTypeSideSwipe;

  /// Accident type.
  ///
  /// In en, this message translates to:
  /// **'Reversing'**
  String get accTypeReversing;

  /// Accident type.
  ///
  /// In en, this message translates to:
  /// **'Fire'**
  String get accTypeFire;

  /// Accident type.
  ///
  /// In en, this message translates to:
  /// **'Vandalism'**
  String get accTypeVandalism;

  /// Accident type.
  ///
  /// In en, this message translates to:
  /// **'Weather'**
  String get accTypeWeather;

  /// Accident type.
  ///
  /// In en, this message translates to:
  /// **'Tyre failure'**
  String get accTypeTyreFailure;

  /// Accident type.
  ///
  /// In en, this message translates to:
  /// **'Mechanical'**
  String get accTypeMechanical;

  /// Accident type.
  ///
  /// In en, this message translates to:
  /// **'Near miss'**
  String get accTypeNearMiss;

  /// Accident type.
  ///
  /// In en, this message translates to:
  /// **'Property damage'**
  String get accTypePropertyDamage;

  /// Accident type.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get accTypeOther;

  /// Read-out for an accident field nobody has recorded.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get accNotSet;

  /// Error when an evidence file type is not supported.
  ///
  /// In en, this message translates to:
  /// **'That file is not supported.'**
  String get accErrorFileUnsupported;

  /// Error when a value failed validation.
  ///
  /// In en, this message translates to:
  /// **'Check the values and try again.'**
  String get accErrorCheckValues;

  /// Generic accident action failure.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get accErrorGeneric;

  /// Notify chip for a role that is only informed.
  ///
  /// In en, this message translates to:
  /// **'{role} (for visibility)'**
  String accNotifyForVisibility(String role);

  /// Evidence source option: camera.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get accTakePhoto;

  /// Evidence source option: device file.
  ///
  /// In en, this message translates to:
  /// **'Choose a file from the device'**
  String get accChooseDeviceFile;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Dispatch & Handover'**
  String get accDhDispatchHandover;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Repair route'**
  String get accDhRepairRoute;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Dispatch status'**
  String get accDhDispatchStatus;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Transit elapsed'**
  String get accDhTransitElapsed;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Vendor repair SLA'**
  String get accDhVendorRepairSla;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'SLA unavailable'**
  String get accDhSlaUnavailable;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Vendor SLA starts only after signed vehicle acceptance.'**
  String get accDhVendorSlaStartsOnlyAfterSigned;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'The SLA clock starts when the workshop signs vehicle acceptance.'**
  String get accDhTheSlaClockStartsWhenThe;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get accDhRetry;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Dispatch legs are not provisioned on this database yet. Dispatch details, handover condition and the workshop receipt cannot be recorded until the migration is applied.'**
  String get accDhDispatchLegsAreNotProvisionedOn;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Vendor contact fields are not provisioned yet; only the workshop name is stored.'**
  String get accDhVendorContactFieldsAreNotProvisioned;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'After acceptance, vendor can add inspection details, quotation, parts, schedule and progress in its own workspace. PO is created only after quotation review and approval.'**
  String get accDhAfterAcceptanceVendorCanAddInspection;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Open case timeline'**
  String get accDhOpenCaseTimeline;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Open workshop assessment'**
  String get accDhOpenWorkshopAssessment;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get accDhNotStarted;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Met'**
  String get accDhMet;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Breached'**
  String get accDhBreached;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get accDhPaused;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get accDhRunning;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get accDhCancelled;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Started, no SLA target'**
  String get accDhStartedNoSlaTarget;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Destination and vendor'**
  String get accDhDestinationAndVendor;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Workshop name'**
  String get accDhWorkshopName;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get accDhCity;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Vendor contact name'**
  String get accDhVendorContactName;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get accDhPhone;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get accDhEmail;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Workshop registration / tax no.'**
  String get accDhWorkshopRegistrationTaxNo;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Assigned vendor inspector'**
  String get accDhAssignedVendorInspector;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get accDhUnassigned;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Edit vendor details'**
  String get accDhEditVendorDetails;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Contact workshop'**
  String get accDhContactWorkshop;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get accDhCancel;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Save vendor'**
  String get accDhSaveVendor;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Dispatch details'**
  String get accDhDispatchDetails;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Sent by'**
  String get accDhSentBy;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Departure'**
  String get accDhDeparture;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Carrier'**
  String get accDhCarrier;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get accDhDriver;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Recovery vehicle'**
  String get accDhRecoveryVehicle;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Origin'**
  String get accDhOrigin;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get accDhDestination;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Estimated arrival'**
  String get accDhEstimatedArrival;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Live status'**
  String get accDhLiveStatus;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Record dispatch'**
  String get accDhRecordDispatch;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Odometer (km)'**
  String get accDhOdometerKm;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Engine hours'**
  String get accDhEngineHours;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Fuel %'**
  String get accDhFuel;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Keys'**
  String get accDhKeys;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Documents sent (one per line)'**
  String get accDhDocumentsSentOnePerLine;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Accessories / checklist (one per line)'**
  String get accDhAccessoriesChecklistOnePerLine;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Outgoing damage photos'**
  String get accDhOutgoingDamagePhotos;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Outgoing condition signed by'**
  String get accDhOutgoingConditionSignedBy;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Outgoing signature'**
  String get accDhOutgoingSignature;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Save dispatch'**
  String get accDhSaveDispatch;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Vehicle handover condition'**
  String get accDhVehicleHandoverCondition;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Odometer'**
  String get accDhOdometer;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Fuel'**
  String get accDhFuel2;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Documents sent'**
  String get accDhDocumentsSent;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'documents'**
  String get accDhDocuments;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Accessories / checklist'**
  String get accDhAccessoriesChecklist;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'items'**
  String get accDhItems;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'photos'**
  String get accDhPhotos;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Workshop receipt'**
  String get accDhWorkshopReceipt;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Completed by vendor'**
  String get accDhCompletedByVendor;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Arrived'**
  String get accDhArrived;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Received by'**
  String get accDhReceivedBy;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Incoming odometer'**
  String get accDhIncomingOdometer;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Incoming engine hours'**
  String get accDhIncomingEngineHours;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Incoming fuel'**
  String get accDhIncomingFuel;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Condition matches dispatch'**
  String get accDhConditionMatchesDispatch;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get accDhYes;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get accDhNo;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Additional damage / remarks'**
  String get accDhAdditionalDamageRemarks;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Receiving photos'**
  String get accDhReceivingPhotos;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Custody accepted'**
  String get accDhCustodyAccepted;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Vendor receiver signature'**
  String get accDhVendorReceiverSignature;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Sender / driver signature'**
  String get accDhSenderDriverSignature;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Completed by vendor'**
  String get accDhCompletedByVendor2;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'No dispatch leg is recorded yet. Record the dispatch first; the receipt is signed against it.'**
  String get accDhNoDispatchLegIsRecordedYet;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Arrived date / time *'**
  String get accDhArrivedDateTime;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Received by (name) *'**
  String get accDhReceivedByName;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Designation *'**
  String get accDhDesignation;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Incoming odometer (km)'**
  String get accDhIncomingOdometerKm;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Incoming fuel %'**
  String get accDhIncomingFuel2;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Upload receiving photos *'**
  String get accDhUploadReceivingPhotos;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Upload signed handover paper *'**
  String get accDhUploadSignedHandoverPaper;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Vendor receiver signature *'**
  String get accDhVendorReceiverSignature2;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Sender / driver signature (captured)'**
  String get accDhSenderDriverSignatureCaptured;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'I accept custody of this vehicle'**
  String get accDhIAcceptCustodyOfThisVehicle;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Sign and accept vehicle'**
  String get accDhSignAndAcceptVehicle;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Complete all required fields to enable'**
  String get accDhCompleteAllRequiredFieldsToEnable;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get accDhMissing;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Arrived date / time'**
  String get accDhArrivedDateTime2;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Designation'**
  String get accDhDesignation2;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Signed handover paper'**
  String get accDhSignedHandoverPaper;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Vendor receiver signature'**
  String get accDhVendorReceiverSignature3;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Custody checkbox'**
  String get accDhCustodyCheckbox;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get accDhComplete;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get accDhNext;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get accDhPending;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Dispatched'**
  String get accDhDispatched;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Arrived'**
  String get accDhArrived2;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Signed acceptance'**
  String get accDhSignedAcceptance;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Vendor assessment / quotation starts'**
  String get accDhVendorAssessmentQuotationStarts;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Pick'**
  String get accDhPick;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Use now'**
  String get accDhUseNow;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'attached'**
  String get accDhAttached;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get accDhCamera;

  /// Accident workspace copy (accident_ws_dispatch_handover.dart).
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get accDhGallery;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'Add timeline note'**
  String get accTlAddTimelineNote;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get accTlNote;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'Save note'**
  String get accTlSaveNote;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'Notify participants'**
  String get accTlNotifyParticipants;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'This logs the notification on the case ledger. Delivery to people is done by the server notification engine.'**
  String get accTlThisLogsTheNotificationOnThe;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get accTlSubject;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get accTlMessage;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'Log notification'**
  String get accTlLogNotification;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'Manage recipient groups'**
  String get accTlManageRecipientGroups;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'Recipients are set by Admin per event and role. The groups below are the roles each event reaches; membership comes from user profiles.'**
  String get accTlRecipientsAreSetByAdminPer;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'Visibility'**
  String get accTlVisibility;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get accTlTime;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'By'**
  String get accTlBy;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get accTlTo;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get accTlStatus;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'Elapsed'**
  String get accTlElapsed;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'Case timeline & notifications'**
  String get accTlCaseTimelineNotifications;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get accTlOpen;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'Current owner'**
  String get accTlCurrentOwner;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'Next SLA'**
  String get accTlNextSla;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'Due in'**
  String get accTlDueIn;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'Add timeline note'**
  String get accTlAddTimelineNote2;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'Notify participants'**
  String get accTlNotifyParticipants2;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'not provisioned yet on this database'**
  String get accTlNotProvisionedYetOnThisDatabase;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'could not be read; the feed omits it'**
  String get accTlCouldNotBeReadTheFeed;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'Communications'**
  String get accTlCommunications;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'Evidence'**
  String get accTlEvidence;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'SLA clocks'**
  String get accTlSlaClocks;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'Dispatch leg'**
  String get accTlDispatchLeg;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'GPS fix'**
  String get accTlGpsFix;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get accTlTimeline;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get accTlNotifications;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'Participants'**
  String get accTlParticipants;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get accTlAll;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get accTlActions;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get accTlDocuments;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'SLA'**
  String get accTlSla;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'Emails'**
  String get accTlEmails;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get accTlCompleted;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'In transit'**
  String get accTlInTransit;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'No recorded events for this filter.'**
  String get accTlNoRecordedEventsForThisFilter;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'Notification delivery log'**
  String get accTlNotificationDeliveryLog;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'No notifications recorded for this case.'**
  String get accTlNoNotificationsRecordedForThisCase;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'Trigger'**
  String get accTlTrigger;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'Recipients'**
  String get accTlRecipients;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'Channel'**
  String get accTlChannel;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'Show status'**
  String get accTlShowStatus;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'View all notifications'**
  String get accTlViewAllNotifications;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'Manage recipient groups'**
  String get accTlManageRecipientGroups2;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'Recipients are set by Admin per event and role.'**
  String get accTlRecipientsAreSetByAdminPer2;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'Participants and ownership'**
  String get accTlParticipantsAndOwnership;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'by'**
  String get accTlBy2;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'to'**
  String get accTlTo2;

  /// Accident workspace copy (accident_ws_timeline.dart).
  ///
  /// In en, this message translates to:
  /// **'SLA met'**
  String get accTlSlaMet;

  /// Dispatch workspace save failure.
  ///
  /// In en, this message translates to:
  /// **'The change could not be saved. Try again.'**
  String get accDhChangeNotSaved;

  /// Dispatch workspace contact failure.
  ///
  /// In en, this message translates to:
  /// **'The workshop contact could not be opened on this device.'**
  String get accDhContactOpenFailed;

  /// Validation.
  ///
  /// In en, this message translates to:
  /// **'Record the departure time first.'**
  String get accDhRecordDepartureFirst;

  /// Timeline load failure.
  ///
  /// In en, this message translates to:
  /// **'The timeline could not be loaded. Try again.'**
  String get accTlLoadFailed;

  /// SLA overdue read-out.
  ///
  /// In en, this message translates to:
  /// **'Overdue {elapsed}'**
  String accTlOverdueBy(String elapsed);

  /// Tyre records header: exact number of tyres matching the current tab and filters
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No tyres} =1{1 tyre} other{{count} tyres}}'**
  String tyreMockRecordsCount(int count);

  /// Tyre records status tab and filter value: every status
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get tyreMockTabAll;

  /// Tyre records tab: tyres currently fitted to a vehicle (status Active)
  ///
  /// In en, this message translates to:
  /// **'Installed'**
  String get tyreMockTabInstalled;

  /// Tyre records tab: tyres taken off a vehicle
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get tyreMockTabRemoved;

  /// Tyre records tab: scrapped tyres
  ///
  /// In en, this message translates to:
  /// **'Scrapped'**
  String get tyreMockTabScrapped;

  /// Tyre records status line for the Installed tab
  ///
  /// In en, this message translates to:
  /// **'Showing installed tyres'**
  String get tyreMockShowingInstalled;

  /// Tyre records status line for the Removed tab
  ///
  /// In en, this message translates to:
  /// **'Showing removed tyres'**
  String get tyreMockShowingRemoved;

  /// Tyre records status line for the Scrapped tab
  ///
  /// In en, this message translates to:
  /// **'Showing scrapped tyres'**
  String get tyreMockShowingScrapped;

  /// Tyre records status line for the All tab
  ///
  /// In en, this message translates to:
  /// **'Showing all tyres'**
  String get tyreMockShowingAll;

  /// When the tyre records list last loaded, on this device clock
  ///
  /// In en, this message translates to:
  /// **'Loaded {time}'**
  String tyreMockLoadedAt(String time);

  /// Tooltip for the tyre records sort menu
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get tyreMockSortTooltip;

  /// Sort tyre records by most recent fitment date first
  ///
  /// In en, this message translates to:
  /// **'Newest fitted'**
  String get tyreMockSortNewest;

  /// Sort tyre records by oldest fitment date first
  ///
  /// In en, this message translates to:
  /// **'Oldest fitted'**
  String get tyreMockSortOldest;

  /// Tyre records filter pill showing the chosen site
  ///
  /// In en, this message translates to:
  /// **'Site: {value}'**
  String tyreMockSitePill(String value);

  /// Tyre records filter pill showing the chosen risk level
  ///
  /// In en, this message translates to:
  /// **'Risk: {value}'**
  String tyreMockRiskPill(String value);

  /// Tyre record card metric: fitment date
  ///
  /// In en, this message translates to:
  /// **'Fitted'**
  String get tyreMockMetricFitted;

  /// Tyre record card metric: removal date
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get tyreMockMetricRemoved;

  /// Tyre record card metric: last recorded tread depth
  ///
  /// In en, this message translates to:
  /// **'Tread'**
  String get tyreMockMetricTread;

  /// Tyre record card metric: distance the tyre has run
  ///
  /// In en, this message translates to:
  /// **'Km run'**
  String get tyreMockMetricKmRun;

  /// A distance in kilometres
  ///
  /// In en, this message translates to:
  /// **'{value} km'**
  String tyreMockKmValue(String value);

  /// A machine hour meter reading
  ///
  /// In en, this message translates to:
  /// **'{value} h'**
  String tyreMockHoursValue(String value);

  /// Button: scan or search a tyre serial number
  ///
  /// In en, this message translates to:
  /// **'Scan tyre serial'**
  String get tyreMockScanSerial;

  /// Title of the tyre capture step of an inspection
  ///
  /// In en, this message translates to:
  /// **'Tyre inspection'**
  String get tyreMockInspectionTitle;

  /// Label above the tyre inspection progress bar
  ///
  /// In en, this message translates to:
  /// **'Inspection progress'**
  String get tyreMockInspectionProgress;

  /// Share of tyre positions checked on this inspection
  ///
  /// In en, this message translates to:
  /// **'{percent}% complete'**
  String tyreMockProgressComplete(int percent);

  /// Label for the odometer or hour meter reading entered on this inspection
  ///
  /// In en, this message translates to:
  /// **'Machine meter'**
  String get tyreMockMachineMeter;

  /// Tyre inspection panel: go to the previous tyre position
  ///
  /// In en, this message translates to:
  /// **'Previous tyre'**
  String get tyreMockPreviousTyre;

  /// Tyre inspection panel: go to the next tyre position
  ///
  /// In en, this message translates to:
  /// **'Next tyre'**
  String get tyreMockNextTyre;

  /// Fleet list class tab: road vehicles
  ///
  /// In en, this message translates to:
  /// **'Vehicles'**
  String get fleetMockClassVehicles;

  /// Fleet list class tab: mobile plant
  ///
  /// In en, this message translates to:
  /// **'Plant and equipment'**
  String get fleetMockClassPlant;

  /// Fleet list class tab: stationary equipment
  ///
  /// In en, this message translates to:
  /// **'Stationary'**
  String get fleetMockClassStationary;

  /// Fleet list header count of active assets
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No active assets} =1{1 active asset} other{{count} active assets}}'**
  String fleetMockActiveAssets(int count);

  /// Fleet list scope line when no site filter
  ///
  /// In en, this message translates to:
  /// **'All authorized sites'**
  String get fleetMockScopeAllSites;

  /// Fleet list scope line when no country is active
  ///
  /// In en, this message translates to:
  /// **'All countries'**
  String get fleetMockScopeAllCountries;

  /// Fleet list bottom action
  ///
  /// In en, this message translates to:
  /// **'Scan asset QR'**
  String get fleetMockScanAssetQr;

  /// Vehicle 360 tab
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get fleetMockTabTimeline;

  /// Vehicle 360 tab
  ///
  /// In en, this message translates to:
  /// **'Costs'**
  String get fleetMockTabCosts;

  /// Period option
  ///
  /// In en, this message translates to:
  /// **'This year to date'**
  String get fleetMockPeriodYtd;

  /// Period option
  ///
  /// In en, this message translates to:
  /// **'Last 12 months'**
  String get fleetMockPeriod12m;

  /// Period option
  ///
  /// In en, this message translates to:
  /// **'Last 90 days'**
  String get fleetMockPeriod90d;

  /// Period option
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get fleetMockPeriod30d;

  /// Timeline filter
  ///
  /// In en, this message translates to:
  /// **'All events'**
  String get fleetMockTimelineAll;

  /// Timeline filter
  ///
  /// In en, this message translates to:
  /// **'Work orders'**
  String get fleetMockTimelineWorkOrders;

  /// Timeline filter
  ///
  /// In en, this message translates to:
  /// **'Inspections'**
  String get fleetMockTimelineInspections;

  /// Timeline filter
  ///
  /// In en, this message translates to:
  /// **'Washes'**
  String get fleetMockTimelineWashes;

  /// Timeline filter
  ///
  /// In en, this message translates to:
  /// **'Tyres'**
  String get fleetMockTimelineTyres;

  /// Timeline filter
  ///
  /// In en, this message translates to:
  /// **'Accidents'**
  String get fleetMockTimelineAccidents;

  /// Timeline event title
  ///
  /// In en, this message translates to:
  /// **'Job card opened'**
  String get fleetMockEventWorkOrder;

  /// Timeline event title
  ///
  /// In en, this message translates to:
  /// **'Tyre inspection'**
  String get fleetMockEventInspection;

  /// Timeline event title
  ///
  /// In en, this message translates to:
  /// **'Vehicle wash'**
  String get fleetMockEventWash;

  /// Timeline event title
  ///
  /// In en, this message translates to:
  /// **'Tyre fitted'**
  String get fleetMockEventTyreFitted;

  /// Timeline event title
  ///
  /// In en, this message translates to:
  /// **'Tyre removed'**
  String get fleetMockEventTyreRemoved;

  /// Timeline event title
  ///
  /// In en, this message translates to:
  /// **'Accident reported'**
  String get fleetMockEventAccident;

  /// Timeline wash photo count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 photo} other{{count} photos}}'**
  String fleetMockEventPhotos(int count);

  /// Timeline empty title
  ///
  /// In en, this message translates to:
  /// **'No history in this period'**
  String get fleetMockTimelineEmptyTitle;

  /// Timeline empty body
  ///
  /// In en, this message translates to:
  /// **'Nothing was recorded for this asset in the selected period.'**
  String get fleetMockTimelineEmptyBody;

  /// Timeline partial failure notice
  ///
  /// In en, this message translates to:
  /// **'Some history could not be loaded. The list may be incomplete.'**
  String get fleetMockTimelinePartial;

  /// Vehicle 360 costs card title
  ///
  /// In en, this message translates to:
  /// **'Financial snapshot'**
  String get fleetMockSnapshotTitle;

  /// Link to the financial report
  ///
  /// In en, this message translates to:
  /// **'Open full financial report'**
  String get fleetMockOpenFinReport;

  /// Financial report screen title
  ///
  /// In en, this message translates to:
  /// **'Financial report'**
  String get fleetMockFinReportTitle;

  /// Financial report scope line
  ///
  /// In en, this message translates to:
  /// **'Single-asset report, values shown only in {currency}'**
  String fleetMockFinScopeNote(String currency);

  /// Comparison label
  ///
  /// In en, this message translates to:
  /// **'vs same period {year}'**
  String fleetMockFinVsYear(String year);

  /// KPI label
  ///
  /// In en, this message translates to:
  /// **'Total operating cost'**
  String get fleetMockFinTotalOperating;

  /// KPI label: cost excluding tyres
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get fleetMockFinMaintenance;

  /// KPI label
  ///
  /// In en, this message translates to:
  /// **'Cost per km'**
  String get fleetMockFinCostPerKm;

  /// KPI label
  ///
  /// In en, this message translates to:
  /// **'Cost per engine hour'**
  String get fleetMockFinCostPerHour;

  /// KPI label: breakdown hours
  ///
  /// In en, this message translates to:
  /// **'Downtime'**
  String get fleetMockFinDowntime;

  /// Hours value
  ///
  /// In en, this message translates to:
  /// **'{hours} hours'**
  String fleetMockFinHours(String hours);

  /// A figure with no measured basis
  ///
  /// In en, this message translates to:
  /// **'Not measurable'**
  String get fleetMockFinNotMeasurable;

  /// Why cost per km is not measurable
  ///
  /// In en, this message translates to:
  /// **'Needs two odometer readings in the period'**
  String get fleetMockFinNoKmReadings;

  /// No value recorded
  ///
  /// In en, this message translates to:
  /// **'Not recorded'**
  String get fleetMockFinNotRecorded;

  /// No prior-year data
  ///
  /// In en, this message translates to:
  /// **'No data for comparison'**
  String get fleetMockFinNoComparison;

  /// Chart title
  ///
  /// In en, this message translates to:
  /// **'Cost trend'**
  String get fleetMockFinCostTrend;

  /// Chart legend
  ///
  /// In en, this message translates to:
  /// **'Monthly cost ({currency})'**
  String fleetMockFinMonthlyCost(String currency);

  /// Section title
  ///
  /// In en, this message translates to:
  /// **'Cost composition'**
  String get fleetMockFinComposition;

  /// Cost bucket
  ///
  /// In en, this message translates to:
  /// **'Spare parts'**
  String get fleetMockFinBucketParts;

  /// Cost bucket
  ///
  /// In en, this message translates to:
  /// **'Oil and lubricants'**
  String get fleetMockFinBucketLubricants;

  /// Cost bucket
  ///
  /// In en, this message translates to:
  /// **'Tyres'**
  String get fleetMockFinBucketTyres;

  /// Cost bucket
  ///
  /// In en, this message translates to:
  /// **'Labour'**
  String get fleetMockFinBucketLabour;

  /// Section title
  ///
  /// In en, this message translates to:
  /// **'Recent cost entries'**
  String get fleetMockFinRecentEntries;

  /// Expand cost entries
  ///
  /// In en, this message translates to:
  /// **'View all cost entries ({count})'**
  String fleetMockFinViewAll(int count);

  /// Collapse cost entries
  ///
  /// In en, this message translates to:
  /// **'Show fewer'**
  String get fleetMockFinShowFewer;

  /// Number of grid lines in an entry
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 line} other{{count} lines}}'**
  String fleetMockFinLines(int count);

  /// Export the report as PDF
  ///
  /// In en, this message translates to:
  /// **'Export report'**
  String get fleetMockFinExport;

  /// Export failure
  ///
  /// In en, this message translates to:
  /// **'The report could not be exported. Try again.'**
  String get fleetMockFinExportError;

  /// Empty cost state title
  ///
  /// In en, this message translates to:
  /// **'No cost recorded'**
  String get fleetMockFinNoCostTitle;

  /// Empty cost state body
  ///
  /// In en, this message translates to:
  /// **'No expense lines or job card labour were recorded for this asset in the selected period.'**
  String get fleetMockFinNoCostBody;

  /// Mixed currency state title
  ///
  /// In en, this message translates to:
  /// **'More than one currency'**
  String get fleetMockFinMixedTitle;

  /// Mixed currency state body
  ///
  /// In en, this message translates to:
  /// **'This asset\'s cost lines use {currencies}. Totals are never added across currencies. Choose one country to see its figures.'**
  String fleetMockFinMixedBody(String currencies);

  /// Labour could not be read or no country scope
  ///
  /// In en, this message translates to:
  /// **'Labour from job cards is not included.'**
  String get fleetMockFinLabourMissing;

  /// Where the report figures come from
  ///
  /// In en, this message translates to:
  /// **'Parts, oil and tyres from the expense grid. Labour and downtime from job cards. No budget is recorded for this asset.'**
  String get fleetMockFinSourceNote;

  /// Meter summary label
  ///
  /// In en, this message translates to:
  /// **'Meters in period'**
  String get fleetMockFinMeters;

  /// Measured km in period
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get fleetMockFinDistance;

  /// Measured engine hours in period
  ///
  /// In en, this message translates to:
  /// **'Engine hours'**
  String get fleetMockFinRunningHours;

  /// Field plan site filter: no site selected
  ///
  /// In en, this message translates to:
  /// **'All assigned sites'**
  String get myWorkAllSites;

  /// Checklist draft progress
  ///
  /// In en, this message translates to:
  /// **'{answered}/{total} answered'**
  String myWorkAnswered(int answered, int total);

  /// Approval queues card title
  ///
  /// In en, this message translates to:
  /// **'Approval queues'**
  String get myWorkApprovalQueues;

  /// Corrective action detail label
  ///
  /// In en, this message translates to:
  /// **'Assigned to'**
  String get myWorkAssignedTo;

  /// Checklist approval queue tile
  ///
  /// In en, this message translates to:
  /// **'General checklist approvals'**
  String get myWorkChecklistApprovals;

  /// Completed tab empty title
  ///
  /// In en, this message translates to:
  /// **'No completed work yet'**
  String get myWorkCompletedEmpty;

  /// Languages a checklist carries besides English
  ///
  /// In en, this message translates to:
  /// **'{languages} content available'**
  String myWorkContentAvailable(String languages);

  /// Checklist content language selector title
  ///
  /// In en, this message translates to:
  /// **'Checklist content language'**
  String get myWorkContentLanguage;

  /// Field plan empty day
  ///
  /// In en, this message translates to:
  /// **'Nothing planned for this day'**
  String get myWorkDayEmpty;

  /// Draft on device indicator
  ///
  /// In en, this message translates to:
  /// **'Draft saved'**
  String get myWorkDraftSaved;

  /// Due date label
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String myWorkDueOn(String date);

  /// Due today label
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get myWorkDueToday;

  /// Empty state body
  ///
  /// In en, this message translates to:
  /// **'Work assigned to you or your role appears here.'**
  String get myWorkEmptyBody;

  /// Empty state with search or filter
  ///
  /// In en, this message translates to:
  /// **'No work matches this filter'**
  String get myWorkEmptyFiltered;

  /// Empty state title
  ///
  /// In en, this message translates to:
  /// **'Nothing assigned'**
  String get myWorkEmptyTitle;

  /// Field plan screen title
  ///
  /// In en, this message translates to:
  /// **'Today\'s field plan'**
  String get myWorkFieldPlanTitle;

  /// Filter menu: all types
  ///
  /// In en, this message translates to:
  /// **'All types'**
  String get myWorkFilterAll;

  /// Filter button tooltip
  ///
  /// In en, this message translates to:
  /// **'Filter by type'**
  String get myWorkFilterTooltip;

  /// Work history link
  ///
  /// In en, this message translates to:
  /// **'View my work history'**
  String get myWorkHistory;

  /// Inspection approval queue tile
  ///
  /// In en, this message translates to:
  /// **'Tyre inspection approvals'**
  String get myWorkInspectionApprovals;

  /// Work kind label
  ///
  /// In en, this message translates to:
  /// **'Checklist'**
  String get myWorkKindChecklist;

  /// Work kind label
  ///
  /// In en, this message translates to:
  /// **'Corrective action'**
  String get myWorkKindCorrective;

  /// Work kind label
  ///
  /// In en, this message translates to:
  /// **'Checklist draft'**
  String get myWorkKindDraft;

  /// Work kind label
  ///
  /// In en, this message translates to:
  /// **'Tyre inspection'**
  String get myWorkKindInspection;

  /// Work kind label
  ///
  /// In en, this message translates to:
  /// **'Work order'**
  String get myWorkKindWorkOrder;

  /// Overdue duration in days
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String myWorkLateDays(int count);

  /// Overdue duration in hours
  ///
  /// In en, this message translates to:
  /// **'{count} h'**
  String myWorkLateHours(int count);

  /// Overdue duration in minutes
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String myWorkLateMinutes(int count);

  /// Load error message
  ///
  /// In en, this message translates to:
  /// **'My work could not be loaded right now.'**
  String get myWorkLoadError;

  /// Item without due date
  ///
  /// In en, this message translates to:
  /// **'No due date'**
  String get myWorkNoDueDate;

  /// Missing value
  ///
  /// In en, this message translates to:
  /// **'Not recorded'**
  String get myWorkNotRecorded;

  /// Overdue prefix
  ///
  /// In en, this message translates to:
  /// **'Overdue by'**
  String get myWorkOverdueBy;

  /// Partial load banner
  ///
  /// In en, this message translates to:
  /// **'Some work could not be checked: {sources}.'**
  String myWorkPartial(String sources);

  /// Priority label
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get myWorkPriority;

  /// Report issue button
  ///
  /// In en, this message translates to:
  /// **'Report an issue'**
  String get myWorkReportIssue;

  /// Resume action
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get myWorkResume;

  /// Retry action
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get myWorkRetry;

  /// Search field hint
  ///
  /// In en, this message translates to:
  /// **'Search task, asset or site'**
  String get myWorkSearchHint;

  /// Search button tooltip
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get myWorkSearchTooltip;

  /// Upcoming group label
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get myWorkSectionComingUp;

  /// Section label
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get myWorkSectionCompleted;

  /// Section label
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get myWorkSectionDueToday;

  /// Section label
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get myWorkSectionInProgress;

  /// Section label
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get myWorkSectionOverdue;

  /// Section label
  ///
  /// In en, this message translates to:
  /// **'Work orders'**
  String get myWorkSectionWorkOrders;

  /// Source name in partial banner
  ///
  /// In en, this message translates to:
  /// **'approval queues'**
  String get myWorkSourceApprovals;

  /// Source name in partial banner
  ///
  /// In en, this message translates to:
  /// **'checklists'**
  String get myWorkSourceChecklists;

  /// Source name in partial banner
  ///
  /// In en, this message translates to:
  /// **'corrective actions'**
  String get myWorkSourceCorrective;

  /// Source name in partial banner
  ///
  /// In en, this message translates to:
  /// **'drafts on this device'**
  String get myWorkSourceDrafts;

  /// Source name in partial banner
  ///
  /// In en, this message translates to:
  /// **'inspection plans'**
  String get myWorkSourcePlans;

  /// Source name in partial banner
  ///
  /// In en, this message translates to:
  /// **'work orders'**
  String get myWorkSourceWorkOrders;

  /// Start action
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get myWorkStart;

  /// Start inspection action
  ///
  /// In en, this message translates to:
  /// **'Start inspection'**
  String get myWorkStartInspection;

  /// Stat label
  ///
  /// In en, this message translates to:
  /// **'Assigned'**
  String get myWorkStatAssigned;

  /// Stat label
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get myWorkStatCompleted;

  /// Stat label
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get myWorkStatDueToday;

  /// Stat label
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get myWorkStatOverdue;

  /// Stat label
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get myWorkStatTasks;

  /// State chip
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get myWorkStateCompleted;

  /// State chip
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get myWorkStateDueToday;

  /// State chip
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get myWorkStateInProgress;

  /// State chip
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get myWorkStateOverdue;

  /// State chip
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get myWorkStateUpcoming;

  /// Status label
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get myWorkStatus;

  /// Pending offline queue count
  ///
  /// In en, this message translates to:
  /// **'{count} waiting to sync'**
  String myWorkSyncPending(int count);

  /// Tab label
  ///
  /// In en, this message translates to:
  /// **'Assigned'**
  String get myWorkTabAssigned;

  /// Tab label
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get myWorkTabCompleted;

  /// Tab label
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get myWorkTabInProgress;

  /// My tasks screen title
  ///
  /// In en, this message translates to:
  /// **'My tasks'**
  String get myWorkTasksTitle;

  /// Tag on inspection plan rows
  ///
  /// In en, this message translates to:
  /// **'Specialised tyre workflow'**
  String get myWorkTyreWorkflowTag;

  /// View action
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get myWorkView;

  /// Checklist hub: assignment due today.
  ///
  /// In en, this message translates to:
  /// **'Due now'**
  String get clMockDueNow;

  /// Checklist hub: assignment due tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Due tomorrow'**
  String get clMockDueTomorrow;

  /// Checklist hub: assignment due on a later day.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String clMockDueOn(String date);

  /// Checklist cadence from min_interval_days = 1.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get clMockCadenceDaily;

  /// Checklist cadence from min_interval_days = 7.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get clMockCadenceWeekly;

  /// Checklist cadence of about a month.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get clMockCadenceMonthly;

  /// Checklist cadence of any other number of days.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Every day} other{Every {count} days}}'**
  String clMockCadenceEveryDays(int count);

  /// Checklist hub row that opens the meter log for the asset.
  ///
  /// In en, this message translates to:
  /// **'Odometer & hour-meter reading'**
  String get clMockMeterRowTitle;

  /// Last odometer reading date for the asset.
  ///
  /// In en, this message translates to:
  /// **'Last recorded {date}'**
  String clMockMeterLastRecorded(String date);

  /// No odometer reading found for the asset.
  ///
  /// In en, this message translates to:
  /// **'No reading recorded yet'**
  String get clMockMeterNoReading;

  /// Button that opens the meter log.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get clMockMeterRecord;

  /// Chip on the tyre inspection row: inspections awaiting sign-off.
  ///
  /// In en, this message translates to:
  /// **'Pending approval'**
  String get clMockPendingApproval;

  /// Checklist approval status when it is the reviewer's turn.
  ///
  /// In en, this message translates to:
  /// **'Awaiting your approval'**
  String get clMockAwaitingYourApproval;

  /// Label above the signed-in reviewer name.
  ///
  /// In en, this message translates to:
  /// **'Reviewer'**
  String get clMockReviewerLabel;

  /// When the checklist was submitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted {date}'**
  String clMockSubmittedOn(String date);

  /// Who filled in the checklist.
  ///
  /// In en, this message translates to:
  /// **'Filled by {name}'**
  String clMockFilledBy(String name);

  /// The person who filled the sheet signed it.
  ///
  /// In en, this message translates to:
  /// **'Operator signature captured'**
  String get clMockOperatorSignatureCaptured;

  /// The sheet carries no operator signature.
  ///
  /// In en, this message translates to:
  /// **'No operator signature'**
  String get clMockOperatorSignatureMissing;

  /// Sign-off ladder: the rung waiting now.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get clMockRungInProgress;

  /// Sign-off ladder: a rung not reached yet.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get clMockRungPending;

  /// Checklist approval outcome card title.
  ///
  /// In en, this message translates to:
  /// **'Inspection outcome'**
  String get clMockInspectionOutcome;

  /// Count of passed checks.
  ///
  /// In en, this message translates to:
  /// **'Pass'**
  String get clMockPass;

  /// Count of failed checks.
  ///
  /// In en, this message translates to:
  /// **'Fail'**
  String get clMockFail;

  /// Count of not-applicable checks.
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get clMockNotApplicable;

  /// Shown when no field has a pass/fail meaning.
  ///
  /// In en, this message translates to:
  /// **'This sheet has no pass or fail checks'**
  String get clMockNoChecksScored;

  /// Required fields answered over total.
  ///
  /// In en, this message translates to:
  /// **'Required fields'**
  String get clMockRequiredFields;

  /// Photos attached count.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get clMockPhotos;

  /// Signatures captured count.
  ///
  /// In en, this message translates to:
  /// **'Signatures'**
  String get clMockSignatures;

  /// Card listing failed checks.
  ///
  /// In en, this message translates to:
  /// **'Findings requiring review'**
  String get clMockFindingsTitle;

  /// Operator note on a failed check.
  ///
  /// In en, this message translates to:
  /// **'Note: {note}'**
  String clMockFindingNote(String note);

  /// Photos attached to a finding or sheet.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No photos attached} =1{1 photo attached} other{{count} photos attached}}'**
  String clMockPhotosAttached(int count);

  /// Answers that come before the first section heading.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get clMockSectionGeneral;

  /// Section summary: failed checks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 finding} other{{count} findings}}'**
  String clMockSectionFindings(int count);

  /// Section summary: checks passed.
  ///
  /// In en, this message translates to:
  /// **'{passed}/{total} passed'**
  String clMockSectionPassed(int passed, int total);

  /// Section summary: every field answered.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get clMockSectionComplete;

  /// Section summary: fields answered.
  ///
  /// In en, this message translates to:
  /// **'{answered}/{total} answered'**
  String clMockSectionAnswered(int answered, int total);

  /// Opens every section.
  ///
  /// In en, this message translates to:
  /// **'View all checklist answers'**
  String get clMockViewAllAnswers;

  /// Closes every section.
  ///
  /// In en, this message translates to:
  /// **'Hide checklist answers'**
  String get clMockHideAllAnswers;

  /// Decision form title.
  ///
  /// In en, this message translates to:
  /// **'Reviewer action'**
  String get clMockReviewerAction;

  /// Note field on the decision form.
  ///
  /// In en, this message translates to:
  /// **'Decision note'**
  String get clMockDecisionNote;

  /// Hint under the decision note.
  ///
  /// In en, this message translates to:
  /// **'Required when returning for correction'**
  String get clMockDecisionNoteHint;

  /// Send the checklist back.
  ///
  /// In en, this message translates to:
  /// **'Return for correction'**
  String get clMockReturnForCorrection;

  /// Approve button on a supervisor rung.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get clMockApprove;

  /// Why Approve is disabled.
  ///
  /// In en, this message translates to:
  /// **'Sign and enter your name to approve'**
  String get clMockApproveNeeds;

  /// Footer under the decision buttons.
  ///
  /// In en, this message translates to:
  /// **'Decision, note, signature and time are recorded.'**
  String get clMockDecisionRecorded;

  /// Shown when the saved signature pre-fills the pad.
  ///
  /// In en, this message translates to:
  /// **'Your saved signature is filled in. Approving still needs your press.'**
  String get clMockSavedSignatureApplied;

  /// Approved and unlocked account.
  ///
  /// In en, this message translates to:
  /// **'Verified account'**
  String get clMockProfileVerified;

  /// Profile status strip: drafts on this device.
  ///
  /// In en, this message translates to:
  /// **'Pending drafts'**
  String get clMockPendingDrafts;

  /// Profile workspace row.
  ///
  /// In en, this message translates to:
  /// **'Active site'**
  String get clMockActiveSite;

  /// Profile workspace row.
  ///
  /// In en, this message translates to:
  /// **'Country & currency'**
  String get clMockCountryCurrency;

  /// Profile workspace row.
  ///
  /// In en, this message translates to:
  /// **'My roles & access'**
  String get clMockRolesAccess;

  /// Number of modules the user can reach.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 module} other{{count} modules}}'**
  String clMockModuleCount(int count);

  /// Profile row for the checklist content language.
  ///
  /// In en, this message translates to:
  /// **'Checklist content language'**
  String get clMockChecklistLanguage;

  /// Caption under the checklist content language.
  ///
  /// In en, this message translates to:
  /// **'Independent from app language'**
  String get clMockChecklistLanguageCaption;

  /// Profile section title.
  ///
  /// In en, this message translates to:
  /// **'Security & identity'**
  String get clMockSectionSecurity;

  /// Profile row and sheet title.
  ///
  /// In en, this message translates to:
  /// **'My saved signature'**
  String get clMockSavedSignature;

  /// No saved signature.
  ///
  /// In en, this message translates to:
  /// **'Not saved'**
  String get clMockSignatureNotSaved;

  /// Saved signature with no date.
  ///
  /// In en, this message translates to:
  /// **'Captured'**
  String get clMockSignatureCaptured;

  /// Saved signature and when it was updated.
  ///
  /// In en, this message translates to:
  /// **'Captured · updated {date}'**
  String clMockSignatureCapturedOn(String date);

  /// Explains what a saved signature is for.
  ///
  /// In en, this message translates to:
  /// **'Approval screens fill this in for you. You still press Approve yourself.'**
  String get clMockSignatureSheetHint;

  /// Save a newly drawn signature.
  ///
  /// In en, this message translates to:
  /// **'Save as my signature'**
  String get clMockSignatureSave;

  /// Delete the saved signature.
  ///
  /// In en, this message translates to:
  /// **'Remove saved signature'**
  String get clMockSignatureRemove;

  /// Confirm removal title.
  ///
  /// In en, this message translates to:
  /// **'Remove your saved signature?'**
  String get clMockSignatureRemoveTitle;

  /// Confirm removal message.
  ///
  /// In en, this message translates to:
  /// **'Approvals will start with a blank signature box until you save a new one.'**
  String get clMockSignatureRemoveMessage;

  /// Signature save or remove failed.
  ///
  /// In en, this message translates to:
  /// **'Could not update your signature. Check your connection and try again.'**
  String get clMockSignatureSaveFailed;

  /// Profile offline row.
  ///
  /// In en, this message translates to:
  /// **'Offline drafts'**
  String get clMockOfflineDrafts;

  /// Drafts kept on the device.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{None} =1{1 stored on this device} other{{count} stored on this device}}'**
  String clMockDraftsStored(int count);

  /// My work banner line when a source hit its row ceiling and may be incomplete
  ///
  /// In en, this message translates to:
  /// **'Only part of your {sources} could be loaded, so some work may be missing.'**
  String myWorkFixIncomplete(String sources);

  /// Vehicle 360 financial report: title shown instead of totals when the cost read reached its row cap.
  ///
  /// In en, this message translates to:
  /// **'Figures are incomplete'**
  String get assetsFixFinIncompleteTitle;

  /// Vehicle 360 costs: explains that the cost read stopped at the row cap so totals would be understated. n is the cap.
  ///
  /// In en, this message translates to:
  /// **'Figures are incomplete: more than {n} entries were recorded for this asset in this window, so totals are not shown. Choose a shorter period.'**
  String assetsFixFinIncompleteBody(int n);

  /// Checklists hub meter row: the last odometer reading could not be read (offline or server error). Different from no reading recorded.
  ///
  /// In en, this message translates to:
  /// **'Could not check last reading'**
  String get clFixMeterUnreadable;

  /// Vehicle 360 costs: title when some cost lines carry no currency, so no currency-labelled total is shown.
  ///
  /// In en, this message translates to:
  /// **'Currency not recorded'**
  String get assetsFixFinUnlabelledTitle;

  /// Vehicle 360 costs: body when n cost lines carry money but no currency.
  ///
  /// In en, this message translates to:
  /// **'Cost lines without a currency in this period: {n}. Totals are not shown because their currency is unknown.'**
  String assetsFixFinUnlabelledBody(int n);

  /// Screen reader summary of the monthly cost bar chart.
  ///
  /// In en, this message translates to:
  /// **'Monthly cost chart, {months} months. Highest month: {month}, {value}.'**
  String assetsFixChartSummary(int months, String month, String value);

  /// Screen reader summary of the monthly cost bar chart when every month is zero.
  ///
  /// In en, this message translates to:
  /// **'Monthly cost chart, {months} months. No cost recorded.'**
  String assetsFixChartSummaryEmpty(int months);

  /// Profile saved-signature row and sheet when the saved signature could not be read (no signal or no session). Distinct from 'Not saved'.
  ///
  /// In en, this message translates to:
  /// **'Could not check'**
  String get profileFixSignatureCouldNotCheck;

  /// Error under the saved-signature sheet when removing the saved signature failed.
  ///
  /// In en, this message translates to:
  /// **'Could not remove your signature. Check your connection and try again.'**
  String get profileFixSignatureRemoveFailed;

  /// Damage zone sheet: area field label.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get designAccZoneArea;

  /// Damage zone sheet: damage type section label.
  ///
  /// In en, this message translates to:
  /// **'Damage type'**
  String get designAccZoneDamageType;

  /// Damage zone sheet: damage level section label.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get designAccZoneLevel;

  /// Damage zone sheet: optional note when the reporter corrects a suggestion.
  ///
  /// In en, this message translates to:
  /// **'Correction note (optional)'**
  String get designAccZoneCorrectionNote;

  /// Damage zone sheet: optional note field label.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get designAccZoneNote;

  /// Damage zone sheet: error when close-up photos fail to update.
  ///
  /// In en, this message translates to:
  /// **'The close-up damage photos could not be updated.'**
  String get designAccZonePhotoUpdateFailed;

  /// Damage zone sheet: header when the marker has no number.
  ///
  /// In en, this message translates to:
  /// **'Selected area'**
  String get designAccZoneSelectedArea;

  /// Damage zone sheet: header naming the numbered marker.
  ///
  /// In en, this message translates to:
  /// **'Selected area {number}'**
  String designAccZoneSelectedAreaNumber(int number);

  /// Damage zone sheet: heading of the automatic damage suggestion. Finder is a product name.
  ///
  /// In en, this message translates to:
  /// **'Finder suggestion'**
  String get designAccZoneFinderSuggestion;

  /// Damage zone sheet: confirm the suggestion.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get designAccZoneConfirm;

  /// Damage zone sheet: correct the suggestion.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get designAccZoneCorrect;

  /// Damage zone sheet: suggestion state after confirming.
  ///
  /// In en, this message translates to:
  /// **'Confirmed by reporter'**
  String get designAccZoneConfirmedByReporter;

  /// Damage zone sheet: suggestion state after correcting.
  ///
  /// In en, this message translates to:
  /// **'Corrected by reporter'**
  String get designAccZoneCorrectedByReporter;

  /// Damage zone sheet: close-up photos row title.
  ///
  /// In en, this message translates to:
  /// **'Close-up damage photos'**
  String get designAccZoneCloseUpPhotos;

  /// Damage zone sheet: hint when photos are added later in the evidence step.
  ///
  /// In en, this message translates to:
  /// **'Added from the evidence step'**
  String get designAccZoneAddedFromEvidence;

  /// Damage zone sheet: number of close-up photos attached.
  ///
  /// In en, this message translates to:
  /// **'{count} attached'**
  String designAccZoneAttachedCount(int count);

  /// Damage zone sheet: add the first close-up photo.
  ///
  /// In en, this message translates to:
  /// **'Add close-up photo'**
  String get designAccZoneAddCloseUp;

  /// Damage zone sheet: add another close-up photo.
  ///
  /// In en, this message translates to:
  /// **'Add another'**
  String get designAccZoneAddAnother;

  /// Damage zone sheet: save the new area and continue.
  ///
  /// In en, this message translates to:
  /// **'Save area and continue'**
  String get designAccZoneSaveAndContinue;

  /// Damage zone sheet: remove the marked area.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get designAccZoneRemove;

  /// Damage zone sheet: save an existing marked area.
  ///
  /// In en, this message translates to:
  /// **'Save marked area'**
  String get designAccZoneSaveMarked;

  /// Accident damage type.
  ///
  /// In en, this message translates to:
  /// **'Dent'**
  String get designAccDamageTypeDent;

  /// Accident damage type.
  ///
  /// In en, this message translates to:
  /// **'Scratch'**
  String get designAccDamageTypeScratch;

  /// Accident damage type.
  ///
  /// In en, this message translates to:
  /// **'Cracked'**
  String get designAccDamageTypeCracked;

  /// Accident damage type.
  ///
  /// In en, this message translates to:
  /// **'Broken'**
  String get designAccDamageTypeBroken;

  /// Accident damage type.
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get designAccDamageTypeMissing;

  /// Accident damage type.
  ///
  /// In en, this message translates to:
  /// **'Bent'**
  String get designAccDamageTypeBent;

  /// Accident damage type.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get designAccDamageTypeOther;

  /// Accident report progress eyebrow, highlighted lead part.
  ///
  /// In en, this message translates to:
  /// **'Step {step}'**
  String designAccReportStepLead(int step);

  /// Accident report progress eyebrow, remainder after the step number. Starts with a space.
  ///
  /// In en, this message translates to:
  /// **' of {total}: {label}'**
  String designAccReportStepTail(int total, String label);

  /// Accident report step 1 label.
  ///
  /// In en, this message translates to:
  /// **'Identify asset'**
  String get designAccReportStepIdentifyAsset;

  /// Accident report step 2 label.
  ///
  /// In en, this message translates to:
  /// **'Incident details'**
  String get designAccReportStepIncident;

  /// Accident report step 3 label.
  ///
  /// In en, this message translates to:
  /// **'People and authority'**
  String get designAccReportStepPeople;

  /// Accident report step 4 label.
  ///
  /// In en, this message translates to:
  /// **'Mark damage'**
  String get designAccReportStepDamage;

  /// Accident report step 5 label.
  ///
  /// In en, this message translates to:
  /// **'Evidence'**
  String get designAccReportStepEvidence;

  /// Accident report step 6 label.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get designAccReportStepDocuments;

  /// Accident report step 7 label.
  ///
  /// In en, this message translates to:
  /// **'Review and submit'**
  String get designAccReportStepReview;

  /// Accident report progress: screen-reader state of a completed step.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get designAccReportStepDone;

  /// Accident report progress: screen-reader state of the current step.
  ///
  /// In en, this message translates to:
  /// **'Current step'**
  String get designAccReportStepCurrent;

  /// Accident report progress: screen-reader state of a step not reached yet.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get designAccReportStepTodo;

  /// Heading of the insurance claim workstream screen.
  ///
  /// In en, this message translates to:
  /// **'Register insurance claim'**
  String get accClaimTitle;

  /// Banner when the workshop chose an internal repair route.
  ///
  /// In en, this message translates to:
  /// **'Internal workshop repair assessment'**
  String get accClaimRouteInternal;

  /// Banner when the workshop chose an on-site repair route.
  ///
  /// In en, this message translates to:
  /// **'On-site repair assessment'**
  String get accClaimRouteOnSite;

  /// Claim package document.
  ///
  /// In en, this message translates to:
  /// **'Accident report PDF'**
  String get accClaimDocAccidentReport;

  /// Claim package document.
  ///
  /// In en, this message translates to:
  /// **'Fleet validation'**
  String get accClaimDocFleetValidation;

  /// Claim package document.
  ///
  /// In en, this message translates to:
  /// **'Workshop assessment PDF'**
  String get accClaimDocWorkshopAssessment;

  /// Claim package document.
  ///
  /// In en, this message translates to:
  /// **'Damage photographs'**
  String get accClaimDocDamagePhotos;

  /// Claim package document.
  ///
  /// In en, this message translates to:
  /// **'Police / Najm report'**
  String get accClaimDocPoliceNajm;

  /// Claim package document.
  ///
  /// In en, this message translates to:
  /// **'Vehicle registration'**
  String get accClaimDocRegistration;

  /// Claim package document.
  ///
  /// In en, this message translates to:
  /// **'Driving licence'**
  String get accClaimDocLicence;

  /// Claim package document.
  ///
  /// In en, this message translates to:
  /// **'Policy document'**
  String get accClaimDocPolicy;

  /// A claim document is on the case.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get accClaimDocReceived;

  /// A claim document is not on the case.
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get accClaimDocMissing;

  /// How many damage photographs are on the case.
  ///
  /// In en, this message translates to:
  /// **'{count} received'**
  String accClaimDocCount(int count);

  /// Claim package progress.
  ///
  /// In en, this message translates to:
  /// **'{received} of {total} required documents'**
  String accClaimProgress(int received, int total);

  /// Lock note beside the claim registration section title.
  ///
  /// In en, this message translates to:
  /// **'Complete all required documents to enable'**
  String get accClaimLockedHint;

  /// Claim number read-out when the insurer has not issued one yet.
  ///
  /// In en, this message translates to:
  /// **'Added when the insurer issues it'**
  String get accClaimNumberPending;

  /// Input label for the insurer's claim number.
  ///
  /// In en, this message translates to:
  /// **'Insurer claim number (optional)'**
  String get accClaimNumberOptional;

  /// Opens the claim registration fields for editing.
  ///
  /// In en, this message translates to:
  /// **'Edit claim details'**
  String get accClaimEditDetails;

  /// Closes the claim registration fields.
  ///
  /// In en, this message translates to:
  /// **'Done editing'**
  String get accClaimDoneEditing;

  /// Label of the claim status pill.
  ///
  /// In en, this message translates to:
  /// **'Claim status'**
  String get accClaimStatus;

  /// Claim status when no claim is registered.
  ///
  /// In en, this message translates to:
  /// **'Not registered'**
  String get accClaimStatusNotRegistered;

  /// Claim status once registered and awaiting a decision.
  ///
  /// In en, this message translates to:
  /// **'Registered'**
  String get accClaimStatusRegistered;

  /// Opens the recovery entry form.
  ///
  /// In en, this message translates to:
  /// **'Update recovery amount'**
  String get accClaimUpdateRecoveryLink;

  /// Recovery source token insurer.
  ///
  /// In en, this message translates to:
  /// **'Insurer'**
  String get accClaimSourceInsurer;

  /// Recovery source token third_party.
  ///
  /// In en, this message translates to:
  /// **'Third party'**
  String get accClaimSourceThirdParty;

  /// Recovery source token driver.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get accClaimSourceDriver;

  /// Recovery source token other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get accClaimSourceOther;

  /// A notify chip whose team has several people.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person} other{{count} people}}'**
  String accClaimNotifyPeople(int count);

  /// A notify chip that is informed only.
  ///
  /// In en, this message translates to:
  /// **'For visibility'**
  String get accClaimNotifyVisibility;

  /// Notify team.
  ///
  /// In en, this message translates to:
  /// **'Fleet'**
  String get accClaimTeamFleet;

  /// Notify team.
  ///
  /// In en, this message translates to:
  /// **'Workshop'**
  String get accClaimTeamWorkshop;

  /// Notify team.
  ///
  /// In en, this message translates to:
  /// **'Insurance'**
  String get accClaimTeamInsurance;

  /// Notify team.
  ///
  /// In en, this message translates to:
  /// **'Command Center'**
  String get accClaimTeamCommandCenter;

  /// Notify team.
  ///
  /// In en, this message translates to:
  /// **'PMV Manager'**
  String get accClaimTeamPmvManager;

  /// Footer primary once all documents are complete.
  ///
  /// In en, this message translates to:
  /// **'Register claim'**
  String get accClaimRegisterShort;

  /// Register confirmation without a claim number.
  ///
  /// In en, this message translates to:
  /// **'The claim for {insurer} under policy {policyNo} will be registered on the case. Add the insurer\'s claim number when it is issued. This cannot be undone from the app.'**
  String accClaimRegisterConfirmNoNumber(String insurer, String policyNo);

  /// Snack after registering without a claim number.
  ///
  /// In en, this message translates to:
  /// **'Claim registered with the insurer.'**
  String get accClaimRegisteredNoNumberSnack;

  /// Chip on an accident report asset result showing its registration plate.
  ///
  /// In en, this message translates to:
  /// **'Plate {plate}'**
  String accRptPlateChip(String plate);

  /// Screen reader label for the check on the selected asset card.
  ///
  /// In en, this message translates to:
  /// **'Selected asset'**
  String get accRptSelectedAsset;

  /// Label on the auto-filled fleet master fields in the accident report.
  ///
  /// In en, this message translates to:
  /// **'Read-only'**
  String get accRptReadOnly;

  /// Info tooltip under Where did the incident occur.
  ///
  /// In en, this message translates to:
  /// **'The incident site is where the accident happened. It is recorded separately and is never copied from the asset\'s home site.'**
  String get accRptIncidentSiteInfo;

  /// Prompt on the incident site picker row.
  ///
  /// In en, this message translates to:
  /// **'Select incident site / location'**
  String get accRptSelectIncidentSite;

  /// Title of the incident site picker sheet.
  ///
  /// In en, this message translates to:
  /// **'Incident site / location'**
  String get accRptSiteSheetTitle;

  /// Hint in the incident site picker text field.
  ///
  /// In en, this message translates to:
  /// **'Search a fleet site or type a location'**
  String get accRptSiteSheetHint;

  /// Button to use a typed incident site that is not in the fleet list.
  ///
  /// In en, this message translates to:
  /// **'Use \"{site}\"'**
  String accRptUseTypedSite(String site);

  /// Heading over the list of known fleet sites in the incident site picker.
  ///
  /// In en, this message translates to:
  /// **'Fleet sites'**
  String get accRptFleetSites;

  /// Empty state of the incident site picker list.
  ///
  /// In en, this message translates to:
  /// **'No fleet site matches. Type the site or location above.'**
  String get accRptNoFleetSites;

  /// Button and sheet title to scan an asset code in the accident report.
  ///
  /// In en, this message translates to:
  /// **'Scan asset QR / barcode'**
  String get accRptScanAsset;

  /// Instruction in the accident report scan sheet.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the QR code or barcode on the asset.'**
  String get accRptScanHint;

  /// Shown in the scan sheet when the camera cannot start.
  ///
  /// In en, this message translates to:
  /// **'The camera is not available. Type the asset code below instead.'**
  String get accRptScanCameraUnavailable;

  /// Label of the manual code field in the scan sheet.
  ///
  /// In en, this message translates to:
  /// **'Or type the asset code'**
  String get accRptScanTypeCode;

  /// Button that looks up a typed asset code in the scan sheet.
  ///
  /// In en, this message translates to:
  /// **'Find asset'**
  String get accRptScanFindAsset;

  /// Snackbar when a scanned code does not uniquely match the loaded fleet.
  ///
  /// In en, this message translates to:
  /// **'{code} is not a single fleet asset. Pick it from the matches below.'**
  String accRptScanNotFound(String code);

  /// Page title of the accident report wizard.
  ///
  /// In en, this message translates to:
  /// **'Report Accident'**
  String get accRptTitle;

  /// No description provided for @accountDeletionCopyCatalog.
  ///
  /// In en, this message translates to:
  /// **'title=Delete my account~subtitle=Request deletion of your account and personal data~intro=This submits a request for an administrator to delete your account and the personal data associated with it. It does not delete your account instantly.~what=Your access to the app is revoked on request. Personal profile data is deleted; some fleet records created for your organisation may be retained as business or audit records and de-identified from your profile.~timeline=Verified requests are completed within about 30 days.~reason=Reason (optional)~confirm=Type DELETE to confirm~word=DELETE~submit=Submit deletion request~cancel=Cancel~successTitle=Request submitted~successBody=Your account deletion request has been recorded. An administrator will action it within about 30 days.~errorTitle=Could not submit request~mismatch=Type DELETE exactly to confirm.~unavailable=Account deletion is not available right now. Please email us to request deletion.~failed=Could not submit your request. Please try again.~ok=OK'**
  String get accountDeletionCopyCatalog;

  /// Heading of Home's section of live operational counts.
  ///
  /// In en, this message translates to:
  /// **'Operational summary'**
  String get homeOperationalSummary;

  /// Home summary tile: inspection plans assigned to you that are due today, overdue or in progress.
  ///
  /// In en, this message translates to:
  /// **'Inspections due'**
  String get homeInspectionsDue;

  /// Home summary tile: active high or critical risk tyre records.
  ///
  /// In en, this message translates to:
  /// **'Tyres need attention'**
  String get homeTyresNeedAttention;

  /// Home summary tile: inspections waiting for your signature.
  ///
  /// In en, this message translates to:
  /// **'Approvals awaiting you'**
  String get homeApprovalsAwaitingYou;

  /// Home timeline: how many more items are on today's plan besides the one shown.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more today} other{{count} more today}}'**
  String homePlanMoreToday(int count);

  /// Profile status tile: open work assigned to the signed-in person.
  ///
  /// In en, this message translates to:
  /// **'Assigned tasks'**
  String get profileAssignedTasks;

  /// Profile button that opens the person's activity history.
  ///
  /// In en, this message translates to:
  /// **'My activity'**
  String get profileMyActivity;

  /// Tooltip of the tyre records register export (share PDF) action.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get tyreRecordsExportAction;

  /// Status column header in the tyre records PDF export.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get tyreRecordsExportStatus;

  /// Line under the tyre records PDF title: how many loaded rows of the server total are in the file.
  ///
  /// In en, this message translates to:
  /// **'{shown} of {total} tyre records loaded on this device'**
  String tyreRecordsExportNote(int shown, int total);

  /// Snackbar when the tyre records PDF could not be built or shared.
  ///
  /// In en, this message translates to:
  /// **'Could not create the export. Please try again.'**
  String get tyreRecordsExportError;

  /// Vehicle 360 tab listing the asset's recorded permits
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get fleet360TabDocuments;

  /// Next preventive maintenance by odometer
  ///
  /// In en, this message translates to:
  /// **'Service due in {km} km'**
  String fleet360AlertServiceDueKm(String km);

  /// Next preventive maintenance by engine hours
  ///
  /// In en, this message translates to:
  /// **'Service due in {hours} h'**
  String fleet360AlertServiceDueHours(String hours);

  /// Next preventive maintenance by calendar date
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Service due today} =1{Service due tomorrow} other{Service due in {days} days}}'**
  String fleet360AlertServiceDueDays(int days);

  /// A preventive maintenance plan is past due
  ///
  /// In en, this message translates to:
  /// **'Service overdue'**
  String get fleet360AlertServiceOverdue;

  /// Open corrective actions raised from tyre inspections
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 tyre action} other{{count} tyre actions}}'**
  String fleet360AlertTyreActions(int count);

  /// Timeline row title for a completed inspection
  ///
  /// In en, this message translates to:
  /// **'Tyre inspection completed'**
  String get fleet360EventInspectionDone;

  /// Timeline row title for a completed wash
  ///
  /// In en, this message translates to:
  /// **'Wash completed'**
  String get fleet360EventWashDone;

  /// Timeline row title for a tyre fitment
  ///
  /// In en, this message translates to:
  /// **'Tyre fitted at {position}'**
  String fleet360EventTyreFittedAt(String position);

  /// Timeline row title for a tyre removal
  ///
  /// In en, this message translates to:
  /// **'Tyre removed from {position}'**
  String fleet360EventTyreRemovedFrom(String position);

  /// Tyre serial on a timeline row
  ///
  /// In en, this message translates to:
  /// **'Serial: {serial}'**
  String fleet360EventSerial(String serial);

  /// Timeline row title for an open accident case
  ///
  /// In en, this message translates to:
  /// **'Accident case {reference}'**
  String fleet360EventAccidentCase(String reference);

  /// Timeline row title for a closed accident case
  ///
  /// In en, this message translates to:
  /// **'Accident case {reference} closed'**
  String fleet360EventAccidentCaseClosed(String reference);

  /// Vehicle 360 cost card title
  ///
  /// In en, this message translates to:
  /// **'Financial snapshot, {year} year to date'**
  String fleet360SnapshotTitle(String year);

  /// Vehicle 360 cost card KPI
  ///
  /// In en, this message translates to:
  /// **'Total maintenance'**
  String get fleet360TotalMaintenance;

  /// Cost composition bucket for outside repairs
  ///
  /// In en, this message translates to:
  /// **'External repairs'**
  String get fleet360BucketExternal;

  /// Vehicle 360 share failure
  ///
  /// In en, this message translates to:
  /// **'The summary could not be shared. Try again.'**
  String get fleet360ShareError;

  /// Permit kind
  ///
  /// In en, this message translates to:
  /// **'Registration'**
  String get fleet360DocRegistration;

  /// Permit kind
  ///
  /// In en, this message translates to:
  /// **'Insurance'**
  String get fleet360DocInsurance;

  /// Permit kind
  ///
  /// In en, this message translates to:
  /// **'Operating card'**
  String get fleet360DocOperatingCard;

  /// Permit kind
  ///
  /// In en, this message translates to:
  /// **'Driver licence'**
  String get fleet360DocDriverLicence;

  /// Permit issue date
  ///
  /// In en, this message translates to:
  /// **'Issued {date}'**
  String fleet360DocIssued(String date);

  /// Permit expiry date
  ///
  /// In en, this message translates to:
  /// **'Expires {date}'**
  String fleet360DocExpires(String date);

  /// Permit expiry state
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get fleet360DocExpired;

  /// Permit expiry state
  ///
  /// In en, this message translates to:
  /// **'Expiring soon'**
  String get fleet360DocExpiringSoon;

  /// Permit expiry state
  ///
  /// In en, this message translates to:
  /// **'Valid'**
  String get fleet360DocValid;

  /// Permit with no expiry date
  ///
  /// In en, this message translates to:
  /// **'No expiry recorded'**
  String get fleet360DocNoExpiry;

  /// Documents tab empty title
  ///
  /// In en, this message translates to:
  /// **'No documents recorded'**
  String get fleet360DocsEmptyTitle;

  /// Documents tab empty body
  ///
  /// In en, this message translates to:
  /// **'No registration, insurance, operating card or licence details are recorded for this asset.'**
  String get fleet360DocsEmptyBody;

  /// Tyre inspection module tab on the tyre capture screen
  ///
  /// In en, this message translates to:
  /// **'Tyre inspection'**
  String get inspectionModuleTyre;

  /// Machine inspection module tab, opens the checklists hub
  ///
  /// In en, this message translates to:
  /// **'Machine inspection'**
  String get inspectionModuleMachine;

  /// Fleet list filter: only assets with a service overdue or due soon
  ///
  /// In en, this message translates to:
  /// **'Due soon'**
  String get fleetListDueSoon;

  /// Shown when the PM plan and tyre action read failed
  ///
  /// In en, this message translates to:
  /// **'Due items could not be checked'**
  String get fleetListDueSoonUnavailable;

  /// Title of the Fleet list filter sheet
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get fleetListFiltersTitle;

  /// Accessible label of the Fleet list filter button
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Filters} =1{Filters, 1 active} other{Filters, {count} active}}'**
  String fleetListFiltersActive(int count);

  /// Fleet list sort option: register order by asset number
  ///
  /// In en, this message translates to:
  /// **'Asset number'**
  String get fleetListSortAssetNo;

  /// Fleet list sort option: overdue and nearest service first
  ///
  /// In en, this message translates to:
  /// **'Service due first'**
  String get fleetListSortServiceDue;

  /// Fleet list sort option: most open tyre actions first
  ///
  /// In en, this message translates to:
  /// **'Most tyre actions'**
  String get fleetListSortTyreActions;

  /// Action on the in-app banner shown when a push notification arrives while the app is open
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get pushNotificationOpen;

  /// Banner title when a push notification arrives without a title
  ///
  /// In en, this message translates to:
  /// **'New notification'**
  String get pushNotificationFallbackTitle;

  /// Maintenance Control Center: work order status chip for the canonical status "New".
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get pmWoStatusNew;

  /// Maintenance Control Center: work order status chip for the canonical status "Assigned".
  ///
  /// In en, this message translates to:
  /// **'Assigned'**
  String get pmWoStatusAssigned;

  /// Maintenance Control Center: work order status chip for the canonical status "In Progress".
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get pmWoStatusInProgress;

  /// Maintenance Control Center: work order status chip for the canonical status "Waiting for Parts".
  ///
  /// In en, this message translates to:
  /// **'Waiting for Parts'**
  String get pmWoStatusWaitingForParts;

  /// Maintenance Control Center: work order status chip for the canonical status "Quality Inspection".
  ///
  /// In en, this message translates to:
  /// **'Quality Inspection'**
  String get pmWoStatusQualityInspection;

  /// Maintenance Control Center: work order status chip for the canonical status "Completed".
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get pmWoStatusCompleted;

  /// Maintenance Control Center: work order status chip for the canonical status "Closed".
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get pmWoStatusClosed;

  /// Maintenance Control Center: work order status chip for the canonical status "Cancelled".
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get pmWoStatusCancelled;

  /// Maintenance Control Center: work order status chip for the canonical status "Overdue".
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get pmWoStatusOverdue;

  /// Maintenance Control Center: work order status chip for the canonical status "On Hold".
  ///
  /// In en, this message translates to:
  /// **'On Hold'**
  String get pmWoStatusOnHold;

  /// Maintenance Control Center: work order status chip for the canonical status "Open".
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get pmWoStatusOpen;

  /// Tyre records: the Low risk level shown on a tyre card and the risk filter, in the reader's language (the stored value stays English).
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get recordsRiskLow;

  /// Tyre records: the Medium risk level shown on a tyre card and the risk filter, in the reader's language (the stored value stays English).
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get recordsRiskMedium;

  /// Tyre records: the High risk level shown on a tyre card and the risk filter, in the reader's language (the stored value stays English).
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get recordsRiskHigh;

  /// Tyre records: the Critical risk level shown on a tyre card and the risk filter, in the reader's language (the stored value stays English).
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get recordsRiskCritical;

  /// Opens the Report a problem screen: the Profile Help row, the screen title and the quiet action under Retry on an error state.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get problemReportAction;

  /// Profile: the section heading above the Report a problem row.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get problemReportSectionHelp;

  /// Report a problem: the short explanation at the top of the form.
  ///
  /// In en, this message translates to:
  /// **'Tell us in one sentence what went wrong. The app version, your phone model and this screen are sent with it automatically.'**
  String get problemReportIntro;

  /// Report a problem: label of the required description field.
  ///
  /// In en, this message translates to:
  /// **'What went wrong?'**
  String get problemReportDescriptionLabel;

  /// Report a problem: example placeholder inside the description field.
  ///
  /// In en, this message translates to:
  /// **'For example: the tyre list stays empty after I choose a site'**
  String get problemReportDescriptionHint;

  /// Report a problem: shown when the description is shorter than 10 characters.
  ///
  /// In en, this message translates to:
  /// **'Write at least 10 characters so the team can understand the problem.'**
  String get problemReportDescriptionTooShort;

  /// Report a problem: shown when the description is longer than 2000 characters.
  ///
  /// In en, this message translates to:
  /// **'Keep it under 2000 characters.'**
  String get problemReportDescriptionTooLong;

  /// Report a problem: label of the required problem type choice.
  ///
  /// In en, this message translates to:
  /// **'Type of problem'**
  String get problemReportTypeLabel;

  /// Report a problem: shown when Send is pressed with no type chosen.
  ///
  /// In en, this message translates to:
  /// **'Choose the type of problem.'**
  String get problemReportTypeRequired;

  /// Report a problem type: bug.
  ///
  /// In en, this message translates to:
  /// **'Something is broken'**
  String get problemReportTypeBug;

  /// Report a problem type: wrong data.
  ///
  /// In en, this message translates to:
  /// **'The data looks wrong'**
  String get problemReportTypeData;

  /// Report a problem type: access.
  ///
  /// In en, this message translates to:
  /// **'I cannot open something'**
  String get problemReportTypeAccess;

  /// Report a problem type: slow.
  ///
  /// In en, this message translates to:
  /// **'It is too slow'**
  String get problemReportTypeSlow;

  /// Report a problem type: other.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get problemReportTypeOther;

  /// Report a problem: label of the optional severity choice.
  ///
  /// In en, this message translates to:
  /// **'How much does it block you? (optional)'**
  String get problemReportSeverityLabel;

  /// Report a problem severity: low.
  ///
  /// In en, this message translates to:
  /// **'Low: a small annoyance'**
  String get problemReportSeverityLow;

  /// Report a problem severity: medium.
  ///
  /// In en, this message translates to:
  /// **'Medium: slows my work'**
  String get problemReportSeverityMedium;

  /// Report a problem severity: high.
  ///
  /// In en, this message translates to:
  /// **'High: I cannot finish my work'**
  String get problemReportSeverityHigh;

  /// Report a problem severity: critical.
  ///
  /// In en, this message translates to:
  /// **'Critical: many people are blocked'**
  String get problemReportSeverityCritical;

  /// Report a problem: heading of the automatically attached details.
  ///
  /// In en, this message translates to:
  /// **'Sent with your report'**
  String get problemReportAttachedTitle;

  /// Report a problem: attached detail label, the app version.
  ///
  /// In en, this message translates to:
  /// **'App version'**
  String get problemReportAttachedVersion;

  /// Report a problem: attached detail label, the phone model and operating system.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get problemReportAttachedDevice;

  /// Report a problem: attached detail label, the screen the report was opened from.
  ///
  /// In en, this message translates to:
  /// **'Screen'**
  String get problemReportAttachedScreen;

  /// Report a problem: the submit button.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get problemReportSend;

  /// Report a problem: title of the success state.
  ///
  /// In en, this message translates to:
  /// **'Report sent'**
  String get problemReportSentTitle;

  /// Report a problem: body of the success state.
  ///
  /// In en, this message translates to:
  /// **'Thank you. The team will look at it, and you will get a message in the app when it is fixed.'**
  String get problemReportSentMessage;

  /// Report a problem: shown when there is no connection. Reports are not queued offline.
  ///
  /// In en, this message translates to:
  /// **'No signal. Your report was not sent. Send it again when you have signal.'**
  String get problemReportNeedsSignal;

  /// Report a problem: shown when there is no signed-in session.
  ///
  /// In en, this message translates to:
  /// **'Please sign in again to send a report.'**
  String get problemReportSignedOut;

  /// Report a problem: shown when the server refuses the account (locked, or not linked to a company).
  ///
  /// In en, this message translates to:
  /// **'Your account cannot send reports. Please speak to your administrator.'**
  String get problemReportNotAllowed;

  /// Report a problem: shown when the hourly report limit is reached.
  ///
  /// In en, this message translates to:
  /// **'You have sent many reports in the last hour. Please try again later.'**
  String get problemReportTooMany;

  /// Report a problem: shown when the server rejects the content.
  ///
  /// In en, this message translates to:
  /// **'The report could not be accepted. Check the description and try again.'**
  String get problemReportInvalid;

  /// Report a problem: shown when the reporting function is not deployed on the server.
  ///
  /// In en, this message translates to:
  /// **'Reporting is not available on this server yet.'**
  String get problemReportUnavailable;

  /// Report a problem: any other failure; safe to retry.
  ///
  /// In en, this message translates to:
  /// **'Your report could not be sent. Please try again.'**
  String get problemReportFailed;

  /// Sign in on a computer: Profile row and screen title for approving a web sign-in by scanning a QR code.
  ///
  /// In en, this message translates to:
  /// **'Sign in on a computer'**
  String get qrLoginAction;

  /// Sign in on a computer: explains how to start the computer sign-in.
  ///
  /// In en, this message translates to:
  /// **'On the computer, open the TyrePulse sign-in page and choose the phone code. Then point this camera at the code on the screen.'**
  String get qrLoginScanIntro;

  /// Sign in on a computer: title of the confirm sheet.
  ///
  /// In en, this message translates to:
  /// **'Sign in on this computer?'**
  String get qrLoginConfirmTitle;

  /// Sign in on a computer: confirm sheet body. {name} is the signed-in person's name.
  ///
  /// In en, this message translates to:
  /// **'Sign in to TyrePulse on this computer as {name}?'**
  String qrLoginConfirmMessage(String name);

  /// Sign in on a computer: used as {name} when the profile has no full name.
  ///
  /// In en, this message translates to:
  /// **'your account'**
  String get qrLoginYourAccount;

  /// Sign in on a computer: approve button on the confirm sheet.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get qrLoginApprove;

  /// Sign in on a computer: shown while the decision is sent.
  ///
  /// In en, this message translates to:
  /// **'Sending your answer...'**
  String get qrLoginSending;

  /// Sign in on a computer: shown behind the confirm sheet.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your answer'**
  String get qrLoginWaiting;

  /// Sign in on a computer: success title.
  ///
  /// In en, this message translates to:
  /// **'Computer signed in'**
  String get qrLoginApprovedTitle;

  /// Sign in on a computer: success message.
  ///
  /// In en, this message translates to:
  /// **'TyrePulse will open on the computer in a few seconds. If you did not mean to do this, sign out on the computer.'**
  String get qrLoginApprovedMessage;

  /// Sign in on a computer: title after the person pressed Cancel.
  ///
  /// In en, this message translates to:
  /// **'Sign-in declined'**
  String get qrLoginDeclinedTitle;

  /// Sign in on a computer: message after the person pressed Cancel.
  ///
  /// In en, this message translates to:
  /// **'The computer was not signed in, and this code cannot be used again.'**
  String get qrLoginDeclinedMessage;

  /// Sign in on a computer: title for every failure.
  ///
  /// In en, this message translates to:
  /// **'Computer not signed in'**
  String get qrLoginFailedTitle;

  /// Sign in on a computer: title when the scanned QR is not a valid sign-in code.
  ///
  /// In en, this message translates to:
  /// **'Not a sign-in code'**
  String get qrLoginNotACodeTitle;

  /// Sign in on a computer: message when the scanned QR is not a valid sign-in code.
  ///
  /// In en, this message translates to:
  /// **'This is not a TyrePulse computer sign-in code. Scan the code shown on the TyrePulse sign-in page.'**
  String get qrLoginNotACodeMessage;

  /// Sign in on a computer: failure: code expired.
  ///
  /// In en, this message translates to:
  /// **'This code has expired. Codes last two minutes. Refresh the code on the computer and scan again.'**
  String get qrLoginExpired;

  /// Sign in on a computer: failure: unknown or tampered code.
  ///
  /// In en, this message translates to:
  /// **'This code was not recognised. Refresh the code on the computer and scan again.'**
  String get qrLoginInvalid;

  /// Sign in on a computer: failure: code already redeemed.
  ///
  /// In en, this message translates to:
  /// **'This code was already used to sign in. Refresh the code on the computer if you need to sign in again.'**
  String get qrLoginConsumed;

  /// Sign in on a computer: failure: code already approved or declined.
  ///
  /// In en, this message translates to:
  /// **'This code was already answered. Refresh the code on the computer and scan again.'**
  String get qrLoginAlreadyDecided;

  /// Sign in on a computer: failure: SQLSTATE 42501.
  ///
  /// In en, this message translates to:
  /// **'Your account is not approved or is locked, so it cannot sign in a computer. Please speak to your administrator.'**
  String get qrLoginNotAllowed;

  /// Sign in on a computer: failure: no session on the phone.
  ///
  /// In en, this message translates to:
  /// **'You are signed out on this phone. Sign in here first, then scan the code again.'**
  String get qrLoginSignedOut;

  /// Sign in on a computer: failure: no signal. The decision is never queued offline.
  ///
  /// In en, this message translates to:
  /// **'No connection. Move to an area with signal and scan the code again before it expires.'**
  String get qrLoginNeedsSignal;

  /// Sign in on a computer: failure: the RPC is not deployed.
  ///
  /// In en, this message translates to:
  /// **'Computer sign-in is not available on this server yet.'**
  String get qrLoginUnavailable;

  /// Sign in on a computer: failure: anything else.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Refresh the code on the computer and try again.'**
  String get qrLoginFailed;

  /// Sign in on a computer: button to return to the camera.
  ///
  /// In en, this message translates to:
  /// **'Scan another code'**
  String get qrLoginScanAgain;

  /// Sign in on a computer: shown while the phone reads which browser is asking.
  ///
  /// In en, this message translates to:
  /// **'Checking the code...'**
  String get qrLoginChecking;

  /// Sign in on a computer: the requesting browser, e.g. Chrome on Windows. {browser} and {os} are product names.
  ///
  /// In en, this message translates to:
  /// **'{browser} on {os}'**
  String qrLoginBrowserOnOs(String browser, String os);

  /// Sign in on a computer: shown when the requesting browser cannot be identified.
  ///
  /// In en, this message translates to:
  /// **'Unknown browser'**
  String get qrLoginUnknownBrowser;

  /// Sign in on a computer: the network address the request came from. {ip} is an IP address.
  ///
  /// In en, this message translates to:
  /// **'IP address: {ip}'**
  String qrLoginIpAddress(String ip);

  /// Sign in on a computer: how long ago the computer asked. {seconds} is a whole number.
  ///
  /// In en, this message translates to:
  /// **'{seconds, plural, =1{Requested 1 second ago} other{Requested {seconds} seconds ago}}'**
  String qrLoginRequestedAgo(int seconds);

  /// Sign in on a computer: safety warning on the confirm sheet.
  ///
  /// In en, this message translates to:
  /// **'Only approve if you are signing in on this computer yourself right now.'**
  String get qrLoginWarning;

  /// Sign in on a computer: instruction above the three number buttons.
  ///
  /// In en, this message translates to:
  /// **'Tap the number shown on the computer'**
  String get qrLoginPickNumber;

  /// Sign in on a computer: screen-reader label of a number button. {number} is a 2-digit number.
  ///
  /// In en, this message translates to:
  /// **'Approve with number {number}'**
  String qrLoginApproveNumber(String number);

  /// Sign in on a computer: button that declines the sign-in.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get qrLoginDecline;

  /// Sign in on a computer: the tapped number did not match; the server cancelled the code.
  ///
  /// In en, this message translates to:
  /// **'That number did not match. The code is cancelled; make a new one on the computer.'**
  String get qrLoginMismatch;

  /// Sign in on a computer: administrator accounts cannot approve a QR sign-in.
  ///
  /// In en, this message translates to:
  /// **'QR sign-in is not available for administrator accounts. Sign in with your password.'**
  String get qrLoginAdmin;

  /// Checklist history: title of the read-only screen that shows one submitted checklist.
  ///
  /// In en, this message translates to:
  /// **'Checklist details'**
  String get checklistDetailTitle;

  /// Checklist details: when the sheet was submitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted {date}'**
  String checklistDetailSubmittedOn(String date);

  /// Checklist details: label for the note a reviewer left when deciding.
  ///
  /// In en, this message translates to:
  /// **'Reviewer note'**
  String get checklistDetailReviewNote;

  /// Checklist history: accessibility label for opening one submitted checklist.
  ///
  /// In en, this message translates to:
  /// **'Open checklist'**
  String get checklistDetailOpen;

  /// Checklist details: the score when no pass or fail was calculated (the template has no pass threshold).
  ///
  /// In en, this message translates to:
  /// **'Score: {pct}%'**
  String checklistDetailScoreOnly(int pct);

  /// Checklist details: shown on a photo whose file is not on this device and has no stored server reference.
  ///
  /// In en, this message translates to:
  /// **'Photo not available on this device'**
  String get checklistDetailPhotoUnavailable;

  /// Workshop Status screens: key=value pairs separated by ~ (same convention as pmCopyCatalog).
  ///
  /// In en, this message translates to:
  /// **'title=Workshop Status~subtitle=Vehicles in the daily workshop report~noAccess=You do not have access to Workshop Status. Ask your administrator.~loading=Loading workshop vehicles~loadFailed=The workshop vehicles could not be loaded.~searchHint=Search asset, site, stage, MR or PO~mine=Mine~all=All~vehicles=Vehicles~notUpdatedToday=Not updated today~neverUpdated=Never updated~truncated=Only part of the report could be loaded. Narrow the search or try again later.~emptyMineTitle=No vehicles assigned to you~emptyMineMessage=No vehicle in the current report names you as responsible.~emptyTitle=No vehicles to show~emptyMessage=No vehicle in the current report matches.~showAll=Show all vehicles~noAsset=No asset code~assignedToYou=Assigned to you~assignedToSomeone=Assigned to someone else~unassigned=Not assigned~responsible=Responsible~assignToMe=Assign to me~noStage=No stage~daysUnknown=Days down not known~daysDown=days down~released=Released~nothingChanged=Nothing has changed.~saved=Vehicle updated.~saveFailed=The update could not be saved. Try again.~staleTitle=Updated by someone else~staleMessage=This vehicle was updated by someone else after you opened it. Reload to see the latest details, then make your change again.~cancel=Cancel~reload=Reload~goneMessage=This vehicle is no longer in the report you can see.~discardTitle=Discard changes?~discardMessage=Your changes to this vehicle have not been saved.~keepEditing=Keep editing~discard=Discard~readOnly=You can view this vehicle but not update it.~stage=Current stage~delayReason=Delay reason~detailedReason=Detailed reason~partsStatus=Parts status~mrNumber=MR number~poNumber=PO number~expectedPartDate=Expected part date~expectedReleaseDate=Expected release date~workDone=Work done~actionTaken=Action taken~nextAction=Next action~blocker=Blocker~remarks=Remarks~save=Save update~notSet=Not set~clearDate=Clear date~complaint=Complaint~lastUpdatedBy=Last updated by~nobody=No one yet~err_detailRequired=Write the detailed reason when the delay reason is Other.~err_notInList=Choose a value from the list.~err_invalidDate=Enter a valid date.~err_dateRange=Enter a realistic date.~err_releaseBeforePart=The release date cannot be before the part date.~err_tooLong=This text is too long.~sec_stage=Stage and delay~sec_parts=Parts~sec_work=Work and release'**
  String get workshopStatusCopyCatalog;

  /// Display labels for the Workshop Status stage, delay reason and parts status values, keyed by vocabKey. Display only: the English value is what is saved.
  ///
  /// In en, this message translates to:
  /// **'newly_reported=Newly Reported~waiting_for_diagnosis=Waiting for Diagnosis~diagnosis_in_progress=Diagnosis in Progress~repair_in_progress=Repair in Progress~waiting=Waiting~waiting_for_parts=Waiting for Parts~waiting_for_approval=Waiting for Approval~waiting_for_manpower=Waiting for Manpower~waiting_for_external_vendor=Waiting for External Vendor~external_repair=External Repair~testing=Testing~road_test=Road Test~qc_inspection=QC / Inspection~ready_for_release=Ready for Release~operational_hold=Operational Hold~waiting_for_spare_parts=Waiting for Spare Parts~spare_parts_not_available=Spare Parts Not Available~mr_pending=MR Pending~po_pending=PO Pending~supplier_delivery_pending=Supplier Delivery Pending~technician_not_available=Technician Not Available~specialist_technician_required=Specialist Technician Required~waiting_for_workshop_bay=Waiting for Workshop Bay~waiting_for_tools_equipment=Waiting for Tools / Equipment~sent_to_external_workshop=Sent to External Workshop~waiting_for_budget_approval=Waiting for Budget Approval~waiting_for_vehicle_recovery_towing=Waiting for Vehicle Recovery / Towing~waiting_for_site_to_release_vehicle=Waiting for Site to Release Vehicle~waiting_for_testing=Waiting for Testing~waiting_for_road_test=Waiting for Road Test~waiting_for_qc_inspection=Waiting for QC / Inspection~accident_repair=Accident Repair~warranty_claim=Warranty Claim~major_engine_repair=Major Engine Repair~major_gearbox_repair=Major Gearbox Repair~electrical_issue=Electrical Issue~hydraulic_issue=Hydraulic Issue~tyre_related=Tyre Related~body_repair=Body Repair~no_operator_driver=No Operator / Driver~other=Other~not_required=Not Required~required=Required~checking_store=Checking Store~available_in_store=Available in Store~mr_raised=MR Raised~mr_approved=MR Approved~po_issued=PO Issued~supplier_confirmed=Supplier Confirmed~in_transit=In Transit~partially_received=Partially Received~received=Received~not_available=Not Available~alternative_part_under_review=Alternative Part Under Review'**
  String get workshopStatusVocabCatalog;

  /// No description provided for @inspectionMeterBelowPreviousOdometer.
  ///
  /// In en, this message translates to:
  /// **'Lower than the last recorded reading ({value} km). Saved anyway - check it is correct.'**
  String inspectionMeterBelowPreviousOdometer(String value);

  /// No description provided for @inspectionMeterBelowPreviousHours.
  ///
  /// In en, this message translates to:
  /// **'Lower than the last recorded reading ({value} h). Saved anyway - check it is correct.'**
  String inspectionMeterBelowPreviousHours(String value);

  /// No description provided for @inspectionPhotoUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Photo not available on this device'**
  String get inspectionPhotoUnavailable;

  /// No description provided for @inspectionPhotoOpenLabel.
  ///
  /// In en, this message translates to:
  /// **'Open photo'**
  String get inspectionPhotoOpenLabel;

  /// No description provided for @inspectionPhotoSaveAction.
  ///
  /// In en, this message translates to:
  /// **'Save photo'**
  String get inspectionPhotoSaveAction;

  /// No description provided for @inspectionPhotoShareAction.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get inspectionPhotoShareAction;

  /// No description provided for @inspectionPhotoSaved.
  ///
  /// In en, this message translates to:
  /// **'Photo saved'**
  String get inspectionPhotoSaved;

  /// No description provided for @inspectionPhotoActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not get the photo. Check your connection and try again.'**
  String get inspectionPhotoActionFailed;

  /// No description provided for @inspectionRaiseActionButton.
  ///
  /// In en, this message translates to:
  /// **'Raise action'**
  String get inspectionRaiseActionButton;

  /// No description provided for @inspectionRaiseActionNeedsSync.
  ///
  /// In en, this message translates to:
  /// **'An action can be raised once this inspection has synced.'**
  String get inspectionRaiseActionNeedsSync;

  /// No description provided for @inspectionRaiseActionTitle.
  ///
  /// In en, this message translates to:
  /// **'Raise action for {assetNo}'**
  String inspectionRaiseActionTitle(String assetNo);

  /// No description provided for @inspectionRaiseActionVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle {assetNo}. Actions are raised for this vehicle only.'**
  String inspectionRaiseActionVehicle(String assetNo);

  /// No description provided for @inspectionRaiseActionAlreadyRaised.
  ///
  /// In en, this message translates to:
  /// **'{count} already raised from this inspection.'**
  String inspectionRaiseActionAlreadyRaised(int count);

  /// No description provided for @inspectionRaiseActionNothingTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing left to raise'**
  String get inspectionRaiseActionNothingTitle;

  /// No description provided for @inspectionRaiseActionNothingMessage.
  ///
  /// In en, this message translates to:
  /// **'Every finding on this inspection already has an action.'**
  String get inspectionRaiseActionNothingMessage;

  /// No description provided for @inspectionActionInstructionLabel.
  ///
  /// In en, this message translates to:
  /// **'How it should be done'**
  String get inspectionActionInstructionLabel;

  /// No description provided for @inspectionActionCommentLabel.
  ///
  /// In en, this message translates to:
  /// **'Remark or comment'**
  String get inspectionActionCommentLabel;

  /// No description provided for @inspectionActionCommentHint.
  ///
  /// In en, this message translates to:
  /// **'Anything the person should know'**
  String get inspectionActionCommentHint;

  /// No description provided for @inspectionActionDueDate.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String inspectionActionDueDate(String date);

  /// No description provided for @inspectionAssignToLabel.
  ///
  /// In en, this message translates to:
  /// **'Assign to'**
  String get inspectionAssignToLabel;

  /// No description provided for @inspectionAssigneeNone.
  ///
  /// In en, this message translates to:
  /// **'Not assigned yet'**
  String get inspectionAssigneeNone;

  /// No description provided for @inspectionAssigneeTyreMen.
  ///
  /// In en, this message translates to:
  /// **'Tyre men'**
  String get inspectionAssigneeTyreMen;

  /// No description provided for @inspectionAssigneeDrivers.
  ///
  /// In en, this message translates to:
  /// **'Drivers'**
  String get inspectionAssigneeDrivers;

  /// No description provided for @inspectionAssigneeSupervisors.
  ///
  /// In en, this message translates to:
  /// **'Supervisors'**
  String get inspectionAssigneeSupervisors;

  /// No description provided for @inspectionAssigneeEveryone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get inspectionAssigneeEveryone;

  /// No description provided for @inspectionAssigneeSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name'**
  String get inspectionAssigneeSearchHint;

  /// No description provided for @inspectionAssigneeLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load people.'**
  String get inspectionAssigneeLoadFailed;

  /// No description provided for @inspectionAssigneeNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No one matches.'**
  String get inspectionAssigneeNoMatch;

  /// No description provided for @inspectionRaiseActionSubmit.
  ///
  /// In en, this message translates to:
  /// **'Raise {count} action(s)'**
  String inspectionRaiseActionSubmit(int count);

  /// No description provided for @inspectionRaiseActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not raise the action. Try again.'**
  String get inspectionRaiseActionFailed;

  /// No description provided for @inspectionRaiseActionLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not check which actions already exist.'**
  String get inspectionRaiseActionLoadFailed;

  /// No description provided for @inspectionRaiseActionDone.
  ///
  /// In en, this message translates to:
  /// **'Raised {created}, already raised {skipped}, failed {failed}.'**
  String inspectionRaiseActionDone(int created, int skipped, int failed);

  /// No description provided for @loginForgotTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get loginForgotTitle;

  /// No description provided for @loginForgotPrompt.
  ///
  /// In en, this message translates to:
  /// **'Enter your username or employee ID. Your company\'s admin will set a new password for you.'**
  String get loginForgotPrompt;

  /// No description provided for @loginForgotIdentifierLabel.
  ///
  /// In en, this message translates to:
  /// **'Username or employee ID'**
  String get loginForgotIdentifierLabel;

  /// No description provided for @loginForgotIdentifierRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your username or employee ID.'**
  String get loginForgotIdentifierRequired;

  /// No description provided for @loginForgotSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get loginForgotSubmit;

  /// No description provided for @loginForgotSent.
  ///
  /// In en, this message translates to:
  /// **'Your request was sent to your company\'s admin. They will set a new password for you.'**
  String get loginForgotSent;

  /// No description provided for @loginForgotFailed.
  ///
  /// In en, this message translates to:
  /// **'The request could not be sent. Check your connection and try again.'**
  String get loginForgotFailed;

  /// No description provided for @wfBlockCauseTitle.
  ///
  /// In en, this message translates to:
  /// **'Why is this work blocked?'**
  String get wfBlockCauseTitle;

  /// No description provided for @wfBlockCauseWaitingStock.
  ///
  /// In en, this message translates to:
  /// **'Waiting for stock or parts'**
  String get wfBlockCauseWaitingStock;

  /// No description provided for @wfBlockCauseWaitingEquipment.
  ///
  /// In en, this message translates to:
  /// **'Waiting for tools or equipment'**
  String get wfBlockCauseWaitingEquipment;

  /// No description provided for @wfBlockCauseVehicleUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Vehicle not available'**
  String get wfBlockCauseVehicleUnavailable;

  /// No description provided for @wfBlockCauseSafetyHold.
  ///
  /// In en, this message translates to:
  /// **'Safety hold'**
  String get wfBlockCauseSafetyHold;

  /// No description provided for @wfBlockCauseWaitingApproval.
  ///
  /// In en, this message translates to:
  /// **'Waiting for approval'**
  String get wfBlockCauseWaitingApproval;

  /// No description provided for @wfBlockCauseWaitingManpower.
  ///
  /// In en, this message translates to:
  /// **'Waiting for more people'**
  String get wfBlockCauseWaitingManpower;

  /// No description provided for @wfBlockCauseOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get wfBlockCauseOther;

  /// No description provided for @wfBlockCauseNotRecorded.
  ///
  /// In en, this message translates to:
  /// **'Cause not recorded'**
  String get wfBlockCauseNotRecorded;

  /// No description provided for @wfBlockCauseRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose why the work is blocked.'**
  String get wfBlockCauseRequired;

  /// No description provided for @wfBlockNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Details (required)'**
  String get wfBlockNoteLabel;

  /// No description provided for @wfDialogCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get wfDialogCancel;

  /// No description provided for @wfRefusedInvalidTransition.
  ///
  /// In en, this message translates to:
  /// **'The assignment had already moved on when this update arrived.'**
  String get wfRefusedInvalidTransition;

  /// No description provided for @wfRefusedNotFound.
  ///
  /// In en, this message translates to:
  /// **'This assignment is no longer available to you.'**
  String get wfRefusedNotFound;

  /// No description provided for @wfRefusedForbidden.
  ///
  /// In en, this message translates to:
  /// **'Only the assigned employee can do this.'**
  String get wfRefusedForbidden;

  /// No description provided for @wfRefusedNoteRequired.
  ///
  /// In en, this message translates to:
  /// **'A note is required for this update.'**
  String get wfRefusedNoteRequired;

  /// No description provided for @wfRefusedKeyReuse.
  ///
  /// In en, this message translates to:
  /// **'This update conflicted with an earlier one. Refresh and try again.'**
  String get wfRefusedKeyReuse;

  /// No description provided for @wfRefusedSelfReview.
  ///
  /// In en, this message translates to:
  /// **'You cannot review work you were assigned to.'**
  String get wfRefusedSelfReview;

  /// No description provided for @wfRefusedEvidenceRequired.
  ///
  /// In en, this message translates to:
  /// **'This work needs evidence before it can be completed. Attach a photo or document, then try again.'**
  String get wfRefusedEvidenceRequired;

  /// No description provided for @wfRefusedRecordRequired.
  ///
  /// In en, this message translates to:
  /// **'This work must be linked to its record before it can be verified.'**
  String get wfRefusedRecordRequired;

  /// No description provided for @wfRefusedReviewNoteRequired.
  ///
  /// In en, this message translates to:
  /// **'A review note is required to verify this work.'**
  String get wfRefusedReviewNoteRequired;

  /// No description provided for @wfRefusedRecordNotFound.
  ///
  /// In en, this message translates to:
  /// **'The linked record could not be found.'**
  String get wfRefusedRecordNotFound;

  /// No description provided for @wfRefusedAssetMismatch.
  ///
  /// In en, this message translates to:
  /// **'The record belongs to a different asset.'**
  String get wfRefusedAssetMismatch;

  /// No description provided for @wfRefusedRecordAlreadyLinked.
  ///
  /// In en, this message translates to:
  /// **'That record is already linked to another assignment.'**
  String get wfRefusedRecordAlreadyLinked;

  /// No description provided for @wfRefusedRecordTypeMismatch.
  ///
  /// In en, this message translates to:
  /// **'That record is not the type this work needs.'**
  String get wfRefusedRecordTypeMismatch;

  /// No description provided for @wfRefusedUnknown.
  ///
  /// In en, this message translates to:
  /// **'The server did not accept this update.'**
  String get wfRefusedUnknown;

  /// No description provided for @wfRefusedCurrentStatus.
  ///
  /// In en, this message translates to:
  /// **'Current status: {status}.'**
  String wfRefusedCurrentStatus(String status);

  /// No description provided for @wfAssetLine.
  ///
  /// In en, this message translates to:
  /// **'Asset {asset}'**
  String wfAssetLine(String asset);

  /// No description provided for @wfTyreLine.
  ///
  /// In en, this message translates to:
  /// **'Tyre {serial}'**
  String wfTyreLine(String serial);

  /// No description provided for @wfTyrePositionLine.
  ///
  /// In en, this message translates to:
  /// **'Position {position}'**
  String wfTyrePositionLine(String position);

  /// No description provided for @wfRecordNeeded.
  ///
  /// In en, this message translates to:
  /// **'Needs a linked {record} before review'**
  String wfRecordNeeded(String record);

  /// No description provided for @wfRecordLinked.
  ///
  /// In en, this message translates to:
  /// **'Linked {record}'**
  String wfRecordLinked(String record);

  /// No description provided for @wfRecordTyreRecord.
  ///
  /// In en, this message translates to:
  /// **'tyre record'**
  String get wfRecordTyreRecord;

  /// No description provided for @wfRecordTyreServiceEvent.
  ///
  /// In en, this message translates to:
  /// **'tyre service event'**
  String get wfRecordTyreServiceEvent;

  /// No description provided for @wfRecordWorkOrder.
  ///
  /// In en, this message translates to:
  /// **'work order'**
  String get wfRecordWorkOrder;

  /// No description provided for @wfRecordInspection.
  ///
  /// In en, this message translates to:
  /// **'inspection'**
  String get wfRecordInspection;

  /// No description provided for @wfEvidenceCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No evidence yet} =1{1 evidence file} other{{count} evidence files}}'**
  String wfEvidenceCount(int count);

  /// No description provided for @wfEvidenceCountUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Evidence count unavailable'**
  String get wfEvidenceCountUnavailable;

  /// No description provided for @wfEvidenceAdd.
  ///
  /// In en, this message translates to:
  /// **'Add evidence'**
  String get wfEvidenceAdd;

  /// No description provided for @wfEvidenceTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get wfEvidenceTakePhoto;

  /// No description provided for @wfEvidenceChoosePhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo'**
  String get wfEvidenceChoosePhoto;

  /// No description provided for @wfEvidenceChoosePdf.
  ///
  /// In en, this message translates to:
  /// **'Choose a PDF'**
  String get wfEvidenceChoosePdf;

  /// No description provided for @wfEvidenceUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading evidence...'**
  String get wfEvidenceUploading;

  /// No description provided for @wfEvidenceUploaded.
  ///
  /// In en, this message translates to:
  /// **'Evidence uploaded.'**
  String get wfEvidenceUploaded;

  /// No description provided for @wfEvidenceFailed.
  ///
  /// In en, this message translates to:
  /// **'The evidence could not be uploaded. Check your connection and try again.'**
  String get wfEvidenceFailed;

  /// No description provided for @wfEvidenceTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Evidence must be between 1 byte and 10 MB.'**
  String get wfEvidenceTooLarge;

  /// No description provided for @wfEvidenceUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Only JPG, PNG or PDF files can be attached.'**
  String get wfEvidenceUnsupported;

  /// No description provided for @wfEvidenceOnlineOnly.
  ///
  /// In en, this message translates to:
  /// **'Evidence is uploaded straight away and needs a connection. It is not saved for later.'**
  String get wfEvidenceOnlineOnly;

  /// No description provided for @wfEvidenceNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Evidence can be added only while the work is accepted, in progress or blocked.'**
  String get wfEvidenceNotAllowed;

  /// No description provided for @wfEvidenceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Evidence cannot be added from saved data. Refresh while online and try again.'**
  String get wfEvidenceUnavailable;

  /// No description provided for @handoverNavTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle handover'**
  String get handoverNavTitle;

  /// No description provided for @handoverNewAction.
  ///
  /// In en, this message translates to:
  /// **'New handover'**
  String get handoverNewAction;

  /// No description provided for @handoverTabMine.
  ///
  /// In en, this message translates to:
  /// **'My handovers'**
  String get handoverTabMine;

  /// No description provided for @handoverTabToSign.
  ///
  /// In en, this message translates to:
  /// **'To sign'**
  String get handoverTabToSign;

  /// No description provided for @handoverPendingSync.
  ///
  /// In en, this message translates to:
  /// **'Some handovers are waiting to sync.'**
  String get handoverPendingSync;

  /// No description provided for @handoverEmptyMineTitle.
  ///
  /// In en, this message translates to:
  /// **'No handovers yet'**
  String get handoverEmptyMineTitle;

  /// No description provided for @handoverEmptyMineMessage.
  ///
  /// In en, this message translates to:
  /// **'Start a vehicle handover to record a check-out or check-in.'**
  String get handoverEmptyMineMessage;

  /// No description provided for @handoverEmptyToSignTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to sign'**
  String get handoverEmptyToSignTitle;

  /// No description provided for @handoverEmptyToSignMessage.
  ///
  /// In en, this message translates to:
  /// **'Handovers awaiting your sign-off will appear here.'**
  String get handoverEmptyToSignMessage;

  /// No description provided for @handoverListLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'The handovers could not be loaded.'**
  String get handoverListLoadFailed;

  /// No description provided for @handoverDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Handover'**
  String get handoverDetailTitle;

  /// No description provided for @handoverNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Handover not found'**
  String get handoverNotFoundTitle;

  /// No description provided for @handoverNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'This handover is no longer available.'**
  String get handoverNotFoundMessage;

  /// No description provided for @handoverDocumentNoLabel.
  ///
  /// In en, this message translates to:
  /// **'Document no.'**
  String get handoverDocumentNoLabel;

  /// No description provided for @handoverFromDriverLabel.
  ///
  /// In en, this message translates to:
  /// **'From driver'**
  String get handoverFromDriverLabel;

  /// No description provided for @handoverToDriverLabel.
  ///
  /// In en, this message translates to:
  /// **'To driver'**
  String get handoverToDriverLabel;

  /// No description provided for @handoverOdometerLabel.
  ///
  /// In en, this message translates to:
  /// **'Odometer'**
  String get handoverOdometerLabel;

  /// No description provided for @handoverFuelLabel.
  ///
  /// In en, this message translates to:
  /// **'Fuel level'**
  String get handoverFuelLabel;

  /// No description provided for @handoverConditionLabel.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get handoverConditionLabel;

  /// No description provided for @handoverCleanlinessLabel.
  ///
  /// In en, this message translates to:
  /// **'Cleanliness'**
  String get handoverCleanlinessLabel;

  /// No description provided for @handoverCapturedLabel.
  ///
  /// In en, this message translates to:
  /// **'Captured'**
  String get handoverCapturedLabel;

  /// No description provided for @handoverTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Handover type'**
  String get handoverTypeLabel;

  /// No description provided for @handoverTypeCheckout.
  ///
  /// In en, this message translates to:
  /// **'Check-out'**
  String get handoverTypeCheckout;

  /// No description provided for @handoverTypeCheckin.
  ///
  /// In en, this message translates to:
  /// **'Check-in'**
  String get handoverTypeCheckin;

  /// No description provided for @handoverConditionExcellent.
  ///
  /// In en, this message translates to:
  /// **'Excellent'**
  String get handoverConditionExcellent;

  /// No description provided for @handoverConditionGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get handoverConditionGood;

  /// No description provided for @handoverConditionFair.
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get handoverConditionFair;

  /// No description provided for @handoverConditionPoor.
  ///
  /// In en, this message translates to:
  /// **'Poor'**
  String get handoverConditionPoor;

  /// No description provided for @handoverCleanlinessClean.
  ///
  /// In en, this message translates to:
  /// **'Clean'**
  String get handoverCleanlinessClean;

  /// No description provided for @handoverCleanlinessAcceptable.
  ///
  /// In en, this message translates to:
  /// **'Acceptable'**
  String get handoverCleanlinessAcceptable;

  /// No description provided for @handoverCleanlinessDirty.
  ///
  /// In en, this message translates to:
  /// **'Dirty'**
  String get handoverCleanlinessDirty;

  /// No description provided for @handoverPhotosLabel.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get handoverPhotosLabel;

  /// No description provided for @handoverNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get handoverNotesLabel;

  /// No description provided for @handoverNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Anything worth recording about the handover'**
  String get handoverNotesHint;

  /// No description provided for @handoverSignatureLabel.
  ///
  /// In en, this message translates to:
  /// **'Driver signature'**
  String get handoverSignatureLabel;

  /// No description provided for @handoverSignatureMissing.
  ///
  /// In en, this message translates to:
  /// **'No driver signature recorded.'**
  String get handoverSignatureMissing;

  /// No description provided for @handoverReviewNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Review note'**
  String get handoverReviewNoteLabel;

  /// No description provided for @handoverStatusColumn.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get handoverStatusColumn;

  /// No description provided for @handoverSignoffTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign-off'**
  String get handoverSignoffTitle;

  /// No description provided for @handoverRungDriver.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get handoverRungDriver;

  /// No description provided for @handoverRungSupervisor.
  ///
  /// In en, this message translates to:
  /// **'Fleet supervisor'**
  String get handoverRungSupervisor;

  /// No description provided for @handoverRungIncharge.
  ///
  /// In en, this message translates to:
  /// **'Fleet incharge'**
  String get handoverRungIncharge;

  /// No description provided for @handoverRungSigned.
  ///
  /// In en, this message translates to:
  /// **'Signed'**
  String get handoverRungSigned;

  /// No description provided for @handoverRungWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get handoverRungWaiting;

  /// No description provided for @handoverRungPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get handoverRungPending;

  /// No description provided for @handoverYourDecisionTitle.
  ///
  /// In en, this message translates to:
  /// **'Your decision'**
  String get handoverYourDecisionTitle;

  /// No description provided for @handoverSignatureSignLabel.
  ///
  /// In en, this message translates to:
  /// **'Sign below'**
  String get handoverSignatureSignLabel;

  /// No description provided for @handoverSigningAs.
  ///
  /// In en, this message translates to:
  /// **'Signing as'**
  String get handoverSigningAs;

  /// No description provided for @handoverSignNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get handoverSignNoteLabel;

  /// No description provided for @handoverSignNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Add a note for this decision'**
  String get handoverSignNoteHint;

  /// No description provided for @handoverSignApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get handoverSignApprove;

  /// No description provided for @handoverSignReturn.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get handoverSignReturn;

  /// No description provided for @handoverSignNeededTitle.
  ///
  /// In en, this message translates to:
  /// **'Signature needed'**
  String get handoverSignNeededTitle;

  /// No description provided for @handoverSignNeededMessage.
  ///
  /// In en, this message translates to:
  /// **'Draw your signature before approving.'**
  String get handoverSignNeededMessage;

  /// No description provided for @handoverReasonNeededTitle.
  ///
  /// In en, this message translates to:
  /// **'Reason needed'**
  String get handoverReasonNeededTitle;

  /// No description provided for @handoverReasonNeededMessage.
  ///
  /// In en, this message translates to:
  /// **'Add a note explaining why this handover is returned.'**
  String get handoverReasonNeededMessage;

  /// No description provided for @handoverSignedTitle.
  ///
  /// In en, this message translates to:
  /// **'Signed'**
  String get handoverSignedTitle;

  /// No description provided for @handoverSignedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your sign-off has been recorded.'**
  String get handoverSignedMessage;

  /// No description provided for @handoverReturnedTitle.
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get handoverReturnedTitle;

  /// No description provided for @handoverReturnedMessage.
  ///
  /// In en, this message translates to:
  /// **'This handover has been returned for correction.'**
  String get handoverReturnedMessage;

  /// No description provided for @handoverSignFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not record'**
  String get handoverSignFailedTitle;

  /// No description provided for @handoverSignFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'The decision could not be recorded. Try again.'**
  String get handoverSignFailedMessage;

  /// No description provided for @handoverStayHere.
  ///
  /// In en, this message translates to:
  /// **'Stay here'**
  String get handoverStayHere;

  /// No description provided for @handoverBackToList.
  ///
  /// In en, this message translates to:
  /// **'Back to list'**
  String get handoverBackToList;

  /// No description provided for @handoverStatusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get handoverStatusDraft;

  /// No description provided for @handoverStatusPendingSupervisor.
  ///
  /// In en, this message translates to:
  /// **'Awaiting supervisor'**
  String get handoverStatusPendingSupervisor;

  /// No description provided for @handoverStatusPendingIncharge.
  ///
  /// In en, this message translates to:
  /// **'Awaiting incharge'**
  String get handoverStatusPendingIncharge;

  /// No description provided for @handoverStatusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get handoverStatusApproved;

  /// No description provided for @handoverStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get handoverStatusRejected;

  /// No description provided for @handoverDamageSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Damage'**
  String get handoverDamageSectionTitle;

  /// No description provided for @handoverNoDamage.
  ///
  /// In en, this message translates to:
  /// **'No damage recorded'**
  String get handoverNoDamage;

  /// No description provided for @handoverAddDamage.
  ///
  /// In en, this message translates to:
  /// **'Add damage'**
  String get handoverAddDamage;

  /// No description provided for @handoverDamageAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add damage'**
  String get handoverDamageAddTitle;

  /// No description provided for @handoverDamageEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit damage'**
  String get handoverDamageEditTitle;

  /// No description provided for @handoverDamageViewLabel.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get handoverDamageViewLabel;

  /// No description provided for @handoverDamageTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Damage type'**
  String get handoverDamageTypeLabel;

  /// No description provided for @handoverDamageLevelLabel.
  ///
  /// In en, this message translates to:
  /// **'Severity'**
  String get handoverDamageLevelLabel;

  /// No description provided for @handoverDamageNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get handoverDamageNoteLabel;

  /// No description provided for @handoverDamageNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Describe the damage'**
  String get handoverDamageNoteHint;

  /// No description provided for @handoverDamagePhotoLabel.
  ///
  /// In en, this message translates to:
  /// **'Damage photo'**
  String get handoverDamagePhotoLabel;

  /// No description provided for @handoverDamagePhotoStored.
  ///
  /// In en, this message translates to:
  /// **'Photo attached'**
  String get handoverDamagePhotoStored;

  /// No description provided for @handoverDamageSave.
  ///
  /// In en, this message translates to:
  /// **'Save damage'**
  String get handoverDamageSave;

  /// No description provided for @handoverViewFront.
  ///
  /// In en, this message translates to:
  /// **'Front'**
  String get handoverViewFront;

  /// No description provided for @handoverViewRear.
  ///
  /// In en, this message translates to:
  /// **'Rear'**
  String get handoverViewRear;

  /// No description provided for @handoverViewLeft.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get handoverViewLeft;

  /// No description provided for @handoverViewRight.
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get handoverViewRight;

  /// No description provided for @handoverViewTop.
  ///
  /// In en, this message translates to:
  /// **'Top'**
  String get handoverViewTop;

  /// No description provided for @handoverDamageScratch.
  ///
  /// In en, this message translates to:
  /// **'Scratch'**
  String get handoverDamageScratch;

  /// No description provided for @handoverDamageDent.
  ///
  /// In en, this message translates to:
  /// **'Dent'**
  String get handoverDamageDent;

  /// No description provided for @handoverDamageCrack.
  ///
  /// In en, this message translates to:
  /// **'Crack'**
  String get handoverDamageCrack;

  /// No description provided for @handoverDamageChip.
  ///
  /// In en, this message translates to:
  /// **'Chip'**
  String get handoverDamageChip;

  /// No description provided for @handoverDamageBroken.
  ///
  /// In en, this message translates to:
  /// **'Broken'**
  String get handoverDamageBroken;

  /// No description provided for @handoverDamageMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get handoverDamageMissing;

  /// No description provided for @handoverDamageRust.
  ///
  /// In en, this message translates to:
  /// **'Rust'**
  String get handoverDamageRust;

  /// No description provided for @handoverDamageOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get handoverDamageOther;

  /// No description provided for @handoverLevelMinor.
  ///
  /// In en, this message translates to:
  /// **'Minor'**
  String get handoverLevelMinor;

  /// No description provided for @handoverLevelModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get handoverLevelModerate;

  /// No description provided for @handoverLevelSevere.
  ///
  /// In en, this message translates to:
  /// **'Major'**
  String get handoverLevelSevere;

  /// No description provided for @handoverViewColumn.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get handoverViewColumn;

  /// No description provided for @handoverDamageColumn.
  ///
  /// In en, this message translates to:
  /// **'Damage'**
  String get handoverDamageColumn;

  /// No description provided for @handoverLevelColumn.
  ///
  /// In en, this message translates to:
  /// **'Severity'**
  String get handoverLevelColumn;

  /// No description provided for @handoverAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get handoverAddPhoto;

  /// No description provided for @handoverPhotoCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get handoverPhotoCamera;

  /// No description provided for @handoverPhotoGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get handoverPhotoGallery;

  /// No description provided for @handoverNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New handover'**
  String get handoverNewTitle;

  /// No description provided for @handoverStepVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get handoverStepVehicle;

  /// No description provided for @handoverStepCondition.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get handoverStepCondition;

  /// No description provided for @handoverStepPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get handoverStepPhotos;

  /// No description provided for @handoverStepSignature.
  ///
  /// In en, this message translates to:
  /// **'Signature'**
  String get handoverStepSignature;

  /// No description provided for @handoverStepReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get handoverStepReview;

  /// No description provided for @handoverVehicleLabel.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get handoverVehicleLabel;

  /// No description provided for @handoverScanAsset.
  ///
  /// In en, this message translates to:
  /// **'Scan asset'**
  String get handoverScanAsset;

  /// No description provided for @handoverSelectedAsset.
  ///
  /// In en, this message translates to:
  /// **'Selected vehicle'**
  String get handoverSelectedAsset;

  /// No description provided for @handoverVehicleSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by asset number'**
  String get handoverVehicleSearchHint;

  /// No description provided for @handoverVehicleStartTyping.
  ///
  /// In en, this message translates to:
  /// **'Type at least two characters to search.'**
  String get handoverVehicleStartTyping;

  /// No description provided for @handoverVehicleNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No vehicle matches that search.'**
  String get handoverVehicleNoMatch;

  /// No description provided for @handoverVehicleLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Vehicles could not be loaded.'**
  String get handoverVehicleLoadFailed;

  /// No description provided for @handoverDriverHint.
  ///
  /// In en, this message translates to:
  /// **'Driver name'**
  String get handoverDriverHint;

  /// No description provided for @handoverSignatureHint.
  ///
  /// In en, this message translates to:
  /// **'Ask the driver to sign.'**
  String get handoverSignatureHint;

  /// No description provided for @handoverNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get handoverNext;

  /// No description provided for @handoverSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit handover'**
  String get handoverSubmit;

  /// No description provided for @handoverNeedsVehicle.
  ///
  /// In en, this message translates to:
  /// **'Select a vehicle first.'**
  String get handoverNeedsVehicle;

  /// No description provided for @handoverNeedsDriver.
  ///
  /// In en, this message translates to:
  /// **'Enter the driver handing over or receiving.'**
  String get handoverNeedsDriver;

  /// No description provided for @handoverNeedsType.
  ///
  /// In en, this message translates to:
  /// **'Choose a handover type.'**
  String get handoverNeedsType;

  /// No description provided for @handoverNeedsCondition.
  ///
  /// In en, this message translates to:
  /// **'Set the vehicle condition.'**
  String get handoverNeedsCondition;

  /// No description provided for @handoverNeedsSignature.
  ///
  /// In en, this message translates to:
  /// **'Capture the driver signature.'**
  String get handoverNeedsSignature;

  /// No description provided for @handoverInvalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number.'**
  String get handoverInvalidNumber;

  /// No description provided for @handoverInvalidFuel.
  ///
  /// In en, this message translates to:
  /// **'Fuel level must be between 0 and 100.'**
  String get handoverInvalidFuel;

  /// No description provided for @handoverSubmittedTitle.
  ///
  /// In en, this message translates to:
  /// **'Handover submitted'**
  String get handoverSubmittedTitle;

  /// No description provided for @handoverSubmittedMessage.
  ///
  /// In en, this message translates to:
  /// **'The handover was sent for sign-off.'**
  String get handoverSubmittedMessage;

  /// No description provided for @handoverQueuedTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved offline'**
  String get handoverQueuedTitle;

  /// No description provided for @handoverQueuedMessage.
  ///
  /// In en, this message translates to:
  /// **'The handover will sync when you are back online.'**
  String get handoverQueuedMessage;

  /// No description provided for @handoverQueuedWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved, photos pending'**
  String get handoverQueuedWarningTitle;

  /// No description provided for @handoverQueuedWarningMessage.
  ///
  /// In en, this message translates to:
  /// **'The handover was saved but some photos are still waiting to upload.'**
  String get handoverQueuedWarningMessage;

  /// No description provided for @handoverSubmitFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not submit'**
  String get handoverSubmitFailedTitle;

  /// No description provided for @handoverSubmitFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'The handover could not be submitted. It has been saved and will retry.'**
  String get handoverSubmitFailedMessage;

  /// No description provided for @handoverSharePdf.
  ///
  /// In en, this message translates to:
  /// **'Share PDF'**
  String get handoverSharePdf;

  /// No description provided for @handoverPdfTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Handover Report'**
  String get handoverPdfTitle;

  /// No description provided for @handoverPdfDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Handover details'**
  String get handoverPdfDetailsTitle;

  /// No description provided for @handoverPdfSignaturesTitle.
  ///
  /// In en, this message translates to:
  /// **'Signatures'**
  String get handoverPdfSignaturesTitle;

  /// No description provided for @handoverPdfSignaturePending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get handoverPdfSignaturePending;

  /// No description provided for @handoverPdfShareFailed.
  ///
  /// In en, this message translates to:
  /// **'The report could not be shared.'**
  String get handoverPdfShareFailed;

  /// No description provided for @handoverSignatureSaved.
  ///
  /// In en, this message translates to:
  /// **'Signature saved'**
  String get handoverSignatureSaved;

  /// No description provided for @handoverSignatureRedraw.
  ///
  /// In en, this message translates to:
  /// **'Draw a new signature'**
  String get handoverSignatureRedraw;

  /// PDF header line with the generation date and time.
  ///
  /// In en, this message translates to:
  /// **'Generated {date}'**
  String handoverPdfGenerated(String date);

  /// No description provided for @mfaTitle.
  ///
  /// In en, this message translates to:
  /// **'Two-step verification'**
  String get mfaTitle;

  /// No description provided for @mfaMessage.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code from your authenticator app to finish signing in.'**
  String get mfaMessage;

  /// No description provided for @mfaCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get mfaCodeLabel;

  /// No description provided for @mfaVerifyAction.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get mfaVerifyAction;

  /// No description provided for @mfaCodeIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Enter all 6 digits of the code.'**
  String get mfaCodeIncomplete;

  /// No description provided for @mfaCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'That code was not accepted. Check your authenticator app and try again.'**
  String get mfaCodeInvalid;

  /// No description provided for @mfaVerifyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The code could not be checked right now. Check your connection and try again.'**
  String get mfaVerifyUnavailable;

  /// No description provided for @wfOfflineNote.
  ///
  /// In en, this message translates to:
  /// **'Offline: showing saved assignments. Updates you make are kept and sent when you reconnect.'**
  String get wfOfflineNote;

  /// No description provided for @wfPendingSync.
  ///
  /// In en, this message translates to:
  /// **'Pending sync: will be sent when you are online.'**
  String get wfPendingSync;

  /// No description provided for @wfSignInRequired.
  ///
  /// In en, this message translates to:
  /// **'Sign in to update assignments.'**
  String get wfSignInRequired;

  /// No description provided for @wfUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated.'**
  String get wfUpdated;

  /// No description provided for @wfSavedOffline.
  ///
  /// In en, this message translates to:
  /// **'Saved on this device. It will be sent when you are online.'**
  String get wfSavedOffline;

  /// No description provided for @wfUpdateUnavailable.
  ///
  /// In en, this message translates to:
  /// **'That update is not available for this assignment right now.'**
  String get wfUpdateUnavailable;

  /// No description provided for @wfNotAccepted.
  ///
  /// In en, this message translates to:
  /// **'Not accepted: {action}'**
  String wfNotAccepted(String action);

  /// No description provided for @wfDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get wfDismiss;

  /// No description provided for @wfActionAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get wfActionAccept;

  /// No description provided for @wfActionStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get wfActionStart;

  /// No description provided for @wfActionBlock.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get wfActionBlock;

  /// No description provided for @wfActionResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get wfActionResume;

  /// No description provided for @wfActionComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get wfActionComplete;

  /// No description provided for @teamActionTitle.
  ///
  /// In en, this message translates to:
  /// **'Assigned follow-up'**
  String get teamActionTitle;

  /// No description provided for @teamActionFallbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get teamActionFallbackTitle;

  /// No description provided for @teamActionStatusDue.
  ///
  /// In en, this message translates to:
  /// **'Status: {status} · Due: {due}'**
  String teamActionStatusDue(String status, String due);

  /// No description provided for @teamActionDueNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get teamActionDueNotSet;

  /// No description provided for @teamActionBlockReason.
  ///
  /// In en, this message translates to:
  /// **'Block reason'**
  String get teamActionBlockReason;

  /// No description provided for @teamActionCompletionDetails.
  ///
  /// In en, this message translates to:
  /// **'Completion details'**
  String get teamActionCompletionDetails;

  /// No description provided for @teamActionEvidenceCount.
  ///
  /// In en, this message translates to:
  /// **'Evidence ({count})'**
  String teamActionEvidenceCount(int count);

  /// No description provided for @teamActionEvidenceFallback.
  ///
  /// In en, this message translates to:
  /// **'Evidence'**
  String get teamActionEvidenceFallback;

  /// No description provided for @teamActionResolution.
  ///
  /// In en, this message translates to:
  /// **'Resolution: {text}'**
  String teamActionResolution(String text);

  /// No description provided for @teamActionUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading...'**
  String get teamActionUploading;

  /// No description provided for @teamActionSelectPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add a photo'**
  String get teamActionSelectPhoto;

  /// No description provided for @teamActionAttachFile.
  ///
  /// In en, this message translates to:
  /// **'Attach PDF or file'**
  String get teamActionAttachFile;

  /// No description provided for @teamActionStartWork.
  ///
  /// In en, this message translates to:
  /// **'Start work'**
  String get teamActionStartWork;

  /// No description provided for @teamActionBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get teamActionBlocked;

  /// No description provided for @teamActionStatusOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get teamActionStatusOpen;

  /// No description provided for @teamActionStatusAcknowledged.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get teamActionStatusAcknowledged;

  /// No description provided for @teamActionStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get teamActionStatusInProgress;

  /// No description provided for @teamActionStatusEscalated.
  ///
  /// In en, this message translates to:
  /// **'Escalated'**
  String get teamActionStatusEscalated;

  /// No description provided for @teamActionStatusPendingApproval.
  ///
  /// In en, this message translates to:
  /// **'Awaiting approval'**
  String get teamActionStatusPendingApproval;

  /// No description provided for @teamActionStatusResolved.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get teamActionStatusResolved;

  /// No description provided for @teamActionStatusDismissed.
  ///
  /// In en, this message translates to:
  /// **'Dismissed'**
  String get teamActionStatusDismissed;

  /// No description provided for @teamActionSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to view this assignment.'**
  String get teamActionSignIn;

  /// No description provided for @teamActionNotYours.
  ///
  /// In en, this message translates to:
  /// **'This action is not assigned to your account.'**
  String get teamActionNotYours;

  /// No description provided for @teamActionBlockTooShort.
  ///
  /// In en, this message translates to:
  /// **'Enter at least five characters explaining what is blocking the work.'**
  String get teamActionBlockTooShort;

  /// No description provided for @teamActionResolutionTooShort.
  ///
  /// In en, this message translates to:
  /// **'Describe the completed work in at least ten characters.'**
  String get teamActionResolutionTooShort;

  /// No description provided for @teamActionPhotoTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The photo must be smaller than 10 MB.'**
  String get teamActionPhotoTooLarge;

  /// No description provided for @teamActionFileType.
  ///
  /// In en, this message translates to:
  /// **'Only PDF, JPG, PNG or WEBP files can be attached.'**
  String get teamActionFileType;

  /// No description provided for @teamActionFileSize.
  ///
  /// In en, this message translates to:
  /// **'The file must be 10 MB or smaller.'**
  String get teamActionFileSize;

  /// No description provided for @teamActionPhotoUploaded.
  ///
  /// In en, this message translates to:
  /// **'Photo uploaded.'**
  String get teamActionPhotoUploaded;

  /// No description provided for @teamActionOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'The attachment could not be opened. Try again.'**
  String get teamActionOpenFailed;

  /// No description provided for @teamActionLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'This assignment could not be loaded. Check your connection and try again.'**
  String get teamActionLoadFailed;

  /// No description provided for @teamActionSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'The change was not saved. Check your connection and try again.'**
  String get teamActionSaveFailed;

  /// No description provided for @teamActionUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'The file could not be uploaded. Check your connection and try again.'**
  String get teamActionUploadFailed;

  /// No description provided for @teamMessageTitle.
  ///
  /// In en, this message translates to:
  /// **'Team message'**
  String get teamMessageTitle;

  /// No description provided for @teamMessageSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to view this message.'**
  String get teamMessageSignIn;

  /// No description provided for @teamMessageUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This message is not available to this account.'**
  String get teamMessageUnavailable;

  /// No description provided for @teamMessageLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'This message could not be loaded. Please try again.'**
  String get teamMessageLoadFailed;

  /// No description provided for @teamMessageActionFailed.
  ///
  /// In en, this message translates to:
  /// **'That did not go through. Check your connection and try again.'**
  String get teamMessageActionFailed;

  /// No description provided for @teamMessageAcknowledged.
  ///
  /// In en, this message translates to:
  /// **'Acknowledged'**
  String get teamMessageAcknowledged;

  /// No description provided for @teamMessageAckRequired.
  ///
  /// In en, this message translates to:
  /// **'Acknowledgement required'**
  String get teamMessageAckRequired;

  /// No description provided for @teamMessageAcknowledge.
  ///
  /// In en, this message translates to:
  /// **'Acknowledge'**
  String get teamMessageAcknowledge;

  /// No description provided for @teamMessageReplyLabel.
  ///
  /// In en, this message translates to:
  /// **'Reply to team'**
  String get teamMessageReplyLabel;

  /// No description provided for @teamMessageSend.
  ///
  /// In en, this message translates to:
  /// **'Send reply'**
  String get teamMessageSend;

  /// Packed key=value~key=value copy for the inventory count and transfer screens (InventoryCopy).
  ///
  /// In en, this message translates to:
  /// **'myAuditsTitle=My counts~audit=Inventory audit~noAudits=No counts assigned~noAuditsBody=No inventory count is assigned to you right now.~draftsUnreadable=Counts saved on this phone could not be read just now. Nothing was changed. Try again.~unsyncedLines=%n counted lines are saved on this phone and not yet sent. Tap to open.~unsyncedLines_one=1 counted line is saved on this phone and not yet sent. Tap to open.~pendingN=%n not sent~overdue=Overdue~due=Due~notCounting=This audit is not open for counting.~notProvisionedTitle=Inventory counts are not set up yet~notProvisionedBody=The server does not have inventory counting switched on yet. Your administrator needs to finish the inventory setup.~loadFailed=This could not be loaded.~countTitle=Blind count~resumed=Resumed: %n lines from your earlier session.~noLocations=No locations are in this audit.~progress=Locations counted: %a of %b~linesDone=%n lines counted~linesDone_one=1 line counted~unexpectedN=%n unexpected~scanLocation=Scan the location label first~scanItem=Scan an item, serial or barcode~scanCamera=Scan with camera~locations=Locations~atLocation=Counting at~scanningSerialsOf=Scanning serials of~stopSerials=Stop~serialTracked=Serial tracked~linesN=%n lines~linesN_one=1 line~myLines=My counts here~noLinesHere=Nothing counted at this location yet.~confirmedZero=Zero (confirmed)~notCountedYet=Not counted yet~unexpected=Unexpected item~unexpectedHint=Not in this location\'s list. It will be reviewed.~photosN=%n photos~photosN_one=1 photo~submitN=Send %n counted lines~submitN_one=Send 1 counted line~submitDone=%n lines sent.~submitDone_one=1 line sent.~submitNothing=Finish a line before sending.~submitOffline=No connection. Your counts are safe on this phone; send again when you have signal.~submitQueued=No connection. %n counted lines will be sent automatically when the connection returns.~submitQueued_one=No connection. 1 counted line will be sent automatically when the connection returns.~submitPartial=Some lines were not accepted or their photos could not be uploaded. Check the lines marked.~submitFailed=The counts could not be sent. They are still saved on this phone.~draftSaveFailed=This phone could not save the count just now. Do not close the app; try again.~serialCounted=Serial counted.~scan_locationSelected=Location selected.~scan_serialItemSelected=Now scan each unit\'s serial.~scan_locationOutOfScope=That location is not part of this audit.~scan_duplicateSerial=That serial is already counted in this audit.~scan_needsLocation=Scan the location label before counting items.~countedQty=Counted quantity~confirmZero=None found here~confirmZeroHint=Tick only after looking: an empty box is not a count of zero.~serialOne=One serialised unit.~condition=Condition~condition_good=Good~condition_damaged=Damaged~condition_repairable=Repairable~condition_quarantine=Quarantine~condition_scrap=Scrap~remarks=Remarks (optional)~photo=Photo~addPhoto=Add photo~photoFailed=The photo could not be taken.~removeLine=Remove~saveLine=Save~enterQty=Enter the counted quantity, or tick None found here.~invalidQty=Quantities cannot be negative.~confirmZeroFirst=For zero, tick None found here.~state_draft=On phone~state_submitted=Sent~state_rejected=Not accepted~status_draft=Draft~status_scheduled=Scheduled~status_assigned=Assigned~status_in_progress=In progress~status_counting_completed=Counting completed~status_reconciliation=Reconciliation~status_recount=Recount~status_investigation=Investigation~status_approval=Awaiting approval~status_adjustment_posted=Adjustment posted~status_closed=Closed~status_cancelled=Cancelled~status_rejected=Rejected~status_unknown=Status not recorded~type_full=Full count~type_partial=Partial count~type_cycle=Cycle count~type_category=Category count~type_high_value=High-value count~type_surprise=Surprise count~type_bin=Bin count~type_tyre_serial=Tyre serial count~type_vehicle_tyre=Vehicle tyre count~transfersTitle=Stock transfers~transfer=Transfer~noTransfers=No transfers~noTransfersBody=No stock transfers are visible to you.~tstatus_dispatched=Dispatched~tstatus_in_transit=In transit~tstatus_partially_received=Partly received~tstatus_completed=Completed~tstatus_cancelled=Cancelled~tstatus_unknown=Status not recorded~dispatchTitle=Dispatch stock~scanFrom=Scan the FROM location label~scanTo=Scan the TO location label~from=From~to=To~items=Items~noItemsScanned=No items scanned yet.~needFrom=Scan the location the stock leaves from.~needTo=Scan the location the stock goes to.~sameLocation=From and To must be different locations.~needLines=Add at least one line.~dispatchSend=Dispatch~dispatchDone=Transfer dispatched.~transferOffline=No connection. Nothing was sent; try again when you have signal.~transferFailed=The transfer could not be saved.~receiveTitle=Receive transfer~noLines=This transfer has no lines.~outstanding=Still to arrive~outstandingUnknown=Quantity sent not recorded~receiveSend=Confirm receipt~receiveDone=Receipt recorded.~manualSendNote=Your counts stay on this phone until the server confirms them. Without signal, finished lines (with their photos) are sent automatically when the connection returns. Tap Send to send them now.~finishCounting=Finish counting~finishNote=When every location is counted and sent, finish counting so the audit can be reconciled. You cannot add counts afterwards.~finishUnsent=%n lines are still on this phone. Send them before you finish counting.~finishUnsent_one=1 line is still on this phone. Send it before you finish counting.~finishNotOpen=Counting is not open on this audit, so it cannot be finished.~finishOffline=No connection. Finishing counting needs signal; nothing was changed.~finishConfirmTitle=Finish counting?~finishConfirmBody=The audit moves to reconciliation and no more counts can be added. Make sure every location has been counted.~finishCancel=Keep counting~finishDone=Counting finished. The audit is ready for reconciliation.~finishFailed=Counting could not be finished. Try again.~pi_title=Physical inventory~pi_entry=Physical inventory~pi_pendingN=%n waiting to send~pi_startLead=Register what is on the shelves. Nothing here changes official stock; a manager approves the opening balance later.~pi_store=Store~pi_start=Start physical inventory~pi_pickStore=Choose a store first.~pi_scanHint=Scan a bin label, barcode, SKU, OEM or aftermarket number~pi_scanned=Scanned~pi_change=Change~pi_variantUnknown=Material (variant not known)~pi_describe=Not found? Describe the item~pi_ref_description=Description~pi_ref_manufacturer=Manufacturer~pi_ref_oem=OEM part number~pi_ref_aftermarket=Aftermarket part number~pi_ref_company_sku=Company SKU~pi_unidentifiedHint=No price or purchase order needed. Unidentified items get a temporary reference and cannot be issued until reviewed.~pi_qty=Quantity~pi_uom=Unit~pi_condition=Condition~pi_ownership=Ownership~pi_locationHint=Rack, shelf or bin~pi_remarks=Remarks~pi_photoRole=Photo shows~pi_takePhoto=Take photo~pi_photosN=%n photos~pi_saveNext=Save and next~pi_leave=Back to sessions~pi_ledgerRule=Saved items wait on this phone until they are sent. Official stock changes only after another person approves the opening balance.~pi_noMatch=No approved material matches. Describe the item and save it.~pi_searchOffline=Offline: describe the item; it will be sent later.~pi_qtyInvalid=Enter a quantity of zero or more.~pi_savedLocal=Saved. Ready for the next item.~pi_saveFailed=This phone could not save the item. Nothing was lost; try again.~pi_cls_genuine=Genuine~pi_cls_oes=OES~pi_cls_aftermarket=Aftermarket~pi_cls_unknown=Not verified~pi_cond_new=New~pi_cond_used=Used~pi_cond_refurbished=Refurbished~pi_cond_repairable=Repairable~pi_cond_damaged=Damaged~pi_cond_scrap=Scrap~pi_cond_unknown=Unknown~pi_own_owned=Company owned~pi_own_consignment=Consignment~pi_own_supplier=Supplier owned~pi_own_customer=Customer owned~pi_own_unknown=Unknown~pi_role_item=Item~pi_role_label=Label~pi_role_location=Location~pi_role_packaging=Packaging~pi_role_damage=Damage~pi_role_other=Other~pi_attention=Item needs attention~pi_dismiss=Dismiss~pi_err_photo_missing=A photo file was removed from this phone before it was sent. The item itself is saved; dismiss to accept the missing photo.~pi_err_photo_read_failed=A photo could not be read just now. It stays on this phone and will be sent later.~pi_noStores=No store is set up for you yet. Ask an administrator to add the store on the web.~pi_scanStoreLabel=Or scan a store or bin label~pi_bin=Bin~pi_clearBin=Clear bin~pi_binUnknown=This label was not found. Pick the store from the list.~pi_binOtherStore=This bin belongs to another store.~pi_binOffline=Offline: bin kept. It is checked when the item is sent.~pi_captureTitle=Initial Physical Inventory~pi_online=Online~pi_offline=Offline~pi_location=Location~pi_chooseBin=Tap to choose a bin~pi_scanBin=Scan a bin label~pi_searchHint=Scan barcode / Search SKU, OEM, part no...~pi_ref_part_number=Manufacturer part number~pi_classification=Classification~pi_clsPick_genuine=Genuine OEM~pi_clsPick_aftermarket=Aftermarket~pi_clsPick_unknown=Unknown~pi_clsFromCatalog=Set by the approved material~pi_photoEvidence=Photo evidence (min. 1 required)~pi_slot_label=Part number~pi_photoRequired=Take at least one photo before saving.~pi_removePhoto=Remove photo~pi_saveCountNext=Save & count next item~pi_moreDetails=More details~pi_qtyMinus=Decrease quantity (hold for 10)~pi_qtyPlus=Increase quantity (hold for 10)~jc_menu=Issue or return~jc_issueTitle=Issue to job card~jc_returnTitle=Return from job card~jc_stockLine=Stock line~jc_jobCard=Job card number~jc_find=Check job card~jc_asset=Asset~jc_status=Status~jc_notFound=No job card with this number that you can see.~jc_lookupFailed=The job card could not be checked. Check the connection and try again.~jc_checkFirst=Check the job card before sending.~jc_closed=This job card is closed. Material cannot be issued to it.~jc_qty=Quantity~jc_reason=Reason~jc_reasonOptional=Reason (optional)~jc_onHand=On hand~jc_available=Available~jc_send=Issue stock~jc_sendReturn=Return stock~jc_needStock=Choose a stock line.~jc_needJobCard=Enter the job card number.~jc_needQty=Enter a quantity above zero.~jc_moreThanOnHand=That is more than is available on this line.~jc_needReason=Give a reason for the return.~jc_issued=Stock issued to the job card.~jc_returned=Stock returned from the job card.~jc_alreadyPosted=This was already recorded. Nothing was posted twice.~jc_shortage=Not enough stock: %n available. Nothing was posted.~jc_reserved=Reserved for this job card: %n. The issue uses this reservation.~jc_reservedOldest=(%n reservations, the oldest is used first.)~jc_noReservation=No open reservation for this job card on this stock line.~jc_reservationFailed=Could not check reservations. The issue can still be sent.~jc_offline=No connection. Nothing was posted; try again when online.~jc_failed=The stock could not be moved. Please try again.~jc_onlineNote=Needs a connection. The stock moves only when the server confirms it.~jc_returnNote=A return is limited to what this job card took from this line, and comes back at the cost it was issued at.~sr_entry=Receive goods~sr_title=Receive goods~sr_intro=Record what arrived against an approved purchase order. Stock goes in only after a second person approves.~sr_noLines=No open purchase order lines~sr_noLinesBody=Nothing is open to receive at your sites. The purchase order must be approved or ordered and have lines, and your sites must be assigned to you by name.~sr_search=Search PO, item code or name~sr_open=Open %n~sr_ordered=Ordered %n~sr_mine=My recent receipts~sr_status_pending=Waiting for approval~sr_status_approved=Approved, in stock~sr_status_rejected=Rejected~sr_status_cancelled=Withdrawn~sr_formTitle=Record delivery~sr_qtyReceived=Quantity received~sr_qtyRejected=Quantity rejected~sr_rejectionReason=Why rejected~sr_location=Receiving location~sr_noLocation=No receiving location at this site. Ask an admin to add one.~sr_deliveryNoteNo=Delivery note number (optional)~sr_notes=Notes (optional)~sr_photo=Photo of delivery note (optional)~sr_photoTaken=Photo attached~sr_photoRemove=Remove photo~sr_noPrice=The unit price and cost come from the purchase order. You cannot change them.~sr_send=Send for approval~sr_sent=Receipt sent for approval~sr_alreadySent=This receipt was already sent~sr_withdraw=Withdraw~sr_withdrawn=Receipt withdrawn~sr_offline=No connection. Nothing was sent. Try again when online; the same receipt will not be recorded twice.~sr_failed=The receipt could not be sent. Try again.~sr_photoFailed=The photo could not be uploaded. Nothing was sent. Try again, or remove the photo.~sr_qtyRequired=Enter the quantity received.~sr_qtyPositive=The quantity must be above zero.~sr_qtyTooLarge=That quantity is too large.~sr_rejectedRange=Rejected cannot be negative or more than received.~sr_reasonRequired=Say why goods were rejected.~sr_overOpen=More than is still open on this line.~sr_locationRequired=Choose a receiving location.~sr_noteTooLong=The delivery note number is too long.~sr_onlineNote=Online only. Stock does not change until a second person approves.~sr_qtyInvalid=Type the quantity as a plain number, for example 12 or 2.5. Do not use commas.~sr_rejectedInvalid=Type the rejected quantity as a plain number, or leave it empty.~sr_photoOffline=No connection. Connect before taking the photo; it is uploaded with the receipt.~sr_withdrawTitle=Withdraw this receipt?~sr_withdrawBody=It will not go for approval and no stock will change. You can record the delivery again.~sr_keep=Keep it~sr_errSite=This site is not assigned to you by name. Ask an admin to add it to your sites.~sr_errPoStatus=This purchase order is not approved or ordered yet.~sr_errLineClosed=This purchase order line is already closed.~sr_errNotKeeper=Only an approved store keeper can record goods received.~sr_more=More~sr_noMatch=No open line matches your search.~removePhoto=Remove photo~sr_photoKept=The photo is kept on this phone. Send again when there is a connection.~corr_action=Correct stock here~corr_title=Correct stock here~corr_note=The stock is not changed now. A different person reviews your request and photos; only after approval is the stock corrected.~corr_inSystem=In the system~corr_countedShort=Counted now~corr_difference=Difference~corr_countedNow=Quantity at this location now~corr_reasonPick=Why is it different?~corr_r_miscounted=Miscounted~corr_r_found_elsewhere=Found at another location~corr_r_damaged=Damaged~corr_r_missing=Missing~corr_r_wrong_item=Wrong item~corr_r_entry_error=Entry error~corr_r_other=Other~corr_noteOptional=Note (optional)~corr_noteRequired=Say what is wrong~corr_photos=Photos (at least 1)~corr_photoHint=Photograph the shelf or bin showing what is there. Up to 6 photos.~corr_moveToggle=Some were found at another location~corr_moveHint=The quantity found there is added to that location when approved.~corr_moveTo=Found at~corr_moveQty=Quantity found there~corr_blindNote=Blind count: the system quantity is not shown. Enter what you counted.~corr_send=Send for approval~corr_sent=Sent for approval.~corr_savedOffline=Saved on this phone. It is sent automatically when the connection returns.~corr_saveFailed=This phone could not save the request. Try again.~corr_currentFailed=The quantity at this location could not be read. Check the connection and try again.~corr_qtyRequired=Enter the quantity at this location now.~corr_reasonRequired=Say what is wrong (at least 3 characters).~corr_reasonTooLong=Keep the note under 1000 characters.~corr_qtyInvalid=The quantity must be a number, zero or more.~corr_moveQtyInvalid=Enter how many were found at the other location.~corr_moveSame=The other location must be different.~corr_movePick=Pick the location where they were found.~corr_noChange=The quantity is the same as the system. Nothing to correct.~corr_photoRequired=Take at least one photo.~corr_photoTooMany=Up to 6 photos.~corr_photoFailed=A photo could not be taken or uploaded. Try again.~corr_photoLost=A photo was removed from this phone before it was sent. Make the request again.~corr_failed=The request could not be sent. Try again.~corr_notSetUp=Stock corrections are not set up on the server yet.~corr_offline=No connection. It will be sent when you are back online.~corr_alreadyOpen=A correction is already waiting for this location.~corr_notYours=Only the person who recorded this entry can ask for a correction from it.~corr_notFound=This entry or location was not found.~corr_changed=The stock here changed since you opened it. Refresh and count again.~corr_stale=Stock changed since this request. Ask for a recount.~corr_ownRequest=You cannot decide your own request.~corr_adminOnly=Only an Admin can post a stock correction.~corr_noApprove=You need the stock adjustment approval permission.~corr_alreadyDecided=This request was already decided.~corr_rejectNote=Say why it is rejected.~corr_scope=This location is outside your sites.~corr_itemSection=Corrections~corr_reviewOpen=Review requests~corr_reviewTitle=Stock corrections to review~corr_reviewEmpty=No correction requests are waiting.~corr_search=Search item code, name or location~corr_noMatch=No waiting request matches your search.~corr_none=No corrections for this item.~corr_waitingPhone=Waiting on this phone to be sent.~corr_movedLine=%q found at %l~corr_by=Asked by %n~corr_decidedBy=Decided by %n~corr_yours=Your request: a different person decides it.~corr_approve=Approve and correct~corr_reject=Reject~corr_rejectTitle=Reject this correction?~corr_rejectWhy=Why is it rejected?~corr_cancel=Cancel~corr_approved=Approved. The stock was corrected.~corr_rejected=Rejected. The stock was not changed.~corr_s_submitted=Waiting~corr_s_approved=Approved~corr_s_rejected=Rejected~corr_s_cancelled=Withdrawn~corr_lastCounted=Counted %d~corr_lastMoved=Moved %d~corr_locationsN=%n locations~retry=Try again~pi_fitsVehicle=Fits vehicle~pi_neededAt=Needed at~pi_useUnread=Vehicle and site details could not be loaded.~home_storeTools=More store tools~pi_noAccess=Physical inventory cannot be opened: Stock Count access is off for your account. Ask an administrator to turn it on.'**
  String get inventoryCopyCatalog;

  /// Accessibility label on the Cloudflare Turnstile security check shown above the sign-in and register buttons when CAPTCHA is enabled for this build.
  ///
  /// In en, this message translates to:
  /// **'Security check'**
  String get captchaSemanticLabel;

  /// Status under the security check while the challenge loads.
  ///
  /// In en, this message translates to:
  /// **'Loading the security check...'**
  String get captchaLoading;

  /// Status under the security check while it is unsolved; the sign-in / register button stays disabled until it is done.
  ///
  /// In en, this message translates to:
  /// **'Complete the security check to continue.'**
  String get captchaPrompt;

  /// Status under the security check once it is solved.
  ///
  /// In en, this message translates to:
  /// **'Security check complete.'**
  String get captchaSolved;

  /// The solved check expired before it was used; offers Try again.
  ///
  /// In en, this message translates to:
  /// **'The security check expired. Try it again.'**
  String get captchaExpired;

  /// The check failed to load or reported an error; offers Try again.
  ///
  /// In en, this message translates to:
  /// **'The security check could not load. Check your connection and try again.'**
  String get captchaLoadFailed;

  /// Nothing loaded within the time limit; offers Try again.
  ///
  /// In en, this message translates to:
  /// **'The security check is taking too long. Check your connection and try again.'**
  String get captchaTimedOut;

  /// Supabase Auth refused the attempt because of the CAPTCHA (captcha_failed). Never counted as a wrong password.
  ///
  /// In en, this message translates to:
  /// **'The security check was not accepted. Complete it again and retry.'**
  String get captchaRefused;

  /// Caption under the Vehicle 360 tyre map naming the inspection its readings come from
  ///
  /// In en, this message translates to:
  /// **'From the inspection on {date}'**
  String vehicle360TyreMapFrom(String date);

  /// Shown under the Vehicle 360 tyre map when the latest inspection could not be read
  ///
  /// In en, this message translates to:
  /// **'Tyre readings could not be loaded'**
  String get vehicle360TyreMapLoadFailed;

  /// Error under the odometer or hour meter field when the inspector typed a date such as 20261122 instead of a reading
  ///
  /// In en, this message translates to:
  /// **'This is a date, not a reading. Leave it blank if the machine has no meter.'**
  String get inspectionMeterLooksLikeDate;

  /// No description provided for @approvalsBulkSelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get approvalsBulkSelect;

  /// No description provided for @approvalsBulkSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get approvalsBulkSelectAll;

  /// No description provided for @approvalsBulkApproveSelected.
  ///
  /// In en, this message translates to:
  /// **'Approve {count} selected'**
  String approvalsBulkApproveSelected(int count);

  /// No description provided for @approvalsBulkNoSignatureTitle.
  ///
  /// In en, this message translates to:
  /// **'Save your signature first'**
  String get approvalsBulkNoSignatureTitle;

  /// No description provided for @approvalsBulkNoSignatureMessage.
  ///
  /// In en, this message translates to:
  /// **'Approving several at once signs each one with your saved signature. Draw and save your signature in Profile, then try again.'**
  String get approvalsBulkNoSignatureMessage;

  /// No description provided for @approvalsBulkSignatureUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Your saved signature could not be checked. Check your connection and try again.'**
  String get approvalsBulkSignatureUnavailable;

  /// No description provided for @approvalsBulkConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Approve {count} inspections?'**
  String approvalsBulkConfirmTitle(int count);

  /// No description provided for @approvalsBulkConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Each one is signed with your saved signature. Inspections with missing tyre readings are skipped and stay pending.'**
  String get approvalsBulkConfirmMessage;

  /// No description provided for @approvalsBulkResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Bulk approval finished'**
  String get approvalsBulkResultTitle;

  /// No description provided for @approvalsBulkResultMessage.
  ///
  /// In en, this message translates to:
  /// **'Approved: {approved}\nSkipped, tyre readings incomplete: {skipped}\nAlready decided by someone else: {decided}\nFailed: {failed}'**
  String approvalsBulkResultMessage(
      int approved, int skipped, int decided, int failed);

  /// No description provided for @approvalsBulkProgress.
  ///
  /// In en, this message translates to:
  /// **'Approving {done} of {total}'**
  String approvalsBulkProgress(int done, int total);

  /// No description provided for @driverChargeSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'My charges'**
  String get driverChargeSectionTitle;

  /// No description provided for @driverChargeNone.
  ///
  /// In en, this message translates to:
  /// **'No charges recorded for this driver.'**
  String get driverChargeNone;

  /// No description provided for @driverChargeOutstanding.
  ///
  /// In en, this message translates to:
  /// **'Outstanding: {amount}'**
  String driverChargeOutstanding(String amount);

  /// No description provided for @driverChargeFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get driverChargeFilterAll;

  /// No description provided for @driverChargeLoadError.
  ///
  /// In en, this message translates to:
  /// **'Charges could not be loaded. Check your connection and try again.'**
  String get driverChargeLoadError;

  /// No description provided for @driverChargeLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get driverChargeLoadMore;

  /// No description provided for @driverChargeDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Charge {number}'**
  String driverChargeDetailTitle(String number);

  /// No description provided for @driverChargeAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get driverChargeAmount;

  /// No description provided for @driverChargeDeducted.
  ///
  /// In en, this message translates to:
  /// **'Deducted so far'**
  String get driverChargeDeducted;

  /// No description provided for @driverChargeStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get driverChargeStatusLabel;

  /// No description provided for @driverChargeCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get driverChargeCategoryLabel;

  /// No description provided for @driverChargeLinkedRecord.
  ///
  /// In en, this message translates to:
  /// **'Linked record'**
  String get driverChargeLinkedRecord;

  /// No description provided for @driverChargeVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get driverChargeVehicle;

  /// No description provided for @driverChargeIncident.
  ///
  /// In en, this message translates to:
  /// **'Incident date and time'**
  String get driverChargeIncident;

  /// No description provided for @driverChargeIssuedAt.
  ///
  /// In en, this message translates to:
  /// **'Issued at'**
  String get driverChargeIssuedAt;

  /// No description provided for @driverChargeNotifiedAt.
  ///
  /// In en, this message translates to:
  /// **'You were notified at'**
  String get driverChargeNotifiedAt;

  /// No description provided for @driverChargeBasis.
  ///
  /// In en, this message translates to:
  /// **'Written basis for the charge'**
  String get driverChargeBasis;

  /// No description provided for @driverChargeEvidence.
  ///
  /// In en, this message translates to:
  /// **'Evidence'**
  String get driverChargeEvidence;

  /// No description provided for @driverChargeNoEvidence.
  ///
  /// In en, this message translates to:
  /// **'No evidence listed. The charge relies on the linked record.'**
  String get driverChargeNoEvidence;

  /// No description provided for @driverChargeSignatures.
  ///
  /// In en, this message translates to:
  /// **'Signatures'**
  String get driverChargeSignatures;

  /// No description provided for @driverChargeSignedBy.
  ///
  /// In en, this message translates to:
  /// **'Signed by {name} at {time} (server time)'**
  String driverChargeSignedBy(String name, String time);

  /// No description provided for @driverChargeSignatureHidden.
  ///
  /// In en, this message translates to:
  /// **'The signature image is not shown for your access level.'**
  String get driverChargeSignatureHidden;

  /// No description provided for @driverChargeDecisions.
  ///
  /// In en, this message translates to:
  /// **'Reviews and decisions'**
  String get driverChargeDecisions;

  /// No description provided for @driverChargeNoDecisions.
  ///
  /// In en, this message translates to:
  /// **'No review recorded yet.'**
  String get driverChargeNoDecisions;

  /// No description provided for @driverChargeSchedule.
  ///
  /// In en, this message translates to:
  /// **'Deduction schedule'**
  String get driverChargeSchedule;

  /// No description provided for @driverChargeNoSchedule.
  ///
  /// In en, this message translates to:
  /// **'No deduction scheduled.'**
  String get driverChargeNoSchedule;

  /// No description provided for @driverChargeInstalmentLine.
  ///
  /// In en, this message translates to:
  /// **'{month}: {amount} ({status})'**
  String driverChargeInstalmentLine(String month, String amount, String status);

  /// No description provided for @driverChargeCapLine.
  ///
  /// In en, this message translates to:
  /// **'No monthly instalment may exceed {percent}% of the wage.'**
  String driverChargeCapLine(String percent);

  /// No description provided for @driverChargeAppealTitle.
  ///
  /// In en, this message translates to:
  /// **'Appeal'**
  String get driverChargeAppealTitle;

  /// No description provided for @driverChargeNoAppeal.
  ///
  /// In en, this message translates to:
  /// **'No appeal filed.'**
  String get driverChargeNoAppeal;

  /// No description provided for @driverChargeAppealFiled.
  ///
  /// In en, this message translates to:
  /// **'Appeal filed at {time}'**
  String driverChargeAppealFiled(String time);

  /// No description provided for @driverChargeAppealOutcome.
  ///
  /// In en, this message translates to:
  /// **'Outcome: {outcome}'**
  String driverChargeAppealOutcome(String outcome);

  /// No description provided for @driverChargeAppealPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a decision by someone who did not issue or review this charge.'**
  String get driverChargeAppealPending;

  /// No description provided for @driverChargeTimeline.
  ///
  /// In en, this message translates to:
  /// **'Full timeline'**
  String get driverChargeTimeline;

  /// No description provided for @driverChargeSharePdf.
  ///
  /// In en, this message translates to:
  /// **'Share notice PDF'**
  String get driverChargeSharePdf;

  /// No description provided for @driverChargePdfFailed.
  ///
  /// In en, this message translates to:
  /// **'The notice PDF could not be created. Try again.'**
  String get driverChargePdfFailed;

  /// No description provided for @driverChargeRespond.
  ///
  /// In en, this message translates to:
  /// **'Respond to this charge'**
  String get driverChargeRespond;

  /// No description provided for @driverChargeAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get driverChargeAccept;

  /// No description provided for @driverChargeDispute.
  ///
  /// In en, this message translates to:
  /// **'Dispute'**
  String get driverChargeDispute;

  /// No description provided for @driverChargeStatementTitle.
  ///
  /// In en, this message translates to:
  /// **'Statement you are signing'**
  String get driverChargeStatementTitle;

  /// No description provided for @driverChargeStatementLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language of the statement you sign'**
  String get driverChargeStatementLanguage;

  /// No description provided for @driverChargeStatementReadAloud.
  ///
  /// In en, this message translates to:
  /// **'If you cannot read this, ask your supervisor to read it to you before you sign.'**
  String get driverChargeStatementReadAloud;

  /// No description provided for @driverChargePhotosTitle.
  ///
  /// In en, this message translates to:
  /// **'Photos of this charge'**
  String get driverChargePhotosTitle;

  /// No description provided for @driverChargePhotosNone.
  ///
  /// In en, this message translates to:
  /// **'No photos attached to this charge.'**
  String get driverChargePhotosNone;

  /// No description provided for @driverChargePhotoUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Photo could not be loaded.'**
  String get driverChargePhotoUnavailable;

  /// No description provided for @driverChargePhotosSeen.
  ///
  /// In en, this message translates to:
  /// **'Look at the photos before you answer.'**
  String get driverChargePhotosSeen;

  /// No description provided for @driverChargeKsaRule.
  ///
  /// In en, this message translates to:
  /// **'Saudi Labour Law applies to this charge. Damage or loss: only when caused by your own fault or by not following the company\'s instructions, never by another person or force majeure, and at most 5 days of wage each month. Any other charge, including a traffic fine: only with your written consent. All deductions together: at most half the wage. You have 15 working days from the day you received this charge to object.'**
  String get driverChargeKsaRule;

  /// No description provided for @driverChargeOtherRule.
  ///
  /// In en, this message translates to:
  /// **'The company limit applies to this charge. This rule still needs legal confirmation for this country.'**
  String get driverChargeOtherRule;

  /// No description provided for @driverChargeBlockNoFault.
  ///
  /// In en, this message translates to:
  /// **'Saudi Labour Law (Article 91): the damage was caused by a third party or force majeure, so it can never be deducted from the driver.'**
  String get driverChargeBlockNoFault;

  /// No description provided for @driverChargeFaultForceMajeure.
  ///
  /// In en, this message translates to:
  /// **'Force majeure (cannot be deducted)'**
  String get driverChargeFaultForceMajeure;

  /// No description provided for @driverChargeFaultThirdParty.
  ///
  /// In en, this message translates to:
  /// **'Another person\'s fault (cannot be deducted)'**
  String get driverChargeFaultThirdParty;

  /// No description provided for @driverChargeFaultInstruction.
  ///
  /// In en, this message translates to:
  /// **'Did not follow the company\'s instructions'**
  String get driverChargeFaultInstruction;

  /// No description provided for @driverChargeFaultDriver.
  ///
  /// In en, this message translates to:
  /// **'Driver\'s own fault'**
  String get driverChargeFaultDriver;

  /// No description provided for @driverChargeFaultNone.
  ///
  /// In en, this message translates to:
  /// **'Not recorded'**
  String get driverChargeFaultNone;

  /// No description provided for @driverChargeFaultTitle.
  ///
  /// In en, this message translates to:
  /// **'Fault finding (Article 91)'**
  String get driverChargeFaultTitle;

  /// No description provided for @driverChargePdfFontFailed.
  ///
  /// In en, this message translates to:
  /// **'The Arabic and Urdu letters could not be loaded, so the paper was not made. Check the internet connection and try again.'**
  String get driverChargePdfFontFailed;

  /// No description provided for @driverChargePhotoOpen.
  ///
  /// In en, this message translates to:
  /// **'Open the photo larger'**
  String get driverChargePhotoOpen;

  /// No description provided for @driverChargePhotoRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get driverChargePhotoRetry;

  /// No description provided for @driverChargePhotosWait.
  ///
  /// In en, this message translates to:
  /// **'Wait until every photo has loaded before you sign.'**
  String get driverChargePhotosWait;

  /// No description provided for @driverChargePhotosBlocked.
  ///
  /// In en, this message translates to:
  /// **'A photo could not be loaded. You must see every photo before you sign. Tap Retry.'**
  String get driverChargePhotosBlocked;

  /// No description provided for @driverChargeOtherRuleDriver.
  ///
  /// In en, this message translates to:
  /// **'The company deduction limit applies to this charge.'**
  String get driverChargeOtherRuleDriver;

  /// No description provided for @driverChargeObjectionUntil.
  ///
  /// In en, this message translates to:
  /// **'You can object until {date}.'**
  String driverChargeObjectionUntil(String date);

  /// No description provided for @driverChargeLangEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get driverChargeLangEnglish;

  /// No description provided for @driverChargeLangArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get driverChargeLangArabic;

  /// No description provided for @driverChargeLangUrdu.
  ///
  /// In en, this message translates to:
  /// **'اردو'**
  String get driverChargeLangUrdu;

  /// No description provided for @driverChargeStatementConsent.
  ///
  /// In en, this message translates to:
  /// **'I am the driver named on this paper. I have seen this charge: the reason, the evidence and the photos. I agree that I must pay {amount} in total for this charge. I agree that the company may take this amount from my salary in monthly parts. The amount taken in any one month will never be more than the legal monthly limit, and I will be shown the amount for each month before it is taken. This agreement is only for this charge. I can still object within the time written on this paper.'**
  String driverChargeStatementConsent(String amount);

  /// No description provided for @driverChargeStatementDispute.
  ///
  /// In en, this message translates to:
  /// **'I am the driver named on this paper. I have received this charge and I have seen the reason, the evidence and the photos. I do not agree with this charge, for the reasons I wrote. My signature only shows that I received this paper. It does not mean that I agree. I can object within the time written on this paper.'**
  String get driverChargeStatementDispute;

  /// No description provided for @driverChargeStatementWitness.
  ///
  /// In en, this message translates to:
  /// **'I saw this charge paper given to the driver named on it. The driver did not want to sign it or answer. The date and time of this record are set by the system.'**
  String get driverChargeStatementWitness;

  /// No description provided for @driverChargeBlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Deduction cannot be scheduled yet'**
  String get driverChargeBlockTitle;

  /// No description provided for @driverChargeBlockConsent.
  ///
  /// In en, this message translates to:
  /// **'Saudi Labour Law (Article 92): this charge can be taken from the salary only with the driver’s written consent. The driver did not agree, so it cannot be deducted.'**
  String get driverChargeBlockConsent;

  /// No description provided for @driverChargeBlockObjection.
  ///
  /// In en, this message translates to:
  /// **'An objection is open. It must be decided first.'**
  String get driverChargeBlockObjection;

  /// No description provided for @driverChargeBlockWindow.
  ///
  /// In en, this message translates to:
  /// **'The driver can still object until {date}. Nothing can be scheduled before then.'**
  String driverChargeBlockWindow(String date);

  /// No description provided for @driverChargeBlockWindowKsa.
  ///
  /// In en, this message translates to:
  /// **'Saudi Labour Law (Article 91): the driver has 15 working days to object, until {date}. Nothing can be scheduled before then.'**
  String driverChargeBlockWindowKsa(String date);

  /// No description provided for @driverChargeStatementMissing.
  ///
  /// In en, this message translates to:
  /// **'The statement could not be loaded. Refresh before signing.'**
  String get driverChargeStatementMissing;

  /// No description provided for @driverChargeAcknowledge.
  ///
  /// In en, this message translates to:
  /// **'I have read this statement and I agree to sign it.'**
  String get driverChargeAcknowledge;

  /// No description provided for @driverChargeExplanation.
  ///
  /// In en, this message translates to:
  /// **'Why do you dispute this charge?'**
  String get driverChargeExplanation;

  /// No description provided for @driverChargeSignBelow.
  ///
  /// In en, this message translates to:
  /// **'Sign below'**
  String get driverChargeSignBelow;

  /// No description provided for @driverChargeSubmit.
  ///
  /// In en, this message translates to:
  /// **'Sign and submit'**
  String get driverChargeSubmit;

  /// No description provided for @driverChargeAppealAction.
  ///
  /// In en, this message translates to:
  /// **'Appeal this charge'**
  String get driverChargeAppealAction;

  /// No description provided for @driverChargeAppealReason.
  ///
  /// In en, this message translates to:
  /// **'Grounds for your appeal'**
  String get driverChargeAppealReason;

  /// No description provided for @driverChargeAppealSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit appeal'**
  String get driverChargeAppealSubmit;

  /// No description provided for @driverChargeAppealOnce.
  ///
  /// In en, this message translates to:
  /// **'You can appeal a charge only once. The appeal is decided by someone who did not issue or approve it.'**
  String get driverChargeAppealOnce;

  /// No description provided for @driverChargeIssueExplanation.
  ///
  /// In en, this message translates to:
  /// **'Write at least 10 characters explaining why you dispute the charge.'**
  String get driverChargeIssueExplanation;

  /// No description provided for @driverChargeIssueAck.
  ///
  /// In en, this message translates to:
  /// **'Confirm that you have read the statement.'**
  String get driverChargeIssueAck;

  /// No description provided for @driverChargeIssueSignature.
  ///
  /// In en, this message translates to:
  /// **'Sign before submitting.'**
  String get driverChargeIssueSignature;

  /// No description provided for @driverChargeIssueReason.
  ///
  /// In en, this message translates to:
  /// **'Write at least 10 characters for the appeal.'**
  String get driverChargeIssueReason;

  /// No description provided for @driverChargeOffline.
  ///
  /// In en, this message translates to:
  /// **'You are offline. A charge response is recorded only online, so nothing was saved. Connect and try again.'**
  String get driverChargeOffline;

  /// No description provided for @driverChargeSaved.
  ///
  /// In en, this message translates to:
  /// **'Your response was recorded with the server time.'**
  String get driverChargeSaved;

  /// No description provided for @driverChargeAppealSaved.
  ///
  /// In en, this message translates to:
  /// **'Your appeal was recorded.'**
  String get driverChargeAppealSaved;

  /// No description provided for @driverChargeStaffReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Notices, reviews, scheduling and deductions are recorded on the web. This screen shows them read only.'**
  String get driverChargeStaffReadOnly;

  /// No description provided for @driverChargeNoActions.
  ///
  /// In en, this message translates to:
  /// **'No action is waiting for you on this charge.'**
  String get driverChargeNoActions;

  /// No description provided for @driverChargeStatusIssued.
  ///
  /// In en, this message translates to:
  /// **'Issued, not yet sent to you'**
  String get driverChargeStatusIssued;

  /// No description provided for @driverChargeStatusNotified.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your response'**
  String get driverChargeStatusNotified;

  /// No description provided for @driverChargeStatusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted by driver'**
  String get driverChargeStatusAccepted;

  /// No description provided for @driverChargeStatusDisputed.
  ///
  /// In en, this message translates to:
  /// **'Disputed by driver'**
  String get driverChargeStatusDisputed;

  /// No description provided for @driverChargeStatusRefused.
  ///
  /// In en, this message translates to:
  /// **'Refusal recorded with a witness'**
  String get driverChargeStatusRefused;

  /// No description provided for @driverChargeStatusSupervisorApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved by supervisor'**
  String get driverChargeStatusSupervisorApproved;

  /// No description provided for @driverChargeStatusFinanceApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved by finance'**
  String get driverChargeStatusFinanceApproved;

  /// No description provided for @driverChargeStatusUnderAppeal.
  ///
  /// In en, this message translates to:
  /// **'Under appeal'**
  String get driverChargeStatusUnderAppeal;

  /// No description provided for @driverChargeStatusScheduled.
  ///
  /// In en, this message translates to:
  /// **'Deduction scheduled'**
  String get driverChargeStatusScheduled;

  /// No description provided for @driverChargeStatusDeducted.
  ///
  /// In en, this message translates to:
  /// **'Fully deducted'**
  String get driverChargeStatusDeducted;

  /// No description provided for @driverChargeStatusWaived.
  ///
  /// In en, this message translates to:
  /// **'Waived'**
  String get driverChargeStatusWaived;

  /// No description provided for @driverChargeStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled, wrongly issued'**
  String get driverChargeStatusCancelled;

  /// No description provided for @driverChargeCatTrafficFine.
  ///
  /// In en, this message translates to:
  /// **'Traffic fine'**
  String get driverChargeCatTrafficFine;

  /// No description provided for @driverChargeCatAccidentDamage.
  ///
  /// In en, this message translates to:
  /// **'Accident damage'**
  String get driverChargeCatAccidentDamage;

  /// No description provided for @driverChargeCatTyreDamage.
  ///
  /// In en, this message translates to:
  /// **'Tyre damage'**
  String get driverChargeCatTyreDamage;

  /// No description provided for @driverChargeCatMissingItem.
  ///
  /// In en, this message translates to:
  /// **'Missing item'**
  String get driverChargeCatMissingItem;

  /// No description provided for @driverChargeCatHandoverDamage.
  ///
  /// In en, this message translates to:
  /// **'Handover damage'**
  String get driverChargeCatHandoverDamage;

  /// No description provided for @driverChargeCatOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get driverChargeCatOther;

  /// No description provided for @driverChargeSrcAccident.
  ///
  /// In en, this message translates to:
  /// **'Accident case'**
  String get driverChargeSrcAccident;

  /// No description provided for @driverChargeSrcHandover.
  ///
  /// In en, this message translates to:
  /// **'Vehicle handover'**
  String get driverChargeSrcHandover;

  /// No description provided for @driverChargeSrcInspection.
  ///
  /// In en, this message translates to:
  /// **'Inspection'**
  String get driverChargeSrcInspection;

  /// No description provided for @driverChargeSrcChecklist.
  ///
  /// In en, this message translates to:
  /// **'Checklist'**
  String get driverChargeSrcChecklist;

  /// No description provided for @driverChargeSrcTyre.
  ///
  /// In en, this message translates to:
  /// **'Tyre record'**
  String get driverChargeSrcTyre;

  /// No description provided for @driverChargeSrcFine.
  ///
  /// In en, this message translates to:
  /// **'Traffic fine record'**
  String get driverChargeSrcFine;

  /// No description provided for @driverChargeSrcNone.
  ///
  /// In en, this message translates to:
  /// **'No linked record'**
  String get driverChargeSrcNone;

  /// No description provided for @driverChargeReplaced.
  ///
  /// In en, this message translates to:
  /// **'This charge was cancelled as wrongly issued and replaced by another charge.'**
  String get driverChargeReplaced;

  /// No description provided for @handoverAuthSignaturesTitle.
  ///
  /// In en, this message translates to:
  /// **'Driver signatures'**
  String get handoverAuthSignaturesTitle;

  /// No description provided for @handoverAuthHanding.
  ///
  /// In en, this message translates to:
  /// **'Handing over'**
  String get handoverAuthHanding;

  /// No description provided for @handoverAuthReceiving.
  ///
  /// In en, this message translates to:
  /// **'Receiving'**
  String get handoverAuthReceiving;

  /// No description provided for @handoverAuthNotSigned.
  ///
  /// In en, this message translates to:
  /// **'Not signed'**
  String get handoverAuthNotSigned;

  /// No description provided for @handoverAuthSignedLine.
  ///
  /// In en, this message translates to:
  /// **'{name}, signed {time} (server time)'**
  String handoverAuthSignedLine(String name, String time);

  /// No description provided for @handoverAuthSignHanding.
  ///
  /// In en, this message translates to:
  /// **'Sign as the handing driver'**
  String get handoverAuthSignHanding;

  /// No description provided for @handoverAuthSignReceiving.
  ///
  /// In en, this message translates to:
  /// **'Sign as the receiving driver'**
  String get handoverAuthSignReceiving;

  /// No description provided for @handoverAuthSignerName.
  ///
  /// In en, this message translates to:
  /// **'Name of the person signing'**
  String get handoverAuthSignerName;

  /// No description provided for @handoverAuthSignerHint.
  ///
  /// In en, this message translates to:
  /// **'Needed only when the driver was not picked from the driver register.'**
  String get handoverAuthSignerHint;

  /// No description provided for @handoverAuthHandingFirst.
  ///
  /// In en, this message translates to:
  /// **'The handing driver signs first, then the receiving driver.'**
  String get handoverAuthHandingFirst;

  /// No description provided for @handoverAuthFrozen.
  ///
  /// In en, this message translates to:
  /// **'Signed record. The content is locked and can no longer be changed.'**
  String get handoverAuthFrozen;

  /// No description provided for @handoverAuthLocation.
  ///
  /// In en, this message translates to:
  /// **'Handover location'**
  String get handoverAuthLocation;

  /// No description provided for @handoverAuthLocationCaptured.
  ///
  /// In en, this message translates to:
  /// **'Recorded by the device: {coords}'**
  String handoverAuthLocationCaptured(String coords);

  /// No description provided for @handoverAuthLocationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission was refused.'**
  String get handoverAuthLocationDenied;

  /// No description provided for @handoverAuthLocationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Location could not be read.'**
  String get handoverAuthLocationUnavailable;

  /// No description provided for @handoverAuthLocationNone.
  ///
  /// In en, this message translates to:
  /// **'No location recorded yet. It is recorded with each signature.'**
  String get handoverAuthLocationNone;

  /// No description provided for @handoverAuthOpenMap.
  ///
  /// In en, this message translates to:
  /// **'Open in map'**
  String get handoverAuthOpenMap;

  /// No description provided for @handoverAuthReadingLocation.
  ///
  /// In en, this message translates to:
  /// **'Reading the device location...'**
  String get handoverAuthReadingLocation;

  /// No description provided for @handoverAuthSignSubmit.
  ///
  /// In en, this message translates to:
  /// **'Record signature'**
  String get handoverAuthSignSubmit;

  /// No description provided for @handoverAuthOffline.
  ///
  /// In en, this message translates to:
  /// **'You are offline. A handover signature is recorded only online, so nothing was saved. Connect and try again.'**
  String get handoverAuthOffline;

  /// No description provided for @handoverAuthSigned.
  ///
  /// In en, this message translates to:
  /// **'Signature recorded with the server time.'**
  String get handoverAuthSigned;

  /// No description provided for @handoverAuthDocumentNo.
  ///
  /// In en, this message translates to:
  /// **'Document no. {number}'**
  String handoverAuthDocumentNo(String number);

  /// No description provided for @handoverAuthHourMeter.
  ///
  /// In en, this message translates to:
  /// **'Hour meter (hours)'**
  String get handoverAuthHourMeter;

  /// No description provided for @handoverAuthSite.
  ///
  /// In en, this message translates to:
  /// **'Site'**
  String get handoverAuthSite;

  /// No description provided for @handoverAuthDriverRegister.
  ///
  /// In en, this message translates to:
  /// **'Pick from the driver register'**
  String get handoverAuthDriverRegister;

  /// No description provided for @handoverAuthDriverNotListed.
  ///
  /// In en, this message translates to:
  /// **'Not in the register'**
  String get handoverAuthDriverNotListed;

  /// No description provided for @handoverAuthSigningStepInfo.
  ///
  /// In en, this message translates to:
  /// **'Both drivers sign on the handover page after you save it, while online. Each signature is stamped with the server time and the device location, and the record is locked after the first signature.'**
  String get handoverAuthSigningStepInfo;

  /// No description provided for @handoverAuthOpenToSign.
  ///
  /// In en, this message translates to:
  /// **'The handover is saved as a draft. Open it now to collect both signatures.'**
  String get handoverAuthOpenToSign;

  /// No description provided for @handoverAuthLegacySignature.
  ///
  /// In en, this message translates to:
  /// **'Driver signature recorded before two-party signing'**
  String get handoverAuthLegacySignature;

  /// No description provided for @handoverAuthNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Two-party signing is not available on the server yet. Ask an administrator.'**
  String get handoverAuthNotAvailable;

  /// Store history and stock item detail screens: packed key=value catalog separated by ~, read through StoreHistoryCopy. Keep keys; translate values only.
  ///
  /// In en, this message translates to:
  /// **'historyTitle=Store history~itemTitle=Stock item~onHand=On hand~reserved=Reserved~available=Available~minLevel=Minimum~criticalLevel=Critical~levelsNote=Reorder levels are set on the web by an admin.~recent=Recent movements~fullHistory=Full history~loadMore=Load more~noMovements=No movements yet~noMovementsBody=Receipts, issues, transfers and counts for this item appear here once they are posted.~noMatch=No movements match these filters~noMatchBody=Widen the dates or clear a filter.~balanceAfter=Balance~by=By~ref=Ref~unknownUser=Not recorded~cat_receipt=Receipt~cat_issue=Issue~cat_returned=Return~cat_transfer=Transfer~cat_adjustment=Adjustment~cat_count=Count~cat_opening=Opening balance~cat_erpLedger=ERP ledger~cat_other=Other~filter_all=All types~dateRange=Dates~anyDate=Any date~allLocations=All locations~location=Location~searchItem=Search item~clearFilters=Clear filters~type=Type~stockIn=Stock in~stockOut=Stock out~net=Net change~openingsNote=Opening balances are not counted as stock in.~byMonth=By month~summaryFailed=Totals could not be loaded.~summaryCapped=Too many movements to total. Narrow the dates.~receive=Receive stock~type_receipt=Receipt (new stock)~type_returned=Return to store~quantity=Quantity~reference=Reference (GRN, job card)~reason=Note~post=Post~cancel=Cancel~postedTitle=Stock posted~postedBody=New balance~done=Done~receiveNote=Posted straight to the stock ledger. The server checks that you are allowed to post this type.~qtyRequired=Enter a quantity~qtyPositive=Quantity must be more than zero~qtyWhole=Use a whole number~qtyTooLarge=That quantity is too large~refTooLong=The reference is too long~postOffline=No connection. Nothing was posted; try again when you are online.~postFailed=The movement could not be posted.~loadFailed=Stock history could not be loaded.~openItem=Open item details'**
  String get storeHistoryCopyCatalog;

  /// No description provided for @handoverAuthOnBehalf.
  ///
  /// In en, this message translates to:
  /// **'I am signing on behalf of {name}'**
  String handoverAuthOnBehalf(String name);

  /// No description provided for @handoverAuthOnBehalfRequired.
  ///
  /// In en, this message translates to:
  /// **'Confirm that you are signing on behalf of this person.'**
  String get handoverAuthOnBehalfRequired;

  /// No description provided for @handoverAuthBlocked.
  ///
  /// In en, this message translates to:
  /// **'Your account is linked to the other driver on this handover, so you cannot sign for this party. Leave this signature for the driver or a supervisor.'**
  String get handoverAuthBlocked;

  /// No description provided for @handoverAuthSignedOnBehalf.
  ///
  /// In en, this message translates to:
  /// **'Signed on their behalf by a supervisor'**
  String get handoverAuthSignedOnBehalf;

  /// No description provided for @handoverAuthSentBack.
  ///
  /// In en, this message translates to:
  /// **'Sent back for correction. The signatures were cleared. Correct the handover and sign again.'**
  String get handoverAuthSentBack;

  /// No description provided for @handoverAuthBadSignature.
  ///
  /// In en, this message translates to:
  /// **'The signature could not be read. Clear it and sign again.'**
  String get handoverAuthBadSignature;

  /// No description provided for @driverChargeWitnessConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm the refusal you witnessed'**
  String get driverChargeWitnessConfirm;

  /// No description provided for @driverChargeWitnessIntro.
  ///
  /// In en, this message translates to:
  /// **'You were named as the witness to the driver refusing to sign this notice. Confirm only what you saw yourself.'**
  String get driverChargeWitnessIntro;

  /// No description provided for @driverChargeWitnessPending.
  ///
  /// In en, this message translates to:
  /// **'Refusal recorded. Waiting for the named witness to confirm it from their own account.'**
  String get driverChargeWitnessPending;

  /// No description provided for @driverChargeWitnessSaved.
  ///
  /// In en, this message translates to:
  /// **'Your witness confirmation was recorded with the server time.'**
  String get driverChargeWitnessSaved;

  /// No description provided for @handoverAuthReceivingOtherAccount.
  ///
  /// In en, this message translates to:
  /// **'You gave the handing signature on this device account. The receiving signature must come from another person: the receiving driver\'s own account or a different supervisor.'**
  String get handoverAuthReceivingOtherAccount;

  /// No description provided for @handoverAuthSiteRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the site. This vehicle has no site in the fleet register.'**
  String get handoverAuthSiteRequired;

  /// No description provided for @handoverAuthSiteFromRegister.
  ///
  /// In en, this message translates to:
  /// **'Taken from the fleet register for this vehicle.'**
  String get handoverAuthSiteFromRegister;

  /// No description provided for @signatureSignAgain.
  ///
  /// In en, this message translates to:
  /// **'The signature is too short to be read. Please sign again with your full signature.'**
  String get signatureSignAgain;

  /// No description provided for @driverChargeLinkUnverified.
  ///
  /// In en, this message translates to:
  /// **'Link to source not confirmed by record'**
  String get driverChargeLinkUnverified;

  /// No description provided for @driverChargeAppealClosedDeducted.
  ///
  /// In en, this message translates to:
  /// **'Deductions have started, so this charge can no longer be appealed here. A manager or finance can waive the remainder.'**
  String get driverChargeAppealClosedDeducted;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Sync queue'**
  String get profileSyncQueueTitle;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get syncQueueStatPending;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get syncQueueStatAttention;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get syncQueueStatSent;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Still on this device'**
  String get syncQueueStatSentCaption;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Last sync attempt: {time}'**
  String syncQueueLastAttempt(String time);

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'No sync attempt recorded on this device yet'**
  String get syncQueueNoAttempt;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'A sync is running now'**
  String get syncQueueRunning;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncQueueSyncNow;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Your work is safe on this phone and will be sent when you are back online.'**
  String get syncQueueOfflineReason;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Nothing is waiting to be sent.'**
  String get syncQueueNothingToSend;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Sync requested. This list updates as items are sent.'**
  String get syncQueueRequested;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Could not start a sync. Try again.'**
  String get syncQueueRequestFailed;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Everything is synced'**
  String get syncQueueEmptyTitle;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Nothing from this device is waiting to be sent.'**
  String get syncQueueEmptyMessage;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Could not read the sync queue'**
  String get syncQueueLoadFailedTitle;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Your queued work is still on this phone. Try again.'**
  String get syncQueueLoadFailedMessage;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Queued items'**
  String get syncQueueSectionItems;

  /// Sync queue item name for a submitted inspection; asset is the asset number.
  ///
  /// In en, this message translates to:
  /// **'Inspection {asset}'**
  String syncTypeInspection(String asset);

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Queued {time}'**
  String syncQueueItemQueued(String time);

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Not tried yet} =1{1 attempt} other{{count} attempts}}'**
  String syncQueueAttempts(int count);

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Next try {time}'**
  String syncQueueNextAttempt(String time);

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Waiting to send'**
  String get syncQueueStateWaiting;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Sending now'**
  String get syncQueueStateSending;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Will try again'**
  String get syncQueueStateRetrying;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'On hold'**
  String get syncQueueStateOnHold;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get syncQueueStateNeedsAttention;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get syncQueueStateSent;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get syncQueueRetry;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Put back in the queue.'**
  String get syncQueueRetried;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'This item is no longer waiting for a retry.'**
  String get syncQueueRetryNotNeeded;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Could not retry this item. Try again.'**
  String get syncQueueRetryFailed;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'This item could not be sent.'**
  String get syncQueueErrorFallback;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Tyre change'**
  String get syncTypeTyreChange;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Work order'**
  String get syncTypeWorkOrder;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Root cause analysis'**
  String get syncTypeRca;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Reported issue'**
  String get syncTypeReportIssue;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Stock count'**
  String get syncTypeStockAdjust;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Work order status'**
  String get syncTypeWorkOrderStatus;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Corrective action status'**
  String get syncTypeCorrectiveActionStatus;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Checklist'**
  String get syncTypeChecklistSubmission;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Checklist assignment'**
  String get syncTypeChecklistAssignmentStatus;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Odometer reading'**
  String get syncTypeOdometerLog;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Engine hours reading'**
  String get syncTypeEngineHoursLog;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Accident report'**
  String get syncTypeReportAccident;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Vehicle wash'**
  String get syncTypeWashRecord;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Workshop activity'**
  String get syncTypeWorkshopEvent;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Inventory count line'**
  String get syncTypeInventoryCountLine;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Unrecognised entry'**
  String get syncTypeUnknown;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Drafts'**
  String get profileDraftsTitle;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'No drafts'**
  String get profileDraftsEmptyTitle;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Unfinished checklists and inspections you start on this phone appear here.'**
  String get profileDraftsEmptyMessage;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Could not read your drafts'**
  String get profileDraftsLoadFailedTitle;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Your drafts are still on this phone. Try again.'**
  String get profileDraftsLoadFailedMessage;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Checklist'**
  String get profileDraftKindChecklist;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Inspection'**
  String get profileDraftKindInspection;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Last edited {time}'**
  String profileDraftEdited(String time);

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'No asset picked yet'**
  String get profileDraftNoAsset;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get profileDraftResume;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get profileDraftDiscard;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Discard this draft?'**
  String get profileDraftDiscardTitle;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Everything recorded in this draft, including its photos and signatures, is removed from this phone. This cannot be undone.'**
  String get profileDraftDiscardMessage;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Draft discarded.'**
  String get profileDraftDiscarded;

  /// Profile sync queue / drafts screens.
  ///
  /// In en, this message translates to:
  /// **'Could not discard the draft. Try again.'**
  String get profileDraftDiscardFailed;

  /// After Retry on a submitted inspection flushed the inspection queue.
  ///
  /// In en, this message translates to:
  /// **'Tried to send your inspections again. The status below is up to date.'**
  String get syncQueueInspectionRetried;

  /// Title of the screen listing the open accident case steps owned by the signed-in person or their role.
  ///
  /// In en, this message translates to:
  /// **'My accident tasks'**
  String get accidentTasksTitle;

  /// Section: steps assigned to the person by name.
  ///
  /// In en, this message translates to:
  /// **'Assigned to me'**
  String get accidentTasksAssignedToMe;

  /// Section: steps owned by the person's role in their country and site.
  ///
  /// In en, this message translates to:
  /// **'For my team'**
  String get accidentTasksForMyTeam;

  /// Empty state.
  ///
  /// In en, this message translates to:
  /// **'Nothing waiting for you on accident cases.'**
  String get accidentTasksEmpty;

  /// Shown when the server does not have the task list yet.
  ///
  /// In en, this message translates to:
  /// **'Accident task tracking is not switched on yet.'**
  String get accidentTasksNotOn;

  /// Loading state.
  ///
  /// In en, this message translates to:
  /// **'Loading your tasks...'**
  String get accidentTasksLoading;

  /// SLA badge: the target time has passed.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get accidentTasksOverdue;

  /// SLA badge: past the warning point.
  ///
  /// In en, this message translates to:
  /// **'Due soon'**
  String get accidentTasksDueSoon;

  /// SLA badge: running and on time.
  ///
  /// In en, this message translates to:
  /// **'On time'**
  String get accidentTasksOnTime;

  /// SLA badge: the owner has not set a target time for this step.
  ///
  /// In en, this message translates to:
  /// **'No target'**
  String get accidentTasksNoTarget;

  /// Row title with the case reference.
  ///
  /// In en, this message translates to:
  /// **'Case {ref}'**
  String accidentTasksCase(String ref);

  /// How long the step has been open, e.g. '3.5 days in this step'.
  ///
  /// In en, this message translates to:
  /// **'{days} in this step'**
  String accidentTasksInStep(String days);

  /// A number of days, e.g. '3.5 days'.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String accidentTasksDays(num count);

  /// Less than a day.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get accidentTasksToday;

  /// Due date and time of the step.
  ///
  /// In en, this message translates to:
  /// **'Due {time}'**
  String accidentTasksDue(String time);

  /// Counts on the Home row and screen header.
  ///
  /// In en, this message translates to:
  /// **'{open} open, {overdue} overdue'**
  String accidentTasksSummary(String open, String overdue);

  /// Register filter: cases I reported or that have a step assigned to me.
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get accidentRegisterMine;

  /// Role names shown on accident task rows, token=label pairs separated by ~. Unknown roles show as stored.
  ///
  /// In en, this message translates to:
  /// **'admin=Admin~manager=Manager~director=Director~inspector=Inspector~tyre_man=Tyre Technician~reporter=Reporter~driver=Driver~mechanic=Mechanic~electrician=Electrician~maintenance_supervisor=Maintenance Supervisor~workshop_supervisor=Workshop Supervisor~tyre_data_collector=Tyre Data Collector~pmv_manager=PMV Manager~workshop_area_manager=Workshop Area Manager~workshop_maintenance_area_manager=Workshop Maintenance Area Manager~fleet_supervisor=Fleet Supervisor~fleet_incharge=Fleet Incharge~store_keeper=Store Keeper'**
  String get accidentTasksRoleNames;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get devicesTitle;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Gauges, scanners, printers'**
  String get devicesProfileRowValue;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Gauges, handheld scanners and label printers added on this phone. Only you see this list.'**
  String get devicesIntro;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'No devices yet'**
  String get devicesEmptyTitle;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Add a tread or pressure gauge, a handheld scanner or a label printer.'**
  String get devicesEmptyMessage;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'The saved devices could not be read on this phone.'**
  String get devicesLoadFailed;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Add device'**
  String get devicesAdd;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Tread depth gauge'**
  String get devicesKindTread;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Tyre pressure gauge'**
  String get devicesKindPressure;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Tread and pressure gauge'**
  String get devicesKindCombined;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Barcode or RFID handheld'**
  String get devicesKindScanner;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'UHF RFID reader'**
  String get devicesKindRfid;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Label printer'**
  String get devicesKindPrinter;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Bluetooth'**
  String get devicesTransportBle;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Keyboard mode'**
  String get devicesTransportHid;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Network'**
  String get devicesTransportNetwork;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Simulator (testing only)'**
  String get devicesTransportSimulator;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Bluetooth is off. Turn it on to add or use a Bluetooth device.'**
  String get devicesBluetoothOff;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Tyre Pulse is not allowed to use Bluetooth. Allow it, or turn it on in the phone settings.'**
  String get devicesPermissionDenied;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'This phone has no Bluetooth LE. Keyboard-mode and network devices still work.'**
  String get devicesBluetoothUnsupported;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Allow Bluetooth'**
  String get devicesAllowBluetooth;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Looking for nearby devices…'**
  String get devicesScanning;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'No devices found. Wake the device and keep it close to the phone.'**
  String get devicesScanNone;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Scan again'**
  String get devicesScanAgain;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Unnamed device'**
  String get devicesUnnamed;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'What is this device?'**
  String get devicesChooseKind;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'How does it connect?'**
  String get devicesChooseConnection;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Device name'**
  String get devicesNameLabel;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Printer IP address'**
  String get devicesHostLabel;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get devicesPortLabel;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Printer language'**
  String get devicesLanguageLabel;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Label size'**
  String get devicesLabelSizeLabel;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Save device'**
  String get devicesSave;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Fill in this field.'**
  String get devicesFieldRequired;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'First pair the device with the phone as a keyboard in the phone\'s Bluetooth settings, then save it here.'**
  String get devicesHidHint;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get devicesTest;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Read once'**
  String get devicesTestRead;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Print test label'**
  String get devicesTestPrint;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Tyre Pulse test label'**
  String get devicesTestLabelName;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Read {value}'**
  String devicesTestReading(String value);

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Test label sent to the printer.'**
  String get devicesTestPrinted;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Forget'**
  String get devicesForget;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Forget {name}? You can add it again later.'**
  String devicesForgetConfirm(String name);

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Battery {level}%'**
  String devicesBattery(int level);

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'The device did not connect. Check it is switched on and close by.'**
  String get devicesErrorNotConnected;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'The device did not answer in time.'**
  String get devicesErrorTimeout;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'No reading arrived. Take the measurement on the gauge and try again.'**
  String get devicesErrorNoReading;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'The device sent data this app cannot read. Its settings need the maker\'s specification.'**
  String get devicesErrorUnreadable;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'This device is missing its connection settings.'**
  String get devicesErrorNotConfigured;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'The label could not be printed. Check the printer has paper and is on.'**
  String get devicesErrorPrintFailed;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'This device cannot do that.'**
  String get devicesErrorUnsupported;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'This reader needs its maker\'s software, which is not installed yet. Use it in keyboard mode for now.'**
  String get devicesErrorVendorSdk;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Read pressure from gauge'**
  String get gaugeReadPressure;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Read tread from gauge'**
  String get gaugeReadTread;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'No gauge is set up for this reading. Add one under Profile > Devices.'**
  String get gaugeNoGauge;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Choose a gauge'**
  String get gaugePickTitle;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Reading from {device}…'**
  String gaugeReadingFrom(String device);

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Use this reading?'**
  String get gaugeConfirmTitle;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'{device} measured {value} on {position}.'**
  String gaugeConfirmBody(String device, String value, String position);

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'This replaces the value already entered ({old}).'**
  String gaugeConfirmReplace(String old);

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Use reading'**
  String get gaugeUseReading;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Send the reading'**
  String get gaugeHidTitle;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Press the send button on {device}. The value appears below.'**
  String gaugeHidMessage(String device);

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Value from the gauge'**
  String get gaugeHidField;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'{value} psi'**
  String gaugeValuePsi(String value);

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'{value} mm'**
  String gaugeValueMm(String value);

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Handheld scanner ready: press the trigger to look up a tyre or asset.'**
  String get hidScannerReady;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Print label'**
  String get labelPrint;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Print label on'**
  String get labelChoosePrinter;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'System printer or PDF'**
  String get labelPrintPdf;

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Label sent to {printer}.'**
  String labelPrinted(String printer);

  /// Field hardware (lib/core/devices, features/devices).
  ///
  /// In en, this message translates to:
  /// **'Arabic or Urdu text on this label prints correctly only through the system printer or PDF.'**
  String get labelUnicodeNote;

  /// Profile sync queue: a photo that could not upload.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{A photo could not upload} other{{count} photos could not upload}}'**
  String syncQueuePhotoFailed(int count);

  /// Profile sync queue: a photo that could not upload.
  ///
  /// In en, this message translates to:
  /// **'Retry photo'**
  String get syncQueuePhotoRetry;

  /// Profile sync queue: a photo that could not upload.
  ///
  /// In en, this message translates to:
  /// **'The photo will be tried again on the next sync.'**
  String get syncQueuePhotoRetried;

  /// Profile sync queue: a photo that could not upload.
  ///
  /// In en, this message translates to:
  /// **'Send without this photo'**
  String get syncQueuePhotoRemove;

  /// Profile sync queue: a photo that could not upload.
  ///
  /// In en, this message translates to:
  /// **'Send without this photo?'**
  String get syncQueuePhotoRemoveTitle;

  /// Profile sync queue: a photo that could not upload.
  ///
  /// In en, this message translates to:
  /// **'This photo is evidence for the record. If you remove it, the record is sent without it and the photo cannot be recovered from the queue. Retake it from the record if you can.'**
  String get syncQueuePhotoRemoveMessage;

  /// Profile sync queue: a photo that could not upload.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get syncQueuePhotoRemoveConfirm;

  /// Profile sync queue: a photo that could not upload.
  ///
  /// In en, this message translates to:
  /// **'Photo removed. The record will be sent without it.'**
  String get syncQueuePhotoRemoved;

  /// Profile sync queue: a photo that could not upload.
  ///
  /// In en, this message translates to:
  /// **'That did not work. Try again.'**
  String get syncQueuePhotoActionFailed;

  /// Fleet list chip: only assets whose operational status is breakdown (opened from Home's Off road tile)
  ///
  /// In en, this message translates to:
  /// **'Off road'**
  String get fleetListOffRoadFilter;

  /// Inspect asset picker: why the All count is lower than the fleet register
  ///
  /// In en, this message translates to:
  /// **'{assets} asset numbers from {rows} register rows. A number used in more than one country is listed once: choose a country to inspect the right machine.'**
  String inspectionPickerCollapsedNote(int assets, int rows);

  /// Workshop Status vehicle intake (waiting for me, add vehicle), key=value pairs separated by ~. %n% and %name% are replaced at runtime. Source: lib/l10n/fragments/workshop_intake.*.json.
  ///
  /// In en, this message translates to:
  /// **'title=Vehicle intake~subtitle=Add vehicles and confirm the ones sent to you~open=Vehicle intake~waitingBanner=%n% vehicles waiting for you to confirm~waitingBannerOne=1 vehicle waiting for you to confirm~tabWaiting=Waiting for me~tabAdd=Add vehicle~noAccess=You need the Add workshop vehicles or Confirm workshop vehicles permission. Ask your administrator.~loading=Loading vehicles~loadFailed=The vehicles could not be loaded.~emptyTitle=Nothing is waiting for you~emptyMessage=New vehicles routed to you appear here. Pull down to check again.~enteredBy=Entered by %name%~system=System~jobCard=Job card~ownEntry=You entered this one. Another supervisor confirms it.~confirm=Confirm~return=Return~confirmed=Vehicle confirmed.~confirmFailed=The vehicle could not be confirmed.~notRouted=This vehicle is not routed to you.~alreadyConfirmed=Someone already confirmed this vehicle.~refused=You cannot confirm a vehicle you entered.~returnTitle=Return to the person who entered it~reason=Reason~reasonHint=What needs fixing?~reasonShort=Write at least 5 characters.~returned=Vehicle returned.~returnFailed=The vehicle could not be returned.~cancel=Cancel~assetCode=Asset code~assetRequired=Enter the asset code.~site=Workshop site~siteHint=From the fleet register. Change only if the vehicle is at another site.~complaint=Complaint~jobCardNo=Job card no (optional)~workType=Work type~priority=Priority~notSet=Not set~send=Send to supervisor~sent=Sent. The supervisor on shift gets a notice.~updatedRow=Updated.~sameRow=Nothing changed.~listedRow=This vehicle is already in the workshop list.~invalidRow=Check the asset code.~releasedRow=This vehicle was already released.~sendFailed=The vehicle could not be sent. Check the signal and try again.~pickCountry=Choose one country first. Vehicles are entered per country.~wt_Repair=Repair~wt_Emergency=Breakdown~wt_Preventive Maintenance=Preventive maintenance~wt_Service=Service~wt_Tyre Change=Tyre change~wt_Inspection=Inspection~wt_Other=Other~pr_Low=Low~pr_Medium=Medium~pr_High=High~pr_Critical=Critical~src_sheet=Shared sheet~src_phone=Phone~src_manual=Typed~src_erp=ERP job card~src_excel_upload=Daily Excel~plate=Plate~vehicleType=Type~make=Make~plateMissing=Plate missing in fleet register~typeMissing=Type missing in fleet register~notInRegister=Not in the fleet register~lookupFailed=The vehicle could not be looked up. Check the network.~lookingUp=Looking up the vehicle...~siteChanged=Changed from register site %site%~openItem=Fill from open item~noItem=None, type it~noOpenItems=No open repair request, defect or work order. Type the complaint.~from_repair_request=Repair request %ref%~from_corrective_action=Defect: %ref%~from_work_order=Work order %ref%'**
  String get workshopIntakeCopyCatalog;

  /// No description provided for @washStepVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get washStepVehicle;

  /// No description provided for @washStepType.
  ///
  /// In en, this message translates to:
  /// **'Wash type'**
  String get washStepType;

  /// No description provided for @washStepPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get washStepPhotos;

  /// No description provided for @washStepReview.
  ///
  /// In en, this message translates to:
  /// **'Review and save'**
  String get washStepReview;

  /// No description provided for @washStepOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get washStepOptional;

  /// No description provided for @washStepProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} steps done'**
  String washStepProgress(int done, int total);

  /// No description provided for @washLoggedBy.
  ///
  /// In en, this message translates to:
  /// **'Logged by {name} · today {time}'**
  String washLoggedBy(String name, String time);

  /// No description provided for @washLoggedByNote.
  ///
  /// In en, this message translates to:
  /// **'Recorded automatically from your sign-in. It cannot be changed.'**
  String get washLoggedByNote;

  /// No description provided for @washLoggedBySelf.
  ///
  /// In en, this message translates to:
  /// **'you'**
  String get washLoggedBySelf;

  /// No description provided for @washMissingVehicle.
  ///
  /// In en, this message translates to:
  /// **'Pick a vehicle'**
  String get washMissingVehicle;

  /// No description provided for @washMissingType.
  ///
  /// In en, this message translates to:
  /// **'Choose a wash type'**
  String get washMissingType;

  /// No description provided for @washMissingEvidence.
  ///
  /// In en, this message translates to:
  /// **'Finish the chemical details'**
  String get washMissingEvidence;

  /// No description provided for @washLastWash.
  ///
  /// In en, this message translates to:
  /// **'Last wash {date}'**
  String washLastWash(String date);

  /// No description provided for @washDaysSince.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Washed today} =1{1 day ago} other{{count} days ago}}'**
  String washDaysSince(int count);

  /// No description provided for @washNoHistoryForAsset.
  ///
  /// In en, this message translates to:
  /// **'No wash recorded yet'**
  String get washNoHistoryForAsset;

  /// No description provided for @washDueBadge.
  ///
  /// In en, this message translates to:
  /// **'Due for wash'**
  String get washDueBadge;

  /// No description provided for @washOverdueBadge.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day overdue} other{{days} days overdue}}'**
  String washOverdueBadge(int days);

  /// No description provided for @washUpToDateBadge.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get washUpToDateBadge;

  /// No description provided for @washHistoryChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking wash history...'**
  String get washHistoryChecking;

  /// No description provided for @washHistoryUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Wash history could not be checked'**
  String get washHistoryUnavailable;

  /// No description provided for @washTypeExteriorDesc.
  ///
  /// In en, this message translates to:
  /// **'Body wash'**
  String get washTypeExteriorDesc;

  /// No description provided for @washTypeInteriorDesc.
  ///
  /// In en, this message translates to:
  /// **'Cab cleaning'**
  String get washTypeInteriorDesc;

  /// No description provided for @washTypeFullDesc.
  ///
  /// In en, this message translates to:
  /// **'Inside and out'**
  String get washTypeFullDesc;

  /// No description provided for @washTypeEngineBayDesc.
  ///
  /// In en, this message translates to:
  /// **'Engine compartment degrease'**
  String get washTypeEngineBayDesc;

  /// No description provided for @washTypeUndercarriageDesc.
  ///
  /// In en, this message translates to:
  /// **'Chassis and wheels'**
  String get washTypeUndercarriageDesc;

  /// No description provided for @washTypeSteamDesc.
  ///
  /// In en, this message translates to:
  /// **'Steam clean'**
  String get washTypeSteamDesc;

  /// No description provided for @washTypeWaterlessDesc.
  ///
  /// In en, this message translates to:
  /// **'Spray and wipe, no water'**
  String get washTypeWaterlessDesc;

  /// No description provided for @washProductsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No products} =1{1 product} other{{count} products}}'**
  String washProductsCount(int count);

  /// No description provided for @washPhotosBefore.
  ///
  /// In en, this message translates to:
  /// **'Before washing'**
  String get washPhotosBefore;

  /// No description provided for @washPhotosAfter.
  ///
  /// In en, this message translates to:
  /// **'After washing'**
  String get washPhotosAfter;

  /// No description provided for @washPhotosCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max} photos'**
  String washPhotosCount(int count, int max);

  /// No description provided for @washPhotosOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional. Before and after photos prove the wash was done.'**
  String get washPhotosOptional;

  /// No description provided for @washReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Check before saving'**
  String get washReviewTitle;

  /// No description provided for @washSavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Wash saved'**
  String get washSavedTitle;

  /// No description provided for @washSavedOfflineMessage.
  ///
  /// In en, this message translates to:
  /// **'You are offline. The wash is saved on this phone and uploads automatically when there is a signal.'**
  String get washSavedOfflineMessage;

  /// No description provided for @washSavedOnlineMessage.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone and uploading now. Check Sync if it does not appear.'**
  String get washSavedOnlineMessage;

  /// No description provided for @washLogAnother.
  ///
  /// In en, this message translates to:
  /// **'Log another wash'**
  String get washLogAnother;

  /// No description provided for @washHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Wash history'**
  String get washHistoryTitle;

  /// No description provided for @washStatLastSevenDays.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get washStatLastSevenDays;

  /// No description provided for @washStatThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get washStatThisMonth;

  /// No description provided for @washStatTopAsset.
  ///
  /// In en, this message translates to:
  /// **'Most washed this month'**
  String get washStatTopAsset;

  /// No description provided for @washStatNone.
  ///
  /// In en, this message translates to:
  /// **'None yet'**
  String get washStatNone;

  /// No description provided for @washCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No washes} =1{1 wash} other{{count} washes}}'**
  String washCount(int count);

  /// No description provided for @washFilterAllDates.
  ///
  /// In en, this message translates to:
  /// **'All dates'**
  String get washFilterAllDates;

  /// No description provided for @washFilterSevenDays.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get washFilterSevenDays;

  /// No description provided for @washFilterThirtyDays.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get washFilterThirtyDays;

  /// No description provided for @washFilterPickDates.
  ///
  /// In en, this message translates to:
  /// **'Pick dates'**
  String get washFilterPickDates;

  /// No description provided for @washFilterAllTypes.
  ///
  /// In en, this message translates to:
  /// **'All types'**
  String get washFilterAllTypes;

  /// No description provided for @washFilterClear.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get washFilterClear;

  /// No description provided for @washHistoryNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No washes match these filters'**
  String get washHistoryNoMatch;

  /// No description provided for @washPhotoCountShort.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 photo} other{{count} photos}}'**
  String washPhotoCountShort(int count);

  /// No description provided for @washChangeVehicle.
  ///
  /// In en, this message translates to:
  /// **'Change vehicle'**
  String get washChangeVehicle;

  /// No description provided for @washTypeHint.
  ///
  /// In en, this message translates to:
  /// **'A wash always covers the whole vehicle. Choose Full when the cabin was cleaned inside too.'**
  String get washTypeHint;

  /// No description provided for @washTypeExteriorHint.
  ///
  /// In en, this message translates to:
  /// **'Outside of the whole vehicle'**
  String get washTypeExteriorHint;

  /// No description provided for @washTypeFullHint.
  ///
  /// In en, this message translates to:
  /// **'Outside of the whole vehicle and the cabin inside'**
  String get washTypeFullHint;

  /// No description provided for @washCostLabel.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get washCostLabel;

  /// No description provided for @washCostNoCharge.
  ///
  /// In en, this message translates to:
  /// **'No charge · washed in-house'**
  String get washCostNoCharge;

  /// No description provided for @washRecordedAsType.
  ///
  /// In en, this message translates to:
  /// **'Recorded as {type}'**
  String washRecordedAsType(String type);

  /// No description provided for @washMissingPhotos.
  ///
  /// In en, this message translates to:
  /// **'Take before and after photos'**
  String get washMissingPhotos;

  /// No description provided for @washPhotosRequired.
  ///
  /// In en, this message translates to:
  /// **'At least one before and one after photo, taken with the camera now. Each photo is stamped with its time and location.'**
  String get washPhotosRequired;

  /// No description provided for @washPhotoStamp.
  ///
  /// In en, this message translates to:
  /// **'{time} · {place}'**
  String washPhotoStamp(String time, String place);

  /// No description provided for @washGpsNone.
  ///
  /// In en, this message translates to:
  /// **'No GPS'**
  String get washGpsNone;

  /// No description provided for @washReadOnlyNote.
  ///
  /// In en, this message translates to:
  /// **'This record cannot be changed on the phone. Corrections are made on the web by an administrator, and every change is kept in the audit history.'**
  String get washReadOnlyNote;

  /// No description provided for @washRecordIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Record ID'**
  String get washRecordIdLabel;

  /// No description provided for @washCapturedOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Captured on device'**
  String get washCapturedOnDevice;

  /// No description provided for @washSiteFromVehicle.
  ///
  /// In en, this message translates to:
  /// **'Taken from the vehicle record. It cannot be changed here.'**
  String get washSiteFromVehicle;

  /// No description provided for @washAuditTitle.
  ///
  /// In en, this message translates to:
  /// **'Audit record'**
  String get washAuditTitle;

  /// No description provided for @washNextDue.
  ///
  /// In en, this message translates to:
  /// **'Next wash due {date}'**
  String washNextDue(String date);

  /// No description provided for @washVerificationLabel.
  ///
  /// In en, this message translates to:
  /// **'Supervisor check'**
  String get washVerificationLabel;

  /// No description provided for @washVerificationPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a supervisor to verify'**
  String get washVerificationPending;

  /// No description provided for @washVerificationVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified by {name} on {time}'**
  String washVerificationVerified(String name, String time);

  /// No description provided for @washVerificationNotRequired.
  ///
  /// In en, this message translates to:
  /// **'No check needed: logged by a supervisor'**
  String get washVerificationNotRequired;

  /// No description provided for @washVerificationUnknown.
  ///
  /// In en, this message translates to:
  /// **'Not set up on this server yet'**
  String get washVerificationUnknown;

  /// No description provided for @washVerifyAction.
  ///
  /// In en, this message translates to:
  /// **'Verify this wash'**
  String get washVerifyAction;

  /// No description provided for @washVerifyNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get washVerifyNoteHint;

  /// No description provided for @washVerifyDone.
  ///
  /// In en, this message translates to:
  /// **'Wash verified'**
  String get washVerifyDone;

  /// No description provided for @washVerifyFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not verify this wash. Try again.'**
  String get washVerifyFailed;

  /// No description provided for @washVerifyOwnEntry.
  ///
  /// In en, this message translates to:
  /// **'You logged this wash, so another supervisor must verify it.'**
  String get washVerifyOwnEntry;

  /// No description provided for @washPendingBadge.
  ///
  /// In en, this message translates to:
  /// **'To verify'**
  String get washPendingBadge;

  /// Quick sync / drafts sheet.
  ///
  /// In en, this message translates to:
  /// **'All synced'**
  String get syncSheetAllSynced;

  /// Quick sync / drafts sheet.
  ///
  /// In en, this message translates to:
  /// **'last attempt {ago}'**
  String syncSheetLastAttempt(String ago);

  /// Quick sync / drafts sheet.
  ///
  /// In en, this message translates to:
  /// **'no sync attempt yet'**
  String get syncSheetNoAttempt;

  /// Quick sync / drafts sheet.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 waiting} other{{count} waiting}}'**
  String syncSheetWaiting(int count);

  /// Quick sync / drafts sheet.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 needs attention} other{{count} need attention}}'**
  String syncSheetNeedsAttention(int count);

  /// Quick sync / drafts sheet.
  ///
  /// In en, this message translates to:
  /// **'See all ({count})'**
  String sheetSeeAll(int count);

  /// Quick sync / drafts sheet.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get timeAgoJustNow;

  /// Quick sync / drafts sheet.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String timeAgoMinutes(int count);

  /// Quick sync / drafts sheet.
  ///
  /// In en, this message translates to:
  /// **'{count} h ago'**
  String timeAgoHours(int count);

  /// Quick sync / drafts sheet.
  ///
  /// In en, this message translates to:
  /// **'{count} d ago'**
  String timeAgoDays(int count);

  /// No description provided for @tyreEditorEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Tyre position'**
  String get tyreEditorEyebrow;

  /// No description provided for @tyrePosNameWithRole.
  ///
  /// In en, this message translates to:
  /// **'{side}, {axle}, {role}'**
  String tyrePosNameWithRole(String side, String axle, String role);

  /// No description provided for @tyrePosNameNoRole.
  ///
  /// In en, this message translates to:
  /// **'{side}, {axle}'**
  String tyrePosNameNoRole(String side, String axle);

  /// No description provided for @tyrePosSideLeft.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get tyrePosSideLeft;

  /// No description provided for @tyrePosSideRight.
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get tyrePosSideRight;

  /// No description provided for @tyrePosAxleFront.
  ///
  /// In en, this message translates to:
  /// **'front axle {number}'**
  String tyrePosAxleFront(String number);

  /// No description provided for @tyrePosAxleRearNumbered.
  ///
  /// In en, this message translates to:
  /// **'rear axle {number}'**
  String tyrePosAxleRearNumbered(String number);

  /// No description provided for @tyrePosAxleRear.
  ///
  /// In en, this message translates to:
  /// **'rear axle'**
  String get tyrePosAxleRear;

  /// No description provided for @tyrePosAxleCentre.
  ///
  /// In en, this message translates to:
  /// **'centre axle'**
  String get tyrePosAxleCentre;

  /// No description provided for @tyrePosAxleRearCentre.
  ///
  /// In en, this message translates to:
  /// **'rear-centre axle'**
  String get tyrePosAxleRearCentre;

  /// No description provided for @tyrePosAxleRearmost.
  ///
  /// In en, this message translates to:
  /// **'rearmost axle'**
  String get tyrePosAxleRearmost;

  /// No description provided for @tyrePosRoleInner.
  ///
  /// In en, this message translates to:
  /// **'inner'**
  String get tyrePosRoleInner;

  /// No description provided for @tyrePosRoleOuter.
  ///
  /// In en, this message translates to:
  /// **'outer'**
  String get tyrePosRoleOuter;

  /// No description provided for @tyreEditorSectionMeasurements.
  ///
  /// In en, this message translates to:
  /// **'Measurements'**
  String get tyreEditorSectionMeasurements;

  /// No description provided for @tyreEditorSectionTyre.
  ///
  /// In en, this message translates to:
  /// **'Tyre'**
  String get tyreEditorSectionTyre;

  /// No description provided for @tyreEditorFittedTitle.
  ///
  /// In en, this message translates to:
  /// **'Fitted tyre'**
  String get tyreEditorFittedTitle;

  /// No description provided for @tyreEditorFittedOn.
  ///
  /// In en, this message translates to:
  /// **'Fitted {date}'**
  String tyreEditorFittedOn(String date);

  /// No description provided for @tyreEditorKmAtFitment.
  ///
  /// In en, this message translates to:
  /// **'{km} km at fitment'**
  String tyreEditorKmAtFitment(String km);

  /// No description provided for @tyreEditorKmRun.
  ///
  /// In en, this message translates to:
  /// **'{km} km run since fitment'**
  String tyreEditorKmRun(String km);

  /// No description provided for @tyreEditorFittedSerialMissing.
  ///
  /// In en, this message translates to:
  /// **'Serial not recorded'**
  String get tyreEditorFittedSerialMissing;

  /// No description provided for @tyreEditorFittedNotLoaded.
  ///
  /// In en, this message translates to:
  /// **'Fitted tyre not loaded'**
  String get tyreEditorFittedNotLoaded;

  /// No description provided for @tyreEditorFittedNotLoadedHint.
  ///
  /// In en, this message translates to:
  /// **'The tyre register could not be read. You can still record this wheel.'**
  String get tyreEditorFittedNotLoadedHint;

  /// No description provided for @tyreEditorFittedNone.
  ///
  /// In en, this message translates to:
  /// **'No tyre on record for this position'**
  String get tyreEditorFittedNone;

  /// No description provided for @tyreEditorSerialDiffers.
  ///
  /// In en, this message translates to:
  /// **'Different from the tyre on record ({serial})'**
  String tyreEditorSerialDiffers(String serial);

  /// No description provided for @tyreEditorUnitPsi.
  ///
  /// In en, this message translates to:
  /// **'psi'**
  String get tyreEditorUnitPsi;

  /// No description provided for @tyreEditorUnitMm.
  ///
  /// In en, this message translates to:
  /// **'mm'**
  String get tyreEditorUnitMm;

  /// No description provided for @tyreEditorNumberInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number.'**
  String get tyreEditorNumberInvalid;

  /// No description provided for @tyreEditorPressureRange.
  ///
  /// In en, this message translates to:
  /// **'Enter a pressure from 0 to 200 psi.'**
  String get tyreEditorPressureRange;

  /// No description provided for @tyreEditorTreadRange.
  ///
  /// In en, this message translates to:
  /// **'Enter a tread depth from 0 to 30 mm.'**
  String get tyreEditorTreadRange;

  /// No description provided for @tyreEditorPressureUnusual.
  ///
  /// In en, this message translates to:
  /// **'Unusual pressure for a tyre. Check the reading.'**
  String get tyreEditorPressureUnusual;

  /// No description provided for @tyreEditorTreadUnusual.
  ///
  /// In en, this message translates to:
  /// **'Unusual tread depth. Check the reading.'**
  String get tyreEditorTreadUnusual;

  /// No description provided for @tyreEditorPreviousReading.
  ///
  /// In en, this message translates to:
  /// **'Last inspection {date}: {values}'**
  String tyreEditorPreviousReading(String date, String values);

  /// No description provided for @tyreEditorPreviousReadingUndated.
  ///
  /// In en, this message translates to:
  /// **'Last inspection: {values}'**
  String tyreEditorPreviousReadingUndated(String values);

  /// No description provided for @tyreEditorConditionSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get tyreEditorConditionSelected;

  /// No description provided for @tyreEditorPositionMap.
  ///
  /// In en, this message translates to:
  /// **'Position on the vehicle'**
  String get tyreEditorPositionMap;

  /// First-run intro tagline under the TYRE PULSE wordmark.
  ///
  /// In en, this message translates to:
  /// **'FLEET TYRE OPERATIONS'**
  String get introTagline;

  /// Button on the first-run intro that ends it.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get introSkip;

  /// Screen reader label of the intro Skip button.
  ///
  /// In en, this message translates to:
  /// **'Skip the intro'**
  String get introSkipSemantics;

  /// Profile row that plays the first-run intro again.
  ///
  /// In en, this message translates to:
  /// **'Replay intro'**
  String get profileReplayIntro;

  /// Accident report validation message.
  ///
  /// In en, this message translates to:
  /// **'Select a fleet asset or enter an asset number.'**
  String get accidentIssueAssetMissing;

  /// Accident report validation message.
  ///
  /// In en, this message translates to:
  /// **'Incident site is required.'**
  String get accidentIssueSiteRequired;

  /// Accident report validation message.
  ///
  /// In en, this message translates to:
  /// **'Select an event type.'**
  String get accidentIssueEventTypeRequired;

  /// Accident report validation message.
  ///
  /// In en, this message translates to:
  /// **'Describe what happened.'**
  String get accidentIssueNarrativeRequired;

  /// Accident report validation message.
  ///
  /// In en, this message translates to:
  /// **'Incident date and time cannot be in the future.'**
  String get accidentIssueFutureIncident;

  /// Accident report validation message.
  ///
  /// In en, this message translates to:
  /// **'Driver name is required.'**
  String get accidentIssueDriverNameRequired;

  /// Accident report validation message.
  ///
  /// In en, this message translates to:
  /// **'Answer every people and safety question.'**
  String get accidentIssueSafetyQuestions;

  /// Accident report validation message.
  ///
  /// In en, this message translates to:
  /// **'Record the passenger count.'**
  String get accidentIssuePassengerCount;

  /// Accident report validation message.
  ///
  /// In en, this message translates to:
  /// **'Record the injury count and details.'**
  String get accidentIssueInjuryDetails;

  /// Accident report validation message.
  ///
  /// In en, this message translates to:
  /// **'Record the emergency response details.'**
  String get accidentIssueEmergencyDetails;

  /// Accident report validation message.
  ///
  /// In en, this message translates to:
  /// **'Answer the third-party and Najm questions.'**
  String get accidentIssueThirdPartyNajmQuestions;

  /// Accident report validation message.
  ///
  /// In en, this message translates to:
  /// **'Record the third party, contact, and vehicle or plate.'**
  String get accidentIssueThirdPartyDetails;

  /// Accident report validation message.
  ///
  /// In en, this message translates to:
  /// **'Record the third-party invoice number.'**
  String get accidentIssueThirdPartyInvoice;

  /// Accident report validation message.
  ///
  /// In en, this message translates to:
  /// **'Record the Najm reference.'**
  String get accidentIssueNajmReference;

  /// Accident report validation message.
  ///
  /// In en, this message translates to:
  /// **'{count} required photograph(s) are still missing.'**
  String accidentIssuePhotosMissing(int count);

  /// Tyre rotation needs a serial or asset number.
  ///
  /// In en, this message translates to:
  /// **'A rotation needs a tyre serial or an asset number.'**
  String get tyreActionRotateNeedsIdentityMessage;

  /// Work order status badge label.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get workOrderStatusClosed;

  /// Work order status badge label.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get workOrderStatusCancelled;

  /// Work order status badge label.
  ///
  /// In en, this message translates to:
  /// **'On hold'**
  String get workOrderStatusOnHold;

  /// Work order status badge label.
  ///
  /// In en, this message translates to:
  /// **'Waiting for parts'**
  String get workOrderStatusWaitingParts;

  /// Full vehicle handover (types, shift, walk-around, equipment, documents, outcome, receiver decision, sync status), key=value pairs separated by ~. %n%, %i%, %d%, %v%, %c%, %name% and %date% are replaced at runtime. Source: lib/l10n/fragments/handover_full.*.json.
  ///
  /// In en, this message translates to:
  /// **'typeTitle=What kind of handover?~type_shift_change=Shift change~type_reassignment=Driver to driver~type_to_workshop=To workshop~type_from_workshop=From workshop~type_site_transfer=Site transfer~type_yard_in=Yard in~type_yard_out=Yard out~type_checkout=Check-out~type_checkin=Check-in~hint_shift_change=Day and night drivers swap the same vehicle~hint_reassignment=The vehicle moves to a new driver~hint_to_workshop=The driver leaves the vehicle at the workshop~hint_from_workshop=The workshop returns the vehicle after repair~hint_site_transfer=The vehicle moves to another site~hint_yard_in=The vehicle is parked in the yard~hint_yard_out=The vehicle leaves the yard~shift=Shift~shift_day=Day~shift_night=Night~needShift=Choose the day or night shift.~toSite=To site~toSiteHint=Site the vehicle is going to~needToSite=Choose the site the vehicle is going to.~people=Drivers~giverLabel=Handing over (giver)~receiverLabel=Taking over (receiver)~step_vehicle=Vehicle~step_previous=Previous shift~step_meters=Meters~step_checklist=Walk-around~step_equipment=Equipment~step_documents=Documents~step_damage=Damage~step_outcome=Outcome~step_signatures=Signatures~step_review=Review~stepOf=Step %i% of %n%~prevTitle=Left by the last driver~prevLoading=Checking the last handover...~prevNone=No earlier handover for this vehicle.~prevUnavailable=The last handover cannot be shown on this server yet. You can continue.~prevOffline=You are offline, so the last handover cannot be checked. You can continue.~prevFailed=The last handover could not be loaded. You can continue.~prevRetry=Try again~prevNeedVehicle=Choose a vehicle first.~prevBy=Handed over by %name%~prevAt=On %date%~prevUnfit=The last driver marked this vehicle unfit to drive.~prevDefects=Defects reported~prevDamage=Damage on record~prevDamageCount=%n% damage marks~prevReadings=Last readings~prevNoIssues=No defects or damage were reported.~prevNotes=Notes~prevReviewed=I reviewed these issues~needReviewed=Tick that you reviewed what the last driver reported.~adblue=AdBlue (%)~invalidAdblue=AdBlue must be a number from 0 to 100.~meterLower=Cannot be lower than the last reading (%v%).~lastReading=Last reading: %v%~checkIntro=Mark each item. A defect needs a photo and a note.~checklistFor=Checklist for: %c%~class_general=Truck~class_mixer=Mixer~class_pump=Concrete pump~check_ok=OK~check_defect=Defect~check_na=N/A~checkProgress=%d% of %n% checked~needAllChecks=Mark every walk-around item.~defectNeedsPhoto=Add a photo for each defect.~defectNeedsNote=Describe each defect.~defectNote=What is wrong?~defectPhoto=Add photo~defectPhotoAdded=Photo added~defectPhotoRetake=Retake photo~ci_tyres_wheel_nuts=Tyres and wheel nuts~ci_lights_indicators=Lights and indicators~ci_mirrors=Mirrors~ci_glass_wipers=Glass and wipers~ci_brakes_air=Brakes and air leaks~ci_fluids_leaks=Fluid levels and leaks~ci_horn=Horn~ci_seat_belt=Seat belt~ci_exhaust_smoke=Exhaust smoke~ci_body_load=Body and load~ci_drum=Drum~ci_chute_pins=Chute and pins~ci_travel_latch=Drum travel latch~ci_water_tank_pump=Water tank and pump~ci_hydraulics_pto=Hydraulics and PTO~ci_boom=Boom~ci_outriggers=Outriggers~ci_hoses_clamps=Hoses and clamps~ci_remote=Remote control~equipIntro=Check what is on the vehicle.~eq_fire_extinguisher=Fire extinguisher~eq_first_aid_kit=First aid kit~eq_warning_triangle=Warning triangle~eq_jack=Jack~eq_spare_tyre=Spare tyre~eq_wheel_spanner=Wheel spanner~eq_keys=Keys~eq_fuel_card=Fuel card~eq_radio_tablet=Radio or tablet~present=Present~missing=Missing~count=Count~expiry=Expiry date~pickDate=Pick date~expired=Expired~docIntro=Which documents are in the vehicle?~doc_registration=Registration (istimara)~doc_insurance=Insurance~doc_operating_card=Operating card~doc_driver_card=Driver card~carried=In vehicle~notCarried=Not in vehicle~damageIntro=Mark the damage you see. Say if it was already on record.~carriedOver=Already on record~newDamage=New~markCarried=Already on record before this handover~fitTitle=Is the vehicle fit to drive?~fit=Fit to drive~unfit=Unfit to drive~needFit=Choose fit or unfit to drive.~unfitWarn=Supervisors are alerted that this vehicle is unfit to drive.~sigIntro=After you submit, the giver and the receiver sign the saved handover. Signing needs a connection.~sigGiver=Giver signs first~sigReceiver=Receiver signs second~sigWitness=If one driver is not here, a supervisor signs for them as a witness on the saved handover.~reviewDefects=Defects~reviewEquipmentMissing=Missing equipment~reviewDocsMissing=Documents not in vehicle~reviewFit=Fit to drive~reviewReviewed=Previous issues reviewed~yes=Yes~no=No~none=None~recvTitle=Your decision~recvIntro=Check the vehicle, then accept or refuse the handover.~accept=Accept~acceptNotes=Accept with notes~refuse=Refuse~recvNote=Your notes~recvReason=Why are you refusing?~needReason=Give a reason for refusing.~needNote=Add your notes.~recvReviewed=I reviewed what the last driver reported~recvSend=Send decision~recvDone=Your decision is saved.~recvFailed=Your decision could not be saved. Try again.~recvUnavailable=Accepting a handover is not available on this server yet.~recvOffline=You are offline. Connect to send your decision.~recvForbidden=Only the receiving driver, the account that signed for them, or a supervisor can decide.~recvAlready=This handover was already decided.~decisionLabel=Receiver~decision_pending=Waiting for receiver~decision_accepted=Accepted~decision_accepted_with_notes=Accepted with notes~decision_refused=Refused~receiverNoteLabel=Receiver note~photosWaiting=%n% photos waiting to upload~photosWaitingOne=1 photo waiting to upload~recordsWaiting=%n% handovers waiting to send~recordsWaitingOne=1 handover waiting to send~savedPhotosLater=The handover is saved. %n% photos will upload when the connection allows.~detailChecklist=Walk-around~detailEquipment=Equipment~detailDocuments=Documents~notChecked=Not checked~offlineBanner=You are offline. The handover is kept on this phone and sent when you reconnect.~odometerJump=The odometer is %v% km above the last reading. Check it before you continue.~unfitNeedsNote=Explain in the notes why the vehicle is not fit to drive.~equipUnanswered=Mark every equipment item as present or missing.~keysCount=Enter how many keys were handed over.~docsUnanswered=Mark every document as in the vehicle or not.~toSiteSame=The site the vehicle moves to must be different from its current site.~photosRefused=%a%: the server refused %n% photos. They are kept on this phone. Ask a supervisor to check this handover.~photosRefusedOne=%a%: the server refused 1 photo. It is kept on this phone. Ask a supervisor to check this handover.~recvNotSignedYet=The driver handing over has not signed yet. You can decide after they sign.~savedNotOpened=The handover is saved. It will appear in your handovers in a moment. Open it there to collect both signatures.~meterBelowRegister=Cannot be lower than the fleet register reading (%v%).~savedTitle=Handover saved'**
  String get handoverFullCopyCatalog;

  /// Stock Count brand and genuine marks (brand picker in the count, row brand, brand correction outcome), key=value pairs separated by ~, read through StockCountCopy. Keep keys; translate values only.
  ///
  /// In en, this message translates to:
  /// **'brandLabel=Brand~brandHint=Search or type the brand on the shelf~brandNew=New brand~brandsFailed=Known brands could not be loaded. You can still type one.~brandNotSet=No brand~brandChange=Change brand~brandDialogTitle=Brand on the shelf~brandNote=A different brand is sent with the count for approval. Nothing changes until it is approved.~brandSent=The brand change was sent for approval.~brandKeptWithCount=The brand is kept with the count for the reviewer.~brandNotSent=The brand change could not be sent. Set it on the item card when you are online.~brandReason=Brand seen on the shelf during a stock count.~genuineUnknown=Unknown~notSure=Not sure~useBrand=Use this brand'**
  String get stockBrandCopyCatalog;

  /// No description provided for @storeBrandAddNew.
  ///
  /// In en, this message translates to:
  /// **'Add new brand'**
  String get storeBrandAddNew;

  /// No description provided for @storeBrandAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a new brand'**
  String get storeBrandAddTitle;

  /// No description provided for @storeBrandAddHint.
  ///
  /// In en, this message translates to:
  /// **'Brand name as written on the part'**
  String get storeBrandAddHint;

  /// No description provided for @storeBrandAddTooShort.
  ///
  /// In en, this message translates to:
  /// **'Type at least 2 characters.'**
  String get storeBrandAddTooShort;

  /// No description provided for @storeBrandAddTooLong.
  ///
  /// In en, this message translates to:
  /// **'Keep it to 60 characters or fewer.'**
  String get storeBrandAddTooLong;

  /// No description provided for @storeBrandAddDuplicate.
  ///
  /// In en, this message translates to:
  /// **'{name} is already in the list. Pick it instead.'**
  String storeBrandAddDuplicate(String name);

  /// No description provided for @storeBrandAddConfirm.
  ///
  /// In en, this message translates to:
  /// **'Add brand'**
  String get storeBrandAddConfirm;

  /// No description provided for @piItemDetails.
  ///
  /// In en, this message translates to:
  /// **'Item details'**
  String get piItemDetails;

  /// No description provided for @piItemDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Brand, condition, up to 3 photos and notes for the reviewer.'**
  String get piItemDetailsHint;

  /// No description provided for @piBrandLabel.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get piBrandLabel;

  /// No description provided for @piBrandHint.
  ///
  /// In en, this message translates to:
  /// **'Search or type the brand on the part'**
  String get piBrandHint;

  /// No description provided for @piBrandNew.
  ///
  /// In en, this message translates to:
  /// **'New brand'**
  String get piBrandNew;

  /// No description provided for @piBrandsFailed.
  ///
  /// In en, this message translates to:
  /// **'Known brands could not be loaded. You can still type one.'**
  String get piBrandsFailed;

  /// No description provided for @piQtyTypeHint.
  ///
  /// In en, this message translates to:
  /// **'Type the quantity or use - and +'**
  String get piQtyTypeHint;

  /// Workshop status: how many days the vehicle has been down.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day down} other{{count} days down}}'**
  String workshopStatusDaysDown(int count);

  /// PM plan: days past its due date.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day overdue} other{{count} days overdue}}'**
  String pmDaysOverdue(int count);

  /// PM plan: days until it is due.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day left} other{{count} days left}}'**
  String pmDaysLeft(int count);

  /// Handover saved offline; photos upload later.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The handover is saved. 1 photo will upload when the connection allows.} other{The handover is saved. {count} photos will upload when the connection allows.}}'**
  String handoverSavedPhotosLater(int count);

  /// Number pad: closes the pad and keeps the value.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get numberPadDone;

  /// Number pad: switch to the system keyboard.
  ///
  /// In en, this message translates to:
  /// **'Keyboard'**
  String get numberPadKeyboard;

  /// Button in a number field that opens the number pad.
  ///
  /// In en, this message translates to:
  /// **'Number pad'**
  String get numberPadOpen;

  /// Number pad: screen-reader label of the . key.
  ///
  /// In en, this message translates to:
  /// **'Decimal point'**
  String get numberPadDecimalPoint;

  /// Number pad: screen-reader label of the delete key.
  ///
  /// In en, this message translates to:
  /// **'Delete last digit'**
  String get numberPadBackspace;

  /// Number pad: what a long press on delete does.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get numberPadClearHint;

  /// Number pad: screen-reader value when blank.
  ///
  /// In en, this message translates to:
  /// **'Nothing entered'**
  String get numberPadEmptyValue;

  /// Number pad: unit beside engine hours.
  ///
  /// In en, this message translates to:
  /// **'h'**
  String get numberPadUnitHours;

  /// Number pad: screen-reader label of the - key in a code search.
  ///
  /// In en, this message translates to:
  /// **'Hyphen'**
  String get numberPadHyphen;

  /// Number pad: screen-reader label of the minus key of a signed field.
  ///
  /// In en, this message translates to:
  /// **'Minus sign'**
  String get numberPadMinus;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
