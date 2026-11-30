// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get appTitle => 'Tyre Pulse';

  @override
  String get actionBack => 'واپس';

  @override
  String get actionRetry => 'دوبارہ کوشش کریں';

  @override
  String get actionClose => 'بند کریں';

  @override
  String get inspectionTyreEditorSave => 'محفوظ کریں';

  @override
  String get actionCancel => 'منسوخ کریں';

  @override
  String get actionSignIn => 'سائن اِن';

  @override
  String get actionSignOut => 'سائن آؤٹ';

  @override
  String get actionOpenStore => 'اسٹور کھولیں';

  @override
  String get actionClear => 'صاف کریں';

  @override
  String get valueUnavailable => 'دستیاب نہیں';

  @override
  String get valueNotMeasured => '-';

  @override
  String get stateLoading => 'لوڈ ہو رہا ہے';

  @override
  String get stateEmptyTitle => 'ابھی یہاں کچھ نہیں';

  @override
  String get stateEmptyMessage =>
      'جب دکھانے کے لیے کچھ ہوگا تو یہاں آ جائے گا۔';

  @override
  String get stateErrorTitle => 'کچھ غلط ہو گیا';

  @override
  String get stateErrorMessage =>
      'آخری کارروائی مکمل نہیں ہوئی۔ کچھ تبدیل نہیں ہوا۔';

  @override
  String get stateOfflineCachedTitle => 'محفوظ شدہ ڈیٹا دکھایا جا رہا ہے';

  @override
  String get stateOfflineCachedMessage =>
      'آپ آف لائن ہیں۔ یہ اسی ڈیوائس پر محفوظ نقل ہے، ممکن ہے پرانی ہو۔';

  @override
  String stateOfflineCachedAt(String timestamp) {
    return 'محفوظ کیا گیا $timestamp';
  }

  @override
  String get stateBackendUnavailableTitle => 'سرور جواب نہیں دے رہا';

  @override
  String get stateBackendUnavailableMessage =>
      'آپ کا کام اس ڈیوائس پر محفوظ ہے۔ رابطہ بحال ہوتے ہی بھیج دیا جائے گا۔';

  @override
  String get stateNotConfiguredTitle => 'ترتیب نہیں دیا گیا';

  @override
  String get stateNotConfiguredMessage =>
      'آپ کے ادارے کے لیے یہ حصہ ترتیب نہیں دیا گیا۔ آپ کا ایڈمن اسے فعال کر سکتا ہے۔';

  @override
  String get stateScreenNotAvailableTitle => 'یہ اسکرین ابھی تیار نہیں';

  @override
  String get stateScreenNotAvailableMessage =>
      'اس تک پہنچنا کام کرتا ہے، مگر اسکرین خود ابھی نہیں بنی۔ یہ زیرِ تعمیر ہے، آپ کے اکاؤنٹ کا مسئلہ نہیں۔';

  @override
  String get deniedTitle => 'اس اسکرین تک رسائی نہیں';

  @override
  String get deniedNotGranted =>
      'آپ کو اس ماڈیول تک رسائی نہیں۔ اپنے ایڈمن سے رابطہ کریں۔';

  @override
  String get deniedAdminOnly => 'یہ اسکرین صرف ایڈمن کے لیے ہے۔';

  @override
  String get deniedSuperAdminOnly => 'یہ اسکرین صرف پلیٹ فارم مالک کے لیے ہے۔';

  @override
  String get deniedPermissionsUnavailable =>
      'آپ کی اجازتیں پڑھی نہیں جا سکیں، اس لیے یہ اسکرین بند ہے۔ باقی ایپ کام کر رہی ہے۔';

  @override
  String get offlineTitle => 'آف لائن';

  @override
  String get offlineMessage =>
      'آپ کام جاری رکھ سکتے ہیں۔ سب کچھ اسی ڈیوائس پر محفوظ ہے۔';

  @override
  String syncPendingChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تبدیلیاں سِنک ہونا باقی ہیں',
      one: '1 تبدیلی سِنک ہونا باقی ہے',
      zero: 'کوئی تبدیلی زیرِ التوا نہیں',
    );
    return '$_temp0';
  }

  @override
  String syncInProgress(int completed, int total) {
    return 'سِنک ہو رہا ہے، $total میں سے $completed';
  }

  @override
  String get syncAllSynced => 'تمام تبدیلیاں سِنک ہو گئیں';

  @override
  String syncNeedsAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count آئٹمز پر توجہ درکار ہے',
      one: '1 آئٹم پر توجہ درکار ہے',
      zero: 'کسی چیز پر توجہ درکار نہیں',
    );
    return '$_temp0';
  }

  @override
  String get syncStatusUnknown => 'رابطے کی حالت معلوم نہیں';

  @override
  String get sessionRestoringTitle => 'Tyre Pulse کھل رہا ہے';

  @override
  String get sessionTimedOutTitle => 'معمول سے زیادہ وقت لگ رہا ہے';

  @override
  String get sessionTimedOutMessage =>
      'آپ کا محفوظ سائن اِن نہیں کھل سکا۔ دوبارہ کوشش کریں یا نئے سرے سے سائن اِن کریں۔';

  @override
  String get updateRequiredTitle => 'اپ ڈیٹ ضروری ہے';

  @override
  String get updateRequiredMessage =>
      'Tyre Pulse کا یہ ورژن بہت پرانا ہے۔ جاری رکھنے کے لیے اپ ڈیٹ انسٹال کریں۔';

  @override
  String get updateRequiredMessageAppStore =>
      'Tyre Pulse کا یہ ورژن بہت پرانا ہے۔ جاری رکھنے کے لیے App Store سے Tyre Pulse اپ ڈیٹ کریں۔';

  @override
  String get profileUnavailableTitle => 'آپ کی پروفائل لوڈ نہیں ہو سکی';

  @override
  String get profileUnavailableMessage =>
      'آپ کے اکاؤنٹ کی تفصیل لوڈ نہیں ہوئی، اس لیے ایپ آپ کی اجازتیں نہیں جان سکتی۔ دوبارہ کوشش کریں یا سائن آؤٹ کر کے دوبارہ سائن اِن کریں۔';

  @override
  String get accessBlockedTitle => 'آپ کا اکاؤنٹ فعال نہیں';

  @override
  String get accessBlockedMessage =>
      'آپ کا اکاؤنٹ منظوری کا منتظر ہے یا مقفل کر دیا گیا ہے۔ آپ کا ایڈمن اسے درست کر سکتا ہے۔';

  @override
  String get accessBlockedCheckAgain => 'دوبارہ چیک کریں';

  @override
  String get accessBlockedStillWaiting =>
      'آپ کا اکاؤنٹ ابھی تک فعال نہیں۔ اپنے ایڈمن سے اسے منظور کرنے کو کہیں۔';

  @override
  String get routeNotFoundTitle => 'یہ اسکرین موجود نہیں';

  @override
  String get routeNotFoundMessage =>
      'جو لنک آپ نے کھولا وہ اس ایپ میں کہیں نہیں جاتا۔';

  @override
  String get tabHome => 'ہوم';

  @override
  String get tabInspect => 'معائنہ';

  @override
  String get tabAccidents => 'حادثات';

  @override
  String get tabMeter => 'میٹر';

  @override
  String get tabWashing => 'دھلائی';

  @override
  String get tabProfile => 'پروفائل';

  @override
  String get tabHistory => 'تاریخ';

  @override
  String get tabChecklists => 'چیک لسٹ';

  @override
  String get tabApprovals => 'منظوریاں';

  @override
  String get searchHint => 'تلاش';

  @override
  String get dropdownHint => 'منتخب کریں';

  @override
  String get fieldRequired => 'لازمی';

  @override
  String get statusOk => 'ٹھیک';

  @override
  String get statusWarning => 'توجہ درکار';

  @override
  String get statusCritical => 'نازک';

  @override
  String get statusInfo => 'معلومات';

  @override
  String get statusNeutral => 'غیر جانبدار';

  @override
  String get statusUnknown => 'ناپا نہیں گیا';

  @override
  String get vehiclesTitle => 'گاڑیاں';

  @override
  String vehiclesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فلیٹ میں $count گاڑیاں',
      one: 'فلیٹ میں 1 گاڑی',
      zero: 'فلیٹ میں کوئی گاڑی نہیں',
    );
    return '$_temp0';
  }

  @override
  String get vehiclesSearchHint => 'اثاثہ، سیریل، ساخت، قسم یا سائٹ تلاش کریں';

  @override
  String get vehiclesTyreAssetsFilter => 'ٹائر والے اثاثے';

  @override
  String get vehiclesAllFilter => 'تمام';

  @override
  String get vehiclesEmptyTitle => 'کوئی گاڑی نہیں ملی';

  @override
  String get vehiclesEmptySearchMessage => 'مختلف تلاش کی اصطلاح آزمائیں۔';

  @override
  String get vehiclesDetailSubtitle => 'گاڑی 360°';

  @override
  String get vehiclesMultiViewTitle => 'گاڑی کے مناظر';

  @override
  String get vehiclesMultiViewHint => 'سامنے · پیچھے · اوپر · بائیں · دائیں';

  @override
  String get vehiclesMultiViewZoom => 'زوم کرنے کے لیے ٹیپ کریں';

  @override
  String get vehiclesUnknownAsset => 'نامعلوم گاڑی';

  @override
  String get vehiclesFieldFleetNo => 'فلیٹ نمبر';

  @override
  String get vehiclesFieldType => 'قسم';

  @override
  String get vehiclesFieldMakeModel => 'ساخت اور ماڈل';

  @override
  String get vehiclesFieldYear => 'سال';

  @override
  String get vehiclesFieldCurrentKm => 'موجودہ اوڈومیٹر';

  @override
  String get vehiclesFieldOperator => 'آپریٹر';

  @override
  String get vehiclesFieldDepartment => 'شعبہ';

  @override
  String get vehiclesFieldSite => 'سائٹ';

  @override
  String get vehiclesFieldRegion => 'علاقہ';

  @override
  String get vehiclesFieldCountry => 'ملک';

  @override
  String get vehiclesFieldTyreSize => 'ٹائر کا سائز';

  @override
  String get vehiclesFieldRegistration => 'رجسٹریشن';

  @override
  String get vehiclesFieldSerialNo => 'آلات کا سیریل نمبر';

  @override
  String get vehiclesFieldEngineNo => 'انجن نمبر';

  @override
  String get vehiclesFieldCapacity => 'گنجائش';

  @override
  String get vehiclesFieldOperationalStatus => 'آپریشنل حالت';

  @override
  String get vehiclesStartInspection => 'معائنہ شروع کریں';

  @override
  String get vehiclesNotFoundTitle => 'گاڑی نہیں ملی';

  @override
  String get vehiclesNotFoundMessage =>
      'یہ گاڑی فلیٹ رجسٹر میں نہیں ملی۔ ہو سکتا ہے اسے ہٹا دیا گیا ہو یا کسی دوسرے ملک میں منتقل کر دیا گیا ہو۔';

  @override
  String get vehiclesTruncatedNotice =>
      'فلیٹ کا کچھ حصہ دکھایا جا رہا ہے۔ مخصوص گاڑی تلاش کرنے کے لیے تلاش کو محدود کریں۔';

  @override
  String get serialSearchTitle => 'سیریل نمبر تلاش';

  @override
  String get serialSearchSubtitle => 'سیریل نمبر سے ٹائر تلاش کریں';

  @override
  String get serialSearchLabel => 'ٹائر کا سیریل نمبر';

  @override
  String get serialSearchPlaceholder => 'سیریل نمبر لکھیں یا پیسٹ کریں';

  @override
  String get serialSearchHelp =>
      'اسکین شدہ لیبل، لنک اور QR ٹیکسٹ خودکار طور پر کھول دیے جاتے ہیں۔';

  @override
  String get serialSearchSearching => 'ٹائر تلاش کیا جا رہا ہے...';

  @override
  String get serialSearchFound => 'ٹائر مل گیا';

  @override
  String get serialSearchBrand => 'برانڈ';

  @override
  String get serialSearchSize => 'سائز';

  @override
  String get serialSearchPosition => 'پوزیشن';

  @override
  String get serialSearchAsset => 'اثاثہ';

  @override
  String get serialSearchSite => 'سائٹ';

  @override
  String get serialSearchLastReading => 'آخری ریڈنگ';

  @override
  String get serialSearchInspectThis => 'اس ٹائر کا معائنہ کریں';

  @override
  String get serialSearchNoAssetNote =>
      'یہ ٹائر کسی اثاثے پر نصب نہیں، اس لیے یہاں سے معائنہ شروع نہیں کیا جا سکتا۔';

  @override
  String get serialSearchEmptyTitle => 'اس سیریل نمبر پر کوئی ٹائر نہیں ملا';

  @override
  String get serialSearchEmptyMessage =>
      'سیریل نمبر چیک کر کے دوبارہ کوشش کریں۔ یہ کسی اور سائٹ کا ہو سکتا ہے یا ابھی درج نہیں کیا گیا۔';

  @override
  String get serialSearchIdleTitle => 'ٹائر کا سیریل نمبر تلاش کریں';

  @override
  String get serialSearchIdleMessage =>
      'ٹائر کا برانڈ، سائز، پوزیشن اور آخری ریڈنگ دیکھنے کے لیے اوپر سیریل نمبر درج کریں۔';

  @override
  String get serialSearchScrappedBadge => 'ضائع شدہ';

  @override
  String get serialSearchScrapReasonLabel => 'وجہ';

  @override
  String get serialSearchScrapReasonPlaceholder =>
      'یہ ٹائر کیوں ضائع کیا جا رہا ہے؟';

  @override
  String get serialSearchMarkScrap => 'ضائع شدہ کا نشان لگائیں';

  @override
  String get serialSearchUndoScrap => 'ضائع شدہ نشان ہٹائیں';

  @override
  String get serialSearchScrapModalTitle => 'یہ ٹائر ضائع کریں';

  @override
  String get serialSearchConfirmScrap => 'ضائع کرنے کی تصدیق کریں';

  @override
  String get serialSearchUndoConfirmTitle => 'کیا ضائع شدہ نشان ہٹا دیں؟';

  @override
  String get serialSearchUndoConfirmMessage =>
      'یہ ٹائر دوبارہ فعال کے طور پر نشان زد ہو جائے گا۔';

  @override
  String get scannerTitle => 'اسکین';

  @override
  String get scannerCameraUnavailableTitle =>
      'اس ورژن میں کیمرہ اسکیننگ دستیاب نہیں';

  @override
  String get scannerCameraUnavailableMessage =>
      'اس کے بجائے لیبل سے کوڈ لکھیں یا پیسٹ کریں۔ نیچے دیا گیا سب کچھ اسکین کی طرح کام کرتا ہے۔';

  @override
  String get scannerCameraPermissionDeniedReason =>
      'کیمرے تک رسائی سے انکار کر دیا گیا۔ اس کے بجائے لیبل سے کوڈ لکھیں یا پیسٹ کریں۔';

  @override
  String get scannerManualEntryLabel => 'کوڈ درج کریں';

  @override
  String get scannerCodeFieldLabel => 'اثاثہ یا ٹائر کوڈ';

  @override
  String get scannerCodeFieldHint => 'مثلاً TM514 یا ٹائر کا سیریل نمبر';

  @override
  String get scannerLookUpAction => 'تلاش کریں';

  @override
  String get scannerNoMatchTitle => 'اس کوڈ کے لیے کوئی نتیجہ نہیں';

  @override
  String get scannerNoMatchMessage =>
      'کوڈ چیک کر کے دوبارہ کوشش کریں، یا مزید تلاش کے لیے سیریل نمبر تلاش کھولیں۔';

  @override
  String get scannerOpenSerialSearchAction => 'سیریل نمبر تلاش کھولیں';

  @override
  String get scannerScanAnotherAction => 'دوسرا کوڈ تلاش کریں';

  @override
  String get scannerViewAssetAction => 'اثاثہ دیکھیں';

  @override
  String get scannerStartInspectionAction => 'معائنہ شروع کریں';

  @override
  String get scannerViewTyreAction => 'ٹائر دیکھیں';

  @override
  String get recordsTitle => 'ٹائر ریکارڈز';

  @override
  String recordsShownCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ٹائر ریکارڈز دکھائے گئے',
      one: '1 ٹائر ریکارڈ دکھایا گیا',
      zero: 'کوئی ٹائر ریکارڈ موجود نہیں',
    );
    return '$_temp0';
  }

  @override
  String get recordsSearchHint => 'اثاثہ نمبر، سیریل یا برانڈ تلاش کریں';

  @override
  String get recordsEmptyTitle => 'کوئی ریکارڈ نہیں ملا';

  @override
  String get recordsEmptyMessage =>
      'مختلف تلاش آزمائیں یا اپنے فلٹرز صاف کریں۔';

  @override
  String get recordsLoadMoreError => 'مزید ریکارڈز لوڈ نہیں ہو سکے۔';

  @override
  String get recordsEndOfList => 'آپ فہرست کے آخر تک پہنچ گئے ہیں۔';

  @override
  String get recordsFilterTitle => 'ریکارڈز فلٹر کریں';

  @override
  String get recordsRiskLevel => 'خطرے کی سطح';

  @override
  String get recordsSite => 'سائٹ';

  @override
  String get recordsApplyFilters => 'فلٹرز لاگو کریں';

  @override
  String get recordsClearFilters => 'فلٹرز صاف کریں';

  @override
  String recordsActiveFilters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فلٹرز فعال ہیں',
      one: '1 فلٹر فعال ہے',
      zero: 'کوئی فلٹر فعال نہیں',
    );
    return '$_temp0';
  }

  @override
  String get recordsSerialNo => 'سیریل نمبر';

  @override
  String get recordsIssueDate => 'اجراء کی تاریخ';

  @override
  String get recordsCategory => 'قسم';

  @override
  String get recordsCostPerTyre => 'فی ٹائر لاگت';

  @override
  String get recordsKmFitment => 'تنصیب کے وقت کلومیٹر';

  @override
  String get recordsKmRemoval => 'ہٹانے کے وقت کلومیٹر';

  @override
  String get recordsTyreLife => 'ٹائر کی عمر (کلومیٹر)';

  @override
  String get recordsCountry => 'ملک';

  @override
  String get recordsDescription => 'تفصیل';

  @override
  String get recordsRemarks => 'تبصرے';

  @override
  String get recordsDetailFallbackTitle => 'ٹائر ریکارڈ';

  @override
  String get tyreDiagramFrontLabel => 'سامنے';

  @override
  String get tyreDiagramTapHint => 'ٹائر کی حالت درج کرنے کے لیے اسے ٹیپ کریں';

  @override
  String tyreDiagramTyreCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ٹائر',
      one: '1 ٹائر',
      zero: 'کوئی ٹائر نہیں',
    );
    return '$_temp0';
  }

  @override
  String tyreDiagramPendingLeadIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ٹائروں کی تفصیلات ابھی درکار ہیں',
      one: '1 ٹائر کی تفصیلات ابھی درکار ہیں',
    );
    return '$_temp0';
  }

  @override
  String get tyreDiagramTyrelessMessage =>
      'ساکن آلات، معائنے کے لیے کوئی ٹائر نہیں۔';

  @override
  String get tyreDiagramEmptyMessage =>
      'دکھانے کے لیے کوئی ٹائر پوزیشن موجود نہیں۔';

  @override
  String tyreDiagramPressureDetail(String value) {
    return 'دباؤ $value پی ایس آئی';
  }

  @override
  String get tyreConditionGood => 'اچھا';

  @override
  String get tyreConditionWorn => 'گھسا ہوا';

  @override
  String get tyreConditionDamaged => 'خراب';

  @override
  String get tyreConditionPuncture => 'پنکچر';

  @override
  String get tyreConditionFlat => 'ہوا نکلی ہوئی';

  @override
  String get tyreConditionMissing => 'غائب';

  @override
  String get tyreConditionNotChecked => 'چیک نہیں ہوا';

  @override
  String get inspectionNavTitle => 'نیا معائنہ';

  @override
  String get inspectionStep1Label => '1';

  @override
  String get inspectionStep2Label => '2';

  @override
  String get inspectionStep3Label => '3';

  @override
  String get inspectionResumeTitle => 'نامکمل کام جاری رکھیں';

  @override
  String inspectionResumeProgress(int filled, int total) {
    return '$total میں سے $filled چیک کیے گئے';
  }

  @override
  String get inspectionWorkflowNotStarted => 'شروع نہیں ہوا';

  @override
  String get inspectionWorkflowInProgress => 'جاری ہے';

  @override
  String get inspectionWorkflowReadyForReview => 'جائزے کے لیے تیار';

  @override
  String inspectionWorkflowResumeSummary(String status, String progress) {
    return '$status • $progress';
  }

  @override
  String get inspectionWorkflowTapTyre =>
      'معائنے کی تفصیلات شامل کرنے کے لیے ٹائر پر ٹیپ کریں۔';

  @override
  String get inspectionWorkflowContinueChecking =>
      'ٹائر پوزیشنز چیک کرتے رہیں جب تک ہر پوزیشن میں کافی تفصیل شامل نہ ہو۔';

  @override
  String get inspectionWorkflowAllChecked =>
      'تمام ٹائر پوزیشنز چیک ہو گئی ہیں۔ اب جائزہ لے کر دستخط کیے جا سکتے ہیں۔';

  @override
  String get inspectionChangeVehicleButton => 'تبدیل کریں';

  @override
  String get inspectionSiteLabel => 'سائٹ';

  @override
  String get inspectionTypeSiteName => 'سائٹ کا نام لکھیں';

  @override
  String get inspectionOdometerLabel => 'اوڈومیٹر (کلومیٹر)';

  @override
  String get inspectionOdometerHint => 'اختیاری';

  @override
  String get inspectionHourMeterLabel => 'آور میٹر';

  @override
  String get inspectionHourMeterHint => 'اختیاری';

  @override
  String get inspectionNextButton => 'اگلا: ٹائر پوزیشنز';

  @override
  String get inspectionVehicleSearchPlaceholder =>
      'اثاثہ نمبر یا قسم سے تلاش کریں';

  @override
  String get inspectionSearchToBeginHint =>
      'فلیٹ میں تلاش کے لیے ٹائپ کرنا شروع کریں۔';

  @override
  String get inspectionVehicleNoMatch => 'اس تلاش سے کوئی گاڑی نہیں ملی۔';

  @override
  String get inspectionEnterAssetManually => 'اثاثہ نمبر دستی طور پر درج کریں';

  @override
  String get inspectionManualAssetLabel => 'اثاثہ نمبر';

  @override
  String get inspectionManualUseButton => 'یہ اثاثہ استعمال کریں';

  @override
  String get inspectionTyrePositionsTitle => 'ٹائر پوزیشنز';

  @override
  String get inspectionDraftLabel => 'مسودہ';

  @override
  String inspectionTyreConfiguration(int count) {
    return '$count-ٹائر کنفیگریشن';
  }

  @override
  String inspectionStepOfTotal(int step, int total) {
    return 'مرحلہ $step از $total';
  }

  @override
  String get inspectionRearLabel => 'پچھلا حصہ';

  @override
  String get inspectionSelectedTyre => 'منتخب ٹائر';

  @override
  String get inspectionPressureShort => 'پریشر';

  @override
  String get inspectionTreadDepthShort => 'ٹریڈ گہرائی';

  @override
  String get inspectionAddEvidencePhoto => 'ثبوت شامل کریں (تصویر)';

  @override
  String get inspectionSaveAndNext => 'محفوظ کریں اور آگے';

  @override
  String get inspectionFrontLeft => 'سامنے بائیں';

  @override
  String get inspectionFrontRight => 'سامنے دائیں';

  @override
  String get inspectionInnerLeft => 'اندرونی بائیں';

  @override
  String get inspectionOuterLeft => 'بیرونی بائیں';

  @override
  String get inspectionInnerRight => 'اندرونی دائیں';

  @override
  String get inspectionOuterRight => 'بیرونی دائیں';

  @override
  String get inspectionRearLeft => 'پچھلا بائیں';

  @override
  String get inspectionRearRight => 'پچھلا دائیں';

  @override
  String get inspectionTyrePositionFallback => 'ٹائر پوزیشن';

  @override
  String get inspectionNotRecordedYet => 'ابھی ریکارڈ نہیں ہوا';

  @override
  String get inspectionValidationRecordTyre =>
      'آگے بڑھنے سے پہلے کم از کم ایک ٹائر ریکارڈ کریں۔';

  @override
  String inspectionTyresIncompleteLead(int count, int total) {
    return 'آگے بڑھنے سے پہلے $total میں سے $count ٹائروں کی تفصیلات ابھی درکار ہیں۔';
  }

  @override
  String get inspectionReviewButton => 'جائزہ لیں اور دستخط کریں';

  @override
  String get inspectionGpsCaptured => 'مقام حاصل کر لیا گیا';

  @override
  String get inspectionGpsCapturing => 'مقام حاصل کیا جا رہا ہے...';

  @override
  String get inspectionGpsUnavailable => 'مقام دستیاب نہیں';

  @override
  String get inspectionGpsRetry => 'دوبارہ کوشش کریں';

  @override
  String get inspectionReviewTitle => 'جائزہ';

  @override
  String inspectionPositionsRecorded(int touched, int total) {
    return '$total میں سے $touched ٹائر پوزیشنز ریکارڈ کی گئیں';
  }

  @override
  String get inspectionObservationsLabel => 'مشاہدات';

  @override
  String get inspectionObservationsPlaceholder =>
      'اس معائنے کے بارے میں کچھ اور قابلِ ذکر بات';

  @override
  String get inspectionInspectorSignatureLabel => 'معائنہ کار کے دستخط';

  @override
  String get inspectionSubmitForApproval => 'منظوری کے لیے جمع کروائیں';

  @override
  String get inspectionSignatureRequiredMsg =>
      'اس معائنے کو جمع کروانے سے پہلے دستخط درکار ہیں۔';

  @override
  String get inspectionSubmittedForApprovalTitle =>
      'منظوری کے لیے جمع کروا دیا گیا';

  @override
  String get inspectionQueuedTitle => 'اس ڈیوائس پر محفوظ کر لیا گیا';

  @override
  String get inspectionQueuedWithWarningTitle =>
      'محفوظ ہو گیا، لیکن سرور نے ابھی قبول نہیں کیا';

  @override
  String get inspectionBackHome => 'ہوم پر واپس جائیں';

  @override
  String get inspectionNewInspection => 'نیا معائنہ';

  @override
  String get inspectionConditionLabel => 'حالت';

  @override
  String get inspectionPressureLabel => 'دباؤ (پی ایس آئی)';

  @override
  String get inspectionPressureHint => 'مثال: 110';

  @override
  String get inspectionTreadLabel => 'ٹریڈ کی گہرائی (ملی میٹر)';

  @override
  String get inspectionTreadHint => 'مثال: 8.5';

  @override
  String get inspectionSerialLabel => 'ٹائر کا سیریل نمبر';

  @override
  String get inspectionPhotoLabel => 'تصویر';

  @override
  String get inspectionPhotoNone => 'کوئی تصویر نہیں لی گئی';

  @override
  String get inspectionPhotoCamera => 'کیمرہ';

  @override
  String get inspectionPhotoGallery => 'گیلری';

  @override
  String get inspectionNotesLabel => 'نوٹس';

  @override
  String get inspectionSignatureSavedLabel => 'دستخط محفوظ ہو گئے';

  @override
  String get inspectionSignatureRedraw => 'نئے دستخط بنائیں';

  @override
  String get inspectionDetailTitle => 'معائنہ';

  @override
  String get inspectionDetailLoadErrorMessage =>
      'یہ معائنہ لوڈ نہیں ہو سکا۔ اپنا کنکشن چیک کریں اور دوبارہ کوشش کریں۔';

  @override
  String get inspectionNotFoundTitle => 'معائنہ نہیں ملا';

  @override
  String get inspectionNotFoundMessage =>
      'یہ معائنہ اس ڈیوائس پر یا سرور پر نہیں مل سکا۔';

  @override
  String get inspectionStatusUnknown => 'نامعلوم';

  @override
  String get inspectionInspectorUnknown => 'معائنہ کار کا نام ریکارڈ نہیں ہوا';

  @override
  String get inspectionSignatureMissing => 'کوئی دستخط ریکارڈ نہیں';

  @override
  String get inspectionGpsSectionTitle => 'مقام';

  @override
  String inspectionGpsCoordinates(String lat, String lng) {
    return '$lat، $lng';
  }

  @override
  String get inspectionQueueFailedLabel => 'مطابقت پذیری ناکام ہوئی';

  @override
  String get inspectionQueuePendingLabel => 'مطابقت پذیری کا انتظار';

  @override
  String get inspectionRetrySyncButton => 'دوبارہ کوشش کریں';

  @override
  String get inspectionStatusSynced => 'مطابقت پذیر ہو گیا';

  @override
  String get inspectionHistoryTitle => 'میرے معائنے';

  @override
  String get inspectionHistoryQueueReadErrorMessage =>
      'اس ڈیوائس سے قطار میں موجود کچھ معائنے پڑھے نہیں جا سکے۔ وہ ضائع نہیں ہوئے—تھوڑی دیر بعد دوبارہ کوشش کریں۔';

  @override
  String get inspectionHistoryLoadErrorMessage =>
      'آپ کے معائنے لوڈ نہیں ہو سکے۔ دوبارہ کوشش کے لیے نیچے کھینچیں۔';

  @override
  String get inspectionHistoryEmptyTitle => 'ابھی تک کوئی معائنہ نہیں';

  @override
  String get inspectionHistoryEmptyMessage =>
      'آپ کے شروع یا جمع کروائے گئے معائنے یہاں دکھائی دیں گے۔';

  @override
  String get inspectionHistoryInProgressSection => 'جاری ہے';

  @override
  String get inspectionHistorySubmittedSection => 'جمع کروا دیا گیا';

  @override
  String get checklistAddPhotoTitle => 'تصویر شامل کریں';

  @override
  String get checklistPhotoSourceCamera => 'تصویر کھینچیں';

  @override
  String get checklistPhotoSourceGallery => 'گیلری سے منتخب کریں';

  @override
  String get checklistNoteRequiredLabel => 'ریمارک (لازمی)';

  @override
  String get checklistNoteLabel => 'ریمارک';

  @override
  String get checklistYes => 'ہاں';

  @override
  String get checklistNo => 'نہیں';

  @override
  String get checklistSignatureSavedLabel => 'دستخط محفوظ ہو گئے';

  @override
  String get checklistSignatureRedraw => 'نیا دستخط بنائیں';

  @override
  String get checklistsHomeTitle => 'چیک لسٹیں';

  @override
  String get checklistWorkspaceLoadingMessage =>
      'آپ کا ورک اسپیس ابھی لوڈ ہو رہا ہے۔ تھوڑی دیر بعد دوبارہ کوشش کریں۔';

  @override
  String get checklistsLoadErrorMessage =>
      'چیک لسٹس لوڈ نہیں ہو سکیں۔ دوبارہ کوشش کے لیے نیچے کھینچیں۔';

  @override
  String get checklistsLibraryTitle => 'معائنہ لائبریری';

  @override
  String get checklistsLibrarySubtitle =>
      'اثاثے کے لیے درست ورک فلو منتخب کریں';

  @override
  String get checklistsAssetSearchHint =>
      'QR اسکین کریں یا اثاثہ نمبر درج کریں';

  @override
  String get checklistsLanguageStorageHint =>
      'جوابات تمام زبانوں میں یکساں طور پر محفوظ ہوتے ہیں';

  @override
  String get checklistsRequiredForAsset => 'اس اثاثے کے لیے درکار';

  @override
  String get checklistsGeneralLibraryTitle => 'عام چیک لسٹ لائبریری';

  @override
  String get checklistsGeneralLibrarySubtitle =>
      'حفاظت، شفٹ، آلات اور دھلائی کی چیک لسٹیں';

  @override
  String get checklistsTyreInspectionTitle => 'ٹائر معائنہ';

  @override
  String get checklistsTyreInspectionSubtitle =>
      'ایکسل/اندرونی/بیرونی ٹائر کا مخصوص ورک فلو';

  @override
  String checklistsAssetHistoryTitle(String assetNo) {
    return '$assetNo کے لیے چیک لسٹ کی تاریخ';
  }

  @override
  String get checklistsMasterDataVerified => 'ماسٹر ڈیٹا تصدیق شدہ';

  @override
  String checklistsAvailableCount(int count) {
    return '$count دستیاب';
  }

  @override
  String checklistItemCount(int count) {
    return '$count آئٹمز';
  }

  @override
  String checklistPositionCount(int count) {
    return '$count پوزیشنز';
  }

  @override
  String get checklistPhotosOnFailure => 'ناکام آئٹمز کے لیے تصاویر درکار ہیں';

  @override
  String get checklistStartAction => 'شروع کریں';

  @override
  String get checklistResumeAction => 'دوبارہ شروع کریں';

  @override
  String get checklistsHistoryAction => 'میری چیک لسٹ کی تاریخ';

  @override
  String get checklistsEmptyTitle => 'ابھی بھرنے کے لیے کچھ نہیں';

  @override
  String get checklistsEmptyMessage =>
      'اس وقت آپ کے لیے کوئی چیک لسٹ، اسائنمنٹ یا نامکمل شیٹ دستیاب نہیں ہے۔';

  @override
  String get checklistsUnfinishedSection => 'نامکمل کام';

  @override
  String get checklistsAssignmentsSection => 'واجب الادا اسائنمنٹس';

  @override
  String get checklistsAvailableSection => 'دستیاب چیک لسٹیں';

  @override
  String get checklistNoAssetLabel => 'ابھی تک کوئی اثاثہ منتخب نہیں کیا گیا';

  @override
  String checklistResumeProgress(int filled, int total) {
    return '$total میں سے $filled کا جواب دیا گیا';
  }

  @override
  String get checklistHistoryTitle => 'چیک لسٹ کی تاریخ';

  @override
  String get myPlansNavTitle => 'میرے شیڈول شدہ معائنے';

  @override
  String get myPlansSubtitle => 'آپ کو تفویض کیے گئے معائنے';

  @override
  String get myPlansLoadingMessage => 'آپ کے منصوبے لوڈ ہو رہے ہیں';

  @override
  String get myPlansEmptyTitle => 'آپ کے لیے کوئی معائنہ شیڈول نہیں';

  @override
  String get myPlansEmptyMessage =>
      'جب سپروائزر آپ کے لیے معائنہ شیڈول کرے گا تو وہ یہاں نظر آئے گا۔ آپ منصوبے کے بغیر بھی کسی بھی وقت معائنہ شروع کر سکتے ہیں۔';

  @override
  String get myPlansTruncatedNotice =>
      'یہ فہرست مکمل نہیں ہو سکتی۔ سرور نے ایک بار میں جتنے منصوبے بھیج سکتا تھا بھیج دیے، اس لیے کچھ رہ سکتے ہیں۔ اسے اپنا مکمل کام سمجھنے سے پہلے اپنے سپروائزر سے تصدیق کریں۔';

  @override
  String get myPlansStateMissed => 'رہ گیا';

  @override
  String get myPlansStateDue => 'ابھی واجب';

  @override
  String get myPlansStateStarted => 'شروع ہو چکا';

  @override
  String get myPlansStateUpcoming => 'آنے والا';

  @override
  String get myPlansStateDone => 'مکمل';

  @override
  String get myPlansStateCancelled => 'منسوخ';

  @override
  String get myPlansStateUnknown => 'ناقابلِ شناخت';

  @override
  String get myPlansNoLocation => 'کوئی مقام درج نہیں';

  @override
  String myPlansCoveredBy(String name) {
    return '$name نے مکمل کیا';
  }

  @override
  String get myPlansCompleted => 'مکمل';

  @override
  String myPlansCompletedOn(String date) {
    return '$date کو مکمل ہوا';
  }

  @override
  String myPlansOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days دن تاخیر - یہ اب بھی کرنا ہے',
      one: 'ایک دن تاخیر - یہ اب بھی کرنا ہے',
    );
    return '$_temp0';
  }

  @override
  String get checklistHistoryLoadErrorMessage =>
      'آپ کی چیک لسٹ ہسٹری لوڈ نہیں ہو سکی۔ دوبارہ کوشش کے لیے نیچے کھینچیں۔';

  @override
  String get checklistHistorySearchHint =>
      'دستاویز، ٹیمپلیٹ، اثاثہ یا سائٹ کے ذریعے تلاش کریں';

  @override
  String get checklistHistoryFilterAll => 'تمام';

  @override
  String get checklistHistoryFilterWaiting => 'انتظار میں';

  @override
  String get checklistHistoryFilterClosed => 'بند';

  @override
  String get checklistHistoryFilterSentBack => 'واپس بھیجا گیا';

  @override
  String get checklistHistoryEmptyTitle => 'ابھی تک کوئی چیک لسٹ کی تاریخ نہیں';

  @override
  String get checklistHistoryEmptyMessage =>
      'جو شیٹس آپ بھریں گے وہ یہاں ظاہر ہوں گی، چاہے وہ ابھی سرور کی طرف روانہ ہو رہی ہوں یا پہلے سے تصدیق شدہ ہوں۔';

  @override
  String get checklistHistoryQueuedSection => 'ابھی تک اسی ڈیوائس پر';

  @override
  String get checklistHistoryCompletedSection => 'تصدیق شدہ';

  @override
  String get checklistQueueFailedLabel => 'توجہ درکار ہے';

  @override
  String get checklistQueuePendingLabel => 'ہم وقت سازی کا منتظر';

  @override
  String get checklistHistoryStatusClosed => 'بند';

  @override
  String get checklistHistoryStatusSentBack => 'واپس بھیجا گیا';

  @override
  String get checklistHistoryStatusWaiting => 'منظوری کا منتظر';

  @override
  String get checklistHistoryStatusNoApproval => 'منظوری کی ضرورت نہیں';

  @override
  String get checklistFillLoadingTitle => 'چیک لسٹ';

  @override
  String get checklistFillNotFoundMessage =>
      'یہ چیک لسٹ نہیں مل سکی۔ ممکن ہے اسے غیر شائع کر دیا گیا ہو۔';

  @override
  String get checklistFillSaveFailedMessage =>
      'یہ چیک لسٹ محفوظ نہیں ہو سکی۔ یہ ضائع نہیں ہوئی—دوبارہ کوشش کریں۔';

  @override
  String get checklistSubmittedTitle => 'چیک لسٹ جمع کرا دی گئی';

  @override
  String get checklistSubmittedMessage =>
      'آپ کی شیٹ محفوظ ہو گئی ہے۔ یہ ڈیوائس آن لائن ہوتے ہی سرور تک پہنچ جائے گی۔';

  @override
  String get checklistLastSubmissionKnown =>
      'اس مشین کی اس چیک لسٹ کے لیے پہلے سے ایک جمع کرائی گئی شیٹ موجود ہے۔';

  @override
  String checklistLastSubmissionDaysAgo(int daysAgo) {
    return 'اس مشین کا اس چیک لسٹ پر آخری معائنہ $daysAgo دن پہلے ہوا تھا۔';
  }

  @override
  String get checklistPrimarySignatureLabel => 'منظوری کے دستخط';

  @override
  String get checklistSubmitAction => 'چیک لسٹ جمع کرائیں';

  @override
  String get checklistSiteLabel => 'سائٹ';

  @override
  String get checklistPrintedNameLabel => 'لکھا ہوا نام';

  @override
  String get checklistPrintedNamePlaceholder => 'اپنا پورا نام لکھیں';

  @override
  String checklistGateFieldErrors(int count) {
    return '$count فیلڈز پر توجہ درکار ہے';
  }

  @override
  String checklistGateSignatureErrors(int count) {
    return '$count دستخط درکار ہیں';
  }

  @override
  String checklistGateMissingNotes(int count) {
    return '$count آئٹمز کو نشان کی وضاحت کے لیے ریمارک درکار ہے';
  }

  @override
  String checklistGateUnsatisfiedGroups(int count) {
    return '$count ریڈنگ گروپس کو کم از کم ایک ویلیو درکار ہے';
  }

  @override
  String get checklistGatePrimarySignature =>
      'اس شیٹ کو جمع کرانے کے لیے دستخط درکار ہیں';

  @override
  String get inspectionApprovalsTitle => 'معائنہ کی منظوریاں';

  @override
  String inspectionApprovalsAwaitingCount(int count) {
    return '$count منظوری کے منتظر ہیں';
  }

  @override
  String get inspectionApprovalsEmptyTitle => 'منظوری کا منتظر کچھ نہیں';

  @override
  String get inspectionApprovalsEmptyMessage =>
      'تمام معائنوں کا جائزہ لیا جا چکا ہے۔ دوبارہ چیک کرنے کے لیے نیچے کھینچیں۔';

  @override
  String get inspectionApprovalsEmptyApprovedTitle =>
      'ابھی تک کوئی معائنہ منظور نہیں ہوا';

  @override
  String get inspectionApprovalsEmptyApprovedMessage =>
      'آپ جو معائنے منظور کریں گے وہ یہاں نظر آئیں گے۔ دوبارہ دیکھنے کے لیے نیچے کھینچیں۔';

  @override
  String get inspectionApprovalsEmptyReturnedTitle =>
      'ابھی تک کوئی معائنہ واپس نہیں کیا گیا';

  @override
  String get inspectionApprovalsEmptyReturnedMessage =>
      'آپ جو معائنے فیلڈ کو واپس بھیجیں گے وہ یہاں نظر آئیں گے۔ دوبارہ دیکھنے کے لیے نیچے کھینچیں۔';

  @override
  String get inspectionApprovalConfirmApproveTitle =>
      'کیا یہ معائنہ منظور کریں؟';

  @override
  String get inspectionApprovalConfirmApproveMessage =>
      'اس سے معائنے پر آپ کی منظوری اور دستخط درج ہو جائیں گے اور وہ مقفل ہو جائے گا۔ اسے واپس نہیں کیا جا سکتا۔';

  @override
  String get inspectionApprovalConfirmReturnTitle =>
      'کیا یہ معائنہ واپس بھیجیں؟';

  @override
  String get inspectionApprovalConfirmReturnMessage =>
      'یہ معائنہ آپ کی وجہ کے ساتھ فیلڈ کو واپس بھیج دے گا۔';

  @override
  String get inspectionApprovalsLoadErrorMessage =>
      'منظوریاں لوڈ نہیں ہو سکیں۔ اپنا کنکشن چیک کریں اور دوبارہ کوشش کریں۔';

  @override
  String get inspectionApprovalsPendingBadge => 'زیر التوا';

  @override
  String get inspectionApprovalsApprovedTab => 'منظور شدہ';

  @override
  String get inspectionApprovalsReturnedTab => 'واپس';

  @override
  String get dateGroupToday => 'آج';

  @override
  String get dateGroupTomorrow => 'آنے والا کل';

  @override
  String get dateGroupYesterday => 'کل';

  @override
  String get inspectionApprovalFallbackTitle => 'معائنہ';

  @override
  String get inspectionApprovalReviewTitle => 'منظوری';

  @override
  String get inspectionApprovalLoadErrorMessage =>
      'یہ معائنہ لوڈ نہیں ہو سکا۔ اپنا کنکشن چیک کریں اور دوبارہ کوشش کریں۔';

  @override
  String get inspectionApprovalNotFoundMessage =>
      'یہ معائنہ نہیں مل سکا۔ ہو سکتا ہے اس کا جائزہ لیا جا چکا ہو یا اسے ہٹا دیا گیا ہو۔';

  @override
  String inspectionApprovalTyreConditionsTitle(int count) {
    return 'ٹائر کی حالت ($count)';
  }

  @override
  String get inspectionApprovalNoTyreConditions =>
      'ٹائر کی کوئی حالت ریکارڈ نہیں کی گئی۔';

  @override
  String get inspectionApprovalYourDecisionTitle => 'آپ کا فیصلہ';

  @override
  String get inspectionApprovalDecisionTitle => 'فیصلہ';

  @override
  String get inspectionApprovalDecisionApproved => 'منظور شدہ';

  @override
  String get inspectionApprovalDecisionReturned => 'فیلڈ کو واپس بھیج دیا گیا';

  @override
  String inspectionApprovalApprovedBy(String name) {
    return '$name کی جانب سے منظور شدہ';
  }

  @override
  String inspectionApprovalReturnedBy(String name) {
    return '$name کی جانب سے واپس بھیجا گیا';
  }

  @override
  String get inspectionApprovalApproverSignatureLabel => 'منظور کنندہ کے دستخط';

  @override
  String inspectionApprovalSigningAs(String name) {
    return '$name کے طور پر دستخط ہو رہے ہیں';
  }

  @override
  String get inspectionApprovalNoteLabel => 'نوٹ (واپسی کے لیے درکار)';

  @override
  String get inspectionApprovalNoteHint =>
      'معائنہ کار کو واپس بھیجنے کی صورت میں وجہ';

  @override
  String get inspectionApprovalApproveButton => 'منظور کریں';

  @override
  String get inspectionApprovalReturnButton => 'واپس بھیجیں';

  @override
  String get inspectionApprovalSignatureRequiredTitle => 'دستخط درکار ہیں';

  @override
  String get inspectionApprovalSignatureRequiredMessage =>
      'اس معائنے کی منظوری کے لیے منظور کنندہ کے خانے میں دستخط کریں۔';

  @override
  String get inspectionApprovalReasonRequiredTitle => 'وجہ درکار ہے';

  @override
  String get inspectionApprovalReasonRequiredMessage =>
      'ایک مختصر نوٹ شامل کریں تاکہ معائنہ کار کو معلوم ہو کہ کیا درست کرنا ہے۔';

  @override
  String get inspectionApprovalApprovedOutcomeTitle =>
      'معائنہ منظور کر لیا گیا';

  @override
  String get inspectionApprovalReturnedOutcomeTitle =>
      'معائنہ واپس بھیج دیا گیا';

  @override
  String get inspectionApprovalApprovedOutcomeMessage =>
      'معائنہ منظور کر لیا گیا ہے۔ آپ اسے یہاں دیکھ سکتے ہیں، یا فہرست پر واپس جا سکتے ہیں۔';

  @override
  String get inspectionApprovalReturnedOutcomeMessage =>
      'معائنہ فیلڈ کو واپس بھیج دیا گیا ہے۔ آپ اسے یہاں دیکھ سکتے ہیں، یا فہرست پر واپس جا سکتے ہیں۔';

  @override
  String get inspectionApprovalStayHereAction => 'یہیں رہیں';

  @override
  String get inspectionApprovalBackToListAction => 'فہرست پر واپس جائیں';

  @override
  String get inspectionApprovalSaveFailedTitle => 'فیصلہ محفوظ نہیں ہو سکا';

  @override
  String get inspectionApprovalDecideGenericError =>
      'براہ کرم دوبارہ کوشش کریں۔';

  @override
  String get inspectionApprovalSignatureSavedLabel => 'دستخط محفوظ ہو گئے';

  @override
  String get inspectionApprovalSignatureRedraw => 'نئے دستخط بنائیں';

  @override
  String get checklistApprovalsTitle => 'چیک لسٹ کی منظوریاں';

  @override
  String checklistApprovalsAwaitingCount(int count) {
    return '$count دستخط کے منتظر';
  }

  @override
  String get checklistApprovalsLoadErrorMessage =>
      'منظوریاں لوڈ نہیں ہو سکیں۔ اپنا کنکشن چیک کریں اور دوبارہ کوشش کریں۔';

  @override
  String get checklistApprovalsEmptyTitle => 'منظوری کے منتظر کوئی چیز نہیں';

  @override
  String get checklistApprovalsEmptyMessage =>
      'تمام چیک لسٹس کا جائزہ لیا جا چکا ہے۔ دوبارہ چیک کرنے کے لیے نیچے کھینچیں۔';

  @override
  String get checklistApprovalsEmptyMineTitle =>
      'ابھی آپ کی کسی چیز کی ضرورت نہیں';

  @override
  String get checklistApprovalsEmptyMineMessage =>
      'اس قطار میں فی الحال کوئی چیک لسٹ آپ کے دستخط کی منتظر نہیں۔';

  @override
  String get checklistApprovalsFilterAll => 'تمام';

  @override
  String get checklistApprovalsFilterMine => 'مجھے درکار ہیں';

  @override
  String get checklistApprovalsYourTurn => 'آپ کی باری';

  @override
  String get checklistApprovalFallbackTitle => 'چیک لسٹ';

  @override
  String checklistApprovalsBlockedTitle(int count) {
    return '$count فیصلہ(جات) پر توجہ درکار ہے';
  }

  @override
  String get checklistApprovalsBlockedMessage =>
      'یہ فیصلے بھیجے نہیں جا سکے اور خودکار طور پر دوبارہ کوشش نہیں کی جائے گی۔ نیچے دوبارہ کوشش کریں، یا دوبارہ فیصلہ کرنے کے لیے چیک لسٹ کھولیں۔';

  @override
  String get checklistApprovalsStatusClosed => 'بند';

  @override
  String get checklistApprovalsStatusSentBack => 'واپس بھیج دی گئی';

  @override
  String get checklistApprovalsStatusWaitingAreaManager =>
      'ایریا مینیجر کی منتظر';

  @override
  String get checklistApprovalsStatusWaitingSupervisor => 'سپروائزر کی منتظر';

  @override
  String get checklistApprovalsStatusWaitingApproval => 'منظوری کی منتظر';

  @override
  String get checklistApprovalsStatusNoApproval => 'منظوری کی ضرورت نہیں';

  @override
  String get checklistApprovalReviewTitle => 'چیک لسٹ کی منظوری';

  @override
  String get checklistApprovalLoadErrorMessage =>
      'یہ چیک لسٹ لوڈ نہیں ہو سکی۔ اپنا کنکشن چیک کریں اور دوبارہ کوشش کریں۔';

  @override
  String get checklistApprovalNotFoundTitle => 'چیک لسٹ نہیں ملی';

  @override
  String get checklistApprovalNotFoundMessage =>
      'یہ چیک لسٹ نہیں مل سکی۔ ہو سکتا ہے اس کا جائزہ لیا جا چکا ہو یا اسے ہٹا دیا گیا ہو۔';

  @override
  String get checklistApprovalSignOffsTitle => 'دستخط';

  @override
  String get checklistApprovalResponsesTitle => 'جوابات';

  @override
  String get checklistApprovalNoResponses => 'کوئی جواب درج نہیں کیا گیا۔';

  @override
  String get checklistApprovalStageFilledBy => 'پُر کردہ بذریعہ';

  @override
  String get checklistApprovalStageSupervisor => 'سپروائزر کے دستخط';

  @override
  String get checklistApprovalStageAreaManager => 'ایریا مینیجر کی منظوری';

  @override
  String get checklistApprovalStageApproval => 'منظوری';

  @override
  String get checklistApprovalNotSignedYet => 'ابھی تک دستخط نہیں ہوئے';

  @override
  String get checklistApprovalYourDecisionTitle => 'آپ کا فیصلہ';

  @override
  String get checklistApprovalSupervisorSignatureLabel => 'سپروائزر کے دستخط';

  @override
  String get checklistApprovalAreaManagerSignatureLabel =>
      'ایریا مینیجر کے دستخط';

  @override
  String get checklistApprovalYourNameLabel => 'آپ کا نام';

  @override
  String get checklistApprovalYourNamePlaceholder => 'اپنا نام لکھیں';

  @override
  String get checklistApprovalNoteLabel => 'نوٹ (واپس بھیجنے کے لیے لازمی)';

  @override
  String get checklistApprovalNoteHint =>
      'اگر یہ واپس بھیج رہے ہیں تو وجہ بتائیں';

  @override
  String get checklistApprovalReturnButton => 'واپس بھیجیں';

  @override
  String get checklistApprovalSignOffButton => 'دستخط کریں';

  @override
  String get checklistApprovalApproveAndCloseButton =>
      'منظور کریں اور بند کریں';

  @override
  String get checklistApprovalRequirementTitle => 'دستخط نہیں کیے جا سکتے';

  @override
  String get checklistApprovalCannotCloseTitle =>
      'یہ شیٹ ابھی بند نہیں کی جا سکتی';

  @override
  String get checklistApprovalCannotCloseMessage =>
      'کچھ آئٹمز اب بھی خرابی کے طور پر درج ہیں۔ انہیں درست کروانے کے لیے شیٹ واپس بھیجیں، پھر اسے بند کریں۔';

  @override
  String get checklistApprovalReasonRequiredTitle => 'وجہ درکار ہے';

  @override
  String get checklistApprovalReasonRequiredMessage =>
      'ایک مختصر نوٹ شامل کریں تاکہ اسے پُر کرنے والا شخص جان سکے کہ کیا درست کرنا ہے۔';

  @override
  String get checklistApprovalNameRequiredMessage =>
      'اس پر دستخط کرنے کے لیے اپنا نام درج کریں۔';

  @override
  String get checklistApprovalSignatureRequiredMessage =>
      'اس پر دستخط کرنے کے لیے اوپر دیے گئے خانے میں دستخط کریں۔';

  @override
  String get checklistApprovalNothingToDecide =>
      'اس چیک لسٹ میں فیصلہ کرنے کے لیے کچھ باقی نہیں ہے۔';

  @override
  String checklistApprovalNotYourRung(String status) {
    return 'اس بارے میں فیصلہ کرنا آپ کے دائرہ اختیار میں نہیں ہے۔ $status';
  }

  @override
  String get checklistApprovalSaveFailedTitle => 'فیصلہ محفوظ نہیں ہو سکا';

  @override
  String get checklistApprovalDecideGenericError =>
      'براہ کرم دوبارہ کوشش کریں۔';

  @override
  String get checklistApprovalSentBackTitle => 'چیک لسٹ واپس بھیج دی گئی';

  @override
  String get checklistApprovalSentBackMessage =>
      'یہ چیک لسٹ فیلڈ کو واپس بھیج دی گئی ہے۔ آپ اسے یہاں دیکھ سکتے ہیں، یا فہرست پر واپس جا سکتے ہیں۔';

  @override
  String get checklistApprovalSignedOffTitle => 'دستخط ہو گئے';

  @override
  String get checklistApprovalSignedOffMessage =>
      'آپ کے دستخط درج کر لیے گئے ہیں۔ یہ چیک لسٹ اب ایریا مینیجر کی منتظر ہے۔ آپ اسے یہاں دیکھ سکتے ہیں، یا فہرست پر واپس جا سکتے ہیں۔';

  @override
  String get checklistApprovalApprovedTitle => 'چیک لسٹ منظور ہو گئی';

  @override
  String get checklistApprovalApprovedMessage =>
      'یہ چیک لسٹ منظور کر کے بند کر دی گئی ہے۔ آپ اسے یہاں دیکھ سکتے ہیں، یا فہرست پر واپس جا سکتے ہیں۔';

  @override
  String get checklistApprovalStayHereAction => 'یہیں رہیں';

  @override
  String get checklistApprovalBackToListAction => 'فہرست پر واپس جائیں';

  @override
  String get checklistApprovalQueuedTitle => 'محفوظ ہو گیا';

  @override
  String get checklistApprovalQueuedOffline =>
      'آپ کا فیصلہ اس آلے پر محفوظ ہے اور آن لائن ہونے پر بھیج دیا جائے گا۔';

  @override
  String checklistApprovalScoreLine(int pct, String status) {
    return 'اسکور: $pct% ($status)';
  }

  @override
  String get checklistApprovalScorePassed => 'کامیاب';

  @override
  String get checklistApprovalScoreFailed => 'ناکام';

  @override
  String get checklistApprovalSignatureSavedLabel => 'دستخط محفوظ ہو گئے';

  @override
  String get checklistApprovalSignatureRedraw => 'نیا دستخط بنائیں';

  @override
  String get meterLogNavTitle => 'میٹر ریڈنگ ریکارڈ کریں';

  @override
  String get meterLogWorkspaceLoadingMessage =>
      'آپ کا ورک اسپیس ابھی لوڈ ہو رہا ہے۔ براہ کرم تھوڑی دیر بعد دوبارہ کوشش کریں۔';

  @override
  String get meterLogAssetLabel => 'اثاثہ';

  @override
  String get meterLogAssetHint => 'اثاثہ نمبر یا اسکین';

  @override
  String get meterLogSiteLabel => 'سائٹ';

  @override
  String get meterLogSiteHint => 'یہ ریڈنگ کہاں لی گئی';

  @override
  String get meterLogSiteHelp =>
      'یہ فلیٹ ریکارڈ سے خود بخود بھر دیا جاتا ہے۔ اگر یہ ریڈنگ کسی مختلف سائٹ سے ہے تو اسے تبدیل کریں۔';

  @override
  String get meterLogLastReadingChecking => 'آخری ریڈنگ چیک کی جا رہی ہے...';

  @override
  String get meterLogLastReadingUnknown =>
      'اس اثاثے کے لیے کوئی پچھلی ریڈنگ درج نہیں ہے۔';

  @override
  String meterLogLastReadingKnown(String km, String date) {
    return 'آخری ریڈنگ: $km کلومیٹر بتاریخ $date';
  }

  @override
  String get meterLogOdometerLabel => 'اوڈومیٹر (کلومیٹر)';

  @override
  String get meterLogOdometerHint => 'ریڈنگ درج کریں';

  @override
  String get meterLogEngineHoursLabel => 'انجن کے اوقات';

  @override
  String get meterLogEngineHoursHint => 'اختیاری';

  @override
  String get meterLogEngineHoursHelpWithHours =>
      'اگلے مرحلے میں آور میٹر کی تصویر مانگی جائے گی۔';

  @override
  String get meterLogEngineHoursHelpWithoutHours =>
      'اگر گاڑی میں آور میٹر نہیں ہے تو اسے خالی چھوڑ دیں۔';

  @override
  String get meterLogNotesLabel => 'نوٹس';

  @override
  String get meterLogNotesHint => 'کچھ بھی جو درج کرنے کے قابل ہو';

  @override
  String get meterLogSignatureLabel => 'دستخط';

  @override
  String get meterLogSignatureSavedLabel => 'دستخط محفوظ ہو گئے';

  @override
  String get meterLogSignatureRedraw => 'نیا دستخط بنائیں';

  @override
  String get meterLogContinueAction => 'جائزہ لیں اور محفوظ کریں';

  @override
  String get meterLogAssetRequiredTitle => 'اثاثہ درکار ہے';

  @override
  String get meterLogAssetRequiredMessage =>
      'آگے بڑھنے سے پہلے اثاثہ درج کریں۔';

  @override
  String get meterLogReadingRequiredTitle => 'ریڈنگ درکار ہے';

  @override
  String get meterLogReadingRequiredMessage =>
      'آگے بڑھنے سے پہلے اوڈومیٹر ریڈنگ درج کریں۔';

  @override
  String get meterLogInvalidReadingTitle => 'یہ ریڈنگ درست معلوم نہیں ہوتی';

  @override
  String get meterLogInvalidReadingMessage =>
      'اوڈومیٹر ریڈنگ منفی نمبر نہیں ہو سکتی۔';

  @override
  String get meterLogBelowLastTitle => 'یہ ریڈنگ پچھلی ریڈنگ سے کم ہے';

  @override
  String meterLogBelowLastMessage(String km) {
    return 'اس اثاثے کے لیے آخری درج شدہ ریڈنگ $km کلومیٹر تھی۔ یہ ریڈنگ محفوظ کرنے سے یہ انتظامی جائزے کے لیے نشان زد ہو جائے گی۔';
  }

  @override
  String get meterLogRecheckAction => 'دوبارہ چیک کریں';

  @override
  String get meterLogSaveAndFlagAction => 'پھر بھی محفوظ کریں';

  @override
  String get meterLogBigJumpTitle => 'یہ ایک بڑا فرق ہے';

  @override
  String meterLogBigJumpMessage(String km) {
    return 'یہ پچھلی ریڈنگ سے $km کلومیٹر زیادہ ہے۔';
  }

  @override
  String get meterLogLogAnywayAction => 'پھر بھی درج کریں';

  @override
  String get meterLogReviewTitle => 'ریڈنگ کی تصدیق کریں';

  @override
  String get meterLogPhotographGaugeLabel => 'گیج کی تصویر لیں';

  @override
  String get meterLogPhotoCamera => 'کیمرہ';

  @override
  String get meterLogPhotoGallery => 'گیلری';

  @override
  String get meterLogPhotoNone => 'کوئی تصویر نہیں لی گئی';

  @override
  String get meterLogPhotoRequiredTitle => 'تصویر درکار ہے';

  @override
  String get meterLogPhotoRequiredMessage =>
      'محفوظ کرنے سے پہلے اوڈومیٹر کی تصویر ضروری ہے۔';

  @override
  String get meterLogSaveReadingAction => 'ریڈنگ محفوظ کریں';

  @override
  String get meterLogFlaggedNote =>
      'یہ ریڈنگ پچھلی ریڈنگ سے کم ہے اور اسے انتظامی جائزے کے لیے نشان زد کیا جائے گا۔';

  @override
  String get meterLogSavedMessage =>
      'ریڈنگ محفوظ ہو گئی۔ یہ خودکار طور پر مطابقت پذیر ہو جائے گی۔';

  @override
  String get meterLogSavedAndFlaggedMessage =>
      'ریڈنگ محفوظ ہو گئی اور چونکہ یہ پچھلی ریڈنگ سے کم ہے اسے انتظامی جائزے کے لیے نشان زد کر دیا گیا ہے۔';

  @override
  String get meterLogTryAgainFallback => 'کچھ غلط ہو گیا۔ دوبارہ کوشش کریں۔';

  @override
  String get meterLogRecentTitle => 'حالیہ ریڈنگز';

  @override
  String get meterLogRecentEmptyMessage =>
      'ابھی تک کوئی ریڈنگ درج نہیں کی گئی۔';

  @override
  String get meterLogRecentLoadErrorMessage => 'حالیہ ریڈنگز لوڈ نہیں ہو سکیں۔';

  @override
  String meterLogRecentKmValue(String km) {
    return '$km کلومیٹر';
  }

  @override
  String get washNavTitle => 'گاڑی کی دھلائی درج کریں';

  @override
  String get washWorkspaceLoadingMessage =>
      'آپ کا ورک اسپیس ابھی لوڈ ہو رہا ہے۔ براہ کرم تھوڑی دیر بعد دوبارہ کوشش کریں۔';

  @override
  String get washDueTitle => 'دھلائی کے لیے واجب';

  @override
  String get washDueNone => 'فی الحال کوئی گاڑی دھلائی کے لیے واجب نہیں ہے۔';

  @override
  String get washDueToday => 'آج واجب ہے';

  @override
  String washDueOverdue(int days) {
    return '$days دن سے تاخیر';
  }

  @override
  String get washDueLoadErrorMessage =>
      'اس وقت واجب الادا فہرست چیک نہیں کی جا سکی۔';

  @override
  String get washAssetLabel => 'اثاثہ';

  @override
  String get washAssetHint => 'اثاثے کا نمبر ٹائپ کریں یا اسکین کریں';

  @override
  String washMasterFleetNumber(String fleetNo) {
    return 'فلیٹ $fleetNo';
  }

  @override
  String get washSiteLabel => 'سائٹ';

  @override
  String get washSiteHint => 'گاڑی کہاں دھوئی جا رہی ہے';

  @override
  String get washSiteHelp =>
      'یہ فلیٹ ریکارڈ سے خود بخود بھر دیا جاتا ہے۔ اگر یہ دھلائی کسی مختلف سائٹ پر ہوئی ہے تو اسے تبدیل کریں۔';

  @override
  String get washDateLabel => 'تاریخ';

  @override
  String washDateTodayLine(String date) {
    return 'آج · $date';
  }

  @override
  String get washTypeLabel => 'دھلائی کی قسم';

  @override
  String get washTypeExterior => 'بیرونی';

  @override
  String get washTypeInterior => 'اندرونی';

  @override
  String get washTypeFull => 'مکمل';

  @override
  String get washTypeEngineBay => 'انجن بے';

  @override
  String get washTypeUndercarriage => 'نچلا حصہ';

  @override
  String get washTypeSteam => 'بھاپ سے';

  @override
  String get washTypeWaterless => 'بغیر پانی کے';

  @override
  String get washStatusLabel => 'حیثیت';

  @override
  String get washPhotosLabel => 'تصاویر';

  @override
  String get washAddPhoto => 'تصویر شامل کریں';

  @override
  String get washPhotoCamera => 'کیمرہ';

  @override
  String get washPhotoGallery => 'گیلری';

  @override
  String get washDetailsLabel => 'تفصیلات';

  @override
  String get washOperatorLabel => 'آپریٹر کا نام';

  @override
  String get washOperatorHint => 'گاڑی کس نے دھوئی';

  @override
  String get washNotesLabel => 'نوٹس';

  @override
  String get washNotesHint => 'کچھ بھی جو درج کرنے کے قابل ہو';

  @override
  String get washTypeRequiredTitle => 'دھلائی کی قسم درکار ہے';

  @override
  String get washTypeRequiredMessage =>
      'محفوظ کرنے سے پہلے دھلائی کی قسم منتخب کریں۔';

  @override
  String get washAssetRequiredTitle => 'اثاثہ درکار ہے';

  @override
  String get washAssetRequiredMessage => 'محفوظ کرنے سے پہلے اثاثہ درج کریں۔';

  @override
  String get washSaveAction => 'دھلائی محفوظ کریں';

  @override
  String get washSavedMessage =>
      'دھلائی درج ہو گئی۔ یہ خودکار طور پر مطابقت پذیر ہو جائے گی۔';

  @override
  String get washSaveFailedTitle => 'دھلائی محفوظ نہیں ہو سکی';

  @override
  String get washTryAgainFallback => 'کچھ غلط ہو گیا۔ دوبارہ کوشش کریں۔';

  @override
  String get washRecentTitle => 'حالیہ دھلائیاں';

  @override
  String get washRecentEmptyMessage => 'ابھی تک کوئی دھلائی درج نہیں کی گئی۔';

  @override
  String get washRecentLoadErrorMessage => 'حالیہ دھلائیاں لوڈ نہیں ہو سکیں۔';

  @override
  String get homeNavTitle => 'ہوم';

  @override
  String get homeGreeting => 'خوش آمدید';

  @override
  String get homeGoodMorning => 'صبح بخیر،';

  @override
  String get homeGoodAfternoon => 'دوپہر بخیر،';

  @override
  String get homeGoodEvening => 'شام بخیر،';

  @override
  String get homeFallbackUser => 'ٹیم ممبر';

  @override
  String get homeSearchAssetsHint => 'اثاثہ، ٹائر یا کام تلاش کریں...';

  @override
  String get homeAttentionRequired => 'توجہ درکار';

  @override
  String get homeViewAll => 'سب دیکھیں';

  @override
  String get homeApprovalsMetric => 'منظوریاں';

  @override
  String get homeOverdueMetric => 'تاخیر شدہ';

  @override
  String get homeCriticalMetric => 'سنگین';

  @override
  String get homeTyreIssueDetected => 'ٹائر کا مسئلہ ملا';

  @override
  String get homeNoCriticalIssueTitle => 'کوئی سنگین ٹائر مسئلہ نہیں';

  @override
  String get homeNoCriticalIssueMessage =>
      'کوئی فعال سنگین ٹائر الرٹ نہیں ملا۔';

  @override
  String get homeReviewAction => 'جائزہ';

  @override
  String get homeMyWork => 'میرا کام';

  @override
  String get homeQuickActions => 'فوری اقدامات';

  @override
  String get homeInspectAction => 'معائنہ';

  @override
  String get homeAssetAction => 'اثاثہ';

  @override
  String get homeReportIssueAction => 'مسئلہ رپورٹ کریں';

  @override
  String get homeOpenAction => 'کھولیں';

  @override
  String get homeNoUrgentWorkTitle => 'کوئی فوری کام نہیں';

  @override
  String get homeNoUrgentWorkMessage =>
      'کوئی تاخیر شدہ یا اعلیٰ ترجیحی کام تفویض نہیں ہے۔';

  @override
  String get homeMoreAction => 'مزید';

  @override
  String get homeAlertsAction => 'الرٹس';

  @override
  String get homeMenuTooltip => 'خدمات کھولیں';

  @override
  String get homeMenuButton => 'مینو';

  @override
  String get homeServicesTitle => 'تمام خدمات';

  @override
  String get homeServicesSearchHint => 'خدمات تلاش کریں';

  @override
  String get homeServicesClearSearch => 'تلاش صاف کریں';

  @override
  String get homeServicesEmpty => 'کوئی خدمت مماثل نہیں';

  @override
  String get homeServicesSectionField => 'فیلڈ کا کام';

  @override
  String get homeServicesSectionFleet => 'بیڑا';

  @override
  String get homeServicesSectionMaintenance => 'مرمت اور ورکشاپ';

  @override
  String get homeServicesSectionManagement => 'انتظامیہ';

  @override
  String get homeServicesSectionApprovals => 'منظوریاں';

  @override
  String get homeNotificationsTooltip => 'ٹائر الرٹس کھولیں';

  @override
  String get homeSiteSelectorTooltip => 'موجودہ سائٹ دیکھیں';

  @override
  String get homeReportIssueSheetTitle => 'مسئلہ رپورٹ کریں';

  @override
  String get homeReportAccidentAction => 'حادثہ رپورٹ کریں';

  @override
  String get homeFieldSectionHeading => 'میدانی کام';

  @override
  String get homeFleetSectionHeading => 'فلیٹ';

  @override
  String get homeMaintenanceSectionHeading => 'دیکھ بھال';

  @override
  String get homeSyncStatLabel => 'مطابقت زیر التوا';

  @override
  String get homeSiteStatLabel => 'سائٹ';

  @override
  String get homeSiteStatUnavailable => 'کوئی سائٹ درج نہیں';

  @override
  String get homeSiteAllSites => 'تمام سائٹس';

  @override
  String get homeAccessLoadFailedTitle => 'آپ کی رسائی لوڈ نہیں ہو سکی';

  @override
  String get homeAccessLoadFailedBody =>
      'لوڈ ہونے تک کچھ حصے چھپے رہ سکتے ہیں۔ دوبارہ کوشش کے لیے ٹیپ کریں۔';

  @override
  String get homeFleetSizeStatLabel => 'فلیٹ کا حجم';

  @override
  String get homeStatLoadingCaption => 'جانچا جا رہا ہے';

  @override
  String get homeStatUnavailableCaption => 'جانچ نہیں ہو سکی';

  @override
  String get homeRoleCopyCatalog =>
      'meterTitle=آج کا میٹر درج کریں~meterNotLogged=آج درج نہیں ہوا~meterLogged=%time% درج ہوا~problemTitle=مسئلہ یا خرابی رپورٹ کریں~problemHint=ورکشاپ کو بتائیں کیا خراب ہے~exceptionsTitle=آج کے استثنات~offRoad=سڑک سے باہر~openAccidents=کھلے حادثات~maintenanceOverdue=تاخیر شدہ مرمت~tyresAttention=توجہ طلب ٹائر~handoverTitle=آپ کے دستخط کے منتظر حوالگیاں~reportAccident=حادثہ رپورٹ کریں~approvalsTitle=آپ کی منتظر منظوریاں~approvalsSplit=%a% معائنے • %b% چیک لسٹیں~issueTitle=مسئلہ رپورٹ کریں~issueHint=کچھ خراب یا غیر محفوظ ہے~teamTitle=ٹیم ابھی~working=کام پر~waiting=انتظار میں~free=فارغ~teamNote=فارغ کا مطلب حاضری لگائی اور کام نہیں کر رہا۔ غیر حاضری نہیں گنی جا سکتی: حاضری درج نہیں ہوتی۔~assignTitle=کام سونپیں~assignHint=%count% کھلے جاب کارڈ جن پر کوئی مقرر نہیں~assignGap=جاب کارڈ کی فہرست کھلتی ہے۔ فون سے کام سونپنا ابھی دستیاب نہیں۔~myJobsTitle=میرے کام~myJobsCount=%count% کھلے~myJobsNone=کوئی کھلا کام نہیں~plantTitle=آج کے پلانٹ چیک~sheetsDue=%count% شیٹس واجب~allDone=آج سب مکمل~dailyTitle=ورکشاپ ڈیلی~dueToday=آج واجب~signTitle=دستخط کے لیے منظوریاں~signHint=%count% آپ کے دستخط کے منتظر~tyresDueTitle=تبدیلی کے لیے واجب ٹائر~myVehicle=میری گاڑی~noVehicle=ابھی کوئی میٹر درج نہیں~wash=دھلائی درج کریں~washDays=آخری دھلائی %count% دن پہلے~washToday=آج دھلی~washNever=کوئی دھلائی درج نہیں~dailyChecklist=روزانہ چیک لسٹ~charges=میرے جرمانے اور چارجز~chargesHint=جرمانے، چارجز اور آپ کے دستخط~summary=روزانہ خلاصہ اور رپورٹس~alerts=الرٹس~plan=آج کا منصوبہ~planOpen=آج %count% کھلے~repair=مرمت کی درخواست~meter=میٹر لاگ~inspectionsDue=آج کے واجب معائنے~checklistsToSign=دستخط کے لیے چیک لسٹیں~waitingParts=پرزوں کے انتظار میں~blocked=30 منٹ سے زیادہ رکا ہوا~requestParts=پرزے منگوائیں~recent=حالیہ معائنے~reorder=دوبارہ آرڈر کے لیے اسٹاک~sync=ہم آہنگی باقی~more=مزید~open=کھولیں';

  @override
  String get homeNoQuickActionsMessage =>
      'ابھی آپ کے لیے یہاں کچھ دستیاب نہیں ہے۔ اگر آپ کو کسی فیچر تک رسائی درکار ہو تو اپنے منتظم سے رابطہ کریں۔';

  @override
  String get workOrdersNavTitle => 'ورک آرڈرز';

  @override
  String workOrdersActiveCount(int count) {
    return '$count فعال';
  }

  @override
  String get workOrdersFilterActive => 'فعال';

  @override
  String get workOrdersFilterAll => 'تمام';

  @override
  String get workOrdersEmptyTitle => 'کوئی ورک آرڈر نہیں';

  @override
  String get workOrdersEmptyMessage =>
      'اس فلیٹ کے لیے درج کیے گئے ورک آرڈرز یہاں دکھائی دیں گے۔';

  @override
  String get workOrdersLoadErrorMessage => 'ورک آرڈرز ابھی لوڈ نہیں ہو سکے۔';

  @override
  String get workOrdersStatusOpenFallback => 'کھلا';

  @override
  String get workOrdersWorkTypeFallback => 'عمومی کام';

  @override
  String get workOrderNewTitle => 'نیا ورک آرڈر';

  @override
  String get workOrderAssetLabel => 'اثاثہ';

  @override
  String get workOrderAssetHint => 'مثال: TM514';

  @override
  String get workOrderAssetRequiredMessage =>
      'محفوظ کرنے سے پہلے اثاثہ درج کریں۔';

  @override
  String get workOrderWorkTypeLabel => 'کام کی قسم';

  @override
  String get workOrderPriorityLabel => 'ترجیح';

  @override
  String get workOrderDescriptionLabel => 'تفصیلات';

  @override
  String get workOrderDescriptionHint => 'کوئی بھی قابلِ ذکر بات';

  @override
  String get workOrderCreateAction => 'ورک آرڈر بنائیں';

  @override
  String get workOrderSavedMessage =>
      'ورک آرڈر درج ہو گیا۔ یہ خودکار طور پر مطابقت پذیر ہو جائے گا۔';

  @override
  String get workOrderSaveFailedMessage =>
      'محفوظ نہیں ہو سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get workOrderWorkspaceLoadingMessage =>
      'آپ کا ورک اسپیس ابھی لوڈ ہو رہا ہے۔ تھوڑی دیر بعد دوبارہ کوشش کریں۔';

  @override
  String get workOrderWorkTypeTyreChange => 'ٹائر تبدیلی';

  @override
  String get workOrderWorkTypeRepair => 'مرمت';

  @override
  String get workOrderWorkTypeRotation => 'گردش';

  @override
  String get workOrderWorkTypeAlignment => 'الائنمنٹ';

  @override
  String get workOrderWorkTypeInspection => 'معائنہ';

  @override
  String get workOrderWorkTypeOther => 'دیگر';

  @override
  String get workOrderPriorityLow => 'کم';

  @override
  String get workOrderPriorityMedium => 'درمیانی';

  @override
  String get workOrderPriorityHigh => 'زیادہ';

  @override
  String get workOrderPriorityCritical => 'نازک';

  @override
  String get workOrderAdvanceToInProgress => 'جاری ہے';

  @override
  String get workOrderAdvanceToCompleted => 'مکمل';

  @override
  String get workOrderMarkComplete => 'مکمل نشان زد کریں';

  @override
  String get workOrderStatusQueuedMessage =>
      'حالت کی تازہ کاری محفوظ ہو گئی۔ یہ خودکار طور پر مطابقت پذیر ہو جائے گی۔';

  @override
  String get workOrderDetailTitle => 'ورک آرڈر';

  @override
  String get workOrderNotFoundTitle => 'ورک آرڈر نہیں ملا';

  @override
  String get workOrderNotFoundMessage =>
      'یہ ورک آرڈر نہیں مل سکا، یا اب آپ کو اس تک رسائی حاصل نہیں ہے۔';

  @override
  String get workOrderLoadErrorMessage => 'یہ ورک آرڈر ابھی لوڈ نہیں ہو سکا۔';

  @override
  String get workOrderFieldWorkOrderNo => 'ورک آرڈر نمبر';

  @override
  String get workOrderFieldWorkType => 'کام کی قسم';

  @override
  String get workOrderFieldSite => 'سائٹ';

  @override
  String get workOrderFieldCountry => 'ملک';

  @override
  String get workOrderFieldOpened => 'کھلنے کی تاریخ';

  @override
  String get workOrderFieldStarted => 'شروع ہونے کی تاریخ';

  @override
  String get workOrderFieldCompleted => 'مکمل ہونے کی تاریخ';

  @override
  String get workOrderFieldDescription => 'تفصیل';

  @override
  String get tyreReplaceNavTitle => 'ٹائر کی تبدیلی';

  @override
  String get tyreReplaceWorkspaceLoadingMessage =>
      'آپ کا ورک اسپیس ابھی لوڈ ہو رہا ہے۔ براہ کرم تھوڑی دیر بعد دوبارہ کوشش کریں۔';

  @override
  String get tyreReplaceAssetLabel => 'اثاثہ';

  @override
  String get tyreReplaceAssetHint => 'اثاثے کا نمبر ٹائپ کریں یا اسکین کریں';

  @override
  String tyreReplaceMasterFleetNumber(String fleetNo) {
    return 'فلیٹ $fleetNo';
  }

  @override
  String get tyreReplaceSiteLabel => 'سائٹ';

  @override
  String get tyreReplaceSiteHint => 'ٹائر کہاں تبدیل کیا گیا';

  @override
  String get tyreReplaceSiteHelp =>
      'یہ فلیٹ ریکارڈ سے خود بخود بھر دیا جاتا ہے۔ اگر یہ تبدیلی کسی مختلف سائٹ پر ہوئی ہے تو اسے تبدیل کریں۔';

  @override
  String get tyreReplacePositionLabel => 'پوزیشن';

  @override
  String get tyreReplacePositionHint =>
      'اس گاڑی کے لیے کوئی پوزیشن منتخب کریں، یا نیچے اپنی پوزیشن ٹائپ کریں۔';

  @override
  String get tyreReplacePositionInputLabel => 'پوزیشن کوڈ';

  @override
  String get tyreReplaceBrandLabel => 'برانڈ';

  @override
  String get tyreReplaceBrandHint => 'اختیاری';

  @override
  String get tyreReplaceSizeLabel => 'سائز';

  @override
  String get tyreReplaceSizeHint => 'مثال کے طور پر: 315/80R22.5';

  @override
  String get tyreReplaceSerialLabel => 'سیریل نمبر';

  @override
  String get tyreReplaceSerialHint => 'اختیاری';

  @override
  String get tyreReplaceCostLabel => 'لاگت';

  @override
  String get tyreReplaceCostHint => 'اختیاری';

  @override
  String get tyreReplaceOdometerLabel => 'اوڈومیٹر (کلومیٹر)';

  @override
  String get tyreReplaceOdometerHint => 'اختیاری';

  @override
  String get tyreReplaceTreadLabel => 'ٹریڈ کی گہرائی (ملی میٹر)';

  @override
  String get tyreReplaceTreadHint => 'اختیاری';

  @override
  String get tyreReplaceReasonLabel => 'ہٹانے کی وجہ';

  @override
  String get tyreReplaceReasonHint => 'اختیاری - پرانا ٹائر کیوں اتارا گیا';

  @override
  String get tyreReplacePhotosLabel => 'تصاویر';

  @override
  String get tyreReplaceAddPhoto => 'تصویر شامل کریں';

  @override
  String get tyreReplacePhotoCamera => 'کیمرہ';

  @override
  String get tyreReplacePhotoGallery => 'گیلری';

  @override
  String get tyreReplaceSaveAction => 'ٹائر کی تبدیلی محفوظ کریں';

  @override
  String get tyreReplaceAssetRequiredTitle => 'اثاثہ درکار ہے';

  @override
  String get tyreReplaceAssetRequiredMessage =>
      'محفوظ کرنے سے پہلے اثاثہ درج کریں۔';

  @override
  String get tyreReplacePositionRequiredTitle => 'پوزیشن درکار ہے';

  @override
  String get tyreReplacePositionRequiredMessage =>
      'محفوظ کرنے سے پہلے پوزیشن منتخب کریں یا ٹائپ کریں۔';

  @override
  String get tyreReplaceSavedTitle => 'ٹائر کی تبدیلی محفوظ ہو گئی';

  @override
  String get tyreReplaceSavedMessage =>
      'یہ خودکار طور پر مطابقت پذیر ہو جائے گی۔';

  @override
  String get tyreReplaceAddAnotherAction => 'مزید شامل کریں';

  @override
  String get tyreReplaceDoneAction => 'ہو گیا';

  @override
  String get tyreReplaceSaveFailedTitle => 'ٹائر کی تبدیلی محفوظ نہیں ہو سکی';

  @override
  String get tyreReplaceTryAgainFallback => 'کچھ غلط ہو گیا۔ دوبارہ کوشش کریں۔';

  @override
  String get tyreDiagramModeLayout => 'لے آؤٹ ویو';

  @override
  String get tyreDiagramModeList => 'فہرست ویو';

  @override
  String get tyreDiagramStatTotal => 'کل ٹائر';

  @override
  String get tyreDiagramStatOk => 'اچھا';

  @override
  String get tyreDiagramStatMonitor => 'نگرانی درکار';

  @override
  String get tyreDiagramStatCritical => 'نازک';

  @override
  String tyreDiagramStatUnrecordedCaption(int count) {
    return '$count ابھی تک ریکارڈ نہیں ہوئے';
  }

  @override
  String tyreDiagramListPressureValue(String value) {
    return '$value پی ایس آئی';
  }

  @override
  String tyreDiagramListTreadValue(String value) {
    return '$value ملی میٹر';
  }

  @override
  String get tyreDiagramListNotRecorded => 'ریکارڈ نہیں ہوا';

  @override
  String get tyreDiagramListEmptyTitle => 'ابھی تک کچھ ریکارڈ نہیں ہوا';

  @override
  String get tyreDiagramListEmptyMessage =>
      'لے آؤٹ ویو پر جائیں اور حالت ریکارڈ کرنے کے لیے ٹائر پر ٹیپ کریں۔';

  @override
  String get tyreDetailTitle => 'ٹائر کی تفصیل';

  @override
  String get tyreDetailStatTread => 'ٹریڈ کی گہرائی';

  @override
  String get tyreDetailStatPressure => 'دباؤ';

  @override
  String get tyreDetailStatTemperature => 'درجہ حرارت';

  @override
  String get tyreDetailFieldNotRecorded => 'ریکارڈ نہیں ہوا';

  @override
  String get tyreDetailNotRecordedCaption => 'اس معائنے میں ریکارڈ نہیں ہوا';

  @override
  String get tyreDetailSectionOverview => 'جائزہ';

  @override
  String get tyreDetailSectionAdditionalInfo => 'اضافی معلومات';

  @override
  String get tyreDetailBrandLabel => 'برانڈ / پیٹرن';

  @override
  String get tyreDetailSizeLabel => 'سائز';

  @override
  String get tyreDetailInstalledKmLabel => 'نصب شدہ';

  @override
  String get tyreDetailRunningKmLabel => 'چلائی گئی مسافت';

  @override
  String get tyreDetailAssetLabel => 'اثاثہ';

  @override
  String get tyreDetailSiteLabel => 'سائٹ';

  @override
  String get tyreDetailTakeActionButton => 'کارروائی کریں';

  @override
  String get tyreDetailAddDetailsButton => 'تفصیلات شامل کریں';

  @override
  String get tyreDetailEditDetailsButton => 'تفصیلات میں ترمیم کریں';

  @override
  String get tyreDetailRemainingKmLabel => 'باقی عمر';

  @override
  String get tyreDetailRemainingKmCaption => 'فلیٹ عمر کا تخمینہ';

  @override
  String get tyreDetailRemainingKmUnavailable =>
      'پیمائش شدہ عمر کا تخمینہ دستیاب نہیں';

  @override
  String get tyreDetailNoEvidenceMessage =>
      'اس ٹائر کے لیے ابھی تک کچھ ریکارڈ نہیں کیا گیا۔';

  @override
  String get takeActionTitle => 'کارروائی کریں';

  @override
  String get takeActionReplaceTyre => 'ٹائر تبدیل کریں';

  @override
  String get takeActionReplaceTyreSubtitle =>
      'اس پہیے پر لگائے گئے نئے ٹائر کا اندراج کریں';

  @override
  String get takeActionReportDefect => 'مرمت (پنکچر / نقصان)';

  @override
  String get takeActionReportDefectSubtitle =>
      'اس ٹائر کے لیے مرمت کا کام درج کریں';

  @override
  String get takeActionAdjustReading => 'ریڈنگ درست کریں';

  @override
  String get takeActionAdjustReadingSubtitle =>
      'دباؤ، ٹریڈ کی گہرائی یا حالت کو اپ ڈیٹ کریں';

  @override
  String get takeActionAdjustReadingUnavailableCaption =>
      'صرف اس معائنے کو مکمل کرتے وقت دستیاب ہے';

  @override
  String get takeActionRotateTyre => 'ٹائر گھمائیں';

  @override
  String get takeActionRemoveTyre => 'ٹائر ہٹائیں';

  @override
  String get takeActionSendToRetread => 'ری ٹریڈ کے لیے بھیجیں';

  @override
  String get takeActionMarkAsSpare => 'اسپیئر کے طور پر نشان زد کریں';

  @override
  String get takeActionComingSoonCaption =>
      'یہ سہولت ابھی اس ورژن میں دستیاب نہیں ہے';

  @override
  String get reportDefectTitle => 'خرابی کی اطلاع دیں';

  @override
  String get reportDefectTitleFieldLabel => 'عنوان';

  @override
  String get reportDefectTitleFieldHint => 'مثلاً: پچھلے بیرونی ٹائر میں پنکچر';

  @override
  String get reportDefectDescriptionLabel => 'تفصیل';

  @override
  String get reportDefectDescriptionHint => 'اس ٹائر میں کیا خرابی ہے؟';

  @override
  String get reportDefectDamageReasonLabel => 'نقصان کی وجہ';

  @override
  String get reportDefectDamageReasonHint => 'اختیاری';

  @override
  String get reportDefectPriorityLabel => 'ترجیح';

  @override
  String get reportDefectSubmitAction => 'مرمت کی درخواست جمع کروائیں';

  @override
  String get reportDefectTitleRequiredTitle => 'عنوان درکار ہے';

  @override
  String get reportDefectTitleRequiredMessage =>
      'محفوظ کرنے سے پہلے مختصر عنوان شامل کریں۔';

  @override
  String get reportDefectSavedTitle => 'مرمت کی درخواست محفوظ ہو گئی';

  @override
  String get reportDefectSavedMessage =>
      'یہ خودکار طور پر مطابقت پذیر ہو جائے گی۔';

  @override
  String get reportDefectSaveFailedTitle => 'مرمت کی درخواست محفوظ نہیں ہو سکی';

  @override
  String get damageReasonPuncture => 'پنکچر';

  @override
  String get damageReasonSidewall => 'سائیڈ وال کو نقصان';

  @override
  String get damageReasonTreadWear => 'ٹریڈ کی گھساوٹ';

  @override
  String get damageReasonBlowout => 'پھٹ جانا';

  @override
  String get damageReasonImpact => 'ٹکراؤ سے نقصان';

  @override
  String get damageReasonOther => 'دیگر';

  @override
  String get globalSearchTitle => 'تلاش';

  @override
  String get globalSearchSubtitle =>
      'اثاثہ، ٹائر، ورک آرڈر یا معائنہ تلاش کریں';

  @override
  String get globalSearchPlaceholder =>
      'اثاثہ، رجسٹریشن، چیسس، فلیٹ نمبر، سیریل، ورک آرڈر...';

  @override
  String get globalSearchHelp =>
      'اثاثہ نمبر، رجسٹریشن، چیسس نمبر، فلیٹ نمبر، ٹائر سیریل، ورک آرڈر نمبر یا معائنے کے حوالہ نمبر سے میچ کرتا ہے۔';

  @override
  String get globalSearchSearching => 'تلاش کیا جا رہا ہے...';

  @override
  String get globalSearchIdleTitle => 'اپنے پورے فلیٹ میں تلاش کریں';

  @override
  String get globalSearchIdleMessage =>
      'اثاثہ نمبر، رجسٹریشن، چیسس نمبر، فلیٹ نمبر، ٹائر سیریل، ورک آرڈر نمبر یا معائنے کا حوالہ نمبر لکھیں تاکہ ایک ساتھ سب کچھ تلاش ہو سکے۔';

  @override
  String get globalSearchEmptyTitle => 'کوئی نتیجہ نہیں ملا';

  @override
  String get globalSearchEmptyMessage =>
      'یہ لفظ اثاثوں، ٹائروں، ورک آرڈرز یا معائنوں میں سے کسی سے میچ نہیں ہوا۔ ہجے چیک کر کے دوبارہ کوشش کریں۔';

  @override
  String get globalSearchRecentSectionTitle => 'حالیہ تلاشیں';

  @override
  String globalSearchResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نتائج',
      one: '1 نتیجہ',
      zero: 'کوئی نتیجہ نہیں',
    );
    return '$_temp0';
  }

  @override
  String get globalSearchSectionAssets => 'اثاثے';

  @override
  String get globalSearchSectionTyres => 'ٹائر';

  @override
  String get globalSearchSectionWorkOrders => 'ورک آرڈرز';

  @override
  String get globalSearchSectionInspections => 'معائنے';

  @override
  String get globalSearchSourceFailedNotice =>
      'کچھ نتائج ابھی چیک نہیں ہو سکے۔ ریفریش کرنے کے لیے نیچے کھینچیں یا دوبارہ کوشش کریں۔';

  @override
  String get loginAppSubtitle => 'انسپکٹر ایپ';

  @override
  String get loginTagline => 'فلیٹ · ورکشاپ · معائنے · ٹائر · حفاظت';

  @override
  String get loginCardTitle => 'سائن ان کریں';

  @override
  String get loginCardSubtitle =>
      'اپنا ای میل، صارف نام یا ملازم نمبر استعمال کریں';

  @override
  String get loginIdentifierLabel => 'ای میل یا ملازم نمبر';

  @override
  String get loginIdentifierPlaceholder => 'ای میل، نام یا نمبر درج کریں';

  @override
  String get loginPasswordLabel => 'پاس ورڈ';

  @override
  String get loginPasswordPlaceholder => 'پاس ورڈ درج کریں';

  @override
  String get loginShowPassword => 'پاس ورڈ دکھائیں';

  @override
  String get loginHidePassword => 'پاس ورڈ چھپائیں';

  @override
  String get loginErrorRequired => 'براہ کرم لاگ ان اور پاس ورڈ درج کریں۔';

  @override
  String loginErrorLocked(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other:
          'بہت زیادہ ناکام کوششیں۔ براہ کرم $minutes منٹ بعد دوبارہ کوشش کریں۔',
      one: 'بہت زیادہ ناکام کوششیں۔ براہ کرم 1 منٹ بعد دوبارہ کوشش کریں۔',
    );
    return '$_temp0';
  }

  @override
  String get loginOperationsTitle => 'ہر PMV اثاثے کے لیے ایک پلیٹ فارم';

  @override
  String get loginWelcomeTitle => 'دوبارہ خوش آمدید';

  @override
  String get loginWelcomeSubtitle =>
      'اپنے تفویض کردہ فلیٹ، ورکشاپ اور فیلڈ کاموں تک رسائی حاصل کریں';

  @override
  String get loginSelectCountryTitle => 'اپنا ملک منتخب کریں';

  @override
  String get loginSelectCountrySubtitle =>
      'اپنی تفویض کردہ کارروائیوں کے لیے ملک منتخب کریں۔';

  @override
  String get loginChangeCountryAction => 'ملک تبدیل کریں';

  @override
  String get loginCountrySaudiArabia => 'سعودی عرب';

  @override
  String get loginCountryUnitedArabEmirates => 'متحدہ عرب امارات';

  @override
  String get loginCountryEgypt => 'مصر';

  @override
  String get loginCountrySelectorSemantics => 'ملک کا انتخاب';

  @override
  String loginSelectedCountrySemantics(String country) {
    return 'منتخب ملک: $country';
  }

  @override
  String get loginScopeFleetAssets => 'فلیٹ اور اثاثے';

  @override
  String get loginScopeInspectionsChecklists => 'معائنے اور چیک لسٹس';

  @override
  String get loginScopeMaintenanceWorkshop => 'دیکھ بھال اور ورکشاپ';

  @override
  String get loginSecurityCopyCatalog =>
      'secure=محفوظ کمپنی ورک اسپیس · %country%~forgot=پاس ورڈ بھول گئے؟~access=رسائی چاہیے؟ اپنے منتظم سے رابطہ کریں~or=یا~biometric=ڈیوائس بایومیٹرکس استعمال کریں~authorized=اپنی کمپنی کے دیے ہوئے اکاؤنٹ سے سائن ان کریں~audited=سرگرمی کا آڈٹ کیا جاتا ہے~version=ورژن %version%~biometricReason=Tyre Pulse میں سائن ان کے لیے اپنی شناخت کی تصدیق کریں~biometricUnavailable=ڈیوائس بایومیٹرکس دستیاب یا رجسٹرڈ نہیں ہیں۔~biometricLocked=ڈیوائس بایومیٹرکس عارضی طور پر مقفل ہیں۔ اپنا پاس ورڈ استعمال کریں۔~biometricFailed=ڈیوائس کی تصدیق مکمل نہیں ہو سکی۔~credentialsRequired=ڈیوائس بایومیٹرکس استعمال کرنے سے پہلے ای میل یا ملازم نمبر اور پاس ورڈ درج کریں۔~helpTitle=سائن ان مدد~forgotHelp=پاس ورڈ ری سیٹ Tyre Pulse منتظم سنبھالتا ہے۔ رسائی بحال کرنے کے لیے منتظم سے رابطہ کریں۔~accessHelp=Tyre Pulse منتظم موبائل رسائی اور اکاؤنٹ کی منظوری سنبھالتا ہے۔';

  @override
  String get profileNavTitle => 'پروفائل';

  @override
  String get profileRoleLabel => 'کردار';

  @override
  String get profileSuperAdminBadge => 'پلیٹ فارم ایڈمنسٹریٹر';

  @override
  String get accidentReportCaptureSubtitle => 'نجی ثبوت کیپچر';

  @override
  String get accidentSubmitUnavailable =>
      'جمع کرانا اس وقت تک دستیاب نہیں جب تک محفوظ سنک پائپ لائن ہر نجی ثبوت تصویر کو حادثہ ریکارڈ سے پہلے اپلوڈ کرنے کی ضمانت نہ دے۔ لی گئی تصاویر اس آلے پر رہیں گی۔';

  @override
  String get accidentOverviewAppBarTitle => 'حادثہ';

  @override
  String get accidentCaseAppBarTitle => 'کیس کی تفصیلات';

  @override
  String get accidentViewCaseDetailsAction => 'کیس کی تفصیلات دیکھیں';

  @override
  String get accidentUpdateCaseAction => 'کیس اپ ڈیٹ کریں';

  @override
  String get accidentReportedOnLabel => 'رپورٹ کی تاریخ';

  @override
  String get accidentProgressSection => 'پیش رفت';

  @override
  String get accidentDueDateLabel => 'مقررہ تاریخ';

  @override
  String get accidentCaseInfoSection => 'کیس کی معلومات';

  @override
  String get accidentCaseAssetLabel => 'اثاثہ';

  @override
  String get accidentCaseLocationLabel => 'مقام';

  @override
  String get accidentCaseReportedByLabel => 'رپورٹ کرنے والا';

  @override
  String get tasksCopyCatalog =>
      'title=میرا کام~today=آج~assignedTab=تفویض شدہ~dueToday=آج واجب~inProgress=جاری~completed=مکمل~urgent=فوری~upcoming=آنے والا~open=کھلے~emptyTitle=کوئی کام نہیں~emptyMessage=اس منظر سے کوئی کام مطابقت نہیں رکھتا۔~loadError=میرا کام ابھی لوڈ نہیں ہو سکا۔~due=مقررہ تاریخ~assigned=تفویض شدہ~unassigned=غیر تفویض شدہ~normal=عام~overdue=تاخیر شدہ~details=کام کی تفصیل~description=تفصیل~site=سائٹ~asset=اثاثہ~priority=ترجیح~status=حالت~view=دیکھیں~reportIssue=مسئلہ رپورٹ کریں~retry=دوبارہ کوشش~wfTitle=کمپنی کے تفویض کردہ کام~wfLoadError=تفویض کردہ کام لوڈ نہیں ہو سکا۔~wfEmpty=کمپنی کا کوئی تفویض کردہ کام درج نہیں ہے۔~wfOffline=آف لائن محفوظ کردہ کام۔ حیثیت تبدیل کرنے کے لیے انٹرنیٹ ضروری ہے۔~wfSiteUnspecified=سائٹ نامعلوم~wfAcknowledge=وصولی کی تصدیق~wfStart=شروع کریں~wfSubmit=جمع کریں~wfRefresh=تازہ کریں~wfRejected=سرور نے یہ تبدیلی قبول نہیں کی۔ ممکن ہے کام آگے بڑھ چکا ہو یا بند ہو گیا ہو۔ موجودہ حیثیت دیکھنے کے لیے تازہ کریں۔~wfConflict=یہ کام تبدیل ہو گیا ہے یا اب آپ کے نام نہیں رہا۔ تازہ کر کے دوبارہ کوشش کریں۔~wfDenied=آپ کو اس کام کو تبدیل کرنے کی اجازت نہیں ہے۔~wfNetwork=کنکشن نہیں ہے۔ تبدیلی نہیں بھیجی گئی۔ انٹرنیٹ آنے پر دوبارہ کوشش کریں۔~wfS_assigned=تفویض شدہ~wfS_acknowledged=تصدیق شدہ~wfS_in_progress=جاری~wfS_blocked=رکا ہوا~wfS_submitted=جمع شدہ~wfS_verified=منظور شدہ~wfS_cancelled=منسوخ~wfP_low=کم~wfP_normal=عام~wfP_high=زیادہ~wfP_critical=فوری';

  @override
  String get alertsCopyCatalog =>
      'title=ٹائر الرٹس~all=تمام~critical=سنگین~warnings=انتباہات~info=معلومات~flagged=نشان زدہ~criticalCount=سنگین~emptyTitle=کوئی فعال الرٹ نہیں~emptyFilter=اس فلٹر سے کوئی الرٹ نہیں ملا۔~loadError=الرٹس لوڈ نہیں ہو سکے۔ دوبارہ کوشش کے لیے نیچے کھینچیں۔~unknownAsset=نامعلوم اثاثہ~pressureLow=ٹائر کا دباؤ کم ہے~treadLow=ٹریڈ کی گہرائی کم ہے~position=پوزیشن~serial=سیریل~tread=ٹریڈ~retry=دوبارہ کوشش~acknowledge=تسلیم کریں~ackTitle=الرٹ تسلیم کریں~ackBody=کیا اس الرٹ کو جائزہ شدہ نشان زد کریں؟ یہ فہرست سے ہٹا دیا جائے گا۔~ackFailed=تسلیم نہیں ہو سکا۔ دوبارہ کوشش کریں۔~cancel=منسوخ';

  @override
  String get alertsEmptyMessage =>
      'ٹائر کے دباؤ اور گہرائی کے الرٹس جاری ہوتے ہی یہاں نظر آئیں گے۔';

  @override
  String get notificationInboxCopyCatalog =>
      'title=اطلاعات~markAll=سب کو پڑھا ہوا کریں~fallbackTitle=اطلاع~emptyTitle=آپ تمام تازہ معلومات دیکھ چکے ہیں~emptyBody=ذمہ داریاں، منظوریوں اور عملی اپ ڈیٹس یہاں نظر آئیں گی۔~loadFailed=اطلاعات لوڈ نہیں ہو سکیں۔ دوبارہ کوشش کے لیے نیچے کھینچیں۔~markFailed=اس اطلاع کو پڑھا ہوا نہیں کیا جا سکا۔~markAllFailed=تمام اطلاعات کو پڑھا ہوا نہیں کیا جا سکا۔~justNow=ابھی~minutesAgo=%count% منٹ پہلے~hoursAgo=%count% گھنٹے پہلے~daysAgo=%count% دن پہلے~messageUnavailable=یہ پیغام اب دستیاب نہیں یا آپ کے اکاؤنٹ کو نہیں بھیجا گیا تھا۔';

  @override
  String get reportIssueCopyCatalog =>
      'title=مسئلہ رپورٹ کریں~problem=کیا خرابی ہے؟~problemHint=مسئلے کی مختصر وضاحت کریں~priority=ترجیح~low=کم~medium=درمیانی~high=زیادہ~critical=سنگین~site=سائٹ~siteHint=جہاں مسئلہ ملا~asset=اثاثہ~assetHint=اثاثہ نمبر~due=مقررہ مدت~noDate=کوئی تاریخ نہیں~threeDays=3 دن~oneWeek=1 ہفتہ~twoWeeks=2 ہفتے~details=تفصیل~detailsHint=علامات، درست مقام اور فوری کارروائی درج کریں~photos=ثبوت~optional=(اختیاری)~addPhoto=تصویر شامل کریں~camera=کیمرہ~gallery=گیلری سے~photoFailed=تصویر شامل نہیں ہو سکی۔~submit=مسئلہ جمع کریں~titleRequired=محفوظ کرنے سے پہلے خرابی درج کریں۔~workspaceUnavailable=آپ کی ورک اسپیس لوڈ ہو رہی ہے۔ کچھ دیر بعد دوبارہ کوشش کریں۔~savedTitle=مسئلہ محفوظ ہو گیا~savedBody=مسئلہ میرے کام میں شامل ہے اور خودکار طور پر سنک ہو گا۔~stay=یہیں رہیں~viewTasks=میرا کام دیکھیں~saveFailed=مسئلہ محفوظ نہیں ہو سکا۔ دوبارہ کوشش کریں۔~category=مسئلے کی قسم~mechanical=مکینیکل~electrical=برقی~hydraulic=ہائیڈرولک~tyre=ٹائر~body=باڈی~washing=دھلائی~safety=حفاظت~other=دیگر~operation=کیا اثاثہ محفوظ طریقے سے چل سکتا ہے؟~yes=ہاں~restricted=محدود~no=نہیں~restriction=آپریٹنگ پابندی~saveDraft=مسودہ محفوظ کریں~draftSaved=مسودہ محفوظ ہو گیا~createWorkOrder=سپروائزر کے جائزے کے بعد ورک آرڈر بنائیں~notifyTeam=فلیٹ سپروائزر اور ورکشاپ ٹیم کو اطلاع دی جائے گی';

  @override
  String get rcaCopyCatalog =>
      'title=بنیادی وجہ کا تجزیہ~records=ریکارڈز~newRecord=نیا تجزیہ~none=کوئی تجزیاتی ریکارڈ نہیں~noneBody=مکمل بنیادی وجہ کے ریکارڈ یہاں نظر آئیں گے۔~unknown=نامعلوم اثاثہ~asset=اثاثہ~serial=ٹائر سیریل~brand=برانڈ~site=سائٹ~km=خرابی کے وقت کلومیٹر~factors=معاون عوامل~rootCause=بنیادی وجہ~photos=ثبوت کی تصاویر~photo=تصویر~addPhoto=تصویر شامل کریں~camera=کیمرہ~gallery=گیلری~photoFailed=تصویر شامل نہیں ہو سکی۔~save=تجزیہ محفوظ کریں~missingCause=محفوظ کرنے سے پہلے بنیادی وجہ درج کریں۔~invalidKm=درست کلومیٹر ریڈنگ درج کریں۔~loadFailed=تجزیاتی ریکارڈ لوڈ نہیں ہو سکے۔~saveFailed=تجزیہ محفوظ نہیں ہو سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get pmCopyCatalog =>
      'title=دیکھ بھال کنٹرول سینٹر~subtitle=آج کے دیکھ بھال کے کام کو کنٹرول کریں~createWorkOrder=ورک آرڈر بنائیں~pmDue=پی ایم واجب~priorityQueue=ترجیحی کاموں کی قطار~viewAll=سب دیکھیں~allWorkOrders=تمام ورک آرڈرز دیکھیں~quickAccess=فوری رسائی~workOrders=ورک آرڈرز~workOrdersHint=بنائیں اور منظم کریں~pmSchedule=پی ایم شیڈول~pmScheduleHint=پی ایم کی منصوبہ بندی اور پیروی~inspections=معائنے~inspectionsHint=جانچیں اور رپورٹ کریں~parts=پرزے~partsHint=اسٹاک اور درخواستیں~tyres=ٹائر~tyresHint=ریکارڈ، گردش اور تبدیلی~overdue=تاخیر شدہ~dueSoon=جلد واجب~active=فعال منصوبے~due=اب واجب~all=تمام منصوبے~empty=دیکھ بھال کا کوئی منصوبہ نہیں~emptyDue=اگلے 14 دنوں میں کوئی احتیاطی دیکھ بھال واجب نہیں۔~emptyAll=کوئی فعال احتیاطی دیکھ بھال منصوبہ دستیاب نہیں۔~plan=دیکھ بھال منصوبہ~daysOverdue=دن تاخیر~daysLeft=دن باقی~noDate=واجب تاریخ نہیں~record=سروس ریکارڈ کریں~meter=میٹر ریڈنگ~performedBy=کام کرنے والا~workshop=ورکشاپ~partsCost=پرزوں کی قیمت~labourCost=مزدوری کی قیمت~outcome=نتیجہ~findings=مشاہدات~completed=مکمل~partial=جزوی مکمل~deferred=ملتوی~failed=ناکام~save=سروس محفوظ کریں~invalidNumber=درست عددی قدریں درج کریں۔~loadFailed=دیکھ بھال منصوبے لوڈ نہیں ہو سکے۔~saveFailed=سروس ریکارڈ محفوظ نہیں ہو سکا۔ دوبارہ کوشش کریں۔~openBreakdowns=کھلی خرابیاں~activeWorkOrders=فعال ورک آرڈرز~breakdown=خرابی~workOrder=ورک آرڈر~dueToday=آج واجب~since=سے~opened=کھولا گیا~queueEmpty=کسی چیز پر توجہ درکار نہیں~woLoadFailed=کھلے ورک آرڈرز لوڈ نہیں ہو سکے۔~retry=دوبارہ کوشش کریں~countFailed=یہ تعداد لوڈ نہیں ہو سکی۔ دوبارہ کوشش کے لیے ٹیپ کریں۔~saveMeterBelow=میٹر ریڈنگ آخری درج شدہ ریڈنگ سے کم ہے۔ اسے چیک کر کے دوبارہ کوشش کریں۔~saveNotAllowed=آپ کا اکاؤنٹ اس منصوبے پر سروس درج نہیں کر سکتا (منصوبے کے ورک اسپیس میں ایڈمن، مینیجر یا ڈائریکٹر کا کردار درکار ہے)۔';

  @override
  String get stockCountCopyCatalog =>
      'title=اسٹاک گنتی~items=اشیاء~reorder=دوبارہ آرڈر~notToday=آج نہیں گنا~search=تفصیل یا سائٹ تلاش کریں~all=تمام~low=کم اسٹاک~stale=آج نہیں گنا~empty=کوئی اسٹاک آئٹم نہیں~emptyBody=کوئی اسٹاک ریکارڈ ان فلٹرز سے میل نہیں کھاتا۔~count=گنتی~stockItem=اسٹاک آئٹم~physicalCount=اصل گنتی~reason=وجہ (اختیاری)~cancel=منسوخ~save=گنتی محفوظ کریں~invalid=صفر یا زیادہ گنتی درج کریں۔~offlineSaved=گنتی آف لائن محفوظ اور ہم وقت سازی کے لیے قطار میں ہے۔~saveFailed=اسٹاک گنتی محفوظ نہیں ہو سکی۔~loadFailed=اسٹاک ریکارڈ لوڈ نہیں ہو سکے۔~Critical=انتہائی کم~Low=کم~OK=درست~onHand=دستیاب~add=اسٹاک شامل کریں~addTitle=اسٹاک شامل کریں~size=ٹائر سائز~description=تفصیل (اختیاری)~site=مقام (سائٹ)~quantity=مقدار~minLevel=کم از کم سطح~criticalLevel=نازک سطح~sizeRequired=اس اسٹاک کے لیے ٹائر سائز درج کریں۔~siteRequired=اس اسٹاک کے لیے مقام درج کریں۔~addFailed=اسٹاک شامل نہیں ہو سکا۔ دوبارہ کوشش کریں۔~increase=اضافہ~decrease=کمی~myCounts=میری گنتیاں~transfers=منتقلیاں~needsApproval=گنتی کے فرق کے لیے منظوری درکار ہے۔ شیلف پر موجود مقدار درج کرنے کے لیے گنتی استعمال کریں؛ منظور کنندہ تبدیلی درج کرے گا۔~countNote=آپ کی گنتی جائزے کے لیے درج ہوتی ہے۔ اسٹاک بیلنس صرف تب بدلتا ہے جب منظور کنندہ فرق درج کرے۔~countRecorded=گنتی جائزے کے لیے درج ہو گئی۔~countSavedOnPhone=گنتی اس فون پر محفوظ ہو گئی۔ کنکشن بحال ہونے پر بھیجی جائے گی۔~countNoPlace=اس اسٹاک لائن کا کوئی اسٹور یا ملک نہیں، اس لیے گنتی درج نہیں ہو سکتی۔~countNeedsConnection=اس اسٹور میں پہلی گنتی کے لیے سیشن کھولنے کو کنکشن ضروری ہے۔~countRefused=گنتی قبول نہیں ہوئی:~matches=مطابق ہے~notMatch=مطابق نہیں~matchesRecorded=درج ہو گیا: شیلف سسٹم سے مطابق ہے۔~matchesSavedOnPhone=اس فون پر محفوظ ہو گیا: شیلف سسٹم سے مطابق ہے۔ کنکشن بحال ہونے پر بھیجا جائے گا۔~genuineQuestion=کیا پرزہ اصلی ہے؟~genuine=اصلی~notGenuine=اصلی نہیں~genuineNote=پرزے کے بارے میں نوٹ (اختیاری)~countedToday=آج گنا گیا~bin=خانہ~code=کوڈ~offlineShowingLast=آف لائن - آخری لوڈ شدہ ڈیٹا دکھایا جا رہا ہے~refreshFailedShowingLast=تازہ نہیں ہو سکا - آخری لوڈ شدہ ڈیٹا دکھایا جا رہا ہے~movementsOffline=آف لائن ہونے پر حرکات لوڈ نہیں ہو سکتیں۔ کنکشن بحال ہونے پر نظر آئیں گی۔~refreshing=تازہ ہو رہا ہے~aftermarket=متبادل~unchecked=جانچ نہیں ہوئی~countedItem=گنا گیا:~undo=واپس کریں~countUndone=گنتی ہٹا دی گئی۔ کچھ نہیں بھیجا گیا۔~undoTooLate=پہلے ہی بھیجا جا چکا ہے، اس لیے جائزے کے لیے رہے گا۔~markMatches=مطابق کے طور پر نشان لگائیں~searchCodes=آئٹم، ٹائر سائز، سیریل یا بارکوڈ تلاش کریں~clearSearch=تلاش صاف کریں~scanCode=بارکوڈ یا سیریل اسکین کریں~lookingUpCode=سیریل اور بارکوڈ تلاش ہو رہے ہیں...~codeLookupOffline=سیریل اور بارکوڈ تلاش کے لیے کنکشن ضروری ہے۔ صرف متن کے نتائج دکھائے جا رہے ہیں۔~noCodeMatch=کوئی اسٹاک لائن اس تلاش، سائز، سیریل یا بارکوڈ سے نہیں ملتی۔~addNote=نیا اسٹاک منظوری کے لیے درج ہوتا ہے۔ اسٹاک بیلنس صرف تب بدلتا ہے جب جائزہ لینے والا آئٹم کی شناخت کرے اور منظور کنندہ مقدار درج کرے۔~addRecorded=منظوری کے لیے درج ہو گیا۔ پہلے جائزہ لینے والا آئٹم کی شناخت کرے گا، پھر منظور کنندہ مقدار اسٹاک میں درج کرے گا۔~addSavedOnPhone=منظوری کے لیے اس فون پر محفوظ ہو گیا۔ کنکشن بحال ہونے پر بھیج دیا جائے گا۔~addNoCountry=اسٹاک شامل کرنے سے پہلے ایک ملک منتخب کریں؛ ہر اسٹور ایک ہی ملک کا ہوتا ہے۔~addRefused=نئی اسٹاک لائن قبول نہیں ہوئی:';

  @override
  String get storeItemCopyCatalog =>
      'title=اسٹور آئٹم~addPhoto=تصویر شامل کریں~camera=تصویر لیں~gallery=تصاویر سے منتخب کریں~noPhoto=ابھی کوئی تصویر نہیں~photoAdded=تصویر شامل ہو گئی۔ کمپنی میں سب اسے دیکھ سکتے ہیں۔~photoNeedsConnection=کنکشن درکار ہے۔ تصویر محفوظ نہیں ہوئی؛ آن لائن ہونے پر دوبارہ کوشش کریں۔~photoFailed=تصویر شامل نہیں ہو سکی۔~photoUnavailable=تصویر لوڈ نہیں ہو سکی~companySku=کمپنی کوڈ~itemCode=ای آر پی کوڈ~brand=برانڈ~noBrand=کوئی برانڈ درج نہیں~category=زمرہ~pendingApproval=منظوری کا انتظار~verified=تصدیق شدہ~notLinked=ابھی کمپنی کیٹلاگ میں نہیں~notLinkedBody=پارٹ نمبر، بارکوڈ اور تصاویر کمپنی کیٹلاگ کے ذریعے شیئر ہوتے ہیں۔ یہ آئٹم تجویز کریں، جائزہ لینے والا اسے جوڑ دے گا۔~propose=کیٹلاگ کے لیے تجویز کریں~proposeTitle=کمپنی کیٹلاگ کے لیے تجویز~proposeSent=جائزے کے لیے بھیج دیا گیا۔ جائزہ لینے والا اسے کیٹلاگ میں شامل کر کے یہ آئٹم جوڑ دے گا۔~description=تفصیل~whereItIs=یہ کہاں ہے~bin=خانہ~noBin=کوئی خانہ درج نہیں~total=کل~reserved=محفوظ~available=دستیاب~onHand=موجود~condition=حالت~partNumbers=پارٹ نمبر~noPartNumbers=ابھی کوئی پارٹ نمبر نہیں~addPartNumber=پارٹ نمبر شامل کریں~partNumber=پارٹ نمبر~manufacturer=بنانے والا (اختیاری)~partNumberSent=پارٹ نمبر منظوری کے لیے بھیج دیا گیا۔ منظوری کے بعد کمپنی میں سب اسے دیکھیں گے۔~barcodes=بارکوڈ اور دیگر نمبر~noBarcodes=ابھی کوئی بارکوڈ نہیں~addBarcode=بارکوڈ شامل کریں~barcode=بارکوڈ یا نمبر~numberType=قسم~typeBarcode=بارکوڈ~typeOem=او ای ایم پارٹ نمبر~typeAlternative=دوسرا نمبر~scan=اسکین~barcodeSent=منظوری کے لیے بھیج دیا گیا۔ جائزہ لینے والے کی منظوری کے بعد شامل ہو گا۔~setBrand=برانڈ درست کریں~brandSent=برانڈ کی تبدیلی منظوری کے لیے بھیج دی گئی۔~reason=وجہ~reasonRequired=مختصر وجہ لکھیں (کم از کم 3 حروف)۔~searchBrand=برانڈ تلاش کریں~newBrand=نیا برانڈ شامل کریں~newBrandName=نئے برانڈ کا نام~brandRequired=برانڈ منتخب کریں یا لکھیں۔~partNumberRequired=پارٹ نمبر لکھیں۔~valueRequired=نمبر لکھیں۔~descriptionRequired=تفصیل لکھیں۔~send=بھیجیں~cancel=منسوخ~needsConnection=کنکشن درکار ہے۔ کچھ نہیں بھیجا گیا؛ آن لائن ہونے پر دوبارہ کوشش کریں۔~failed=نہیں بھیجا گیا:~moveBin=دوسرے خانے میں منتقل کریں~pendingChanges=منظوری کا انتظار~recent=حالیہ حرکات~loadFailed=یہ آئٹم لوڈ نہیں ہو سکا۔~brandsFailed=برانڈ کی فہرست لوڈ نہیں ہو سکی۔ آپ پھر بھی نیا برانڈ لکھ سکتے ہیں۔~defaultReason=اسٹور سے شامل کیا گیا~unit=اکائی~levelsReceive=سطحیں اور اسٹاک کی وصولی~incoming=آرڈر پر اور راستے میں~incomingNone=کچھ آرڈر پر یا راستے میں نہیں ہے۔~incomingOffline=کنکشن نہیں ہے۔ کنکشن بحال ہونے پر آرڈر اور منتقلیاں دکھائی دیں گی۔~incomingFailed=آرڈر اور منتقلیاں لوڈ نہیں ہو سکیں۔~retry=دوبارہ کوشش کریں~onOrder=آرڈر پر~onTheWay=راستے میں~nextArrival=اگلی متوقع آمد~ordered=آرڈر کی تاریخ~expected=متوقع~overdue=تاخیر~noExpectedDate=کوئی متوقع تاریخ درج نہیں~dispatched=بھیجا گیا~noExpectedArrival=متوقع آمد درج نہیں~fromTo=%a سے %b~fitsVehicle=گاڑی پر لگتا ہے~neededAt=درکار مقام';

  @override
  String get calendarCopyCatalog =>
      'title=آج کا فیلڈ پلان~scheduled=مقررہ~overdue=تاخیر شدہ~today=آج واجب~week=اس ہفتے~later=بعد میں~inspection=معائنہ~maintenance=دیکھ بھال~task=اصلاحی کام~empty=کچھ مقرر نہیں~emptyBody=آنے والے معائنے، دیکھ بھال اور اصلاحی کام یہاں نظر آئیں گے۔~loadFailed=شیڈول لوڈ نہیں ہو سکا۔';

  @override
  String get managementCopyCatalog =>
      'overviewTitle=فلیٹ جائزہ~analyticsTitle=فلیٹ تجزیات~reportsTitle=مالی رپورٹ~reportsSubtitle=لاگت اور کارکردگی کا براہ راست خلاصہ~teamTitle=ٹیم~last=آخری~days=دن~days30=30 دن~days90=90 دن~year1=1 سال~allSites=تمام سائٹس~tyres=ٹائر~vehicles=گاڑیاں~critical=انتہائی اہم~openActions=کھلے اقدامات~highRisk=زیادہ خطرہ~inspections30=معائنے (پچھلے 30 دن)~tyreSpend=ٹائر خرچ~risk=خطرے کی تقسیم~sites=نمایاں سائٹس~brands=نمایاں برانڈز~analyticsFailed=تجزیات لوڈ نہیں ہو سکے۔~reportsFailed=رپورٹ ڈیٹا لوڈ نہیں ہو سکا۔~reportUnavailable=براہ راست رپورٹ دستیاب نہیں~reportUnavailableBody=مستند سرور خلاصہ دستیاب نہیں۔ کوئی اعداد وضع نہیں کیے گئے۔~retry=دوبارہ کوشش~generated=تیار شدہ~costPerformance=لاگت اور کارکردگی~fleet=فلیٹ~tyre_spend=ٹائر خرچ~accidents=حادثات~open_accidents=کھلے حادثات~claims_claimed=جمع دعوے~claims_recovered=وصول دعوے~inspections=معائنے~work_orders_open=کھلے ورک آرڈر~tyre_cost=ٹائر لاگت~maintenance_cost=دیکھ بھال لاگت~total_cost=کل لاگت~km=کلومیٹر~engine_hours=انجن گھنٹے~m3=پیداوار م3~cost_per_km=فی کلومیٹر لاگت~cost_per_hour=فی گھنٹہ لاگت~cost_per_m3=فی م3 لاگت~tyre_cpk=ٹائر سی پی کے~severity=حادثے کی شدت~accidents_by_site=سائٹ کے لحاظ سے حادثات~tyres_by_site=سائٹ کے لحاظ سے ٹائر~claim_status=دعویٰ حالت~members=ارکان~manage=ٹیم انتظام~active=فعال~pending=زیر التوا~teamSearch=نام، کردار یا سائٹ تلاش کریں~noMembers=کوئی رکن نہیں~trySearch=دوسری تلاش آزمائیں۔~teamFailed=ٹیم ڈائریکٹری لوڈ نہیں ہو سکی۔';

  @override
  String get profileSignOutConfirmTitle => 'سائن آؤٹ کریں؟';

  @override
  String get profileSignOutConfirmMessage =>
      'کام جاری رکھنے کے لیے آپ کو دوبارہ سائن ان کرنا ہوگا۔ اس ڈیوائس پر پہلے سے محفوظ کام محفوظ رہے گا۔';

  @override
  String get accidentCopyCatalog =>
      'loadFailed=حادثہ ریکارڈ لوڈ نہیں ہو سکا۔ دوبارہ کوشش کریں۔~notRecorded=درج نہیں~dashboardTitle=حادثہ کمانڈ سینٹر~dashboardSubtitle=اجازت کے مطابق براہ راست رجسٹر~reportAction=حادثہ رپورٹ کریں~reportShort=رپورٹ~loadingRegister=حادثہ رجسٹر لوڈ ہو رہا ہے…~dashboardEyebrow=PMV حادثہ کنٹرول~dashboardHeroTitle=ہر کیس، ایک جواب دہ راستہ~dashboardHeroMessage=فلیٹ، انشورنس، ورکشاپ، QC، حوالگی اور ریکوری بغیر فرضی KPI کے واضح رہتے ہیں۔~searchHint=اثاثہ، حوالہ، سائٹ یا مقام تلاش کریں~allCases=تمام کیس~reportedByMe=میری رپورٹس~anyStatus=کوئی بھی حالت~open=کھلا~closed=بند~noMatches=کوئی مماثل کیس نہیں~noMatchesMessage=فلٹر بدلیں یا نئی حادثہ رپورٹ بنائیں۔~loadMore=مزید کیس لوڈ کریں~loading=لوڈ ہو رہا ہے…~detailTitle=حادثے کی تفصیل~loadingFacts=کیس کے حقائق لوڈ ہو رہے ہیں…~notFound=حادثہ نہیں ملا~notFoundMessage=یہ ریکارڈ آپ کی رسائی سے باہر ہے یا موجود نہیں۔~openFlow=جواب دہ کیس فلو کھولیں~incidentFacts=حادثے کے حقائق~incidentFactsHint=رپورٹر کے ثبوت اور گاڑی کی شناخت~liability=ذمہ داری اور ادائیگی~liabilityHint=قصوروار، ذمہ دار اور ادائیگی کرنے والا~insurance=انشورنس اور ریکوری~insuranceHint=دعویٰ اور ریکوری بندش سے الگ ہیں~workshopRelease=ورکشاپ اور ریلیز~workshopReleaseHint=تشخیص، مرمت، QC اور گاڑی کی واپسی~closure=بندش کے کنٹرول~closureHint=پرانا منظوری عمل اور جدید کیس حالت الگ ہیں~vehicleType=گاڑی کی قسم~plate=پلیٹ / فلیٹ نمبر~type=حادثے کی قسم~severity=شدت~reporter=رپورٹر~evidenceFiles=ثبوت فائلیں~description=تفصیل~damage=نقصان~fault=غلطی کی حالت~responsible=قصوروار فریق~liable=ذمہ دار فریق~payer=ادائیگی کرنے والا~insurer=انشورنس کمپنی~policy=پالیسی~claimNo=دعویٰ نمبر~claimStatus=دعویٰ حالت~claimed=دعویٰ رقم~approved=منظور رقم~recoveryStatus=ریکوری حالت~recovered=وصول رقم~repairType=مرمت کی قسم~workshop=ورکشاپ~repairCost=مرمت لاگت~expectedRelease=متوقع ریلیز~actualRelease=اصل ریلیز~nextAction=اگلا اقدام~workflowStage=ورک فلو مرحلہ~caseStatus=کیس حالت~closureRequest=بندش درخواست~closureLevel=بندش سطح~caseTitle=کیس جواب دہی~caseId=کیس آئی ڈی~incidentDateLabel=واقعے کی تاریخ~damageMapTitle=نقصان کا نقشہ~damageMapHint=نقصان کی نشاندہی کے لیے حصے پر ٹیپ کریں~damageMapZonesLabel=حصے نشان زد~damageMapNoneMarked=ابھی تک کوئی حصہ نشان زد نہیں~damageViewFront=سامنے~damageViewRear=پیچھے~damageViewLeft=بائیں جانب~damageViewRight=دائیں جانب~damageViewTop=اوپر سے~zoneFrontBumper=اگلا بمپر~zoneHood=بونٹ~zoneWindshield=اگلا شیشہ~zoneLeftHeadlight=بائیں ہیڈلائٹ~zoneRightHeadlight=دائیں ہیڈلائٹ~zoneRearBumper=پچھلا بمپر~zoneTailgate=پچھلا دروازہ~zoneRearWindshield=پچھلا شیشہ~zoneLeftTailLight=بائیں ٹیل لائٹ~zoneRightTailLight=دائیں ٹیل لائٹ~zoneFrontFender=اگلا فینڈر~zoneFrontDoor=اگلا دروازہ~zoneRearDoor=پچھلا دروازہ~zoneRearFender=پچھلا فینڈر~zoneMirror=سائیڈ مرر~zoneRoof=چھت~damageMarkSeverityLabel=شدت~damageMarkNoteLabel=نوٹ (اختیاری)~damageMarkSave=نشان محفوظ کریں~damageMarkRemove=نشان ہٹائیں~loadingWorkstreams=ورک اسٹریم لوڈ ہو رہے ہیں…~caseNotFound=کیس نہیں ملا~caseNotFoundMessage=یہ حادثہ آپ کی اجازت سے باہر ہے یا موجود نہیں۔~endToEnd=مکمل کیس فلو~notActivated=کیس ورک فلو فعال نہیں~notActivatedMessage=حادثہ موجود ہے لیکن ورک اسٹریم ماڈل تیار نہیں۔ کوئی پیش رفت فرض نہیں کی گئی۔~noWorkstreams=کوئی ورک اسٹریم مقرر نہیں~noWorkstreamsMessage=کیس ماڈل دستیاب ہے لیکن ابھی راستہ مقرر نہیں ہوا۔~timeline=جواب دہ ٹائم لائن~timelineHint=کیس ورک اسٹریم لیجر کی صرف پڑھنے والی حقیقت~boundary=کنٹرول حد~boundaryHint=اقدامات فرض نہیں کیے گئے~boundaryMessage=انشورنس، تشخیص، مرمت، QC، حوالگی، بندش اور ریکوری فیصلوں کے لیے تصدیق شدہ سرور عمل ضروری ہیں۔ غیر محفوظ براہ راست ترمیم نہیں۔~done=مکمل~inProgress=جاری~pending=زیر التوا~notRequired=ضروری نہیں~reason=وجہ~wsIncident=حادثہ اور ثبوت~wsFleet=فلیٹ تصدیق~wsLiability=ذمہ داری اور حفاظت~wsInsurance=انشورنس دعویٰ~wsAssessment=ورکشاپ تشخیص~wsRepair=مرمت عمل~wsQc=ورکشاپ QC~wsHandover=گاڑی حوالگی~wsFinance=ریکوری اور مالیات~wsCorrective=اصلاحی اقدامات~selectAsset=فلیٹ اثاثہ منتخب کریں~changeAsset=اثاثہ بدلیں~assetSearch=اثاثہ، فلیٹ نمبر، پلیٹ یا ماڈل~unrecordedAsset=غیر درج اثاثہ~photoFailed=ثبوت تصویر محفوظ نہیں ہو سکی۔ دوبارہ کوشش کریں۔~workspaceLoading=ورک اسپیس ابھی لوڈ ہو رہی ہے۔ دوبارہ کوشش کریں۔~required=اثاثہ، سائٹ، تفصیل اور کم از کم ایک ثبوت تصویر ضروری ہے۔~fieldsDropped=تمام فیلڈ محفوظ نہیں ہوئے۔ رپورٹ جمع شدہ نہیں دکھائی گئی۔~saveFailed=رپورٹ اس آلے پر محفوظ نہیں ہو سکی۔ دوبارہ کوشش کریں۔~saved=رپورٹ محفوظ~savedTitle=حادثہ رپورٹ محفوظ ہو گئی~savedMessage=رپورٹ اور ثبوت آلے کی سنک قطار میں ہیں اور فعال ورک اسپیس کے تحت اپلوڈ ہوں گے۔~backRegister=حادثہ رجسٹر واپس جائیں~reportTitle=حادثہ رپورٹ کریں~reportSubtitle=آف لائن محفوظ ثبوت~firstResponse=پہلا ردعمل~captureFacts=موقع پر حقائق درج کریں~captureFactsMessage=پہلے اثاثہ منتخب کریں تاکہ PMV ماسٹر سائٹ اور شناخت بھرے۔ کم از کم ایک ثبوت تصویر لازمی ہے۔~assetLocation=1. اثاثہ اور مقام~assetLocationHint=دستیاب ہونے پر فلیٹ ماسٹر مستند ہے~fleetUnavailable=فلیٹ تلاش دستیاب نہیں۔ دستی اندراج دستیاب ہے۔~assetNo=اثاثہ نمبر~site=سائٹ~exactLocation=حادثے کا درست مقام~classification=2. درجہ بندی~classificationHint=ابتدائی میدانی درجہ بندی بعد میں دیکھی جا سکتی ہے~minor=معمولی~moderate=درمیانہ~severe=شدید~fatal=جان لیوا~collision=تصادم~rollover=الٹنا~propertyDamage=املاک نقصان~other=دیگر~whatHappened=کیا ہوا؟~notes=فوری نوٹس~evidence=3. ثبوت~evidenceAttached=ثبوت تصاویر منسلک • کم از کم 1~camera=کیمرہ~gallery=گیلری~evidencePhoto=ثبوت تصویر~removePhoto=تصویر ہٹائیں~saveReport=حادثہ رپورٹ محفوظ کریں';

  @override
  String get washEvidenceTitle => 'چیک لسٹ اور کیمیکل';

  @override
  String get washEnteredByLabel => 'اندراج کرنے والا';

  @override
  String get washChemicalUseLabel => 'استعمال شدہ کیمیکل';

  @override
  String get washNotRecorded => 'درج نہیں';

  @override
  String get washNoChemical => 'کوئی کیمیکل استعمال نہیں ہوا';

  @override
  String get washChemicalUsed => 'کیمیکل استعمال ہوا';

  @override
  String get washProductName => 'پروڈکٹ کا نام';

  @override
  String get washManufacturer => 'بنانے والی کمپنی';

  @override
  String get washQuantity => 'مقدار اور اکائی';

  @override
  String get washDilution => 'استعمال شدہ محلول (لیبل کے مطابق)';

  @override
  String get washAddProduct => 'پروڈکٹ شامل کریں';

  @override
  String get washRemoveProduct => 'پروڈکٹ ہٹائیں';

  @override
  String get washChecklistTitle => 'دھلائی کی چیک لسٹ';

  @override
  String get washCheckExterior => 'بیرونی سطحیں';

  @override
  String get washCheckGlass => 'شیشے، آئینے اور لائٹس';

  @override
  String get washCheckWheels => 'پہیے اور پہیوں کے خانے';

  @override
  String get washCheckCab => 'کیبن کا اندرونی حصہ';

  @override
  String get washCheckRinse => 'آخری دھلائی اور نظر آنے والی باقیات';

  @override
  String get washNotChecked => 'چیک نہیں کیا';

  @override
  String get washChecked => 'چیک کیا';

  @override
  String get washIssueFound => 'مسئلہ ملا';

  @override
  String get washNotApplicable => 'لاگو نہیں';

  @override
  String get washEvidenceRequired =>
      'پروڈکٹ کے نام اور چیک لسٹ کے مسائل کی تفصیل درج کریں۔';

  @override
  String get washViewRecord => 'دھلائی کا ریکارڈ دیکھیں';

  @override
  String get washReceivedAt => 'وصول ہونے کا وقت';

  @override
  String get washSearchHistory => 'گاڑی، شخص یا مقام تلاش کریں';

  @override
  String get washMyEntries => 'میرے اندراجات';

  @override
  String get washAllEntries => 'تمام اندراجات';

  @override
  String get washSavedOnDevice =>
      'اس ڈیوائس پر محفوظ ہے۔ اپ لوڈ کی حالت سنک میں دیکھیں۔';

  @override
  String get washHistoryLimit =>
      'مکمل تاریخ لوڈ کرنے کے لیے بہت بڑی ہے۔ ویب رپورٹ استعمال کریں۔';

  @override
  String get workshopCopyCatalog =>
      'title=میرے کام~onDuty=ڈیوٹی پر~offDuty=ڈیوٹی سے باہر~checkIn=حاضری لگائیں~checkOut=چھٹی لگائیں~checkInHint=کام درج کرنے سے پہلے اپنی شفٹ کی حاضری لگائیں۔~myJobs=میرے کام~emptyTitle=کوئی کھلا کام نہیں~emptyMessage=اس وقت آپ کو کوئی کھلا کام تفویض نہیں ہے۔~loadError=آپ کے کام ابھی لوڈ نہیں ہو سکے۔~selectJobTitle=کام منتخب کریں~selectJobMsg=پہلے اپنا ایک کام منتخب کریں۔~checkInFirstTitle=پہلے حاضری لگائیں~selectTaskTitle=مرحلہ منتخب کریں~selectTaskMsg=پہلے وہ مرحلہ منتخب کریں جس پر آپ کام کر رہے ہیں۔~tasks=مراحل~confirmTitle=مرحلہ مکمل کریں؟~confirmMsg=یہ مرحلے کو مکمل درج کر کے معائنے کے لیے بھیج دے گا۔~cancel=منسوخ~noteHint=نوٹ شامل کریں (اختیاری)~record=درج کریں~queued=اس ڈیوائس پر محفوظ ہے۔ یہ خود بخود ہم آہنگ ہو جائے گا۔~saveFailed=سرگرمی اس ڈیوائس پر محفوظ نہیں ہو سکی۔ دوبارہ کوشش کریں۔~todayTitle=آج میری کارکردگی~productive=پیداواری~blocked=رکا ہوا~unassigned=غیر تفویض~breakTime=وقفہ~completed=مکمل مراحل~due=مقررہ~ok=ٹھیک ہے~a_start_job=کام شروع کریں~a_pause_job=کام روکیں~a_resume_job=کام دوبارہ شروع کریں~a_complete_task=مرحلہ مکمل کریں~a_request_parts=پرزے طلب کریں~a_request_assistance=مدد طلب کریں~a_waiting_approval=منظوری کا انتظار~a_waiting_vehicle=گاڑی کا انتظار~a_waiting_tools=اوزار کا انتظار~a_start_break=وقفہ شروع کریں~a_end_break=وقفہ ختم کریں~a_report_problem=مسئلہ رپورٹ کریں~s_working=کام جاری~s_available=دستیاب~s_waiting_parts=پرزوں کا انتظار~s_waiting_approval=منظوری کا انتظار~s_waiting_tools=اوزار کا انتظار~s_waiting_vehicle=گاڑی کا انتظار~s_on_break=وقفے پر~s_training=تربیت~s_awaiting_inspection=معائنے کا انتظار~s_off_duty=ڈیوٹی سے باہر~s_absent=غیر حاضر~photoLabel=تصویر (اختیاری)~takePhoto=کیمرہ~pickPhoto=گیلری~removePhoto=تصویر ہٹائیں~photoLimit=زیادہ سے زیادہ 3 تصاویر~photoNotAttached=درج ہو گیا۔ کنکشن کے بغیر تصویر منسلک نہیں ہو سکی۔~c_whatDone=کیا کام کیا گیا~c_parts=استعمال شدہ پرزے~c_meters=میٹر ریڈنگ~c_km=اوڈومیٹر (کلومیٹر)~c_hours=آور میٹر~c_before=کام سے پہلے کی تصاویر (اختیاری)~c_after=کام کے بعد کی تصاویر~c_signature=آپ کے دستخط~returned=سپروائزر نے واپس کر دیا~waitingApproval=سپروائزر کی منظوری کا انتظار~notAccepted=قبول نہیں ہوا:~c_queued=اس فون پر محفوظ ہو گیا۔ سگنل ملتے ہی سپروائزر کو بھیج دیا جائے گا۔~c_stateQueued=اس فون پر قطار میں~c_stateFailed=ناکام، نہیں بھیجا گیا~c_stateSynced=بھیج دیا گیا، سپروائزر کی منظوری کا انتظار~jc_title=جانچنے کے کام~jc_tabToCheck=جانچنا ہے~jc_tabReturned=واپس کیے گئے~jc_emptyToCheck=کوئی مکمل کام آپ کا انتظار نہیں کر رہا۔~jc_emptyReturned=کوئی واپس کیا گیا کام نہیں۔~jc_loadError=کام لوڈ نہیں ہو سکے۔~jc_extra=اضافی ثبوت~jc_waiting=آپ کا انتظار~jc_by=مکمل کرنے والا~jc_returnReason=واپسی کی وجہ:~jc_noParts=کوئی پرزہ درج نہیں~jc_noMeters=کوئی میٹر ریڈنگ نہیں~jc_photoUnavailable=تصویر دستیاب نہیں~jc_pass=منظور کریں~jc_return=کام واپس کریں~jc_returnTitle=کیوں واپس کیا جا رہا ہے؟~jc_returnHint=بتائیں کہ ابھی کیا ٹھیک کرنا باقی ہے~jc_returnSend=کام واپس کریں~jc_passed=کام منظور اور بند ہو گیا۔~jc_returnedOk=کام واپس کر دیا گیا۔ ڈیٹا ڈیسک اسے دوبارہ تفویض کرے گا۔~jc_decideError=محفوظ نہیں ہو سکا۔ دوبارہ کوشش کریں۔~jc_signature=ٹیکنیشن کے دستخط';

  @override
  String get homeTodaysWork => 'آج کا کام';

  @override
  String get homeAwaitingSignatureTag => 'دستخط کا انتظار';

  @override
  String get homeResumeInspection => 'معائنہ دوبارہ شروع کریں';

  @override
  String get homeTyreIssueNeedsAttention => 'ٹائر کا مسئلہ توجہ کا متقاضی ہے';

  @override
  String get profileSectionWorkspace => 'ورک اسپیس';

  @override
  String get profileEmployeeIdLabel => 'ملازم آئی ڈی';

  @override
  String get profileLanguageLabel => 'ایپ کی زبان';

  @override
  String get profileSectionDisplay => 'زبان اور ڈسپلے';

  @override
  String get profileThemeLabel => 'تھیم';

  @override
  String get profileThemeLight => 'ہلکا';

  @override
  String get profileThemeDark => 'گہرا';

  @override
  String get profileThemeSystem => 'سسٹم کے مطابق';

  @override
  String get profileSectionOffline => 'آف لائن اور ڈیٹا';

  @override
  String get profileUnsyncedFooter =>
      'غیر ہم آہنگ مسودے اس ڈیوائس پر محفوظ رہتے ہیں';

  @override
  String get loginHeroTitle => 'مکمل PMV آپریشنز';

  @override
  String get loginSignInSubtitle => 'اپنے تفویض کردہ آپریشنز میں سائن ان کریں';

  @override
  String get vehiclesInspectNow => 'ابھی معائنہ کریں';

  @override
  String get inspectionPreviousTyre => 'پچھلا';

  @override
  String get inspectionNextTyre => 'اگلا';

  @override
  String get inspectionProgressTitle => 'معائنے کی پیش رفت';

  @override
  String inspectionPercentComplete(int percent) {
    return '$percent% مکمل';
  }

  @override
  String inspectionAxleNumber(int number) {
    return 'ایکسل $number';
  }

  @override
  String get inspectionTyresLabel => 'ٹائر';

  @override
  String get inspectionScanAssetButton => 'اثاثہ اسکین کریں';

  @override
  String get inspectionSelectedAssetTitle => 'منتخب اثاثہ';

  @override
  String get profileSyncUnknownFooter =>
      'زیر التواء ہم آہنگی کی جانچ نہیں ہو سکی۔ ممکن ہے اس ڈیوائس پر غیر ہم آہنگ کام موجود ہو';

  @override
  String get homeRecentInspectionsTitle => 'آپ کے حالیہ معائنے';

  @override
  String get homeAssetNotChecked => 'جانچ نہیں ہوئی';

  @override
  String get homeNothingForRoleTitle => 'آپ کے کردار کے لیے جانچنے کو کچھ نہیں';

  @override
  String get tyreActionRotateSubtitle =>
      'درج کریں کہ یہ ٹائر دوسری جگہ منتقل کیا گیا';

  @override
  String get tyreActionRotateFromLabel => 'موجودہ جگہ';

  @override
  String get tyreActionRotateToLabel => 'نئی جگہ';

  @override
  String get tyreActionRotateToHint => 'مثال کے طور پر RHF1';

  @override
  String get tyreActionRotateNotesLabel => 'نوٹس (اختیاری)';

  @override
  String get tyreActionRotateNotesHint =>
      'کوئی بھی بات جو اگلے فٹر کو معلوم ہونی چاہیے';

  @override
  String get tyreActionRotateOnlineNote =>
      'کنکشن درکار ہے۔ روٹیشن براہ راست سرور پر محفوظ ہوتی ہے۔';

  @override
  String get tyreActionRotateSubmit => 'روٹیشن درج کریں';

  @override
  String get tyreActionRotateToRequiredTitle => 'نئی جگہ درکار ہے';

  @override
  String get tyreActionRotateToRequiredMessage =>
      'وہ جگہ درج کریں جہاں یہ ٹائر منتقل کیا گیا۔';

  @override
  String get tyreActionRotateSamePositionMessage =>
      'نئی جگہ موجودہ جگہ سے مختلف ہونی چاہیے۔';

  @override
  String get tyreActionRotateSavedTitle => 'روٹیشن درج ہو گئی';

  @override
  String get tyreActionRotateSavedMessage =>
      'روٹیشن اس ٹائر کی سروس ہسٹری میں محفوظ ہو گئی ہے۔ اس سے ٹائر رجسٹر میں دکھائی گئی جگہ تبدیل نہیں ہوتی۔';

  @override
  String get tyreActionRotateFailedTitle => 'روٹیشن محفوظ نہیں ہوئی';

  @override
  String get tyreActionRotateOfflineMessage =>
      'کنکشن نہیں ہے۔ روٹیشن صرف آن لائن محفوظ ہوتی ہے، اس لیے یہ درج نہیں ہوئی۔ کنکشن ملنے پر دوبارہ کوشش کریں۔';

  @override
  String get tyreActionRotateFailedMessage =>
      'روٹیشن محفوظ نہیں ہو سکی۔ دوبارہ کوشش کریں۔';

  @override
  String driverWsTerm(String term) {
    String _temp0 = intl.Intl.selectLogic(
      term,
      {
        'create_driver': 'تصدیق شدہ ڈرائیور شامل کریں',
        'link_account': 'لاگ ان اکاؤنٹ منسلک کریں',
        'assign_team': 'ٹیم اور گاڑی تفویض کریں',
        'create_fine': 'ٹریفک جرمانہ درج کریں',
        'link_record': 'کام کا ریکارڈ منسلک کریں',
        'respond_fine': 'جائزہ لیں اور دستخط کریں',
        'review_fine': 'جواب یا ادائیگی کا جائزہ',
        'correct_fine': 'جرمانہ درست کریں',
        'reassign_fine': 'جرمانہ دوبارہ تفویض کریں',
        'direct_payment': 'میں براہ راست ادائیگی کروں گا',
        'already_paid': 'پہلے ہی ادا کر دیا ہے',
        'dispute': 'اعتراض یا غلط تفویض',
        'company_recovery': 'کمپنی کی ادائیگی یا وصولی کی درخواست',
        'instalments': 'قسطوں کی درخواست',
        'approve': 'درخواست منظور کریں',
        'return': 'ڈرائیور کو واپس بھیجیں',
        'payment': 'تصدیق شدہ ادائیگی درج کریں',
        'cancel': 'جرمانہ منسوخ کریں',
        'reopen': 'دوبارہ کھولیں',
        'open': 'کھلا',
        'settled': 'ادا شدہ',
        'cancelled': 'منسوخ',
        'awaiting_response': 'جواب کا انتظار',
        'submitted': 'جواب جمع ہو گیا',
        'returned': 'ڈرائیور کو واپس',
        'approved': 'منظور شدہ',
        'driver_documents': 'ڈرائیور کے دستاویزات',
        'driver_training': 'ڈرائیور کی تربیت',
        'driver_coaching': 'ڈرائیور کی رہنمائی',
        'driver_safety_events': 'ڈرائیور کے حفاظتی واقعات',
        'driver_expenses': 'ڈرائیور کے اخراجات',
        'tyre_records': 'ٹائر کے ریکارڈ',
        'accidents': 'حادثات',
        'wo_tasks': 'ورک آرڈر کے کام',
        'checklist_submissions': 'جمع شدہ چیک لسٹیں',
        'odometer_logs': 'اوڈومیٹر ریڈنگز',
        'wash_records': 'دھلائی کے ریکارڈ',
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
        'country': 'ملک',
        'site': 'مقام',
        'asset_no': 'اثاثہ نمبر',
        'driver_name': 'ڈرائیور کا نام',
        'title': 'عنوان',
        'doc_type': 'دستاویز کی قسم',
        'doc_number': 'دستاویز نمبر',
        'expiry_date': 'میعاد ختم ہونے کی تاریخ',
        'course_name': 'کورس کا نام',
        'result': 'نتیجہ',
        'completed_date': 'تکمیل کی تاریخ',
        'coaching_status': 'رہنمائی کی حالت',
        'period': 'مدت',
        'event_type': 'واقعے کی قسم',
        'severity': 'شدت',
        'event_at': 'واقعے کا وقت',
        'category': 'زمرہ',
        'amount': 'رقم',
        'currency': 'کرنسی',
        'expense_date': 'خرچ کی تاریخ',
        'status': 'حالت',
        'incident_date': 'واقعے کی تاریخ',
        'accident_type': 'حادثے کی قسم',
        'due_date': 'آخری تاریخ',
        'created_at': 'بنانے کی تاریخ',
        'reading_date': 'ریڈنگ کی تاریخ',
        'odometer_km': 'اوڈومیٹر (کلومیٹر)',
        'wash_date': 'دھلائی کی تاریخ',
        'template_name': 'چیک لسٹ کا نام',
        'approval_status': 'منظوری کی حالت',
        'brand': 'برانڈ',
        'serial_no': 'سیریل نمبر',
        'issue_date': 'اجراء کی تاریخ',
        'qty': 'مقدار',
        'cost_per_tyre': 'فی ٹائر لاگت',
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
        'payment': 'ادائیگی کی رسید',
        'supporting': 'معاون تصویر',
        'notice': 'سرکاری نوٹس',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String get driverWsTitle => 'ڈرائیور کا کام';

  @override
  String get driverWsEntrySubtitle =>
      'میرے جرمانے، ٹیم کی ذمہ داریاں اور تصدیق شدہ کام';

  @override
  String get driverWsLoadError =>
      'کام کی جگہ دستیاب نہیں۔ رابطہ، اکاؤنٹ کا ربط اور اجازت چیک کریں، پھر تازہ کریں۔';

  @override
  String get driverWsRefresh => 'تازہ کریں';

  @override
  String get driverWsSignInRequired => 'اپنا کام دیکھنے کے لیے سائن ان کریں۔';

  @override
  String get driverWsOfflineNotice =>
      'آف لائن محفوظ منظر۔ جواب یا جائزے سے پہلے رابطہ بحال کرکے تازہ کریں۔';

  @override
  String get driverWsTruncatedNotice =>
      'یہ منظر نامکمل ہے کیونکہ ریکارڈ کی حد پوری ہو گئی۔ ایکسپورٹ بند ہے۔';

  @override
  String get driverWsSearchDrivers => 'ڈرائیور تلاش کریں';

  @override
  String get driverWsNoDrivers =>
      'کوئی منسلک ڈرائیور یا تفویض شدہ ٹیم موجود نہیں۔ مجاز منیجر سے اکاؤنٹ اور ذمہ داری کی تصدیق کروائیں۔';

  @override
  String get driverWsSharePdf => 'جرمانوں کی PDF تفصیل شیئر کریں';

  @override
  String get driverWsReportShareError =>
      'رپورٹ شیئر نہیں ہو سکی۔ دوبارہ کوشش کریں۔';

  @override
  String get driverWsTrafficFines => 'ٹریفک جرمانے';

  @override
  String get driverWsNoFines => 'کوئی جرمانہ درج نہیں ہے۔';

  @override
  String get driverWsAssignmentHistory => 'ٹیم اور گاڑی کی ذمہ داریوں کی تاریخ';

  @override
  String get driverWsNoAssignment => 'کوئی ذمہ داری درج نہیں ہے۔';

  @override
  String get driverWsAssignmentCurrent => 'موجودہ';

  @override
  String get driverWsAssignmentPrevious => 'سابقہ';

  @override
  String get driverWsNoVehicle => 'کوئی گاڑی نہیں';

  @override
  String get driverWsNotAssigned => 'تفویض نہیں';

  @override
  String get driverWsPresent => 'اب تک';

  @override
  String get driverWsAssignedWork => 'تفویض شدہ کام';

  @override
  String get driverWsNotSupplied => 'فراہم نہیں کیا گیا';

  @override
  String get driverWsVerifiedRecords => 'تصدیق شدہ کام اور ڈرائیور کے ریکارڈ';

  @override
  String get driverWsUnmatchedNotice =>
      'پرانے غیر منسلک ریکارڈ یہاں ظاہر ہونے سے پہلے شناخت کی تصدیق چاہتے ہیں۔';

  @override
  String get driverWsRecordUnavailable => 'ریکارڈ اب دستیاب نہیں';

  @override
  String get driverWsActivityHistory => 'سرگرمی کی تاریخ';

  @override
  String get driverWsRecordedUser => 'درج شدہ صارف';

  @override
  String get driverWsPhotoError =>
      'تصویر منسلک نہیں ہو سکی۔ آپ کی مقامی تصویر حذف نہیں ہوئی۔';

  @override
  String get driverWsAcknowledgeRespond => 'وصولی تسلیم کریں اور جواب دیں';

  @override
  String get driverWsReviewPayment => 'جائزہ لیں یا ادائیگی درج کریں';

  @override
  String get driverWsEvidenceOpenError => 'ثبوت نہیں کھل سکا۔';

  @override
  String get driverWsAttachReceipt => 'رسید کی تصویر منسلک کریں';

  @override
  String get driverWsAttachSupporting => 'معاون تصویر منسلک کریں';

  @override
  String get driverWsAttachNotice => 'سرکاری نوٹس کی تصویر منسلک کریں';

  @override
  String get driverWsSignatureUnavailable => 'دستخط دستیاب نہیں۔';

  @override
  String get driverWsViewSignature => 'دستخط شدہ رسید دیکھیں';

  @override
  String get driverWsSignatureDisplayError => 'دستخط دکھایا نہیں جا سکا۔';

  @override
  String get driverWsReceiptStatement =>
      'میں اس نوٹس کی وصولی اور جائزے کی تصدیق کرتا ہوں اور اوپر دیا گیا جواب جمع کرتا ہوں۔ وصولی ذمہ داری قبول کرنے کا اقرار نہیں ہے۔ ادائیگی یا وصولی کی درخواست خودکار ادائیگی یا تنخواہ کی کٹوتی کی اجازت نہیں دیتی۔';

  @override
  String get driverWsDraftReadError =>
      'محفوظ مسودہ پڑھا نہیں جا سکا۔ کچھ بھی تبدیل نہیں ہوا۔';

  @override
  String get driverWsSubmitError =>
      'جمع نہیں ہو سکا۔ لازمی خانے اور رابطہ چیک کریں۔ نوٹس بدل گیا ہو تو تازہ کریں۔';

  @override
  String get driverWsConnectionRequired =>
      'جمع کرنے کے لیے رابطہ ضروری ہے تاکہ موجودہ نوٹس اور آپ کی اجازت کی جانچ ہو۔';

  @override
  String get driverWsDraftSaved => 'مسودہ محفوظ ہو گیا۔ ابھی جمع نہیں ہوا۔';

  @override
  String get driverWsDraftSaveError => 'مسودہ محفوظ نہیں ہو سکا۔';

  @override
  String get driverWsSaveDraft => 'اس آلے پر مسودہ محفوظ کریں';

  @override
  String get driverWsReviewDisclaimer =>
      'منظوری جائزہ شدہ انتظام درج کرتی ہے۔ یہ ادائیگی یا تنخواہ سے کٹوتی نہیں کرتی۔ صرف تصدیق شدہ ادائیگیاں درج کریں۔';

  @override
  String get driverWsSaving => 'محفوظ ہو رہا ہے...';

  @override
  String get driverWsSubmit => 'جمع کریں';

  @override
  String get driverWsErrResolution => 'حل کا انتخاب کریں۔';

  @override
  String get driverWsErrExplanation =>
      'اپنی درخواست کی وضاحت کریں، مجوزہ انتظام سمیت۔';

  @override
  String get driverWsErrPaymentReference => 'اپنی ادائیگی کا حوالہ درج کریں۔';

  @override
  String get driverWsErrProposedDate =>
      'اپنی مجوزہ ادائیگی کی تاریخ منتخب کریں۔';

  @override
  String get driverWsErrSignature =>
      'جمع کرنے سے پہلے بیان کا جائزہ لیں اور دستخط کریں۔';

  @override
  String get driverWsOptionsError => 'اختیارات دستیاب نہیں۔ دوبارہ کوشش کریں۔';

  @override
  String get driverWsSearch => 'تلاش';

  @override
  String get driverWsClearSelection => 'کوئی نہیں یا انتخاب ختم کریں';

  @override
  String get driverWsPreviousOptions => 'پچھلے اختیارات';

  @override
  String get driverWsMoreOptions => 'مزید اختیارات';

  @override
  String get driverWsFieldEmployeeId => 'ملازم نمبر';

  @override
  String get driverWsFieldDriverName => 'ڈرائیور کا نام';

  @override
  String get driverWsFieldCountry => 'ملک';

  @override
  String get driverWsFieldSite => 'مقام';

  @override
  String get driverWsFieldLoginAccount =>
      'لاگ ان اکاؤنٹ (کوئی نہیں سے ربط ختم ہوگا)';

  @override
  String get driverWsFieldIdentityReason => 'شناخت کی تصدیق یا وجہ';

  @override
  String get driverWsFieldSupervisor => 'نگران';

  @override
  String get driverWsFieldManager => 'منیجر';

  @override
  String get driverWsFieldVehicle => 'گاڑی';

  @override
  String get driverWsFieldAssignmentReason => 'تفویض کی وجہ';

  @override
  String get driverWsFieldAuthority => 'جاری کرنے والا ادارہ';

  @override
  String get driverWsFieldNoticeReference => 'نوٹس کا حوالہ';

  @override
  String get driverWsFieldIncidentAt =>
      'واقعے کی تاریخ اور وقت (YYYY-MM-DDTHH:mm)';

  @override
  String get driverWsFieldDueDate => 'آخری تاریخ (YYYY-MM-DD)';

  @override
  String get driverWsFieldAmount => 'جرمانے کی رقم';

  @override
  String get driverWsFieldCurrency => 'کرنسی کوڈ';

  @override
  String get driverWsFieldNoticeDetails => 'نوٹس کی تفصیلات';

  @override
  String get driverWsFieldAssignmentEvidence =>
      'ڈرائیور کی ذمہ داری کی تصدیق کا ثبوت';

  @override
  String get driverWsFieldRecordType => 'ریکارڈ کی قسم';

  @override
  String get driverWsFieldExistingRecord => 'موجودہ ریکارڈ';

  @override
  String get driverWsFieldIdentityMethod =>
      'ڈرائیور کی شناخت کیسے تصدیق کی گئی';

  @override
  String get driverWsFieldResolution => 'مطلوبہ حل';

  @override
  String get driverWsFieldExplanation => 'وضاحت یا مجوزہ انتظام';

  @override
  String get driverWsFieldPaymentReference =>
      'ادائیگی کا حوالہ (اگر ادا ہو چکا ہے)';

  @override
  String get driverWsFieldProposedDate => 'مجوزہ ادائیگی کی تاریخ (YYYY-MM-DD)';

  @override
  String get driverWsFieldDecision => 'فیصلہ';

  @override
  String get driverWsFieldReviewReason => 'جائزے کی وجہ یا منظور شدہ انتظام';

  @override
  String get driverWsFieldVerifiedReference => 'تصدیق شدہ ادائیگی کا حوالہ';

  @override
  String get driverWsFieldVerifiedAmount => 'تصدیق شدہ ادائیگی کی رقم';

  @override
  String get driverWsPdfColNotice => 'نوٹس';

  @override
  String get driverWsPdfColCurrency => 'کرنسی';

  @override
  String get driverWsPdfColAmount => 'رقم';

  @override
  String get driverWsPdfColPaid => 'ادا شدہ';

  @override
  String get driverWsPdfColStatus => 'حالت';

  @override
  String get driverWsPdfColResponse => 'جواب';

  @override
  String driverWsDriverSubtitle(String site, String open, String awaiting) {
    return '$site · $open کھلے جرمانے · $awaiting جواب کے منتظر';
  }

  @override
  String driverWsOutstanding(String amount, String currency) {
    return 'واجب الادا: $amount $currency';
  }

  @override
  String driverWsSupervisorLine(String name) {
    return 'نگران: $name';
  }

  @override
  String driverWsManagerLine(String name) {
    return 'منیجر: $name';
  }

  @override
  String driverWsAssignmentPeriod(String start, String end) {
    return '$start سے $end تک';
  }

  @override
  String driverWsAssignmentLine(String reason) {
    return 'تفویض: $reason';
  }

  @override
  String driverWsDueLine(String due, String paid) {
    return 'آخری تاریخ: $due · ادا شدہ: $paid';
  }

  @override
  String driverWsPdfTitle(String name) {
    return 'ڈرائیور کا گوشوارہ: $name';
  }

  @override
  String driverWsPdfEmployeeId(String id) {
    return 'ملازم نمبر: $id';
  }

  @override
  String get vehicleClassTransitMixer => 'ٹرانزٹ مکسر';

  @override
  String get vehicleClassConcretePump => 'کنکریٹ پمپ';

  @override
  String get vehicleClassLinePump => 'ٹرک پر نصب لائن پمپ';

  @override
  String get vehicleClassStaffBus => 'اسٹاف بس';

  @override
  String get vehicleClassStaffVan => 'اسٹاف وین';

  @override
  String get vehicleClassDoubleCabPickup => 'ڈبل کیبن پک اپ';

  @override
  String get vehicleClassWheelLoader => 'وہیل لوڈر';

  @override
  String get vehicleClassSkidSteerLoader => 'اسکڈ اسٹیئر لوڈر';

  @override
  String get vehicleClassTowablePump => 'کھینچا جانے والا کنکریٹ پمپ';

  @override
  String get vehicleClassStationaryPump => 'ساکن کنکریٹ پمپ';

  @override
  String get vehicleClassGenerator => 'بند جنریٹر';

  @override
  String get vehicleClassChiller => 'صنعتی چلر';

  @override
  String get vehicleClassWaterChiller => 'صنعتی واٹر چلر';

  @override
  String get vehicleClassBatchingPlant => 'کنکریٹ بیچنگ پلانٹ';

  @override
  String get vehicleClassPlacingBoom => 'آزاد کھڑا پلیسنگ بوم';

  @override
  String vehicleClassConcretePumpAxles(int axles) {
    return 'کنکریٹ پمپ · $axles ایکسل';
  }

  @override
  String vehicleClassLinePumpAxles(int axles) {
    return 'ٹرک پر نصب لائن پمپ · $axles ایکسل';
  }

  @override
  String get scannerCameraStartFailedTitle => 'کیمرا شروع نہیں ہو سکا';

  @override
  String get scannerCameraStartFailedMessage =>
      'ہو سکتا ہے کوئی اور ایپ اسے استعمال کر رہی ہو یا یہ اچانک رک گیا ہو۔ دوبارہ کوشش کریں یا نیچے کوڈ لکھیں۔';

  @override
  String get managementOverviewSiteRollup => 'مقامات ایک نظر میں';

  @override
  String get managementOverviewSiteRollupEmpty =>
      'اس مدت میں کسی مقام پر ٹائر درج نہیں ہوئے۔';

  @override
  String get managementOverviewAtRiskShare => 'زیادہ یا انتہائی خطرے والے ٹائر';

  @override
  String get managementReportsShare => 'رپورٹ PDF شیئر کریں';

  @override
  String get managementReportsShareError =>
      'رپورٹ شیئر نہیں ہو سکی۔ دوبارہ کوشش کریں۔';

  @override
  String get managementReportsPdfMetric => 'پیمانہ';

  @override
  String get managementReportsPdfValue => 'قدر';

  @override
  String get managementReportsPdfShare => 'حصہ';

  @override
  String get managementTeamRole => 'کردار';

  @override
  String get managementTeamUsername => 'صارف نام';

  @override
  String get managementTeamSite => 'مقام';

  @override
  String get managementTeamCountry => 'ملک';

  @override
  String get managementTeamPhone => 'فون';

  @override
  String get managementTeamEmail => 'ای میل';

  @override
  String get managementTeamStatus => 'حالت';

  @override
  String get managementTeamApproved => 'منظور شدہ';

  @override
  String get managementTeamLastLogin => 'آخری سائن ان';

  @override
  String get managementTeamNotRecorded => 'درج نہیں';

  @override
  String get managementTeamCall => 'کال کریں';

  @override
  String get managementTeamSendEmail => 'ای میل بھیجیں';

  @override
  String get managementTeamActionError => 'یہ عمل اس آلے پر دستیاب نہیں۔';

  @override
  String managementOverviewSiteTyres(String count) {
    return '$count ٹائر';
  }

  @override
  String managementOverviewSiteShare(String percent) {
    return 'بیڑے کے ٹائروں کا $percent%';
  }

  @override
  String managementReportsPdfPeriod(int days) {
    return 'مدت: آخری $days دن';
  }

  @override
  String managementReportsPdfCurrency(String code) {
    return 'کرنسی: $code';
  }

  @override
  String get adminHubTitle => 'ایڈمن کنسول';

  @override
  String get adminHubSubtitle => 'صارفین، رسائی، منظوریاں اور سائٹس';

  @override
  String get adminHubPendingApprovals => 'زیر التوا منظوریاں';

  @override
  String get adminHubPendingSignups => 'زیر التوا رجسٹریشن';

  @override
  String get adminHubLockedUsers => 'مقفل صارفین';

  @override
  String get adminHubCountUnavailable => 'لوڈ نہیں ہو سکا';

  @override
  String get adminHubSectionManage => 'انتظام';

  @override
  String get adminHubSectionMore => 'رپورٹس اور ٹیم';

  @override
  String get adminHubUsersTitle => 'صارفین';

  @override
  String get adminHubUsersSubtitle => 'منظوری، مقفل کرنا اور کردار بدلنا';

  @override
  String get adminHubAccessTitle => 'موبائل رسائی';

  @override
  String get adminHubAccessSubtitle =>
      'ہر فرد کے لیے ایپ ماڈیول کی اجازت یا ممانعت';

  @override
  String get adminHubApprovalsTitle => 'منظوریاں';

  @override
  String get adminHubApprovalsSubtitle => 'دستخط کی منتظر معائنے اور چیک لسٹیں';

  @override
  String get adminHubSitesTitle => 'سائٹس';

  @override
  String get adminHubSitesSubtitle => 'علاقے اور فعال حیثیت';

  @override
  String get adminHubAiTitle => 'فلیٹ اے آئی چیٹ';

  @override
  String get adminHubAiSubtitle => 'فلیٹ مینجمنٹ کے بارے میں سوال پوچھیں';

  @override
  String get adminHubOpenModule => 'یہ ماڈیول کھولیں';

  @override
  String get adminModuleInspect => 'نیا معائنہ';

  @override
  String get adminModuleScan => 'اسکین';

  @override
  String get adminModuleSerial => 'سیریل تلاش';

  @override
  String get adminModuleTyreChange => 'ٹائر کی تبدیلی';

  @override
  String get adminModuleChecklists => 'چیک لسٹیں';

  @override
  String get adminModuleMeter => 'میٹر لاگ';

  @override
  String get adminModuleWashing => 'گاڑیوں کی دھلائی';

  @override
  String get adminModuleReportIssue => 'مسئلے کی اطلاع';

  @override
  String get adminModuleRepairRequest => 'مرمت کی درخواست';

  @override
  String get adminModuleRecords => 'ٹائر ریکارڈز';

  @override
  String get adminModuleVehicles => 'گاڑیاں';

  @override
  String get adminModuleHistory => 'تاریخچہ';

  @override
  String get adminModuleAlerts => 'الرٹس';

  @override
  String get adminModuleCalendar => 'کیلنڈر';

  @override
  String get adminModuleAccidents => 'حادثات';

  @override
  String get adminModuleReportAccident => 'حادثہ درج کریں';

  @override
  String get adminModuleWorkorders => 'ورک آرڈرز';

  @override
  String get adminModuleRca => 'بنیادی وجہ';

  @override
  String get adminModuleTasks => 'کام';

  @override
  String get adminModuleStock => 'اسٹاک گنتی';

  @override
  String get adminModulePm => 'واجب الادا دیکھ بھال';

  @override
  String get adminModuleWorkshop => 'میرے کام';

  @override
  String get adminModuleWorkshopStatus => 'ورکشاپ اسٹیٹس';

  @override
  String get adminModuleOverview => 'جائزہ';

  @override
  String get adminModuleReports => 'رپورٹس';

  @override
  String get adminModuleAnalytics => 'تجزیات';

  @override
  String get adminModuleStockManage => 'اسٹاک مینجمنٹ';

  @override
  String get adminModuleAi => 'فلیٹ اے آئی';

  @override
  String get adminModuleTeam => 'ٹیم';

  @override
  String get adminModuleApprovals => 'منظوریاں';

  @override
  String get adminModuleAdmin => 'ایڈمن کنسول';

  @override
  String get adminModuleUsers => 'صارفین کا انتظام';

  @override
  String get adminUsersTitle => 'صارفین';

  @override
  String adminUsersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صارفین',
      one: '1 صارف',
    );
    return '$_temp0';
  }

  @override
  String get adminUsersSearchHint => 'نام، یوزر نیم یا ملازم نمبر سے تلاش کریں';

  @override
  String get adminUsersFilterAll => 'سب';

  @override
  String get adminUsersStatusPending => 'زیر التوا';

  @override
  String get adminUsersStatusActive => 'فعال';

  @override
  String get adminUsersStatusLocked => 'مقفل';

  @override
  String get adminUsersAllRoles => 'تمام کردار';

  @override
  String get adminUsersEmptyTitle => 'کوئی صارف نہیں ملا';

  @override
  String get adminUsersEmptyMessage => 'کوئی اور تلاش یا فلٹر آزمائیں۔';

  @override
  String get adminUsersLoadFailed => 'صارفین لوڈ نہیں ہو سکے۔';

  @override
  String get adminUsersReadOnlyNote =>
      'صرف سپر ایڈمن صارفین میں تبدیلی کر سکتا ہے۔ آپ فہرست دیکھ سکتے ہیں۔';

  @override
  String get adminUsersSelfNote =>
      'یہ آپ کا اپنا اکاؤنٹ ہے۔ آپ اسے مقفل یا اس کا کردار تبدیل نہیں کر سکتے۔';

  @override
  String get adminUsersNoName => 'بے نام صارف';

  @override
  String get adminUsersNoRole => 'کوئی کردار تفویض نہیں';

  @override
  String get adminUsersSuperAdminBadge => 'سپر ایڈمن';

  @override
  String get adminUsersFieldRole => 'کردار';

  @override
  String get adminUsersFieldUsername => 'یوزر نیم';

  @override
  String get adminUsersFieldEmployeeId => 'ملازم نمبر';

  @override
  String get adminUsersFieldEmail => 'ای میل';

  @override
  String get adminUsersFieldSite => 'سائٹ';

  @override
  String get adminUsersFieldCountry => 'ملک';

  @override
  String get adminUsersFieldJoined => 'شمولیت';

  @override
  String get adminUsersFieldPendingReason => 'رجسٹریشن نوٹ';

  @override
  String get adminUsersActionApprove => 'منظور کریں';

  @override
  String get adminUsersActionLock => 'مقفل کریں';

  @override
  String get adminUsersActionUnlock => 'غیر مقفل کریں';

  @override
  String get adminUsersActionDeactivate => 'غیر فعال کریں';

  @override
  String get adminUsersActionSetRole => 'کردار تبدیل کریں';

  @override
  String get adminUsersConfirmApproveTitle => 'اس صارف کو منظور کریں؟';

  @override
  String adminUsersConfirmApproveMessage(String name) {
    return '$name سائن ان کر کے ایپ استعمال کر سکے گا۔';
  }

  @override
  String get adminUsersConfirmLockTitle => 'اس صارف کو مقفل کریں؟';

  @override
  String adminUsersConfirmLockMessage(String name) {
    return '$name غیر مقفل ہونے تک سائن ان نہیں کر سکے گا۔';
  }

  @override
  String get adminUsersConfirmUnlockTitle => 'اس صارف کو غیر مقفل کریں؟';

  @override
  String adminUsersConfirmUnlockMessage(String name) {
    return '$name دوبارہ سائن ان کر سکے گا۔';
  }

  @override
  String get adminUsersDeactivateTitle => 'اس صارف کو غیر فعال کریں';

  @override
  String adminUsersDeactivateMessage(String name) {
    return '$name کی رسائی ختم ہو جائے گی اور اکاؤنٹ مقفل ہو گا۔ وجہ لازمی ہے۔';
  }

  @override
  String get adminUsersSetRoleTitle => 'کردار تبدیل کریں';

  @override
  String adminUsersSetRoleMessage(String name) {
    return '$name کے لیے نیا کردار منتخب کریں۔ وجہ لازمی ہے۔';
  }

  @override
  String get adminUsersReasonLabel => 'وجہ';

  @override
  String get adminUsersReasonRequired => 'وجہ درج کریں۔';

  @override
  String get adminUsersRoleRequired => 'کردار منتخب کریں۔';

  @override
  String get adminUsersActionDone => 'محفوظ ہو گیا۔';

  @override
  String get adminUsersActionFailed => 'تبدیلی محفوظ نہیں ہو سکی۔';

  @override
  String get adminAccessTitle => 'موبائل رسائی';

  @override
  String get adminAccessPickUser => 'کسی فرد کو منتخب کریں';

  @override
  String get adminAccessChangeUser => 'فرد تبدیل کریں';

  @override
  String get adminAccessIntro =>
      'تبدیلیاں صرف اس فرد کی موبائل ایپ پر لاگو ہوتی ہیں۔ ڈیفالٹ ان کے کردار کے مطابق ہے۔';

  @override
  String get adminAccessDefault => 'ڈیفالٹ';

  @override
  String get adminAccessAllow => 'اجازت';

  @override
  String get adminAccessDeny => 'ممانعت';

  @override
  String get adminAccessRoleDefaultAllowed => 'کردار کا ڈیفالٹ: اجازت ہے';

  @override
  String get adminAccessRoleDefaultDenied => 'کردار کا ڈیفالٹ: اجازت نہیں';

  @override
  String get adminAccessRoleDefaultAdminOnly => 'ڈیفالٹ طور پر صرف ایڈمن';

  @override
  String get adminAccessAdminNote =>
      'ایڈمن اور سپر ایڈمن کی مکمل رسائی ہمیشہ برقرار رہتی ہے۔';

  @override
  String get adminAccessReadOnlyNote => 'صرف سپر ایڈمن رسائی تبدیل کر سکتا ہے۔';

  @override
  String get adminAccessLoadFailed => 'اس فرد کی رسائی لوڈ نہیں ہو سکی۔';

  @override
  String get adminAccessSaveFailed => 'رسائی اپ ڈیٹ نہیں ہو سکی۔';

  @override
  String get adminAccessSaved => 'رسائی اپ ڈیٹ ہو گئی۔';

  @override
  String get adminAccessGroupField => 'فیلڈ';

  @override
  String get adminAccessGroupFleet => 'فلیٹ';

  @override
  String get adminAccessGroupMaintenance => 'دیکھ بھال';

  @override
  String get adminAccessGroupManagement => 'انتظامیہ';

  @override
  String get adminAccessGroupAdmin => 'ایڈمن';

  @override
  String get adminApprovalsTabInspections => 'معائنے';

  @override
  String get adminApprovalsTabChecklists => 'چیک لسٹیں';

  @override
  String get adminSitesTitle => 'سائٹس';

  @override
  String adminSitesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سائٹس',
      one: '1 سائٹ',
    );
    return '$_temp0';
  }

  @override
  String get adminSitesSearchHint => 'سائٹ، علاقہ یا کوڈ تلاش کریں';

  @override
  String get adminSitesActive => 'فعال';

  @override
  String get adminSitesInactive => 'غیر فعال';

  @override
  String get adminSitesNoRegion => 'کوئی علاقہ نہیں';

  @override
  String get adminSitesEmptyTitle => 'کوئی سائٹ نہیں';

  @override
  String get adminSitesEmptyMessage =>
      'آپ کی تنظیم کے لیے ابھی کوئی سائٹ درج نہیں ہے۔';

  @override
  String get adminSitesLoadFailed => 'سائٹس لوڈ نہیں ہو سکیں۔';

  @override
  String get adminSitesReadOnlyNote =>
      'صرف ایڈمن یا مینیجر سائٹس میں ترمیم کر سکتا ہے۔';

  @override
  String get adminSitesEditTitle => 'سائٹ میں ترمیم';

  @override
  String get adminSitesRegionLabel => 'علاقہ';

  @override
  String get adminSitesActiveLabel => 'فعال سائٹ';

  @override
  String get adminSitesSave => 'محفوظ کریں';

  @override
  String get adminSitesSaved => 'سائٹ اپ ڈیٹ ہو گئی۔';

  @override
  String get adminSitesSaveFailed => 'سائٹ اپ ڈیٹ نہیں ہو سکی۔';

  @override
  String get adminAiTitle => 'فلیٹ اے آئی چیٹ';

  @override
  String get adminAiSubtitle =>
      'جوابات اے آئی سروس سے آتے ہیں۔ اہم اعداد ایپ میں چیک کریں۔';

  @override
  String get adminAiHint => 'فلیٹ مینجمنٹ کے بارے میں پوچھیں';

  @override
  String get adminAiSend => 'بھیجیں';

  @override
  String get adminAiClear => 'چیٹ صاف کریں';

  @override
  String get adminAiEmptyTitle => 'سوال پوچھیں';

  @override
  String get adminAiEmptyMessage =>
      'مثلاً، فی کلومیٹر ٹائر کی لاگت کیسے کم کی جائے۔';

  @override
  String get adminAiThinking => 'سوچ رہا ہے';

  @override
  String get adminAiYou => 'آپ';

  @override
  String get adminAiAssistant => 'فلیٹ اے آئی';

  @override
  String get adminAiErrorDisabled =>
      'اے آئی خصوصیات آپ کے ایڈمن نے بند کر رکھی ہیں۔';

  @override
  String get adminAiErrorBudget => 'ماہانہ اے آئی بجٹ پورا ہو چکا ہے۔';

  @override
  String get adminAiErrorRateLimit =>
      'بہت زیادہ درخواستیں۔ تھوڑی دیر انتظار کر کے دوبارہ کوشش کریں۔';

  @override
  String get adminAiErrorEmpty => 'اے آئی سروس نے کوئی جواب نہیں دیا۔';

  @override
  String get adminAiErrorUnavailable =>
      'اے آئی سروس ابھی دستیاب نہیں۔ کچھ دیر بعد کوشش کریں۔';

  @override
  String get extrasFleetAiTitle => 'فلیٹ اے آئی';

  @override
  String get extrasFleetAiSubtitle => 'آپ کے فلیٹ کے تازہ ڈیٹا سے جوابات';

  @override
  String get extrasFleetAiSnapshotLoading => 'فلیٹ کا تازہ ڈیٹا پڑھا جا رہا ہے';

  @override
  String get extrasFleetAiNoData =>
      'فلیٹ کا تازہ ڈیٹا نہیں پڑھا جا سکا، اس لیے معاون ابھی آپ کے ریکارڈ سے جواب نہیں دے سکتا۔';

  @override
  String extrasFleetAiGroundedOn(int n) {
    return 'فلیٹ کی 5 تازہ گنتیوں میں سے $n کی بنیاد پر';
  }

  @override
  String get extrasFleetAiEmptyTitle => 'اپنے فلیٹ کے بارے میں پوچھیں';

  @override
  String get extrasFleetAiEmptyMessage =>
      'معاون صرف آپ کے فلیٹ کی تازہ گنتیوں سے جواب دیتا ہے اور بتائے گا جب کوئی چیز یہاں دستیاب نہ ہو۔';

  @override
  String get extrasFleetAiSuggestedTitle => 'یہ پوچھ کر دیکھیں';

  @override
  String get extrasFleetAiSuggestOverview => 'مجھے فلیٹ کی صحت کا جائزہ دیں';

  @override
  String get extrasFleetAiSuggestRisk =>
      'کتنے ٹائر شدید یا زیادہ خطرے میں ہیں؟';

  @override
  String get extrasFleetAiSuggestActions =>
      'سب سے پہلے کس چیز پر توجہ دینی چاہیے؟';

  @override
  String get extrasFleetAiSuggestAccidents =>
      'پچھلے 30 دنوں میں کتنے حادثات رپورٹ ہوئے؟';

  @override
  String get extrasFleetAiInputHint => 'اپنے فلیٹ کے بارے میں سوال پوچھیں';

  @override
  String get extrasFleetAiSend => 'بھیجیں';

  @override
  String get extrasFleetAiThinking => 'سوچا جا رہا ہے';

  @override
  String get extrasFleetAiClear => 'گفتگو صاف کریں';

  @override
  String get extrasFleetAiDisclaimer =>
      'اے آئی کے جوابات غلط ہو سکتے ہیں۔ کوئی قدم اٹھانے سے پہلے اہم اعداد ایپ میں چیک کریں۔';

  @override
  String get extrasFleetAiYou => 'آپ';

  @override
  String get extrasFleetAiErrDisabled =>
      'آپ کے منتظم نے اے آئی کی سہولیات بند کر دی ہیں۔';

  @override
  String get extrasFleetAiErrBudget =>
      'اے آئی کا ماہانہ بجٹ ختم ہو گیا ہے۔ اپنے منتظم سے رابطہ کریں۔';

  @override
  String get extrasFleetAiErrRateLimited =>
      'مختصر وقت میں بہت زیادہ سوالات۔ تھوڑا انتظار کر کے دوبارہ کوشش کریں۔';

  @override
  String get extrasFleetAiErrOffline =>
      'کنکشن نہیں ہے۔ آپ کا سوال نہیں بھیجا گیا۔';

  @override
  String get extrasFleetAiErrUnavailable =>
      'معاون اس وقت دستیاب نہیں ہے۔ تھوڑی دیر بعد دوبارہ کوشش کریں۔';

  @override
  String get repairReqCatEngine => 'انجن';

  @override
  String get repairReqCatTransmission => 'ٹرانسمیشن';

  @override
  String get repairReqCatBrakes => 'بریکیں';

  @override
  String get repairReqCatTyres => 'ٹائر';

  @override
  String get repairReqCatHydraulics => 'ہائیڈرولکس';

  @override
  String get repairReqCatElectrical => 'برقی نظام';

  @override
  String get repairReqCatBody => 'باڈی';

  @override
  String get repairReqCatDrumMixer => 'ڈرم / مکسر';

  @override
  String get repairReqCatPump => 'پمپ';

  @override
  String get repairReqCatAirSystem => 'ایئر سسٹم';

  @override
  String get repairReqCatCooling => 'کولنگ';

  @override
  String get repairReqCatOther => 'دیگر';

  @override
  String get repairReqTitle => 'مرمت کی درخواست';

  @override
  String get repairReqSubtitle => 'ورکشاپ کو خرابی کی اطلاع دیں';

  @override
  String get repairReqMachine => 'مشین';

  @override
  String get repairReqChooseAsset => 'مشین منتخب کریں';

  @override
  String get repairReqSelect => 'منتخب کریں';

  @override
  String get repairReqChange => 'تبدیل کریں';

  @override
  String repairReqPlate(String plate) {
    return 'پلیٹ $plate';
  }

  @override
  String get repairReqErrAsset => 'وہ مشین منتخب کریں جس میں خرابی ہے۔';

  @override
  String get repairReqSite => 'سائٹ';

  @override
  String get repairReqSiteHint => 'مشین کی رجسٹرڈ سائٹ سے بھرا جاتا ہے';

  @override
  String get repairReqCategory => 'کیا خرابی ہے';

  @override
  String get repairReqDescription => 'خرابی بیان کریں';

  @override
  String get repairReqDescriptionHint => 'کیا ہوا، آپ کیا دیکھ یا سن رہے ہیں';

  @override
  String get repairReqErrDescription => 'بھیجنے سے پہلے خرابی بیان کریں۔';

  @override
  String get repairReqPriority => 'ترجیح';

  @override
  String get repairReqOdometer => 'اوڈومیٹر (کلومیٹر)';

  @override
  String get repairReqEngineHours => 'انجن کے گھنٹے';

  @override
  String get repairReqOptional => 'اختیاری';

  @override
  String get repairReqErrMeter =>
      'صفر یا اس سے زیادہ عدد درج کریں، یا خالی چھوڑ دیں۔';

  @override
  String get repairReqOnlineNote =>
      'یہ درخواست براہ راست ورکشاپ کو بھیجی جاتی ہے اور اس کے لیے کنکشن ضروری ہے۔ آر ایف آر نمبر دفتر جاری کرتا ہے۔';

  @override
  String get repairReqSubmit => 'مرمت کی درخواست بھیجیں';

  @override
  String get repairReqErrNoProfile =>
      'آپ کی پروفائل ابھی لوڈ نہیں ہوئی۔ کچھ دیر بعد دوبارہ کوشش کریں۔';

  @override
  String get repairReqErrOffline =>
      'کنکشن نہیں ہے۔ کچھ نہیں بھیجا گیا۔ آپ کی معلومات محفوظ ہیں، سگنل آنے پر دوبارہ بھیجیں۔';

  @override
  String get repairReqErrPermission =>
      'آپ کے اکاؤنٹ کو مرمت کی درخواست دینے کی اجازت نہیں ہے۔ اپنے منتظم سے رابطہ کریں۔';

  @override
  String get repairReqErrFailed =>
      'درخواست نہیں بھیجی جا سکی۔ آپ کی معلومات محفوظ ہیں، دوبارہ کوشش کریں۔';

  @override
  String get repairReqSentTitle => 'مرمت کی درخواست بھیج دی گئی';

  @override
  String repairReqSentWithNumber(String rfr) {
    return 'ورکشاپ کو یہ $rfr کے طور پر موصول ہو گئی ہے۔';
  }

  @override
  String get repairReqSentNoNumber =>
      'ورکشاپ کو یہ موصول ہو گئی ہے۔ دفتر آر ایف آر نمبر جاری کرے گا۔';

  @override
  String get repairReqAnother => 'ایک اور درخواست';

  @override
  String get repairReqDone => 'مکمل';

  @override
  String get repairReqSearchHint => 'اثاثہ، پلیٹ، قسم یا سائٹ سے تلاش کریں';

  @override
  String get repairReqNoAssets =>
      'آپ کے دائرہ کار میں کوئی مشین رجسٹرڈ نہیں ہے۔';

  @override
  String get repairReqNoMatch => 'اس تلاش سے کوئی مشین نہیں ملی۔';

  @override
  String repairReqRefineSearch(int n) {
    return '$n مشینیں ملیں۔ فہرست محدود کرنے کے لیے مزید لکھیں۔';
  }

  @override
  String get repairReqCachedList =>
      'آف لائن: اس ڈیوائس پر محفوظ فلیٹ دکھایا جا رہا ہے۔';

  @override
  String get registerTitle => 'اکاؤنٹ بنائیں';

  @override
  String get registerChecking => 'دیکھا جا رہا ہے کہ رجسٹریشن کھلی ہے یا نہیں';

  @override
  String get registerUnreachableTitle => 'سرور تک رسائی نہیں ہو سکی';

  @override
  String get registerUnreachableMessage =>
      'رجسٹریشن کے لیے کنکشن ضروری ہے۔ سگنل چیک کر کے دوبارہ کوشش کریں۔';

  @override
  String get registerClosedTitle => 'رجسٹریشن بند ہے';

  @override
  String get registerClosedMessage =>
      'اکاؤنٹ آپ کا منتظم بناتا ہے۔ دعوت کے لیے اپنے منتظم سے رابطہ کریں۔';

  @override
  String get registerBackToSignIn => 'سائن ان پر واپس جائیں';

  @override
  String get registerDoneTitle => 'اکاؤنٹ بن گیا';

  @override
  String get registerDoneMessage =>
      'آپ کا اکاؤنٹ منظوری کا منتظر ہے۔ منتظم آپ کا کردار اور سائٹ مقرر کرے گا، پھر آپ سائن ان کر سکیں گے۔';

  @override
  String get registerIntro =>
      'اپنے صارف نام اور ملازم آئی ڈی سے اکاؤنٹ کی درخواست دیں۔ منتظم اسے منظور کر کے آپ کا کردار اور سائٹ مقرر کرتا ہے۔';

  @override
  String get registerFullName => 'پورا نام';

  @override
  String get registerOptional => 'اختیاری';

  @override
  String get registerUsername => 'صارف نام';

  @override
  String get registerUsernameHelp =>
      'کم از کم 3 حروف: حروف، اعداد، نقطہ، انڈر اسکور یا ہائفن';

  @override
  String get registerEmployeeId => 'ملازم آئی ڈی';

  @override
  String get registerPassword => 'پاس ورڈ';

  @override
  String registerPasswordHelp(int n) {
    return 'کم از کم $n حروف';
  }

  @override
  String get registerConfirm => 'پاس ورڈ کی تصدیق';

  @override
  String get registerShowPassword => 'پاس ورڈ دکھائیں';

  @override
  String get registerHidePassword => 'پاس ورڈ چھپائیں';

  @override
  String get registerApprovalNote =>
      'یہاں آپ کردار یا سائٹ منتخب نہیں کر سکتے۔ نئے اکاؤنٹ منتظم کی منظوری تک زیر التوا رہتے ہیں۔';

  @override
  String get registerSubmit => 'اکاؤنٹ کی درخواست کریں';

  @override
  String get registerHaveAccount => 'پہلے سے اکاؤنٹ ہے؟ سائن ان کریں';

  @override
  String get registerErrUsernameShort =>
      'کم از کم 3 حروف کا صارف نام درج کریں۔';

  @override
  String get registerErrUsernameChars =>
      'صرف حروف، اعداد، نقطہ، انڈر اسکور یا ہائفن استعمال کریں۔';

  @override
  String get registerErrEmployeeId => 'اپنی ملازم آئی ڈی درج کریں۔';

  @override
  String registerErrPasswordShort(int n) {
    return 'پاس ورڈ کم از کم $n حروف کا ہونا چاہیے۔';
  }

  @override
  String get registerErrMismatch => 'پاس ورڈ ایک جیسے نہیں ہیں۔';

  @override
  String get registerErrTaken =>
      'یہ صارف نام یا ملازم آئی ڈی پہلے سے استعمال میں ہے۔ کوئی اور منتخب کریں۔';

  @override
  String get registerErrOffline =>
      'کنکشن نہیں ہے۔ آپ کا اکاؤنٹ نہیں بنا۔ سگنل آنے پر دوبارہ کوشش کریں۔';

  @override
  String get registerErrFailed => 'آپ کا اکاؤنٹ نہیں بن سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get loginCreateAccount => 'اکاؤنٹ بنائیں';

  @override
  String get loginCompanyCodeHelp =>
      'کیا آپ دعوت کے ذریعے کسی دوسری کمپنی میں شامل ہوئے ہیں؟ کمپنی کوڈ، پھر سلیش اور پھر اپنا یوزر نیم لکھ کر سائن اِن کریں، مثلاً ACME/ali۔';

  @override
  String get accAssessmentLoadFailed => 'جائزہ لوڈ نہیں ہو سکا';

  @override
  String get accSafetyAndMobility => 'حفاظت اور نقل و حرکت';

  @override
  String get accSafeToMove => 'منتقل کرنا محفوظ ہے';

  @override
  String get accRecoveryTowRequired => 'ریکوری / ٹوئنگ درکار';

  @override
  String get accVehicleOffRoad => 'گاڑی سڑک سے باہر (VOR)';

  @override
  String get accDamageAssessment => 'نقصان کا جائزہ';

  @override
  String accDamageAreaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count حصے',
      one: '1 حصہ',
    );
    return '$_temp0';
  }

  @override
  String get accNoDamageAreas =>
      'اس کیس پر ابھی تک نقصان کا کوئی حصہ نشان زد نہیں کیا گیا۔';

  @override
  String get accLabourAndPartsEstimate => 'مزدوری اور پرزوں کا تخمینہ';

  @override
  String get accLabourHours => 'مزدوری کے گھنٹے';

  @override
  String get accLabourEstimate => 'مزدوری کا تخمینہ';

  @override
  String get accPartsEstimate => 'پرزوں کا تخمینہ';

  @override
  String get accTotalPreliminaryEstimate => 'کل ابتدائی تخمینہ';

  @override
  String get accPartsAvailable => 'دستیاب پرزے';

  @override
  String get accSpecialOrder => 'خصوصی آرڈر';

  @override
  String get accPartsAvailability => 'پرزوں کی دستیابی';

  @override
  String get accRepairRouteRecommendation => 'مرمت کے راستے کی سفارش';

  @override
  String get accTotalLossPossible => 'مکمل نقصان ممکن';

  @override
  String get accSelectedWorkshop => 'منتخب ورکشاپ';

  @override
  String get accCity => 'شہر';

  @override
  String get accExpectedDurationDays => 'متوقع مدت (دن)';

  @override
  String get accQuotationStatus => 'کوٹیشن کی حالت';

  @override
  String accRequiredAttachments(int count) {
    return 'لازمی منسلکات ($count)';
  }

  @override
  String get accAttachVendorQuotation =>
      'بیرونی ورکشاپ کو بھیجنے کے لیے وینڈر کی کوٹیشن منسلک کریں۔';

  @override
  String get accAfterSubmitNotify => 'جمع کرانے کے بعد اطلاع';

  @override
  String get accSaveAssessment => 'جائزہ محفوظ کریں';

  @override
  String get accAssessmentSubmitted => 'جائزہ جمع ہو گیا';

  @override
  String get accSubmitAssessment => 'جائزہ جمع کریں اور آگے بھیجیں';

  @override
  String get accSubmissionNeedsQuotation =>
      'بیرونی راستے کے لیے جمع کرانے میں وینڈر کی کوٹیشن درکار ہے۔';

  @override
  String accFieldsNotStored(String fields) {
    return 'یہ فیلڈز سرور پر محفوظ نہیں ہو سکیں: $fields۔';
  }

  @override
  String accAssessmentRouted(String route) {
    return 'جائزہ جمع ہو کر $route کو بھیج دیا گیا۔';
  }

  @override
  String get accAssessmentSaved => 'جائزہ محفوظ ہو گیا۔';

  @override
  String accDocumentAttached(String document) {
    return '$document منسلک ہو گئی۔';
  }

  @override
  String get accKm => 'کلومیٹر';

  @override
  String accKmValue(String km) {
    return '$km کلومیٹر';
  }

  @override
  String get accPlate => 'نمبر پلیٹ';

  @override
  String get accSiteLocation => 'سائٹ · مقام';

  @override
  String accViewDamageMap(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'نقصان کا نقشہ دیکھیں · $count حصے',
      one: 'نقصان کا نقشہ دیکھیں · 1 حصہ',
    );
    return '$_temp0';
  }

  @override
  String get accActionNotAssessed => 'کارروائی: ابھی جائزہ نہیں لیا گیا';

  @override
  String accActionValue(String value) {
    return 'کارروائی: $value';
  }

  @override
  String get accRecommended => 'تجویز کردہ';

  @override
  String accUploadNamedDocument(String document) {
    return '$document اپ لوڈ کریں';
  }

  @override
  String get accClaimLoadFailed => 'دعویٰ لوڈ نہیں ہو سکا';

  @override
  String get accClaimExternalRepairBanner => 'بیرونی مرمت کا جائزہ';

  @override
  String get accClaimDocumentPackage => 'دعوے کی دستاویزات کا پیکج';

  @override
  String get accClaimRegistrationLocked =>
      'تمام لازمی دستاویزات مکمل ہونے پر دعوے کا اندراج کھل جائے گا۔';

  @override
  String accRequestDocument(String document) {
    return '$document کی درخواست کریں';
  }

  @override
  String get accUploadDocument => 'دستاویز اپ لوڈ کریں';

  @override
  String get accClaimRegistration => 'دعوے کا اندراج';

  @override
  String get accInsurer => 'بیمہ کمپنی';

  @override
  String get accPolicyNo => 'پالیسی نمبر';

  @override
  String get accClaimNumber => 'دعویٰ نمبر';

  @override
  String get accClaimNumberAuto => 'اندراج کے بعد خودکار طور پر بنے گا';

  @override
  String get accLiability => 'ذمہ داری';

  @override
  String get accGccLiabilityPct => 'GCC کی ذمہ داری %';

  @override
  String get accClaimAmount => 'دعوے کی رقم';

  @override
  String get accDeductible => 'کٹوتی';

  @override
  String get accNetClaimable => 'قابل دعویٰ خالص رقم';

  @override
  String get accClaimRegistered => 'دعویٰ بیمہ کمپنی کے پاس درج ہو گیا';

  @override
  String get accRegisterClaim => 'بیمہ کمپنی کے پاس دعویٰ درج کریں';

  @override
  String get accClaimEnableWhenComplete =>
      'تمام لازمی دستاویزات مکمل ہونے پر فعال ہوگا۔';

  @override
  String get accPaymentAndRecovery => 'ادائیگی اور وصولی';

  @override
  String get accApprovedAmount => 'منظور شدہ رقم';

  @override
  String get accRecoveredAmount => 'وصول شدہ رقم';

  @override
  String get accOutstanding => 'بقایا';

  @override
  String get accRecoverySource => 'وصولی کا ذریعہ';

  @override
  String get accRecoverySourceHint => 'بیمہ کمپنی، تیسرا فریق، ڈرائیور';

  @override
  String get accLastUpdated => 'آخری تازہ کاری';

  @override
  String get accSaveRecovery => 'وصولی محفوظ کریں';

  @override
  String get accUpdateRecovery => 'وصولی کی رقم اپ ڈیٹ کریں';

  @override
  String get accRegisterClaimFirst => 'پہلے دعویٰ درج کریں۔';

  @override
  String get accRecoveryEditableNote =>
      'کیس کی آپریشنل بندش کے بعد بھی وصولی کی رقوم قابل ترمیم رہتی ہیں۔ ہر ترمیم کا وقت درج اور آڈٹ ہوتا ہے۔';

  @override
  String get accAfterRegistrationNotify => 'اندراج کے بعد اطلاع';

  @override
  String get accClaimNotificationIncludes =>
      'اطلاع میں دعویٰ نمبر، دستاویزات کی حالت، دعوے کی رقم اور اگلا قدم شامل ہے۔';

  @override
  String get accSaveClaimDraft => 'دعوے کا مسودہ محفوظ کریں';

  @override
  String get accCompleteDocuments => 'دستاویزات مکمل کریں';

  @override
  String accCommandCenterMonitoring(String owner) {
    return '$owner مقررہ مدت اور نامکمل دستاویزات کی نگرانی کر رہا ہے۔';
  }

  @override
  String accCommandCenterRole(String role) {
    return '$role (کمانڈ سینٹر)';
  }

  @override
  String get accClaimDraftSaved =>
      'دعوے کا مسودہ اس ڈیوائس پر محفوظ ہو گیا۔ کچھ بھیجا نہیں گیا۔';

  @override
  String accDocumentRequestLogged(String document) {
    return '$document کی درخواست کیس میں درج ہو گئی۔';
  }

  @override
  String get accWhichDocument => 'یہ کون سی دستاویز ہے؟';

  @override
  String accDocumentUploaded(String document) {
    return '$document دعوے کے پیکج میں اپ لوڈ ہو گئی۔';
  }

  @override
  String get accClaimRegisterMissing =>
      'پہلے بیمہ کمپنی، پالیسی نمبر اور دعوے کی رقم درج کریں۔';

  @override
  String accRegisterClaimConfirm(
      String claimNo, String insurer, String policyNo) {
    return 'پالیسی $policyNo کے تحت $insurer کے لیے دعویٰ $claimNo کیس میں درج ہو جائے گا۔ ایپ سے اسے واپس نہیں لیا جا سکتا۔';
  }

  @override
  String get accRegister => 'درج کریں';

  @override
  String accClaimRegisteredSnack(String claimNo) {
    return 'دعویٰ $claimNo بیمہ کمپنی کے پاس درج ہو گیا۔';
  }

  @override
  String get accRecoveryMissing => 'وصول شدہ رقم اور اس کا ذریعہ درج کریں۔';

  @override
  String get accRecoveryRecorded => 'وصولی درج ہو گئی۔';

  @override
  String accOptionalSuffix(String label) {
    return '$label (اختیاری)';
  }

  @override
  String get accIntakeFleetMasterLockNote =>
      'یہ تفصیلات فلیٹ ریکارڈ سے لی گئی ہیں اور یہاں تبدیل نہیں ہو سکتیں۔ اگر کوئی تفصیل غلط ہو تو براہ کرم فلیٹ سسٹم میں اسے اپ ڈیٹ کریں۔';

  @override
  String get accIntakeIncidentSiteHelp =>
      'اس واقعے کی سائٹ / مقام منتخب کریں۔ یہ اثاثے کی بنیادی سائٹ سے مختلف ہو سکتی ہے۔';

  @override
  String get accIntakeAssetNo => 'اثاثہ نمبر';

  @override
  String get accIntakeVehicleType => 'گاڑی کی قسم';

  @override
  String get accIntakeMakeModel => 'میک / ماڈل';

  @override
  String get accIntakeHomeSite => 'سائٹ (بنیادی)';

  @override
  String get accIntakeCountry => 'ملک';

  @override
  String get accIntakeCurrentMeter => 'موجودہ میٹر';

  @override
  String get accIntakeStatus => 'حالت';

  @override
  String get accIntakeAssetLoaded => 'اثاثہ فلیٹ ریکارڈ سے لوڈ ہو گیا';

  @override
  String get accIntakeAutoFilled => 'فلیٹ ریکارڈ سے خودکار طور پر بھرا گیا';

  @override
  String get accIntakeWhereOccurred => 'واقعہ کہاں پیش آیا؟';

  @override
  String get accIntakeSiteHint => 'سائٹ یا مقام کا نام';

  @override
  String accIntakeHomeSiteChip(String site) {
    return '$site (بنیادی)';
  }

  @override
  String accIntakeRequiredPhotos(int done, int total) {
    return '$total میں سے $done لازمی تصاویر';
  }

  @override
  String accIntakeMissingCount(int count) {
    return '$count باقی';
  }

  @override
  String get accIntakeAttachedOnDevice => 'اس ڈیوائس پر منسلک';

  @override
  String accIntakeRequiredCategory(String category) {
    return '$category · لازمی';
  }

  @override
  String get accIntakeRemovePhoto => 'تصویر ہٹائیں';

  @override
  String get accIntakeSupportingDocuments => 'معاون دستاویزات';

  @override
  String get accIntakeSupportingDocumentsHelp =>
      'جو ابھی دستیاب ہے منسلک کریں۔ کیس کے جائزے کے دوران راستے اور ملک کے اصول مزید کا تقاضا کر سکتے ہیں۔';

  @override
  String get accIntakeOptionalAtIntake => 'اندراج کے وقت اختیاری';

  @override
  String get accIntakeRemoveAttachment => 'منسلکہ ہٹائیں';

  @override
  String get accIntakeAttachDocumentPhoto => 'دستاویز کی تصویر منسلک کریں';

  @override
  String get accYes => 'ہاں';

  @override
  String get accNo => 'نہیں';

  @override
  String get accCaseSummaryTitle => 'حادثے کے کیس کا خلاصہ';

  @override
  String accCaseSummaryGenerated(String date) {
    return 'تیار کردہ $date';
  }

  @override
  String get accCaseSummaryWorkstreams => 'کیس کے ورک اسٹریمز';

  @override
  String get accCaseSummaryWorkstreamColumn => 'ورک اسٹریم';

  @override
  String get accCaseSummaryTeamColumn => 'ٹیم';

  @override
  String get accCaseSummaryStatusColumn => 'حالت';

  @override
  String get accCaseSummaryProgressColumn => 'پیش رفت';

  @override
  String get accCaseSummaryOverallCompletion => 'مجموعی تکمیل';

  @override
  String get accCaseSummaryEvidencePhotos => 'ثبوت کی تصاویر';

  @override
  String get accCaseSummaryShare => 'کیس کا خلاصہ PDF شیئر کریں';

  @override
  String get accCaseSummaryShareFailed =>
      'کیس کا خلاصہ شیئر نہیں ہو سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get accCaseSummarySharedInEnglish =>
      'عربی فونٹ لوڈ نہیں ہو سکا، اس لیے خلاصہ انگریزی میں شیئر کیا گیا۔';

  @override
  String get accReportDraftRestoreFailed =>
      'محفوظ رپورٹ کا مسودہ بحال نہیں ہو سکا۔ آپ کا محفوظ ڈیٹا تبدیل نہیں ہوا۔';

  @override
  String get accWorkspaceLoading =>
      'آپ کا ورک اسپیس ابھی لوڈ ہو رہا ہے۔ دوبارہ کوشش کریں۔';

  @override
  String get accReportDraftSaveFailed =>
      'یہ ڈیوائس مسودہ محفوظ نہیں کر سکی۔ پہلے سے محفوظ کچھ بھی تبدیل نہیں ہوا۔ دوبارہ کوشش کریں۔';

  @override
  String get accReportUseScannedAsset =>
      'مطابقت رکھنے والا فلیٹ ریکارڈ منتخب کرنے کے لیے اسکین شدہ اثاثہ نمبر استعمال کریں۔';

  @override
  String get accReportAddCloseUpPhoto => 'قریبی تصویر شامل کریں';

  @override
  String get accReportTakePhoto => 'تصویر لیں';

  @override
  String get accReportChooseGallery => 'گیلری سے منتخب کریں';

  @override
  String get accReportQueued => 'رپورٹ آف لائن قطار میں محفوظ ہو گئی۔';

  @override
  String get accReportQueuedWithNotes =>
      'رپورٹ قطار میں شامل ہو گئی۔ کچھ غیر معاون اختیاری فیلڈز اندراج کے نوٹس میں رکھی گئیں۔';

  @override
  String get accReportStepAssetSubtitle =>
      'اس واقعے میں شامل فلیٹ اثاثہ منتخب کریں۔';

  @override
  String get accReportStepIncidentSubtitle => 'درج کریں کب، کہاں اور کیا ہوا۔';

  @override
  String get accReportStepPeopleSubtitle =>
      'موقع پر درکار صرف افراد، حفاظت، نجم اور تیسرے فریق سے متعلق حقائق درج کریں۔';

  @override
  String get accReportStepEvidenceSubtitle =>
      'ہر نشان زدہ نقصان والے حصے کے لیے ایک منظر کی تصویر اور ایک قریبی تصویر شامل کریں۔ معاون دستاویزات اندراج کے وقت اختیاری ہیں۔';

  @override
  String get accReportStepDocumentsSubtitle =>
      'دستیاب معاون دستاویزات شامل کریں۔ اندراج کے وقت اختیاری۔';

  @override
  String get accReportStepReviewSubtitle =>
      'رپورٹ کو اچھی طرح چیک کریں اور فلیٹ تصدیق کو بھیجیں۔ اختیاری دستاویزات اس جمع کرانے کو کبھی نہیں روکتیں۔';

  @override
  String get accReportScanCode => 'QR / بارکوڈ اسکین کریں';

  @override
  String accReportMatchingAssets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مطابق اثاثے',
      one: '1 مطابق اثاثہ',
    );
    return '$_temp0';
  }

  @override
  String get accReportNoMatchingAsset => 'کوئی مطابق فلیٹ اثاثہ نہیں';

  @override
  String accReportMatchOverflow(int shown, int total, int hidden) {
    return '$total میں سے پہلے $shown نتائج دکھائے جا رہے ہیں۔ مزید $hidden نتائج ہیں، اپنی تلاش بہتر کریں۔';
  }

  @override
  String get accReportSavedFleetData => 'محفوظ فلیٹ ڈیٹا دکھایا جا رہا ہے';

  @override
  String get accReportChangeAsset => 'اثاثہ تبدیل کریں';

  @override
  String get accReportManualAsset => 'اثاثہ نمبر (دستی متبادل)';

  @override
  String get accReportManualAssetHint =>
      'صرف اس وقت استعمال کریں جب فلیٹ میں مطابقت دستیاب نہ ہو';

  @override
  String get accReportMeterAtIncident => 'واقعے کے وقت میٹر';

  @override
  String get accReportMeterHint => 'اوڈومیٹر یا گھنٹہ میٹر کی ریڈنگ';

  @override
  String accReportMeterFleetMaster(String km) {
    return 'فلیٹ ریکارڈ: $km کلومیٹر';
  }

  @override
  String get accReportRoadLocation => 'سڑک / درست مقام';

  @override
  String get accReportIncidentDate => 'واقعے کی تاریخ';

  @override
  String get accReportIncidentTime => 'واقعے کا وقت';

  @override
  String get accReportIncidentSite => 'واقعے کی سائٹ';

  @override
  String get accReportIncidentSiteHelper =>
      'قابل ترمیم واقعے کی سائٹ؛ فلیٹ کی مقفل بنیادی سائٹ سے الگ۔';

  @override
  String get accReportRoadLocationHint =>
      'گیٹ، سڑک، پروجیکٹ کا علاقہ یا GPS کی تفصیل';

  @override
  String get accReportEventType => 'واقعے کی قسم';

  @override
  String get accReportSelectEventType => 'واقعے کی قسم منتخب کریں';

  @override
  String get accReportInitialSeverity => 'ابتدائی شدت';

  @override
  String get accSeverityMinor => 'معمولی';

  @override
  String get accSeverityModerate => 'درمیانہ';

  @override
  String get accSeverityMajorSevere => 'بڑا / شدید';

  @override
  String get accSeverityFatal => 'جان لیوا';

  @override
  String get accReportWhatHappened => 'کیا ہوا؟';

  @override
  String get accReportWhatHappenedHint =>
      'واقعات کی ترتیب اور فوری حالات بیان کریں';

  @override
  String get accReportDriverName => 'ڈرائیور کا نام';

  @override
  String get accReportDriverId => 'ڈرائیور کا ملازمت / لائسنس نمبر';

  @override
  String get accReportPassengersInvolved => 'کیا مسافر شامل تھے؟';

  @override
  String get accReportPassengerCount => 'مسافروں کی تعداد';

  @override
  String get accReportPassengerDetails => 'مسافروں کی تفصیلات';

  @override
  String get accReportInjuries => 'کیا کوئی زخمی ہوا؟';

  @override
  String get accReportInjuryCount => 'زخمیوں کی تعداد';

  @override
  String get accReportInjuryDetails => 'چوٹوں کی تفصیلات';

  @override
  String get accReportEmergencyServices => 'کیا ہنگامی خدمات سے رابطہ کیا گیا؟';

  @override
  String get accReportEmergencyDetails => 'ہنگامی ردعمل کی تفصیلات';

  @override
  String get accReportVehicleMovable => 'کیا گاڑی حرکت کر سکتی ہے؟';

  @override
  String get accReportRecoveryRequired => 'کیا ریکوری / ٹوئنگ درکار ہے؟';

  @override
  String get accReportSafeToOperate => 'کیا گاڑی چلانے کے لیے محفوظ ہے؟';

  @override
  String get accReportThirdPartyInvolved => 'کیا کوئی تیسرا فریق شامل تھا؟';

  @override
  String get accReportThirdPartyName => 'تیسرے فریق کا نام';

  @override
  String get accReportThirdPartyVehicle => 'تیسرے فریق کی گاڑی';

  @override
  String get accReportThirdPartyPlate => 'تیسرے فریق کی نمبر پلیٹ';

  @override
  String get accReportThirdPartyContact => 'تیسرے فریق کا رابطہ';

  @override
  String get accReportThirdPartyInsurer => 'تیسرے فریق کی بیمہ کمپنی';

  @override
  String get accReportThirdPartyInvoice => 'کیا تیسرے فریق کی رسید دستیاب ہے؟';

  @override
  String get accReportThirdPartyInvoiceHelper =>
      'یہ اختیاری ہے۔ اگر دستیاب ہو تو صرف رسید نمبر درج کریں؛ انشورنس ٹیم بعد میں فائل منگوا سکتی ہے۔';

  @override
  String get accReportThirdPartyInvoiceNumber => 'تیسرے فریق کی رسید کا نمبر';

  @override
  String get accReportNajmOpened => 'کیا نجم کیس کھولا گیا؟';

  @override
  String get accReportNajmHelper =>
      'صرف اس وقت درج کریں جب اس واقعے پر نجم لاگو ہو۔';

  @override
  String get accReportNajmReference => 'نجم حوالہ';

  @override
  String get accReportWitnessDetails => 'گواہوں کی تفصیلات';

  @override
  String get accReportImmediateAction => 'فوری طور پر کی گئی کارروائی';

  @override
  String get accReportAdditionalNotes => 'اضافی نوٹس';

  @override
  String get accReportReadyToSubmit => 'جمع کرانے کے لیے تیار';

  @override
  String get accReportMissingBeforeSubmit => 'جمع کرانے سے پہلے کمی';

  @override
  String get accReportComplete => 'مکمل';

  @override
  String get accNotRecorded => 'درج نہیں';

  @override
  String get accNotAnswered => 'جواب نہیں دیا گیا';

  @override
  String get accReportReviewAsset => 'اثاثہ';

  @override
  String get accReportReviewIncident => 'واقعہ';

  @override
  String get accReportReviewDateTime => 'تاریخ اور وقت';

  @override
  String get accReportReviewSiteLocation => 'سائٹ / مقام';

  @override
  String get accReportReviewWhatHappened => 'کیا ہوا';

  @override
  String get accReportReviewPeople => 'افراد';

  @override
  String accReportReviewPeopleValue(String driver, String injuries) {
    return 'ڈرائیور $driver · چوٹیں $injuries';
  }

  @override
  String get accReportReviewDamageMarks => 'نقصان کے نشانات';

  @override
  String get accReportReviewFocusedPhotos => 'مخصوص تصاویر';

  @override
  String accReportReviewPhotosValue(int done, int total) {
    return '$total میں سے $done';
  }

  @override
  String get accReportReviewOptionalDocuments => 'اختیاری دستاویزات';

  @override
  String accReportReviewAttachedValue(int count) {
    return '$count منسلک';
  }

  @override
  String get accReportWorkflowResolvesOnSync =>
      'جب یہ قطار میں موجود رپورٹ مطابقت پائے گی تو ترتیب شدہ حادثہ ورک فلو وصول کنندگان، راستہ اور ابتدائی مقررہ مدت طے کرے گا۔';

  @override
  String get accReportDraftAutoSaves => 'مسودہ ڈیوائس پر خودکار محفوظ ہوتا ہے';

  @override
  String get accReportDraftUnsaved => 'غیر محفوظ تبدیلیاں';

  @override
  String get accReportDraftSaving => 'مسودہ محفوظ ہو رہا ہے…';

  @override
  String get accReportDraftSaved => 'مسودہ ڈیوائس پر محفوظ ہو گیا';

  @override
  String accReportDraftSavedAt(String time) {
    return 'مسودہ ڈیوائس پر محفوظ ہو گیا · $time';
  }

  @override
  String get accReportDraftSaveFailedShort => 'مسودہ محفوظ نہیں ہو سکا';

  @override
  String get accReportDraftRestoring => 'محفوظ مسودہ بحال ہو رہا ہے…';

  @override
  String get accReportSaveAndExit => 'محفوظ کریں اور باہر نکلیں';

  @override
  String get accReportBack => 'واپس';

  @override
  String get accReportSubmit => 'حادثہ جمع کریں';

  @override
  String get accReportContinueToIncident => 'واقعے کی تفصیلات پر جائیں';

  @override
  String get accReportContinueToEvidence => 'ثبوت پر جائیں';

  @override
  String get accReportSaveAndContinue => 'محفوظ کریں اور جاری رکھیں';

  @override
  String accReportFleetResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count فلیٹ نتائج · اثاثہ، فلیٹ، پلیٹ، قسم، میک، ماڈل یا سائٹ سے تلاش کریں',
      one:
          '1 فلیٹ نتیجہ · اثاثہ، فلیٹ، پلیٹ، قسم، میک، ماڈل یا سائٹ سے تلاش کریں',
    );
    return '$_temp0';
  }

  @override
  String get accTypeCollision => 'تصادم';

  @override
  String get accTypeRollover => 'الٹ جانا';

  @override
  String get accTypeRearEnd => 'پیچھے سے ٹکر';

  @override
  String get accTypeSideSwipe => 'پہلو سے رگڑ';

  @override
  String get accTypeReversing => 'ریورس کرتے ہوئے';

  @override
  String get accTypeFire => 'آگ';

  @override
  String get accTypeVandalism => 'توڑ پھوڑ';

  @override
  String get accTypeWeather => 'موسم';

  @override
  String get accTypeTyreFailure => 'ٹائر کی خرابی';

  @override
  String get accTypeMechanical => 'مکینیکل';

  @override
  String get accTypeNearMiss => 'بال بال بچاؤ';

  @override
  String get accTypePropertyDamage => 'املاک کو نقصان';

  @override
  String get accTypeOther => 'دیگر';

  @override
  String get accNotSet => 'مقرر نہیں';

  @override
  String get accErrorFileUnsupported => 'یہ فائل قابل قبول نہیں۔';

  @override
  String get accErrorCheckValues => 'اقدار چیک کریں اور دوبارہ کوشش کریں۔';

  @override
  String get accErrorGeneric => 'کچھ غلط ہو گیا۔ براہ کرم دوبارہ کوشش کریں۔';

  @override
  String accNotifyForVisibility(String role) {
    return '$role (صرف اطلاع کے لیے)';
  }

  @override
  String get accTakePhoto => 'تصویر لیں';

  @override
  String get accChooseDeviceFile => 'ڈیوائس سے فائل منتخب کریں';

  @override
  String get accDhDispatchHandover => 'روانگی اور حوالگی';

  @override
  String get accDhRepairRoute => 'مرمت کا راستہ';

  @override
  String get accDhDispatchStatus => 'روانگی کی حالت';

  @override
  String get accDhTransitElapsed => 'سفر کا گزرا وقت';

  @override
  String get accDhVendorRepairSla => 'وینڈر مرمت کی مدت';

  @override
  String get accDhSlaUnavailable => 'مدت دستیاب نہیں';

  @override
  String get accDhVendorSlaStartsOnlyAfterSigned =>
      'وینڈر کی مدت صرف دستخط شدہ وصولی کے بعد شروع ہوتی ہے۔';

  @override
  String get accDhTheSlaClockStartsWhenThe =>
      'مدت کا وقت تب شروع ہوتا ہے جب ورکشاپ گاڑی کی وصولی پر دستخط کرے۔';

  @override
  String get accDhRetry => 'دوبارہ کوشش کریں';

  @override
  String get accDhDispatchLegsAreNotProvisionedOn =>
      'روانگی کے ریکارڈ اس ڈیٹا بیس میں ابھی فراہم نہیں کیے گئے۔ مائیگریشن لاگو ہونے تک تفصیلات درج نہیں ہو سکتیں۔';

  @override
  String get accDhVendorContactFieldsAreNotProvisioned =>
      'وینڈر رابطہ فیلڈز ابھی فراہم نہیں؛ صرف ورکشاپ کا نام محفوظ ہوتا ہے۔';

  @override
  String get accDhAfterAcceptanceVendorCanAddInspection =>
      'قبولیت کے بعد وینڈر اپنے ورک اسپیس میں معائنہ، کوٹیشن، پرزے، شیڈول اور پیش رفت شامل کر سکتا ہے۔ PO صرف کوٹیشن کے جائزے اور منظوری کے بعد بنتا ہے۔';

  @override
  String get accDhOpenCaseTimeline => 'کیس ٹائم لائن کھولیں';

  @override
  String get accDhOpenWorkshopAssessment => 'ورکشاپ تشخیص کھولیں';

  @override
  String get accDhNotStarted => 'شروع نہیں ہوئی';

  @override
  String get accDhMet => 'پوری ہوئی';

  @override
  String get accDhBreached => 'خلاف ورزی';

  @override
  String get accDhPaused => 'موقوف';

  @override
  String get accDhRunning => 'جاری';

  @override
  String get accDhCancelled => 'منسوخ';

  @override
  String get accDhStartedNoSlaTarget => 'شروع، کوئی ہدف نہیں';

  @override
  String get accDhDestinationAndVendor => 'منزل اور وینڈر';

  @override
  String get accDhWorkshopName => 'ورکشاپ کا نام';

  @override
  String get accDhCity => 'شہر';

  @override
  String get accDhVendorContactName => 'رابطہ کا نام';

  @override
  String get accDhPhone => 'فون';

  @override
  String get accDhEmail => 'ای میل';

  @override
  String get accDhWorkshopRegistrationTaxNo => 'ورکشاپ رجسٹریشن / ٹیکس نمبر';

  @override
  String get accDhAssignedVendorInspector => 'مقررہ وینڈر معائنہ کار';

  @override
  String get accDhUnassigned => 'غیر مقرر';

  @override
  String get accDhEditVendorDetails => 'وینڈر کی تفصیلات بدلیں';

  @override
  String get accDhContactWorkshop => 'ورکشاپ سے رابطہ';

  @override
  String get accDhCancel => 'منسوخ';

  @override
  String get accDhSaveVendor => 'وینڈر محفوظ کریں';

  @override
  String get accDhDispatchDetails => 'روانگی کی تفصیلات';

  @override
  String get accDhSentBy => 'روانہ کرنے والا';

  @override
  String get accDhDeparture => 'روانگی';

  @override
  String get accDhCarrier => 'ٹرانسپورٹر';

  @override
  String get accDhDriver => 'ڈرائیور';

  @override
  String get accDhRecoveryVehicle => 'ریکوری گاڑی';

  @override
  String get accDhOrigin => 'روانگی کی جگہ';

  @override
  String get accDhDestination => 'منزل';

  @override
  String get accDhEstimatedArrival => 'متوقع آمد';

  @override
  String get accDhLiveStatus => 'موجودہ حالت';

  @override
  String get accDhRecordDispatch => 'روانگی درج کریں';

  @override
  String get accDhOdometerKm => 'اوڈومیٹر (کلومیٹر)';

  @override
  String get accDhEngineHours => 'انجن کے گھنٹے';

  @override
  String get accDhFuel => 'ایندھن %';

  @override
  String get accDhKeys => 'چابیاں';

  @override
  String get accDhDocumentsSentOnePerLine =>
      'ارسال کردہ دستاویزات (ہر سطر میں ایک)';

  @override
  String get accDhAccessoriesChecklistOnePerLine =>
      'لوازمات / چیک لسٹ (ہر سطر میں ایک)';

  @override
  String get accDhOutgoingDamagePhotos => 'روانگی کے نقصان کی تصاویر';

  @override
  String get accDhOutgoingConditionSignedBy => 'روانگی کی حالت پر دستخط کنندہ';

  @override
  String get accDhOutgoingSignature => 'روانگی کے دستخط';

  @override
  String get accDhSaveDispatch => 'روانگی محفوظ کریں';

  @override
  String get accDhVehicleHandoverCondition => 'حوالگی کے وقت گاڑی کی حالت';

  @override
  String get accDhOdometer => 'اوڈومیٹر';

  @override
  String get accDhFuel2 => 'ایندھن';

  @override
  String get accDhDocumentsSent => 'ارسال کردہ دستاویزات';

  @override
  String get accDhDocuments => 'دستاویزات';

  @override
  String get accDhAccessoriesChecklist => 'لوازمات / چیک لسٹ';

  @override
  String get accDhItems => 'اشیاء';

  @override
  String get accDhPhotos => 'تصاویر';

  @override
  String get accDhWorkshopReceipt => 'ورکشاپ کی وصولی';

  @override
  String get accDhCompletedByVendor => 'وینڈر نے مکمل کیا';

  @override
  String get accDhArrived => 'آمد';

  @override
  String get accDhReceivedBy => 'وصول کنندہ';

  @override
  String get accDhIncomingOdometer => 'آمد کا اوڈومیٹر';

  @override
  String get accDhIncomingEngineHours => 'آمد کے انجن گھنٹے';

  @override
  String get accDhIncomingFuel => 'آمد کا ایندھن';

  @override
  String get accDhConditionMatchesDispatch => 'حالت روانگی سے مطابقت رکھتی ہے';

  @override
  String get accDhYes => 'ہاں';

  @override
  String get accDhNo => 'نہیں';

  @override
  String get accDhAdditionalDamageRemarks => 'اضافی نقصان / تبصرے';

  @override
  String get accDhReceivingPhotos => 'وصولی کی تصاویر';

  @override
  String get accDhCustodyAccepted => 'تحویل قبول';

  @override
  String get accDhVendorReceiverSignature => 'وینڈر وصول کنندہ کے دستخط';

  @override
  String get accDhSenderDriverSignature => 'بھیجنے والے / ڈرائیور کے دستخط';

  @override
  String get accDhCompletedByVendor2 => 'وینڈر مکمل کرے گا';

  @override
  String get accDhNoDispatchLegIsRecordedYet =>
      'ابھی کوئی روانگی درج نہیں۔ پہلے روانگی درج کریں؛ وصولی اسی پر دستخط ہوتی ہے۔';

  @override
  String get accDhArrivedDateTime => 'آمد کی تاریخ / وقت *';

  @override
  String get accDhReceivedByName => 'وصول کنندہ (نام) *';

  @override
  String get accDhDesignation => 'عہدہ *';

  @override
  String get accDhIncomingOdometerKm => 'آمد کا اوڈومیٹر';

  @override
  String get accDhIncomingFuel2 => 'آمد کا ایندھن %';

  @override
  String get accDhUploadReceivingPhotos => 'وصولی کی تصاویر اپ لوڈ کریں *';

  @override
  String get accDhUploadSignedHandoverPaper =>
      'دستخط شدہ حوالگی کاغذ اپ لوڈ کریں *';

  @override
  String get accDhVendorReceiverSignature2 => 'وینڈر وصول کنندہ کے دستخط *';

  @override
  String get accDhSenderDriverSignatureCaptured =>
      'بھیجنے والے / ڈرائیور کے دستخط (ریکارڈ شدہ)';

  @override
  String get accDhIAcceptCustodyOfThisVehicle =>
      'میں اس گاڑی کی تحویل قبول کرتا ہوں';

  @override
  String get accDhSignAndAcceptVehicle => 'دستخط کرکے گاڑی قبول کریں';

  @override
  String get accDhCompleteAllRequiredFieldsToEnable =>
      'فعال کرنے کے لیے تمام مطلوبہ فیلڈز مکمل کریں';

  @override
  String get accDhMissing => 'باقی';

  @override
  String get accDhArrivedDateTime2 => 'آمد کا وقت';

  @override
  String get accDhDesignation2 => 'عہدہ';

  @override
  String get accDhSignedHandoverPaper => 'حوالگی کاغذ';

  @override
  String get accDhVendorReceiverSignature3 => 'وصول کنندہ دستخط';

  @override
  String get accDhCustodyCheckbox => 'تحویل کا خانہ';

  @override
  String get accDhComplete => 'مکمل';

  @override
  String get accDhNext => 'اگلا';

  @override
  String get accDhPending => 'زیر التوا';

  @override
  String get accDhDispatched => 'روانہ';

  @override
  String get accDhArrived2 => 'پہنچ گئی';

  @override
  String get accDhSignedAcceptance => 'دستخط شدہ قبولیت';

  @override
  String get accDhVendorAssessmentQuotationStarts =>
      'وینڈر تشخیص / کوٹیشن شروع';

  @override
  String get accDhPick => 'منتخب کریں';

  @override
  String get accDhUseNow => 'ابھی';

  @override
  String get accDhAttached => 'منسلک';

  @override
  String get accDhCamera => 'کیمرہ';

  @override
  String get accDhGallery => 'گیلری';

  @override
  String get accTlAddTimelineNote => 'ٹائم لائن نوٹ';

  @override
  String get accTlNote => 'نوٹ';

  @override
  String get accTlSaveNote => 'نوٹ محفوظ کریں';

  @override
  String get accTlNotifyParticipants => 'شرکاء کو اطلاع';

  @override
  String get accTlThisLogsTheNotificationOnThe =>
      'یہ اطلاع کیس لیجر میں درج ہوتی ہے۔ افراد تک ترسیل سرور کا نوٹیفکیشن انجن کرتا ہے۔';

  @override
  String get accTlSubject => 'موضوع';

  @override
  String get accTlMessage => 'پیغام';

  @override
  String get accTlLogNotification => 'اطلاع درج';

  @override
  String get accTlManageRecipientGroups => 'وصول کنندگان کے گروپس';

  @override
  String get accTlRecipientsAreSetByAdminPer =>
      'وصول کنندگان ایڈمن ہر ایونٹ اور کردار کے لیے مقرر کرتا ہے۔ نیچے دیے گئے گروپ وہ کردار ہیں جن تک ہر ایونٹ پہنچتا ہے؛ رکنیت صارف پروفائلز سے آتی ہے۔';

  @override
  String get accTlVisibility => 'صرف دیکھنا';

  @override
  String get accTlTime => 'وقت';

  @override
  String get accTlBy => 'از';

  @override
  String get accTlTo => 'کو';

  @override
  String get accTlStatus => 'حالت';

  @override
  String get accTlElapsed => 'گزرا وقت';

  @override
  String get accTlCaseTimelineNotifications => 'کیس کی ٹائم لائن اور اطلاعات';

  @override
  String get accTlOpen => 'کھلا';

  @override
  String get accTlCurrentOwner => 'موجودہ ذمہ دار';

  @override
  String get accTlNextSla => 'اگلی مقررہ مدت';

  @override
  String get accTlDueIn => 'مقررہ وقت میں باقی';

  @override
  String get accTlAddTimelineNote2 => 'ٹائم لائن میں نوٹ شامل کریں';

  @override
  String get accTlNotifyParticipants2 => 'شرکاء کو اطلاع دیں';

  @override
  String get accTlNotProvisionedYetOnThisDatabase =>
      'اس ڈیٹا بیس میں ابھی فراہم نہیں';

  @override
  String get accTlCouldNotBeReadTheFeed =>
      'پڑھا نہیں جا سکا؛ فیڈ میں شامل نہیں';

  @override
  String get accTlCommunications => 'مواصلات';

  @override
  String get accTlEvidence => 'ثبوت';

  @override
  String get accTlSlaClocks => 'مقررہ مدتیں';

  @override
  String get accTlDispatchLeg => 'روانگی';

  @override
  String get accTlGpsFix => 'GPS مقام';

  @override
  String get accTlTimeline => 'ٹائم لائن';

  @override
  String get accTlNotifications => 'اطلاعات';

  @override
  String get accTlParticipants => 'شرکاء';

  @override
  String get accTlAll => 'سب';

  @override
  String get accTlActions => 'کارروائیاں';

  @override
  String get accTlDocuments => 'دستاویزات';

  @override
  String get accTlSla => 'مدت';

  @override
  String get accTlEmails => 'ای میلز';

  @override
  String get accTlCompleted => 'مکمل';

  @override
  String get accTlInTransit => 'راستے میں';

  @override
  String get accTlNoRecordedEventsForThisFilter =>
      'اس فلٹر کے لیے کوئی درج شدہ واقعہ نہیں۔';

  @override
  String get accTlNotificationDeliveryLog => 'اطلاعات کی ترسیل کا ریکارڈ';

  @override
  String get accTlNoNotificationsRecordedForThisCase =>
      'اس کیس کے لیے کوئی اطلاع درج نہیں۔';

  @override
  String get accTlTrigger => 'محرک';

  @override
  String get accTlRecipients => 'وصول کنندگان';

  @override
  String get accTlChannel => 'چینل';

  @override
  String get accTlShowStatus => 'حالت دکھائیں';

  @override
  String get accTlViewAllNotifications => 'تمام اطلاعات دیکھیں';

  @override
  String get accTlManageRecipientGroups2 => 'وصول کنندگان کے گروپس سنبھالیں';

  @override
  String get accTlRecipientsAreSetByAdminPer2 =>
      'وصول کنندگان ایڈمن ہر ایونٹ اور کردار کے لیے مقرر کرتا ہے۔';

  @override
  String get accTlParticipantsAndOwnership => 'شرکاء اور ذمہ داری';

  @override
  String get accTlBy2 => 'از';

  @override
  String get accTlTo2 => 'کو';

  @override
  String get accTlSlaMet => 'مدت پوری';

  @override
  String get accDhChangeNotSaved =>
      'تبدیلی محفوظ نہیں ہو سکی۔ دوبارہ کوشش کریں۔';

  @override
  String get accDhContactOpenFailed =>
      'اس ڈیوائس پر ورکشاپ رابطہ نہیں کھل سکا۔';

  @override
  String get accDhRecordDepartureFirst => 'پہلے روانگی کا وقت درج کریں۔';

  @override
  String get accTlLoadFailed => 'ٹائم لائن لوڈ نہیں ہو سکی۔ دوبارہ کوشش کریں۔';

  @override
  String accTlOverdueBy(String elapsed) {
    return 'تاخیر $elapsed';
  }

  @override
  String tyreMockRecordsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ٹائر',
      one: '1 ٹائر',
      zero: 'کوئی ٹائر نہیں',
    );
    return '$_temp0';
  }

  @override
  String get tyreMockTabAll => 'سب';

  @override
  String get tyreMockTabInstalled => 'نصب شدہ';

  @override
  String get tyreMockTabRemoved => 'اتارے گئے';

  @override
  String get tyreMockTabScrapped => 'اسکریپ شدہ';

  @override
  String get tyreMockShowingInstalled => 'نصب شدہ ٹائر دکھائے جا رہے ہیں';

  @override
  String get tyreMockShowingRemoved => 'اتارے گئے ٹائر دکھائے جا رہے ہیں';

  @override
  String get tyreMockShowingScrapped => 'اسکریپ شدہ ٹائر دکھائے جا رہے ہیں';

  @override
  String get tyreMockShowingAll => 'تمام ٹائر دکھائے جا رہے ہیں';

  @override
  String tyreMockLoadedAt(String time) {
    return 'لوڈ ہوا $time';
  }

  @override
  String get tyreMockSortTooltip => 'ترتیب';

  @override
  String get tyreMockSortNewest => 'تازہ ترین نصب';

  @override
  String get tyreMockSortOldest => 'قدیم ترین نصب';

  @override
  String tyreMockSitePill(String value) {
    return 'سائٹ: $value';
  }

  @override
  String tyreMockRiskPill(String value) {
    return 'خطرہ: $value';
  }

  @override
  String get tyreMockMetricFitted => 'نصب کی تاریخ';

  @override
  String get tyreMockMetricRemoved => 'اتارنے کی تاریخ';

  @override
  String get tyreMockMetricTread => 'ٹریڈ';

  @override
  String get tyreMockMetricKmRun => 'طے شدہ کلومیٹر';

  @override
  String tyreMockKmValue(String value) {
    return '$value کلومیٹر';
  }

  @override
  String tyreMockHoursValue(String value) {
    return '$value گھنٹے';
  }

  @override
  String get tyreMockScanSerial => 'ٹائر سیریل اسکین کریں';

  @override
  String get tyreMockInspectionTitle => 'ٹائر معائنہ';

  @override
  String get tyreMockInspectionProgress => 'معائنے کی پیش رفت';

  @override
  String tyreMockProgressComplete(int percent) {
    return '$percent% مکمل';
  }

  @override
  String get tyreMockMachineMeter => 'مشین میٹر';

  @override
  String get tyreMockPreviousTyre => 'پچھلا ٹائر';

  @override
  String get tyreMockNextTyre => 'اگلا ٹائر';

  @override
  String get fleetMockClassVehicles => 'گاڑیاں';

  @override
  String get fleetMockClassPlant => 'پلانٹ اور آلات';

  @override
  String get fleetMockClassStationary => 'اسٹیشنری';

  @override
  String fleetMockActiveAssets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فعال اثاثے',
      one: '1 فعال اثاثہ',
      zero: 'کوئی فعال اثاثہ نہیں',
    );
    return '$_temp0';
  }

  @override
  String get fleetMockScopeAllSites => 'تمام مجاز سائٹس';

  @override
  String get fleetMockScopeAllCountries => 'تمام ممالک';

  @override
  String get fleetMockScanAssetQr => 'اثاثے کا QR اسکین کریں';

  @override
  String get fleetMockTabTimeline => 'ٹائم لائن';

  @override
  String get fleetMockTabCosts => 'اخراجات';

  @override
  String get fleetMockPeriodYtd => 'اس سال اب تک';

  @override
  String get fleetMockPeriod12m => 'پچھلے 12 ماہ';

  @override
  String get fleetMockPeriod90d => 'پچھلے 90 دن';

  @override
  String get fleetMockPeriod30d => 'پچھلے 30 دن';

  @override
  String get fleetMockTimelineAll => 'تمام واقعات';

  @override
  String get fleetMockTimelineWorkOrders => 'ورک آرڈرز';

  @override
  String get fleetMockTimelineInspections => 'معائنے';

  @override
  String get fleetMockTimelineWashes => 'دھلائی';

  @override
  String get fleetMockTimelineTyres => 'ٹائر';

  @override
  String get fleetMockTimelineAccidents => 'حادثات';

  @override
  String get fleetMockEventWorkOrder => 'جاب کارڈ کھولا گیا';

  @override
  String get fleetMockEventInspection => 'ٹائر معائنہ';

  @override
  String get fleetMockEventWash => 'گاڑی کی دھلائی';

  @override
  String get fleetMockEventTyreFitted => 'ٹائر لگایا گیا';

  @override
  String get fleetMockEventTyreRemoved => 'ٹائر اتارا گیا';

  @override
  String get fleetMockEventAccident => 'حادثے کی اطلاع دی گئی';

  @override
  String fleetMockEventPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تصاویر',
      one: '1 تصویر',
    );
    return '$_temp0';
  }

  @override
  String get fleetMockTimelineEmptyTitle => 'اس مدت میں کوئی ریکارڈ نہیں';

  @override
  String get fleetMockTimelineEmptyBody =>
      'منتخب مدت میں اس اثاثے کے لیے کچھ ریکارڈ نہیں ہوا۔';

  @override
  String get fleetMockTimelinePartial =>
      'کچھ ریکارڈ لوڈ نہیں ہو سکا۔ فہرست نامکمل ہو سکتی ہے۔';

  @override
  String get fleetMockSnapshotTitle => 'مالی خلاصہ';

  @override
  String get fleetMockOpenFinReport => 'مکمل مالی رپورٹ کھولیں';

  @override
  String get fleetMockFinReportTitle => 'مالی رپورٹ';

  @override
  String fleetMockFinScopeNote(String currency) {
    return 'ایک اثاثے کی رپورٹ، قدریں صرف $currency میں';
  }

  @override
  String fleetMockFinVsYear(String year) {
    return '$year کی اسی مدت کے مقابلے میں';
  }

  @override
  String get fleetMockFinTotalOperating => 'کل آپریٹنگ لاگت';

  @override
  String get fleetMockFinMaintenance => 'دیکھ بھال';

  @override
  String get fleetMockFinCostPerKm => 'فی کلومیٹر لاگت';

  @override
  String get fleetMockFinCostPerHour => 'فی انجن گھنٹہ لاگت';

  @override
  String get fleetMockFinDowntime => 'ڈاؤن ٹائم';

  @override
  String fleetMockFinHours(String hours) {
    return '$hours گھنٹے';
  }

  @override
  String get fleetMockFinNotMeasurable => 'قابل پیمائش نہیں';

  @override
  String get fleetMockFinNoKmReadings =>
      'مدت میں اوڈومیٹر کی دو ریڈنگز درکار ہیں';

  @override
  String get fleetMockFinNotRecorded => 'درج نہیں';

  @override
  String get fleetMockFinNoComparison => 'موازنے کے لیے ڈیٹا نہیں';

  @override
  String get fleetMockFinCostTrend => 'لاگت کا رجحان';

  @override
  String fleetMockFinMonthlyCost(String currency) {
    return 'ماہانہ لاگت ($currency)';
  }

  @override
  String get fleetMockFinComposition => 'لاگت کی تقسیم';

  @override
  String get fleetMockFinBucketParts => 'اسپیئر پارٹس';

  @override
  String get fleetMockFinBucketLubricants => 'تیل اور چکنائی';

  @override
  String get fleetMockFinBucketTyres => 'ٹائر';

  @override
  String get fleetMockFinBucketLabour => 'مزدوری';

  @override
  String get fleetMockFinRecentEntries => 'حالیہ لاگت کے اندراجات';

  @override
  String fleetMockFinViewAll(int count) {
    return 'تمام لاگت کے اندراجات دیکھیں ($count)';
  }

  @override
  String get fleetMockFinShowFewer => 'کم دکھائیں';

  @override
  String fleetMockFinLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count لائنیں',
      one: '1 لائن',
    );
    return '$_temp0';
  }

  @override
  String get fleetMockFinExport => 'رپورٹ ایکسپورٹ کریں';

  @override
  String get fleetMockFinExportError =>
      'رپورٹ ایکسپورٹ نہیں ہو سکی۔ دوبارہ کوشش کریں۔';

  @override
  String get fleetMockFinNoCostTitle => 'کوئی لاگت درج نہیں';

  @override
  String get fleetMockFinNoCostBody =>
      'منتخب مدت میں اس اثاثے کے لیے کوئی اخراجات یا مزدوری درج نہیں ہوئی۔';

  @override
  String get fleetMockFinMixedTitle => 'ایک سے زیادہ کرنسی';

  @override
  String fleetMockFinMixedBody(String currencies) {
    return 'اس اثاثے کی لاگت کی لائنیں $currencies استعمال کرتی ہیں۔ مختلف کرنسیوں کو کبھی جمع نہیں کیا جاتا۔ اعداد دیکھنے کے لیے ایک ملک منتخب کریں۔';
  }

  @override
  String get fleetMockFinLabourMissing => 'جاب کارڈز کی مزدوری شامل نہیں ہے۔';

  @override
  String get fleetMockFinSourceNote =>
      'پارٹس، تیل اور ٹائر اخراجات کے ریکارڈ سے۔ مزدوری اور ڈاؤن ٹائم جاب کارڈز سے۔ اس اثاثے کا کوئی بجٹ درج نہیں۔';

  @override
  String get fleetMockFinMeters => 'مدت میں میٹر';

  @override
  String get fleetMockFinDistance => 'فاصلہ';

  @override
  String get fleetMockFinRunningHours => 'انجن گھنٹے';

  @override
  String get myWorkAllSites => 'تمام تفویض شدہ سائٹس';

  @override
  String myWorkAnswered(int answered, int total) {
    return '$answered/$total جواب دیے گئے';
  }

  @override
  String get myWorkApprovalQueues => 'منظوری کی قطاریں';

  @override
  String get myWorkAssignedTo => 'تفویض کردہ';

  @override
  String get myWorkChecklistApprovals => 'عمومی چیک لسٹ منظوریاں';

  @override
  String get myWorkCompletedEmpty => 'ابھی کوئی مکمل کام نہیں';

  @override
  String myWorkContentAvailable(String languages) {
    return '$languages مواد دستیاب ہے';
  }

  @override
  String get myWorkContentLanguage => 'چیک لسٹ مواد کی زبان';

  @override
  String get myWorkDayEmpty => 'اس دن کے لیے کچھ منصوبہ بند نہیں';

  @override
  String get myWorkDraftSaved => 'مسودہ محفوظ ہے';

  @override
  String myWorkDueOn(String date) {
    return 'واجب الادا $date';
  }

  @override
  String get myWorkDueToday => 'آج واجب';

  @override
  String get myWorkEmptyBody =>
      'آپ یا آپ کے کردار کو تفویض کردہ کام یہاں ظاہر ہوتا ہے۔';

  @override
  String get myWorkEmptyFiltered => 'اس فلٹر سے کوئی کام میل نہیں کھاتا';

  @override
  String get myWorkEmptyTitle => 'کچھ تفویض نہیں';

  @override
  String get myWorkFieldPlanTitle => 'آج کا فیلڈ پلان';

  @override
  String get myWorkFilterAll => 'تمام اقسام';

  @override
  String get myWorkFilterTooltip => 'قسم کے لحاظ سے فلٹر';

  @override
  String get myWorkHistory => 'میرے کام کی تاریخ دیکھیں';

  @override
  String get myWorkInspectionApprovals => 'ٹائر معائنہ منظوریاں';

  @override
  String get myWorkKindChecklist => 'چیک لسٹ';

  @override
  String get myWorkKindCorrective => 'اصلاحی کارروائی';

  @override
  String get myWorkKindDraft => 'چیک لسٹ مسودہ';

  @override
  String get myWorkKindInspection => 'ٹائر معائنہ';

  @override
  String get myWorkKindWorkOrder => 'ورک آرڈر';

  @override
  String myWorkLateDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دن',
      one: '1 دن',
    );
    return '$_temp0';
  }

  @override
  String myWorkLateHours(int count) {
    return '$count گھنٹے';
  }

  @override
  String myWorkLateMinutes(int count) {
    return '$count منٹ';
  }

  @override
  String get myWorkLoadError => 'میرا کام ابھی لوڈ نہیں ہو سکا۔';

  @override
  String get myWorkNoDueDate => 'کوئی مقررہ تاریخ نہیں';

  @override
  String get myWorkNotRecorded => 'درج نہیں';

  @override
  String get myWorkOverdueBy => 'تاخیر';

  @override
  String myWorkPartial(String sources) {
    return 'کچھ کام چیک نہیں ہو سکا: $sources۔';
  }

  @override
  String get myWorkPriority => 'ترجیح';

  @override
  String get myWorkReportIssue => 'مسئلہ رپورٹ کریں';

  @override
  String get myWorkResume => 'دوبارہ شروع کریں';

  @override
  String get myWorkRetry => 'دوبارہ کوشش کریں';

  @override
  String get myWorkSearchHint => 'کام، اثاثہ یا سائٹ تلاش کریں';

  @override
  String get myWorkSearchTooltip => 'تلاش';

  @override
  String get myWorkSectionComingUp => 'آنے والا';

  @override
  String get myWorkSectionCompleted => 'مکمل';

  @override
  String get myWorkSectionDueToday => 'آج واجب';

  @override
  String get myWorkSectionInProgress => 'جاری';

  @override
  String get myWorkSectionOverdue => 'تاخیر شدہ';

  @override
  String get myWorkSectionWorkOrders => 'ورک آرڈرز';

  @override
  String get myWorkSourceApprovals => 'منظوری کی قطاریں';

  @override
  String get myWorkSourceChecklists => 'چیک لسٹیں';

  @override
  String get myWorkSourceCorrective => 'اصلاحی کارروائیاں';

  @override
  String get myWorkSourceDrafts => 'اس ڈیوائس پر مسودے';

  @override
  String get myWorkSourcePlans => 'معائنہ منصوبے';

  @override
  String get myWorkSourceWorkOrders => 'ورک آرڈرز';

  @override
  String get myWorkStart => 'شروع کریں';

  @override
  String get myWorkStartInspection => 'معائنہ شروع کریں';

  @override
  String get myWorkStatAssigned => 'تفویض شدہ';

  @override
  String get myWorkStatCompleted => 'مکمل';

  @override
  String get myWorkStatDueToday => 'آج واجب';

  @override
  String get myWorkStatOverdue => 'تاخیر شدہ';

  @override
  String get myWorkStatTasks => 'کام';

  @override
  String get myWorkStateCompleted => 'مکمل';

  @override
  String get myWorkStateDueToday => 'آج واجب';

  @override
  String get myWorkStateInProgress => 'جاری';

  @override
  String get myWorkStateOverdue => 'تاخیر شدہ';

  @override
  String get myWorkStateUpcoming => 'آنے والا';

  @override
  String get myWorkStatus => 'حیثیت';

  @override
  String myWorkSyncPending(int count) {
    return '$count مطابقت کے منتظر';
  }

  @override
  String get myWorkTabAssigned => 'تفویض شدہ';

  @override
  String get myWorkTabCompleted => 'مکمل';

  @override
  String get myWorkTabInProgress => 'جاری';

  @override
  String get myWorkTasksTitle => 'میرے کام';

  @override
  String get myWorkTyreWorkflowTag => 'خصوصی ٹائر ورک فلو';

  @override
  String get myWorkView => 'دیکھیں';

  @override
  String get clMockDueNow => 'ابھی واجب';

  @override
  String get clMockDueTomorrow => 'کل واجب';

  @override
  String clMockDueOn(String date) {
    return 'واجب $date';
  }

  @override
  String get clMockCadenceDaily => 'روزانہ';

  @override
  String get clMockCadenceWeekly => 'ہفتہ وار';

  @override
  String get clMockCadenceMonthly => 'ماہانہ';

  @override
  String clMockCadenceEveryDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ہر $count دن',
      one: 'ہر روز',
    );
    return '$_temp0';
  }

  @override
  String get clMockMeterRowTitle => 'اوڈومیٹر اور آور میٹر ریڈنگ';

  @override
  String clMockMeterLastRecorded(String date) {
    return 'آخری اندراج $date';
  }

  @override
  String get clMockMeterNoReading => 'ابھی کوئی ریڈنگ درج نہیں';

  @override
  String get clMockMeterRecord => 'درج کریں';

  @override
  String get clMockPendingApproval => 'منظوری زیر التوا';

  @override
  String get clMockAwaitingYourApproval => 'آپ کی منظوری کا انتظار';

  @override
  String get clMockReviewerLabel => 'جائزہ کار';

  @override
  String clMockSubmittedOn(String date) {
    return 'جمع کرایا گیا $date';
  }

  @override
  String clMockFilledBy(String name) {
    return '$name نے پُر کیا';
  }

  @override
  String get clMockOperatorSignatureCaptured => 'آپریٹر کے دستخط محفوظ ہیں';

  @override
  String get clMockOperatorSignatureMissing => 'آپریٹر کے دستخط نہیں';

  @override
  String get clMockRungInProgress => 'جاری ہے';

  @override
  String get clMockRungPending => 'زیر التوا';

  @override
  String get clMockInspectionOutcome => 'معائنے کا نتیجہ';

  @override
  String get clMockPass => 'درست';

  @override
  String get clMockFail => 'ناکام';

  @override
  String get clMockNotApplicable => 'لاگو نہیں';

  @override
  String get clMockNoChecksScored => 'اس شیٹ میں درست یا ناکام جانچ نہیں ہے';

  @override
  String get clMockRequiredFields => 'لازمی خانے';

  @override
  String get clMockPhotos => 'تصاویر';

  @override
  String get clMockSignatures => 'دستخط';

  @override
  String get clMockFindingsTitle => 'جائزے کے متقاضی نتائج';

  @override
  String clMockFindingNote(String note) {
    return 'نوٹ: $note';
  }

  @override
  String clMockPhotosAttached(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تصاویر منسلک',
      one: '1 تصویر منسلک',
      zero: 'کوئی تصویر منسلک نہیں',
    );
    return '$_temp0';
  }

  @override
  String get clMockSectionGeneral => 'عمومی';

  @override
  String clMockSectionFindings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نتائج',
      one: '1 نتیجہ',
    );
    return '$_temp0';
  }

  @override
  String clMockSectionPassed(int passed, int total) {
    return '$passed/$total درست';
  }

  @override
  String get clMockSectionComplete => 'مکمل';

  @override
  String clMockSectionAnswered(int answered, int total) {
    return '$answered/$total جواب دیے گئے';
  }

  @override
  String get clMockViewAllAnswers => 'چیک لسٹ کے تمام جوابات دیکھیں';

  @override
  String get clMockHideAllAnswers => 'چیک لسٹ کے جوابات چھپائیں';

  @override
  String get clMockReviewerAction => 'جائزہ کار کی کارروائی';

  @override
  String get clMockDecisionNote => 'فیصلے کا نوٹ';

  @override
  String get clMockDecisionNoteHint => 'درستی کے لیے واپس بھیجتے وقت لازمی';

  @override
  String get clMockReturnForCorrection => 'درستی کے لیے واپس کریں';

  @override
  String get clMockApprove => 'منظور کریں';

  @override
  String get clMockApproveNeeds =>
      'منظوری کے لیے دستخط کریں اور اپنا نام درج کریں';

  @override
  String get clMockDecisionRecorded =>
      'فیصلہ، نوٹ، دستخط اور وقت محفوظ کیے جاتے ہیں۔';

  @override
  String get clMockSavedSignatureApplied =>
      'آپ کے محفوظ دستخط شامل کر دیے گئے ہیں۔ منظوری کے لیے پھر بھی آپ کو بٹن دبانا ہوگا۔';

  @override
  String get clMockProfileVerified => 'تصدیق شدہ اکاؤنٹ';

  @override
  String get clMockPendingDrafts => 'زیر التوا مسودے';

  @override
  String get clMockActiveSite => 'فعال سائٹ';

  @override
  String get clMockCountryCurrency => 'ملک اور کرنسی';

  @override
  String get clMockRolesAccess => 'میرے کردار اور رسائی';

  @override
  String clMockModuleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ماڈیولز',
      one: '1 ماڈیول',
    );
    return '$_temp0';
  }

  @override
  String get clMockChecklistLanguage => 'چیک لسٹ مواد کی زبان';

  @override
  String get clMockChecklistLanguageCaption => 'ایپ کی زبان سے الگ';

  @override
  String get clMockSectionSecurity => 'سیکیورٹی اور شناخت';

  @override
  String get clMockSavedSignature => 'میرے محفوظ دستخط';

  @override
  String get clMockSignatureNotSaved => 'محفوظ نہیں';

  @override
  String get clMockSignatureCaptured => 'محفوظ شدہ';

  @override
  String clMockSignatureCapturedOn(String date) {
    return 'محفوظ · تازہ کاری $date';
  }

  @override
  String get clMockSignatureSheetHint =>
      'منظوری کی اسکرینیں یہ آپ کے لیے بھر دیتی ہیں۔ منظور آپ خود ہی دباتے ہیں۔';

  @override
  String get clMockSignatureSave => 'بطور میرے دستخط محفوظ کریں';

  @override
  String get clMockSignatureRemove => 'محفوظ دستخط ہٹائیں';

  @override
  String get clMockSignatureRemoveTitle =>
      'کیا آپ اپنے محفوظ دستخط ہٹانا چاہتے ہیں؟';

  @override
  String get clMockSignatureRemoveMessage =>
      'نئے دستخط محفوظ کرنے تک منظوریاں خالی دستخط خانے سے شروع ہوں گی۔';

  @override
  String get clMockSignatureSaveFailed =>
      'آپ کے دستخط اپ ڈیٹ نہیں ہو سکے۔ کنکشن چیک کریں اور دوبارہ کوشش کریں۔';

  @override
  String get clMockOfflineDrafts => 'آف لائن مسودے';

  @override
  String clMockDraftsStored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count اس ڈیوائس پر محفوظ',
      one: '1 اس ڈیوائس پر محفوظ',
      zero: 'کوئی نہیں',
    );
    return '$_temp0';
  }

  @override
  String myWorkFixIncomplete(String sources) {
    return 'آپ کے $sources کا صرف ایک حصہ لوڈ ہو سکا، اس لیے کچھ کام غائب ہو سکتا ہے۔';
  }

  @override
  String get assetsFixFinIncompleteTitle => 'اعداد و شمار نامکمل ہیں';

  @override
  String assetsFixFinIncompleteBody(int n) {
    return 'اعداد و شمار نامکمل ہیں: اس مدت میں اس اثاثے کے لیے $n سے زیادہ اندراجات درج ہوئے، اس لیے میزان نہیں دکھائے جا رہے۔ کم مدت منتخب کریں۔';
  }

  @override
  String get clFixMeterUnreadable => 'آخری ریڈنگ چیک نہیں ہو سکی';

  @override
  String get assetsFixFinUnlabelledTitle => 'کرنسی درج نہیں';

  @override
  String assetsFixFinUnlabelledBody(int n) {
    return 'اس مدت میں بغیر کرنسی کی لاگت کی لائنیں: $n۔ میزان نہیں دکھائے جا رہے کیونکہ ان کی کرنسی معلوم نہیں۔';
  }

  @override
  String assetsFixChartSummary(int months, String month, String value) {
    return 'ماہانہ لاگت کا چارٹ، $months مہینے۔ سب سے زیادہ مہینہ: $month، $value۔';
  }

  @override
  String assetsFixChartSummaryEmpty(int months) {
    return 'ماہانہ لاگت کا چارٹ، $months مہینے۔ کوئی لاگت درج نہیں۔';
  }

  @override
  String get profileFixSignatureCouldNotCheck => 'جانچ نہیں ہو سکی';

  @override
  String get profileFixSignatureRemoveFailed =>
      'آپ کے دستخط ہٹائے نہیں جا سکے۔ اپنا کنکشن چیک کریں اور دوبارہ کوشش کریں۔';

  @override
  String get designAccZoneArea => 'حصہ';

  @override
  String get designAccZoneDamageType => 'نقصان کی قسم';

  @override
  String get designAccZoneLevel => 'درجہ';

  @override
  String get designAccZoneCorrectionNote => 'تصحیحی نوٹ (اختیاری)';

  @override
  String get designAccZoneNote => 'نوٹ (اختیاری)';

  @override
  String get designAccZonePhotoUpdateFailed =>
      'نقصان کی قریبی تصاویر اپ ڈیٹ نہیں ہو سکیں۔';

  @override
  String get designAccZoneSelectedArea => 'منتخب حصہ';

  @override
  String designAccZoneSelectedAreaNumber(int number) {
    return 'منتخب حصہ $number';
  }

  @override
  String get designAccZoneFinderSuggestion => 'Finder کی تجویز';

  @override
  String get designAccZoneConfirm => 'تصدیق';

  @override
  String get designAccZoneCorrect => 'درست کریں';

  @override
  String get designAccZoneConfirmedByReporter => 'رپورٹر نے تصدیق کی';

  @override
  String get designAccZoneCorrectedByReporter => 'رپورٹر نے درست کیا';

  @override
  String get designAccZoneCloseUpPhotos => 'نقصان کی قریبی تصاویر';

  @override
  String get designAccZoneAddedFromEvidence =>
      'ثبوت کے مرحلے سے شامل کی جاتی ہیں';

  @override
  String designAccZoneAttachedCount(int count) {
    return '$count منسلک';
  }

  @override
  String get designAccZoneAddCloseUp => 'قریبی تصویر شامل کریں';

  @override
  String get designAccZoneAddAnother => 'مزید شامل کریں';

  @override
  String get designAccZoneSaveAndContinue => 'حصہ محفوظ کریں اور جاری رکھیں';

  @override
  String get designAccZoneRemove => 'ہٹائیں';

  @override
  String get designAccZoneSaveMarked => 'نشان زدہ حصہ محفوظ کریں';

  @override
  String get designAccDamageTypeDent => 'ڈینٹ';

  @override
  String get designAccDamageTypeScratch => 'خراش';

  @override
  String get designAccDamageTypeCracked => 'دراڑ';

  @override
  String get designAccDamageTypeBroken => 'ٹوٹا ہوا';

  @override
  String get designAccDamageTypeMissing => 'غائب';

  @override
  String get designAccDamageTypeBent => 'مڑا ہوا';

  @override
  String get designAccDamageTypeOther => 'دیگر';

  @override
  String designAccReportStepLead(int step) {
    return 'مرحلہ $step';
  }

  @override
  String designAccReportStepTail(int total, String label) {
    return ' از $total: $label';
  }

  @override
  String get designAccReportStepIdentifyAsset => 'اثاثہ کی شناخت';

  @override
  String get designAccReportStepIncident => 'واقعے کی تفصیلات';

  @override
  String get designAccReportStepPeople => 'افراد اور حکام';

  @override
  String get designAccReportStepDamage => 'نقصان کی نشاندہی';

  @override
  String get designAccReportStepEvidence => 'ثبوت';

  @override
  String get designAccReportStepDocuments => 'دستاویزات';

  @override
  String get designAccReportStepReview => 'جائزہ اور جمع کرائیں';

  @override
  String get designAccReportStepDone => 'مکمل';

  @override
  String get designAccReportStepCurrent => 'موجودہ مرحلہ';

  @override
  String get designAccReportStepTodo => 'شروع نہیں ہوا';

  @override
  String get accClaimTitle => 'انشورنس کلیم رجسٹر کریں';

  @override
  String get accClaimRouteInternal => 'اندرونی ورکشاپ میں مرمت کا جائزہ';

  @override
  String get accClaimRouteOnSite => 'سائٹ پر مرمت کا جائزہ';

  @override
  String get accClaimDocAccidentReport => 'حادثہ رپورٹ PDF';

  @override
  String get accClaimDocFleetValidation => 'فلیٹ کی تصدیق';

  @override
  String get accClaimDocWorkshopAssessment => 'ورکشاپ جائزہ PDF';

  @override
  String get accClaimDocDamagePhotos => 'نقصان کی تصاویر';

  @override
  String get accClaimDocPoliceNajm => 'پولیس / نجم رپورٹ';

  @override
  String get accClaimDocRegistration => 'گاڑی کی رجسٹریشن';

  @override
  String get accClaimDocLicence => 'ڈرائیونگ لائسنس';

  @override
  String get accClaimDocPolicy => 'پالیسی دستاویز';

  @override
  String get accClaimDocReceived => 'موصول';

  @override
  String get accClaimDocMissing => 'موجود نہیں';

  @override
  String accClaimDocCount(int count) {
    return '$count موصول';
  }

  @override
  String accClaimProgress(int received, int total) {
    return '$total میں سے $received مطلوبہ دستاویزات';
  }

  @override
  String get accClaimLockedHint =>
      'فعال کرنے کے لیے تمام مطلوبہ دستاویزات مکمل کریں';

  @override
  String get accClaimNumberPending => 'انشورر کے جاری کرنے پر شامل ہوگا';

  @override
  String get accClaimNumberOptional => 'انشورر کا کلیم نمبر (اختیاری)';

  @override
  String get accClaimEditDetails => 'کلیم کی تفصیلات میں ترمیم کریں';

  @override
  String get accClaimDoneEditing => 'ترمیم مکمل';

  @override
  String get accClaimStatus => 'کلیم کی حالت';

  @override
  String get accClaimStatusNotRegistered => 'رجسٹرڈ نہیں';

  @override
  String get accClaimStatusRegistered => 'رجسٹرڈ';

  @override
  String get accClaimUpdateRecoveryLink => 'وصولی کی رقم اپ ڈیٹ کریں';

  @override
  String get accClaimSourceInsurer => 'انشورر';

  @override
  String get accClaimSourceThirdParty => 'فریق ثالث';

  @override
  String get accClaimSourceDriver => 'ڈرائیور';

  @override
  String get accClaimSourceOther => 'دیگر';

  @override
  String accClaimNotifyPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count افراد',
      one: '1 فرد',
    );
    return '$_temp0';
  }

  @override
  String get accClaimNotifyVisibility => 'معلومات کے لیے';

  @override
  String get accClaimTeamFleet => 'فلیٹ';

  @override
  String get accClaimTeamWorkshop => 'ورکشاپ';

  @override
  String get accClaimTeamInsurance => 'انشورنس';

  @override
  String get accClaimTeamCommandCenter => 'کمانڈ سینٹر';

  @override
  String get accClaimTeamPmvManager => 'پی ایم وی مینیجر';

  @override
  String get accClaimRegisterShort => 'کلیم رجسٹر کریں';

  @override
  String accClaimRegisterConfirmNoNumber(String insurer, String policyNo) {
    return '$insurer کے ساتھ پالیسی $policyNo کے تحت کلیم کیس پر رجسٹر ہو جائے گا۔ انشورر کے جاری کرنے پر کلیم نمبر شامل کریں۔ اسے ایپ سے واپس نہیں کیا جا سکتا۔';
  }

  @override
  String get accClaimRegisteredNoNumberSnack =>
      'کلیم انشورر کے ساتھ رجسٹر ہو گیا۔';

  @override
  String accRptPlateChip(String plate) {
    return 'پلیٹ $plate';
  }

  @override
  String get accRptSelectedAsset => 'منتخب اثاثہ';

  @override
  String get accRptReadOnly => 'صرف پڑھنے کے لیے';

  @override
  String get accRptIncidentSiteInfo =>
      'حادثے کی جگہ وہ مقام ہے جہاں حادثہ پیش آیا۔ یہ الگ سے درج کی جاتی ہے اور اثاثے کی ہوم سائٹ سے کبھی نقل نہیں کی جاتی۔';

  @override
  String get accRptSelectIncidentSite => 'حادثے کی سائٹ / مقام منتخب کریں';

  @override
  String get accRptSiteSheetTitle => 'حادثے کی سائٹ / مقام';

  @override
  String get accRptSiteSheetHint => 'فلیٹ سائٹ تلاش کریں یا مقام لکھیں';

  @override
  String accRptUseTypedSite(String site) {
    return '\"$site\" استعمال کریں';
  }

  @override
  String get accRptFleetSites => 'فلیٹ سائٹس';

  @override
  String get accRptNoFleetSites =>
      'کوئی فلیٹ سائٹ نہیں ملی۔ اوپر سائٹ یا مقام لکھیں۔';

  @override
  String get accRptScanAsset => 'اثاثے کا QR / بارکوڈ اسکین کریں';

  @override
  String get accRptScanHint =>
      'کیمرہ اثاثے پر لگے QR کوڈ یا بارکوڈ کی طرف کریں۔';

  @override
  String get accRptScanCameraUnavailable =>
      'کیمرہ دستیاب نہیں ہے۔ اس کے بجائے نیچے اثاثے کا کوڈ لکھیں۔';

  @override
  String get accRptScanTypeCode => 'یا اثاثے کا کوڈ لکھیں';

  @override
  String get accRptScanFindAsset => 'اثاثہ تلاش کریں';

  @override
  String accRptScanNotFound(String code) {
    return '$code کسی ایک فلیٹ اثاثے سے مطابقت نہیں رکھتا۔ نیچے دیے گئے نتائج میں سے منتخب کریں۔';
  }

  @override
  String get accRptTitle => 'حادثہ رپورٹ کریں';

  @override
  String get accountDeletionCopyCatalog =>
      'title=میرا اکاؤنٹ حذف کریں~subtitle=اپنے اکاؤنٹ اور ذاتی ڈیٹا کو حذف کرنے کی درخواست کریں~intro=یہ ایڈمنسٹریٹر کو آپ کا اکاؤنٹ اور اس سے متعلق ذاتی ڈیٹا حذف کرنے کی درخواست بھیجتا ہے۔ آپ کا اکاؤنٹ فوراً حذف نہیں ہوتا۔~what=درخواست پر ایپ تک آپ کی رسائی ختم کر دی جاتی ہے۔ ذاتی پروفائل ڈیٹا حذف کیا جاتا ہے؛ آپ کی تنظیم کے لیے بنائے گئے کچھ فلیٹ ریکارڈ کاروباری یا آڈٹ ریکارڈ کے طور پر رکھے جا سکتے ہیں اور آپ کی شناخت سے الگ کر دیے جاتے ہیں۔~timeline=تصدیق شدہ درخواستیں تقریباً 30 دن میں مکمل کی جاتی ہیں۔~reason=وجہ (اختیاری)~confirm=تصدیق کے لیے DELETE لکھیں~word=DELETE~submit=حذف کی درخواست بھیجیں~cancel=منسوخ~successTitle=درخواست بھیج دی گئی~successBody=آپ کے اکاؤنٹ کو حذف کرنے کی درخواست درج کر لی گئی ہے۔ ایڈمنسٹریٹر تقریباً 30 دن میں اس پر عمل کرے گا۔~errorTitle=درخواست نہیں بھیجی جا سکی~mismatch=تصدیق کے لیے بالکل DELETE لکھیں۔~unavailable=اکاؤنٹ حذف کرنا ابھی دستیاب نہیں۔ حذف کی درخواست کے لیے ہمیں ای میل کریں۔~failed=آپ کی درخواست نہیں بھیجی جا سکی۔ دوبارہ کوشش کریں۔~ok=ٹھیک ہے';

  @override
  String get homeOperationalSummary => 'آپریشنل خلاصہ';

  @override
  String get homeInspectionsDue => 'واجب الادا معائنے';

  @override
  String get homeTyresNeedAttention => 'توجہ طلب ٹائر';

  @override
  String get homeApprovalsAwaitingYou => 'آپ کی منظوری کے منتظر';

  @override
  String homePlanMoreToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'آج $count مزید',
      one: 'آج 1 مزید',
    );
    return '$_temp0';
  }

  @override
  String get profileAssignedTasks => 'تفویض کردہ کام';

  @override
  String get profileMyActivity => 'میری سرگرمی';

  @override
  String get tyreRecordsExportAction => 'برآمد کریں';

  @override
  String get tyreRecordsExportStatus => 'حیثیت';

  @override
  String tyreRecordsExportNote(int shown, int total) {
    return 'اس ڈیوائس پر $total میں سے $shown ٹائر ریکارڈز لوڈ ہیں';
  }

  @override
  String get tyreRecordsExportError =>
      'برآمد فائل نہیں بن سکی۔ براہ کرم دوبارہ کوشش کریں۔';

  @override
  String get fleet360TabDocuments => 'دستاویزات';

  @override
  String fleet360AlertServiceDueKm(String km) {
    return 'سروس $km کلومیٹر میں واجب ہے';
  }

  @override
  String fleet360AlertServiceDueHours(String hours) {
    return 'سروس $hours گھنٹے میں واجب ہے';
  }

  @override
  String fleet360AlertServiceDueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'سروس $days دن میں واجب ہے',
      one: 'سروس کل واجب ہے',
      zero: 'سروس آج واجب ہے',
    );
    return '$_temp0';
  }

  @override
  String get fleet360AlertServiceOverdue => 'سروس کی تاریخ گزر چکی ہے';

  @override
  String fleet360AlertTyreActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ٹائر کے $count اقدامات',
      one: 'ٹائر کا 1 اقدام',
    );
    return '$_temp0';
  }

  @override
  String get fleet360EventInspectionDone => 'ٹائر معائنہ مکمل';

  @override
  String get fleet360EventWashDone => 'دھلائی مکمل';

  @override
  String fleet360EventTyreFittedAt(String position) {
    return '$position پر ٹائر لگایا گیا';
  }

  @override
  String fleet360EventTyreRemovedFrom(String position) {
    return '$position سے ٹائر اتارا گیا';
  }

  @override
  String fleet360EventSerial(String serial) {
    return 'سیریل: $serial';
  }

  @override
  String fleet360EventAccidentCase(String reference) {
    return 'حادثے کا کیس $reference';
  }

  @override
  String fleet360EventAccidentCaseClosed(String reference) {
    return 'حادثے کا کیس $reference بند';
  }

  @override
  String fleet360SnapshotTitle(String year) {
    return 'مالی خلاصہ، $year اب تک';
  }

  @override
  String get fleet360TotalMaintenance => 'کل دیکھ بھال';

  @override
  String get fleet360BucketExternal => 'بیرونی مرمت';

  @override
  String get fleet360ShareError => 'خلاصہ شیئر نہیں ہو سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get fleet360DocRegistration => 'رجسٹریشن';

  @override
  String get fleet360DocInsurance => 'انشورنس';

  @override
  String get fleet360DocOperatingCard => 'آپریٹنگ کارڈ';

  @override
  String get fleet360DocDriverLicence => 'ڈرائیور لائسنس';

  @override
  String fleet360DocIssued(String date) {
    return 'جاری $date';
  }

  @override
  String fleet360DocExpires(String date) {
    return 'میعاد ختم $date';
  }

  @override
  String get fleet360DocExpired => 'میعاد ختم';

  @override
  String get fleet360DocExpiringSoon => 'جلد ختم ہو رہا ہے';

  @override
  String get fleet360DocValid => 'درست';

  @override
  String get fleet360DocNoExpiry => 'میعاد کی تاریخ درج نہیں';

  @override
  String get fleet360DocsEmptyTitle => 'کوئی دستاویز درج نہیں';

  @override
  String get fleet360DocsEmptyBody =>
      'اس اثاثے کے لیے رجسٹریشن، انشورنس، آپریٹنگ کارڈ یا لائسنس کی کوئی تفصیل درج نہیں۔';

  @override
  String get inspectionModuleTyre => 'ٹائر معائنہ';

  @override
  String get inspectionModuleMachine => 'مشین معائنہ';

  @override
  String get fleetListDueSoon => 'جلد واجب';

  @override
  String get fleetListDueSoonUnavailable => 'واجب اشیاء چیک نہیں ہو سکیں';

  @override
  String get fleetListFiltersTitle => 'فلٹرز';

  @override
  String fleetListFiltersActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فلٹرز، $count فعال',
      one: 'فلٹرز، 1 فعال',
      zero: 'فلٹرز',
    );
    return '$_temp0';
  }

  @override
  String get fleetListSortAssetNo => 'اثاثہ نمبر';

  @override
  String get fleetListSortServiceDue => 'پہلے واجب سروس';

  @override
  String get fleetListSortTyreActions => 'سب سے زیادہ ٹائر اقدامات';

  @override
  String get pushNotificationOpen => 'کھولیں';

  @override
  String get pushNotificationFallbackTitle => 'نئی اطلاع';

  @override
  String get pmWoStatusNew => 'نیا';

  @override
  String get pmWoStatusAssigned => 'تفویض شدہ';

  @override
  String get pmWoStatusInProgress => 'جاری';

  @override
  String get pmWoStatusWaitingForParts => 'پرزوں کا انتظار';

  @override
  String get pmWoStatusQualityInspection => 'کوالٹی معائنہ';

  @override
  String get pmWoStatusCompleted => 'مکمل';

  @override
  String get pmWoStatusClosed => 'بند';

  @override
  String get pmWoStatusCancelled => 'منسوخ';

  @override
  String get pmWoStatusOverdue => 'تاخیر شدہ';

  @override
  String get pmWoStatusOnHold => 'روکا گیا';

  @override
  String get pmWoStatusOpen => 'کھلا';

  @override
  String get recordsRiskLow => 'کم';

  @override
  String get recordsRiskMedium => 'درمیانہ';

  @override
  String get recordsRiskHigh => 'زیادہ';

  @override
  String get recordsRiskCritical => 'سنگین';

  @override
  String get problemReportAction => 'مسئلہ رپورٹ کریں';

  @override
  String get problemReportSectionHelp => 'مدد';

  @override
  String get problemReportIntro =>
      'ایک جملے میں بتائیں کہ کیا غلط ہوا۔ ایپ کا ورژن، آپ کے فون کا ماڈل اور یہ اسکرین خود بخود ساتھ بھیجے جاتے ہیں۔';

  @override
  String get problemReportDescriptionLabel => 'کیا غلط ہوا؟';

  @override
  String get problemReportDescriptionHint =>
      'مثال: سائٹ چننے کے بعد ٹائروں کی فہرست خالی رہتی ہے';

  @override
  String get problemReportDescriptionTooShort =>
      'کم از کم 10 حروف لکھیں تاکہ ٹیم مسئلہ سمجھ سکے۔';

  @override
  String get problemReportDescriptionTooLong => 'اسے 2000 حروف سے کم رکھیں۔';

  @override
  String get problemReportTypeLabel => 'مسئلے کی قسم';

  @override
  String get problemReportTypeRequired => 'مسئلے کی قسم چنیں۔';

  @override
  String get problemReportTypeBug => 'کچھ خراب ہے';

  @override
  String get problemReportTypeData => 'ڈیٹا غلط لگ رہا ہے';

  @override
  String get problemReportTypeAccess => 'میں کچھ نہیں کھول سکتا';

  @override
  String get problemReportTypeSlow => 'یہ بہت سست ہے';

  @override
  String get problemReportTypeOther => 'کچھ اور';

  @override
  String get problemReportSeverityLabel =>
      'یہ آپ کا کام کتنا روکتا ہے؟ (اختیاری)';

  @override
  String get problemReportSeverityLow => 'کم: معمولی پریشانی';

  @override
  String get problemReportSeverityMedium => 'درمیانہ: میرا کام سست ہوتا ہے';

  @override
  String get problemReportSeverityHigh =>
      'زیادہ: میں اپنا کام مکمل نہیں کر سکتا';

  @override
  String get problemReportSeverityCritical => 'سنگین: بہت سے لوگ رکے ہوئے ہیں';

  @override
  String get problemReportAttachedTitle => 'آپ کی رپورٹ کے ساتھ بھیجا جائے گا';

  @override
  String get problemReportAttachedVersion => 'ایپ ورژن';

  @override
  String get problemReportAttachedDevice => 'فون';

  @override
  String get problemReportAttachedScreen => 'اسکرین';

  @override
  String get problemReportSend => 'رپورٹ بھیجیں';

  @override
  String get problemReportSentTitle => 'رپورٹ بھیج دی گئی';

  @override
  String get problemReportSentMessage =>
      'شکریہ۔ ٹیم اسے دیکھے گی، اور ٹھیک ہونے پر آپ کو ایپ میں پیغام ملے گا۔';

  @override
  String get problemReportNeedsSignal =>
      'سگنل نہیں ہے۔ آپ کی رپورٹ نہیں بھیجی گئی۔ سگنل ملنے پر دوبارہ بھیجیں۔';

  @override
  String get problemReportSignedOut =>
      'رپورٹ بھیجنے کے لیے دوبارہ سائن ان کریں۔';

  @override
  String get problemReportNotAllowed =>
      'آپ کا اکاؤنٹ رپورٹ نہیں بھیج سکتا۔ براہ کرم اپنے منتظم سے بات کریں۔';

  @override
  String get problemReportTooMany =>
      'آپ نے پچھلے ایک گھنٹے میں بہت سی رپورٹس بھیجی ہیں۔ براہ کرم بعد میں کوشش کریں۔';

  @override
  String get problemReportInvalid =>
      'رپورٹ قبول نہیں ہو سکی۔ تفصیل دیکھ کر دوبارہ کوشش کریں۔';

  @override
  String get problemReportUnavailable =>
      'اس سرور پر رپورٹنگ ابھی دستیاب نہیں ہے۔';

  @override
  String get problemReportFailed =>
      'آپ کی رپورٹ نہیں بھیجی جا سکی۔ براہ کرم دوبارہ کوشش کریں۔';

  @override
  String get qrLoginAction => 'کمپیوٹر پر سائن ان کریں';

  @override
  String get qrLoginScanIntro =>
      'کمپیوٹر پر TyrePulse کا سائن ان صفحہ کھولیں اور فون کوڈ منتخب کریں، پھر اس کیمرے کو اسکرین پر موجود کوڈ کی طرف کریں۔';

  @override
  String get qrLoginConfirmTitle => 'اس کمپیوٹر پر سائن ان کریں؟';

  @override
  String qrLoginConfirmMessage(String name) {
    return 'کیا اس کمپیوٹر پر TyrePulse میں $name کے طور پر سائن ان کریں؟';
  }

  @override
  String get qrLoginYourAccount => 'آپ کا اکاؤنٹ';

  @override
  String get qrLoginApprove => 'منظور کریں';

  @override
  String get qrLoginSending => 'آپ کا جواب بھیجا جا رہا ہے...';

  @override
  String get qrLoginWaiting => 'آپ کے جواب کا انتظار ہے';

  @override
  String get qrLoginApprovedTitle => 'کمپیوٹر پر سائن ان ہو گیا';

  @override
  String get qrLoginApprovedMessage =>
      'چند سیکنڈ میں کمپیوٹر پر TyrePulse کھل جائے گا۔ اگر آپ کا یہ ارادہ نہیں تھا تو کمپیوٹر پر سائن آؤٹ کریں۔';

  @override
  String get qrLoginDeclinedTitle => 'سائن ان مسترد کر دیا گیا';

  @override
  String get qrLoginDeclinedMessage =>
      'کمپیوٹر پر سائن ان نہیں ہوا، اور یہ کوڈ دوبارہ استعمال نہیں ہو سکتا۔';

  @override
  String get qrLoginFailedTitle => 'کمپیوٹر پر سائن ان نہیں ہوا';

  @override
  String get qrLoginNotACodeTitle => 'یہ سائن ان کوڈ نہیں ہے';

  @override
  String get qrLoginNotACodeMessage =>
      'یہ TyrePulse کمپیوٹر سائن ان کوڈ نہیں ہے۔ TyrePulse کے سائن ان صفحے پر دکھایا گیا کوڈ اسکین کریں۔';

  @override
  String get qrLoginExpired =>
      'اس کوڈ کی مدت ختم ہو گئی ہے۔ کوڈ دو منٹ تک چلتا ہے۔ کمپیوٹر پر کوڈ تازہ کریں اور دوبارہ اسکین کریں۔';

  @override
  String get qrLoginInvalid =>
      'یہ کوڈ پہچانا نہیں گیا۔ کمپیوٹر پر کوڈ تازہ کریں اور دوبارہ اسکین کریں۔';

  @override
  String get qrLoginConsumed =>
      'یہ کوڈ پہلے ہی سائن ان کے لیے استعمال ہو چکا ہے۔ دوبارہ سائن ان کرنا ہو تو کمپیوٹر پر کوڈ تازہ کریں۔';

  @override
  String get qrLoginAlreadyDecided =>
      'اس کوڈ کا پہلے ہی جواب دیا جا چکا ہے۔ کمپیوٹر پر کوڈ تازہ کریں اور دوبارہ اسکین کریں۔';

  @override
  String get qrLoginNotAllowed =>
      'آپ کا اکاؤنٹ منظور شدہ نہیں یا مقفل ہے، اس لیے یہ کمپیوٹر پر سائن ان نہیں کر سکتا۔ براہ کرم اپنے منتظم سے بات کریں۔';

  @override
  String get qrLoginSignedOut =>
      'آپ اس فون پر سائن آؤٹ ہیں۔ پہلے یہاں سائن ان کریں، پھر کوڈ دوبارہ اسکین کریں۔';

  @override
  String get qrLoginNeedsSignal =>
      'کوئی کنکشن نہیں۔ سگنل والی جگہ پر جائیں اور کوڈ کی مدت ختم ہونے سے پہلے دوبارہ اسکین کریں۔';

  @override
  String get qrLoginUnavailable =>
      'کمپیوٹر سائن ان ابھی اس سرور پر دستیاب نہیں ہے۔';

  @override
  String get qrLoginFailed =>
      'کچھ غلط ہو گیا۔ کمپیوٹر پر کوڈ تازہ کریں اور دوبارہ کوشش کریں۔';

  @override
  String get qrLoginScanAgain => 'دوسرا کوڈ اسکین کریں';

  @override
  String get qrLoginChecking => 'کوڈ کی جانچ ہو رہی ہے...';

  @override
  String qrLoginBrowserOnOs(String browser, String os) {
    return '$os پر $browser';
  }

  @override
  String get qrLoginUnknownBrowser => 'نامعلوم براؤزر';

  @override
  String qrLoginIpAddress(String ip) {
    return 'IP پتہ: $ip';
  }

  @override
  String qrLoginRequestedAgo(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds سیکنڈ پہلے درخواست کی گئی',
      one: '1 سیکنڈ پہلے درخواست کی گئی',
    );
    return '$_temp0';
  }

  @override
  String get qrLoginWarning =>
      'صرف اسی صورت میں منظور کریں جب آپ خود ابھی اس کمپیوٹر پر سائن ان کر رہے ہوں۔';

  @override
  String get qrLoginPickNumber => 'کمپیوٹر پر دکھایا گیا نمبر دبائیں';

  @override
  String qrLoginApproveNumber(String number) {
    return 'نمبر $number کے ساتھ منظور کریں';
  }

  @override
  String get qrLoginDecline => 'مسترد کریں';

  @override
  String get qrLoginMismatch =>
      'یہ نمبر مماثل نہیں تھا۔ کوڈ منسوخ ہو گیا ہے؛ کمپیوٹر پر نیا کوڈ بنائیں۔';

  @override
  String get qrLoginAdmin =>
      'QR سائن ان ایڈمنسٹریٹر اکاؤنٹس کے لیے دستیاب نہیں ہے۔ اپنے پاس ورڈ سے سائن ان کریں۔';

  @override
  String get checklistDetailTitle => 'چیک لسٹ کی تفصیلات';

  @override
  String checklistDetailSubmittedOn(String date) {
    return '$date کو جمع کرائی گئی';
  }

  @override
  String get checklistDetailReviewNote => 'جائزہ لینے والے کا نوٹ';

  @override
  String get checklistDetailOpen => 'چیک لسٹ کھولیں';

  @override
  String checklistDetailScoreOnly(int pct) {
    return 'اسکور: $pct%';
  }

  @override
  String get checklistDetailPhotoUnavailable =>
      'یہ تصویر اس ڈیوائس پر دستیاب نہیں';

  @override
  String get workshopStatusCopyCatalog =>
      'title=ورکشاپ اسٹیٹس~subtitle=روزانہ ورکشاپ رپورٹ میں گاڑیاں~noAccess=آپ کو ورکشاپ اسٹیٹس تک رسائی حاصل نہیں۔ اپنے ایڈمنسٹریٹر سے رابطہ کریں۔~loading=ورکشاپ کی گاڑیاں لوڈ ہو رہی ہیں~loadFailed=ورکشاپ کی گاڑیاں لوڈ نہیں ہو سکیں۔~searchHint=اثاثہ، سائٹ، مرحلہ، MR یا PO تلاش کریں~mine=میری~all=سب~vehicles=گاڑیاں~notUpdatedToday=آج اپ ڈیٹ نہیں ہوئی~neverUpdated=کبھی اپ ڈیٹ نہیں ہوئی~truncated=رپورٹ کا صرف ایک حصہ لوڈ ہو سکا۔ تلاش محدود کریں یا بعد میں دوبارہ کوشش کریں۔~emptyMineTitle=آپ کو کوئی گاڑی تفویض نہیں~emptyMineMessage=موجودہ رپورٹ میں کسی گاڑی کے ذمہ دار آپ نہیں ہیں۔~emptyTitle=دکھانے کے لیے کوئی گاڑی نہیں~emptyMessage=موجودہ رپورٹ میں کوئی گاڑی مطابقت نہیں رکھتی۔~showAll=تمام گاڑیاں دکھائیں~noAsset=کوئی اثاثہ کوڈ نہیں~assignedToYou=آپ کو تفویض~assignedToSomeone=کسی اور کو تفویض~unassigned=تفویض نہیں~responsible=ذمہ دار~assignToMe=مجھے تفویض کریں~noStage=کوئی مرحلہ نہیں~daysUnknown=بند دنوں کا علم نہیں~daysDown=دن بند~released=ریلیز ہو گئی~nothingChanged=کچھ تبدیل نہیں ہوا۔~saved=گاڑی اپ ڈیٹ ہو گئی۔~saveFailed=اپ ڈیٹ محفوظ نہیں ہو سکی۔ دوبارہ کوشش کریں۔~staleTitle=کسی اور نے اپ ڈیٹ کیا~staleMessage=آپ کے کھولنے کے بعد کسی اور نے یہ گاڑی اپ ڈیٹ کی۔ تازہ ترین تفصیلات دیکھنے کے لیے دوبارہ لوڈ کریں، پھر اپنی تبدیلی دوبارہ کریں۔~cancel=منسوخ کریں~reload=دوبارہ لوڈ کریں~goneMessage=یہ گاڑی اب اس رپورٹ میں نہیں جو آپ دیکھ سکتے ہیں۔~discardTitle=تبدیلیاں رد کریں؟~discardMessage=اس گاڑی میں آپ کی تبدیلیاں محفوظ نہیں ہوئیں۔~keepEditing=ترمیم جاری رکھیں~discard=رد کریں~readOnly=آپ یہ گاڑی دیکھ سکتے ہیں لیکن اپ ڈیٹ نہیں کر سکتے۔~stage=موجودہ مرحلہ~delayReason=تاخیر کی وجہ~detailedReason=تفصیلی وجہ~partsStatus=پرزوں کی صورتحال~mrNumber=MR نمبر~poNumber=PO نمبر~expectedPartDate=پرزے کی متوقع تاریخ~expectedReleaseDate=ریلیز کی متوقع تاریخ~workDone=کیا گیا کام~actionTaken=کی گئی کارروائی~nextAction=اگلی کارروائی~blocker=رکاوٹ~remarks=ریمارکس~save=اپ ڈیٹ محفوظ کریں~notSet=مقرر نہیں~clearDate=تاریخ صاف کریں~complaint=شکایت~lastUpdatedBy=آخری اپ ڈیٹ از~nobody=ابھی تک کوئی نہیں~err_detailRequired=جب تاخیر کی وجہ دیگر ہو تو تفصیلی وجہ لکھیں۔~err_notInList=فہرست سے ایک قدر منتخب کریں۔~err_invalidDate=درست تاریخ درج کریں۔~err_dateRange=حقیقت پسندانہ تاریخ درج کریں۔~err_releaseBeforePart=ریلیز کی تاریخ پرزے کی تاریخ سے پہلے نہیں ہو سکتی۔~err_tooLong=یہ متن بہت طویل ہے۔~sec_stage=مرحلہ اور تاخیر~sec_parts=پرزے~sec_work=کام اور ریلیز';

  @override
  String get workshopStatusVocabCatalog =>
      'newly_reported=نئی رپورٹ شدہ~waiting_for_diagnosis=تشخیص کا انتظار~diagnosis_in_progress=تشخیص جاری~repair_in_progress=مرمت جاری~waiting=انتظار~waiting_for_parts=پرزوں کا انتظار~waiting_for_approval=منظوری کا انتظار~waiting_for_manpower=افرادی قوت کا انتظار~waiting_for_external_vendor=بیرونی وینڈر کا انتظار~external_repair=بیرونی مرمت~testing=ٹیسٹنگ~road_test=روڈ ٹیسٹ~qc_inspection=کوالٹی کنٹرول / معائنہ~ready_for_release=ریلیز کے لیے تیار~operational_hold=آپریشنل ہولڈ~waiting_for_spare_parts=اسپیئر پارٹس کا انتظار~spare_parts_not_available=اسپیئر پارٹس دستیاب نہیں~mr_pending=MR زیر التوا~po_pending=PO زیر التوا~supplier_delivery_pending=سپلائر کی ترسیل زیر التوا~technician_not_available=ٹیکنیشن دستیاب نہیں~specialist_technician_required=ماہر ٹیکنیشن درکار~waiting_for_workshop_bay=ورکشاپ بے کا انتظار~waiting_for_tools_equipment=اوزار / آلات کا انتظار~sent_to_external_workshop=بیرونی ورکشاپ بھیجی گئی~waiting_for_budget_approval=بجٹ منظوری کا انتظار~waiting_for_vehicle_recovery_towing=گاڑی کی ریکوری / ٹوئنگ کا انتظار~waiting_for_site_to_release_vehicle=سائٹ کی طرف سے گاڑی چھوڑنے کا انتظار~waiting_for_testing=ٹیسٹنگ کا انتظار~waiting_for_road_test=روڈ ٹیسٹ کا انتظار~waiting_for_qc_inspection=کوالٹی کنٹرول / معائنہ کا انتظار~accident_repair=حادثے کی مرمت~warranty_claim=وارنٹی کلیم~major_engine_repair=انجن کی بڑی مرمت~major_gearbox_repair=گیئر باکس کی بڑی مرمت~electrical_issue=برقی مسئلہ~hydraulic_issue=ہائیڈرولک مسئلہ~tyre_related=ٹائر سے متعلق~body_repair=باڈی کی مرمت~no_operator_driver=کوئی آپریٹر / ڈرائیور نہیں~other=دیگر~not_required=درکار نہیں~required=درکار~checking_store=اسٹور چیک ہو رہا ہے~available_in_store=اسٹور میں دستیاب~mr_raised=MR جمع کرایا گیا~mr_approved=MR منظور~po_issued=PO جاری~supplier_confirmed=سپلائر نے تصدیق کی~in_transit=راستے میں~partially_received=جزوی طور پر موصول~received=موصول~not_available=دستیاب نہیں~alternative_part_under_review=متبادل پرزہ زیر جائزہ';

  @override
  String inspectionMeterBelowPreviousOdometer(String value) {
    return 'آخری درج ریڈنگ ($value کلومیٹر) سے کم ہے۔ پھر بھی محفوظ ہوگی - درستی کی تصدیق کریں۔';
  }

  @override
  String inspectionMeterBelowPreviousHours(String value) {
    return 'آخری درج ریڈنگ ($value گھنٹے) سے کم ہے۔ پھر بھی محفوظ ہوگی - درستی کی تصدیق کریں۔';
  }

  @override
  String get inspectionPhotoUnavailable => 'تصویر اس آلے پر دستیاب نہیں';

  @override
  String get inspectionPhotoOpenLabel => 'تصویر کھولیں';

  @override
  String get inspectionPhotoSaveAction => 'تصویر محفوظ کریں';

  @override
  String get inspectionPhotoShareAction => 'شیئر کریں';

  @override
  String get inspectionPhotoSaved => 'تصویر محفوظ ہو گئی';

  @override
  String get inspectionPhotoActionFailed =>
      'تصویر حاصل نہیں ہو سکی۔ کنکشن چیک کریں اور دوبارہ کوشش کریں۔';

  @override
  String get inspectionRaiseActionButton => 'کارروائی شروع کریں';

  @override
  String get inspectionRaiseActionNeedsSync =>
      'اس معائنے کے سنک ہونے کے بعد کارروائی شروع کی جا سکتی ہے۔';

  @override
  String inspectionRaiseActionTitle(String assetNo) {
    return '$assetNo کے لیے کارروائی';
  }

  @override
  String inspectionRaiseActionVehicle(String assetNo) {
    return 'گاڑی $assetNo۔ کارروائیاں صرف اسی گاڑی کے لیے ہیں۔';
  }

  @override
  String inspectionRaiseActionAlreadyRaised(int count) {
    return '$count اس معائنے سے پہلے ہی شروع کی جا چکی ہیں۔';
  }

  @override
  String get inspectionRaiseActionNothingTitle => 'شروع کرنے کو کچھ باقی نہیں';

  @override
  String get inspectionRaiseActionNothingMessage =>
      'اس معائنے کی ہر بات پر کارروائی پہلے سے موجود ہے۔';

  @override
  String get inspectionActionInstructionLabel => 'یہ کیسے کیا جائے';

  @override
  String get inspectionActionCommentLabel => 'تبصرہ یا رائے';

  @override
  String get inspectionActionCommentHint =>
      'کوئی بات جو اس شخص کو معلوم ہونی چاہیے';

  @override
  String inspectionActionDueDate(String date) {
    return 'مقررہ تاریخ $date';
  }

  @override
  String get inspectionAssignToLabel => 'تفویض کریں';

  @override
  String get inspectionAssigneeNone => 'ابھی تفویض نہیں';

  @override
  String get inspectionAssigneeTyreMen => 'ٹائر مین';

  @override
  String get inspectionAssigneeDrivers => 'ڈرائیور';

  @override
  String get inspectionAssigneeSupervisors => 'سپروائزر';

  @override
  String get inspectionAssigneeEveryone => 'سب';

  @override
  String get inspectionAssigneeSearchHint => 'نام سے تلاش کریں';

  @override
  String get inspectionAssigneeLoadFailed => 'لوگوں کی فہرست لوڈ نہیں ہو سکی۔';

  @override
  String get inspectionAssigneeNoMatch => 'کوئی میل نہیں کھاتا۔';

  @override
  String inspectionRaiseActionSubmit(int count) {
    return '$count کارروائی شروع کریں';
  }

  @override
  String get inspectionRaiseActionFailed =>
      'کارروائی شروع نہیں ہو سکی۔ دوبارہ کوشش کریں۔';

  @override
  String get inspectionRaiseActionLoadFailed =>
      'موجودہ کارروائیاں چیک نہیں ہو سکیں۔';

  @override
  String inspectionRaiseActionDone(int created, int skipped, int failed) {
    return 'شروع $created، پہلے سے موجود $skipped، ناکام $failed۔';
  }

  @override
  String get loginForgotTitle => 'اپنا پاس ورڈ دوبارہ ترتیب دیں';

  @override
  String get loginForgotPrompt =>
      'اپنا یوزر نیم یا ملازم آئی ڈی درج کریں۔ آپ کی کمپنی کا ایڈمن آپ کے لیے نیا پاس ورڈ مقرر کرے گا۔';

  @override
  String get loginForgotIdentifierLabel => 'یوزر نیم یا ملازم آئی ڈی';

  @override
  String get loginForgotIdentifierRequired =>
      'اپنا یوزر نیم یا ملازم آئی ڈی درج کریں۔';

  @override
  String get loginForgotSubmit => 'درخواست بھیجیں';

  @override
  String get loginForgotSent =>
      'آپ کی درخواست آپ کی کمپنی کے ایڈمن کو بھیج دی گئی ہے۔ وہ آپ کے لیے نیا پاس ورڈ مقرر کریں گے۔';

  @override
  String get loginForgotFailed =>
      'درخواست نہیں بھیجی جا سکی۔ اپنا کنکشن چیک کریں اور دوبارہ کوشش کریں۔';

  @override
  String get wfBlockCauseTitle => 'یہ کام کیوں رکا ہوا ہے؟';

  @override
  String get wfBlockCauseWaitingStock => 'اسٹاک یا پرزوں کا انتظار';

  @override
  String get wfBlockCauseWaitingEquipment => 'اوزار یا آلات کا انتظار';

  @override
  String get wfBlockCauseVehicleUnavailable => 'گاڑی دستیاب نہیں';

  @override
  String get wfBlockCauseSafetyHold => 'حفاظتی وجوہات سے روکا گیا';

  @override
  String get wfBlockCauseWaitingApproval => 'منظوری کا انتظار';

  @override
  String get wfBlockCauseWaitingManpower => 'مزید افراد کا انتظار';

  @override
  String get wfBlockCauseOther => 'دیگر';

  @override
  String get wfBlockCauseNotRecorded => 'وجہ درج نہیں';

  @override
  String get wfBlockCauseRequired => 'منتخب کریں کہ کام کیوں رکا ہے۔';

  @override
  String get wfBlockNoteLabel => 'تفصیل (لازمی)';

  @override
  String get wfDialogCancel => 'منسوخ کریں';

  @override
  String get wfRefusedInvalidTransition =>
      'یہ اپ ڈیٹ پہنچنے تک کام آگے بڑھ چکا تھا۔';

  @override
  String get wfRefusedNotFound => 'یہ کام اب آپ کے لیے دستیاب نہیں۔';

  @override
  String get wfRefusedForbidden => 'یہ صرف تفویض کردہ ملازم کر سکتا ہے۔';

  @override
  String get wfRefusedNoteRequired => 'اس اپ ڈیٹ کے لیے نوٹ لازمی ہے۔';

  @override
  String get wfRefusedKeyReuse =>
      'یہ اپ ڈیٹ پچھلی اپ ڈیٹ سے ٹکرا گئی۔ ریفریش کر کے دوبارہ کوشش کریں۔';

  @override
  String get wfRefusedSelfReview =>
      'آپ اپنے تفویض کردہ کام کا جائزہ نہیں لے سکتے۔';

  @override
  String get wfRefusedEvidenceRequired =>
      'مکمل کرنے سے پہلے اس کام کا ثبوت درکار ہے۔ تصویر یا دستاویز لگائیں، پھر دوبارہ کوشش کریں۔';

  @override
  String get wfRefusedRecordRequired =>
      'تصدیق سے پہلے اس کام کو اس کے ریکارڈ سے منسلک کرنا ضروری ہے۔';

  @override
  String get wfRefusedReviewNoteRequired =>
      'اس کام کی تصدیق کے لیے جائزہ نوٹ لازمی ہے۔';

  @override
  String get wfRefusedRecordNotFound => 'منسلک ریکارڈ نہیں ملا۔';

  @override
  String get wfRefusedAssetMismatch => 'یہ ریکارڈ کسی دوسرے اثاثے کا ہے۔';

  @override
  String get wfRefusedRecordAlreadyLinked =>
      'یہ ریکارڈ پہلے ہی کسی اور کام سے منسلک ہے۔';

  @override
  String get wfRefusedRecordTypeMismatch =>
      'یہ ریکارڈ اس کام کی مطلوبہ قسم کا نہیں۔';

  @override
  String get wfRefusedUnknown => 'سرور نے یہ اپ ڈیٹ قبول نہیں کی۔';

  @override
  String wfRefusedCurrentStatus(String status) {
    return 'موجودہ حیثیت: $status۔';
  }

  @override
  String wfAssetLine(String asset) {
    return 'اثاثہ $asset';
  }

  @override
  String wfTyreLine(String serial) {
    return 'ٹائر $serial';
  }

  @override
  String wfTyrePositionLine(String position) {
    return 'پوزیشن $position';
  }

  @override
  String wfRecordNeeded(String record) {
    return 'جائزے سے پہلے منسلک $record درکار ہے';
  }

  @override
  String wfRecordLinked(String record) {
    return 'منسلک $record';
  }

  @override
  String get wfRecordTyreRecord => 'ٹائر ریکارڈ';

  @override
  String get wfRecordTyreServiceEvent => 'ٹائر سروس واقعہ';

  @override
  String get wfRecordWorkOrder => 'ورک آرڈر';

  @override
  String get wfRecordInspection => 'معائنہ';

  @override
  String wfEvidenceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ثبوت کی $count فائلیں',
      one: 'ثبوت کی 1 فائل',
      zero: 'ابھی کوئی ثبوت نہیں',
    );
    return '$_temp0';
  }

  @override
  String get wfEvidenceCountUnavailable => 'ثبوت کی تعداد دستیاب نہیں';

  @override
  String get wfEvidenceAdd => 'ثبوت شامل کریں';

  @override
  String get wfEvidenceTakePhoto => 'تصویر لیں';

  @override
  String get wfEvidenceChoosePhoto => 'تصویر منتخب کریں';

  @override
  String get wfEvidenceChoosePdf => 'PDF منتخب کریں';

  @override
  String get wfEvidenceUploading => 'ثبوت اپ لوڈ ہو رہا ہے...';

  @override
  String get wfEvidenceUploaded => 'ثبوت اپ لوڈ ہو گیا۔';

  @override
  String get wfEvidenceFailed =>
      'ثبوت اپ لوڈ نہیں ہو سکا۔ کنکشن چیک کر کے دوبارہ کوشش کریں۔';

  @override
  String get wfEvidenceTooLarge =>
      'ثبوت کا سائز 1 بائٹ سے 10 MB کے درمیان ہونا چاہیے۔';

  @override
  String get wfEvidenceUnsupported =>
      'صرف JPG، PNG یا PDF فائلیں لگائی جا سکتی ہیں۔';

  @override
  String get wfEvidenceOnlineOnly =>
      'ثبوت فوراً اپ لوڈ ہوتا ہے اور کنکشن درکار ہے۔ یہ بعد کے لیے محفوظ نہیں ہوتا۔';

  @override
  String get wfEvidenceNotAllowed =>
      'ثبوت صرف اس وقت شامل کیا جا سکتا ہے جب کام قبول، جاری یا رکا ہوا ہو۔';

  @override
  String get wfEvidenceUnavailable =>
      'محفوظ ڈیٹا سے ثبوت شامل نہیں ہو سکتا۔ آن لائن ریفریش کر کے دوبارہ کوشش کریں۔';

  @override
  String get handoverNavTitle => 'گاڑی کی حوالگی';

  @override
  String get handoverNewAction => 'نئی حوالگی';

  @override
  String get handoverTabMine => 'میری حوالگیاں';

  @override
  String get handoverTabToSign => 'دستخط کے لیے';

  @override
  String get handoverPendingSync => 'کچھ حوالگیاں سنک کی منتظر ہیں۔';

  @override
  String get handoverEmptyMineTitle => 'ابھی کوئی حوالگی نہیں';

  @override
  String get handoverEmptyMineMessage =>
      'چیک آؤٹ یا چیک اِن ریکارڈ کرنے کے لیے گاڑی کی حوالگی شروع کریں۔';

  @override
  String get handoverEmptyToSignTitle => 'دستخط کے لیے کچھ نہیں';

  @override
  String get handoverEmptyToSignMessage =>
      'آپ کے دستخط کی منتظر حوالگیاں یہاں دکھائی دیں گی۔';

  @override
  String get handoverListLoadFailed => 'حوالگیاں لوڈ نہ ہو سکیں۔';

  @override
  String get handoverDetailTitle => 'حوالگی';

  @override
  String get handoverNotFoundTitle => 'حوالگی نہیں ملی';

  @override
  String get handoverNotFoundMessage => 'یہ حوالگی اب دستیاب نہیں۔';

  @override
  String get handoverDocumentNoLabel => 'دستاویز نمبر';

  @override
  String get handoverFromDriverLabel => 'موجودہ ڈرائیور';

  @override
  String get handoverToDriverLabel => 'نیا ڈرائیور';

  @override
  String get handoverOdometerLabel => 'اوڈو میٹر';

  @override
  String get handoverFuelLabel => 'ایندھن کی سطح';

  @override
  String get handoverConditionLabel => 'حالت';

  @override
  String get handoverCleanlinessLabel => 'صفائی';

  @override
  String get handoverCapturedLabel => 'ریکارڈ وقت';

  @override
  String get handoverTypeLabel => 'حوالگی کی قسم';

  @override
  String get handoverTypeCheckout => 'چیک آؤٹ';

  @override
  String get handoverTypeCheckin => 'چیک اِن';

  @override
  String get handoverConditionExcellent => 'بہترین';

  @override
  String get handoverConditionGood => 'اچھی';

  @override
  String get handoverConditionFair => 'درمیانی';

  @override
  String get handoverConditionPoor => 'خراب';

  @override
  String get handoverCleanlinessClean => 'صاف';

  @override
  String get handoverCleanlinessAcceptable => 'قابلِ قبول';

  @override
  String get handoverCleanlinessDirty => 'گندی';

  @override
  String get handoverPhotosLabel => 'تصاویر';

  @override
  String get handoverNotesLabel => 'نوٹس';

  @override
  String get handoverNotesHint => 'حوالگی کے بارے میں قابلِ ذکر کوئی بات';

  @override
  String get handoverSignatureLabel => 'ڈرائیور کے دستخط';

  @override
  String get handoverSignatureMissing => 'ڈرائیور کے دستخط ریکارڈ نہیں۔';

  @override
  String get handoverReviewNoteLabel => 'جائزہ نوٹ';

  @override
  String get handoverStatusColumn => 'صورتحال';

  @override
  String get handoverSignoffTitle => 'دستخطی منظوری';

  @override
  String get handoverRungDriver => 'ڈرائیور';

  @override
  String get handoverRungSupervisor => 'فلیٹ سپروائزر';

  @override
  String get handoverRungIncharge => 'فلیٹ انچارج';

  @override
  String get handoverRungSigned => 'دستخط شدہ';

  @override
  String get handoverRungWaiting => 'منتظر';

  @override
  String get handoverRungPending => 'باقی';

  @override
  String get handoverYourDecisionTitle => 'آپ کا فیصلہ';

  @override
  String get handoverSignatureSignLabel => 'نیچے دستخط کریں';

  @override
  String get handoverSigningAs => 'بطور دستخط کنندہ';

  @override
  String get handoverSignNoteLabel => 'نوٹ (اختیاری)';

  @override
  String get handoverSignNoteHint => 'اس فیصلے کے لیے نوٹ شامل کریں';

  @override
  String get handoverSignApprove => 'منظور';

  @override
  String get handoverSignReturn => 'واپس';

  @override
  String get handoverSignNeededTitle => 'دستخط درکار';

  @override
  String get handoverSignNeededMessage => 'منظوری سے پہلے اپنے دستخط بنائیں۔';

  @override
  String get handoverReasonNeededTitle => 'وجہ درکار';

  @override
  String get handoverReasonNeededMessage =>
      'وضاحت کریں کہ یہ حوالگی کیوں واپس کی جا رہی ہے۔';

  @override
  String get handoverSignedTitle => 'دستخط ہو گئے';

  @override
  String get handoverSignedMessage => 'آپ کی منظوری ریکارڈ ہو گئی۔';

  @override
  String get handoverReturnedTitle => 'واپس کر دیا';

  @override
  String get handoverReturnedMessage =>
      'یہ حوالگی تصحیح کے لیے واپس کر دی گئی۔';

  @override
  String get handoverSignFailedTitle => 'ریکارڈ نہ ہو سکا';

  @override
  String get handoverSignFailedMessage =>
      'فیصلہ ریکارڈ نہ ہو سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get handoverStayHere => 'یہیں رہیں';

  @override
  String get handoverBackToList => 'فہرست پر واپس';

  @override
  String get handoverStatusDraft => 'مسودہ';

  @override
  String get handoverStatusPendingSupervisor => 'سپروائزر کا انتظار';

  @override
  String get handoverStatusPendingIncharge => 'انچارج کا انتظار';

  @override
  String get handoverStatusApproved => 'منظور شدہ';

  @override
  String get handoverStatusRejected => 'واپس شدہ';

  @override
  String get handoverDamageSectionTitle => 'نقصان';

  @override
  String get handoverNoDamage => 'کوئی نقصان ریکارڈ نہیں';

  @override
  String get handoverAddDamage => 'نقصان شامل کریں';

  @override
  String get handoverDamageAddTitle => 'نقصان شامل کریں';

  @override
  String get handoverDamageEditTitle => 'نقصان میں ترمیم';

  @override
  String get handoverDamageViewLabel => 'رُخ';

  @override
  String get handoverDamageTypeLabel => 'نقصان کی قسم';

  @override
  String get handoverDamageLevelLabel => 'شدت';

  @override
  String get handoverDamageNoteLabel => 'نوٹ';

  @override
  String get handoverDamageNoteHint => 'نقصان بیان کریں';

  @override
  String get handoverDamagePhotoLabel => 'نقصان کی تصویر';

  @override
  String get handoverDamagePhotoStored => 'تصویر منسلک';

  @override
  String get handoverDamageSave => 'نقصان محفوظ کریں';

  @override
  String get handoverViewFront => 'سامنے';

  @override
  String get handoverViewRear => 'پیچھے';

  @override
  String get handoverViewLeft => 'بائیں';

  @override
  String get handoverViewRight => 'دائیں';

  @override
  String get handoverViewTop => 'اوپر';

  @override
  String get handoverDamageScratch => 'خراش';

  @override
  String get handoverDamageDent => 'ڈینٹ';

  @override
  String get handoverDamageCrack => 'دراڑ';

  @override
  String get handoverDamageChip => 'چِپ';

  @override
  String get handoverDamageBroken => 'ٹوٹا';

  @override
  String get handoverDamageMissing => 'غائب';

  @override
  String get handoverDamageRust => 'زنگ';

  @override
  String get handoverDamageOther => 'دیگر';

  @override
  String get handoverLevelMinor => 'معمولی';

  @override
  String get handoverLevelModerate => 'درمیانہ';

  @override
  String get handoverLevelSevere => 'بڑا';

  @override
  String get handoverViewColumn => 'رُخ';

  @override
  String get handoverDamageColumn => 'نقصان';

  @override
  String get handoverLevelColumn => 'شدت';

  @override
  String get handoverAddPhoto => 'تصویر شامل کریں';

  @override
  String get handoverPhotoCamera => 'کیمرہ';

  @override
  String get handoverPhotoGallery => 'گیلری';

  @override
  String get handoverNewTitle => 'نئی حوالگی';

  @override
  String get handoverStepVehicle => 'گاڑی';

  @override
  String get handoverStepCondition => 'حالت';

  @override
  String get handoverStepPhotos => 'تصاویر';

  @override
  String get handoverStepSignature => 'دستخط';

  @override
  String get handoverStepReview => 'جائزہ';

  @override
  String get handoverVehicleLabel => 'گاڑی';

  @override
  String get handoverScanAsset => 'اثاثہ اسکین کریں';

  @override
  String get handoverSelectedAsset => 'منتخب گاڑی';

  @override
  String get handoverVehicleSearchHint => 'اثاثہ نمبر سے تلاش کریں';

  @override
  String get handoverVehicleStartTyping =>
      'تلاش کے لیے کم از کم دو حروف لکھیں۔';

  @override
  String get handoverVehicleNoMatch => 'اس تلاش سے کوئی گاڑی نہیں ملی۔';

  @override
  String get handoverVehicleLoadFailed => 'گاڑیاں لوڈ نہ ہو سکیں۔';

  @override
  String get handoverDriverHint => 'ڈرائیور کا نام';

  @override
  String get handoverSignatureHint => 'ڈرائیور سے دستخط کروائیں۔';

  @override
  String get handoverNext => 'اگلا';

  @override
  String get handoverSubmit => 'حوالگی جمع کریں';

  @override
  String get handoverNeedsVehicle => 'پہلے گاڑی منتخب کریں۔';

  @override
  String get handoverNeedsDriver =>
      'دینے یا لینے والے ڈرائیور کا نام درج کریں۔';

  @override
  String get handoverNeedsType => 'حوالگی کی قسم منتخب کریں۔';

  @override
  String get handoverNeedsCondition => 'گاڑی کی حالت متعین کریں۔';

  @override
  String get handoverNeedsSignature => 'ڈرائیور کے دستخط حاصل کریں۔';

  @override
  String get handoverInvalidNumber => 'درست نمبر درج کریں۔';

  @override
  String get handoverInvalidFuel =>
      'ایندھن کی سطح 0 اور 100 کے درمیان ہونی چاہیے۔';

  @override
  String get handoverSubmittedTitle => 'حوالگی جمع ہو گئی';

  @override
  String get handoverSubmittedMessage => 'حوالگی دستخط کے لیے بھیج دی گئی۔';

  @override
  String get handoverQueuedTitle => 'آف لائن محفوظ';

  @override
  String get handoverQueuedMessage => 'آن لائن ہونے پر حوالگی سنک ہو جائے گی۔';

  @override
  String get handoverQueuedWarningTitle => 'محفوظ، تصاویر باقی';

  @override
  String get handoverQueuedWarningMessage =>
      'حوالگی محفوظ ہو گئی لیکن کچھ تصاویر ابھی اپ لوڈ کی منتظر ہیں۔';

  @override
  String get handoverSubmitFailedTitle => 'جمع نہ ہو سکی';

  @override
  String get handoverSubmitFailedMessage =>
      'حوالگی جمع نہ ہو سکی۔ محفوظ کر لی گئی، دوبارہ کوشش ہوگی۔';

  @override
  String get handoverSharePdf => 'پی ڈی ایف شیئر کریں';

  @override
  String get handoverPdfTitle => 'گاڑی حوالگی رپورٹ';

  @override
  String get handoverPdfDetailsTitle => 'حوالگی کی تفصیلات';

  @override
  String get handoverPdfSignaturesTitle => 'دستخط';

  @override
  String get handoverPdfSignaturePending => 'باقی';

  @override
  String get handoverPdfShareFailed => 'رپورٹ شیئر نہ ہو سکی۔';

  @override
  String get handoverSignatureSaved => 'دستخط محفوظ';

  @override
  String get handoverSignatureRedraw => 'نئے دستخط بنائیں';

  @override
  String handoverPdfGenerated(String date) {
    return 'تیار کردہ $date';
  }

  @override
  String get mfaTitle => 'دو مرحلہ تصدیق';

  @override
  String get mfaMessage =>
      'سائن اِن مکمل کرنے کے لیے اپنی تصدیقی ایپ کا 6 ہندسوں کا کوڈ درج کریں۔';

  @override
  String get mfaCodeLabel => 'تصدیقی کوڈ';

  @override
  String get mfaVerifyAction => 'تصدیق کریں';

  @override
  String get mfaCodeIncomplete => 'کوڈ کے تمام 6 ہندسے درج کریں۔';

  @override
  String get mfaCodeInvalid =>
      'یہ کوڈ قبول نہیں ہوا۔ اپنی تصدیقی ایپ دیکھیں اور دوبارہ کوشش کریں۔';

  @override
  String get mfaVerifyUnavailable =>
      'کوڈ ابھی چیک نہیں ہو سکا۔ کنکشن چیک کریں اور دوبارہ کوشش کریں۔';

  @override
  String get wfOfflineNote =>
      'آف لائن: محفوظ کام دکھائے جا رہے ہیں۔ آپ کی تبدیلیاں محفوظ رہیں گی اور کنکشن بحال ہونے پر بھیج دی جائیں گی۔';

  @override
  String get wfPendingSync =>
      'مطابقت باقی ہے: آن لائن ہونے پر بھیج دیا جائے گا۔';

  @override
  String get wfSignInRequired => 'کام اپ ڈیٹ کرنے کے لیے سائن اِن کریں۔';

  @override
  String get wfUpdated => 'اپ ڈیٹ ہو گیا۔';

  @override
  String get wfSavedOffline =>
      'اس آلے پر محفوظ ہو گیا۔ آن لائن ہونے پر بھیج دیا جائے گا۔';

  @override
  String get wfUpdateUnavailable =>
      'یہ تبدیلی اس کام کے لیے فی الحال دستیاب نہیں۔';

  @override
  String wfNotAccepted(String action) {
    return 'قبول نہیں ہوا: $action';
  }

  @override
  String get wfDismiss => 'ہٹائیں';

  @override
  String get wfActionAccept => 'قبول کریں';

  @override
  String get wfActionStart => 'شروع کریں';

  @override
  String get wfActionBlock => 'روکیں';

  @override
  String get wfActionResume => 'دوبارہ شروع کریں';

  @override
  String get wfActionComplete => 'مکمل کریں';

  @override
  String get teamActionTitle => 'آپ کو سونپا گیا فالو اَپ';

  @override
  String get teamActionFallbackTitle => 'کارروائی';

  @override
  String teamActionStatusDue(String status, String due) {
    return 'حالت: $status · آخری تاریخ: $due';
  }

  @override
  String get teamActionDueNotSet => 'مقرر نہیں';

  @override
  String get teamActionBlockReason => 'رکاوٹ کی وجہ';

  @override
  String get teamActionCompletionDetails => 'تکمیل کی تفصیل';

  @override
  String teamActionEvidenceCount(int count) {
    return 'ثبوت ($count)';
  }

  @override
  String get teamActionEvidenceFallback => 'ثبوت';

  @override
  String teamActionResolution(String text) {
    return 'حل: $text';
  }

  @override
  String get teamActionUploading => 'اپ لوڈ ہو رہا ہے...';

  @override
  String get teamActionSelectPhoto => 'تصویر شامل کریں';

  @override
  String get teamActionAttachFile => 'PDF یا فائل منسلک کریں';

  @override
  String get teamActionStartWork => 'کام شروع کریں';

  @override
  String get teamActionBlocked => 'رکا ہوا';

  @override
  String get teamActionStatusOpen => 'کھلا';

  @override
  String get teamActionStatusAcknowledged => 'قبول شدہ';

  @override
  String get teamActionStatusInProgress => 'جاری';

  @override
  String get teamActionStatusEscalated => 'اوپر بھیجا گیا';

  @override
  String get teamActionStatusPendingApproval => 'منظوری کا منتظر';

  @override
  String get teamActionStatusResolved => 'مکمل';

  @override
  String get teamActionStatusDismissed => 'خارج کیا گیا';

  @override
  String get teamActionSignIn => 'یہ کام دیکھنے کے لیے سائن اِن کریں۔';

  @override
  String get teamActionNotYours =>
      'یہ کارروائی آپ کے اکاؤنٹ کو نہیں سونپی گئی۔';

  @override
  String get teamActionBlockTooShort =>
      'رکاوٹ کی وضاحت میں کم از کم پانچ حروف لکھیں۔';

  @override
  String get teamActionResolutionTooShort =>
      'مکمل کیے گئے کام کی وضاحت کم از کم دس حروف میں کریں۔';

  @override
  String get teamActionPhotoTooLarge => 'تصویر 10 MB سے چھوٹی ہونی چاہیے۔';

  @override
  String get teamActionFileType =>
      'صرف PDF، JPG، PNG یا WEBP فائلیں منسلک کی جا سکتی ہیں۔';

  @override
  String get teamActionFileSize => 'فائل 10 MB یا اس سے چھوٹی ہونی چاہیے۔';

  @override
  String get teamActionPhotoUploaded => 'تصویر اپ لوڈ ہو گئی۔';

  @override
  String get teamActionOpenFailed => 'منسلکہ نہیں کھل سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get teamActionLoadFailed =>
      'یہ کام لوڈ نہیں ہو سکا۔ کنکشن چیک کر کے دوبارہ کوشش کریں۔';

  @override
  String get teamActionSaveFailed =>
      'تبدیلی محفوظ نہیں ہوئی۔ کنکشن چیک کر کے دوبارہ کوشش کریں۔';

  @override
  String get teamActionUploadFailed =>
      'فائل اپ لوڈ نہیں ہو سکی۔ کنکشن چیک کر کے دوبارہ کوشش کریں۔';

  @override
  String get teamMessageTitle => 'ٹیم کا پیغام';

  @override
  String get teamMessageSignIn => 'یہ پیغام دیکھنے کے لیے سائن اِن کریں۔';

  @override
  String get teamMessageUnavailable => 'یہ پیغام اس اکاؤنٹ کے لیے دستیاب نہیں۔';

  @override
  String get teamMessageLoadFailed =>
      'یہ پیغام لوڈ نہیں ہو سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get teamMessageActionFailed =>
      'یہ عمل مکمل نہیں ہوا۔ کنکشن چیک کر کے دوبارہ کوشش کریں۔';

  @override
  String get teamMessageAcknowledged => 'وصولی کی تصدیق ہو گئی';

  @override
  String get teamMessageAckRequired => 'وصولی کی تصدیق درکار ہے';

  @override
  String get teamMessageAcknowledge => 'تصدیق کریں';

  @override
  String get teamMessageReplyLabel => 'ٹیم کو جواب';

  @override
  String get teamMessageSend => 'جواب بھیجیں';

  @override
  String get inventoryCopyCatalog =>
      'myAuditsTitle=میری گنتیاں~audit=انوینٹری آڈٹ~noAudits=کوئی گنتی تفویض نہیں~noAuditsBody=اس وقت آپ کو کوئی انوینٹری گنتی تفویض نہیں ہے۔~draftsUnreadable=اس فون پر محفوظ گنتیاں ابھی پڑھی نہیں جا سکیں۔ کچھ تبدیل نہیں ہوا۔ دوبارہ کوشش کریں۔~unsyncedLines=%n گنی گئی لائنیں اس فون پر محفوظ ہیں اور ابھی بھیجی نہیں گئیں۔ کھولنے کے لیے دبائیں۔~unsyncedLines_one=1 گنی گئی لائن اس فون پر محفوظ ہے اور ابھی بھیجی نہیں گئی۔ کھولنے کے لیے دبائیں۔~pendingN=%n نہیں بھیجی گئیں~overdue=تاخیر شدہ~due=آخری تاریخ~notCounting=یہ آڈٹ گنتی کے لیے کھلا نہیں ہے۔~notProvisionedTitle=انوینٹری گنتی ابھی ترتیب نہیں دی گئی~notProvisionedBody=سرور پر ابھی انوینٹری گنتی فعال نہیں ہے۔ آپ کے منتظم کو انوینٹری سیٹ اپ مکمل کرنا ہوگا۔~loadFailed=یہ لوڈ نہیں ہو سکا۔~countTitle=بلائنڈ گنتی~resumed=دوبارہ شروع: آپ کے پچھلے سیشن کی %n لائنیں۔~noLocations=اس آڈٹ میں کوئی مقام نہیں ہے۔~progress=گنے گئے مقامات: %b میں سے %a~linesDone=%n لائنیں گنی گئیں~linesDone_one=1 لائن گنی گئی~unexpectedN=%n غیر متوقع~scanLocation=پہلے مقام کا لیبل اسکین کریں~scanItem=آئٹم، سیریل یا بارکوڈ اسکین کریں~scanCamera=کیمرے سے اسکین کریں~locations=مقامات~atLocation=گنتی کا مقام~scanningSerialsOf=سیریل اسکین ہو رہے ہیں~stopSerials=روکیں~serialTracked=سیریل سے ٹریک~linesN=%n لائنیں~linesN_one=1 لائن~myLines=یہاں میری گنتیاں~noLinesHere=اس مقام پر ابھی کچھ نہیں گنا گیا۔~confirmedZero=صفر (تصدیق شدہ)~notCountedYet=ابھی نہیں گنا~unexpected=غیر متوقع آئٹم~unexpectedHint=اس مقام کی فہرست میں نہیں۔ اس کا جائزہ لیا جائے گا۔~photosN=%n تصاویر~photosN_one=1 تصویر~submitN=%n گنی گئی لائنیں بھیجیں~submitN_one=1 گنی گئی لائن بھیجیں~submitDone=%n لائنیں بھیج دی گئیں۔~submitDone_one=1 لائن بھیج دی گئی۔~submitNothing=بھیجنے سے پہلے ایک لائن مکمل کریں۔~submitOffline=کنکشن نہیں۔ آپ کی گنتیاں اس فون پر محفوظ ہیں؛ سگنل آنے پر دوبارہ بھیجیں۔~submitQueued=کنکشن نہیں ہے۔ %n گنی ہوئی لائنیں کنکشن واپس آنے پر خود بخود بھیجی جائیں گی۔~submitQueued_one=کنکشن نہیں ہے۔ 1 گنی ہوئی لائن کنکشن واپس آنے پر خود بخود بھیجی جائے گی۔~submitPartial=کچھ لائنیں قبول نہیں ہوئیں یا ان کی تصاویر اپ لوڈ نہیں ہو سکیں۔ نشان زدہ لائنیں دیکھیں۔~submitFailed=گنتیاں بھیجی نہیں جا سکیں۔ یہ اب بھی اس فون پر محفوظ ہیں۔~draftSaveFailed=یہ فون ابھی گنتی محفوظ نہیں کر سکا۔ ایپ بند نہ کریں؛ دوبارہ کوشش کریں۔~serialCounted=سیریل گن لیا گیا۔~scan_locationSelected=مقام منتخب ہو گیا۔~scan_serialItemSelected=اب ہر یونٹ کا سیریل اسکین کریں۔~scan_locationOutOfScope=یہ مقام اس آڈٹ کا حصہ نہیں ہے۔~scan_duplicateSerial=یہ سیریل اس آڈٹ میں پہلے ہی گنا جا چکا ہے۔~scan_needsLocation=آئٹم گننے سے پہلے مقام کا لیبل اسکین کریں۔~countedQty=گنی گئی مقدار~confirmZero=یہاں کچھ نہیں ملا~confirmZeroHint=دیکھنے کے بعد ہی نشان لگائیں: خالی خانہ صفر کی گنتی نہیں ہے۔~serialOne=ایک سیریل والا یونٹ۔~condition=حالت~condition_good=اچھی~condition_damaged=خراب~condition_repairable=مرمت کے قابل~condition_quarantine=قرنطینہ~condition_scrap=اسکریپ~remarks=ریمارکس (اختیاری)~photo=تصویر~addPhoto=تصویر شامل کریں~photoFailed=تصویر نہیں لی جا سکی۔~removeLine=ہٹائیں~saveLine=محفوظ کریں~enterQty=گنی گئی مقدار درج کریں، یا یہاں کچھ نہیں ملا پر نشان لگائیں۔~invalidQty=مقدار منفی نہیں ہو سکتی۔~confirmZeroFirst=صفر کے لیے یہاں کچھ نہیں ملا پر نشان لگائیں۔~state_draft=فون پر~state_submitted=بھیج دیا~state_rejected=قبول نہیں~status_draft=مسودہ~status_scheduled=شیڈول~status_assigned=تفویض شدہ~status_in_progress=جاری~status_counting_completed=گنتی مکمل~status_reconciliation=مطابقت~status_recount=دوبارہ گنتی~status_investigation=تحقیقات~status_approval=منظوری کا انتظار~status_adjustment_posted=ایڈجسٹمنٹ درج~status_closed=بند~status_cancelled=منسوخ~status_rejected=مسترد~status_unknown=حالت درج نہیں~type_full=مکمل گنتی~type_partial=جزوی گنتی~type_cycle=سائیکل گنتی~type_category=زمرہ گنتی~type_high_value=زیادہ قیمت گنتی~type_surprise=اچانک گنتی~type_bin=بن گنتی~type_tyre_serial=ٹائر سیریل گنتی~type_vehicle_tyre=گاڑی ٹائر گنتی~transfersTitle=اسٹاک منتقلیاں~transfer=منتقلی~noTransfers=کوئی منتقلی نہیں~noTransfersBody=آپ کو کوئی اسٹاک منتقلی نظر نہیں آ رہی۔~tstatus_dispatched=روانہ~tstatus_in_transit=راستے میں~tstatus_partially_received=جزوی وصول~tstatus_completed=مکمل~tstatus_cancelled=منسوخ~tstatus_unknown=حالت درج نہیں~dispatchTitle=اسٹاک روانہ کریں~scanFrom=روانگی کے مقام کا لیبل اسکین کریں~scanTo=منزل کے مقام کا لیبل اسکین کریں~from=سے~to=تک~items=اشیاء~noItemsScanned=ابھی کوئی آئٹم اسکین نہیں ہوا۔~needFrom=وہ مقام اسکین کریں جہاں سے اسٹاک نکلتا ہے۔~needTo=وہ مقام اسکین کریں جہاں اسٹاک جاتا ہے۔~sameLocation=روانگی اور منزل الگ مقام ہونے چاہئیں۔~needLines=کم از کم ایک لائن شامل کریں۔~dispatchSend=روانہ کریں~dispatchDone=منتقلی روانہ ہو گئی۔~transferOffline=کنکشن نہیں۔ کچھ نہیں بھیجا گیا؛ سگنل آنے پر دوبارہ کوشش کریں۔~transferFailed=منتقلی محفوظ نہیں ہو سکی۔~receiveTitle=منتقلی وصول کریں~noLines=اس منتقلی میں کوئی لائن نہیں۔~outstanding=ابھی آنا باقی~outstandingUnknown=بھیجی گئی مقدار درج نہیں~receiveSend=وصولی کی تصدیق کریں~receiveDone=وصولی درج ہو گئی۔~manualSendNote=آپ کی گنتی اس فون پر رہتی ہے جب تک سرور تصدیق نہ کرے۔ سگنل نہ ہونے پر مکمل لائنیں (اپنی تصاویر سمیت) کنکشن واپس آنے پر خود بخود بھیجی جاتی ہیں۔ ابھی بھیجنے کے لیے بھیجیں دبائیں۔~finishCounting=گنتی مکمل کریں~finishNote=جب ہر مقام گن کر بھیج دیا جائے تو گنتی مکمل کریں تاکہ آڈٹ کا ملان ہو سکے۔ اس کے بعد گنتی شامل نہیں کی جا سکتی۔~finishUnsent=%n لائنیں ابھی اس فون پر ہیں۔ گنتی مکمل کرنے سے پہلے انہیں بھیجیں۔~finishUnsent_one=1 لائن ابھی اس فون پر ہے۔ گنتی مکمل کرنے سے پہلے اسے بھیجیں۔~finishNotOpen=اس آڈٹ پر گنتی کھلی نہیں ہے، اس لیے اسے مکمل نہیں کیا جا سکتا۔~finishOffline=کنکشن نہیں۔ گنتی مکمل کرنے کے لیے سگنل درکار ہے؛ کچھ تبدیل نہیں ہوا۔~finishConfirmTitle=گنتی مکمل کریں؟~finishConfirmBody=آڈٹ ملان کے مرحلے میں چلا جائے گا اور مزید گنتی شامل نہیں ہو سکے گی۔ یقینی بنائیں کہ ہر مقام گنا جا چکا ہے۔~finishCancel=گنتی جاری رکھیں~finishDone=گنتی مکمل ہو گئی۔ آڈٹ ملان کے لیے تیار ہے۔~finishFailed=گنتی مکمل نہیں ہو سکی۔ دوبارہ کوشش کریں۔~pi_title=فزیکل انوینٹری~pi_entry=فزیکل انوینٹری~pi_pendingN=%n بھیجنے کے منتظر~pi_startLead=شیلف پر موجود اشیاء درج کریں۔ یہاں کچھ بھی سرکاری اسٹاک نہیں بدلتا؛ مینیجر بعد میں ابتدائی بیلنس منظور کرتا ہے۔~pi_store=اسٹور~pi_start=فزیکل انوینٹری شروع کریں~pi_pickStore=پہلے اسٹور منتخب کریں۔~pi_scanHint=بن لیبل، بارکوڈ، SKU، OEM یا متبادل نمبر اسکین کریں یا لکھیں~pi_scanned=اسکین شدہ~pi_change=تبدیل کریں~pi_variantUnknown=مواد (قسم معلوم نہیں)~pi_describe=نہیں ملا؟ چیز کی تفصیل لکھیں~pi_ref_description=تفصیل~pi_ref_manufacturer=صانع~pi_ref_oem=OEM پارٹ نمبر~pi_ref_aftermarket=متبادل پارٹ نمبر~pi_ref_company_sku=کمپنی SKU~pi_unidentifiedHint=قیمت یا پرچیز آرڈر ضروری نہیں۔ نامعلوم اشیاء کو عارضی حوالہ ملتا ہے اور جائزے تک جاری نہیں ہو سکتیں۔~pi_qty=مقدار~pi_uom=یونٹ~pi_condition=حالت~pi_ownership=ملکیت~pi_locationHint=ریک، شیلف یا بن~pi_remarks=تبصرے~pi_photoRole=تصویر میں~pi_takePhoto=تصویر لیں~pi_photosN=%n تصاویر~pi_saveNext=محفوظ کریں اور اگلا~pi_leave=سیشنز پر واپس~pi_ledgerRule=محفوظ اشیاء بھیجے جانے تک اسی فون پر رہتی ہیں۔ سرکاری اسٹاک صرف تب بدلتا ہے جب کوئی دوسرا شخص ابتدائی بیلنس منظور کرے۔~pi_noMatch=کوئی منظور شدہ مواد نہیں ملا۔ چیز کی تفصیل لکھ کر محفوظ کریں۔~pi_searchOffline=آف لائن: چیز کی تفصیل لکھیں؛ بعد میں بھیجی جائے گی۔~pi_qtyInvalid=صفر یا اس سے زیادہ مقدار درج کریں۔~pi_savedLocal=محفوظ ہو گیا۔ اگلی چیز کے لیے تیار۔~pi_saveFailed=فون چیز محفوظ نہیں کر سکا۔ کچھ ضائع نہیں ہوا؛ دوبارہ کوشش کریں۔~pi_cls_genuine=اصلی~pi_cls_oes=OES~pi_cls_aftermarket=متبادل~pi_cls_unknown=غیر تصدیق شدہ~pi_cond_new=نیا~pi_cond_used=استعمال شدہ~pi_cond_refurbished=مرمت شدہ~pi_cond_repairable=قابل مرمت~pi_cond_damaged=خراب~pi_cond_scrap=کباڑ~pi_cond_unknown=نامعلوم~pi_own_owned=کمپنی کی ملکیت~pi_own_consignment=امانت~pi_own_supplier=سپلائر کی ملکیت~pi_own_customer=گاہک کی ملکیت~pi_own_unknown=نامعلوم~pi_role_item=چیز~pi_role_label=لیبل~pi_role_location=مقام~pi_role_packaging=پیکنگ~pi_role_damage=نقصان~pi_role_other=دیگر~pi_attention=چیز پر توجہ درکار~pi_dismiss=نظر انداز کریں~pi_err_photo_missing=ایک تصویر کی فائل بھیجنے سے پہلے فون سے ہٹ گئی۔ چیز خود محفوظ ہے؛ گمشدہ تصویر قبول کرنے کے لیے نظر انداز کریں۔~pi_err_photo_read_failed=ایک تصویر ابھی پڑھی نہیں جا سکی۔ یہ فون پر رہے گی اور بعد میں بھیجی جائے گی۔~pi_noStores=آپ کے لیے ابھی کوئی اسٹور سیٹ نہیں۔ ایڈمنسٹریٹر سے ویب پر اسٹور شامل کرنے کو کہیں۔~pi_scanStoreLabel=یا اسٹور یا بن کا لیبل اسکین کریں~pi_bin=بن~pi_clearBin=بن ہٹائیں~pi_binUnknown=یہ لیبل نہیں ملا۔ فہرست سے اسٹور منتخب کریں۔~pi_binOtherStore=یہ بن کسی دوسرے اسٹور کا ہے۔~pi_binOffline=آف لائن: بن محفوظ ہے۔ آئٹم بھیجتے وقت اس کی جانچ ہوگی۔~pi_captureTitle=ابتدائی فزیکل انوینٹری~pi_online=آن لائن~pi_offline=آف لائن~pi_location=مقام~pi_chooseBin=بن منتخب کرنے کے لیے ٹیپ کریں~pi_scanBin=بن کا لیبل اسکین کریں~pi_searchHint=بارکوڈ اسکین کریں / SKU، OEM یا پارٹ نمبر تلاش کریں...~pi_ref_part_number=مینوفیکچرر پارٹ نمبر~pi_classification=درجہ بندی~pi_clsPick_genuine=اصلی OEM~pi_clsPick_aftermarket=متبادل~pi_clsPick_unknown=نامعلوم~pi_clsFromCatalog=منظور شدہ مواد سے طے شدہ~pi_photoEvidence=تصویری ثبوت (کم از کم 1 ضروری)~pi_slot_label=پارٹ نمبر~pi_photoRequired=محفوظ کرنے سے پہلے کم از کم ایک تصویر لیں۔~pi_removePhoto=تصویر ہٹائیں~pi_saveCountNext=محفوظ کریں اور اگلا آئٹم گنیں~pi_moreDetails=مزید تفصیلات~pi_qtyMinus=مقدار کم کریں (10 کے لیے دبائے رکھیں)~pi_qtyPlus=مقدار بڑھائیں (10 کے لیے دبائے رکھیں)~jc_menu=جاری کریں یا واپس لیں~jc_issueTitle=جاب کارڈ پر جاری کریں~jc_returnTitle=جاب کارڈ سے واپسی~jc_stockLine=اسٹاک لائن~jc_jobCard=جاب کارڈ نمبر~jc_find=جاب کارڈ چیک کریں~jc_asset=اثاثہ~jc_status=حیثیت~jc_notFound=اس نمبر کا کوئی جاب کارڈ آپ کو نظر نہیں آتا۔~jc_lookupFailed=جاب کارڈ چیک نہیں ہو سکا۔ کنکشن چیک کر کے دوبارہ کوشش کریں۔~jc_checkFirst=بھیجنے سے پہلے جاب کارڈ چیک کریں۔~jc_closed=یہ جاب کارڈ بند ہے۔ اس پر سامان جاری نہیں ہو سکتا۔~jc_qty=مقدار~jc_reason=وجہ~jc_reasonOptional=وجہ (اختیاری)~jc_onHand=موجود~jc_available=دستیاب~jc_send=اسٹاک جاری کریں~jc_sendReturn=اسٹاک واپس کریں~jc_needStock=اسٹاک لائن منتخب کریں۔~jc_needJobCard=جاب کارڈ نمبر درج کریں۔~jc_needQty=صفر سے زیادہ مقدار درج کریں۔~jc_moreThanOnHand=یہ اس لائن پر دستیاب مقدار سے زیادہ ہے۔~jc_needReason=واپسی کی وجہ لکھیں۔~jc_issued=اسٹاک جاب کارڈ پر جاری ہو گیا۔~jc_returned=اسٹاک جاب کارڈ سے واپس آ گیا۔~jc_alreadyPosted=یہ پہلے ہی درج تھا۔ کچھ بھی دو بار درج نہیں ہوا۔~jc_shortage=اسٹاک کافی نہیں: %n دستیاب۔ کچھ درج نہیں ہوا۔~jc_reserved=اس جاب کارڈ کے لیے محفوظ: %n۔ اجرا یہی ریزرویشن استعمال کرتا ہے۔~jc_reservedOldest=(%n ریزرویشنز، سب سے پرانی پہلے استعمال ہوتی ہے۔)~jc_noReservation=اس اسٹاک لائن پر اس جاب کارڈ کی کوئی کھلی ریزرویشن نہیں۔~jc_reservationFailed=ریزرویشنز چیک نہیں ہو سکیں۔ اجرا پھر بھی بھیجا جا سکتا ہے۔~jc_offline=کنکشن نہیں۔ کچھ درج نہیں ہوا؛ آن لائن ہونے پر دوبارہ کوشش کریں۔~jc_failed=اسٹاک منتقل نہیں ہو سکا۔ دوبارہ کوشش کریں۔~jc_onlineNote=کنکشن ضروری ہے۔ اسٹاک صرف سرور کی تصدیق پر منتقل ہوتا ہے۔~jc_returnNote=واپسی صرف اتنی ہو سکتی ہے جتنی اس جاب کارڈ نے اس لائن سے لی، اور اسی لاگت پر واپس آتی ہے جس پر جاری ہوئی تھی۔~sr_entry=سامان وصول کریں~sr_title=سامان وصول کریں~sr_intro=منظور شدہ پرچیز آرڈر کے مقابل جو آیا وہ درج کریں۔ اسٹاک میں مقدار صرف دوسرے شخص کی منظوری کے بعد شامل ہوگی۔~sr_noLines=پرچیز آرڈر کی کوئی کھلی لائن نہیں~sr_noLinesBody=آپ کی سائٹس پر وصول کرنے کو کچھ کھلا نہیں۔ پرچیز آرڈر منظور شدہ یا آرڈر شدہ ہو اور اس میں لائنیں ہوں، اور آپ کی سائٹس نام سے آپ کو دی گئی ہوں۔~sr_search=پرچیز آرڈر، آئٹم کوڈ یا نام تلاش کریں~sr_open=باقی %n~sr_ordered=آرڈر %n~sr_mine=میری حالیہ وصولیاں~sr_status_pending=منظوری کا انتظار~sr_status_approved=منظور، اسٹاک میں~sr_status_rejected=مسترد~sr_status_cancelled=واپس لی گئی~sr_formTitle=ڈیلیوری درج کریں~sr_qtyReceived=وصول شدہ مقدار~sr_qtyRejected=مسترد مقدار~sr_rejectionReason=مسترد کرنے کی وجہ~sr_location=وصولی کی جگہ~sr_noLocation=اس سائٹ پر وصولی کی کوئی جگہ نہیں۔ ایڈمن سے شامل کرائیں۔~sr_deliveryNoteNo=ڈیلیوری نوٹ نمبر (اختیاری)~sr_notes=نوٹس (اختیاری)~sr_photo=ڈیلیوری نوٹ کی تصویر (اختیاری)~sr_photoTaken=تصویر لگا دی گئی~sr_photoRemove=تصویر ہٹائیں~sr_noPrice=یونٹ قیمت اور لاگت پرچیز آرڈر سے آتی ہیں، آپ انہیں نہیں بدل سکتے۔~sr_send=منظوری کے لیے بھیجیں~sr_sent=وصولی منظوری کے لیے بھیج دی گئی~sr_alreadySent=یہ وصولی پہلے ہی بھیجی جا چکی ہے~sr_withdraw=واپس لیں~sr_withdrawn=وصولی واپس لے لی گئی~sr_offline=کنکشن نہیں۔ کچھ نہیں بھیجا گیا۔ آن لائن ہونے پر دوبارہ کوشش کریں، ایک ہی وصولی دو بار درج نہیں ہوگی۔~sr_failed=وصولی نہیں بھیجی جا سکی۔ دوبارہ کوشش کریں۔~sr_photoFailed=تصویر اپ لوڈ نہیں ہو سکی۔ کچھ نہیں بھیجا گیا۔ دوبارہ کوشش کریں یا تصویر ہٹا دیں۔~sr_qtyRequired=وصول شدہ مقدار درج کریں۔~sr_qtyPositive=مقدار صفر سے زیادہ ہونی چاہیے۔~sr_qtyTooLarge=یہ مقدار بہت زیادہ ہے۔~sr_rejectedRange=مسترد مقدار منفی یا وصول شدہ سے زیادہ نہیں ہو سکتی۔~sr_reasonRequired=سامان مسترد کرنے کی وجہ لکھیں۔~sr_overOpen=اس لائن پر باقی مقدار سے زیادہ ہے۔~sr_locationRequired=وصولی کی جگہ منتخب کریں۔~sr_noteTooLong=ڈیلیوری نوٹ نمبر بہت لمبا ہے۔~sr_onlineNote=صرف آن لائن۔ دوسرے شخص کی منظوری تک اسٹاک نہیں بدلتا۔~sr_qtyInvalid=مقدار صرف عدد میں لکھیں، جیسے 12 یا 2.5، کوما کے بغیر۔~sr_rejectedInvalid=مسترد مقدار صرف عدد میں لکھیں، یا خالی چھوڑ دیں۔~sr_photoOffline=کنکشن نہیں۔ تصویر لینے سے پہلے کنکشن جوڑیں، یہ وصولی کے ساتھ اپ لوڈ ہوتی ہے۔~sr_withdrawTitle=یہ وصولی واپس لیں؟~sr_withdrawBody=یہ منظوری کے لیے نہیں جائے گی اور اسٹاک نہیں بدلے گا۔ آپ ڈیلیوری دوبارہ درج کر سکتے ہیں۔~sr_keep=رہنے دیں~sr_errSite=یہ سائٹ نام سے آپ کو نہیں دی گئی۔ ایڈمن سے اپنی سائٹس میں شامل کرائیں۔~sr_errPoStatus=یہ پرچیز آرڈر ابھی منظور یا جاری نہیں ہوا۔~sr_errLineClosed=پرچیز آرڈر کی یہ لائن پہلے ہی بند ہے۔~sr_errNotKeeper=وصول شدہ سامان صرف منظور شدہ اسٹور کیپر درج کر سکتا ہے۔~sr_more=مزید~sr_noMatch=آپ کی تلاش سے کوئی کھلی لائن نہیں ملی۔~removePhoto=تصویر ہٹائیں~sr_photoKept=تصویر اس فون پر محفوظ ہے۔ کنکشن ملنے پر دوبارہ بھیجیں۔~corr_action=یہاں اسٹاک درست کریں~corr_title=یہاں اسٹاک درست کریں~corr_note=اسٹاک ابھی نہیں بدلتا۔ کوئی دوسرا شخص آپ کی درخواست اور تصاویر دیکھتا ہے؛ منظوری کے بعد ہی اسٹاک درست ہوتا ہے۔~corr_inSystem=سسٹم میں~corr_countedShort=ابھی گنا~corr_difference=فرق~corr_countedNow=اس جگہ ابھی مقدار~corr_reasonPick=فرق کیوں ہے؟~corr_r_miscounted=غلط گنتی~corr_r_found_elsewhere=کسی اور جگہ ملا~corr_r_damaged=خراب~corr_r_missing=غائب~corr_r_wrong_item=غلط آئٹم~corr_r_entry_error=اندراج کی غلطی~corr_r_other=دیگر~corr_noteOptional=نوٹ (اختیاری)~corr_noteRequired=بتائیں کیا غلط ہے~corr_photos=تصاویر (کم از کم 1)~corr_photoHint=شیلف یا بن کی تصویر لیں جو اصل موجود چیز دکھائے۔ زیادہ سے زیادہ 6۔~corr_moveToggle=کچھ کسی اور جگہ ملا~corr_moveHint=وہاں ملی مقدار منظوری پر اس جگہ میں شامل ہو جاتی ہے۔~corr_moveTo=یہاں ملا~corr_moveQty=وہاں ملی مقدار~corr_blindNote=بلائنڈ گنتی: سسٹم کی مقدار نہیں دکھائی جاتی۔ جو گنا وہ درج کریں۔~corr_send=منظوری کے لیے بھیجیں~corr_sent=منظوری کے لیے بھیج دیا گیا۔~corr_savedOffline=اس فون پر محفوظ ہو گیا۔ کنکشن واپس آنے پر خود بخود بھیج دیا جائے گا۔~corr_saveFailed=یہ فون درخواست محفوظ نہیں کر سکا۔ دوبارہ کوشش کریں۔~corr_currentFailed=اس جگہ کی مقدار نہیں پڑھی جا سکی۔ کنکشن چیک کر کے دوبارہ کوشش کریں۔~corr_qtyRequired=اس جگہ ابھی کی مقدار درج کریں۔~corr_reasonRequired=بتائیں کیا غلط ہے (کم از کم 3 حروف)۔~corr_reasonTooLong=نوٹ 1000 حروف سے کم رکھیں۔~corr_qtyInvalid=مقدار عدد ہونی چاہیے، صفر یا زیادہ۔~corr_moveQtyInvalid=دوسری جگہ کتنے ملے درج کریں۔~corr_moveSame=دوسری جگہ مختلف ہونی چاہیے۔~corr_movePick=وہ جگہ منتخب کریں جہاں ملے۔~corr_noChange=مقدار سسٹم کے برابر ہے۔ درست کرنے کو کچھ نہیں۔~corr_photoRequired=کم از کم ایک تصویر لیں۔~corr_photoTooMany=زیادہ سے زیادہ 6 تصاویر۔~corr_photoFailed=تصویر نہیں لی جا سکی یا اپ لوڈ نہیں ہوئی۔ دوبارہ کوشش کریں۔~corr_photoLost=ایک تصویر بھیجنے سے پہلے اس فون سے ہٹ گئی۔ درخواست دوبارہ کریں۔~corr_failed=درخواست نہیں بھیجی جا سکی۔ دوبارہ کوشش کریں۔~corr_notSetUp=اسٹاک درستگی ابھی سرور پر فعال نہیں۔~corr_offline=کنکشن نہیں۔ کنکشن آنے پر بھیج دیا جائے گا۔~corr_alreadyOpen=اس جگہ کے لیے ایک درستگی پہلے سے منتظر ہے۔~corr_notYours=صرف وہی شخص اس اندراج سے درستگی مانگ سکتا ہے جس نے اسے درج کیا۔~corr_notFound=یہ اندراج یا جگہ نہیں ملی۔~corr_changed=کھولنے کے بعد یہاں اسٹاک بدل گیا۔ ریفریش کر کے دوبارہ گنیں۔~corr_stale=اس درخواست کے بعد اسٹاک بدل گیا۔ دوبارہ گنتی کروائیں۔~corr_ownRequest=آپ اپنی درخواست کا فیصلہ نہیں کر سکتے۔~corr_adminOnly=اسٹاک درستگی صرف ایڈمن پوسٹ کر سکتا ہے۔~corr_noApprove=آپ کو اسٹاک ایڈجسٹمنٹ منظوری کی اجازت چاہیے۔~corr_alreadyDecided=اس درخواست کا فیصلہ ہو چکا ہے۔~corr_rejectNote=مسترد کرنے کی وجہ بتائیں۔~corr_scope=یہ جگہ آپ کی سائٹس سے باہر ہے۔~corr_itemSection=درستگیاں~corr_reviewOpen=درخواستیں دیکھیں~corr_reviewTitle=جائزے کے لیے اسٹاک درستگیاں~corr_reviewEmpty=کوئی درستگی کی درخواست منتظر نہیں۔~corr_search=آئٹم کوڈ، نام یا مقام تلاش کریں~corr_noMatch=کوئی زیر التوا درخواست آپ کی تلاش سے میل نہیں کھاتی۔~corr_none=اس آئٹم کی کوئی درستگی نہیں۔~corr_waitingPhone=اس فون سے بھیجے جانے کا منتظر۔~corr_movedLine=%q یہاں ملا: %l~corr_by=درخواست: %n~corr_decidedBy=فیصلہ: %n~corr_yours=آپ کی درخواست: فیصلہ کوئی دوسرا کرے گا۔~corr_approve=منظور کریں اور درست کریں~corr_reject=مسترد کریں~corr_rejectTitle=یہ درستگی مسترد کریں؟~corr_rejectWhy=کیوں مسترد ہے؟~corr_cancel=منسوخ~corr_approved=منظور ہو گیا۔ اسٹاک درست ہو گیا۔~corr_rejected=مسترد۔ اسٹاک نہیں بدلا۔~corr_s_submitted=منتظر~corr_s_approved=منظور~corr_s_rejected=مسترد~corr_s_cancelled=واپس لیا~corr_lastCounted=گنا %d~corr_lastMoved=حرکت %d~corr_locationsN=%n جگہیں~retry=دوبارہ کوشش کریں~pi_fitsVehicle=گاڑی پر لگتا ہے~pi_neededAt=درکار مقام~pi_useUnread=گاڑی اور مقام کی تفصیل لوڈ نہیں ہو سکی۔~home_storeTools=مزید اسٹور ٹولز~pi_noAccess=فزیکل انوینٹری نہیں کھل سکتی: آپ کے اکاؤنٹ کے لیے اسٹاک گنتی کی رسائی بند ہے۔ منتظم سے اسے آن کرنے کو کہیں۔';

  @override
  String get captchaSemanticLabel => 'سیکیورٹی چیک';

  @override
  String get captchaLoading => 'سیکیورٹی چیک لوڈ ہو رہا ہے...';

  @override
  String get captchaPrompt => 'جاری رکھنے کے لیے سیکیورٹی چیک مکمل کریں۔';

  @override
  String get captchaSolved => 'سیکیورٹی چیک مکمل ہو گیا۔';

  @override
  String get captchaExpired =>
      'سیکیورٹی چیک کی میعاد ختم ہو گئی۔ دوبارہ کوشش کریں۔';

  @override
  String get captchaLoadFailed =>
      'سیکیورٹی چیک لوڈ نہیں ہو سکا۔ اپنا کنکشن چیک کریں اور دوبارہ کوشش کریں۔';

  @override
  String get captchaTimedOut =>
      'سیکیورٹی چیک میں بہت زیادہ وقت لگ رہا ہے۔ اپنا کنکشن چیک کریں اور دوبارہ کوشش کریں۔';

  @override
  String get captchaRefused =>
      'سیکیورٹی چیک قبول نہیں ہوا۔ اسے دوبارہ مکمل کریں اور پھر کوشش کریں۔';

  @override
  String vehicle360TyreMapFrom(String date) {
    return '$date کے معائنے سے';
  }

  @override
  String get vehicle360TyreMapLoadFailed => 'ٹائر ریڈنگز لوڈ نہیں ہو سکیں';

  @override
  String get inspectionMeterLooksLikeDate =>
      'یہ تاریخ ہے، ریڈنگ نہیں۔ اگر مشین پر میٹر نہیں ہے تو خالی چھوڑ دیں۔';

  @override
  String get approvalsBulkSelect => 'منتخب کریں';

  @override
  String get approvalsBulkSelectAll => 'سب منتخب کریں';

  @override
  String approvalsBulkApproveSelected(int count) {
    return '$count منتخب منظور کریں';
  }

  @override
  String get approvalsBulkNoSignatureTitle => 'پہلے اپنا دستخط محفوظ کریں';

  @override
  String get approvalsBulkNoSignatureMessage =>
      'ایک ساتھ کئی منظور کرنے پر ہر ایک پر آپ کا محفوظ دستخط لگتا ہے۔ پروفائل میں اپنا دستخط بنا کر محفوظ کریں، پھر دوبارہ کوشش کریں۔';

  @override
  String get approvalsBulkSignatureUnavailable =>
      'آپ کا محفوظ دستخط چیک نہیں ہو سکا۔ کنکشن چیک کر کے دوبارہ کوشش کریں۔';

  @override
  String approvalsBulkConfirmTitle(int count) {
    return '$count معائنے منظور کریں؟';
  }

  @override
  String get approvalsBulkConfirmMessage =>
      'ہر ایک پر آپ کا محفوظ دستخط لگے گا۔ جن معائنوں میں ٹائر کی ریڈنگ نامکمل ہے وہ چھوڑ دیے جائیں گے اور زیرِ التوا رہیں گے۔';

  @override
  String get approvalsBulkResultTitle => 'اجتماعی منظوری مکمل';

  @override
  String approvalsBulkResultMessage(
      int approved, int skipped, int decided, int failed) {
    return 'منظور: $approved\nٹائر ریڈنگ نامکمل، چھوڑے گئے: $skipped\nکسی اور نے پہلے فیصلہ کیا: $decided\nناکام: $failed';
  }

  @override
  String approvalsBulkProgress(int done, int total) {
    return '$total میں سے $done منظور ہو رہے ہیں';
  }

  @override
  String get driverChargeSectionTitle => 'میرے ذمے رقوم';

  @override
  String get driverChargeNone => 'اس ڈرائیور پر کوئی رقم درج نہیں۔';

  @override
  String driverChargeOutstanding(String amount) {
    return 'باقی: $amount';
  }

  @override
  String get driverChargeFilterAll => 'سب';

  @override
  String get driverChargeLoadError =>
      'رقوم لوڈ نہیں ہو سکیں۔ کنکشن چیک کر کے دوبارہ کوشش کریں۔';

  @override
  String get driverChargeLoadMore => 'مزید لوڈ کریں';

  @override
  String driverChargeDetailTitle(String number) {
    return 'واجب الادا $number';
  }

  @override
  String get driverChargeAmount => 'رقم';

  @override
  String get driverChargeDeducted => 'اب تک کٹوتی';

  @override
  String get driverChargeStatusLabel => 'حیثیت';

  @override
  String get driverChargeCategoryLabel => 'زمرہ';

  @override
  String get driverChargeLinkedRecord => 'منسلک ریکارڈ';

  @override
  String get driverChargeVehicle => 'گاڑی';

  @override
  String get driverChargeIncident => 'واقعے کی تاریخ اور وقت';

  @override
  String get driverChargeIssuedAt => 'جاری ہونے کا وقت';

  @override
  String get driverChargeNotifiedAt => 'آپ کو مطلع کرنے کا وقت';

  @override
  String get driverChargeBasis => 'واجب الادا کی تحریری وجہ';

  @override
  String get driverChargeEvidence => 'ثبوت';

  @override
  String get driverChargeNoEvidence =>
      'کوئی ثبوت درج نہیں۔ یہ واجب الادا منسلک ریکارڈ پر مبنی ہے۔';

  @override
  String get driverChargeSignatures => 'دستخط';

  @override
  String driverChargeSignedBy(String name, String time) {
    return '$name نے $time پر دستخط کیے (سرور کا وقت)';
  }

  @override
  String get driverChargeSignatureHidden =>
      'آپ کی رسائی کی سطح پر دستخط کی تصویر نہیں دکھائی جاتی۔';

  @override
  String get driverChargeDecisions => 'جائزے اور فیصلے';

  @override
  String get driverChargeNoDecisions => 'ابھی کوئی جائزہ درج نہیں۔';

  @override
  String get driverChargeSchedule => 'کٹوتی کا شیڈول';

  @override
  String get driverChargeNoSchedule => 'کوئی کٹوتی شیڈول نہیں۔';

  @override
  String driverChargeInstalmentLine(
      String month, String amount, String status) {
    return '$month: $amount ($status)';
  }

  @override
  String driverChargeCapLine(String percent) {
    return 'کوئی ماہانہ قسط تنخواہ کے $percent% سے زیادہ نہیں ہو سکتی۔';
  }

  @override
  String get driverChargeAppealTitle => 'اپیل';

  @override
  String get driverChargeNoAppeal => 'کوئی اپیل دائر نہیں کی گئی۔';

  @override
  String driverChargeAppealFiled(String time) {
    return 'اپیل $time پر دائر کی گئی';
  }

  @override
  String driverChargeAppealOutcome(String outcome) {
    return 'نتیجہ: $outcome';
  }

  @override
  String get driverChargeAppealPending =>
      'ایسے شخص کے فیصلے کا انتظار ہے جس نے یہ واجب الادا جاری یا منظور نہیں کیا۔';

  @override
  String get driverChargeTimeline => 'مکمل ٹائم لائن';

  @override
  String get driverChargeSharePdf => 'نوٹس PDF شیئر کریں';

  @override
  String get driverChargePdfFailed => 'نوٹس PDF نہیں بن سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get driverChargeRespond => 'اس واجب الادا کا جواب دیں';

  @override
  String get driverChargeAccept => 'قبول کریں';

  @override
  String get driverChargeDispute => 'اعتراض کریں';

  @override
  String get driverChargeStatementTitle => 'وہ بیان جس پر آپ دستخط کر رہے ہیں';

  @override
  String get driverChargeStatementLanguage =>
      'اس بیان کی زبان جس پر آپ دستخط کرتے ہیں';

  @override
  String get driverChargeStatementReadAloud =>
      'اگر آپ یہ نہیں پڑھ سکتے تو دستخط سے پہلے اپنے سپروائزر سے کہیں کہ آپ کو پڑھ کر سنائے۔';

  @override
  String get driverChargePhotosTitle => 'اس چارج کی تصویریں';

  @override
  String get driverChargePhotosNone => 'اس چارج کے ساتھ کوئی تصویر نہیں ہے۔';

  @override
  String get driverChargePhotoUnavailable => 'تصویر لوڈ نہیں ہو سکی۔';

  @override
  String get driverChargePhotosSeen => 'جواب دینے سے پہلے تصویریں دیکھیں۔';

  @override
  String get driverChargeKsaRule =>
      'اس چارج پر سعودی لیبر قانون لاگو ہے۔ نقصان یا گمشدگی: صرف تب جب یہ آپ کی اپنی غلطی سے یا کمپنی کی ہدایات پر عمل نہ کرنے سے ہوا ہو، کسی دوسرے شخص یا ناگہانی آفت سے نہیں، اور ہر مہینے زیادہ سے زیادہ 5 دن کی تنخواہ۔ کوئی اور چارج، ٹریفک جرمانے سمیت: صرف آپ کی تحریری اجازت سے۔ تمام کٹوتیاں ملا کر: زیادہ سے زیادہ آدھی تنخواہ۔ یہ چارج ملنے کے دن سے آپ کے پاس اعتراض کے لیے 15 کام کے دن ہیں۔';

  @override
  String get driverChargeOtherRule =>
      'اس چارج پر کمپنی کی حد لاگو ہے۔ اس ملک کے لیے اس اصول کی ابھی قانونی تصدیق باقی ہے۔';

  @override
  String get driverChargeBlockNoFault =>
      'سعودی لیبر قانون (دفعہ 91): نقصان کسی دوسرے یا ناگہانی آفت سے ہوا، اس لیے یہ ڈرائیور سے کبھی نہیں کاٹا جائے گا۔';

  @override
  String get driverChargeFaultForceMajeure =>
      'ناگہانی آفت (کٹوتی نہیں ہو سکتی)';

  @override
  String get driverChargeFaultThirdParty =>
      'کسی دوسرے کی غلطی (کٹوتی نہیں ہو سکتی)';

  @override
  String get driverChargeFaultInstruction => 'کمپنی کی ہدایات پر عمل نہیں کیا';

  @override
  String get driverChargeFaultDriver => 'ڈرائیور کی اپنی غلطی';

  @override
  String get driverChargeFaultNone => 'درج نہیں';

  @override
  String get driverChargeFaultTitle => 'غلطی کا فیصلہ (دفعہ 91)';

  @override
  String get driverChargePdfFontFailed =>
      'عربی اور اردو حروف لوڈ نہیں ہو سکے، اس لیے کاغذ نہیں بنا۔ انٹرنیٹ کنکشن دیکھیں اور دوبارہ کوشش کریں۔';

  @override
  String get driverChargePhotoOpen => 'تصویر بڑی کر کے کھولیں';

  @override
  String get driverChargePhotoRetry => 'دوبارہ کوشش';

  @override
  String get driverChargePhotosWait =>
      'دستخط سے پہلے انتظار کریں جب تک ہر تصویر لوڈ نہ ہو جائے۔';

  @override
  String get driverChargePhotosBlocked =>
      'ایک تصویر لوڈ نہیں ہو سکی۔ دستخط سے پہلے آپ کو ہر تصویر دیکھنی ہے۔ دوبارہ کوشش پر ٹیپ کریں۔';

  @override
  String get driverChargeOtherRuleDriver =>
      'اس چارج پر کمپنی کی کٹوتی کی حد لاگو ہے۔';

  @override
  String driverChargeObjectionUntil(String date) {
    return 'آپ $date تک اعتراض کر سکتے ہیں۔';
  }

  @override
  String get driverChargeLangEnglish => 'English';

  @override
  String get driverChargeLangArabic => 'العربية';

  @override
  String get driverChargeLangUrdu => 'اردو';

  @override
  String driverChargeStatementConsent(String amount) {
    return 'میں اس کاغذ پر لکھا ہوا ڈرائیور ہوں۔ میں نے یہ چارج دیکھ لیا ہے: اس کی وجہ، ثبوت اور تصویریں۔ میں مانتا ہوں کہ اس چارج کے لیے مجھے کل $amount ادا کرنے ہیں۔ میں اجازت دیتا ہوں کہ کمپنی یہ رقم میری تنخواہ سے ماہانہ قسطوں میں کاٹے۔ کسی بھی مہینے کی قسط قانون کی ماہانہ حد سے زیادہ نہیں ہوگی، اور ہر مہینے کی رقم کاٹنے سے پہلے مجھے دکھائی جائے گی۔ یہ اجازت صرف اسی چارج کے لیے ہے۔ میں اس کاغذ پر لکھی مدت کے اندر اب بھی اعتراض کر سکتا ہوں۔';
  }

  @override
  String get driverChargeStatementDispute =>
      'میں اس کاغذ پر لکھا ہوا ڈرائیور ہوں۔ مجھے یہ چارج مل گیا ہے اور میں نے اس کی وجہ، ثبوت اور تصویریں دیکھ لی ہیں۔ میں ان وجوہات کی وجہ سے جو میں نے لکھی ہیں، اس چارج سے متفق نہیں ہوں۔ میرے دستخط صرف یہ بتاتے ہیں کہ مجھے یہ کاغذ مل گیا ہے۔ اس کا مطلب یہ نہیں کہ میں متفق ہوں۔ میں اس کاغذ پر لکھی مدت کے اندر اعتراض کر سکتا ہوں۔';

  @override
  String get driverChargeStatementWitness =>
      'میں نے دیکھا کہ اس چارج کا کاغذ اس پر لکھے ہوئے ڈرائیور کو دیا گیا۔ ڈرائیور نے اس پر دستخط کرنے یا جواب دینے سے انکار کیا۔ اس ریکارڈ کی تاریخ اور وقت سسٹم طے کرتا ہے۔';

  @override
  String get driverChargeBlockTitle => 'کٹوتی ابھی شیڈول نہیں ہو سکتی';

  @override
  String get driverChargeBlockConsent =>
      'سعودی لیبر قانون (آرٹیکل 92): یہ چارج تنخواہ سے صرف ڈرائیور کی تحریری اجازت سے کاٹا جا سکتا ہے۔ ڈرائیور متفق نہیں ہوا، اس لیے یہ نہیں کاٹا جا سکتا۔';

  @override
  String get driverChargeBlockObjection =>
      'ایک اعتراض کھلا ہے۔ پہلے اس کا فیصلہ ہونا ضروری ہے۔';

  @override
  String driverChargeBlockWindow(String date) {
    return 'ڈرائیور ابھی $date تک اعتراض کر سکتا ہے۔ اس سے پہلے کچھ بھی شیڈول نہیں ہو سکتا۔';
  }

  @override
  String driverChargeBlockWindowKsa(String date) {
    return 'سعودی لیبر قانون (آرٹیکل 91): ڈرائیور کے پاس اعتراض کے لیے $date تک 15 کام کے دن ہیں۔ اس سے پہلے کچھ بھی شیڈول نہیں ہو سکتا۔';
  }

  @override
  String get driverChargeStatementMissing =>
      'بیان لوڈ نہیں ہو سکا۔ دستخط سے پہلے ریفریش کریں۔';

  @override
  String get driverChargeAcknowledge =>
      'میں نے یہ بیان پڑھ لیا ہے اور اس پر دستخط سے متفق ہوں۔';

  @override
  String get driverChargeExplanation =>
      'آپ اس واجب الادا پر اعتراض کیوں کر رہے ہیں؟';

  @override
  String get driverChargeSignBelow => 'نیچے دستخط کریں';

  @override
  String get driverChargeSubmit => 'دستخط کر کے بھیجیں';

  @override
  String get driverChargeAppealAction => 'اس واجب الادا کے خلاف اپیل کریں';

  @override
  String get driverChargeAppealReason => 'آپ کی اپیل کی بنیاد';

  @override
  String get driverChargeAppealSubmit => 'اپیل بھیجیں';

  @override
  String get driverChargeAppealOnce =>
      'آپ ایک واجب الادا کے خلاف صرف ایک بار اپیل کر سکتے ہیں۔ اپیل کا فیصلہ وہ شخص کرتا ہے جس نے اسے جاری یا منظور نہیں کیا۔';

  @override
  String get driverChargeIssueExplanation =>
      'اعتراض کی وجہ کم از کم 10 حروف میں لکھیں۔';

  @override
  String get driverChargeIssueAck => 'تصدیق کریں کہ آپ نے بیان پڑھ لیا ہے۔';

  @override
  String get driverChargeIssueSignature => 'بھیجنے سے پہلے دستخط کریں۔';

  @override
  String get driverChargeIssueReason => 'اپیل کے لیے کم از کم 10 حروف لکھیں۔';

  @override
  String get driverChargeOffline =>
      'آپ آف لائن ہیں۔ واجب الادا کا جواب صرف آن لائن درج ہوتا ہے، اس لیے کچھ محفوظ نہیں ہوا۔ کنکشن جوڑ کر دوبارہ کوشش کریں۔';

  @override
  String get driverChargeSaved => 'آپ کا جواب سرور کے وقت کے ساتھ درج ہو گیا۔';

  @override
  String get driverChargeAppealSaved => 'آپ کی اپیل درج ہو گئی۔';

  @override
  String get driverChargeStaffReadOnly =>
      'نوٹس، جائزے، شیڈولنگ اور کٹوتیاں ویب پر درج ہوتی ہیں۔ یہ اسکرین انہیں صرف دکھاتی ہے۔';

  @override
  String get driverChargeNoActions =>
      'اس واجب الادا پر آپ کے لیے کوئی کارروائی زیر التوا نہیں۔';

  @override
  String get driverChargeStatusIssued => 'جاری ہوا، ابھی آپ کو نہیں بھیجا گیا';

  @override
  String get driverChargeStatusNotified => 'آپ کے جواب کا انتظار';

  @override
  String get driverChargeStatusAccepted => 'ڈرائیور نے قبول کیا';

  @override
  String get driverChargeStatusDisputed => 'ڈرائیور نے اعتراض کیا';

  @override
  String get driverChargeStatusRefused => 'انکار گواہ کے ساتھ درج کیا گیا';

  @override
  String get driverChargeStatusSupervisorApproved => 'سپروائزر نے منظور کیا';

  @override
  String get driverChargeStatusFinanceApproved => 'فنانس نے منظور کیا';

  @override
  String get driverChargeStatusUnderAppeal => 'زیر اپیل';

  @override
  String get driverChargeStatusScheduled => 'کٹوتی شیڈول ہے';

  @override
  String get driverChargeStatusDeducted => 'مکمل کٹوتی ہو گئی';

  @override
  String get driverChargeStatusWaived => 'معاف کر دیا گیا';

  @override
  String get driverChargeStatusCancelled => 'غلط جاری ہونے پر منسوخ';

  @override
  String get driverChargeCatTrafficFine => 'ٹریفک جرمانہ';

  @override
  String get driverChargeCatAccidentDamage => 'حادثے کا نقصان';

  @override
  String get driverChargeCatTyreDamage => 'ٹائر کا نقصان';

  @override
  String get driverChargeCatMissingItem => 'گمشدہ چیز';

  @override
  String get driverChargeCatHandoverDamage => 'حوالگی کے وقت نقصان';

  @override
  String get driverChargeCatOther => 'دیگر';

  @override
  String get driverChargeSrcAccident => 'حادثے کا کیس';

  @override
  String get driverChargeSrcHandover => 'گاڑی کی حوالگی';

  @override
  String get driverChargeSrcInspection => 'معائنہ';

  @override
  String get driverChargeSrcChecklist => 'چیک لسٹ';

  @override
  String get driverChargeSrcTyre => 'ٹائر ریکارڈ';

  @override
  String get driverChargeSrcFine => 'ٹریفک جرمانے کا ریکارڈ';

  @override
  String get driverChargeSrcNone => 'کوئی منسلک ریکارڈ نہیں';

  @override
  String get driverChargeReplaced =>
      'یہ واجب الادا غلط جاری ہونے پر منسوخ ہوا اور اس کی جگہ دوسرا جاری کیا گیا۔';

  @override
  String get handoverAuthSignaturesTitle => 'ڈرائیوروں کے دستخط';

  @override
  String get handoverAuthHanding => 'حوالے کرنے والا';

  @override
  String get handoverAuthReceiving => 'وصول کرنے والا';

  @override
  String get handoverAuthNotSigned => 'دستخط نہیں ہوئے';

  @override
  String handoverAuthSignedLine(String name, String time) {
    return '$name، $time پر دستخط کیے (سرور کا وقت)';
  }

  @override
  String get handoverAuthSignHanding =>
      'حوالے کرنے والے ڈرائیور کے طور پر دستخط کریں';

  @override
  String get handoverAuthSignReceiving =>
      'وصول کرنے والے ڈرائیور کے طور پر دستخط کریں';

  @override
  String get handoverAuthSignerName => 'دستخط کرنے والے کا نام';

  @override
  String get handoverAuthSignerHint =>
      'صرف اس وقت ضروری ہے جب ڈرائیور رجسٹر سے منتخب نہ کیا گیا ہو۔';

  @override
  String get handoverAuthHandingFirst =>
      'پہلے حوالے کرنے والا ڈرائیور دستخط کرتا ہے، پھر وصول کرنے والا۔';

  @override
  String get handoverAuthFrozen =>
      'دستخط شدہ ریکارڈ۔ مواد مقفل ہے اور تبدیل نہیں ہو سکتا۔';

  @override
  String get handoverAuthLocation => 'حوالگی کا مقام';

  @override
  String handoverAuthLocationCaptured(String coords) {
    return 'ڈیوائس نے درج کیا: $coords';
  }

  @override
  String get handoverAuthLocationDenied => 'مقام کی اجازت مسترد کر دی گئی۔';

  @override
  String get handoverAuthLocationUnavailable => 'مقام نہیں پڑھا جا سکا۔';

  @override
  String get handoverAuthLocationNone =>
      'ابھی کوئی مقام درج نہیں۔ ہر دستخط کے ساتھ مقام درج ہوتا ہے۔';

  @override
  String get handoverAuthOpenMap => 'نقشے میں کھولیں';

  @override
  String get handoverAuthReadingLocation => 'ڈیوائس کا مقام پڑھا جا رہا ہے...';

  @override
  String get handoverAuthSignSubmit => 'دستخط درج کریں';

  @override
  String get handoverAuthOffline =>
      'آپ آف لائن ہیں۔ حوالگی کا دستخط صرف آن لائن درج ہوتا ہے، اس لیے کچھ محفوظ نہیں ہوا۔ کنکشن جوڑ کر دوبارہ کوشش کریں۔';

  @override
  String get handoverAuthSigned => 'دستخط سرور کے وقت کے ساتھ درج ہو گیا۔';

  @override
  String handoverAuthDocumentNo(String number) {
    return 'دستاویز نمبر $number';
  }

  @override
  String get handoverAuthHourMeter => 'آور میٹر (گھنٹے)';

  @override
  String get handoverAuthSite => 'سائٹ';

  @override
  String get handoverAuthDriverRegister => 'ڈرائیور رجسٹر سے منتخب کریں';

  @override
  String get handoverAuthDriverNotListed => 'رجسٹر میں نہیں';

  @override
  String get handoverAuthSigningStepInfo =>
      'محفوظ کرنے کے بعد دونوں ڈرائیور آن لائن حوالگی کے صفحے پر دستخط کرتے ہیں۔ ہر دستخط پر سرور کا وقت اور ڈیوائس کا مقام لگتا ہے، اور پہلے دستخط کے بعد ریکارڈ مقفل ہو جاتا ہے۔';

  @override
  String get handoverAuthOpenToSign =>
      'حوالگی مسودے کے طور پر محفوظ ہو گئی۔ دونوں دستخط لینے کے لیے اسے ابھی کھولیں۔';

  @override
  String get handoverAuthLegacySignature =>
      'دو فریقی دستخط سے پہلے درج ڈرائیور کا دستخط';

  @override
  String get handoverAuthNotAvailable =>
      'دو فریقی دستخط ابھی سرور پر دستیاب نہیں۔ منتظم سے پوچھیں۔';

  @override
  String get storeHistoryCopyCatalog =>
      'historyTitle=اسٹور کی تاریخ~itemTitle=اسٹاک آئٹم~onHand=موجود~reserved=محفوظ~available=دستیاب~minLevel=کم از کم~criticalLevel=نازک حد~levelsNote=دوبارہ آرڈر کی حدیں ایڈمن ویب پر طے کرتا ہے۔~recent=حالیہ نقل و حرکت~fullHistory=مکمل تاریخ~loadMore=مزید دکھائیں~noMovements=ابھی کوئی نقل و حرکت نہیں~noMovementsBody=اس آئٹم کی وصولی، اجرا، منتقلی اور گنتی پوسٹ ہونے کے بعد یہاں نظر آئیں گی۔~noMatch=ان فلٹرز سے کوئی نقل و حرکت نہیں ملی~noMatchBody=تاریخیں بڑھائیں یا کوئی فلٹر ہٹائیں۔~balanceAfter=بیلنس~by=بذریعہ~ref=حوالہ~unknownUser=درج نہیں~cat_receipt=وصولی~cat_issue=اجرا~cat_returned=واپسی~cat_transfer=منتقلی~cat_adjustment=ایڈجسٹمنٹ~cat_count=گنتی~cat_opening=ابتدائی بیلنس~cat_erpLedger=ERP لیجر~cat_other=دیگر~filter_all=تمام اقسام~dateRange=تاریخیں~anyDate=کوئی بھی تاریخ~allLocations=تمام مقامات~location=مقام~searchItem=آئٹم تلاش کریں~clearFilters=فلٹر صاف کریں~type=قسم~stockIn=آمد~stockOut=اخراج~net=خالص تبدیلی~openingsNote=ابتدائی بیلنس آمد میں شمار نہیں ہوتے۔~byMonth=ماہانہ~summaryFailed=مجموعے لوڈ نہیں ہو سکے۔~summaryCapped=مجموعے کے لیے نقل و حرکت بہت زیادہ ہے۔ تاریخیں محدود کریں۔~receive=اسٹاک وصول کریں~type_receipt=وصولی (نیا اسٹاک)~type_returned=اسٹور میں واپسی~quantity=مقدار~reference=حوالہ (GRN، جاب کارڈ)~reason=نوٹ~post=پوسٹ کریں~cancel=منسوخ~postedTitle=اسٹاک پوسٹ ہو گیا~postedBody=نیا بیلنس~done=ہو گیا~receiveNote=سیدھا اسٹاک لیجر میں پوسٹ ہوتا ہے۔ سرور جانچتا ہے کہ آپ یہ قسم پوسٹ کر سکتے ہیں۔~qtyRequired=مقدار درج کریں~qtyPositive=مقدار صفر سے زیادہ ہونی چاہیے~qtyWhole=پورا عدد استعمال کریں~qtyTooLarge=یہ مقدار بہت زیادہ ہے~refTooLong=حوالہ بہت لمبا ہے~postOffline=کنکشن نہیں۔ کچھ پوسٹ نہیں ہوا؛ آن لائن ہونے پر دوبارہ کوشش کریں۔~postFailed=نقل و حرکت پوسٹ نہیں ہو سکی۔~loadFailed=اسٹاک کی تاریخ لوڈ نہیں ہو سکی۔~openItem=آئٹم کی تفصیل کھولیں';

  @override
  String handoverAuthOnBehalf(String name) {
    return 'میں $name کی جانب سے دستخط کر رہا ہوں';
  }

  @override
  String get handoverAuthOnBehalfRequired =>
      'تصدیق کریں کہ آپ اس شخص کی جانب سے دستخط کر رہے ہیں۔';

  @override
  String get handoverAuthBlocked =>
      'آپ کا اکاؤنٹ اس حوالگی کے دوسرے ڈرائیور سے منسلک ہے، اس لیے آپ اس فریق کے لیے دستخط نہیں کر سکتے۔ یہ دستخط ڈرائیور یا سپروائزر پر چھوڑ دیں۔';

  @override
  String get handoverAuthSignedOnBehalf =>
      'سپروائزر نے ان کی جانب سے دستخط کیے';

  @override
  String get handoverAuthSentBack =>
      'درستی کے لیے واپس بھیجا گیا۔ دستخط ہٹا دیے گئے۔ حوالگی درست کر کے دوبارہ دستخط کریں۔';

  @override
  String get handoverAuthBadSignature =>
      'دستخط پڑھا نہیں جا سکا۔ اسے مٹا کر دوبارہ دستخط کریں۔';

  @override
  String get driverChargeWitnessConfirm =>
      'جس انکار کے آپ گواہ تھے اس کی تصدیق کریں';

  @override
  String get driverChargeWitnessIntro =>
      'آپ کو ڈرائیور کے اس نوٹس پر دستخط سے انکار کا گواہ نامزد کیا گیا ہے۔ صرف وہی تصدیق کریں جو آپ نے خود دیکھا۔';

  @override
  String get driverChargeWitnessPending =>
      'انکار درج ہو گیا۔ نامزد گواہ کی اپنے اکاؤنٹ سے تصدیق کا انتظار ہے۔';

  @override
  String get driverChargeWitnessSaved =>
      'آپ کی گواہی کی تصدیق سرور کے وقت کے ساتھ درج ہو گئی۔';

  @override
  String get handoverAuthReceivingOtherAccount =>
      'آپ نے اس اکاؤنٹ سے حوالے کرنے کا دستخط دیا ہے۔ وصولی کا دستخط کسی دوسرے شخص سے آنا چاہیے: وصول کرنے والے ڈرائیور کا اپنا اکاؤنٹ یا کوئی دوسرا سپروائزر۔';

  @override
  String get handoverAuthSiteRequired =>
      'سائٹ درج کریں۔ فلیٹ رجسٹر میں اس گاڑی کی کوئی سائٹ نہیں۔';

  @override
  String get handoverAuthSiteFromRegister =>
      'اس گاڑی کے لیے فلیٹ رجسٹر سے لیا گیا۔';

  @override
  String get signatureSignAgain =>
      'دستخط بہت چھوٹا ہے اور پڑھا نہیں جا سکتا۔ براہ کرم اپنے پورے دستخط کے ساتھ دوبارہ دستخط کریں۔';

  @override
  String get driverChargeLinkUnverified =>
      'ماخذ سے تعلق ریکارڈ سے تصدیق شدہ نہیں';

  @override
  String get driverChargeAppealClosedDeducted =>
      'کٹوتیاں شروع ہو چکی ہیں، اس لیے اب یہاں اس واجب الادا کے خلاف اپیل نہیں ہو سکتی۔ مینیجر یا فنانس باقی رقم معاف کر سکتے ہیں۔';

  @override
  String get profileSyncQueueTitle => 'سنک قطار';

  @override
  String get syncQueueStatPending => 'زیرِ التوا';

  @override
  String get syncQueueStatAttention => 'توجہ درکار';

  @override
  String get syncQueueStatSent => 'بھیج دیا گیا';

  @override
  String get syncQueueStatSentCaption => 'ابھی اس ڈیوائس پر';

  @override
  String syncQueueLastAttempt(String time) {
    return 'آخری سنک کوشش: $time';
  }

  @override
  String get syncQueueNoAttempt =>
      'اس ڈیوائس پر ابھی تک کوئی سنک کوشش ریکارڈ نہیں ہوئی';

  @override
  String get syncQueueRunning => 'سنک ابھی چل رہا ہے';

  @override
  String get syncQueueSyncNow => 'ابھی سنک کریں';

  @override
  String get syncQueueOfflineReason =>
      'آپ آف لائن ہیں۔ آپ کا کام اس فون پر محفوظ ہے اور آن لائن ہوتے ہی بھیج دیا جائے گا۔';

  @override
  String get syncQueueNothingToSend => 'بھیجنے کے لیے کچھ زیرِ التوا نہیں ہے۔';

  @override
  String get syncQueueRequested =>
      'سنک کی درخواست کر دی گئی۔ اشیاء بھیجے جانے کے ساتھ یہ فہرست اپ ڈیٹ ہوتی رہے گی۔';

  @override
  String get syncQueueRequestFailed =>
      'سنک شروع نہیں ہو سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get syncQueueEmptyTitle => 'سب کچھ سنک ہو چکا ہے';

  @override
  String get syncQueueEmptyMessage =>
      'اس ڈیوائس سے کچھ بھی بھیجے جانے کا منتظر نہیں ہے۔';

  @override
  String get syncQueueLoadFailedTitle => 'سنک قطار پڑھی نہیں جا سکی';

  @override
  String get syncQueueLoadFailedMessage =>
      'آپ کا قطار میں موجود کام ابھی اس فون پر ہے۔ دوبارہ کوشش کریں۔';

  @override
  String get syncQueueSectionItems => 'قطار میں موجود اشیاء';

  @override
  String syncTypeInspection(String asset) {
    return 'معائنہ $asset';
  }

  @override
  String syncQueueItemQueued(String time) {
    return 'قطار میں شامل $time';
  }

  @override
  String syncQueueAttempts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count کوششیں',
      one: '1 کوشش',
      zero: 'ابھی کوشش نہیں ہوئی',
    );
    return '$_temp0';
  }

  @override
  String syncQueueNextAttempt(String time) {
    return 'اگلی کوشش $time';
  }

  @override
  String get syncQueueStateWaiting => 'بھیجے جانے کا منتظر';

  @override
  String get syncQueueStateSending => 'ابھی بھیجا جا رہا ہے';

  @override
  String get syncQueueStateRetrying => 'دوبارہ کوشش کی جائے گی';

  @override
  String get syncQueueStateOnHold => 'روکا گیا';

  @override
  String get syncQueueStateNeedsAttention => 'توجہ درکار';

  @override
  String get syncQueueStateSent => 'بھیج دیا گیا';

  @override
  String get syncQueueRetry => 'دوبارہ کوشش';

  @override
  String get syncQueueRetried => 'دوبارہ قطار میں ڈال دیا گیا۔';

  @override
  String get syncQueueRetryNotNeeded =>
      'یہ چیز اب دوبارہ کوشش کی منتظر نہیں ہے۔';

  @override
  String get syncQueueRetryFailed =>
      'اس چیز کی دوبارہ کوشش نہیں ہو سکی۔ دوبارہ کوشش کریں۔';

  @override
  String get syncQueueErrorFallback => 'یہ چیز بھیجی نہیں جا سکی۔';

  @override
  String get syncTypeTyreChange => 'ٹائر کی تبدیلی';

  @override
  String get syncTypeWorkOrder => 'ورک آرڈر';

  @override
  String get syncTypeRca => 'بنیادی وجہ کا تجزیہ';

  @override
  String get syncTypeReportIssue => 'رپورٹ کردہ مسئلہ';

  @override
  String get syncTypeStockAdjust => 'اسٹاک گنتی';

  @override
  String get syncTypeWorkOrderStatus => 'ورک آرڈر کی حالت';

  @override
  String get syncTypeCorrectiveActionStatus => 'اصلاحی اقدام کی حالت';

  @override
  String get syncTypeChecklistSubmission => 'چیک لسٹ';

  @override
  String get syncTypeChecklistAssignmentStatus => 'چیک لسٹ تفویض';

  @override
  String get syncTypeOdometerLog => 'اوڈومیٹر ریڈنگ';

  @override
  String get syncTypeEngineHoursLog => 'انجن گھنٹوں کی ریڈنگ';

  @override
  String get syncTypeReportAccident => 'حادثے کی رپورٹ';

  @override
  String get syncTypeWashRecord => 'گاڑی کی دھلائی';

  @override
  String get syncTypeWorkshopEvent => 'ورکشاپ سرگرمی';

  @override
  String get syncTypeInventoryCountLine => 'انوینٹری گنتی کی لائن';

  @override
  String get syncTypeUnknown => 'نامعلوم اندراج';

  @override
  String get profileDraftsTitle => 'مسودے';

  @override
  String get profileDraftsEmptyTitle => 'کوئی مسودہ نہیں';

  @override
  String get profileDraftsEmptyMessage =>
      'اس فون پر شروع کی گئی نامکمل چیک لسٹیں اور معائنے یہاں نظر آتے ہیں۔';

  @override
  String get profileDraftsLoadFailedTitle => 'آپ کے مسودے پڑھے نہیں جا سکے';

  @override
  String get profileDraftsLoadFailedMessage =>
      'آپ کے مسودے ابھی اس فون پر ہیں۔ دوبارہ کوشش کریں۔';

  @override
  String get profileDraftKindChecklist => 'چیک لسٹ';

  @override
  String get profileDraftKindInspection => 'معائنہ';

  @override
  String profileDraftEdited(String time) {
    return 'آخری ترمیم $time';
  }

  @override
  String get profileDraftNoAsset => 'ابھی کوئی اثاثہ منتخب نہیں ہوا';

  @override
  String get profileDraftResume => 'دوبارہ شروع کریں';

  @override
  String get profileDraftDiscard => 'ختم کریں';

  @override
  String get profileDraftDiscardTitle => 'کیا یہ مسودہ ختم کرنا ہے؟';

  @override
  String get profileDraftDiscardMessage =>
      'اس مسودے میں درج سب کچھ، بشمول تصاویر اور دستخط، اس فون سے ہٹا دیا جائے گا۔ اسے واپس نہیں کیا جا سکتا۔';

  @override
  String get profileDraftDiscarded => 'مسودہ ختم کر دیا گیا۔';

  @override
  String get profileDraftDiscardFailed =>
      'مسودہ ختم نہیں ہو سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get syncQueueInspectionRetried =>
      'آپ کے معائنے دوبارہ بھیجنے کی کوشش کی گئی۔ نیچے دی گئی حالت تازہ ترین ہے۔';

  @override
  String get accidentTasksTitle => 'میرے حادثے کے کام';

  @override
  String get accidentTasksAssignedToMe => 'مجھے سونپے گئے';

  @override
  String get accidentTasksForMyTeam => 'میری ٹیم کے لیے';

  @override
  String get accidentTasksEmpty =>
      'حادثے کے کیسز میں آپ کے لیے کچھ زیر التوا نہیں۔';

  @override
  String get accidentTasksNotOn =>
      'حادثے کے کاموں کی ٹریکنگ ابھی فعال نہیں ہوئی۔';

  @override
  String get accidentTasksLoading => 'آپ کے کام لوڈ ہو رہے ہیں...';

  @override
  String get accidentTasksOverdue => 'تاخیر شدہ';

  @override
  String get accidentTasksDueSoon => 'جلد واجب';

  @override
  String get accidentTasksOnTime => 'وقت پر';

  @override
  String get accidentTasksNoTarget => 'کوئی ہدف نہیں';

  @override
  String accidentTasksCase(String ref) {
    return 'کیس $ref';
  }

  @override
  String accidentTasksInStep(String days) {
    return 'اس مرحلے میں $days';
  }

  @override
  String accidentTasksDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دن',
      one: '1 دن',
    );
    return '$_temp0';
  }

  @override
  String get accidentTasksToday => 'آج';

  @override
  String accidentTasksDue(String time) {
    return 'واجب $time';
  }

  @override
  String accidentTasksSummary(String open, String overdue) {
    return '$open کھلے، $overdue تاخیر شدہ';
  }

  @override
  String get accidentRegisterMine => 'میرے';

  @override
  String get accidentTasksRoleNames =>
      'admin=ایڈمن~manager=مینیجر~director=ڈائریکٹر~inspector=انسپکٹر~tyre_man=ٹائر ٹیکنیشن~reporter=رپورٹر~driver=ڈرائیور~mechanic=مکینک~electrician=الیکٹریشن~maintenance_supervisor=مینٹیننس سپروائزر~workshop_supervisor=ورکشاپ سپروائزر~tyre_data_collector=ٹائر ڈیٹا کلیکٹر~pmv_manager=پی ایم وی مینیجر~workshop_area_manager=ورکشاپ ایریا مینیجر~workshop_maintenance_area_manager=ورکشاپ مینٹیننس ایریا مینیجر~fleet_supervisor=فلیٹ سپروائزر~fleet_incharge=فلیٹ انچارج~store_keeper=اسٹور کیپر';

  @override
  String get devicesTitle => 'آلات';

  @override
  String get devicesProfileRowValue => 'گیجز، اسکینرز، پرنٹرز';

  @override
  String get devicesIntro =>
      'اس فون پر شامل کیے گئے گیجز، ہینڈ ہیلڈ اسکینرز اور لیبل پرنٹرز۔ یہ فہرست صرف آپ دیکھتے ہیں۔';

  @override
  String get devicesEmptyTitle => 'ابھی کوئی آلہ نہیں';

  @override
  String get devicesEmptyMessage =>
      'ٹریڈ یا پریشر گیج، ہینڈ ہیلڈ اسکینر یا لیبل پرنٹر شامل کریں۔';

  @override
  String get devicesLoadFailed => 'اس فون پر محفوظ آلات پڑھے نہیں جا سکے۔';

  @override
  String get devicesAdd => 'آلہ شامل کریں';

  @override
  String get devicesKindTread => 'ٹریڈ گہرائی گیج';

  @override
  String get devicesKindPressure => 'ٹائر پریشر گیج';

  @override
  String get devicesKindCombined => 'ٹریڈ اور پریشر گیج';

  @override
  String get devicesKindScanner => 'بارکوڈ یا RFID ہینڈ ہیلڈ';

  @override
  String get devicesKindRfid => 'UHF RFID ریڈر';

  @override
  String get devicesKindPrinter => 'لیبل پرنٹر';

  @override
  String get devicesTransportBle => 'بلوٹوتھ';

  @override
  String get devicesTransportHid => 'کی بورڈ موڈ';

  @override
  String get devicesTransportNetwork => 'نیٹ ورک';

  @override
  String get devicesTransportSimulator => 'سمیولیٹر (صرف ٹیسٹنگ کے لیے)';

  @override
  String get devicesBluetoothOff =>
      'بلوٹوتھ بند ہے۔ بلوٹوتھ آلہ شامل یا استعمال کرنے کے لیے اسے آن کریں۔';

  @override
  String get devicesPermissionDenied =>
      'Tyre Pulse کو بلوٹوتھ استعمال کرنے کی اجازت نہیں۔ اجازت دیں، یا فون کی سیٹنگز میں آن کریں۔';

  @override
  String get devicesBluetoothUnsupported =>
      'اس فون میں بلوٹوتھ LE نہیں۔ کی بورڈ موڈ اور نیٹ ورک آلات پھر بھی کام کرتے ہیں۔';

  @override
  String get devicesAllowBluetooth => 'بلوٹوتھ کی اجازت دیں';

  @override
  String get devicesScanning => 'قریبی آلات تلاش کیے جا رہے ہیں…';

  @override
  String get devicesScanNone =>
      'کوئی آلہ نہیں ملا۔ آلہ جگائیں اور فون کے قریب رکھیں۔';

  @override
  String get devicesScanAgain => 'دوبارہ تلاش کریں';

  @override
  String get devicesUnnamed => 'بے نام آلہ';

  @override
  String get devicesChooseKind => 'یہ کون سا آلہ ہے؟';

  @override
  String get devicesChooseConnection => 'یہ کیسے جڑتا ہے؟';

  @override
  String get devicesNameLabel => 'آلے کا نام';

  @override
  String get devicesHostLabel => 'پرنٹر کا IP پتہ';

  @override
  String get devicesPortLabel => 'پورٹ';

  @override
  String get devicesLanguageLabel => 'پرنٹر کی زبان';

  @override
  String get devicesLabelSizeLabel => 'لیبل کا سائز';

  @override
  String get devicesSave => 'آلہ محفوظ کریں';

  @override
  String get devicesFieldRequired => 'یہ خانہ بھریں۔';

  @override
  String get devicesHidHint =>
      'پہلے فون کی بلوٹوتھ سیٹنگز میں آلے کو کی بورڈ کے طور پر جوڑیں، پھر یہاں محفوظ کریں۔';

  @override
  String get devicesTest => 'ٹیسٹ';

  @override
  String get devicesTestRead => 'ایک بار پڑھیں';

  @override
  String get devicesTestPrint => 'ٹیسٹ لیبل پرنٹ کریں';

  @override
  String get devicesTestLabelName => 'Tyre Pulse ٹیسٹ لیبل';

  @override
  String devicesTestReading(String value) {
    return 'پڑھا گیا: $value';
  }

  @override
  String get devicesTestPrinted => 'ٹیسٹ لیبل پرنٹر کو بھیج دیا گیا۔';

  @override
  String get devicesForget => 'ہٹائیں';

  @override
  String devicesForgetConfirm(String name) {
    return '$name ہٹائیں؟ آپ اسے بعد میں دوبارہ شامل کر سکتے ہیں۔';
  }

  @override
  String devicesBattery(int level) {
    return 'بیٹری $level%';
  }

  @override
  String get devicesErrorNotConnected =>
      'آلہ نہیں جڑا۔ دیکھیں کہ یہ آن ہے اور قریب ہے۔';

  @override
  String get devicesErrorTimeout => 'آلے نے وقت پر جواب نہیں دیا۔';

  @override
  String get devicesErrorNoReading =>
      'کوئی ریڈنگ نہیں آئی۔ گیج پر پیمائش لیں اور دوبارہ کوشش کریں۔';

  @override
  String get devicesErrorUnreadable =>
      'آلے نے ایسا ڈیٹا بھیجا جو یہ ایپ نہیں پڑھ سکتی۔ اس کی سیٹنگز کو بنانے والے کی تفصیلات درکار ہیں۔';

  @override
  String get devicesErrorNotConfigured => 'اس آلے کی کنکشن سیٹنگز موجود نہیں۔';

  @override
  String get devicesErrorPrintFailed =>
      'لیبل پرنٹ نہیں ہو سکا۔ دیکھیں کہ پرنٹر میں کاغذ ہے اور یہ آن ہے۔';

  @override
  String get devicesErrorUnsupported => 'یہ آلہ یہ کام نہیں کر سکتا۔';

  @override
  String get devicesErrorVendorSdk =>
      'اس ریڈر کو بنانے والے کا سافٹ ویئر درکار ہے جو ابھی انسٹال نہیں۔ فی الحال اسے کی بورڈ موڈ میں استعمال کریں۔';

  @override
  String get gaugeReadPressure => 'گیج سے پریشر پڑھیں';

  @override
  String get gaugeReadTread => 'گیج سے ٹریڈ پڑھیں';

  @override
  String get gaugeNoGauge =>
      'اس ریڈنگ کے لیے کوئی گیج سیٹ نہیں۔ پروفائل > آلات میں شامل کریں۔';

  @override
  String get gaugePickTitle => 'گیج منتخب کریں';

  @override
  String gaugeReadingFrom(String device) {
    return '$device سے پڑھا جا رہا ہے…';
  }

  @override
  String get gaugeConfirmTitle => 'یہ ریڈنگ استعمال کریں؟';

  @override
  String gaugeConfirmBody(String device, String value, String position) {
    return '$device نے $position پر $value ناپا۔';
  }

  @override
  String gaugeConfirmReplace(String old) {
    return 'یہ پہلے سے درج قدر ($old) کی جگہ لے گا۔';
  }

  @override
  String get gaugeUseReading => 'ریڈنگ استعمال کریں';

  @override
  String get gaugeHidTitle => 'ریڈنگ بھیجیں';

  @override
  String gaugeHidMessage(String device) {
    return '$device پر بھیجنے کا بٹن دبائیں۔ قدر نیچے نظر آئے گی۔';
  }

  @override
  String get gaugeHidField => 'گیج سے آنے والی قدر';

  @override
  String gaugeValuePsi(String value) {
    return '$value psi';
  }

  @override
  String gaugeValueMm(String value) {
    return '$value ملی میٹر';
  }

  @override
  String get hidScannerReady =>
      'ہینڈ ہیلڈ اسکینر تیار ہے: ٹائر یا اثاثہ تلاش کرنے کے لیے ٹریگر دبائیں۔';

  @override
  String get labelPrint => 'لیبل پرنٹ کریں';

  @override
  String get labelChoosePrinter => 'لیبل اس پر پرنٹ کریں';

  @override
  String get labelPrintPdf => 'سسٹم پرنٹر یا PDF';

  @override
  String labelPrinted(String printer) {
    return 'لیبل $printer کو بھیج دیا گیا۔';
  }

  @override
  String get labelUnicodeNote =>
      'اس لیبل پر عربی یا اردو متن صرف سسٹم پرنٹر یا PDF کے ذریعے درست پرنٹ ہوتا ہے۔';

  @override
  String syncQueuePhotoFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تصاویر اپ لوڈ نہیں ہو سکیں',
      one: 'ایک تصویر اپ لوڈ نہیں ہو سکی',
    );
    return '$_temp0';
  }

  @override
  String get syncQueuePhotoRetry => 'تصویر دوبارہ بھیجیں';

  @override
  String get syncQueuePhotoRetried =>
      'اگلی مطابقت پر تصویر دوبارہ بھیجی جائے گی۔';

  @override
  String get syncQueuePhotoRemove => 'اس تصویر کے بغیر بھیجیں';

  @override
  String get syncQueuePhotoRemoveTitle => 'اس تصویر کے بغیر بھیجیں؟';

  @override
  String get syncQueuePhotoRemoveMessage =>
      'یہ تصویر ریکارڈ کا ثبوت ہے۔ اسے ہٹانے پر ریکارڈ اس کے بغیر بھیجا جائے گا اور تصویر قطار سے واپس نہیں آ سکے گی۔ ہو سکے تو ریکارڈ سے دوبارہ تصویر لیں۔';

  @override
  String get syncQueuePhotoRemoveConfirm => 'تصویر ہٹائیں';

  @override
  String get syncQueuePhotoRemoved =>
      'تصویر ہٹا دی گئی۔ ریکارڈ اس کے بغیر بھیجا جائے گا۔';

  @override
  String get syncQueuePhotoActionFailed => 'یہ کام نہیں ہوا۔ دوبارہ کوشش کریں۔';

  @override
  String get fleetListOffRoadFilter => 'سڑک سے باہر';

  @override
  String inspectionPickerCollapsedNote(int assets, int rows) {
    return 'رجسٹر کی $rows قطاروں سے $assets اثاثہ نمبر۔ ایک سے زیادہ ملک میں استعمال ہونے والا نمبر ایک بار دکھایا گیا ہے: درست مشین کے معائنے کے لیے ملک منتخب کریں۔';
  }

  @override
  String get workshopIntakeCopyCatalog =>
      'title=گاڑیوں کی آمد~subtitle=گاڑیاں شامل کریں اور آپ کو بھیجی گئی گاڑیوں کی تصدیق کریں~open=گاڑیوں کی آمد~waitingBanner=%n% گاڑیاں آپ کی تصدیق کی منتظر ہیں~waitingBannerOne=ایک گاڑی آپ کی تصدیق کی منتظر ہے~tabWaiting=میرے منتظر~tabAdd=گاڑی شامل کریں~noAccess=آپ کو ورکشاپ گاڑیاں شامل کرنے یا ان کی تصدیق کی اجازت درکار ہے۔ اپنے ایڈمنسٹریٹر سے کہیں۔~loading=گاڑیاں لوڈ ہو رہی ہیں~loadFailed=گاڑیاں لوڈ نہیں ہو سکیں۔~emptyTitle=آپ کا کوئی انتظار نہیں~emptyMessage=آپ کو بھیجی گئی نئی گاڑیاں یہاں نظر آئیں گی۔ دوبارہ دیکھنے کے لیے نیچے کھینچیں۔~enteredBy=%name% نے درج کی~system=سسٹم~jobCard=جاب کارڈ~ownEntry=یہ آپ نے درج کی ہے۔ کوئی دوسرا سپروائزر تصدیق کرے گا۔~confirm=تصدیق~return=واپس کریں~confirmed=گاڑی کی تصدیق ہو گئی۔~confirmFailed=گاڑی کی تصدیق نہیں ہو سکی۔~notRouted=یہ گاڑی آپ کو نہیں بھیجی گئی۔~alreadyConfirmed=کسی اور نے پہلے ہی اس گاڑی کی تصدیق کر دی ہے۔~refused=آپ اپنی درج کی ہوئی گاڑی کی تصدیق نہیں کر سکتے۔~returnTitle=درج کرنے والے کو واپس کریں~reason=وجہ~reasonHint=کیا درست کرنا ہے؟~reasonShort=کم از کم 5 حروف لکھیں۔~returned=گاڑی واپس کر دی گئی۔~returnFailed=گاڑی واپس نہیں ہو سکی۔~cancel=منسوخ~assetCode=اثاثہ کوڈ~assetRequired=اثاثہ کوڈ درج کریں۔~site=ورکشاپ سائٹ~siteHint=فلیٹ رجسٹر سے۔ صرف تب بدلیں جب گاڑی کسی اور سائٹ پر ہو۔~complaint=شکایت~jobCardNo=جاب کارڈ نمبر (اختیاری)~workType=کام کی قسم~priority=ترجیح~notSet=مقرر نہیں~send=سپروائزر کو بھیجیں~sent=بھیج دیا گیا۔ ڈیوٹی پر موجود سپروائزر کو اطلاع ملے گی۔~updatedRow=اپ ڈیٹ ہو گیا۔~sameRow=کچھ نہیں بدلا۔~listedRow=یہ گاڑی پہلے سے ورکشاپ کی فہرست میں ہے۔~invalidRow=اثاثہ کوڈ چیک کریں۔~releasedRow=یہ گاڑی پہلے ہی ریلیز ہو چکی ہے۔~sendFailed=گاڑی نہیں بھیجی جا سکی۔ سگنل چیک کر کے دوبارہ کوشش کریں۔~pickCountry=پہلے ایک ملک منتخب کریں۔ گاڑیاں ہر ملک کے لیے الگ درج ہوتی ہیں۔~wt_Repair=مرمت~wt_Emergency=خرابی~wt_Preventive Maintenance=حفاظتی دیکھ بھال~wt_Service=سروس~wt_Tyre Change=ٹائر کی تبدیلی~wt_Inspection=معائنہ~wt_Other=دیگر~pr_Low=کم~pr_Medium=درمیانی~pr_High=زیادہ~pr_Critical=انتہائی~src_sheet=مشترکہ شیٹ~src_phone=فون~src_manual=دستی اندراج~src_erp=ERP جاب کارڈ~src_excel_upload=روزانہ Excel~plate=پلیٹ~vehicleType=قسم~make=میک~plateMissing=فلیٹ رجسٹر میں پلیٹ درج نہیں~typeMissing=فلیٹ رجسٹر میں قسم درج نہیں~notInRegister=فلیٹ رجسٹر میں نہیں~lookupFailed=گاڑی تلاش نہیں ہو سکی۔ نیٹ ورک چیک کریں۔~lookingUp=گاڑی تلاش ہو رہی ہے...~siteChanged=رجسٹر سائٹ %site% سے بدلا گیا~openItem=کھلے آئٹم سے بھریں~noItem=کوئی نہیں، خود لکھیں~noOpenItems=کوئی کھلی مرمت کی درخواست، خرابی یا ورک آرڈر نہیں۔ شکایت لکھیں۔~from_repair_request=مرمت کی درخواست %ref%~from_corrective_action=خرابی: %ref%~from_work_order=ورک آرڈر %ref%';

  @override
  String get washStepVehicle => 'گاڑی';

  @override
  String get washStepType => 'دھلائی کی قسم';

  @override
  String get washStepPhotos => 'تصاویر';

  @override
  String get washStepReview => 'جائزہ لیں اور محفوظ کریں';

  @override
  String get washStepOptional => 'اختیاری';

  @override
  String washStepProgress(int done, int total) {
    return '$total میں سے $done مراحل مکمل';
  }

  @override
  String washLoggedBy(String name, String time) {
    return 'درج کنندہ $name · آج $time';
  }

  @override
  String get washLoggedByNote =>
      'یہ آپ کے سائن اِن سے خود بخود درج ہوتا ہے اور تبدیل نہیں ہو سکتا۔';

  @override
  String get washLoggedBySelf => 'آپ';

  @override
  String get washMissingVehicle => 'گاڑی منتخب کریں';

  @override
  String get washMissingType => 'دھلائی کی قسم منتخب کریں';

  @override
  String get washMissingEvidence => 'کیمیکل کی تفصیلات مکمل کریں';

  @override
  String washLastWash(String date) {
    return 'آخری دھلائی $date';
  }

  @override
  String washDaysSince(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دن پہلے',
      one: '1 دن پہلے',
      zero: 'آج دھلی',
    );
    return '$_temp0';
  }

  @override
  String get washNoHistoryForAsset => 'ابھی تک کوئی دھلائی درج نہیں';

  @override
  String get washDueBadge => 'دھلائی کا وقت ہو گیا';

  @override
  String washOverdueBadge(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days دن تاخیر',
      one: '1 دن تاخیر',
    );
    return '$_temp0';
  }

  @override
  String get washUpToDateBadge => 'بروقت';

  @override
  String get washHistoryChecking => 'دھلائی کی تاریخ دیکھی جا رہی ہے...';

  @override
  String get washHistoryUnavailable => 'دھلائی کی تاریخ نہیں دیکھی جا سکی';

  @override
  String get washTypeExteriorDesc => 'باڈی کی دھلائی';

  @override
  String get washTypeInteriorDesc => 'کیبن کی صفائی';

  @override
  String get washTypeFullDesc => 'اندر اور باہر';

  @override
  String get washTypeEngineBayDesc => 'انجن کے خانے سے چکنائی صاف';

  @override
  String get washTypeUndercarriageDesc => 'چیسس اور پہیے';

  @override
  String get washTypeSteamDesc => 'بھاپ سے صفائی';

  @override
  String get washTypeWaterlessDesc => 'پانی کے بغیر اسپرے اور صفائی';

  @override
  String washProductsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count پروڈکٹس',
      one: '1 پروڈکٹ',
      zero: 'کوئی پروڈکٹ نہیں',
    );
    return '$_temp0';
  }

  @override
  String get washPhotosBefore => 'دھلائی سے پہلے';

  @override
  String get washPhotosAfter => 'دھلائی کے بعد';

  @override
  String washPhotosCount(int count, int max) {
    return '$max میں سے $count تصاویر';
  }

  @override
  String get washPhotosOptional =>
      'اختیاری۔ پہلے اور بعد کی تصاویر دھلائی کا ثبوت ہیں۔';

  @override
  String get washReviewTitle => 'محفوظ کرنے سے پہلے دیکھ لیں';

  @override
  String get washSavedTitle => 'دھلائی محفوظ ہو گئی';

  @override
  String get washSavedOfflineMessage =>
      'آپ آف لائن ہیں۔ دھلائی اس فون پر محفوظ ہے اور سگنل آنے پر خود بخود اپ لوڈ ہو جائے گی۔';

  @override
  String get washSavedOnlineMessage =>
      'اس فون پر محفوظ ہے اور اب اپ لوڈ ہو رہی ہے۔ اگر نظر نہ آئے تو سنک دیکھیں۔';

  @override
  String get washLogAnother => 'ایک اور دھلائی درج کریں';

  @override
  String get washHistoryTitle => 'دھلائی کی تاریخ';

  @override
  String get washStatLastSevenDays => 'پچھلے 7 دن';

  @override
  String get washStatThisMonth => 'اس مہینے';

  @override
  String get washStatTopAsset => 'اس مہینے سب سے زیادہ دھلی';

  @override
  String get washStatNone => 'ابھی کوئی نہیں';

  @override
  String washCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دھلائیاں',
      one: '1 دھلائی',
      zero: 'کوئی دھلائی نہیں',
    );
    return '$_temp0';
  }

  @override
  String get washFilterAllDates => 'تمام تاریخیں';

  @override
  String get washFilterSevenDays => '7 دن';

  @override
  String get washFilterThirtyDays => '30 دن';

  @override
  String get washFilterPickDates => 'تاریخیں منتخب کریں';

  @override
  String get washFilterAllTypes => 'تمام اقسام';

  @override
  String get washFilterClear => 'فلٹر صاف کریں';

  @override
  String get washHistoryNoMatch => 'ان فلٹرز سے کوئی دھلائی نہیں ملی';

  @override
  String washPhotoCountShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تصاویر',
      one: '1 تصویر',
    );
    return '$_temp0';
  }

  @override
  String get washChangeVehicle => 'گاڑی تبدیل کریں';

  @override
  String get washTypeHint =>
      'دھلائی ہمیشہ پوری گاڑی کی ہوتی ہے۔ اگر کیبن اندر سے بھی صاف کیا گیا ہو تو مکمل چنیں۔';

  @override
  String get washTypeExteriorHint => 'پوری گاڑی کا بیرونی حصہ';

  @override
  String get washTypeFullHint => 'پوری گاڑی کا بیرونی حصہ اور اندر سے کیبن';

  @override
  String get washCostLabel => 'لاگت';

  @override
  String get washCostNoCharge => 'کوئی خرچ نہیں · اندرونِ ادارہ دھلائی';

  @override
  String washRecordedAsType(String type) {
    return 'بطور $type درج ہوگا';
  }

  @override
  String get washMissingPhotos => 'پہلے اور بعد کی تصاویر لیں';

  @override
  String get washPhotosRequired =>
      'کم از کم ایک تصویر دھلائی سے پہلے اور ایک بعد میں، ابھی کیمرے سے لیں۔ ہر تصویر پر اس کا وقت اور مقام درج ہوتا ہے۔';

  @override
  String washPhotoStamp(String time, String place) {
    return '$time · $place';
  }

  @override
  String get washGpsNone => 'GPS نہیں';

  @override
  String get washReadOnlyNote =>
      'یہ ریکارڈ فون پر تبدیل نہیں ہو سکتا۔ درستگی ویب پر منتظم کرتا ہے، اور ہر تبدیلی آڈٹ ہسٹری میں محفوظ رہتی ہے۔';

  @override
  String get washRecordIdLabel => 'ریکارڈ آئی ڈی';

  @override
  String get washCapturedOnDevice => 'ڈیوائس پر محفوظ ہونے کا وقت';

  @override
  String get washSiteFromVehicle =>
      'گاڑی کے ریکارڈ سے لیا گیا ہے۔ یہاں تبدیل نہیں ہو سکتا۔';

  @override
  String get washAuditTitle => 'آڈٹ ریکارڈ';

  @override
  String washNextDue(String date) {
    return 'اگلی دھلائی کی تاریخ $date';
  }

  @override
  String get washVerificationLabel => 'سپروائزر کی تصدیق';

  @override
  String get washVerificationPending => 'سپروائزر کی تصدیق کا انتظار';

  @override
  String washVerificationVerified(String name, String time) {
    return '$name نے $time کو تصدیق کی';
  }

  @override
  String get washVerificationNotRequired =>
      'تصدیق کی ضرورت نہیں: سپروائزر نے درج کیا';

  @override
  String get washVerificationUnknown => 'سرور پر ابھی فعال نہیں';

  @override
  String get washVerifyAction => 'اس دھلائی کی تصدیق کریں';

  @override
  String get washVerifyNoteHint => 'نوٹ (اختیاری)';

  @override
  String get washVerifyDone => 'دھلائی کی تصدیق ہو گئی';

  @override
  String get washVerifyFailed =>
      'اس دھلائی کی تصدیق نہیں ہو سکی۔ دوبارہ کوشش کریں۔';

  @override
  String get washVerifyOwnEntry =>
      'یہ دھلائی آپ نے درج کی ہے، اس لیے کوئی اور سپروائزر اس کی تصدیق کرے گا۔';

  @override
  String get washPendingBadge => 'تصدیق باقی';

  @override
  String get syncSheetAllSynced => 'سب کچھ ہم آہنگ ہو گیا';

  @override
  String syncSheetLastAttempt(String ago) {
    return 'آخری کوشش $ago';
  }

  @override
  String get syncSheetNoAttempt => 'ابھی تک ہم آہنگی کی کوئی کوشش نہیں';

  @override
  String syncSheetWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منتظر',
      one: '1 منتظر',
    );
    return '$_temp0';
  }

  @override
  String syncSheetNeedsAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count توجہ طلب',
      one: '1 توجہ طلب',
    );
    return '$_temp0';
  }

  @override
  String sheetSeeAll(int count) {
    return 'سب دیکھیں ($count)';
  }

  @override
  String get timeAgoJustNow => 'ابھی';

  @override
  String timeAgoMinutes(int count) {
    return '$count منٹ پہلے';
  }

  @override
  String timeAgoHours(int count) {
    return '$count گھنٹے پہلے';
  }

  @override
  String timeAgoDays(int count) {
    return '$count دن پہلے';
  }

  @override
  String get tyreEditorEyebrow => 'ٹائر کی جگہ';

  @override
  String tyrePosNameWithRole(String side, String axle, String role) {
    return '$side، $axle، $role';
  }

  @override
  String tyrePosNameNoRole(String side, String axle) {
    return '$side، $axle';
  }

  @override
  String get tyrePosSideLeft => 'بائیں';

  @override
  String get tyrePosSideRight => 'دائیں';

  @override
  String tyrePosAxleFront(String number) {
    return 'اگلا ایکسل $number';
  }

  @override
  String tyrePosAxleRearNumbered(String number) {
    return 'پچھلا ایکسل $number';
  }

  @override
  String get tyrePosAxleRear => 'پچھلا ایکسل';

  @override
  String get tyrePosAxleCentre => 'درمیانی ایکسل';

  @override
  String get tyrePosAxleRearCentre => 'پچھلا درمیانی ایکسل';

  @override
  String get tyrePosAxleRearmost => 'سب سے پچھلا ایکسل';

  @override
  String get tyrePosRoleInner => 'اندرونی';

  @override
  String get tyrePosRoleOuter => 'بیرونی';

  @override
  String get tyreEditorSectionMeasurements => 'پیمائشیں';

  @override
  String get tyreEditorSectionTyre => 'ٹائر';

  @override
  String get tyreEditorFittedTitle => 'لگا ہوا ٹائر';

  @override
  String tyreEditorFittedOn(String date) {
    return '$date کو لگایا گیا';
  }

  @override
  String tyreEditorKmAtFitment(String km) {
    return 'لگاتے وقت $km کلومیٹر';
  }

  @override
  String tyreEditorKmRun(String km) {
    return 'لگانے کے بعد $km کلومیٹر چلا';
  }

  @override
  String get tyreEditorFittedSerialMissing => 'سیریل نمبر درج نہیں';

  @override
  String get tyreEditorFittedNotLoaded => 'لگا ہوا ٹائر لوڈ نہیں ہوا';

  @override
  String get tyreEditorFittedNotLoadedHint =>
      'ٹائر رجسٹر نہیں پڑھا جا سکا۔ آپ پھر بھی یہ پہیہ درج کر سکتے ہیں۔';

  @override
  String get tyreEditorFittedNone => 'اس جگہ کے لیے کوئی ٹائر ریکارڈ میں نہیں';

  @override
  String tyreEditorSerialDiffers(String serial) {
    return 'ریکارڈ والے ٹائر سے مختلف ($serial)';
  }

  @override
  String get tyreEditorUnitPsi => 'psi';

  @override
  String get tyreEditorUnitMm => 'ملی میٹر';

  @override
  String get tyreEditorNumberInvalid => 'ایک عدد درج کریں۔';

  @override
  String get tyreEditorPressureRange => '0 سے 200 psi تک دباؤ درج کریں۔';

  @override
  String get tyreEditorTreadRange =>
      '0 سے 30 ملی میٹر تک ٹریڈ کی گہرائی درج کریں۔';

  @override
  String get tyreEditorPressureUnusual =>
      'ٹائر کے لیے غیر معمولی دباؤ۔ ریڈنگ چیک کریں۔';

  @override
  String get tyreEditorTreadUnusual =>
      'ٹریڈ کی غیر معمولی گہرائی۔ ریڈنگ چیک کریں۔';

  @override
  String tyreEditorPreviousReading(String date, String values) {
    return 'آخری معائنہ $date: $values';
  }

  @override
  String tyreEditorPreviousReadingUndated(String values) {
    return 'آخری معائنہ: $values';
  }

  @override
  String get tyreEditorConditionSelected => 'منتخب';

  @override
  String get tyreEditorPositionMap => 'گاڑی پر جگہ';

  @override
  String get introTagline => 'فلیٹ ٹائر آپریشنز';

  @override
  String get introSkip => 'چھوڑیں';

  @override
  String get introSkipSemantics => 'تعارف چھوڑیں';

  @override
  String get profileReplayIntro => 'تعارف دوبارہ دیکھیں';

  @override
  String get accidentIssueAssetMissing =>
      'بیڑے کا اثاثہ منتخب کریں یا اثاثہ نمبر درج کریں۔';

  @override
  String get accidentIssueSiteRequired => 'حادثے کی جگہ درکار ہے۔';

  @override
  String get accidentIssueEventTypeRequired => 'واقعے کی قسم منتخب کریں۔';

  @override
  String get accidentIssueNarrativeRequired => 'بیان کریں کہ کیا ہوا۔';

  @override
  String get accidentIssueFutureIncident =>
      'حادثے کی تاریخ اور وقت مستقبل میں نہیں ہو سکتے۔';

  @override
  String get accidentIssueDriverNameRequired => 'ڈرائیور کا نام درکار ہے۔';

  @override
  String get accidentIssueSafetyQuestions =>
      'افراد اور حفاظت کے تمام سوالات کے جواب دیں۔';

  @override
  String get accidentIssuePassengerCount => 'مسافروں کی تعداد درج کریں۔';

  @override
  String get accidentIssueInjuryDetails =>
      'زخمیوں کی تعداد اور تفصیل درج کریں۔';

  @override
  String get accidentIssueEmergencyDetails => 'ہنگامی امداد کی تفصیل درج کریں۔';

  @override
  String get accidentIssueThirdPartyNajmQuestions =>
      'فریقِ ثالث اور نجم کے سوالات کے جواب دیں۔';

  @override
  String get accidentIssueThirdPartyDetails =>
      'فریقِ ثالث، رابطہ، اور گاڑی یا نمبر پلیٹ درج کریں۔';

  @override
  String get accidentIssueThirdPartyInvoice =>
      'فریقِ ثالث کا انوائس نمبر درج کریں۔';

  @override
  String get accidentIssueNajmReference => 'نجم کا حوالہ نمبر درج کریں۔';

  @override
  String accidentIssuePhotosMissing(int count) {
    return '$count لازمی تصاویر ابھی باقی ہیں۔';
  }

  @override
  String get tyreActionRotateNeedsIdentityMessage =>
      'روٹیشن کے لیے ٹائر سیریل یا اثاثہ نمبر درکار ہے۔';

  @override
  String get workOrderStatusClosed => 'بند';

  @override
  String get workOrderStatusCancelled => 'منسوخ';

  @override
  String get workOrderStatusOnHold => 'روکا ہوا';

  @override
  String get workOrderStatusWaitingParts => 'پرزوں کا انتظار';

  @override
  String get handoverFullCopyCatalog =>
      'typeTitle=ہینڈ اوور کی قسم کیا ہے؟~type_shift_change=شفٹ کی تبدیلی~type_reassignment=ڈرائیور سے ڈرائیور~type_to_workshop=ورکشاپ کو~type_from_workshop=ورکشاپ سے~type_site_transfer=سائٹ کی منتقلی~type_yard_in=یارڈ میں داخلہ~type_yard_out=یارڈ سے روانگی~type_checkout=چیک آؤٹ~type_checkin=چیک ان~hint_shift_change=دن اور رات کے ڈرائیور ایک ہی گاڑی بدلتے ہیں~hint_reassignment=گاڑی نئے ڈرائیور کو جاتی ہے~hint_to_workshop=ڈرائیور گاڑی ورکشاپ میں چھوڑتا ہے~hint_from_workshop=ورکشاپ مرمت کے بعد گاڑی واپس کرتی ہے~hint_site_transfer=گاڑی دوسری سائٹ پر جاتی ہے~hint_yard_in=گاڑی یارڈ میں کھڑی کی جاتی ہے~hint_yard_out=گاڑی یارڈ سے نکلتی ہے~shift=شفٹ~shift_day=دن~shift_night=رات~needShift=دن یا رات کی شفٹ منتخب کریں۔~toSite=سائٹ کی طرف~toSiteHint=وہ سائٹ جہاں گاڑی جا رہی ہے~needToSite=وہ سائٹ منتخب کریں جہاں گاڑی جا رہی ہے۔~people=ڈرائیور~giverLabel=حوالے کرنے والا~receiverLabel=وصول کرنے والا~step_vehicle=گاڑی~step_previous=پچھلی شفٹ~step_meters=میٹر~step_checklist=گاڑی کے گرد معائنہ~step_equipment=سامان~step_documents=دستاویزات~step_damage=نقصان~step_outcome=نتیجہ~step_signatures=دستخط~step_review=جائزہ~stepOf=مرحلہ %i% از %n%~prevTitle=پچھلے ڈرائیور نے کیا چھوڑا~prevLoading=آخری ہینڈ اوور چیک ہو رہا ہے...~prevNone=اس گاڑی کا کوئی پچھلا ہینڈ اوور نہیں ہے۔~prevUnavailable=آخری ہینڈ اوور ابھی اس سرور پر نہیں دکھایا جا سکتا۔ آپ جاری رکھ سکتے ہیں۔~prevOffline=آپ آف لائن ہیں، اس لیے آخری ہینڈ اوور چیک نہیں ہو سکتا۔ آپ جاری رکھ سکتے ہیں۔~prevFailed=آخری ہینڈ اوور لوڈ نہیں ہو سکا۔ آپ جاری رکھ سکتے ہیں۔~prevRetry=دوبارہ کوشش کریں~prevNeedVehicle=پہلے گاڑی منتخب کریں۔~prevBy=%name% نے حوالے کی~prevAt=بتاریخ %date%~prevUnfit=پچھلے ڈرائیور نے اس گاڑی کو چلانے کے قابل نہیں بتایا۔~prevDefects=بتائی گئی خرابیاں~prevDamage=ریکارڈ پر نقصان~prevDamageCount=%n% نقصان کے نشان~prevReadings=آخری ریڈنگ~prevNoIssues=کوئی خرابی یا نقصان نہیں بتایا گیا۔~prevNotes=نوٹس~prevReviewed=میں نے یہ مسائل دیکھ لیے~needReviewed=تصدیق کریں کہ آپ نے پچھلے ڈرائیور کی بتائی باتیں دیکھ لیں۔~adblue=ایڈ بلیو (%)~invalidAdblue=ایڈ بلیو 0 سے 100 تک کا نمبر ہونا چاہیے۔~meterLower=آخری ریڈنگ (%v%) سے کم نہیں ہو سکتی۔~lastReading=آخری ریڈنگ: %v%~checkIntro=ہر آئٹم پر نشان لگائیں۔ خرابی کے لیے تصویر اور نوٹ ضروری ہے۔~checklistFor=چیک لسٹ برائے: %c%~class_general=ٹرک~class_mixer=مکسر~class_pump=کنکریٹ پمپ~check_ok=ٹھیک~check_defect=خرابی~check_na=لاگو نہیں~checkProgress=%n% میں سے %d% چیک ہو گئے~needAllChecks=گاڑی کے گرد معائنے کے ہر آئٹم پر نشان لگائیں۔~defectNeedsPhoto=ہر خرابی کی تصویر شامل کریں۔~defectNeedsNote=ہر خرابی کی وضاحت کریں۔~defectNote=کیا خرابی ہے؟~defectPhoto=تصویر شامل کریں~defectPhotoAdded=تصویر شامل ہو گئی~defectPhotoRetake=تصویر دوبارہ لیں~ci_tyres_wheel_nuts=ٹائر اور پہیوں کے نٹ~ci_lights_indicators=لائٹس اور اشارے~ci_mirrors=شیشے (آئینے)~ci_glass_wipers=شیشہ اور وائپر~ci_brakes_air=بریک اور ہوا کا رساؤ~ci_fluids_leaks=سیال کی سطح اور رساؤ~ci_horn=ہارن~ci_seat_belt=سیٹ بیلٹ~ci_exhaust_smoke=ایگزاسٹ کا دھواں~ci_body_load=باڈی اور لوڈ~ci_drum=ڈرم~ci_chute_pins=شوٹ اور پن~ci_travel_latch=ڈرم ٹریول لیچ~ci_water_tank_pump=پانی کی ٹینکی اور پمپ~ci_hydraulics_pto=ہائیڈرولکس اور پی ٹی او~ci_boom=بوم~ci_outriggers=آؤٹ رِگرز~ci_hoses_clamps=ہوز اور کلیمپ~ci_remote=ریموٹ کنٹرول~equipIntro=چیک کریں کہ گاڑی میں کیا موجود ہے۔~eq_fire_extinguisher=آگ بجھانے کا آلہ~eq_first_aid_kit=ابتدائی طبی امداد کا ڈبہ~eq_warning_triangle=انتباہی تکون~eq_jack=جیک~eq_spare_tyre=اضافی ٹائر~eq_wheel_spanner=پہیے کا رنچ~eq_keys=چابیاں~eq_fuel_card=فیول کارڈ~eq_radio_tablet=ریڈیو یا ٹیبلٹ~present=موجود~missing=غائب~count=تعداد~expiry=میعاد ختم ہونے کی تاریخ~pickDate=تاریخ منتخب کریں~expired=میعاد ختم~docIntro=گاڑی میں کون سی دستاویزات ہیں؟~doc_registration=رجسٹریشن (استمارہ)~doc_insurance=انشورنس~doc_operating_card=آپریٹنگ کارڈ~doc_driver_card=ڈرائیور کارڈ~carried=گاڑی میں~notCarried=گاڑی میں نہیں~damageIntro=جو نقصان نظر آئے اسے درج کریں۔ بتائیں کہ کیا وہ پہلے سے ریکارڈ پر تھا۔~carriedOver=پہلے سے ریکارڈ پر~newDamage=نیا~markCarried=اس ہینڈ اوور سے پہلے ریکارڈ پر تھا~fitTitle=کیا گاڑی چلانے کے قابل ہے؟~fit=چلانے کے قابل~unfit=چلانے کے قابل نہیں~needFit=چلانے کے قابل یا ناقابل منتخب کریں۔~unfitWarn=سپروائزرز کو اطلاع دی جائے گی کہ یہ گاڑی چلانے کے قابل نہیں۔~sigIntro=جمع کرانے کے بعد حوالے کرنے والا اور وصول کرنے والا محفوظ ہینڈ اوور پر دستخط کرتے ہیں۔ دستخط کے لیے کنکشن ضروری ہے۔~sigGiver=حوالے کرنے والا پہلے دستخط کرے~sigReceiver=وصول کرنے والا بعد میں دستخط کرے~sigWitness=اگر کوئی ڈرائیور موجود نہ ہو تو سپروائزر محفوظ ہینڈ اوور پر بطور گواہ اس کی جگہ دستخط کرتا ہے۔~reviewDefects=خرابیاں~reviewEquipmentMissing=غائب سامان~reviewDocsMissing=دستاویزات جو گاڑی میں نہیں~reviewFit=چلانے کے قابل~reviewReviewed=پچھلے مسائل دیکھ لیے گئے~yes=ہاں~no=نہیں~none=کوئی نہیں~recvTitle=آپ کا فیصلہ~recvIntro=گاڑی چیک کریں، پھر ہینڈ اوور قبول یا مسترد کریں۔~accept=قبول کریں~acceptNotes=نوٹس کے ساتھ قبول کریں~refuse=مسترد کریں~recvNote=آپ کے نوٹس~recvReason=آپ کیوں مسترد کر رہے ہیں؟~needReason=مسترد کرنے کی وجہ بتائیں۔~needNote=اپنے نوٹس شامل کریں۔~recvReviewed=میں نے پچھلے ڈرائیور کی بتائی باتیں دیکھ لیں~recvSend=فیصلہ بھیجیں~recvDone=آپ کا فیصلہ محفوظ ہو گیا۔~recvFailed=آپ کا فیصلہ محفوظ نہیں ہو سکا۔ دوبارہ کوشش کریں۔~recvUnavailable=ہینڈ اوور قبول کرنا ابھی اس سرور پر دستیاب نہیں۔~recvOffline=آپ آف لائن ہیں۔ فیصلہ بھیجنے کے لیے کنکشن جوڑیں۔~recvForbidden=صرف وصول کرنے والا ڈرائیور، اس کی طرف سے دستخط کرنے والا اکاؤنٹ یا سپروائزر فیصلہ کر سکتا ہے۔~recvAlready=اس ہینڈ اوور کا فیصلہ پہلے ہو چکا ہے۔~decisionLabel=وصول کنندہ~decision_pending=وصول کنندہ کا انتظار~decision_accepted=قبول~decision_accepted_with_notes=نوٹس کے ساتھ قبول~decision_refused=مسترد~receiverNoteLabel=وصول کنندہ کا نوٹ~photosWaiting=%n% تصاویر اپ لوڈ کے انتظار میں~photosWaitingOne=1 تصویر اپ لوڈ کے انتظار میں~recordsWaiting=%n% ہینڈ اوور بھیجنے کے انتظار میں~recordsWaitingOne=1 ہینڈ اوور بھیجنے کے انتظار میں~savedPhotosLater=ہینڈ اوور محفوظ ہو گیا۔ کنکشن ملنے پر %n% تصاویر اپ لوڈ ہوں گی۔~detailChecklist=گاڑی کے گرد معائنہ~detailEquipment=سامان~detailDocuments=دستاویزات~notChecked=چیک نہیں ہوا~offlineBanner=آپ آف لائن ہیں۔ ہینڈ اوور اس فون پر محفوظ ہے اور کنکشن واپس آنے پر بھیجا جائے گا۔~odometerJump=اوڈومیٹر آخری ریڈنگ سے %v% کلومیٹر زیادہ ہے۔ آگے بڑھنے سے پہلے چیک کریں۔~unfitNeedsNote=نوٹس میں بتائیں کہ گاڑی چلانے کے قابل کیوں نہیں۔~equipUnanswered=سامان کے ہر آئٹم کو موجود یا غائب نشان زد کریں۔~keysCount=درج کریں کہ کتنی چابیاں حوالے کی گئیں۔~docsUnanswered=ہر دستاویز کو گاڑی میں یا نہیں نشان زد کریں۔~toSiteSame=جس سائٹ پر گاڑی جا رہی ہے وہ موجودہ سائٹ سے مختلف ہونی چاہیے۔~photosRefused=%a%: سرور نے %n% تصاویر قبول نہیں کیں۔ یہ اسی فون پر محفوظ ہیں۔ سپروائزر سے اس حوالگی کی جانچ کرنے کو کہیں۔~photosRefusedOne=%a%: سرور نے 1 تصویر قبول نہیں کی۔ یہ اسی فون پر محفوظ ہے۔ سپروائزر سے اس حوالگی کی جانچ کرنے کو کہیں۔~recvNotSignedYet=حوالے کرنے والے ڈرائیور نے ابھی دستخط نہیں کیے۔ ان کے دستخط کے بعد آپ فیصلہ کر سکتے ہیں۔~savedNotOpened=ہینڈ اوور محفوظ ہو گیا۔ یہ چند لمحوں میں آپ کے ہینڈ اوورز میں نظر آئے گا۔ دونوں دستخط لینے کے لیے اسے وہاں کھولیں۔~meterBelowRegister=فلیٹ رجسٹر کی ریڈنگ (%v%) سے کم نہیں ہو سکتی۔~savedTitle=ہینڈ اوور محفوظ ہو گیا';

  @override
  String get stockBrandCopyCatalog =>
      'brandLabel=برانڈ~brandHint=شیلف پر موجود برانڈ تلاش کریں یا لکھیں~brandNew=نیا برانڈ~brandsFailed=معلوم برانڈ لوڈ نہیں ہو سکے۔ آپ پھر بھی ایک لکھ سکتے ہیں۔~brandNotSet=کوئی برانڈ نہیں~brandChange=برانڈ تبدیل کریں~brandDialogTitle=شیلف پر برانڈ~brandNote=مختلف برانڈ گنتی کے ساتھ منظوری کے لیے بھیجا جاتا ہے۔ منظوری تک کچھ نہیں بدلتا۔~brandSent=برانڈ کی تبدیلی منظوری کے لیے بھیج دی گئی۔~brandKeptWithCount=برانڈ گنتی کے ساتھ جائزہ لینے والے کے لیے محفوظ ہے۔~brandNotSent=برانڈ کی تبدیلی نہیں بھیجی جا سکی۔ آن لائن ہونے پر آئٹم کارڈ پر سیٹ کریں۔~brandReason=اسٹاک گنتی کے دوران شیلف پر دیکھا گیا برانڈ۔~genuineUnknown=نامعلوم~notSure=یقین نہیں~useBrand=یہ برانڈ استعمال کریں';

  @override
  String get storeBrandAddNew => 'نیا برانڈ شامل کریں';

  @override
  String get storeBrandAddTitle => 'نیا برانڈ شامل کریں';

  @override
  String get storeBrandAddHint => 'برانڈ کا نام جیسا پرزے پر لکھا ہے';

  @override
  String get storeBrandAddTooShort => 'کم از کم 2 حروف لکھیں۔';

  @override
  String get storeBrandAddTooLong => '60 حروف یا اس سے کم رکھیں۔';

  @override
  String storeBrandAddDuplicate(String name) {
    return '$name پہلے سے فہرست میں ہے۔ اسی کو منتخب کریں۔';
  }

  @override
  String get storeBrandAddConfirm => 'برانڈ شامل کریں';

  @override
  String get piItemDetails => 'آئٹم کی تفصیلات';

  @override
  String get piItemDetailsHint =>
      'برانڈ، حالت، زیادہ سے زیادہ 3 تصاویر اور جائزہ لینے والے کے لیے نوٹس۔';

  @override
  String get piBrandLabel => 'برانڈ';

  @override
  String get piBrandHint => 'پرزے پر موجود برانڈ تلاش کریں یا لکھیں';

  @override
  String get piBrandNew => 'نیا برانڈ';

  @override
  String get piBrandsFailed =>
      'معلوم برانڈ لوڈ نہیں ہو سکے۔ آپ پھر بھی ایک لکھ سکتے ہیں۔';

  @override
  String get piQtyTypeHint => 'مقدار لکھیں یا - اور + استعمال کریں';

  @override
  String workshopStatusDaysDown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دن بند',
      one: '1 دن بند',
    );
    return '$_temp0';
  }

  @override
  String pmDaysOverdue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دن تاخیر',
      one: '1 دن تاخیر',
    );
    return '$_temp0';
  }

  @override
  String pmDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دن باقی',
      one: '1 دن باقی',
    );
    return '$_temp0';
  }

  @override
  String handoverSavedPhotosLater(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'ہینڈ اوور محفوظ ہو گیا۔ کنکشن ملنے پر $count تصاویر اپ لوڈ ہوں گی۔',
      one: 'ہینڈ اوور محفوظ ہو گیا۔ کنکشن ملنے پر 1 تصویر اپ لوڈ ہو گی۔',
    );
    return '$_temp0';
  }

  @override
  String get numberPadDone => 'ہو گیا';

  @override
  String get numberPadKeyboard => 'کی بورڈ';

  @override
  String get numberPadOpen => 'نمبر پیڈ';

  @override
  String get numberPadDecimalPoint => 'اعشاریہ نقطہ';

  @override
  String get numberPadBackspace => 'آخری ہندسہ مٹائیں';

  @override
  String get numberPadClearHint => 'سب صاف کریں';

  @override
  String get numberPadEmptyValue => 'کچھ درج نہیں کیا گیا';

  @override
  String get numberPadUnitHours => 'گھنٹے';

  @override
  String get numberPadHyphen => 'ہائفن';

  @override
  String get numberPadMinus => 'منفی کا نشان';
}
