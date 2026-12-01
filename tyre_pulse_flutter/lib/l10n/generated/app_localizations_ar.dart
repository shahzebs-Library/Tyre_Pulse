// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'Tyre Pulse';

  @override
  String get actionBack => 'رجوع';

  @override
  String get actionRetry => 'أعد المحاولة';

  @override
  String get actionClose => 'إغلاق';

  @override
  String get inspectionTyreEditorSave => 'حفظ';

  @override
  String get actionCancel => 'إلغاء';

  @override
  String get actionSignIn => 'تسجيل الدخول';

  @override
  String get actionSignOut => 'تسجيل الخروج';

  @override
  String get actionOpenStore => 'افتح المتجر';

  @override
  String get actionClear => 'مسح';

  @override
  String get valueUnavailable => 'غير متاح';

  @override
  String get valueNotMeasured => '-';

  @override
  String get stateLoading => 'جارٍ التحميل';

  @override
  String get stateEmptyTitle => 'لا يوجد شيء بعد';

  @override
  String get stateEmptyMessage => 'عند توفر بيانات سوف تظهر هنا.';

  @override
  String get stateErrorTitle => 'حدث خطأ ما';

  @override
  String get stateErrorMessage =>
      'لم يكتمل الإجراء الأخير. لم يتم تغيير أي شيء.';

  @override
  String get stateOfflineCachedTitle => 'عرض بيانات محفوظة';

  @override
  String get stateOfflineCachedMessage =>
      'أنت غير متصل. هذه نسخة محفوظة على هذا الجهاز وقد تكون قديمة.';

  @override
  String stateOfflineCachedAt(String timestamp) {
    return 'محفوظة $timestamp';
  }

  @override
  String get stateBackendUnavailableTitle => 'الخادم لا يستجيب';

  @override
  String get stateBackendUnavailableMessage =>
      'عملك محفوظ على هذا الجهاز وسوف يُرسل عند عودة الاتصال.';

  @override
  String get stateNotConfiguredTitle => 'غير مهيأ';

  @override
  String get stateNotConfiguredMessage =>
      'لم يتم تفعيل هذا الجزء من التطبيق لمؤسستك. يمكن لمسؤول النظام تفعيله.';

  @override
  String get stateScreenNotAvailableTitle => 'هذه الشاشة غير جاهزة بعد';

  @override
  String get stateScreenNotAvailableMessage =>
      'التنقل إليها يعمل، لكن الشاشة نفسها لم تُبنَ بعد. هذا عمل قيد التطوير وليس خطأ في حسابك.';

  @override
  String get deniedTitle => 'لا تملك صلاحية الوصول إلى هذه الشاشة';

  @override
  String get deniedNotGranted =>
      'لا تملك صلاحية الوصول إلى هذه الوحدة. تواصل مع مسؤول النظام.';

  @override
  String get deniedAdminOnly => 'هذه الشاشة لمسؤولي النظام فقط.';

  @override
  String get deniedSuperAdminOnly => 'هذه الشاشة لمالك المنصة فقط.';

  @override
  String get deniedPermissionsUnavailable =>
      'تعذرت قراءة صلاحياتك، لذلك أُغلقت هذه الشاشة حتى يمكن قراءتها. بقية التطبيق تعمل.';

  @override
  String get offlineTitle => 'غير متصل';

  @override
  String get offlineMessage =>
      'يمكنك متابعة العمل. كل شيء محفوظ على هذا الجهاز.';

  @override
  String syncPendingChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تغيير بانتظار المزامنة',
      many: '$count تغييرًا بانتظار المزامنة',
      few: '$count تغييرات بانتظار المزامنة',
      two: 'تغييران بانتظار المزامنة',
      one: 'تغيير واحد بانتظار المزامنة',
      zero: 'لا توجد تغييرات بانتظار المزامنة',
    );
    return '$_temp0';
  }

  @override
  String syncInProgress(int completed, int total) {
    return 'جارٍ المزامنة $completed من $total';
  }

  @override
  String get syncAllSynced => 'تمت مزامنة جميع التغييرات';

  @override
  String syncNeedsAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنصر يحتاج انتباهًا',
      many: '$count عنصرًا يحتاج انتباهًا',
      few: '$count عناصر تحتاج انتباهًا',
      two: 'عنصران يحتاجان انتباهًا',
      one: 'عنصر واحد يحتاج انتباهًا',
      zero: 'لا يوجد ما يحتاج انتباهًا',
    );
    return '$_temp0';
  }

  @override
  String get syncStatusUnknown => 'حالة الاتصال غير معروفة';

  @override
  String get sessionRestoringTitle => 'جارٍ فتح Tyre Pulse';

  @override
  String get sessionTimedOutTitle => 'الأمر يستغرق وقتًا أطول من المعتاد';

  @override
  String get sessionTimedOutMessage =>
      'تعذر فتح تسجيل دخولك المحفوظ. يمكنك إعادة المحاولة أو تسجيل الدخول من جديد.';

  @override
  String get updateRequiredTitle => 'التحديث مطلوب';

  @override
  String get updateRequiredMessage =>
      'هذه النسخة من Tyre Pulse قديمة جدًا للاستمرار. ثبّت التحديث للمتابعة.';

  @override
  String get updateRequiredMessageAppStore =>
      'هذه النسخة من Tyre Pulse قديمة جدًا للاستمرار. حدّث Tyre Pulse من App Store للمتابعة.';

  @override
  String get profileUnavailableTitle => 'تعذر تحميل ملفك الشخصي';

  @override
  String get profileUnavailableMessage =>
      'لم تُحمّل بيانات حسابك، لذلك لا يستطيع التطبيق تحديد صلاحياتك. أعد المحاولة أو سجّل الخروج ثم الدخول.';

  @override
  String get accessBlockedTitle => 'حسابك غير مفعّل';

  @override
  String get accessBlockedMessage =>
      'حسابك بانتظار الموافقة أو تم قفله. يمكن لمسؤول النظام معالجة ذلك.';

  @override
  String get accessBlockedCheckAgain => 'تحقق مرة أخرى';

  @override
  String get accessBlockedStillWaiting =>
      'حسابك لا يزال غير مفعّل. اطلب من مسؤول النظام الموافقة عليه.';

  @override
  String get routeNotFoundTitle => 'هذه الشاشة غير موجودة';

  @override
  String get routeNotFoundMessage =>
      'الرابط الذي فتحته لا يشير إلى أي مكان في هذا التطبيق.';

  @override
  String get tabHome => 'الرئيسية';

  @override
  String get tabInspect => 'الفحص';

  @override
  String get tabAccidents => 'الحوادث';

  @override
  String get tabMeter => 'العداد';

  @override
  String get tabWashing => 'الغسيل';

  @override
  String get tabProfile => 'حسابي';

  @override
  String get tabHistory => 'السجل';

  @override
  String get tabChecklists => 'قوائم الفحص';

  @override
  String get tabApprovals => 'الاعتمادات';

  @override
  String get searchHint => 'بحث';

  @override
  String get dropdownHint => 'اختر';

  @override
  String get fieldRequired => 'مطلوب';

  @override
  String get statusOk => 'سليم';

  @override
  String get statusWarning => 'يحتاج انتباه';

  @override
  String get statusCritical => 'حرج';

  @override
  String get statusInfo => 'معلومة';

  @override
  String get statusNeutral => 'محايد';

  @override
  String get statusUnknown => 'لم يُقَس';

  @override
  String get vehiclesTitle => 'المركبات';

  @override
  String vehiclesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مركبة في الأسطول',
      many: '$count مركبةً في الأسطول',
      few: '$count مركبات في الأسطول',
      two: 'مركبتان في الأسطول',
      one: 'مركبة واحدة في الأسطول',
      zero: 'لا توجد مركبات في الأسطول',
    );
    return '$_temp0';
  }

  @override
  String get vehiclesSearchHint =>
      'ابحث بالأصل أو الرقم التسلسلي أو الصنع أو النوع أو الموقع';

  @override
  String get vehiclesTyreAssetsFilter => 'أصول الإطارات';

  @override
  String get vehiclesAllFilter => 'الكل';

  @override
  String get vehiclesEmptyTitle => 'لا توجد مركبات';

  @override
  String get vehiclesEmptySearchMessage => 'جرّب مصطلح بحث مختلف.';

  @override
  String get vehiclesDetailSubtitle => 'المركبة 360°';

  @override
  String get vehiclesMultiViewTitle => 'مناظر المركبة';

  @override
  String get vehiclesMultiViewHint =>
      'الأمام · الخلف · الأعلى · اليسار · اليمين';

  @override
  String get vehiclesMultiViewZoom => 'اضغط للتكبير';

  @override
  String get vehiclesUnknownAsset => 'مركبة غير معروفة';

  @override
  String get vehiclesFieldFleetNo => 'رقم الأسطول';

  @override
  String get vehiclesFieldType => 'النوع';

  @override
  String get vehiclesFieldMakeModel => 'الصنع والطراز';

  @override
  String get vehiclesFieldYear => 'السنة';

  @override
  String get vehiclesFieldCurrentKm => 'عداد المسافات الحالي';

  @override
  String get vehiclesFieldOperator => 'المشغّل';

  @override
  String get vehiclesFieldDepartment => 'القسم';

  @override
  String get vehiclesFieldSite => 'الموقع';

  @override
  String get vehiclesFieldRegion => 'المنطقة';

  @override
  String get vehiclesFieldCountry => 'الدولة';

  @override
  String get vehiclesFieldTyreSize => 'مقاس الإطار';

  @override
  String get vehiclesFieldRegistration => 'التسجيل';

  @override
  String get vehiclesFieldSerialNo => 'الرقم التسلسلي للمعدة';

  @override
  String get vehiclesFieldEngineNo => 'رقم المحرك';

  @override
  String get vehiclesFieldCapacity => 'السعة';

  @override
  String get vehiclesFieldOperationalStatus => 'الحالة التشغيلية';

  @override
  String get vehiclesStartInspection => 'بدء الفحص';

  @override
  String get vehiclesNotFoundTitle => 'المركبة غير موجودة';

  @override
  String get vehiclesNotFoundMessage =>
      'تعذّر العثور على هذه المركبة في سجل الأسطول. ربما تمت إزالتها أو نقلها إلى دولة أخرى.';

  @override
  String get vehiclesTruncatedNotice =>
      'يتم عرض جزء من الأسطول. ضيّق نطاق البحث للعثور على مركبة معيّنة.';

  @override
  String get serialSearchTitle => 'البحث بالرقم التسلسلي';

  @override
  String get serialSearchSubtitle => 'ابحث عن إطار برقمه التسلسلي';

  @override
  String get serialSearchLabel => 'الرقم التسلسلي للإطار';

  @override
  String get serialSearchPlaceholder => 'اكتب أو الصق رقماً تسلسلياً';

  @override
  String get serialSearchHelp =>
      'يتم فك تغليف الملصقات والروابط ونصوص QR الممسوحة تلقائياً.';

  @override
  String get serialSearchSearching => 'جارٍ البحث عن الإطار...';

  @override
  String get serialSearchFound => 'تم العثور على الإطار';

  @override
  String get serialSearchBrand => 'العلامة التجارية';

  @override
  String get serialSearchSize => 'المقاس';

  @override
  String get serialSearchPosition => 'الموضع';

  @override
  String get serialSearchAsset => 'الأصل';

  @override
  String get serialSearchSite => 'الموقع';

  @override
  String get serialSearchLastReading => 'آخر قراءة';

  @override
  String get serialSearchInspectThis => 'افحص هذا الإطار';

  @override
  String get serialSearchNoAssetNote =>
      'هذا الإطار غير مركّب على أصل، لذا لا يمكن بدء فحص من هنا.';

  @override
  String get serialSearchEmptyTitle => 'لم يُعثر على إطار بهذا الرقم التسلسلي';

  @override
  String get serialSearchEmptyMessage =>
      'تحقق من الرقم التسلسلي وحاول مجدداً. قد يكون تابعاً لموقع آخر، أو قد لا يكون مسجّلاً بعد.';

  @override
  String get serialSearchIdleTitle => 'ابحث عن رقم تسلسلي للإطار';

  @override
  String get serialSearchIdleMessage =>
      'أدخل رقماً تسلسلياً أعلاه لعرض علامة الإطار ومقاسه وموضع تركيبه وآخر قراءة.';

  @override
  String get serialSearchScrappedBadge => 'مشطوب';

  @override
  String get serialSearchScrapReasonLabel => 'السبب';

  @override
  String get serialSearchScrapReasonPlaceholder => 'لماذا يتم شطب هذا الإطار؟';

  @override
  String get serialSearchMarkScrap => 'وضع علامة شطب';

  @override
  String get serialSearchUndoScrap => 'التراجع عن الشطب';

  @override
  String get serialSearchScrapModalTitle => 'شطب هذا الإطار';

  @override
  String get serialSearchConfirmScrap => 'تأكيد الشطب';

  @override
  String get serialSearchUndoConfirmTitle => 'التراجع عن هذا الشطب؟';

  @override
  String get serialSearchUndoConfirmMessage =>
      'سيتم تعيين هذا الإطار كنشط مرة أخرى.';

  @override
  String get scannerTitle => 'مسح ضوئي';

  @override
  String get scannerCameraUnavailableTitle =>
      'المسح بالكاميرا غير متاح في هذا الإصدار';

  @override
  String get scannerCameraUnavailableMessage =>
      'اكتب أو الصق الرمز الموجود على الملصق بدلاً من ذلك. كل ما يلي يعمل تمامًا كما لو تم مسحه.';

  @override
  String get scannerCameraPermissionDeniedReason =>
      'تم رفض الوصول إلى الكاميرا. اكتب أو الصق الرمز الموجود على الملصق بدلاً من ذلك.';

  @override
  String get scannerManualEntryLabel => 'أدخل رمزاً';

  @override
  String get scannerCodeFieldLabel => 'رمز الأصل أو الإطار';

  @override
  String get scannerCodeFieldHint => 'مثال: TM514 أو رقم تسلسلي لإطار';

  @override
  String get scannerLookUpAction => 'ابحث';

  @override
  String get scannerNoMatchTitle => 'لا توجد نتيجة لهذا الرمز';

  @override
  String get scannerNoMatchMessage =>
      'تحقق من الرمز وحاول مجدداً، أو افتح البحث بالرقم التسلسلي لمزيد من البحث.';

  @override
  String get scannerOpenSerialSearchAction => 'افتح البحث بالرقم التسلسلي';

  @override
  String get scannerScanAnotherAction => 'ابحث عن رمز آخر';

  @override
  String get scannerViewAssetAction => 'عرض الأصل';

  @override
  String get scannerStartInspectionAction => 'بدء الفحص';

  @override
  String get scannerViewTyreAction => 'عرض الإطار';

  @override
  String get recordsTitle => 'سجلات الإطارات';

  @override
  String recordsShownCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'يُعرض $count سجل إطار',
      many: 'يُعرض $count سجل إطار',
      few: 'تُعرض $count سجلات إطارات',
      two: 'يُعرض سجلا إطار',
      one: 'يُعرض سجل إطار واحد',
      zero: 'لا توجد سجلات إطارات',
    );
    return '$_temp0';
  }

  @override
  String get recordsSearchHint =>
      'البحث برقم الأصل أو الرقم التسلسلي أو العلامة التجارية';

  @override
  String get recordsEmptyTitle => 'لم يتم العثور على سجلات';

  @override
  String get recordsEmptyMessage => 'جرّب بحثاً مختلفاً أو امسح عوامل التصفية.';

  @override
  String get recordsLoadMoreError => 'تعذّر تحميل المزيد من السجلات.';

  @override
  String get recordsEndOfList => 'لقد وصلت إلى نهاية القائمة.';

  @override
  String get recordsFilterTitle => 'تصفية السجلات';

  @override
  String get recordsRiskLevel => 'مستوى الخطورة';

  @override
  String get recordsSite => 'الموقع';

  @override
  String get recordsApplyFilters => 'تطبيق عوامل التصفية';

  @override
  String get recordsClearFilters => 'مسح عوامل التصفية';

  @override
  String recordsActiveFilters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عامل تصفية نشط',
      many: '$count عامل تصفية نشطاً',
      few: '$count عوامل تصفية نشطة',
      two: 'عاملا تصفية نشطان',
      one: 'عامل تصفية واحد نشط',
      zero: 'لا توجد عوامل تصفية نشطة',
    );
    return '$_temp0';
  }

  @override
  String get recordsSerialNo => 'الرقم التسلسلي';

  @override
  String get recordsIssueDate => 'تاريخ الإصدار';

  @override
  String get recordsCategory => 'الفئة';

  @override
  String get recordsCostPerTyre => 'التكلفة لكل إطار';

  @override
  String get recordsKmFitment => 'الكيلومترات عند التركيب';

  @override
  String get recordsKmRemoval => 'الكيلومترات عند الإزالة';

  @override
  String get recordsTyreLife => 'عمر الإطار (كم)';

  @override
  String get recordsCountry => 'الدولة';

  @override
  String get recordsDescription => 'الوصف';

  @override
  String get recordsRemarks => 'ملاحظات';

  @override
  String get recordsDetailFallbackTitle => 'سجل إطار';

  @override
  String get tyreDiagramFrontLabel => 'الأمام';

  @override
  String get tyreDiagramTapHint => 'اضغط على إطار لتسجيل حالته';

  @override
  String tyreDiagramTyreCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count إطار',
      many: '$count إطارًا',
      few: '$count إطارات',
      two: 'إطاران',
      one: 'إطار واحد',
      zero: 'لا إطارات',
    );
    return '$_temp0';
  }

  @override
  String tyreDiagramPendingLeadIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count إطار لا يزال بحاجة إلى تفاصيل',
      many: '$count إطارًا لا يزال بحاجة إلى تفاصيل',
      few: '$count إطارات لا تزال بحاجة إلى تفاصيل',
      two: 'إطاران لا يزالان بحاجة إلى تفاصيل',
      one: 'إطار واحد لا يزال بحاجة إلى تفاصيل',
      zero: 'لا إطارات لا تزال بحاجة إلى تفاصيل',
    );
    return '$_temp0';
  }

  @override
  String get tyreDiagramTyrelessMessage => 'معدات ثابتة، لا توجد إطارات للفحص.';

  @override
  String get tyreDiagramEmptyMessage => 'لا توجد مواضع إطارات لعرضها.';

  @override
  String tyreDiagramPressureDetail(String value) {
    return 'الضغط $value رطل/بوصة²';
  }

  @override
  String get tyreConditionGood => 'جيد';

  @override
  String get tyreConditionWorn => 'مهترئ';

  @override
  String get tyreConditionDamaged => 'تالف';

  @override
  String get tyreConditionPuncture => 'مثقوب';

  @override
  String get tyreConditionFlat => 'فارغ من الهواء';

  @override
  String get tyreConditionMissing => 'مفقود';

  @override
  String get tyreConditionNotChecked => 'لم يُفحص';

  @override
  String get inspectionNavTitle => 'فحص جديد';

  @override
  String get inspectionStep1Label => '1';

  @override
  String get inspectionStep2Label => '2';

  @override
  String get inspectionStep3Label => '3';

  @override
  String get inspectionResumeTitle => 'متابعة العمل غير المكتمل';

  @override
  String inspectionResumeProgress(int filled, int total) {
    return 'تم فحص $filled من $total';
  }

  @override
  String get inspectionWorkflowNotStarted => 'لم يبدأ';

  @override
  String get inspectionWorkflowInProgress => 'قيد التنفيذ';

  @override
  String get inspectionWorkflowReadyForReview => 'جاهز للمراجعة';

  @override
  String inspectionWorkflowResumeSummary(String status, String progress) {
    return '$status • $progress';
  }

  @override
  String get inspectionWorkflowTapTyre => 'اضغط على إطار لإضافة تفاصيل الفحص.';

  @override
  String get inspectionWorkflowContinueChecking =>
      'واصل فحص مواضع الإطارات حتى يحتوي كل موضع على تفاصيل كافية.';

  @override
  String get inspectionWorkflowAllChecked =>
      'تم فحص جميع مواضع الإطارات. يمكنك الآن المراجعة والتوقيع.';

  @override
  String get inspectionChangeVehicleButton => 'تغيير';

  @override
  String get inspectionSiteLabel => 'الموقع';

  @override
  String get inspectionTypeSiteName => 'اكتب اسم الموقع';

  @override
  String get inspectionOdometerLabel => 'عداد المسافة (كم)';

  @override
  String get inspectionOdometerHint => 'اختياري';

  @override
  String get inspectionHourMeterLabel => 'عداد الساعات';

  @override
  String get inspectionHourMeterHint => 'اختياري';

  @override
  String get inspectionNextButton => 'التالي: مواضع الإطارات';

  @override
  String get inspectionVehicleSearchPlaceholder => 'ابحث برقم الأصل أو النوع';

  @override
  String get inspectionSearchToBeginHint => 'ابدأ الكتابة للبحث في الأسطول.';

  @override
  String get inspectionVehicleNoMatch => 'لا توجد مركبة تطابق هذا البحث.';

  @override
  String get inspectionEnterAssetManually => 'إدخال رقم الأصل يدويًا';

  @override
  String get inspectionManualAssetLabel => 'رقم الأصل';

  @override
  String get inspectionManualUseButton => 'استخدام هذا الأصل';

  @override
  String get inspectionTyrePositionsTitle => 'مواضع الإطارات';

  @override
  String get inspectionDraftLabel => 'مسودة';

  @override
  String inspectionTyreConfiguration(int count) {
    return 'تكوين $count إطارًا';
  }

  @override
  String inspectionStepOfTotal(int step, int total) {
    return 'الخطوة $step من $total';
  }

  @override
  String get inspectionRearLabel => 'الخلف';

  @override
  String get inspectionSelectedTyre => 'الإطار المحدد';

  @override
  String get inspectionPressureShort => 'الضغط';

  @override
  String get inspectionTreadDepthShort => 'عمق النقشة';

  @override
  String get inspectionAddEvidencePhoto => 'إضافة دليل (صورة)';

  @override
  String get inspectionSaveAndNext => 'حفظ والتالي';

  @override
  String get inspectionFrontLeft => 'أمامي يسار';

  @override
  String get inspectionFrontRight => 'أمامي يمين';

  @override
  String get inspectionInnerLeft => 'داخلي يسار';

  @override
  String get inspectionOuterLeft => 'خارجي يسار';

  @override
  String get inspectionInnerRight => 'داخلي يمين';

  @override
  String get inspectionOuterRight => 'خارجي يمين';

  @override
  String get inspectionRearLeft => 'خلفي يسار';

  @override
  String get inspectionRearRight => 'خلفي يمين';

  @override
  String get inspectionTyrePositionFallback => 'موضع الإطار';

  @override
  String get inspectionNotRecordedYet => 'لم يُسجَّل بعد';

  @override
  String get inspectionValidationRecordTyre =>
      'سجّل إطارًا واحدًا على الأقل قبل المتابعة.';

  @override
  String inspectionTyresIncompleteLead(int count, int total) {
    return '$count من $total إطارات لا تزال بحاجة إلى تفاصيل قبل المتابعة.';
  }

  @override
  String get inspectionReviewButton => 'مراجعة والتوقيع';

  @override
  String get inspectionGpsCaptured => 'تم تحديد الموقع';

  @override
  String get inspectionGpsCapturing => 'جارٍ تحديد الموقع...';

  @override
  String get inspectionGpsUnavailable => 'الموقع غير متاح';

  @override
  String get inspectionGpsRetry => 'إعادة المحاولة';

  @override
  String get inspectionReviewTitle => 'المراجعة';

  @override
  String inspectionPositionsRecorded(int touched, int total) {
    return '$touched من $total مواضع إطارات مسجلة';
  }

  @override
  String get inspectionObservationsLabel => 'ملاحظات';

  @override
  String get inspectionObservationsPlaceholder =>
      'أي شيء آخر يستحق الذكر حول هذا الفحص';

  @override
  String get inspectionInspectorSignatureLabel => 'توقيع الفاحص';

  @override
  String get inspectionSubmitForApproval => 'إرسال للموافقة';

  @override
  String get inspectionSignatureRequiredMsg =>
      'التوقيع مطلوب قبل إرسال هذا الفحص.';

  @override
  String get inspectionSubmittedForApprovalTitle => 'تم الإرسال للموافقة';

  @override
  String get inspectionQueuedTitle => 'تم الحفظ على هذا الجهاز';

  @override
  String get inspectionQueuedWithWarningTitle =>
      'تم الحفظ، لكن الخادم لم يقبله بعد';

  @override
  String get inspectionBackHome => 'العودة إلى الرئيسية';

  @override
  String get inspectionNewInspection => 'فحص جديد';

  @override
  String get inspectionConditionLabel => 'الحالة';

  @override
  String get inspectionPressureLabel => 'الضغط (رطل/بوصة²)';

  @override
  String get inspectionPressureHint => 'مثال: 110';

  @override
  String get inspectionTreadLabel => 'عمق النقش (مم)';

  @override
  String get inspectionTreadHint => 'مثال: 8.5';

  @override
  String get inspectionSerialLabel => 'الرقم التسلسلي للإطار';

  @override
  String get inspectionPhotoLabel => 'صورة';

  @override
  String get inspectionPhotoNone => 'لم يتم التقاط صورة';

  @override
  String get inspectionPhotoCamera => 'الكاميرا';

  @override
  String get inspectionPhotoGallery => 'المعرض';

  @override
  String get inspectionNotesLabel => 'ملاحظات';

  @override
  String get inspectionSignatureSavedLabel => 'تم حفظ التوقيع';

  @override
  String get inspectionSignatureRedraw => 'رسم توقيع جديد';

  @override
  String get inspectionDetailTitle => 'الفحص';

  @override
  String get inspectionDetailLoadErrorMessage =>
      'تعذر تحميل هذا الفحص. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get inspectionNotFoundTitle => 'الفحص غير موجود';

  @override
  String get inspectionNotFoundMessage =>
      'تعذر العثور على هذا الفحص على هذا الجهاز أو على الخادم.';

  @override
  String get inspectionStatusUnknown => 'غير معروف';

  @override
  String get inspectionInspectorUnknown => 'لم يُسجَّل اسم الفاحص';

  @override
  String get inspectionSignatureMissing => 'لا يوجد توقيع مسجل';

  @override
  String get inspectionGpsSectionTitle => 'الموقع';

  @override
  String inspectionGpsCoordinates(String lat, String lng) {
    return '$lat، $lng';
  }

  @override
  String get inspectionQueueFailedLabel => 'فشلت المزامنة';

  @override
  String get inspectionQueuePendingLabel => 'بانتظار المزامنة';

  @override
  String get inspectionRetrySyncButton => 'إعادة المحاولة';

  @override
  String get inspectionStatusSynced => 'تمت المزامنة';

  @override
  String get inspectionHistoryTitle => 'فحوصاتي';

  @override
  String get inspectionHistoryQueueReadErrorMessage =>
      'تعذر قراءة بعض الفحوصات الموجودة في قائمة الانتظار من هذا الجهاز. لم تُفقد—حاول مرة أخرى بعد قليل.';

  @override
  String get inspectionHistoryLoadErrorMessage =>
      'تعذر تحميل فحوصاتك. اسحب لأسفل للمحاولة مرة أخرى.';

  @override
  String get inspectionHistoryEmptyTitle => 'لا توجد فحوصات بعد';

  @override
  String get inspectionHistoryEmptyMessage =>
      'ستظهر هنا الفحوصات التي تبدأها أو ترسلها.';

  @override
  String get inspectionHistoryInProgressSection => 'قيد التنفيذ';

  @override
  String get inspectionHistorySubmittedSection => 'تم الإرسال';

  @override
  String get checklistAddPhotoTitle => 'إضافة صورة';

  @override
  String get checklistPhotoSourceCamera => 'التقاط صورة';

  @override
  String get checklistPhotoSourceGallery => 'الاختيار من المعرض';

  @override
  String get checklistNoteRequiredLabel => 'ملاحظة (مطلوبة)';

  @override
  String get checklistNoteLabel => 'ملاحظة';

  @override
  String get checklistYes => 'نعم';

  @override
  String get checklistNo => 'لا';

  @override
  String get checklistSignatureSavedLabel => 'تم حفظ التوقيع';

  @override
  String get checklistSignatureRedraw => 'رسم توقيع جديد';

  @override
  String get checklistsHomeTitle => 'قوائم التحقق';

  @override
  String get checklistWorkspaceLoadingMessage =>
      'لا تزال مساحة العمل قيد التحميل. حاول مرة أخرى بعد قليل.';

  @override
  String get checklistsLoadErrorMessage =>
      'تعذر تحميل قوائم الفحص. اسحب لأسفل للمحاولة مرة أخرى.';

  @override
  String get checklistsLibraryTitle => 'مكتبة الفحص';

  @override
  String get checklistsLibrarySubtitle => 'اختر سير العمل الصحيح للأصل';

  @override
  String get checklistsAssetSearchHint => 'امسح رمز QR أو أدخل رقم الأصل';

  @override
  String get checklistsLanguageStorageHint =>
      'تُخزَّن الإجابات بشكل موحّد عبر اللغات';

  @override
  String get checklistsRequiredForAsset => 'مطلوب لهذا الأصل';

  @override
  String get checklistsGeneralLibraryTitle => 'مكتبة قوائم التحقق العامة';

  @override
  String get checklistsGeneralLibrarySubtitle =>
      'قوائم تحقق السلامة والوردية والمعدات والغسيل';

  @override
  String get checklistsTyreInspectionTitle => 'فحص الإطارات';

  @override
  String get checklistsTyreInspectionSubtitle =>
      'سير عمل مخصص للمحاور والإطارات الداخلية والخارجية';

  @override
  String checklistsAssetHistoryTitle(String assetNo) {
    return 'سجل قوائم التحقق لـ $assetNo';
  }

  @override
  String get checklistsMasterDataVerified => 'تم التحقق من البيانات الرئيسية';

  @override
  String checklistsAvailableCount(int count) {
    return '$count متاح';
  }

  @override
  String checklistItemCount(int count) {
    return '$count بندًا';
  }

  @override
  String checklistPositionCount(int count) {
    return '$count موضعًا';
  }

  @override
  String get checklistPhotosOnFailure => 'الصور مطلوبة للعناصر غير المجتازة';

  @override
  String get checklistStartAction => 'ابدأ';

  @override
  String get checklistResumeAction => 'استئناف';

  @override
  String get checklistsHistoryAction => 'سجل قوائم التحقق الخاص بي';

  @override
  String get checklistsEmptyTitle => 'لا يوجد شيء لتعبئته الآن';

  @override
  String get checklistsEmptyMessage =>
      'لا توجد قوائم تحقق أو مهام أو استمارات غير مكتملة متاحة لك حاليًا.';

  @override
  String get checklistsUnfinishedSection => 'عمل غير مكتمل';

  @override
  String get checklistsAssignmentsSection => 'المهام المستحقة';

  @override
  String get checklistsAvailableSection => 'قوائم التحقق المتاحة';

  @override
  String get checklistNoAssetLabel => 'لم يتم اختيار أصل بعد';

  @override
  String checklistResumeProgress(int filled, int total) {
    return 'تمت الإجابة عن $filled من $total';
  }

  @override
  String get checklistHistoryTitle => 'سجل قوائم التحقق';

  @override
  String get myPlansNavTitle => 'فحوصاتي المجدولة';

  @override
  String get myPlansSubtitle => 'فحوصات مُسندة إليك';

  @override
  String get myPlansLoadingMessage => 'جارٍ تحميل خططك';

  @override
  String get myPlansEmptyTitle => 'لا توجد فحوصات مجدولة لك';

  @override
  String get myPlansEmptyMessage =>
      'عندما يجدول المشرف فحصًا لك، سيظهر هنا. ويمكنك بدء فحص في أي وقت بدون خطة.';

  @override
  String get myPlansTruncatedNotice =>
      'قد تكون هذه القائمة غير مكتملة. أرسل الخادم أكبر عدد من الخطط يرسله دفعة واحدة، لذا قد ينقص بعضها. راجع مشرفك قبل اعتبارها كامل أعمالك.';

  @override
  String get myPlansStateMissed => 'فائت';

  @override
  String get myPlansStateDue => 'مستحق الآن';

  @override
  String get myPlansStateStarted => 'قيد التنفيذ';

  @override
  String get myPlansStateUpcoming => 'قادم';

  @override
  String get myPlansStateDone => 'مكتمل';

  @override
  String get myPlansStateCancelled => 'ملغى';

  @override
  String get myPlansStateUnknown => 'غير معروف';

  @override
  String get myPlansNoLocation => 'لم يُسجَّل موقع';

  @override
  String myPlansCoveredBy(String name) {
    return 'نفّذه $name';
  }

  @override
  String get myPlansCompleted => 'مكتمل';

  @override
  String myPlansCompletedOn(String date) {
    return 'اكتمل في $date';
  }

  @override
  String myPlansOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'متأخر بـ $days يومًا - ولا يزال مطلوبًا',
      one: 'متأخر بيوم واحد - ولا يزال مطلوبًا',
    );
    return '$_temp0';
  }

  @override
  String get checklistHistoryLoadErrorMessage =>
      'تعذر تحميل سجل قوائم الفحص. اسحب لأسفل للمحاولة مرة أخرى.';

  @override
  String get checklistHistorySearchHint =>
      'البحث حسب المستند أو النموذج أو الأصل أو الموقع';

  @override
  String get checklistHistoryFilterAll => 'الكل';

  @override
  String get checklistHistoryFilterWaiting => 'قيد الانتظار';

  @override
  String get checklistHistoryFilterClosed => 'مغلق';

  @override
  String get checklistHistoryFilterSentBack => 'أُعيد';

  @override
  String get checklistHistoryEmptyTitle => 'لا يوجد سجل قوائم تحقق بعد';

  @override
  String get checklistHistoryEmptyMessage =>
      'ستظهر هنا الاستمارات التي تقوم بتعبئتها، سواء كانت لا تزال في طريقها إلى الخادم أو تم تأكيدها بالفعل.';

  @override
  String get checklistHistoryQueuedSection => 'لا تزال على هذا الجهاز';

  @override
  String get checklistHistoryCompletedSection => 'مؤكدة';

  @override
  String get checklistQueueFailedLabel => 'يحتاج إلى انتباه';

  @override
  String get checklistQueuePendingLabel => 'بانتظار المزامنة';

  @override
  String get checklistHistoryStatusClosed => 'مغلق';

  @override
  String get checklistHistoryStatusSentBack => 'أُعيد';

  @override
  String get checklistHistoryStatusWaiting => 'بانتظار الموافقة';

  @override
  String get checklistHistoryStatusNoApproval => 'لا حاجة إلى موافقة';

  @override
  String get checklistFillLoadingTitle => 'قائمة التحقق';

  @override
  String get checklistFillNotFoundMessage =>
      'تعذر العثور على قائمة الفحص هذه. ربما أُلغي نشرها.';

  @override
  String get checklistFillSaveFailedMessage =>
      'تعذر حفظ قائمة الفحص هذه. لم تُفقد—حاول مرة أخرى.';

  @override
  String get checklistSubmittedTitle => 'تم إرسال قائمة التحقق';

  @override
  String get checklistSubmittedMessage =>
      'تم حفظ استمارتك. ستصل إلى الخادم بمجرد اتصال هذا الجهاز بالإنترنت.';

  @override
  String get checklistLastSubmissionKnown =>
      'توجد لهذه الآلية استمارة سابقة لقائمة التحقق هذه.';

  @override
  String checklistLastSubmissionDaysAgo(int daysAgo) {
    return 'تم فحص هذه الآلية آخر مرة قبل $daysAgo يومًا على قائمة التحقق هذه.';
  }

  @override
  String get checklistPrimarySignatureLabel => 'توقيع الاعتماد';

  @override
  String get checklistSubmitAction => 'إرسال قائمة التحقق';

  @override
  String get checklistSiteLabel => 'الموقع';

  @override
  String get checklistPrintedNameLabel => 'الاسم بخط واضح';

  @override
  String get checklistPrintedNamePlaceholder => 'اكتب اسمك الكامل';

  @override
  String checklistGateFieldErrors(int count) {
    return 'يحتاج $count حقل (حقول) إلى مراجعة';
  }

  @override
  String checklistGateSignatureErrors(int count) {
    return 'مطلوب $count توقيع (تواقيع)';
  }

  @override
  String checklistGateMissingNotes(int count) {
    return 'يحتاج $count عنصر (عناصر) إلى ملاحظة توضح العلامة';
  }

  @override
  String checklistGateUnsatisfiedGroups(int count) {
    return 'تحتاج $count مجموعة قراءات إلى قيمة واحدة على الأقل';
  }

  @override
  String get checklistGatePrimarySignature =>
      'التوقيع مطلوب لإرسال هذه الاستمارة';

  @override
  String get inspectionApprovalsTitle => 'اعتمادات الفحوصات';

  @override
  String inspectionApprovalsAwaitingCount(int count) {
    return '$count بانتظار الموافقة';
  }

  @override
  String get inspectionApprovalsEmptyTitle => 'لا شيء بانتظار الموافقة';

  @override
  String get inspectionApprovalsEmptyMessage =>
      'تمت مراجعة جميع الفحوصات. اسحب للأسفل للتحقق مرة أخرى.';

  @override
  String get inspectionApprovalsEmptyApprovedTitle =>
      'لا توجد فحوصات معتمدة بعد';

  @override
  String get inspectionApprovalsEmptyApprovedMessage =>
      'ستظهر هنا الفحوصات التي تعتمدها. اسحب للأسفل للتحقق مرة أخرى.';

  @override
  String get inspectionApprovalsEmptyReturnedTitle =>
      'لا توجد فحوصات معادة بعد';

  @override
  String get inspectionApprovalsEmptyReturnedMessage =>
      'ستظهر هنا الفحوصات التي تعيدها إلى الميدان. اسحب للأسفل للتحقق مرة أخرى.';

  @override
  String get inspectionApprovalConfirmApproveTitle => 'اعتماد هذا الفحص؟';

  @override
  String get inspectionApprovalConfirmApproveMessage =>
      'سيتم تسجيل اعتمادك وتوقيعك على الفحص وقفله. لا يمكن التراجع عن ذلك.';

  @override
  String get inspectionApprovalConfirmReturnTitle => 'إعادة هذا الفحص؟';

  @override
  String get inspectionApprovalConfirmReturnMessage =>
      'سيتم إرسال الفحص إلى الميدان مع سببك.';

  @override
  String get inspectionApprovalsLoadErrorMessage =>
      'تعذر تحميل الاعتمادات. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get inspectionApprovalsPendingBadge => 'قيد الانتظار';

  @override
  String get inspectionApprovalsApprovedTab => 'تمت الموافقة';

  @override
  String get inspectionApprovalsReturnedTab => 'معاد';

  @override
  String get dateGroupToday => 'اليوم';

  @override
  String get dateGroupTomorrow => 'غدًا';

  @override
  String get dateGroupYesterday => 'أمس';

  @override
  String get inspectionApprovalFallbackTitle => 'الفحص';

  @override
  String get inspectionApprovalReviewTitle => 'الموافقة';

  @override
  String get inspectionApprovalLoadErrorMessage =>
      'تعذر تحميل هذا الفحص. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get inspectionApprovalNotFoundMessage =>
      'تعذر العثور على هذا الفحص. ربما تمت مراجعته أو إزالته بالفعل.';

  @override
  String inspectionApprovalTyreConditionsTitle(int count) {
    return 'حالة الإطارات ($count)';
  }

  @override
  String get inspectionApprovalNoTyreConditions =>
      'لم تُسجَّل أي حالة للإطارات.';

  @override
  String get inspectionApprovalYourDecisionTitle => 'قرارك';

  @override
  String get inspectionApprovalDecisionTitle => 'القرار';

  @override
  String get inspectionApprovalDecisionApproved => 'تمت الموافقة';

  @override
  String get inspectionApprovalDecisionReturned => 'أُعيد إلى الميدان';

  @override
  String inspectionApprovalApprovedBy(String name) {
    return 'تمت الموافقة بواسطة $name';
  }

  @override
  String inspectionApprovalReturnedBy(String name) {
    return 'أعاده $name';
  }

  @override
  String get inspectionApprovalApproverSignatureLabel => 'توقيع المعتمِد';

  @override
  String inspectionApprovalSigningAs(String name) {
    return 'التوقيع باسم $name';
  }

  @override
  String get inspectionApprovalNoteLabel => 'ملاحظة (مطلوبة عند الإعادة)';

  @override
  String get inspectionApprovalNoteHint => 'السبب في حال الإعادة إلى الفاحص';

  @override
  String get inspectionApprovalApproveButton => 'موافقة';

  @override
  String get inspectionApprovalReturnButton => 'إعادة';

  @override
  String get inspectionApprovalSignatureRequiredTitle => 'التوقيع مطلوب';

  @override
  String get inspectionApprovalSignatureRequiredMessage =>
      'وقّع في خانة المعتمِد للموافقة على هذا الفحص.';

  @override
  String get inspectionApprovalReasonRequiredTitle => 'السبب مطلوب';

  @override
  String get inspectionApprovalReasonRequiredMessage =>
      'أضف ملاحظة قصيرة ليعرف الفاحص ما يجب إصلاحه.';

  @override
  String get inspectionApprovalApprovedOutcomeTitle => 'تمت الموافقة على الفحص';

  @override
  String get inspectionApprovalReturnedOutcomeTitle => 'أُعيد الفحص';

  @override
  String get inspectionApprovalApprovedOutcomeMessage =>
      'تمت الموافقة على الفحص. يمكنك مراجعته هنا، أو العودة إلى القائمة.';

  @override
  String get inspectionApprovalReturnedOutcomeMessage =>
      'أُعيد الفحص إلى الميدان. يمكنك مراجعته هنا، أو العودة إلى القائمة.';

  @override
  String get inspectionApprovalStayHereAction => 'البقاء هنا';

  @override
  String get inspectionApprovalBackToListAction => 'العودة إلى القائمة';

  @override
  String get inspectionApprovalSaveFailedTitle => 'تعذر حفظ القرار';

  @override
  String get inspectionApprovalDecideGenericError => 'يرجى المحاولة مرة أخرى.';

  @override
  String get inspectionApprovalSignatureSavedLabel => 'تم حفظ التوقيع';

  @override
  String get inspectionApprovalSignatureRedraw => 'رسم توقيع جديد';

  @override
  String get checklistApprovalsTitle => 'اعتماد قوائم التحقق';

  @override
  String checklistApprovalsAwaitingCount(int count) {
    return '$count بانتظار التوقيع';
  }

  @override
  String get checklistApprovalsLoadErrorMessage =>
      'تعذّر تحميل الموافقات. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get checklistApprovalsEmptyTitle => 'لا يوجد ما ينتظر الموافقة';

  @override
  String get checklistApprovalsEmptyMessage =>
      'تمت مراجعة جميع قوائم التحقق. اسحب للأسفل للتحقق مرة أخرى.';

  @override
  String get checklistApprovalsEmptyMineTitle => 'لا شيء يحتاج إليك الآن';

  @override
  String get checklistApprovalsEmptyMineMessage =>
      'لا توجد قائمة تحقق في هذه القائمة تنتظر توقيعك في الوقت الحالي.';

  @override
  String get checklistApprovalsFilterAll => 'الكل';

  @override
  String get checklistApprovalsFilterMine => 'بحاجة إليّ';

  @override
  String get checklistApprovalsYourTurn => 'دورك';

  @override
  String get checklistApprovalFallbackTitle => 'قائمة تحقق';

  @override
  String checklistApprovalsBlockedTitle(int count) {
    return '$count قرار يحتاج إلى الانتباه';
  }

  @override
  String get checklistApprovalsBlockedMessage =>
      'تعذّر إرسال هذه القرارات ولن تتم إعادة المحاولة تلقائيًا. حاول مرة أخرى أدناه، أو أعد فتح قائمة التحقق لاتخاذ القرار مجددًا.';

  @override
  String get checklistApprovalsStatusClosed => 'مغلقة';

  @override
  String get checklistApprovalsStatusSentBack => 'أُعيدت';

  @override
  String get checklistApprovalsStatusWaitingAreaManager =>
      'بانتظار مدير المنطقة';

  @override
  String get checklistApprovalsStatusWaitingSupervisor => 'بانتظار المشرف';

  @override
  String get checklistApprovalsStatusWaitingApproval => 'بانتظار الموافقة';

  @override
  String get checklistApprovalsStatusNoApproval => 'لا حاجة إلى موافقة';

  @override
  String get checklistApprovalReviewTitle => 'الموافقة على قائمة التحقق';

  @override
  String get checklistApprovalLoadErrorMessage =>
      'تعذّر تحميل قائمة التحقق هذه. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get checklistApprovalNotFoundTitle => 'قائمة التحقق غير موجودة';

  @override
  String get checklistApprovalNotFoundMessage =>
      'تعذّر العثور على قائمة التحقق هذه. ربما تمت مراجعتها أو إزالتها بالفعل.';

  @override
  String get checklistApprovalSignOffsTitle => 'التوقيعات';

  @override
  String get checklistApprovalResponsesTitle => 'الردود';

  @override
  String get checklistApprovalNoResponses => 'لم يتم تسجيل أي ردود.';

  @override
  String get checklistApprovalStageFilledBy => 'مَلأها';

  @override
  String get checklistApprovalStageSupervisor => 'توقيع المشرف';

  @override
  String get checklistApprovalStageAreaManager => 'موافقة مدير المنطقة';

  @override
  String get checklistApprovalStageApproval => 'الموافقة';

  @override
  String get checklistApprovalNotSignedYet => 'لم يتم التوقيع بعد';

  @override
  String get checklistApprovalYourDecisionTitle => 'قرارك';

  @override
  String get checklistApprovalSupervisorSignatureLabel => 'توقيع المشرف';

  @override
  String get checklistApprovalAreaManagerSignatureLabel => 'توقيع مدير المنطقة';

  @override
  String get checklistApprovalYourNameLabel => 'اسمك';

  @override
  String get checklistApprovalYourNamePlaceholder => 'اكتب اسمك';

  @override
  String get checklistApprovalNoteLabel => 'ملاحظة (مطلوبة للإعادة)';

  @override
  String get checklistApprovalNoteHint => 'السبب في حال إعادة هذه القائمة';

  @override
  String get checklistApprovalReturnButton => 'إعادة';

  @override
  String get checklistApprovalSignOffButton => 'توقيع';

  @override
  String get checklistApprovalApproveAndCloseButton => 'الموافقة والإغلاق';

  @override
  String get checklistApprovalRequirementTitle => 'لا يمكن التوقيع';

  @override
  String get checklistApprovalCannotCloseTitle =>
      'لا يمكن إغلاق هذا النموذج بعد';

  @override
  String get checklistApprovalCannotCloseMessage =>
      'بعض البنود ما زالت مسجلة كعطل. أعد النموذج لإصلاحها ثم أغلقه.';

  @override
  String get checklistApprovalReasonRequiredTitle => 'السبب مطلوب';

  @override
  String get checklistApprovalReasonRequiredMessage =>
      'أضف ملاحظة قصيرة حتى يعرف من ملأ هذه القائمة ما الذي يجب إصلاحه.';

  @override
  String get checklistApprovalNameRequiredMessage =>
      'أدخل اسمك للتوقيع على هذا.';

  @override
  String get checklistApprovalSignatureRequiredMessage =>
      'وقّع في المربع أعلاه للتوقيع على هذا.';

  @override
  String get checklistApprovalNothingToDecide =>
      'لم يتبقَّ في قائمة التحقق هذه ما يستدعي قرارًا.';

  @override
  String checklistApprovalNotYourRung(String status) {
    return 'هذا ليس من اختصاصك اتخاذ القرار بشأنه. $status';
  }

  @override
  String get checklistApprovalSaveFailedTitle => 'تعذّر حفظ القرار';

  @override
  String get checklistApprovalDecideGenericError => 'يرجى المحاولة مرة أخرى.';

  @override
  String get checklistApprovalSentBackTitle => 'تمت إعادة قائمة التحقق';

  @override
  String get checklistApprovalSentBackMessage =>
      'تمت إعادة قائمة التحقق هذه إلى الميدان. يمكنك مراجعتها هنا، أو العودة إلى القائمة.';

  @override
  String get checklistApprovalSignedOffTitle => 'تم التوقيع';

  @override
  String get checklistApprovalSignedOffMessage =>
      'تم تسجيل توقيعك. تنتظر قائمة التحقق هذه الآن مدير المنطقة. يمكنك مراجعتها هنا، أو العودة إلى القائمة.';

  @override
  String get checklistApprovalApprovedTitle => 'تمت الموافقة على قائمة التحقق';

  @override
  String get checklistApprovalApprovedMessage =>
      'تمت الموافقة على قائمة التحقق هذه وإغلاقها. يمكنك مراجعتها هنا، أو العودة إلى القائمة.';

  @override
  String get checklistApprovalStayHereAction => 'البقاء هنا';

  @override
  String get checklistApprovalBackToListAction => 'العودة إلى القائمة';

  @override
  String get checklistApprovalQueuedTitle => 'تم الحفظ';

  @override
  String get checklistApprovalQueuedOffline =>
      'تم حفظ قرارك على هذا الجهاز وسيتم إرساله عند عودة الاتصال بالإنترنت.';

  @override
  String checklistApprovalScoreLine(int pct, String status) {
    return 'النتيجة: $pct٪ ($status)';
  }

  @override
  String get checklistApprovalScorePassed => 'ناجح';

  @override
  String get checklistApprovalScoreFailed => 'راسب';

  @override
  String get checklistApprovalSignatureSavedLabel => 'تم حفظ التوقيع';

  @override
  String get checklistApprovalSignatureRedraw => 'ارسم توقيعًا جديدًا';

  @override
  String get meterLogNavTitle => 'تسجيل قراءة العداد';

  @override
  String get meterLogWorkspaceLoadingMessage =>
      'لا تزال بيانات مساحة العمل قيد التحميل. يرجى المحاولة مرة أخرى بعد لحظات.';

  @override
  String get meterLogAssetLabel => 'الأصل';

  @override
  String get meterLogAssetHint => 'رقم الأصل أو امسح';

  @override
  String get meterLogSiteLabel => 'الموقع';

  @override
  String get meterLogSiteHint => 'أين تم أخذ هذه القراءة';

  @override
  String get meterLogSiteHelp =>
      'يتم تعبئته تلقائيًا من سجل الأسطول. غيّره إذا كانت هذه القراءة من موقع مختلف.';

  @override
  String get meterLogLastReadingChecking => 'جارٍ التحقق من آخر قراءة...';

  @override
  String get meterLogLastReadingUnknown =>
      'لا توجد قراءة سابقة مسجَّلة لهذا الأصل.';

  @override
  String meterLogLastReadingKnown(String km, String date) {
    return 'آخر قراءة: $km كم بتاريخ $date';
  }

  @override
  String get meterLogOdometerLabel => 'عداد المسافات (كم)';

  @override
  String get meterLogOdometerHint => 'أدخل القراءة';

  @override
  String get meterLogEngineHoursLabel => 'ساعات المحرك';

  @override
  String get meterLogEngineHoursHint => 'اختياري';

  @override
  String get meterLogEngineHoursHelpWithHours =>
      'سيُطلب منك تصوير عداد الساعات في الخطوة التالية.';

  @override
  String get meterLogEngineHoursHelpWithoutHours =>
      'اترك هذا الحقل فارغًا إذا لم تكن المركبة مزوّدة بعداد ساعات.';

  @override
  String get meterLogNotesLabel => 'ملاحظات';

  @override
  String get meterLogNotesHint => 'أي شيء يستحق التسجيل';

  @override
  String get meterLogSignatureLabel => 'التوقيع';

  @override
  String get meterLogSignatureSavedLabel => 'تم حفظ التوقيع';

  @override
  String get meterLogSignatureRedraw => 'ارسم توقيعًا جديدًا';

  @override
  String get meterLogContinueAction => 'مراجعة وحفظ';

  @override
  String get meterLogAssetRequiredTitle => 'الأصل مطلوب';

  @override
  String get meterLogAssetRequiredMessage => 'أدخل الأصل قبل المتابعة.';

  @override
  String get meterLogReadingRequiredTitle => 'القراءة مطلوبة';

  @override
  String get meterLogReadingRequiredMessage =>
      'أدخل قراءة عداد المسافات قبل المتابعة.';

  @override
  String get meterLogInvalidReadingTitle => 'هذه القراءة غير صحيحة على ما يبدو';

  @override
  String get meterLogInvalidReadingMessage =>
      'لا يمكن أن تكون قراءة عداد المسافات رقمًا سالبًا.';

  @override
  String get meterLogBelowLastTitle => 'هذه القراءة أقل من القراءة السابقة';

  @override
  String meterLogBelowLastMessage(String km) {
    return 'آخر قراءة مسجَّلة لهذا الأصل كانت $km كم. سيؤدي حفظ هذه القراءة إلى وضع علامة عليها لمراجعة الإدارة.';
  }

  @override
  String get meterLogRecheckAction => 'إعادة التحقق';

  @override
  String get meterLogSaveAndFlagAction => 'الحفظ على أي حال';

  @override
  String get meterLogBigJumpTitle => 'هذه قفزة كبيرة';

  @override
  String meterLogBigJumpMessage(String km) {
    return 'هذا يزيد بمقدار $km كم عن القراءة السابقة.';
  }

  @override
  String get meterLogLogAnywayAction => 'التسجيل على أي حال';

  @override
  String get meterLogReviewTitle => 'تأكيد القراءة';

  @override
  String get meterLogPhotographGaugeLabel => 'صوّر المؤشر';

  @override
  String get meterLogPhotoCamera => 'الكاميرا';

  @override
  String get meterLogPhotoGallery => 'المعرض';

  @override
  String get meterLogPhotoNone => 'لم يتم التقاط صورة';

  @override
  String get meterLogPhotoRequiredTitle => 'الصورة مطلوبة';

  @override
  String get meterLogPhotoRequiredMessage =>
      'يجب تصوير عداد المسافات قبل الحفظ.';

  @override
  String get meterLogSaveReadingAction => 'حفظ القراءة';

  @override
  String get meterLogFlaggedNote =>
      'هذه القراءة أقل من السابقة وسيتم وضع علامة عليها لمراجعة الإدارة.';

  @override
  String get meterLogSavedMessage => 'تم حفظ القراءة. ستتم مزامنتها تلقائيًا.';

  @override
  String get meterLogSavedAndFlaggedMessage =>
      'تم حفظ القراءة ووضع علامة عليها لمراجعة الإدارة لأنها أقل من القراءة السابقة.';

  @override
  String get meterLogTryAgainFallback => 'حدث خطأ ما. حاول مرة أخرى.';

  @override
  String get meterLogRecentTitle => 'القراءات الأخيرة';

  @override
  String get meterLogRecentEmptyMessage => 'لم تُسجَّل أي قراءات بعد.';

  @override
  String get meterLogRecentLoadErrorMessage => 'تعذّر تحميل القراءات الأخيرة.';

  @override
  String meterLogRecentKmValue(String km) {
    return '$km كم';
  }

  @override
  String get washNavTitle => 'تسجيل غسيل المركبة';

  @override
  String get washWorkspaceLoadingMessage =>
      'لا تزال بيانات مساحة العمل قيد التحميل. يرجى المحاولة مرة أخرى بعد لحظات.';

  @override
  String get washDueTitle => 'بحاجة إلى الغسيل';

  @override
  String get washDueNone => 'لا توجد مركبات بحاجة إلى الغسيل حاليًا.';

  @override
  String get washDueToday => 'مستحق اليوم';

  @override
  String washDueOverdue(int days) {
    return 'متأخر بواقع $days يوم';
  }

  @override
  String get washDueLoadErrorMessage =>
      'تعذّر التحقق من قائمة المستحقات في الوقت الحالي.';

  @override
  String get washAssetLabel => 'الأصل';

  @override
  String get washAssetHint => 'اكتب رقم الأصل أو امسحه ضوئيًا';

  @override
  String washMasterFleetNumber(String fleetNo) {
    return 'الأسطول $fleetNo';
  }

  @override
  String get washSiteLabel => 'الموقع';

  @override
  String get washSiteHint => 'أين تم غسل المركبة';

  @override
  String get washSiteHelp =>
      'يتم تعبئته تلقائيًا من سجل الأسطول. غيّره إذا تم هذا الغسيل في موقع مختلف.';

  @override
  String get washDateLabel => 'التاريخ';

  @override
  String washDateTodayLine(String date) {
    return 'اليوم · $date';
  }

  @override
  String get washTypeLabel => 'نوع الغسيل';

  @override
  String get washTypeExterior => 'خارجي';

  @override
  String get washTypeInterior => 'داخلي';

  @override
  String get washTypeFull => 'شامل';

  @override
  String get washTypeEngineBay => 'حجرة المحرك';

  @override
  String get washTypeUndercarriage => 'الهيكل السفلي';

  @override
  String get washTypeSteam => 'بالبخار';

  @override
  String get washTypeWaterless => 'بدون ماء';

  @override
  String get washStatusLabel => 'الحالة';

  @override
  String get washPhotosLabel => 'الصور';

  @override
  String get washAddPhoto => 'إضافة صورة';

  @override
  String get washPhotoCamera => 'الكاميرا';

  @override
  String get washPhotoGallery => 'المعرض';

  @override
  String get washDetailsLabel => 'التفاصيل';

  @override
  String get washOperatorLabel => 'اسم القائم بالعملية';

  @override
  String get washOperatorHint => 'من قام بغسل المركبة';

  @override
  String get washNotesLabel => 'ملاحظات';

  @override
  String get washNotesHint => 'أي شيء يستحق التسجيل';

  @override
  String get washTypeRequiredTitle => 'نوع الغسيل مطلوب';

  @override
  String get washTypeRequiredMessage => 'اختر نوع الغسيل قبل الحفظ.';

  @override
  String get washAssetRequiredTitle => 'الأصل مطلوب';

  @override
  String get washAssetRequiredMessage => 'أدخل الأصل قبل الحفظ.';

  @override
  String get washSaveAction => 'حفظ الغسيل';

  @override
  String get washSavedMessage => 'تم تسجيل الغسيل. ستتم مزامنته تلقائيًا.';

  @override
  String get washSaveFailedTitle => 'تعذّر حفظ الغسيل';

  @override
  String get washTryAgainFallback => 'حدث خطأ ما. حاول مرة أخرى.';

  @override
  String get washRecentTitle => 'عمليات الغسيل الأخيرة';

  @override
  String get washRecentEmptyMessage => 'لم تُسجَّل أي عمليات غسيل بعد.';

  @override
  String get washRecentLoadErrorMessage => 'تعذّر تحميل عمليات الغسيل الأخيرة.';

  @override
  String get homeNavTitle => 'الرئيسية';

  @override
  String get homeGreeting => 'مرحبًا بعودتك';

  @override
  String get homeGoodMorning => 'صباح الخير،';

  @override
  String get homeGoodAfternoon => 'مساء الخير،';

  @override
  String get homeGoodEvening => 'مساء الخير،';

  @override
  String get homeFallbackUser => 'عضو الفريق';

  @override
  String get homeSearchAssetsHint => 'ابحث عن أصل أو إطار أو مهمة...';

  @override
  String get homeAttentionRequired => 'يتطلب الانتباه';

  @override
  String get homeViewAll => 'عرض الكل';

  @override
  String get homeApprovalsMetric => 'الموافقات';

  @override
  String get homeOverdueMetric => 'متأخر';

  @override
  String get homeCriticalMetric => 'حرج';

  @override
  String get homeTyreIssueDetected => 'تم اكتشاف مشكلة في الإطار';

  @override
  String get homeNoCriticalIssueTitle => 'لا توجد مشكلة حرجة في الإطارات';

  @override
  String get homeNoCriticalIssueMessage =>
      'لم يتم العثور على تنبيه حرج نشط للإطارات.';

  @override
  String get homeReviewAction => 'مراجعة';

  @override
  String get homeMyWork => 'عملي';

  @override
  String get homeQuickActions => 'إجراءات سريعة';

  @override
  String get homeInspectAction => 'فحص';

  @override
  String get homeAssetAction => 'الأصل';

  @override
  String get homeReportIssueAction => 'الإبلاغ عن مشكلة';

  @override
  String get homeOpenAction => 'فتح';

  @override
  String get homeNoUrgentWorkTitle => 'لا يوجد عمل عاجل';

  @override
  String get homeNoUrgentWorkMessage =>
      'لا توجد مهمة متأخرة أو عالية الأولوية مسندة.';

  @override
  String get homeMoreAction => 'المزيد';

  @override
  String get homeAlertsAction => 'التنبيهات';

  @override
  String get homeMenuTooltip => 'فتح الخدمات';

  @override
  String get homeMenuButton => 'القائمة';

  @override
  String get homeServicesTitle => 'جميع الخدمات';

  @override
  String get homeServicesSearchHint => 'ابحث في الخدمات';

  @override
  String get homeServicesClearSearch => 'مسح البحث';

  @override
  String get homeServicesEmpty => 'لا توجد خدمات مطابقة';

  @override
  String get homeServicesSectionField => 'العمل الميداني';

  @override
  String get homeServicesSectionFleet => 'الأسطول';

  @override
  String get homeServicesSectionMaintenance => 'الصيانة والورشة';

  @override
  String get homeServicesSectionManagement => 'الإدارة';

  @override
  String get homeServicesSectionApprovals => 'الموافقات';

  @override
  String get homeNotificationsTooltip => 'فتح تنبيهات الإطارات';

  @override
  String get homeSiteSelectorTooltip => 'عرض الموقع الحالي';

  @override
  String get homeReportIssueSheetTitle => 'الإبلاغ عن مشكلة';

  @override
  String get homeReportAccidentAction => 'الإبلاغ عن حادث';

  @override
  String get homeFieldSectionHeading => 'الميدان';

  @override
  String get homeFleetSectionHeading => 'الأسطول';

  @override
  String get homeMaintenanceSectionHeading => 'الصيانة';

  @override
  String get homeSyncStatLabel => 'بانتظار المزامنة';

  @override
  String get homeSiteStatLabel => 'الموقع';

  @override
  String get homeSiteStatUnavailable => 'لا يوجد موقع مسجل';

  @override
  String get homeSiteAllSites => 'جميع المواقع';

  @override
  String get homeAccessLoadFailedTitle => 'تعذر تحميل صلاحيات الوصول الخاصة بك';

  @override
  String get homeAccessLoadFailedBody =>
      'قد تبقى بعض الأقسام مخفية حتى يتم التحميل. اضغط لإعادة المحاولة.';

  @override
  String get homeFleetSizeStatLabel => 'حجم الأسطول';

  @override
  String get homeStatLoadingCaption => 'جارٍ التحقق';

  @override
  String get homeStatUnavailableCaption => 'تعذر التحقق';

  @override
  String get homeRoleCopyCatalog =>
      'meterTitle=سجّل عداد اليوم~meterNotLogged=لم يُسجَّل اليوم~meterLogged=سُجّل %time%~problemTitle=أبلغ عن مشكلة أو عطل~problemHint=أخبر الورشة بما هو معطّل~exceptionsTitle=استثناءات اليوم~offRoad=خارج الخدمة~openAccidents=حوادث مفتوحة~maintenanceOverdue=صيانة متأخرة~tyresAttention=إطارات تحتاج انتباهاً~handoverTitle=تسليمات بانتظار توقيعك~reportAccident=أبلغ عن حادث~approvalsTitle=موافقات بانتظارك~approvalsSplit=%a% فحوصات • %b% قوائم تحقق~issueTitle=أبلغ عن مشكلة~issueHint=شيء معطّل أو غير آمن~teamTitle=الفريق الآن~working=يعمل~waiting=ينتظر~free=متاح~teamNote=متاح يعني سجّل الحضور ولا يعمل. لا يمكن حساب الغياب: لا يوجد سجل حضور.~assignTitle=إسناد الأعمال~assignHint=%count% بطاقات عمل مفتوحة بدون مسؤول~assignGap=يفتح قائمة بطاقات العمل. الإسناد من الهاتف غير متاح بعد.~myJobsTitle=أعمالي~myJobsCount=%count% مفتوحة~myJobsNone=لا توجد أعمال مفتوحة~plantTitle=فحوصات المحطة اليوم~sheetsDue=%count% نماذج مستحقة~allDone=تم كل شيء اليوم~dailyTitle=الفحص اليومي للورشة~dueToday=مستحق اليوم~signTitle=موافقات للتوقيع~signHint=%count% بانتظار توقيعك~tyresDueTitle=إطارات مستحقة للاستبدال~myVehicle=مركبتي~noVehicle=لم يُسجَّل عداد بعد~wash=سجّل غسيلاً~washDays=آخر غسيل قبل %count% أيام~washToday=غُسلت اليوم~washNever=لا يوجد غسيل مسجّل~dailyChecklist=قائمة التحقق اليومية~charges=مخالفاتي ورسومي~chargesHint=المخالفات والرسوم وتوقيعاتك~summary=الملخص اليومي والتقارير~alerts=التنبيهات~plan=خطة اليوم~planOpen=%count% مفتوحة اليوم~repair=طلب إصلاح~meter=سجل العداد~inspectionsDue=فحوصات مستحقة اليوم~checklistsToSign=قوائم تحقق للتوقيع~waitingParts=بانتظار قطع الغيار~blocked=متوقف أكثر من 30 دقيقة~requestParts=اطلب قطع غيار~recent=الفحوصات الأخيرة~reorder=مخزون لإعادة الطلب~sync=بانتظار المزامنة~more=المزيد~open=افتح';

  @override
  String get homeNoQuickActionsMessage =>
      'لا يتوفر لك شيء هنا بعد. تواصل مع المسؤول إذا احتجت إلى الوصول إلى إحدى الميزات.';

  @override
  String get workOrdersNavTitle => 'أوامر العمل';

  @override
  String workOrdersActiveCount(int count) {
    return '$count نشطة';
  }

  @override
  String get workOrdersFilterActive => 'نشطة';

  @override
  String get workOrdersFilterAll => 'الكل';

  @override
  String get workOrdersEmptyTitle => 'لا توجد أوامر عمل';

  @override
  String get workOrdersEmptyMessage =>
      'ستظهر هنا أوامر العمل المسجّلة لهذا الأسطول.';

  @override
  String get workOrdersLoadErrorMessage => 'تعذّر تحميل أوامر العمل الآن.';

  @override
  String get workOrdersStatusOpenFallback => 'مفتوح';

  @override
  String get workOrdersWorkTypeFallback => 'عمل عام';

  @override
  String get workOrderNewTitle => 'أمر عمل جديد';

  @override
  String get workOrderAssetLabel => 'الأصل';

  @override
  String get workOrderAssetHint => 'مثال: TM514';

  @override
  String get workOrderAssetRequiredMessage => 'أدخل الأصل قبل الحفظ.';

  @override
  String get workOrderWorkTypeLabel => 'نوع العمل';

  @override
  String get workOrderPriorityLabel => 'الأولوية';

  @override
  String get workOrderDescriptionLabel => 'التفاصيل';

  @override
  String get workOrderDescriptionHint => 'أي شيء يستحق التسجيل';

  @override
  String get workOrderCreateAction => 'إنشاء أمر عمل';

  @override
  String get workOrderSavedMessage =>
      'تم تسجيل أمر العمل. ستتم مزامنته تلقائيًا.';

  @override
  String get workOrderSaveFailedMessage => 'تعذّر الحفظ. حاول مرة أخرى.';

  @override
  String get workOrderWorkspaceLoadingMessage =>
      'لا يزال يتم تحميل مساحة عملك. حاول مرة أخرى بعد قليل.';

  @override
  String get workOrderWorkTypeTyreChange => 'تغيير الإطار';

  @override
  String get workOrderWorkTypeRepair => 'إصلاح';

  @override
  String get workOrderWorkTypeRotation => 'تدوير';

  @override
  String get workOrderWorkTypeAlignment => 'ضبط الزوايا';

  @override
  String get workOrderWorkTypeInspection => 'فحص';

  @override
  String get workOrderWorkTypeOther => 'أخرى';

  @override
  String get workOrderPriorityLow => 'منخفضة';

  @override
  String get workOrderPriorityMedium => 'متوسطة';

  @override
  String get workOrderPriorityHigh => 'عالية';

  @override
  String get workOrderPriorityCritical => 'حرجة';

  @override
  String get workOrderAdvanceToInProgress => 'قيد التنفيذ';

  @override
  String get workOrderAdvanceToCompleted => 'مكتمل';

  @override
  String get workOrderMarkComplete => 'تحديد كمكتمل';

  @override
  String get workOrderStatusQueuedMessage =>
      'تم حفظ تحديث الحالة. ستتم مزامنته تلقائيًا.';

  @override
  String get workOrderDetailTitle => 'أمر العمل';

  @override
  String get workOrderNotFoundTitle => 'أمر العمل غير موجود';

  @override
  String get workOrderNotFoundMessage =>
      'تعذّر العثور على أمر العمل هذا، أو لم يعد لديك صلاحية الوصول إليه.';

  @override
  String get workOrderLoadErrorMessage => 'تعذّر تحميل أمر العمل هذا الآن.';

  @override
  String get workOrderFieldWorkOrderNo => 'رقم أمر العمل';

  @override
  String get workOrderFieldWorkType => 'نوع العمل';

  @override
  String get workOrderFieldSite => 'الموقع';

  @override
  String get workOrderFieldCountry => 'الدولة';

  @override
  String get workOrderFieldOpened => 'تاريخ الفتح';

  @override
  String get workOrderFieldStarted => 'تاريخ البدء';

  @override
  String get workOrderFieldCompleted => 'تاريخ الاكتمال';

  @override
  String get workOrderFieldDescription => 'الوصف';

  @override
  String get tyreReplaceNavTitle => 'تبديل الإطار';

  @override
  String get tyreReplaceWorkspaceLoadingMessage =>
      'لا تزال بيانات مساحة العمل قيد التحميل. يرجى المحاولة مرة أخرى بعد لحظات.';

  @override
  String get tyreReplaceAssetLabel => 'الأصل';

  @override
  String get tyreReplaceAssetHint => 'اكتب رقم الأصل أو امسحه ضوئيًا';

  @override
  String tyreReplaceMasterFleetNumber(String fleetNo) {
    return 'الأسطول $fleetNo';
  }

  @override
  String get tyreReplaceSiteLabel => 'الموقع';

  @override
  String get tyreReplaceSiteHint => 'أين تم تبديل الإطار';

  @override
  String get tyreReplaceSiteHelp =>
      'يتم تعبئته تلقائيًا من سجل الأسطول. غيّره إذا تم هذا التبديل في موقع مختلف.';

  @override
  String get tyreReplacePositionLabel => 'الموضع';

  @override
  String get tyreReplacePositionHint =>
      'اضغط على موضع لهذه المركبة، أو اكتب موضعك الخاص أدناه.';

  @override
  String get tyreReplacePositionInputLabel => 'رمز الموضع';

  @override
  String get tyreReplaceBrandLabel => 'العلامة التجارية';

  @override
  String get tyreReplaceBrandHint => 'اختياري';

  @override
  String get tyreReplaceSizeLabel => 'المقاس';

  @override
  String get tyreReplaceSizeHint => 'مثال: 315/80R22.5';

  @override
  String get tyreReplaceSerialLabel => 'الرقم التسلسلي';

  @override
  String get tyreReplaceSerialHint => 'اختياري';

  @override
  String get tyreReplaceCostLabel => 'التكلفة';

  @override
  String get tyreReplaceCostHint => 'اختياري';

  @override
  String get tyreReplaceOdometerLabel => 'عداد المسافات (كم)';

  @override
  String get tyreReplaceOdometerHint => 'اختياري';

  @override
  String get tyreReplaceTreadLabel => 'عمق النقش (مم)';

  @override
  String get tyreReplaceTreadHint => 'اختياري';

  @override
  String get tyreReplaceReasonLabel => 'سبب الإزالة';

  @override
  String get tyreReplaceReasonHint => 'اختياري - سبب إزالة الإطار القديم';

  @override
  String get tyreReplacePhotosLabel => 'الصور';

  @override
  String get tyreReplaceAddPhoto => 'إضافة صورة';

  @override
  String get tyreReplacePhotoCamera => 'الكاميرا';

  @override
  String get tyreReplacePhotoGallery => 'المعرض';

  @override
  String get tyreReplaceSaveAction => 'حفظ تبديل الإطار';

  @override
  String get tyreReplaceAssetRequiredTitle => 'الأصل مطلوب';

  @override
  String get tyreReplaceAssetRequiredMessage => 'أدخل الأصل قبل الحفظ.';

  @override
  String get tyreReplacePositionRequiredTitle => 'الموضع مطلوب';

  @override
  String get tyreReplacePositionRequiredMessage =>
      'اختر أو اكتب موضعًا قبل الحفظ.';

  @override
  String get tyreReplaceSavedTitle => 'تم حفظ تبديل الإطار';

  @override
  String get tyreReplaceSavedMessage => 'ستتم مزامنته تلقائيًا.';

  @override
  String get tyreReplaceAddAnotherAction => 'إضافة آخر';

  @override
  String get tyreReplaceDoneAction => 'تم';

  @override
  String get tyreReplaceSaveFailedTitle => 'تعذّر حفظ تبديل الإطار';

  @override
  String get tyreReplaceTryAgainFallback => 'حدث خطأ ما. حاول مرة أخرى.';

  @override
  String get tyreDiagramModeLayout => 'عرض التخطيط';

  @override
  String get tyreDiagramModeList => 'عرض القائمة';

  @override
  String get tyreDiagramStatTotal => 'إجمالي الإطارات';

  @override
  String get tyreDiagramStatOk => 'جيد';

  @override
  String get tyreDiagramStatMonitor => 'مراقبة';

  @override
  String get tyreDiagramStatCritical => 'حرج';

  @override
  String tyreDiagramStatUnrecordedCaption(int count) {
    return '$count لم يُسجَّل بعد';
  }

  @override
  String tyreDiagramListPressureValue(String value) {
    return '$value رطل/بوصة²';
  }

  @override
  String tyreDiagramListTreadValue(String value) {
    return '$value مم';
  }

  @override
  String get tyreDiagramListNotRecorded => 'لم يُسجَّل';

  @override
  String get tyreDiagramListEmptyTitle => 'لم يتم تسجيل أي شيء بعد';

  @override
  String get tyreDiagramListEmptyMessage =>
      'بدّل إلى عرض التخطيط واضغط على إطار لتسجيل حالته.';

  @override
  String get tyreDetailTitle => 'تفاصيل الإطار';

  @override
  String get tyreDetailStatTread => 'عمق النقش';

  @override
  String get tyreDetailStatPressure => 'الضغط';

  @override
  String get tyreDetailStatTemperature => 'درجة الحرارة';

  @override
  String get tyreDetailFieldNotRecorded => 'لم يُسجَّل';

  @override
  String get tyreDetailNotRecordedCaption => 'لم يُسجَّل في هذا الفحص';

  @override
  String get tyreDetailSectionOverview => 'نظرة عامة';

  @override
  String get tyreDetailSectionAdditionalInfo => 'معلومات إضافية';

  @override
  String get tyreDetailBrandLabel => 'العلامة التجارية / النقش';

  @override
  String get tyreDetailSizeLabel => 'المقاس';

  @override
  String get tyreDetailInstalledKmLabel => 'تم التركيب عند';

  @override
  String get tyreDetailRunningKmLabel => 'المسافة المقطوعة';

  @override
  String get tyreDetailAssetLabel => 'الأصل';

  @override
  String get tyreDetailSiteLabel => 'الموقع';

  @override
  String get tyreDetailTakeActionButton => 'اتخاذ إجراء';

  @override
  String get tyreDetailAddDetailsButton => 'إضافة التفاصيل';

  @override
  String get tyreDetailEditDetailsButton => 'تعديل التفاصيل';

  @override
  String get tyreDetailRemainingKmLabel => 'العمر المتبقي';

  @override
  String get tyreDetailRemainingKmCaption => 'تقدير عمر الأسطول';

  @override
  String get tyreDetailRemainingKmUnavailable => 'لا يتوفر تقدير مقاس للعمر';

  @override
  String get tyreDetailNoEvidenceMessage =>
      'لم يسجل أحد أي شيء لهذا الإطار بعد.';

  @override
  String get takeActionTitle => 'اتخاذ إجراء';

  @override
  String get takeActionReplaceTyre => 'استبدال الإطار';

  @override
  String get takeActionReplaceTyreSubtitle =>
      'سجّل الإطار الجديد المركّب على هذا الإطار';

  @override
  String get takeActionReportDefect => 'إصلاح (ثقب / تلف)';

  @override
  String get takeActionReportDefectSubtitle => 'افتح أمر إصلاح لهذا الإطار';

  @override
  String get takeActionAdjustReading => 'تعديل القراءة';

  @override
  String get takeActionAdjustReadingSubtitle =>
      'تحديث الضغط أو عمق النقش أو الحالة';

  @override
  String get takeActionAdjustReadingUnavailableCaption =>
      'متاح فقط أثناء تعبئة هذا الفحص';

  @override
  String get takeActionRotateTyre => 'تدوير الإطار';

  @override
  String get takeActionRemoveTyre => 'إزالة الإطار';

  @override
  String get takeActionSendToRetread => 'إرسال لإعادة التلبيس';

  @override
  String get takeActionMarkAsSpare => 'وضع علامة كإطار احتياطي';

  @override
  String get takeActionComingSoonCaption => 'غير متاح في هذا الإصدار بعد';

  @override
  String get reportDefectTitle => 'الإبلاغ عن عطل';

  @override
  String get reportDefectTitleFieldLabel => 'العنوان';

  @override
  String get reportDefectTitleFieldHint => 'مثال: ثقب في الإطار الخلفي الخارجي';

  @override
  String get reportDefectDescriptionLabel => 'الوصف';

  @override
  String get reportDefectDescriptionHint => 'ما الخلل في هذا الإطار؟';

  @override
  String get reportDefectDamageReasonLabel => 'سبب التلف';

  @override
  String get reportDefectDamageReasonHint => 'اختياري';

  @override
  String get reportDefectPriorityLabel => 'الأولوية';

  @override
  String get reportDefectSubmitAction => 'إرسال طلب الإصلاح';

  @override
  String get reportDefectTitleRequiredTitle => 'العنوان مطلوب';

  @override
  String get reportDefectTitleRequiredMessage =>
      'أضف عنوانًا قصيرًا قبل الحفظ.';

  @override
  String get reportDefectSavedTitle => 'تم حفظ طلب الإصلاح';

  @override
  String get reportDefectSavedMessage => 'سيتم مزامنته تلقائيًا.';

  @override
  String get reportDefectSaveFailedTitle => 'تعذر حفظ طلب الإصلاح';

  @override
  String get damageReasonPuncture => 'ثقب';

  @override
  String get damageReasonSidewall => 'تلف الجانب';

  @override
  String get damageReasonTreadWear => 'تآكل النقش';

  @override
  String get damageReasonBlowout => 'انفجار';

  @override
  String get damageReasonImpact => 'تلف نتيجة اصطدام';

  @override
  String get damageReasonOther => 'أخرى';

  @override
  String get globalSearchTitle => 'بحث';

  @override
  String get globalSearchSubtitle => 'ابحث عن أصل أو إطار أو أمر عمل أو تفتيش';

  @override
  String get globalSearchPlaceholder =>
      'الأصل، رقم اللوحة، الشاسيه، رقم الأسطول، الرقم التسلسلي، أمر العمل...';

  @override
  String get globalSearchHelp =>
      'يطابق رقم الأصل أو رقم اللوحة أو رقم الشاسيه أو رقم الأسطول أو الرقم التسلسلي للإطار أو رقم أمر العمل أو مرجع التفتيش.';

  @override
  String get globalSearchSearching => 'جارٍ البحث...';

  @override
  String get globalSearchIdleTitle => 'ابحث في جميع أنحاء أسطولك';

  @override
  String get globalSearchIdleMessage =>
      'اكتب رقم الأصل أو رقم اللوحة أو رقم الشاسيه أو رقم الأسطول أو الرقم التسلسلي للإطار أو رقم أمر العمل أو مرجع التفتيش للبحث في كل شيء دفعة واحدة.';

  @override
  String get globalSearchEmptyTitle => 'لم يُعثر على نتائج مطابقة';

  @override
  String get globalSearchEmptyMessage =>
      'لم يتطابق هذا المصطلح مع أي أصل أو إطار أو أمر عمل أو تفتيش. تحقق من الإملاء وحاول مجدداً.';

  @override
  String get globalSearchRecentSectionTitle => 'عمليات البحث الأخيرة';

  @override
  String globalSearchResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نتيجة',
      many: '$count نتيجةً',
      few: '$count نتائج',
      two: 'نتيجتان',
      one: 'نتيجة واحدة',
      zero: 'لا توجد نتائج',
    );
    return '$_temp0';
  }

  @override
  String get globalSearchSectionAssets => 'الأصول';

  @override
  String get globalSearchSectionTyres => 'الإطارات';

  @override
  String get globalSearchSectionWorkOrders => 'أوامر العمل';

  @override
  String get globalSearchSectionInspections => 'عمليات التفتيش';

  @override
  String get globalSearchSourceFailedNotice =>
      'تعذّر التحقق من بعض النتائج الآن. اسحب للتحديث أو حاول مجدداً.';

  @override
  String get loginAppSubtitle => 'تطبيق المفتش';

  @override
  String get loginTagline => 'الأسطول · الورشة · الفحوصات · الإطارات · السلامة';

  @override
  String get loginCardTitle => 'تسجيل الدخول';

  @override
  String get loginCardSubtitle =>
      'استخدم بريدك الإلكتروني أو اسم المستخدم أو رقم الموظف';

  @override
  String get loginIdentifierLabel => 'البريد الإلكتروني أو رقم الموظف';

  @override
  String get loginIdentifierPlaceholder => 'أدخل البريد أو الاسم أو الرقم';

  @override
  String get loginPasswordLabel => 'كلمة المرور';

  @override
  String get loginPasswordPlaceholder => 'أدخل كلمة المرور';

  @override
  String get loginShowPassword => 'إظهار كلمة المرور';

  @override
  String get loginHidePassword => 'إخفاء كلمة المرور';

  @override
  String get loginErrorRequired =>
      'يرجى إدخال بيانات تسجيل الدخول وكلمة المرور.';

  @override
  String loginErrorLocked(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'محاولات فاشلة كثيرة. يرجى المحاولة مرة أخرى بعد $minutes دقيقة.',
      one: 'محاولات فاشلة كثيرة. يرجى المحاولة مرة أخرى بعد دقيقة واحدة.',
    );
    return '$_temp0';
  }

  @override
  String get loginOperationsTitle => 'منصة واحدة لكل معدة PMV';

  @override
  String get loginWelcomeTitle => 'مرحبًا بعودتك';

  @override
  String get loginWelcomeSubtitle =>
      'الوصول إلى الأسطول والورشة والمهام الميدانية المعيّنة لك';

  @override
  String get loginSelectCountryTitle => 'اختر بلدك';

  @override
  String get loginSelectCountrySubtitle =>
      'اختر البلد الخاص بالعمليات المعيّنة لك.';

  @override
  String get loginChangeCountryAction => 'تغيير البلد';

  @override
  String get loginCountrySaudiArabia => 'المملكة العربية السعودية';

  @override
  String get loginCountryUnitedArabEmirates => 'الإمارات العربية المتحدة';

  @override
  String get loginCountryEgypt => 'مصر';

  @override
  String get loginCountrySelectorSemantics => 'محدد البلد';

  @override
  String loginSelectedCountrySemantics(String country) {
    return 'البلد المحدد: $country';
  }

  @override
  String get loginScopeFleetAssets => 'الأسطول والأصول';

  @override
  String get loginScopeInspectionsChecklists => 'عمليات التفتيش وقوائم التحقق';

  @override
  String get loginScopeMaintenanceWorkshop => 'الصيانة والورشة';

  @override
  String get loginSecurityCopyCatalog =>
      'secure=مساحة عمل شركة آمنة · %country%~forgot=هل نسيت كلمة المرور؟~access=تحتاج إلى صلاحية؟ تواصل مع مسؤول النظام~or=أو~biometric=استخدام بصمة الجهاز~authorized=سجّل الدخول بالحساب الذي قدمته لك شركتك~audited=يتم تدقيق النشاط~version=الإصدار %version%~biometricReason=أكد هويتك لتسجيل الدخول إلى Tyre Pulse~biometricUnavailable=بصمة الجهاز غير متاحة أو غير مسجلة.~biometricLocked=بصمة الجهاز مقفلة مؤقتًا. استخدم كلمة المرور.~biometricFailed=تعذر إكمال التحقق من الجهاز.~credentialsRequired=أدخل بريدك الإلكتروني أو رقم الموظف وكلمة المرور قبل استخدام بصمة الجهاز.~helpTitle=مساعدة تسجيل الدخول~forgotHelp=يدير مسؤول Tyre Pulse إعادة تعيين كلمات المرور. تواصل معه لاستعادة الوصول.~accessHelp=يدير مسؤول Tyre Pulse صلاحية الهاتف واعتماد الحساب.';

  @override
  String get profileNavTitle => 'حسابي';

  @override
  String get profileRoleLabel => 'الدور';

  @override
  String get profileSuperAdminBadge => 'مسؤول المنصة';

  @override
  String get accidentReportCaptureSubtitle => 'التقاط أدلة خاصة';

  @override
  String get accidentSubmitUnavailable =>
      'الإرسال غير متاح حتى يضمن مسار المزامنة المحمي رفع كل صور الأدلة الخاصة قبل سجل الحادث. تبقى الصور الملتقطة على هذا الجهاز.';

  @override
  String get accidentOverviewAppBarTitle => 'الحادث';

  @override
  String get accidentCaseAppBarTitle => 'تفاصيل الحالة';

  @override
  String get accidentViewCaseDetailsAction => 'عرض تفاصيل الحالة';

  @override
  String get accidentUpdateCaseAction => 'تحديث الحالة';

  @override
  String get accidentReportedOnLabel => 'تم الإبلاغ في';

  @override
  String get accidentProgressSection => 'التقدم';

  @override
  String get accidentDueDateLabel => 'تاريخ الاستحقاق';

  @override
  String get accidentCaseInfoSection => 'بيانات الحالة';

  @override
  String get accidentCaseAssetLabel => 'المعدة';

  @override
  String get accidentCaseLocationLabel => 'الموقع';

  @override
  String get accidentCaseReportedByLabel => 'أبلغ عنها';

  @override
  String get tasksCopyCatalog =>
      'title=عملي~today=اليوم~assignedTab=المسندة~dueToday=مستحقة اليوم~inProgress=قيد التنفيذ~completed=مكتمل~urgent=عاجل~upcoming=قادم~open=مفتوحة~emptyTitle=لا توجد مهام~emptyMessage=لا توجد أعمال تطابق هذا العرض.~loadError=تعذر تحميل أعمالي الآن.~due=الاستحقاق~assigned=مُسند إلى~unassigned=غير مُسند~normal=عادي~overdue=متأخر~details=تفاصيل المهمة~description=الوصف~site=الموقع~asset=المعدة~priority=الأولوية~status=الحالة~view=عرض~reportIssue=الإبلاغ عن مشكلة~retry=إعادة المحاولة~wfTitle=مهام الشركة~wfLoadError=تعذر تحميل الأعمال المسندة.~wfEmpty=لا توجد مهام مسندة من الشركة.~wfOffline=مهام محفوظة دون اتصال. تغيير الحالة يتطلب اتصالاً بالإنترنت.~wfSiteUnspecified=الموقع غير محدد~wfAcknowledge=تأكيد الاستلام~wfStart=بدء~wfSubmit=إرسال~wfRefresh=تحديث~wfRejected=لم يقبل الخادم هذا التحديث. ربما تغيّرت حالة المهمة أو أُغلقت. حدّث الصفحة لعرض حالتها الحالية.~wfConflict=تغيّرت هذه المهمة أو لم تعد مسندة إليك. حدّث الصفحة وأعد المحاولة.~wfDenied=غير مسموح لك بتغيير هذه المهمة.~wfNetwork=لا يوجد اتصال. لم يتم إرسال التحديث. أعد المحاولة عند توفر الاتصال.~wfS_assigned=مسندة~wfS_acknowledged=تم التأكيد~wfS_in_progress=قيد التنفيذ~wfS_blocked=متوقفة~wfS_submitted=مرسلة~wfS_verified=معتمدة~wfS_cancelled=ملغاة~wfP_low=منخفضة~wfP_normal=عادية~wfP_high=مرتفعة~wfP_critical=حرجة';

  @override
  String get alertsCopyCatalog =>
      'title=تنبيهات الإطارات~all=الكل~critical=حرج~warnings=تحذيرات~info=معلومات~flagged=تنبيهات~criticalCount=حرجة~emptyTitle=لا توجد تنبيهات نشطة~emptyFilter=لا توجد تنبيهات تطابق هذا الفلتر.~loadError=تعذر تحميل التنبيهات. اسحب للأسفل لإعادة المحاولة.~unknownAsset=معدة غير معروفة~pressureLow=ضغط الإطار منخفض~treadLow=عمق النقشة منخفض~position=الموضع~serial=الرقم التسلسلي~tread=عمق النقشة~retry=إعادة المحاولة~acknowledge=إقرار~ackTitle=الإقرار بالتنبيه~ackBody=هل تريد تعليم هذا التنبيه كمراجَع؟ ستتم إزالته من القائمة.~ackFailed=تعذّر الإقرار. يرجى المحاولة مرة أخرى.~cancel=إلغاء';

  @override
  String get alertsEmptyMessage =>
      'ستظهر هنا تنبيهات ضغط الإطارات وعمق النقش فور إصدارها.';

  @override
  String get notificationInboxCopyCatalog =>
      'title=الإشعارات~markAll=تعيين الكل كمقروء~fallbackTitle=إشعار~emptyTitle=اطلعت على كل المستجدات~emptyBody=ستظهر هنا المهام والموافقات والتحديثات التشغيلية.~loadFailed=تعذر تحميل الإشعارات. اسحب للأسفل لإعادة المحاولة.~markFailed=تعذر تعيين هذا الإشعار كمقروء.~markAllFailed=تعذر تعيين جميع الإشعارات كمقروءة.~justNow=الآن~minutesAgo=قبل %count% د~hoursAgo=قبل %count% س~daysAgo=قبل %count% ي~messageUnavailable=هذه الرسالة لم تعد متاحة أو لم تُرسل إلى حسابك.';

  @override
  String get reportIssueCopyCatalog =>
      'title=الإبلاغ عن مشكلة~problem=ما الخطأ؟~problemHint=صف المشكلة باختصار~priority=الأولوية~low=منخفضة~medium=متوسطة~high=عالية~critical=حرجة~site=الموقع~siteHint=مكان اكتشاف المشكلة~asset=المعدة~assetHint=رقم المعدة~due=الاستحقاق خلال~noDate=بدون تاريخ~threeDays=3 أيام~oneWeek=أسبوع~twoWeeks=أسبوعان~details=الوصف~detailsHint=أضف الأعراض والموقع الدقيق وأي إجراء فوري~photos=الأدلة~optional=(اختياري)~addPhoto=إضافة صورة~camera=الكاميرا~gallery=من المعرض~photoFailed=تعذرت إضافة الصورة.~submit=إرسال المشكلة~titleRequired=أدخل وصف الخطأ قبل الحفظ.~workspaceUnavailable=لا تزال مساحة العمل قيد التحميل. حاول بعد قليل.~savedTitle=تم حفظ المشكلة~savedBody=أضيفت المشكلة إلى عملي وستتم مزامنتها تلقائياً.~stay=البقاء هنا~viewTasks=عرض عملي~saveFailed=تعذر حفظ المشكلة. حاول مرة أخرى.~category=فئة المشكلة~mechanical=ميكانيكية~electrical=كهربائية~hydraulic=هيدروليك~tyre=إطار~body=الهيكل~washing=غسيل~safety=سلامة~other=أخرى~operation=هل يمكن تشغيل المعدة بأمان؟~yes=نعم~restricted=مقيد~no=لا~restriction=قيود التشغيل~saveDraft=حفظ المسودة~draftSaved=تم حفظ المسودة~createWorkOrder=إنشاء أمر عمل بعد مراجعة المشرف~notifyTeam=سيتم إخطار مشرف الأسطول وفريق الورشة';

  @override
  String get rcaCopyCatalog =>
      'title=تحليل السبب الجذري~records=سجلات~newRecord=تحليل جديد~none=لا توجد سجلات تحليل~noneBody=ستظهر هنا سجلات تحليل السبب الجذري المكتملة.~unknown=معدة غير معروفة~asset=المعدة~serial=الرقم التسلسلي للإطار~brand=العلامة التجارية~site=الموقع~km=الكيلومترات عند العطل~factors=العوامل المساهمة~rootCause=السبب الجذري~photos=صور الأدلة~photo=صورة~addPhoto=إضافة صورة~camera=الكاميرا~gallery=المعرض~photoFailed=تعذرت إضافة الصورة.~save=حفظ التحليل~missingCause=أدخل السبب الجذري قبل الحفظ.~invalidKm=أدخل قراءة كيلومترات صحيحة.~loadFailed=تعذر تحميل سجلات التحليل.~saveFailed=تعذر حفظ التحليل. حاول مرة أخرى.';

  @override
  String get pmCopyCatalog =>
      'title=مركز التحكم بالصيانة~subtitle=تحكم في عبء أعمال الصيانة اليوم~createWorkOrder=إنشاء أمر عمل~pmDue=الصيانة الوقائية المستحقة~priorityQueue=قائمة الأعمال ذات الأولوية~viewAll=عرض الكل~allWorkOrders=عرض جميع أوامر العمل~quickAccess=وصول سريع~workOrders=أوامر العمل~workOrdersHint=إنشاء وإدارة~pmSchedule=جدول الصيانة~pmScheduleHint=تخطيط ومتابعة الصيانة~inspections=الفحوصات~inspectionsHint=فحص وإبلاغ~parts=قطع الغيار~partsHint=المخزون والطلبات~tyres=الإطارات~tyresHint=السجلات والتدوير والاستبدال~overdue=متأخرة~dueSoon=مستحقة قريباً~active=الخطط النشطة~due=المستحقة الآن~all=كل الخطط~empty=لا توجد خطط صيانة~emptyDue=لا توجد صيانة وقائية مستحقة خلال 14 يوماً القادمة.~emptyAll=لا توجد خطط صيانة وقائية نشطة.~plan=خطة الصيانة~daysOverdue=يوم تأخير~daysLeft=يوم متبقٍ~noDate=لا يوجد تاريخ استحقاق~record=تسجيل الخدمة~meter=قراءة العداد~performedBy=نفذها~workshop=الورشة~partsCost=تكلفة القطع~labourCost=تكلفة العمالة~outcome=النتيجة~findings=الملاحظات~completed=مكتملة~partial=مكتملة جزئياً~deferred=مؤجلة~failed=غير مكتملة~save=حفظ الخدمة~invalidNumber=أدخل قيماً رقمية صحيحة.~loadFailed=تعذر تحميل خطط الصيانة.~saveFailed=تعذر حفظ سجل الخدمة. حاول مرة أخرى.~openBreakdowns=الأعطال المفتوحة~activeWorkOrders=أوامر العمل النشطة~breakdown=عطل~workOrder=أمر عمل~dueToday=مستحق اليوم~since=منذ~opened=فُتح~queueEmpty=لا يوجد ما يحتاج إلى متابعة~woLoadFailed=تعذر تحميل أوامر العمل المفتوحة.~retry=إعادة المحاولة~countFailed=تعذر تحميل هذا العدد. اضغط لإعادة المحاولة.~saveMeterBelow=قراءة العداد أقل من آخر قراءة مسجلة. راجعها وحاول مرة أخرى.~saveNotAllowed=لا يمكن لحسابك تسجيل صيانة على هذه الخطة (يلزم دور مسؤول أو مدير أو مدير عام في مساحة عمل الخطة).';

  @override
  String get stockCountCopyCatalog =>
      'title=جرد المخزون~items=الأصناف~reorder=تحتاج طلباً~notToday=لم تجرد~search=بحث بالوصف أو الموقع~all=الكل~low=مخزون منخفض~stale=لم يجرد اليوم~empty=لا توجد أصناف~emptyBody=لا توجد سجلات مخزون تطابق المرشحات.~count=جرد~stockItem=صنف مخزون~physicalCount=الكمية الفعلية~reason=السبب (اختياري)~cancel=إلغاء~save=حفظ الجرد~invalid=أدخل كمية صفر أو أكثر.~offlineSaved=حفظ الجرد دون اتصال ووضع في قائمة المزامنة.~saveFailed=تعذر حفظ جرد المخزون.~loadFailed=تعذر تحميل سجلات المخزون.~Critical=حرج~Low=منخفض~OK=جيد~onHand=متوفر~add=إضافة مخزون~addTitle=إضافة مخزون~size=مقاس الإطار~description=الوصف (اختياري)~site=الموقع~quantity=الكمية~minLevel=الحد الأدنى~criticalLevel=الحد الحرج~sizeRequired=أدخل مقاس الإطار لهذا المخزون.~siteRequired=أدخل الموقع لهذا المخزون.~addFailed=تعذّرت إضافة المخزون. يرجى المحاولة مرة أخرى.~increase=زيادة~decrease=إنقاص~myCounts=عمليات الجرد الخاصة بي~transfers=التحويلات~needsApproval=فرق الجرد يحتاج إلى موافقة. استخدم الجرد لتسجيل ما على الرف؛ ويقوم المعتمِد بترحيل التغيير.~countNote=يُسجَّل جردك للمراجعة. لا يتغير رصيد المخزون إلا عندما يرحّل المعتمِد الفرق.~countRecorded=تم تسجيل الجرد للمراجعة.~countSavedOnPhone=تم حفظ الجرد على هذا الهاتف. سيُرسل عند عودة الاتصال.~countNoPlace=لا يحتوي بند المخزون هذا على مخزن أو دولة، لذا لا يمكن تسجيل الجرد.~countNeedsConnection=أول جرد في هذا المخزن يحتاج إلى اتصال لفتح جلسة جرد.~countRefused=لم يُقبل الجرد:~matches=مطابق~notMatch=غير مطابق~matchesRecorded=تم التسجيل: الرف مطابق للنظام.~matchesSavedOnPhone=تم الحفظ على هذا الهاتف: الرف مطابق للنظام. سيُرسل عند عودة الاتصال.~genuineQuestion=هل القطعة أصلية؟~genuine=أصلية~notGenuine=غير أصلية~genuineNote=ملاحظة عن القطعة (اختياري)~countedToday=تم الجرد اليوم~bin=الموقع~code=الرمز~offlineShowingLast=غير متصل - تُعرض آخر بيانات محمّلة~refreshFailedShowingLast=تعذّر التحديث - تُعرض آخر بيانات محمّلة~movementsOffline=لا يمكن تحميل الحركات دون اتصال. ستظهر عند عودة الاتصال.~refreshing=جارٍ التحديث~aftermarket=بديلة~unchecked=لم يتم التحقق~countedItem=تم الجرد:~undo=تراجع~countUndone=أُزيل الجرد. لم يُرسل شيء.~undoTooLate=أُرسل بالفعل، لذا يبقى للمراجعة.~markMatches=تسجيل كمطابق~searchCodes=ابحث بالصنف أو مقاس الإطار أو الرقم التسلسلي أو الباركود~clearSearch=مسح البحث~scanCode=امسح باركود أو رقما تسلسليا~lookingUpCode=جار البحث في الأرقام التسلسلية والباركود...~codeLookupOffline=البحث بالرقم التسلسلي والباركود يحتاج إلى اتصال. تظهر المطابقات النصية فقط.~noCodeMatch=لا يوجد سطر مخزون يطابق هذا البحث أو المقاس أو الرقم التسلسلي أو الباركود.~addNote=يُسجَّل المخزون الجديد للموافقة. لا يتغير رصيد المخزون إلا بعد أن يحدد المراجع الصنف ويرحّل المعتمِد الكمية.~addRecorded=تم التسجيل للموافقة. يحدد المراجع الصنف، ثم يرحّل المعتمِد الكمية إلى المخزون.~addSavedOnPhone=تم الحفظ على هذا الهاتف للموافقة. يتم الإرسال عند عودة الاتصال.~addNoCountry=اختر دولة واحدة قبل إضافة المخزون؛ فكل مخزن يتبع دولة واحدة.~addRefused=لم يتم قبول بند المخزون الجديد:';

  @override
  String get storeItemCopyCatalog =>
      'title=صنف المخزن~addPhoto=إضافة صورة~camera=التقاط صورة~gallery=اختيار من الصور~noPhoto=لا توجد صورة بعد~photoAdded=أُضيفت الصورة. يمكن لكل من في الشركة رؤيتها.~photoNeedsConnection=يلزم اتصال. لم تُحفظ الصورة؛ حاول مرة أخرى عند الاتصال.~photoFailed=تعذّرت إضافة الصورة.~photoUnavailable=تعذّر تحميل الصورة~companySku=رمز الشركة~itemCode=رمز النظام~brand=العلامة التجارية~noBrand=لا توجد علامة تجارية مسجلة~category=الفئة~pendingApproval=بانتظار الموافقة~verified=موثّق~notLinked=غير موجود في كتالوج الشركة بعد~notLinkedBody=تُشارك أرقام القطع والباركود والصور عبر كتالوج الشركة. اقترح هذا الصنف وسيقوم مراجع بربطه.~propose=اقتراح للكتالوج~proposeTitle=اقتراح لكتالوج الشركة~proposeSent=أُرسل للمراجعة. سيضيفه مراجع إلى الكتالوج ويربط هذا الصنف.~description=الوصف~whereItIs=مكان وجوده~bin=الموقع~noBin=لا يوجد موقع مسجل~total=الإجمالي~reserved=محجوز~available=متاح~onHand=المتوفر~condition=الحالة~partNumbers=أرقام القطع~noPartNumbers=لا توجد أرقام قطع بعد~addPartNumber=إضافة رقم قطعة~partNumber=رقم القطعة~manufacturer=الشركة المصنعة (اختياري)~partNumberSent=أُرسل رقم القطعة للموافقة. بعد الموافقة يراه كل من في الشركة.~barcodes=الباركود والأرقام الأخرى~noBarcodes=لا يوجد باركود بعد~addBarcode=إضافة باركود~barcode=الباركود أو الرقم~numberType=النوع~typeBarcode=باركود~typeOem=رقم قطعة المصنع الأصلي~typeAlternative=رقم آخر~scan=مسح~barcodeSent=أُرسل للموافقة. يُضاف بعد موافقة المراجع.~setBrand=تصحيح العلامة التجارية~brandSent=أُرسل تغيير العلامة التجارية للموافقة.~reason=السبب~reasonRequired=اكتب سبباً قصيراً (3 أحرف على الأقل).~searchBrand=بحث في العلامات التجارية~newBrand=إضافة علامة تجارية جديدة~newBrandName=اسم العلامة التجارية الجديدة~brandRequired=اختر أو اكتب علامة تجارية.~partNumberRequired=اكتب رقم القطعة.~valueRequired=اكتب الرقم.~descriptionRequired=اكتب وصفاً.~send=إرسال~cancel=إلغاء~needsConnection=يلزم اتصال. لم يُرسل شيء؛ حاول مرة أخرى عند الاتصال.~failed=لم يُرسل:~moveBin=نقل إلى موقع آخر~pendingChanges=بانتظار الموافقة~recent=آخر الحركات~loadFailed=تعذّر تحميل هذا الصنف.~brandsFailed=تعذّر تحميل قائمة العلامات التجارية. لا يزال بإمكانك كتابة علامة جديدة.~defaultReason=أُضيف من المخزن~unit=الوحدة~levelsReceive=المستويات واستلام المخزون~incoming=قيد الطلب وفي الطريق~incomingNone=لا شيء قيد الطلب أو في الطريق.~incomingOffline=لا يوجد اتصال. تظهر الطلبات والتحويلات عند عودة الاتصال.~incomingFailed=تعذر تحميل الطلبات والتحويلات.~retry=إعادة المحاولة~onOrder=قيد الطلب~onTheWay=في الطريق~nextArrival=الوصول المتوقع التالي~ordered=تاريخ الطلب~expected=متوقع~overdue=متأخر~noExpectedDate=لا يوجد تاريخ متوقع مسجل~dispatched=تاريخ الإرسال~noExpectedArrival=لا يوجد موعد وصول متوقع مسجل~fromTo=من %a إلى %b~fitsVehicle=تناسب المركبة~neededAt=مطلوبة في';

  @override
  String get calendarCopyCatalog =>
      'title=خطة العمل الميدانية اليوم~scheduled=مجدولة~overdue=متأخرة~today=مستحقة اليوم~week=هذا الأسبوع~later=لاحقاً~inspection=فحص~maintenance=صيانة~task=إجراء تصحيحي~empty=لا توجد أعمال مجدولة~emptyBody=ستظهر هنا الفحوصات والصيانة والإجراءات التصحيحية القادمة.~loadFailed=تعذر تحميل الجدول.';

  @override
  String get managementCopyCatalog =>
      'overviewTitle=نظرة عامة على الأسطول~analyticsTitle=تحليلات الأسطول~reportsTitle=التقرير المالي~reportsSubtitle=ملخص مباشر للتكلفة والأداء~teamTitle=الفريق~last=آخر~days=يوم~days30=30 يوماً~days90=90 يوماً~year1=سنة~allSites=كل المواقع~tyres=الإطارات~vehicles=المركبات~critical=حرجة~openActions=إجراءات مفتوحة~highRisk=مخاطر عالية~inspections30=الفحوصات (آخر 30 يومًا)~tyreSpend=تكلفة الإطارات~risk=توزيع المخاطر~sites=أعلى المواقع~brands=أعلى العلامات~analyticsFailed=تعذر تحميل التحليلات.~reportsFailed=تعذر تحميل بيانات التقرير.~reportUnavailable=التقرير المباشر غير متاح~reportUnavailableBody=لقطة الخادم الموثوقة غير متاحة. لم يتم اختلاق أي أرقام.~retry=إعادة المحاولة~generated=تم الإنشاء~costPerformance=التكلفة والأداء~fleet=الأسطول~tyre_spend=تكلفة الإطارات~accidents=الحوادث~open_accidents=الحوادث المفتوحة~claims_claimed=المطالبات المقدمة~claims_recovered=المطالبات المستردة~inspections=الفحوصات~work_orders_open=أوامر العمل المفتوحة~tyre_cost=تكلفة الإطارات~maintenance_cost=تكلفة الصيانة~total_cost=إجمالي التكلفة~km=الكيلومترات~engine_hours=ساعات التشغيل~m3=الإنتاج م3~cost_per_km=التكلفة لكل كم~cost_per_hour=التكلفة لكل ساعة~cost_per_m3=التكلفة لكل م3~tyre_cpk=تكلفة الإطار لكل كم~severity=شدة الحوادث~accidents_by_site=الحوادث حسب الموقع~tyres_by_site=الإطارات حسب الموقع~claim_status=حالة المطالبة~members=أعضاء~manage=إدارة الفريق~active=نشط~pending=قيد الانتظار~teamSearch=بحث بالاسم أو الدور أو الموقع~noMembers=لا يوجد أعضاء~trySearch=جرّب بحثاً آخر.~teamFailed=تعذر تحميل دليل الفريق.';

  @override
  String get profileSignOutConfirmTitle => 'تسجيل الخروج؟';

  @override
  String get profileSignOutConfirmMessage =>
      'ستحتاج إلى تسجيل الدخول مرة أخرى لمواصلة العمل. أي عمل محفوظ بالفعل على هذا الجهاز يبقى محفوظاً.';

  @override
  String get accidentCopyCatalog =>
      'loadFailed=تعذر تحميل سجل الحادث. حاول مرة أخرى.~notRecorded=غير مسجل~dashboardTitle=مركز قيادة الحوادث~dashboardSubtitle=سجل مباشر حسب الصلاحيات~reportAction=الإبلاغ عن حادث~reportShort=إبلاغ~loadingRegister=جارٍ تحميل سجل الحوادث…~dashboardEyebrow=إدارة حوادث المعدات والمركبات~dashboardHeroTitle=كل حالة بمسار مسؤول واحد~dashboardHeroMessage=الأسطول والتأمين والورشة والفحص والتسليم والاسترداد ظاهرة دون مؤشرات مختلقة.~searchHint=ابحث بالمعدة أو المرجع أو الموقع~allCases=كل الحالات~reportedByMe=بلاغاتي~anyStatus=أي حالة~open=مفتوح~closed=مغلق~noMatches=لا توجد حالات مطابقة~noMatchesMessage=غيّر التصفية أو أنشئ بلاغًا جديدًا.~loadMore=تحميل حالات أخرى~loading=جارٍ التحميل…~detailTitle=تفاصيل الحادث~loadingFacts=جارٍ تحميل بيانات الحالة…~notFound=الحادث غير موجود~notFoundMessage=السجل خارج نطاق صلاحيتك أو لم يعد موجودًا.~openFlow=فتح مسار الحالة المسؤول~incidentFacts=بيانات الحادث~incidentFactsHint=أدلة المبلّغ وهوية المركبة~liability=المسؤولية والدفع~liabilityHint=المتسبب والمسؤول والجهة الدافعة~insurance=التأمين والاسترداد~insuranceHint=المطالبة والاسترداد منفصلان عن الإغلاق~workshopRelease=الورشة والتسليم~workshopReleaseHint=التقييم والإصلاح والفحص وإعادة المركبة~closure=ضوابط الإغلاق~closureHint=اعتماد الإغلاق وحالة القضية منفصلان~vehicleType=نوع المركبة~plate=اللوحة / رقم الأسطول~type=نوع الحادث~severity=الخطورة~reporter=المبلّغ~evidenceFiles=ملفات الأدلة~description=الوصف~damage=الضرر~fault=حالة الخطأ~responsible=الطرف المتسبب~liable=الطرف المسؤول~payer=الجهة الدافعة~insurer=شركة التأمين~policy=الوثيقة~claimNo=رقم المطالبة~claimStatus=حالة المطالبة~claimed=المبلغ المطالب به~approved=المبلغ المعتمد~recoveryStatus=حالة الاسترداد~recovered=المبلغ المسترد~repairType=نوع الإصلاح~workshop=الورشة~repairCost=تكلفة الإصلاح~expectedRelease=التسليم المتوقع~actualRelease=التسليم الفعلي~nextAction=الإجراء التالي~workflowStage=مرحلة سير العمل~caseStatus=حالة القضية~closureRequest=طلب الإغلاق~closureLevel=مستوى الإغلاق~caseTitle=مسؤولية القضية~caseId=رقم الحالة~incidentDateLabel=تاريخ الحادث~damageMapTitle=خريطة الأضرار~damageMapHint=اضغط على منطقة لتحديد الضرر~damageMapZonesLabel=منطقة/مناطق محددة~damageMapNoneMarked=لم يتم تحديد أي ضرر بعد~damageViewFront=الأمام~damageViewRear=الخلف~damageViewLeft=الجانب الأيسر~damageViewRight=الجانب الأيمن~damageViewTop=من الأعلى~zoneFrontBumper=الصادم الأمامي~zoneHood=غطاء المحرك~zoneWindshield=الزجاج الأمامي~zoneLeftHeadlight=المصباح الأمامي الأيسر~zoneRightHeadlight=المصباح الأمامي الأيمن~zoneRearBumper=الصادم الخلفي~zoneTailgate=الباب الخلفي~zoneRearWindshield=الزجاج الخلفي~zoneLeftTailLight=المصباح الخلفي الأيسر~zoneRightTailLight=المصباح الخلفي الأيمن~zoneFrontFender=الرفراف الأمامي~zoneFrontDoor=الباب الأمامي~zoneRearDoor=الباب الخلفي~zoneRearFender=الرفراف الخلفي~zoneMirror=المرآة الجانبية~zoneRoof=السقف~damageMarkSeverityLabel=شدة الضرر~damageMarkNoteLabel=ملاحظة (اختياري)~damageMarkSave=حفظ العلامة~damageMarkRemove=إزالة العلامة~loadingWorkstreams=جارٍ تحميل مسارات العمل…~caseNotFound=القضية غير موجودة~caseNotFoundMessage=الحادث خارج نطاق صلاحيتك أو لم يعد موجودًا.~endToEnd=مسار القضية من البداية للنهاية~notActivated=مسار القضية غير مفعّل~notActivatedMessage=الحادث موجود لكن نموذج مسارات العمل غير مهيأ. لم يتم افتراض أي تقدم.~noWorkstreams=لا توجد مسارات معيّنة~noWorkstreamsMessage=نموذج القضية متاح لكن لم تُوجّه لها مسارات بعد.~timeline=الخط الزمني للمسؤولية~timelineHint=بيانات للقراءة فقط من سجل مسارات القضية~boundary=حدود التحكم~boundaryHint=لا يتم اختلاق أي إجراءات~boundaryMessage=قرارات التأمين والتقييم والإصلاح والفحص والتسليم والإغلاق والاسترداد تتطلب إجراءات خادم موثقة. لا توجد تعديلات مباشرة غير آمنة.~done=مكتمل~inProgress=قيد التنفيذ~pending=معلق~notRequired=غير مطلوب~reason=السبب~wsIncident=الحادث والأدلة~wsFleet=تحقق الأسطول~wsLiability=المسؤولية والسلامة~wsInsurance=مطالبة التأمين~wsAssessment=تقييم الورشة~wsRepair=تنفيذ الإصلاح~wsQc=فحص الورشة~wsHandover=تسليم المركبة~wsFinance=الاسترداد والمالية~wsCorrective=الإجراءات التصحيحية~selectAsset=اختر معدة من الأسطول~changeAsset=تغيير المعدة~assetSearch=المعدة أو رقم الأسطول أو اللوحة أو الطراز~unrecordedAsset=معدة غير مسجلة~photoFailed=تعذر حفظ صورة الدليل. حاول مرة أخرى.~workspaceLoading=مساحة العمل ما زالت قيد التحميل. حاول مرة أخرى.~required=المعدة والموقع والوصف وصورة دليل واحدة على الأقل مطلوبة.~fieldsDropped=تعذر حفظ جميع الحقول. لم يتم عرض البلاغ كمقدم.~saveFailed=تعذر حفظ البلاغ على هذا الجهاز. حاول مرة أخرى.~saved=تم حفظ البلاغ~savedTitle=تم حفظ بلاغ الحادث بأمان~savedMessage=البلاغ والأدلة في قائمة مزامنة الجهاز وسيتم رفعهما ضمن مساحة العمل النشطة.~backRegister=العودة إلى سجل الحوادث~reportTitle=الإبلاغ عن حادث~reportSubtitle=التقاط أدلة يعمل دون اتصال~firstResponse=الاستجابة الأولى~captureFacts=سجّل الوقائع في الموقع~captureFactsMessage=اختر المعدة أولاً لتعبئة موقعها وهويتها من سجل الأسطول. صورة دليل واحدة على الأقل إلزامية.~assetLocation=1. المعدة والموقع~assetLocationHint=سجل الأسطول هو المرجع عند توفره~fleetUnavailable=البحث في الأسطول غير متاح. الإدخال اليدوي متاح.~assetNo=رقم المعدة~site=الموقع~exactLocation=المكان الدقيق للحادث~classification=2. التصنيف~classificationHint=يمكن مراجعة التصنيف الميداني لاحقًا~minor=بسيط~moderate=متوسط~severe=خطير~fatal=مميت~collision=تصادم~rollover=انقلاب~propertyDamage=ضرر ممتلكات~other=أخرى~whatHappened=ماذا حدث؟~notes=ملاحظات فورية~evidence=3. الأدلة~evidenceAttached=صور أدلة مرفقة • الحد الأدنى 1~camera=الكاميرا~gallery=المعرض~evidencePhoto=صورة دليل~removePhoto=إزالة الصورة~saveReport=حفظ بلاغ الحادث';

  @override
  String get washEvidenceTitle => 'قائمة الفحص والمواد الكيميائية';

  @override
  String get washEnteredByLabel => 'أدخل بواسطة';

  @override
  String get washChemicalUseLabel => 'المواد الكيميائية المستخدمة';

  @override
  String get washNotRecorded => 'غير مسجل';

  @override
  String get washNoChemical => 'لم تستخدم مواد كيميائية';

  @override
  String get washChemicalUsed => 'تم استخدام مادة كيميائية';

  @override
  String get washProductName => 'اسم المنتج';

  @override
  String get washManufacturer => 'الشركة المصنعة';

  @override
  String get washQuantity => 'الكمية والوحدة';

  @override
  String get washDilution => 'التخفيف المستخدم (حسب ملصق المنتج)';

  @override
  String get washAddProduct => 'إضافة منتج';

  @override
  String get washRemoveProduct => 'إزالة المنتج';

  @override
  String get washChecklistTitle => 'قائمة فحص الغسيل';

  @override
  String get washCheckExterior => 'الأسطح الخارجية';

  @override
  String get washCheckGlass => 'النوافذ والمرايا والأضواء';

  @override
  String get washCheckWheels => 'العجلات وأقواس العجلات';

  @override
  String get washCheckCab => 'داخل المقصورة';

  @override
  String get washCheckRinse => 'الشطف النهائي والبقايا الظاهرة';

  @override
  String get washNotChecked => 'لم يتم الفحص';

  @override
  String get washChecked => 'تم الفحص';

  @override
  String get washIssueFound => 'توجد مشكلة';

  @override
  String get washNotApplicable => 'لا ينطبق';

  @override
  String get washEvidenceRequired =>
      'أدخل أسماء المنتجات وصف أي مشاكل في قائمة الفحص.';

  @override
  String get washViewRecord => 'عرض سجل الغسيل';

  @override
  String get washReceivedAt => 'وقت الاستلام';

  @override
  String get washSearchHistory => 'البحث بالمركبة أو الشخص أو الموقع';

  @override
  String get washMyEntries => 'إدخالاتي';

  @override
  String get washAllEntries => 'كل الإدخالات';

  @override
  String get washSavedOnDevice =>
      'تم الحفظ على هذا الجهاز. حالة الرفع متاحة في المزامنة.';

  @override
  String get washHistoryLimit =>
      'السجل كبير جدًا لتحميله بالكامل. استخدم تقرير الويب.';

  @override
  String get workshopCopyCatalog =>
      'title=مهامي~onDuty=في المناوبة~offDuty=خارج المناوبة~checkIn=تسجيل الحضور~checkOut=تسجيل الانصراف~checkInHint=سجّل حضورك للمناوبة قبل تسجيل العمل.~myJobs=مهامي~emptyTitle=لا توجد مهام مفتوحة~emptyMessage=لا توجد مهمة مفتوحة مسندة إليك حاليًا.~loadError=تعذر تحميل مهامك الآن.~selectJobTitle=اختر مهمة~selectJobMsg=اختر إحدى مهامك أولًا.~checkInFirstTitle=سجّل الحضور أولًا~selectTaskTitle=اختر خطوة~selectTaskMsg=اختر الخطوة التي تعمل عليها أولًا.~tasks=الخطوات~confirmTitle=إكمال الخطوة؟~confirmMsg=سيتم تسجيل الخطوة كمكتملة وإرسالها للفحص.~cancel=إلغاء~noteHint=أضف ملاحظة (اختياري)~record=تسجيل~queued=تم الحفظ على هذا الجهاز. ستتم المزامنة تلقائيًا.~saveFailed=تعذر حفظ النشاط على هذا الجهاز. حاول مرة أخرى.~todayTitle=إنتاجيتي اليوم~productive=منتج~blocked=متوقف~unassigned=غير مسند~breakTime=استراحة~completed=الخطوات المكتملة~due=الاستحقاق~ok=حسنًا~a_start_job=بدء العمل~a_pause_job=إيقاف مؤقت~a_resume_job=استئناف العمل~a_complete_task=إكمال الخطوة~a_request_parts=طلب قطع غيار~a_request_assistance=طلب مساعدة~a_waiting_approval=بانتظار الموافقة~a_waiting_vehicle=بانتظار المركبة~a_waiting_tools=بانتظار الأدوات~a_start_break=بدء الاستراحة~a_end_break=إنهاء الاستراحة~a_report_problem=الإبلاغ عن مشكلة~s_working=يعمل~s_available=متاح~s_waiting_parts=بانتظار القطع~s_waiting_approval=بانتظار الموافقة~s_waiting_tools=بانتظار الأدوات~s_waiting_vehicle=بانتظار المركبة~s_on_break=في استراحة~s_training=تدريب~s_awaiting_inspection=بانتظار الفحص~s_off_duty=خارج المناوبة~s_absent=غائب~photoLabel=صورة (اختياري)~takePhoto=الكاميرا~pickPhoto=المعرض~removePhoto=إزالة الصورة~photoLimit=حتى 3 صور~photoNotAttached=تم التسجيل. تعذّر إرفاق الصورة بدون اتصال.~c_whatDone=ما الذي تم إنجازه~c_parts=القطع المستخدمة~c_meters=قراءات العداد~c_km=عداد المسافة (كم)~c_hours=عداد الساعات~c_before=صور قبل العمل (اختياري)~c_after=صور بعد العمل~c_signature=توقيعك~returned=أعاده المشرف~waitingApproval=بانتظار موافقة المشرف~notAccepted=لم يُقبل:~c_queued=تم الحفظ على هذا الهاتف. يُرسل إلى المشرف فور توفر الاتصال.~c_stateQueued=في الانتظار على هذا الهاتف~c_stateFailed=تعذر الإرسال~c_stateSynced=تم الإرسال، بانتظار موافقة المشرف~jc_title=أعمال للمراجعة~jc_tabToCheck=للمراجعة~jc_tabReturned=المعادة~jc_emptyToCheck=لا يوجد عمل منجز بانتظارك.~jc_emptyReturned=لا يوجد عمل معاد.~jc_loadError=تعذر تحميل الأعمال.~jc_extra=دليل إضافي~jc_waiting=بانتظارك~jc_by=أنجزه~jc_returnReason=سبب الإعادة:~jc_noParts=لا توجد قطع مسجلة~jc_noMeters=لا توجد قراءة عداد~jc_photoUnavailable=الصورة غير متاحة~jc_pass=اعتماد وإغلاق~jc_return=إعادة العمل~jc_returnTitle=لماذا تتم الإعادة؟~jc_returnHint=اذكر ما الذي لا يزال يحتاج إلى إصلاح~jc_returnSend=إعادة العمل~jc_passed=تم اعتماد العمل وإغلاقه.~jc_returnedOk=تمت إعادة العمل. سيعيد مكتب البيانات إسناده.~jc_decideError=تعذر الحفظ. حاول مرة أخرى.~jc_signature=توقيع الفني';

  @override
  String get homeTodaysWork => 'عمل اليوم';

  @override
  String get homeAwaitingSignatureTag => 'بانتظار التوقيع';

  @override
  String get homeResumeInspection => 'استئناف الفحص';

  @override
  String get homeTyreIssueNeedsAttention => 'مشكلة في الإطار تحتاج إلى متابعة';

  @override
  String get profileSectionWorkspace => 'مساحة العمل';

  @override
  String get profileEmployeeIdLabel => 'الرقم الوظيفي';

  @override
  String get profileLanguageLabel => 'لغة التطبيق';

  @override
  String get profileSectionDisplay => 'اللغة والعرض';

  @override
  String get profileThemeLabel => 'المظهر';

  @override
  String get profileThemeLight => 'فاتح';

  @override
  String get profileThemeDark => 'داكن';

  @override
  String get profileThemeSystem => 'إعداد النظام';

  @override
  String get profileSectionOffline => 'العمل دون اتصال والبيانات';

  @override
  String get profileUnsyncedFooter =>
      'تبقى المسودات غير المتزامنة محفوظة بأمان على هذا الجهاز';

  @override
  String get loginHeroTitle => 'عمليات PMV متكاملة';

  @override
  String get loginSignInSubtitle => 'سجّل الدخول إلى العمليات المسندة إليك';

  @override
  String get vehiclesInspectNow => 'افحص الآن';

  @override
  String get inspectionPreviousTyre => 'السابق';

  @override
  String get inspectionNextTyre => 'التالي';

  @override
  String get inspectionProgressTitle => 'تقدم الفحص';

  @override
  String inspectionPercentComplete(int percent) {
    return 'مكتمل بنسبة $percent%';
  }

  @override
  String inspectionAxleNumber(int number) {
    return 'المحور $number';
  }

  @override
  String get inspectionTyresLabel => 'الإطارات';

  @override
  String get inspectionScanAssetButton => 'مسح الأصل';

  @override
  String get inspectionSelectedAssetTitle => 'الأصل المحدد';

  @override
  String get profileSyncUnknownFooter =>
      'تعذّر التحقق من المزامنة المعلقة. قد يكون هناك عمل غير متزامن على هذا الجهاز';

  @override
  String get homeRecentInspectionsTitle => 'فحوصاتك الأخيرة';

  @override
  String get homeAssetNotChecked => 'لم يُفحص';

  @override
  String get homeNothingForRoleTitle => 'لا يوجد ما يلزم فحصه لدورك';

  @override
  String get tyreActionRotateSubtitle => 'سجّل نقل هذا الإطار إلى موضع آخر';

  @override
  String get tyreActionRotateFromLabel => 'الموضع الحالي';

  @override
  String get tyreActionRotateToLabel => 'الموضع الجديد';

  @override
  String get tyreActionRotateToHint => 'مثال: RHF1';

  @override
  String get tyreActionRotateNotesLabel => 'ملاحظات (اختياري)';

  @override
  String get tyreActionRotateNotesHint => 'أي شيء يجب أن يعرفه الفني التالي';

  @override
  String get tyreActionRotateOnlineNote =>
      'يتطلب اتصالاً بالإنترنت. تُحفظ عمليات التدوير مباشرة على الخادم.';

  @override
  String get tyreActionRotateSubmit => 'تسجيل التدوير';

  @override
  String get tyreActionRotateToRequiredTitle => 'الموضع الجديد مطلوب';

  @override
  String get tyreActionRotateToRequiredMessage =>
      'أدخل الموضع الذي نُقل إليه هذا الإطار.';

  @override
  String get tyreActionRotateSamePositionMessage =>
      'يجب أن يختلف الموضع الجديد عن الموضع الحالي.';

  @override
  String get tyreActionRotateSavedTitle => 'تم تسجيل التدوير';

  @override
  String get tyreActionRotateSavedMessage =>
      'تم حفظ التدوير في سجل خدمة هذا الإطار. ولا يغيّر الموضع الظاهر في سجل الإطارات.';

  @override
  String get tyreActionRotateFailedTitle => 'لم يتم حفظ التدوير';

  @override
  String get tyreActionRotateOfflineMessage =>
      'لا يوجد اتصال. تُحفظ عمليات التدوير عبر الإنترنت فقط، لذلك لم يُسجَّل هذا التدوير. حاول مرة أخرى عند الاتصال.';

  @override
  String get tyreActionRotateFailedMessage =>
      'تعذّر حفظ التدوير. حاول مرة أخرى.';

  @override
  String driverWsTerm(String term) {
    String _temp0 = intl.Intl.selectLogic(
      term,
      {
        'create_driver': 'إضافة سائق موثّق',
        'link_account': 'ربط حساب الدخول',
        'assign_team': 'تعيين الفريق والمركبة',
        'create_fine': 'تسجيل مخالفة مرورية',
        'link_record': 'ربط سجل عمل',
        'respond_fine': 'مراجعة وتوقيع',
        'review_fine': 'مراجعة الرد أو السداد',
        'correct_fine': 'تصحيح المخالفة',
        'reassign_fine': 'إعادة إسناد المخالفة',
        'direct_payment': 'سأسدد مباشرة',
        'already_paid': 'تم السداد بالفعل',
        'dispute': 'اعتراض أو إسناد غير صحيح',
        'company_recovery': 'طلب سداد الشركة أو الاسترداد',
        'instalments': 'طلب التقسيط',
        'approve': 'اعتماد الطلب',
        'return': 'إعادة للسائق',
        'payment': 'تسجيل سداد متحقق منه',
        'cancel': 'إلغاء المخالفة',
        'reopen': 'إعادة فتح',
        'open': 'مفتوحة',
        'settled': 'مسددة',
        'cancelled': 'ملغاة',
        'awaiting_response': 'بانتظار الرد',
        'submitted': 'تم إرسال الرد',
        'returned': 'أعيدت للسائق',
        'approved': 'معتمدة',
        'driver_documents': 'مستندات السائق',
        'driver_training': 'تدريب السائق',
        'driver_coaching': 'توجيه السائق',
        'driver_safety_events': 'أحداث سلامة السائق',
        'driver_expenses': 'مصروفات السائق',
        'tyre_records': 'سجلات الإطارات',
        'accidents': 'الحوادث',
        'wo_tasks': 'مهام أوامر العمل',
        'checklist_submissions': 'قوائم الفحص المرسلة',
        'odometer_logs': 'قراءات عداد المسافات',
        'wash_records': 'سجلات الغسيل',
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
        'country': 'الدولة',
        'site': 'الموقع',
        'asset_no': 'رقم الأصل',
        'driver_name': 'اسم السائق',
        'title': 'العنوان',
        'doc_type': 'نوع المستند',
        'doc_number': 'رقم المستند',
        'expiry_date': 'تاريخ الانتهاء',
        'course_name': 'اسم الدورة',
        'result': 'النتيجة',
        'completed_date': 'تاريخ الإكمال',
        'coaching_status': 'حالة التوجيه',
        'period': 'الفترة',
        'event_type': 'نوع الحدث',
        'severity': 'الخطورة',
        'event_at': 'وقت الحدث',
        'category': 'الفئة',
        'amount': 'المبلغ',
        'currency': 'العملة',
        'expense_date': 'تاريخ المصروف',
        'status': 'الحالة',
        'incident_date': 'تاريخ الحادث',
        'accident_type': 'نوع الحادث',
        'due_date': 'تاريخ الاستحقاق',
        'created_at': 'تاريخ الإنشاء',
        'reading_date': 'تاريخ القراءة',
        'odometer_km': 'عداد المسافات (كم)',
        'wash_date': 'تاريخ الغسيل',
        'template_name': 'اسم قائمة الفحص',
        'approval_status': 'حالة الاعتماد',
        'brand': 'العلامة التجارية',
        'serial_no': 'الرقم التسلسلي',
        'issue_date': 'تاريخ الإصدار',
        'qty': 'الكمية',
        'cost_per_tyre': 'التكلفة لكل إطار',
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
        'payment': 'إيصال السداد',
        'supporting': 'صورة داعمة',
        'notice': 'المخالفة الرسمية',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String get driverWsTitle => 'مساحة عمل السائق';

  @override
  String get driverWsEntrySubtitle =>
      'مخالفاتي وتكليفات الفريق والعمل المرتبط بي';

  @override
  String get driverWsLoadError =>
      'مساحة العمل غير متاحة. تحقق من الاتصال وربط الحساب والصلاحيات ثم حدّث.';

  @override
  String get driverWsRefresh => 'تحديث';

  @override
  String get driverWsSignInRequired => 'سجّل الدخول لعرض مساحة عملك.';

  @override
  String get driverWsOfflineNotice =>
      'عرض محفوظ دون اتصال. اتصل وحدّث قبل الرد أو المراجعة.';

  @override
  String get driverWsTruncatedNotice =>
      'هذا العرض غير مكتمل لأنه بلغ الحد الأقصى للسجلات. التصدير معطّل.';

  @override
  String get driverWsSearchDrivers => 'البحث عن السائقين';

  @override
  String get driverWsNoDrivers =>
      'لا يوجد سائق مرتبط أو فريق مكلّف. اطلب من مدير مخوّل التحقق من حسابك وتكليفك.';

  @override
  String get driverWsSharePdf => 'مشاركة كشف المخالفات PDF';

  @override
  String get driverWsReportShareError =>
      'تعذّرت مشاركة التقرير. حاول مرة أخرى.';

  @override
  String get driverWsTrafficFines => 'المخالفات المرورية';

  @override
  String get driverWsNoFines => 'لا توجد مخالفات مسجلة.';

  @override
  String get driverWsAssignmentHistory => 'سجل تكليفات الفريق والمركبة';

  @override
  String get driverWsNoAssignment => 'لا يوجد تكليف مسجل.';

  @override
  String get driverWsAssignmentCurrent => 'حالي';

  @override
  String get driverWsAssignmentPrevious => 'سابق';

  @override
  String get driverWsNoVehicle => 'بدون مركبة';

  @override
  String get driverWsNotAssigned => 'غير معيّن';

  @override
  String get driverWsPresent => 'حتى الآن';

  @override
  String get driverWsAssignedWork => 'العمل المكلّف به';

  @override
  String get driverWsNotSupplied => 'غير مُدخل';

  @override
  String get driverWsVerifiedRecords => 'سجلات العمل والسائق الموثّقة';

  @override
  String get driverWsUnmatchedNotice =>
      'تتطلب السجلات السابقة غير المرتبطة التحقق من الهوية قبل عرضها هنا.';

  @override
  String get driverWsRecordUnavailable => 'السجل لم يعد متاحاً';

  @override
  String get driverWsActivityHistory => 'سجل النشاط';

  @override
  String get driverWsRecordedUser => 'مستخدم مسجّل';

  @override
  String get driverWsPhotoError =>
      'تعذّر إرفاق الصورة. لم تُحذف صورتك المحلية.';

  @override
  String get driverWsAcknowledgeRespond => 'الإقرار بالاستلام والرد';

  @override
  String get driverWsReviewPayment => 'مراجعة أو تسجيل سداد';

  @override
  String get driverWsEvidenceOpenError => 'تعذّر فتح الدليل.';

  @override
  String get driverWsAttachReceipt => 'إرفاق صورة إيصال';

  @override
  String get driverWsAttachSupporting => 'إرفاق صورة داعمة';

  @override
  String get driverWsAttachNotice => 'إرفاق صورة المخالفة الرسمية';

  @override
  String get driverWsSignatureUnavailable => 'التوقيع غير متاح.';

  @override
  String get driverWsViewSignature => 'عرض الإقرار الموقّع';

  @override
  String get driverWsSignatureDisplayError => 'تعذّر عرض التوقيع.';

  @override
  String get driverWsReceiptStatement =>
      'أقر باستلام هذه المخالفة ومراجعتها وأقدم الرد الموضح أعلاه. الاستلام لا يعني الإقرار بالمسؤولية. طلب السداد أو الاسترداد لا يجيز سداداً تلقائياً أو خصماً من الراتب.';

  @override
  String get driverWsDraftReadError =>
      'تعذّرت قراءة المسودة المحفوظة. لم يُستبدل أي شيء.';

  @override
  String get driverWsSubmitError =>
      'تعذّر الإرسال. تحقق من الحقول المطلوبة والاتصال، وحدّث إذا تغيّرت المخالفة.';

  @override
  String get driverWsConnectionRequired =>
      'يتطلب الإرسال اتصالاً للتحقق من آخر نسخة للمخالفة وصلاحياتك.';

  @override
  String get driverWsDraftSaved => 'تم حفظ المسودة ولم تُرسل بعد.';

  @override
  String get driverWsDraftSaveError => 'تعذّر حفظ المسودة.';

  @override
  String get driverWsSaveDraft => 'حفظ مسودة على هذا الجهاز';

  @override
  String get driverWsReviewDisclaimer =>
      'يسجّل الاعتماد الترتيب الذي تمت مراجعته ولا ينفّذ سداداً أو خصماً من الراتب. سجّل الدفعات المتحقق منها فقط.';

  @override
  String get driverWsSaving => 'جارٍ الحفظ...';

  @override
  String get driverWsSubmit => 'إرسال';

  @override
  String get driverWsErrResolution => 'اختر طريقة المعالجة.';

  @override
  String get driverWsErrExplanation => 'وضّح طلبك بما في ذلك الترتيب المقترح.';

  @override
  String get driverWsErrPaymentReference => 'أدخل مرجع السداد.';

  @override
  String get driverWsErrProposedDate => 'اختر تاريخ السداد المقترح.';

  @override
  String get driverWsErrSignature => 'راجع الإقرار ووقّع قبل الإرسال.';

  @override
  String get driverWsOptionsError => 'الخيارات غير متاحة. حاول مرة أخرى.';

  @override
  String get driverWsSearch => 'بحث';

  @override
  String get driverWsClearSelection => 'بدون أو مسح الاختيار';

  @override
  String get driverWsPreviousOptions => 'الخيارات السابقة';

  @override
  String get driverWsMoreOptions => 'مزيد من الخيارات';

  @override
  String get driverWsFieldEmployeeId => 'الرقم الوظيفي';

  @override
  String get driverWsFieldDriverName => 'اسم السائق';

  @override
  String get driverWsFieldCountry => 'الدولة';

  @override
  String get driverWsFieldSite => 'الموقع';

  @override
  String get driverWsFieldLoginAccount => 'حساب الدخول (بدون يلغي الربط)';

  @override
  String get driverWsFieldIdentityReason => 'التحقق من الهوية أو السبب';

  @override
  String get driverWsFieldSupervisor => 'المشرف';

  @override
  String get driverWsFieldManager => 'المدير';

  @override
  String get driverWsFieldVehicle => 'المركبة';

  @override
  String get driverWsFieldAssignmentReason => 'سبب التكليف';

  @override
  String get driverWsFieldAuthority => 'الجهة المُصدرة';

  @override
  String get driverWsFieldNoticeReference => 'رقم المخالفة';

  @override
  String get driverWsFieldIncidentAt =>
      'تاريخ ووقت المخالفة (YYYY-MM-DDTHH:mm)';

  @override
  String get driverWsFieldDueDate => 'تاريخ الاستحقاق (YYYY-MM-DD)';

  @override
  String get driverWsFieldAmount => 'قيمة المخالفة';

  @override
  String get driverWsFieldCurrency => 'رمز العملة';

  @override
  String get driverWsFieldNoticeDetails => 'تفاصيل المخالفة';

  @override
  String get driverWsFieldAssignmentEvidence => 'دليل إسناد المخالفة للسائق';

  @override
  String get driverWsFieldRecordType => 'نوع السجل';

  @override
  String get driverWsFieldExistingRecord => 'السجل الموجود';

  @override
  String get driverWsFieldIdentityMethod => 'كيفية التحقق من هوية السائق';

  @override
  String get driverWsFieldResolution => 'طريقة المعالجة المطلوبة';

  @override
  String get driverWsFieldExplanation => 'التوضيح أو الترتيب المقترح';

  @override
  String get driverWsFieldPaymentReference => 'مرجع السداد إن تم';

  @override
  String get driverWsFieldProposedDate => 'تاريخ السداد المقترح (YYYY-MM-DD)';

  @override
  String get driverWsFieldDecision => 'القرار';

  @override
  String get driverWsFieldReviewReason => 'سبب المراجعة أو الترتيب المعتمد';

  @override
  String get driverWsFieldVerifiedReference => 'مرجع السداد المتحقق منه';

  @override
  String get driverWsFieldVerifiedAmount => 'قيمة السداد المتحقق منها';

  @override
  String get driverWsPdfColNotice => 'المخالفة';

  @override
  String get driverWsPdfColCurrency => 'العملة';

  @override
  String get driverWsPdfColAmount => 'المبلغ';

  @override
  String get driverWsPdfColPaid => 'المدفوع';

  @override
  String get driverWsPdfColStatus => 'الحالة';

  @override
  String get driverWsPdfColResponse => 'الرد';

  @override
  String driverWsDriverSubtitle(String site, String open, String awaiting) {
    return '$site · $open مخالفات مفتوحة · $awaiting بانتظار الرد';
  }

  @override
  String driverWsOutstanding(String amount, String currency) {
    return 'المستحق: $amount $currency';
  }

  @override
  String driverWsSupervisorLine(String name) {
    return 'المشرف: $name';
  }

  @override
  String driverWsManagerLine(String name) {
    return 'المدير: $name';
  }

  @override
  String driverWsAssignmentPeriod(String start, String end) {
    return 'من $start إلى $end';
  }

  @override
  String driverWsAssignmentLine(String reason) {
    return 'الإسناد: $reason';
  }

  @override
  String driverWsDueLine(String due, String paid) {
    return 'الاستحقاق: $due · المدفوع: $paid';
  }

  @override
  String driverWsPdfTitle(String name) {
    return 'كشف السائق: $name';
  }

  @override
  String driverWsPdfEmployeeId(String id) {
    return 'الرقم الوظيفي: $id';
  }

  @override
  String get vehicleClassTransitMixer => 'خلاطة خرسانة متنقلة';

  @override
  String get vehicleClassConcretePump => 'مضخة خرسانة';

  @override
  String get vehicleClassLinePump => 'مضخة خط محمولة على شاحنة';

  @override
  String get vehicleClassStaffBus => 'حافلة موظفين';

  @override
  String get vehicleClassStaffVan => 'فان موظفين';

  @override
  String get vehicleClassDoubleCabPickup => 'بيك أب بكابينة مزدوجة';

  @override
  String get vehicleClassWheelLoader => 'لودر بعجلات';

  @override
  String get vehicleClassSkidSteerLoader => 'لودر انزلاقي التوجيه';

  @override
  String get vehicleClassTowablePump => 'مضخة خرسانة قابلة للقطر';

  @override
  String get vehicleClassStationaryPump => 'مضخة خرسانة ثابتة';

  @override
  String get vehicleClassGenerator => 'مولد مغلق';

  @override
  String get vehicleClassChiller => 'مبرد صناعي';

  @override
  String get vehicleClassWaterChiller => 'مبرد مياه صناعي';

  @override
  String get vehicleClassBatchingPlant => 'محطة خلط الخرسانة';

  @override
  String get vehicleClassPlacingBoom => 'ذراع صب خرسانة قائم بذاته';

  @override
  String vehicleClassConcretePumpAxles(int axles) {
    return 'مضخة خرسانة · $axles محاور';
  }

  @override
  String vehicleClassLinePumpAxles(int axles) {
    return 'مضخة خط محمولة على شاحنة · $axles محاور';
  }

  @override
  String get scannerCameraStartFailedTitle => 'تعذّر تشغيل الكاميرا';

  @override
  String get scannerCameraStartFailedMessage =>
      'قد يكون تطبيق آخر يستخدمها أو توقفت بشكل غير متوقع. حاول مرة أخرى أو اكتب الرمز أدناه.';

  @override
  String get managementOverviewSiteRollup => 'المواقع في لمحة';

  @override
  String get managementOverviewSiteRollupEmpty =>
      'لم يسجل أي موقع إطارات في هذه الفترة.';

  @override
  String get managementOverviewAtRiskShare =>
      'الإطارات ذات الخطورة العالية أو الحرجة';

  @override
  String get managementReportsShare => 'مشاركة التقرير PDF';

  @override
  String get managementReportsShareError =>
      'تعذّرت مشاركة التقرير. حاول مرة أخرى.';

  @override
  String get managementReportsPdfMetric => 'المؤشر';

  @override
  String get managementReportsPdfValue => 'القيمة';

  @override
  String get managementReportsPdfShare => 'النسبة';

  @override
  String get managementTeamRole => 'الدور';

  @override
  String get managementTeamUsername => 'اسم المستخدم';

  @override
  String get managementTeamSite => 'الموقع';

  @override
  String get managementTeamCountry => 'الدولة';

  @override
  String get managementTeamPhone => 'الهاتف';

  @override
  String get managementTeamEmail => 'البريد الإلكتروني';

  @override
  String get managementTeamStatus => 'الحالة';

  @override
  String get managementTeamApproved => 'معتمد';

  @override
  String get managementTeamLastLogin => 'آخر تسجيل دخول';

  @override
  String get managementTeamNotRecorded => 'غير مسجل';

  @override
  String get managementTeamCall => 'اتصال';

  @override
  String get managementTeamSendEmail => 'إرسال بريد';

  @override
  String get managementTeamActionError =>
      'هذا الإجراء غير متاح على هذا الجهاز.';

  @override
  String managementOverviewSiteTyres(String count) {
    return '$count إطارات';
  }

  @override
  String managementOverviewSiteShare(String percent) {
    return '$percent% من إطارات الأسطول';
  }

  @override
  String managementReportsPdfPeriod(int days) {
    return 'الفترة: آخر $days يوماً';
  }

  @override
  String managementReportsPdfCurrency(String code) {
    return 'العملة: $code';
  }

  @override
  String get adminHubTitle => 'لوحة الإدارة';

  @override
  String get adminHubSubtitle => 'المستخدمون والصلاحيات والموافقات والمواقع';

  @override
  String get adminHubPendingApprovals => 'موافقات معلقة';

  @override
  String get adminHubPendingSignups => 'تسجيلات معلقة';

  @override
  String get adminHubLockedUsers => 'مستخدمون مقفلون';

  @override
  String get adminHubCountUnavailable => 'تعذر التحميل';

  @override
  String get adminHubSectionManage => 'الإدارة';

  @override
  String get adminHubSectionMore => 'التقارير والفريق';

  @override
  String get adminHubUsersTitle => 'المستخدمون';

  @override
  String get adminHubUsersSubtitle => 'الموافقة والقفل وتغيير الأدوار';

  @override
  String get adminHubAccessTitle => 'صلاحيات التطبيق';

  @override
  String get adminHubAccessSubtitle => 'السماح بوحدات التطبيق أو منعها لكل شخص';

  @override
  String get adminHubApprovalsTitle => 'الموافقات';

  @override
  String get adminHubApprovalsSubtitle => 'فحوصات وقوائم تحقق بانتظار التوقيع';

  @override
  String get adminHubSitesTitle => 'المواقع';

  @override
  String get adminHubSitesSubtitle => 'المناطق وحالة التفعيل';

  @override
  String get adminHubAiTitle => 'محادثة الذكاء الاصطناعي للأسطول';

  @override
  String get adminHubAiSubtitle => 'اطرح أسئلة حول إدارة الأسطول';

  @override
  String get adminHubOpenModule => 'فتح هذه الوحدة';

  @override
  String get adminModuleInspect => 'فحص جديد';

  @override
  String get adminModuleScan => 'مسح';

  @override
  String get adminModuleSerial => 'البحث بالرقم التسلسلي';

  @override
  String get adminModuleTyreChange => 'تغيير الإطار';

  @override
  String get adminModuleChecklists => 'قوائم التحقق';

  @override
  String get adminModuleMeter => 'سجل العداد';

  @override
  String get adminModuleWashing => 'غسيل المركبات';

  @override
  String get adminModuleReportIssue => 'الإبلاغ عن مشكلة';

  @override
  String get adminModuleRepairRequest => 'طلب إصلاح';

  @override
  String get adminModuleRecords => 'سجلات الإطارات';

  @override
  String get adminModuleVehicles => 'المركبات';

  @override
  String get adminModuleHistory => 'السجل';

  @override
  String get adminModuleAlerts => 'التنبيهات';

  @override
  String get adminModuleCalendar => 'التقويم';

  @override
  String get adminModuleAccidents => 'الحوادث';

  @override
  String get adminModuleReportAccident => 'تسجيل حادث';

  @override
  String get adminModuleWorkorders => 'أوامر العمل';

  @override
  String get adminModuleRca => 'السبب الجذري';

  @override
  String get adminModuleTasks => 'المهام';

  @override
  String get adminModuleStock => 'جرد المخزون';

  @override
  String get adminModulePm => 'الصيانة المستحقة';

  @override
  String get adminModuleWorkshop => 'مهامي';

  @override
  String get adminModuleWorkshopStatus => 'حالة الورشة';

  @override
  String get adminModuleOverview => 'نظرة عامة';

  @override
  String get adminModuleReports => 'التقارير';

  @override
  String get adminModuleAnalytics => 'التحليلات';

  @override
  String get adminModuleStockManage => 'إدارة المخزون';

  @override
  String get adminModuleAi => 'الذكاء الاصطناعي للأسطول';

  @override
  String get adminModuleTeam => 'الفريق';

  @override
  String get adminModuleApprovals => 'الموافقات';

  @override
  String get adminModuleAdmin => 'لوحة الإدارة';

  @override
  String get adminModuleUsers => 'إدارة المستخدمين';

  @override
  String get adminUsersTitle => 'المستخدمون';

  @override
  String adminUsersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مستخدم',
      many: '$count مستخدمًا',
      few: '$count مستخدمين',
      two: 'مستخدمان',
      one: 'مستخدم واحد',
      zero: 'لا يوجد مستخدمون',
    );
    return '$_temp0';
  }

  @override
  String get adminUsersSearchHint =>
      'ابحث بالاسم أو اسم المستخدم أو الرقم الوظيفي';

  @override
  String get adminUsersFilterAll => 'الكل';

  @override
  String get adminUsersStatusPending => 'معلق';

  @override
  String get adminUsersStatusActive => 'نشط';

  @override
  String get adminUsersStatusLocked => 'مقفل';

  @override
  String get adminUsersAllRoles => 'كل الأدوار';

  @override
  String get adminUsersEmptyTitle => 'لا يوجد مستخدمون مطابقون';

  @override
  String get adminUsersEmptyMessage => 'جرّب بحثًا أو تصفية أخرى.';

  @override
  String get adminUsersLoadFailed => 'تعذر تحميل المستخدمين.';

  @override
  String get adminUsersReadOnlyNote =>
      'لا يمكن تعديل المستخدمين إلا لمسؤول أعلى. يمكنك عرض القائمة.';

  @override
  String get adminUsersSelfNote => 'هذا حسابك. لا يمكنك قفله أو تغيير دوره.';

  @override
  String get adminUsersNoName => 'مستخدم بلا اسم';

  @override
  String get adminUsersNoRole => 'لا يوجد دور مسند';

  @override
  String get adminUsersSuperAdminBadge => 'مسؤول أعلى';

  @override
  String get adminUsersFieldRole => 'الدور';

  @override
  String get adminUsersFieldUsername => 'اسم المستخدم';

  @override
  String get adminUsersFieldEmployeeId => 'الرقم الوظيفي';

  @override
  String get adminUsersFieldEmail => 'البريد الإلكتروني';

  @override
  String get adminUsersFieldSite => 'الموقع';

  @override
  String get adminUsersFieldCountry => 'الدولة';

  @override
  String get adminUsersFieldJoined => 'تاريخ الانضمام';

  @override
  String get adminUsersFieldPendingReason => 'ملاحظة التسجيل';

  @override
  String get adminUsersActionApprove => 'موافقة';

  @override
  String get adminUsersActionLock => 'قفل';

  @override
  String get adminUsersActionUnlock => 'إلغاء القفل';

  @override
  String get adminUsersActionDeactivate => 'إلغاء التفعيل';

  @override
  String get adminUsersActionSetRole => 'تغيير الدور';

  @override
  String get adminUsersConfirmApproveTitle => 'الموافقة على هذا المستخدم؟';

  @override
  String adminUsersConfirmApproveMessage(String name) {
    return 'سيتمكن $name من تسجيل الدخول واستخدام التطبيق.';
  }

  @override
  String get adminUsersConfirmLockTitle => 'قفل هذا المستخدم؟';

  @override
  String adminUsersConfirmLockMessage(String name) {
    return 'لن يتمكن $name من تسجيل الدخول حتى يُلغى القفل.';
  }

  @override
  String get adminUsersConfirmUnlockTitle => 'إلغاء قفل هذا المستخدم؟';

  @override
  String adminUsersConfirmUnlockMessage(String name) {
    return 'سيتمكن $name من تسجيل الدخول مجددًا.';
  }

  @override
  String get adminUsersDeactivateTitle => 'إلغاء تفعيل هذا المستخدم';

  @override
  String adminUsersDeactivateMessage(String name) {
    return 'سيفقد $name الوصول وسيُقفل حسابه. السبب مطلوب.';
  }

  @override
  String get adminUsersSetRoleTitle => 'تغيير الدور';

  @override
  String adminUsersSetRoleMessage(String name) {
    return 'اختر الدور الجديد لـ $name. السبب مطلوب.';
  }

  @override
  String get adminUsersReasonLabel => 'السبب';

  @override
  String get adminUsersReasonRequired => 'أدخل السبب.';

  @override
  String get adminUsersRoleRequired => 'اختر دورًا.';

  @override
  String get adminUsersActionDone => 'تم الحفظ.';

  @override
  String get adminUsersActionFailed => 'تعذر حفظ التغيير.';

  @override
  String get adminAccessTitle => 'صلاحيات التطبيق';

  @override
  String get adminAccessPickUser => 'اختر شخصًا';

  @override
  String get adminAccessChangeUser => 'تغيير الشخص';

  @override
  String get adminAccessIntro =>
      'تنطبق التعديلات على تطبيق الهاتف لهذا الشخص فقط. الافتراضي يتبع دوره.';

  @override
  String get adminAccessDefault => 'افتراضي';

  @override
  String get adminAccessAllow => 'سماح';

  @override
  String get adminAccessDeny => 'منع';

  @override
  String get adminAccessRoleDefaultAllowed => 'افتراضي الدور: مسموح';

  @override
  String get adminAccessRoleDefaultDenied => 'افتراضي الدور: غير مسموح';

  @override
  String get adminAccessRoleDefaultAdminOnly => 'للمسؤولين فقط افتراضيًا';

  @override
  String get adminAccessAdminNote =>
      'يحتفظ المسؤولون والمسؤولون الأعلى دائمًا بصلاحيات كاملة.';

  @override
  String get adminAccessReadOnlyNote =>
      'لا يمكن تغيير الصلاحيات إلا لمسؤول أعلى.';

  @override
  String get adminAccessLoadFailed => 'تعذر تحميل صلاحيات هذا الشخص.';

  @override
  String get adminAccessSaveFailed => 'تعذر تحديث الصلاحيات.';

  @override
  String get adminAccessSaved => 'تم تحديث الصلاحيات.';

  @override
  String get adminAccessGroupField => 'الميدان';

  @override
  String get adminAccessGroupFleet => 'الأسطول';

  @override
  String get adminAccessGroupMaintenance => 'الصيانة';

  @override
  String get adminAccessGroupManagement => 'الإدارة';

  @override
  String get adminAccessGroupAdmin => 'المسؤول';

  @override
  String get adminApprovalsTabInspections => 'الفحوصات';

  @override
  String get adminApprovalsTabChecklists => 'قوائم التحقق';

  @override
  String get adminSitesTitle => 'المواقع';

  @override
  String adminSitesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count موقع',
      many: '$count موقعًا',
      few: '$count مواقع',
      two: 'موقعان',
      one: 'موقع واحد',
      zero: 'لا توجد مواقع',
    );
    return '$_temp0';
  }

  @override
  String get adminSitesSearchHint => 'ابحث بالموقع أو المنطقة أو الرمز';

  @override
  String get adminSitesActive => 'نشط';

  @override
  String get adminSitesInactive => 'غير نشط';

  @override
  String get adminSitesNoRegion => 'بلا منطقة';

  @override
  String get adminSitesEmptyTitle => 'لا توجد مواقع';

  @override
  String get adminSitesEmptyMessage => 'لم تُسجل أي مواقع لمؤسستك بعد.';

  @override
  String get adminSitesLoadFailed => 'تعذر تحميل المواقع.';

  @override
  String get adminSitesReadOnlyNote =>
      'لا يمكن تعديل المواقع إلا لمسؤول أو مدير.';

  @override
  String get adminSitesEditTitle => 'تعديل الموقع';

  @override
  String get adminSitesRegionLabel => 'المنطقة';

  @override
  String get adminSitesActiveLabel => 'موقع نشط';

  @override
  String get adminSitesSave => 'حفظ';

  @override
  String get adminSitesSaved => 'تم تحديث الموقع.';

  @override
  String get adminSitesSaveFailed => 'تعذر تحديث الموقع.';

  @override
  String get adminAiTitle => 'محادثة الذكاء الاصطناعي للأسطول';

  @override
  String get adminAiSubtitle =>
      'الإجابات من خدمة الذكاء الاصطناعي. تحقق من الأرقام المهمة في التطبيق.';

  @override
  String get adminAiHint => 'اسأل عن إدارة الأسطول';

  @override
  String get adminAiSend => 'إرسال';

  @override
  String get adminAiClear => 'مسح المحادثة';

  @override
  String get adminAiEmptyTitle => 'اطرح سؤالًا';

  @override
  String get adminAiEmptyMessage => 'مثلًا، كيف تخفض تكلفة الإطار لكل كيلومتر.';

  @override
  String get adminAiThinking => 'جارٍ التفكير';

  @override
  String get adminAiYou => 'أنت';

  @override
  String get adminAiAssistant => 'الذكاء الاصطناعي للأسطول';

  @override
  String get adminAiErrorDisabled =>
      'ميزات الذكاء الاصطناعي معطلة من قبل المسؤول.';

  @override
  String get adminAiErrorBudget => 'تم بلوغ ميزانية الذكاء الاصطناعي الشهرية.';

  @override
  String get adminAiErrorRateLimit =>
      'طلبات كثيرة. انتظر قليلًا ثم حاول مجددًا.';

  @override
  String get adminAiErrorEmpty => 'لم تُرجع خدمة الذكاء الاصطناعي أي إجابة.';

  @override
  String get adminAiErrorUnavailable =>
      'خدمة الذكاء الاصطناعي غير متاحة حاليًا. حاول بعد قليل.';

  @override
  String get extrasFleetAiTitle => 'الذكاء الاصطناعي للأسطول';

  @override
  String get extrasFleetAiSubtitle => 'إجابات من بيانات أسطولك الحية';

  @override
  String get extrasFleetAiSnapshotLoading => 'جارٍ قراءة بيانات الأسطول الحية';

  @override
  String get extrasFleetAiNoData =>
      'تعذرت قراءة بيانات الأسطول الحية، لذا لا يستطيع المساعد الإجابة من سجلاتك الآن.';

  @override
  String extrasFleetAiGroundedOn(int n) {
    return 'استنادًا إلى $n من 5 أرقام حية للأسطول';
  }

  @override
  String get extrasFleetAiEmptyTitle => 'اسأل عن أسطولك';

  @override
  String get extrasFleetAiEmptyMessage =>
      'يجيب المساعد فقط من الأرقام الحية لأسطولك، وسيوضح عندما لا تتوفر معلومة هنا.';

  @override
  String get extrasFleetAiSuggestedTitle => 'جرّب أن تسأل';

  @override
  String get extrasFleetAiSuggestOverview => 'أعطني نظرة عامة على حالة الأسطول';

  @override
  String get extrasFleetAiSuggestRisk =>
      'كم عدد الإطارات ذات الخطورة الحرجة أو العالية؟';

  @override
  String get extrasFleetAiSuggestActions => 'ما الذي يحتاج إلى اهتمامي أولًا؟';

  @override
  String get extrasFleetAiSuggestAccidents =>
      'كم عدد الحوادث المبلغ عنها في آخر 30 يومًا؟';

  @override
  String get extrasFleetAiInputHint => 'اطرح سؤالًا عن أسطولك';

  @override
  String get extrasFleetAiSend => 'إرسال';

  @override
  String get extrasFleetAiThinking => 'جارٍ التفكير';

  @override
  String get extrasFleetAiClear => 'مسح المحادثة';

  @override
  String get extrasFleetAiDisclaimer =>
      'قد تكون إجابات الذكاء الاصطناعي خاطئة. تحقق من الأرقام المهمة في التطبيق قبل التصرف.';

  @override
  String get extrasFleetAiYou => 'أنت';

  @override
  String get extrasFleetAiErrDisabled => 'أوقف المسؤول ميزات الذكاء الاصطناعي.';

  @override
  String get extrasFleetAiErrBudget =>
      'تم بلوغ ميزانية الذكاء الاصطناعي الشهرية. تواصل مع المسؤول.';

  @override
  String get extrasFleetAiErrRateLimited =>
      'عدد كبير من الأسئلة في وقت قصير. انتظر قليلًا ثم حاول مجددًا.';

  @override
  String get extrasFleetAiErrOffline => 'لا يوجد اتصال. لم يُرسل سؤالك.';

  @override
  String get extrasFleetAiErrUnavailable =>
      'المساعد غير متاح الآن. حاول مرة أخرى بعد قليل.';

  @override
  String get repairReqCatEngine => 'المحرك';

  @override
  String get repairReqCatTransmission => 'ناقل الحركة';

  @override
  String get repairReqCatBrakes => 'الفرامل';

  @override
  String get repairReqCatTyres => 'الإطارات';

  @override
  String get repairReqCatHydraulics => 'الهيدروليك';

  @override
  String get repairReqCatElectrical => 'الكهرباء';

  @override
  String get repairReqCatBody => 'الهيكل';

  @override
  String get repairReqCatDrumMixer => 'الخلاط / الأسطوانة';

  @override
  String get repairReqCatPump => 'المضخة';

  @override
  String get repairReqCatAirSystem => 'نظام الهواء';

  @override
  String get repairReqCatCooling => 'التبريد';

  @override
  String get repairReqCatOther => 'أخرى';

  @override
  String get repairReqTitle => 'طلب إصلاح';

  @override
  String get repairReqSubtitle => 'أبلغ الورشة عن عطل';

  @override
  String get repairReqMachine => 'المعدة';

  @override
  String get repairReqChooseAsset => 'اختر المعدة';

  @override
  String get repairReqSelect => 'اختيار';

  @override
  String get repairReqChange => 'تغيير';

  @override
  String repairReqPlate(String plate) {
    return 'اللوحة $plate';
  }

  @override
  String get repairReqErrAsset => 'اختر المعدة التي بها العطل.';

  @override
  String get repairReqSite => 'الموقع';

  @override
  String get repairReqSiteHint => 'يُملأ من الموقع المسجل للمعدة';

  @override
  String get repairReqCategory => 'نوع العطل';

  @override
  String get repairReqDescription => 'صف العطل';

  @override
  String get repairReqDescriptionHint => 'ما الذي حدث، وما الذي تراه أو تسمعه';

  @override
  String get repairReqErrDescription => 'صف العطل قبل الإرسال.';

  @override
  String get repairReqPriority => 'الأولوية';

  @override
  String get repairReqOdometer => 'عداد المسافة (كم)';

  @override
  String get repairReqEngineHours => 'ساعات تشغيل المحرك';

  @override
  String get repairReqOptional => 'اختياري';

  @override
  String get repairReqErrMeter =>
      'أدخل رقمًا يساوي صفرًا أو أكثر، أو اتركه فارغًا.';

  @override
  String get repairReqOnlineNote =>
      'يُرسل هذا الطلب مباشرة إلى الورشة ويحتاج إلى اتصال. يصدر المكتب رقم طلب الإصلاح.';

  @override
  String get repairReqSubmit => 'إرسال طلب الإصلاح';

  @override
  String get repairReqErrNoProfile =>
      'لم يُحمَّل ملفك الشخصي بعد. حاول بعد لحظات.';

  @override
  String get repairReqErrOffline =>
      'لا يوجد اتصال. لم يُرسل شيء. بياناتك محفوظة، أرسلها مجددًا عند توفر الشبكة.';

  @override
  String get repairReqErrPermission =>
      'لا يُسمح لحسابك بتقديم طلبات الإصلاح. تواصل مع المسؤول.';

  @override
  String get repairReqErrFailed =>
      'تعذر إرسال الطلب. بياناتك محفوظة، حاول مجددًا.';

  @override
  String get repairReqSentTitle => 'تم إرسال طلب الإصلاح';

  @override
  String repairReqSentWithNumber(String rfr) {
    return 'استلمته الورشة برقم $rfr.';
  }

  @override
  String get repairReqSentNoNumber =>
      'استلمته الورشة. سيصدر المكتب رقم طلب الإصلاح.';

  @override
  String get repairReqAnother => 'تقديم طلب آخر';

  @override
  String get repairReqDone => 'تم';

  @override
  String get repairReqSearchHint =>
      'ابحث برقم الأصل أو اللوحة أو النوع أو الموقع';

  @override
  String get repairReqNoAssets => 'لا توجد معدات مسجلة ضمن نطاقك.';

  @override
  String get repairReqNoMatch => 'لا توجد معدة مطابقة لهذا البحث.';

  @override
  String repairReqRefineSearch(int n) {
    return '$n معدة مطابقة. اكتب المزيد لتضييق القائمة.';
  }

  @override
  String get repairReqCachedList =>
      'غير متصل: يتم عرض الأسطول المحفوظ على هذا الجهاز.';

  @override
  String get registerTitle => 'إنشاء حساب';

  @override
  String get registerChecking => 'جارٍ التحقق مما إذا كان التسجيل مفتوحًا';

  @override
  String get registerUnreachableTitle => 'تعذر الوصول إلى الخادم';

  @override
  String get registerUnreachableMessage =>
      'يتطلب التسجيل اتصالًا. تحقق من الشبكة وحاول مجددًا.';

  @override
  String get registerClosedTitle => 'التسجيل مغلق';

  @override
  String get registerClosedMessage =>
      'ينشئ المسؤول الحسابات. تواصل مع المسؤول لتتم دعوتك.';

  @override
  String get registerBackToSignIn => 'العودة لتسجيل الدخول';

  @override
  String get registerDoneTitle => 'تم إنشاء الحساب';

  @override
  String get registerDoneMessage =>
      'حسابك بانتظار الموافقة. سيحدد المسؤول دورك وموقعك، ثم يمكنك تسجيل الدخول.';

  @override
  String get registerIntro =>
      'اطلب حسابًا باسم المستخدم ورقمك الوظيفي. يوافق عليه المسؤول ويحدد دورك وموقعك.';

  @override
  String get registerFullName => 'الاسم الكامل';

  @override
  String get registerOptional => 'اختياري';

  @override
  String get registerUsername => 'اسم المستخدم';

  @override
  String get registerUsernameHelp =>
      '3 أحرف على الأقل: حروف أو أرقام أو نقطة أو شرطة سفلية أو شرطة';

  @override
  String get registerEmployeeId => 'الرقم الوظيفي';

  @override
  String get registerPassword => 'كلمة المرور';

  @override
  String registerPasswordHelp(int n) {
    return '$n أحرف على الأقل';
  }

  @override
  String get registerConfirm => 'تأكيد كلمة المرور';

  @override
  String get registerShowPassword => 'إظهار كلمة المرور';

  @override
  String get registerHidePassword => 'إخفاء كلمة المرور';

  @override
  String get registerApprovalNote =>
      'لا يمكنك اختيار دور أو موقع هنا. تبدأ الحسابات الجديدة معلّقة حتى يوافق عليها المسؤول.';

  @override
  String get registerSubmit => 'طلب حساب';

  @override
  String get registerHaveAccount => 'لديك حساب بالفعل؟ سجّل الدخول';

  @override
  String get registerErrUsernameShort => 'أدخل اسم مستخدم من 3 أحرف على الأقل.';

  @override
  String get registerErrUsernameChars =>
      'استخدم الحروف والأرقام والنقطة والشرطة السفلية والشرطة فقط.';

  @override
  String get registerErrEmployeeId => 'أدخل رقمك الوظيفي.';

  @override
  String registerErrPasswordShort(int n) {
    return 'يجب ألا تقل كلمة المرور عن $n أحرف.';
  }

  @override
  String get registerErrMismatch => 'كلمتا المرور غير متطابقتين.';

  @override
  String get registerErrTaken =>
      'اسم المستخدم أو الرقم الوظيفي مستخدم بالفعل. اختر غيره.';

  @override
  String get registerErrOffline =>
      'لا يوجد اتصال. لم يُنشأ حسابك. حاول مجددًا عند توفر الشبكة.';

  @override
  String get registerErrFailed => 'تعذر إنشاء حسابك. حاول مجددًا.';

  @override
  String get loginCreateAccount => 'إنشاء حساب';

  @override
  String get loginCompanyCodeHelp =>
      'انضممت إلى شركة أخرى عبر دعوة؟ سجّل الدخول برمز الشركة ثم شرطة مائلة ثم اسم المستخدم، مثل ACME/ali.';

  @override
  String get accAssessmentLoadFailed => 'تعذر تحميل التقييم';

  @override
  String get accSafetyAndMobility => 'السلامة والقدرة على الحركة';

  @override
  String get accSafeToMove => 'آمن للتحريك';

  @override
  String get accRecoveryTowRequired => 'يلزم السحب / الإنقاذ';

  @override
  String get accVehicleOffRoad => 'المركبة خارج الخدمة (VOR)';

  @override
  String get accDamageAssessment => 'تقييم الضرر';

  @override
  String accDamageAreaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منطقة',
      many: '$count منطقة',
      few: '$count مناطق',
      two: 'منطقتان',
      one: 'منطقة واحدة',
      zero: 'لا مناطق',
    );
    return '$_temp0';
  }

  @override
  String get accNoDamageAreas => 'لم تُحدَّد أي مناطق ضرر في هذه الحالة بعد.';

  @override
  String get accLabourAndPartsEstimate => 'تقدير العمالة وقطع الغيار';

  @override
  String get accLabourHours => 'ساعات العمل';

  @override
  String get accLabourEstimate => 'تقدير العمالة';

  @override
  String get accPartsEstimate => 'تقدير قطع الغيار';

  @override
  String get accTotalPreliminaryEstimate => 'إجمالي التقدير المبدئي';

  @override
  String get accPartsAvailable => 'قطع متوفرة';

  @override
  String get accSpecialOrder => 'طلب خاص';

  @override
  String get accPartsAvailability => 'توفر قطع الغيار';

  @override
  String get accRepairRouteRecommendation => 'التوصية بمسار الإصلاح';

  @override
  String get accTotalLossPossible => 'خسارة كلية محتملة';

  @override
  String get accSelectedWorkshop => 'الورشة المختارة';

  @override
  String get accCity => 'المدينة';

  @override
  String get accExpectedDurationDays => 'المدة المتوقعة (بالأيام)';

  @override
  String get accQuotationStatus => 'حالة عرض السعر';

  @override
  String accRequiredAttachments(int count) {
    return 'المرفقات المطلوبة ($count)';
  }

  @override
  String get accAttachVendorQuotation =>
      'أرفق عرض سعر المورد لتفعيل الإرسال إلى الورشة الخارجية.';

  @override
  String get accAfterSubmitNotify => 'الإشعار بعد الإرسال';

  @override
  String get accSaveAssessment => 'حفظ التقييم';

  @override
  String get accAssessmentSubmitted => 'تم إرسال التقييم';

  @override
  String get accSubmitAssessment => 'إرسال التقييم وتوجيهه';

  @override
  String get accSubmissionNeedsQuotation =>
      'يتطلب الإرسال عرض سعر المورد للمسار الخارجي.';

  @override
  String accFieldsNotStored(String fields) {
    return 'تعذر حفظ هذه الحقول على الخادم: $fields.';
  }

  @override
  String accAssessmentRouted(String route) {
    return 'تم إرسال التقييم وتوجيهه إلى $route.';
  }

  @override
  String get accAssessmentSaved => 'تم حفظ التقييم.';

  @override
  String accDocumentAttached(String document) {
    return 'تم إرفاق $document.';
  }

  @override
  String get accKm => 'كم';

  @override
  String accKmValue(String km) {
    return '$km كم';
  }

  @override
  String get accPlate => 'اللوحة';

  @override
  String get accSiteLocation => 'الموقع · المكان';

  @override
  String accViewDamageMap(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'عرض خريطة الضرر · $count منطقة',
      many: 'عرض خريطة الضرر · $count منطقة',
      few: 'عرض خريطة الضرر · $count مناطق',
      two: 'عرض خريطة الضرر · منطقتان',
      one: 'عرض خريطة الضرر · منطقة واحدة',
      zero: 'عرض خريطة الضرر · لا مناطق',
    );
    return '$_temp0';
  }

  @override
  String get accActionNotAssessed => 'الإجراء: لم يُقيَّم بعد';

  @override
  String accActionValue(String value) {
    return 'الإجراء: $value';
  }

  @override
  String get accRecommended => 'موصى به';

  @override
  String accUploadNamedDocument(String document) {
    return 'رفع $document';
  }

  @override
  String get accClaimLoadFailed => 'تعذر تحميل المطالبة';

  @override
  String get accClaimExternalRepairBanner => 'تقييم إصلاح خارجي';

  @override
  String get accClaimDocumentPackage => 'حزمة مستندات المطالبة';

  @override
  String get accClaimRegistrationLocked =>
      'يتاح تسجيل المطالبة عند اكتمال جميع المستندات المطلوبة.';

  @override
  String accRequestDocument(String document) {
    return 'طلب $document';
  }

  @override
  String get accUploadDocument => 'رفع مستند';

  @override
  String get accClaimRegistration => 'تسجيل المطالبة';

  @override
  String get accInsurer => 'شركة التأمين';

  @override
  String get accPolicyNo => 'رقم الوثيقة';

  @override
  String get accClaimNumber => 'رقم المطالبة';

  @override
  String get accClaimNumberAuto => 'يُنشأ تلقائيًا بعد التسجيل';

  @override
  String get accLiability => 'المسؤولية';

  @override
  String get accGccLiabilityPct => 'نسبة مسؤولية GCC %';

  @override
  String get accClaimAmount => 'مبلغ المطالبة';

  @override
  String get accDeductible => 'مبلغ التحمل';

  @override
  String get accNetClaimable => 'صافي المبلغ المطالب به';

  @override
  String get accClaimRegistered => 'تم تسجيل المطالبة لدى شركة التأمين';

  @override
  String get accRegisterClaim => 'تسجيل المطالبة لدى شركة التأمين';

  @override
  String get accClaimEnableWhenComplete =>
      'يُفعّل بعد اكتمال جميع المستندات المطلوبة.';

  @override
  String get accPaymentAndRecovery => 'الدفع والاسترداد';

  @override
  String get accApprovedAmount => 'المبلغ المعتمد';

  @override
  String get accRecoveredAmount => 'المبلغ المسترد';

  @override
  String get accOutstanding => 'المتبقي';

  @override
  String get accRecoverySource => 'مصدر الاسترداد';

  @override
  String get accRecoverySourceHint => 'شركة التأمين، طرف ثالث، السائق';

  @override
  String get accLastUpdated => 'آخر تحديث';

  @override
  String get accSaveRecovery => 'حفظ الاسترداد';

  @override
  String get accUpdateRecovery => 'تحديث مبلغ الاسترداد';

  @override
  String get accRegisterClaimFirst => 'سجّل المطالبة أولًا.';

  @override
  String get accRecoveryEditableNote =>
      'تبقى مبالغ الاسترداد قابلة للتعديل بعد الإغلاق التشغيلي للحالة. كل تعديل مؤرخ ومدقق.';

  @override
  String get accAfterRegistrationNotify => 'الإشعار بعد التسجيل';

  @override
  String get accClaimNotificationIncludes =>
      'يتضمن الإشعار رقم المطالبة وحالة المستندات ومبلغ المطالبة والإجراء التالي.';

  @override
  String get accSaveClaimDraft => 'حفظ مسودة المطالبة';

  @override
  String get accCompleteDocuments => 'إكمال المستندات';

  @override
  String accCommandCenterMonitoring(String owner) {
    return '$owner يتابع مهلة الخدمة والمستندات الناقصة.';
  }

  @override
  String accCommandCenterRole(String role) {
    return '$role (مركز القيادة)';
  }

  @override
  String get accClaimDraftSaved =>
      'تم حفظ مسودة المطالبة على هذا الجهاز. لم يُرسل أي شيء.';

  @override
  String accDocumentRequestLogged(String document) {
    return 'تم تسجيل طلب $document في الحالة.';
  }

  @override
  String get accWhichDocument => 'ما هذا المستند؟';

  @override
  String accDocumentUploaded(String document) {
    return 'تم رفع $document إلى حزمة المطالبة.';
  }

  @override
  String get accClaimRegisterMissing =>
      'أدخل شركة التأمين ورقم الوثيقة ومبلغ المطالبة أولًا.';

  @override
  String accRegisterClaimConfirm(
      String claimNo, String insurer, String policyNo) {
    return 'سيتم تسجيل المطالبة $claimNo لدى $insurer بموجب الوثيقة $policyNo في الحالة. لا يمكن التراجع عن ذلك من التطبيق.';
  }

  @override
  String get accRegister => 'تسجيل';

  @override
  String accClaimRegisteredSnack(String claimNo) {
    return 'تم تسجيل المطالبة $claimNo لدى شركة التأمين.';
  }

  @override
  String get accRecoveryMissing => 'أدخل المبلغ المسترد ومصدره.';

  @override
  String get accRecoveryRecorded => 'تم تسجيل الاسترداد.';

  @override
  String accOptionalSuffix(String label) {
    return '$label (اختياري)';
  }

  @override
  String get accIntakeFleetMasterLockNote =>
      'هذه التفاصيل مأخوذة من سجل الأسطول ولا يمكن تعديلها هنا. إذا كانت أي تفاصيل غير صحيحة، يرجى تحديثها في نظام الأسطول.';

  @override
  String get accIntakeIncidentSiteHelp =>
      'اختر موقع هذا الحادث. قد يختلف عن الموقع الأساسي للأصل.';

  @override
  String get accIntakeAssetNo => 'رقم الأصل';

  @override
  String get accIntakeVehicleType => 'نوع المركبة';

  @override
  String get accIntakeMakeModel => 'الصانع / الطراز';

  @override
  String get accIntakeHomeSite => 'الموقع (الأساسي)';

  @override
  String get accIntakeCountry => 'الدولة';

  @override
  String get accIntakeCurrentMeter => 'القراءة الحالية للعداد';

  @override
  String get accIntakeStatus => 'الحالة';

  @override
  String get accIntakeAssetLoaded => 'تم تحميل الأصل من سجل الأسطول';

  @override
  String get accIntakeAutoFilled => 'مُعبأ تلقائيًا من سجل الأسطول';

  @override
  String get accIntakeWhereOccurred => 'أين وقع الحادث؟';

  @override
  String get accIntakeSiteHint => 'اسم الموقع أو المكان';

  @override
  String accIntakeHomeSiteChip(String site) {
    return '$site (الأساسي)';
  }

  @override
  String accIntakeRequiredPhotos(int done, int total) {
    return '$done من $total صور مطلوبة';
  }

  @override
  String accIntakeMissingCount(int count) {
    return '$count ناقصة';
  }

  @override
  String get accIntakeAttachedOnDevice => 'مرفق على هذا الجهاز';

  @override
  String accIntakeRequiredCategory(String category) {
    return '$category · مطلوب';
  }

  @override
  String get accIntakeRemovePhoto => 'إزالة الصورة';

  @override
  String get accIntakeSupportingDocuments => 'المستندات الداعمة';

  @override
  String get accIntakeSupportingDocumentsHelp =>
      'أرفق المتاح الآن. قد تتطلب قواعد المسار والدولة المزيد أثناء مراجعة الحالة.';

  @override
  String get accIntakeOptionalAtIntake => 'اختياري عند الإدخال';

  @override
  String get accIntakeRemoveAttachment => 'إزالة المرفق';

  @override
  String get accIntakeAttachDocumentPhoto => 'إرفاق صورة المستند';

  @override
  String get accYes => 'نعم';

  @override
  String get accNo => 'لا';

  @override
  String get accCaseSummaryTitle => 'ملخص حالة الحادث';

  @override
  String accCaseSummaryGenerated(String date) {
    return 'تم الإنشاء في $date';
  }

  @override
  String get accCaseSummaryWorkstreams => 'مسارات عمل الحالة';

  @override
  String get accCaseSummaryWorkstreamColumn => 'مسار العمل';

  @override
  String get accCaseSummaryTeamColumn => 'الفريق';

  @override
  String get accCaseSummaryStatusColumn => 'الحالة';

  @override
  String get accCaseSummaryProgressColumn => 'التقدم';

  @override
  String get accCaseSummaryOverallCompletion => 'نسبة الإنجاز الإجمالية';

  @override
  String get accCaseSummaryEvidencePhotos => 'صور الأدلة';

  @override
  String get accCaseSummaryShare => 'مشاركة ملخص الحالة PDF';

  @override
  String get accCaseSummaryShareFailed =>
      'تعذرت مشاركة ملخص الحالة. حاول مرة أخرى.';

  @override
  String get accCaseSummarySharedInEnglish =>
      'تعذر تحميل الخط العربي، لذلك تمت مشاركة الملخص باللغة الإنجليزية.';

  @override
  String get accReportDraftRestoreFailed =>
      'تعذر استعادة مسودة التقرير المحفوظة. لم يتم استبدال بياناتك المحفوظة.';

  @override
  String get accWorkspaceLoading =>
      'مساحة العمل لا تزال قيد التحميل. حاول مرة أخرى.';

  @override
  String get accReportDraftSaveFailed =>
      'تعذر على هذا الجهاز حفظ المسودة. لم يتم استبدال أي بيانات محفوظة سابقًا. حاول مرة أخرى.';

  @override
  String get accReportUseScannedAsset =>
      'استخدم رقم الأصل الممسوح لاختيار سجل الأسطول المطابق.';

  @override
  String get accReportAddCloseUpPhoto => 'إضافة صورة مقربة';

  @override
  String get accReportTakePhoto => 'التقاط صورة';

  @override
  String get accReportChooseGallery => 'اختيار من المعرض';

  @override
  String get accReportQueued => 'تم حفظ التقرير في قائمة الانتظار دون اتصال.';

  @override
  String get accReportQueuedWithNotes =>
      'تمت إضافة التقرير إلى قائمة الانتظار. حُفظت بعض الحقول الاختيارية غير المدعومة في ملاحظات الإدخال.';

  @override
  String get accReportStepAssetSubtitle =>
      'اختر أصل الأسطول المتورط في هذا الحادث.';

  @override
  String get accReportStepIncidentSubtitle => 'سجّل متى وأين وماذا حدث.';

  @override
  String get accReportStepPeopleSubtitle =>
      'سجّل فقط الحقائق اللازمة في موقع الحادث عن الأشخاص والسلامة ونجم والطرف الثالث.';

  @override
  String get accReportStepEvidenceSubtitle =>
      'أضف صورة عامة للموقع وصورة مقربة لكل منطقة ضرر محددة. المستندات الداعمة اختيارية عند الإدخال.';

  @override
  String get accReportStepDocumentsSubtitle =>
      'أضف المستندات الداعمة المتاحة. اختيارية عند الإدخال.';

  @override
  String get accReportStepReviewSubtitle =>
      'راجع التقرير بدقة وأرسله إلى تحقق الأسطول. المستندات الاختيارية لا تمنع هذا الإرسال أبدًا.';

  @override
  String get accReportScanCode => 'مسح رمز QR / الباركود';

  @override
  String accReportMatchingAssets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أصل مطابق',
      many: '$count أصلًا مطابقًا',
      few: '$count أصول مطابقة',
      two: 'أصلان مطابقان',
      one: 'أصل واحد مطابق',
      zero: 'لا توجد أصول مطابقة',
    );
    return '$_temp0';
  }

  @override
  String get accReportNoMatchingAsset => 'لا يوجد أصل مطابق في الأسطول';

  @override
  String accReportMatchOverflow(int shown, int total, int hidden) {
    return 'عرض أول $shown من أصل $total نتيجة. توجد $hidden نتائج أخرى، حسّن البحث.';
  }

  @override
  String get accReportSavedFleetData => 'عرض بيانات الأسطول المحفوظة';

  @override
  String get accReportChangeAsset => 'تغيير الأصل';

  @override
  String get accReportManualAsset => 'رقم الأصل (إدخال يدوي احتياطي)';

  @override
  String get accReportManualAssetHint =>
      'استخدمه فقط عند تعذر المطابقة مع الأسطول';

  @override
  String get accReportMeterAtIncident => 'قراءة العداد عند الحادث';

  @override
  String get accReportMeterHint => 'قراءة عداد المسافة أو الساعات';

  @override
  String accReportMeterFleetMaster(String km) {
    return 'سجل الأسطول: $km كم';
  }

  @override
  String get accReportRoadLocation => 'الطريق / الموقع الدقيق';

  @override
  String get accReportIncidentDate => 'تاريخ الحادث';

  @override
  String get accReportIncidentTime => 'وقت الحادث';

  @override
  String get accReportIncidentSite => 'موقع الحادث';

  @override
  String get accReportIncidentSiteHelper =>
      'موقع الحادث قابل للتعديل ومستقل عن الموقع الأساسي المثبت للأسطول.';

  @override
  String get accReportRoadLocationHint =>
      'البوابة أو الطريق أو منطقة المشروع أو وصف GPS';

  @override
  String get accReportEventType => 'نوع الحدث';

  @override
  String get accReportSelectEventType => 'اختر نوع الحدث';

  @override
  String get accReportInitialSeverity => 'الشدة الأولية';

  @override
  String get accSeverityMinor => 'بسيط';

  @override
  String get accSeverityModerate => 'متوسط';

  @override
  String get accSeverityMajorSevere => 'كبير / شديد';

  @override
  String get accSeverityFatal => 'مميت';

  @override
  String get accReportWhatHappened => 'ماذا حدث؟';

  @override
  String get accReportWhatHappenedHint => 'صف تسلسل الأحداث والظروف المباشرة';

  @override
  String get accReportDriverName => 'اسم السائق';

  @override
  String get accReportDriverId => 'الرقم الوظيفي / رقم رخصة السائق';

  @override
  String get accReportPassengersInvolved => 'هل كان هناك ركاب؟';

  @override
  String get accReportPassengerCount => 'عدد الركاب';

  @override
  String get accReportPassengerDetails => 'تفاصيل الركاب';

  @override
  String get accReportInjuries => 'هل كانت هناك إصابات؟';

  @override
  String get accReportInjuryCount => 'عدد الإصابات';

  @override
  String get accReportInjuryDetails => 'تفاصيل الإصابات';

  @override
  String get accReportEmergencyServices => 'هل تم الاتصال بخدمات الطوارئ؟';

  @override
  String get accReportEmergencyDetails => 'تفاصيل الاستجابة للطوارئ';

  @override
  String get accReportVehicleMovable => 'هل يمكن تحريك المركبة؟';

  @override
  String get accReportRecoveryRequired => 'هل يلزم السحب / الإنقاذ؟';

  @override
  String get accReportSafeToOperate => 'هل المركبة آمنة للتشغيل؟';

  @override
  String get accReportThirdPartyInvolved => 'هل كان هناك طرف ثالث؟';

  @override
  String get accReportThirdPartyName => 'اسم الطرف الثالث';

  @override
  String get accReportThirdPartyVehicle => 'مركبة الطرف الثالث';

  @override
  String get accReportThirdPartyPlate => 'لوحة الطرف الثالث';

  @override
  String get accReportThirdPartyContact => 'جهة اتصال الطرف الثالث';

  @override
  String get accReportThirdPartyInsurer => 'شركة تأمين الطرف الثالث';

  @override
  String get accReportThirdPartyInvoice => 'هل تتوفر فاتورة الطرف الثالث؟';

  @override
  String get accReportThirdPartyInvoiceHelper =>
      'هذا اختياري. إن توفرت، سجّل رقم الفاتورة فقط؛ ويمكن لفريق التأمين طلب الملف لاحقًا.';

  @override
  String get accReportThirdPartyInvoiceNumber => 'رقم فاتورة الطرف الثالث';

  @override
  String get accReportNajmOpened => 'هل تم فتح بلاغ نجم؟';

  @override
  String get accReportNajmHelper => 'سجّل فقط عندما ينطبق نجم على هذا الحادث.';

  @override
  String get accReportNajmReference => 'مرجع نجم';

  @override
  String get accReportWitnessDetails => 'تفاصيل الشهود';

  @override
  String get accReportImmediateAction => 'الإجراء الفوري المتخذ';

  @override
  String get accReportAdditionalNotes => 'ملاحظات إضافية';

  @override
  String get accReportReadyToSubmit => 'جاهز للإرسال';

  @override
  String get accReportMissingBeforeSubmit => 'ناقص قبل الإرسال';

  @override
  String get accReportComplete => 'مكتمل';

  @override
  String get accNotRecorded => 'غير مسجل';

  @override
  String get accNotAnswered => 'لم تتم الإجابة';

  @override
  String get accReportReviewAsset => 'الأصل';

  @override
  String get accReportReviewIncident => 'الحادث';

  @override
  String get accReportReviewDateTime => 'التاريخ والوقت';

  @override
  String get accReportReviewSiteLocation => 'الموقع / المكان';

  @override
  String get accReportReviewWhatHappened => 'ماذا حدث';

  @override
  String get accReportReviewPeople => 'الأشخاص';

  @override
  String accReportReviewPeopleValue(String driver, String injuries) {
    return 'السائق $driver · الإصابات $injuries';
  }

  @override
  String get accReportReviewDamageMarks => 'علامات الضرر';

  @override
  String get accReportReviewFocusedPhotos => 'الصور المركزة';

  @override
  String accReportReviewPhotosValue(int done, int total) {
    return '$done من $total';
  }

  @override
  String get accReportReviewOptionalDocuments => 'المستندات الاختيارية';

  @override
  String accReportReviewAttachedValue(int count) {
    return '$count مرفق';
  }

  @override
  String get accReportWorkflowResolvesOnSync =>
      'يحدد سير عمل الحوادث المهيأ المستلمين والمسار والمهلة الأولية عند مزامنة هذا التقرير.';

  @override
  String get accReportDraftAutoSaves => 'تُحفظ المسودة تلقائيًا على الجهاز';

  @override
  String get accReportDraftUnsaved => 'تغييرات غير محفوظة';

  @override
  String get accReportDraftSaving => 'جارٍ حفظ المسودة…';

  @override
  String get accReportDraftSaved => 'تم حفظ المسودة على الجهاز';

  @override
  String accReportDraftSavedAt(String time) {
    return 'تم حفظ المسودة على الجهاز · $time';
  }

  @override
  String get accReportDraftSaveFailedShort => 'فشل حفظ المسودة';

  @override
  String get accReportDraftRestoring => 'جارٍ استعادة المسودة المحفوظة…';

  @override
  String get accReportSaveAndExit => 'حفظ وخروج';

  @override
  String get accReportBack => 'رجوع';

  @override
  String get accReportSubmit => 'إرسال الحادث';

  @override
  String get accReportContinueToIncident => 'المتابعة إلى تفاصيل الحادث';

  @override
  String get accReportContinueToEvidence => 'المتابعة إلى الأدلة';

  @override
  String get accReportSaveAndContinue => 'حفظ ومتابعة';

  @override
  String accReportFleetResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count نتيجة في الأسطول · ابحث بالأصل أو الأسطول أو اللوحة أو النوع أو الصانع أو الطراز أو الموقع',
      many:
          '$count نتيجة في الأسطول · ابحث بالأصل أو الأسطول أو اللوحة أو النوع أو الصانع أو الطراز أو الموقع',
      few:
          '$count نتائج في الأسطول · ابحث بالأصل أو الأسطول أو اللوحة أو النوع أو الصانع أو الطراز أو الموقع',
      two:
          'نتيجتان في الأسطول · ابحث بالأصل أو الأسطول أو اللوحة أو النوع أو الصانع أو الطراز أو الموقع',
      one:
          'نتيجة واحدة في الأسطول · ابحث بالأصل أو الأسطول أو اللوحة أو النوع أو الصانع أو الطراز أو الموقع',
      zero:
          'لا نتائج في الأسطول · ابحث بالأصل أو الأسطول أو اللوحة أو النوع أو الصانع أو الطراز أو الموقع',
    );
    return '$_temp0';
  }

  @override
  String get accTypeCollision => 'تصادم';

  @override
  String get accTypeRollover => 'انقلاب';

  @override
  String get accTypeRearEnd => 'اصطدام خلفي';

  @override
  String get accTypeSideSwipe => 'احتكاك جانبي';

  @override
  String get accTypeReversing => 'أثناء الرجوع للخلف';

  @override
  String get accTypeFire => 'حريق';

  @override
  String get accTypeVandalism => 'تخريب متعمد';

  @override
  String get accTypeWeather => 'الطقس';

  @override
  String get accTypeTyreFailure => 'عطل الإطار';

  @override
  String get accTypeMechanical => 'ميكانيكي';

  @override
  String get accTypeNearMiss => 'حادث وشيك';

  @override
  String get accTypePropertyDamage => 'أضرار بالممتلكات';

  @override
  String get accTypeOther => 'أخرى';

  @override
  String get accNotSet => 'غير محدد';

  @override
  String get accErrorFileUnsupported => 'هذا الملف غير مدعوم.';

  @override
  String get accErrorCheckValues => 'تحقق من القيم وحاول مرة أخرى.';

  @override
  String get accErrorGeneric => 'حدث خطأ ما. يرجى المحاولة مرة أخرى.';

  @override
  String accNotifyForVisibility(String role) {
    return '$role (للاطلاع)';
  }

  @override
  String get accTakePhoto => 'التقاط صورة';

  @override
  String get accChooseDeviceFile => 'اختيار ملف من الجهاز';

  @override
  String get accDhDispatchHandover => 'الإرسال والتسليم';

  @override
  String get accDhRepairRoute => 'مسار الإصلاح';

  @override
  String get accDhDispatchStatus => 'حالة الإرسال';

  @override
  String get accDhTransitElapsed => 'مدة النقل';

  @override
  String get accDhVendorRepairSla => 'مهلة إصلاح المورد';

  @override
  String get accDhSlaUnavailable => 'المهلة غير متاحة';

  @override
  String get accDhVendorSlaStartsOnlyAfterSigned =>
      'تبدأ مهلة المورد فقط بعد الاستلام الموقع للمركبة.';

  @override
  String get accDhTheSlaClockStartsWhenThe =>
      'يبدأ عداد المهلة عندما توقع الورشة على استلام المركبة.';

  @override
  String get accDhRetry => 'إعادة المحاولة';

  @override
  String get accDhDispatchLegsAreNotProvisionedOn =>
      'سجلات الإرسال غير مفعلة في قاعدة البيانات بعد. لا يمكن تسجيل التفاصيل حتى يتم تطبيق الترحيل.';

  @override
  String get accDhVendorContactFieldsAreNotProvisioned =>
      'حقول اتصال المورد غير مفعلة بعد؛ يتم حفظ اسم الورشة فقط.';

  @override
  String get accDhAfterAcceptanceVendorCanAddInspection =>
      'بعد الاستلام يمكن للمورد إضافة تفاصيل الفحص وعرض السعر والقطع والجدول والتقدم في مساحته الخاصة. يُنشأ أمر الشراء فقط بعد مراجعة عرض السعر واعتماده.';

  @override
  String get accDhOpenCaseTimeline => 'فتح سجل القضية';

  @override
  String get accDhOpenWorkshopAssessment => 'فتح تقييم الورشة';

  @override
  String get accDhNotStarted => 'لم تبدأ';

  @override
  String get accDhMet => 'تم الالتزام';

  @override
  String get accDhBreached => 'تم تجاوزها';

  @override
  String get accDhPaused => 'متوقفة';

  @override
  String get accDhRunning => 'جارية';

  @override
  String get accDhCancelled => 'ملغاة';

  @override
  String get accDhStartedNoSlaTarget => 'بدأت، بلا هدف مهلة';

  @override
  String get accDhDestinationAndVendor => 'الوجهة والمورد';

  @override
  String get accDhWorkshopName => 'اسم الورشة';

  @override
  String get accDhCity => 'المدينة';

  @override
  String get accDhVendorContactName => 'اسم جهة الاتصال';

  @override
  String get accDhPhone => 'الهاتف';

  @override
  String get accDhEmail => 'البريد الإلكتروني';

  @override
  String get accDhWorkshopRegistrationTaxNo => 'رقم تسجيل الورشة / الضريبة';

  @override
  String get accDhAssignedVendorInspector => 'مفتش المورد المعين';

  @override
  String get accDhUnassigned => 'غير معين';

  @override
  String get accDhEditVendorDetails => 'تعديل بيانات المورد';

  @override
  String get accDhContactWorkshop => 'الاتصال بالورشة';

  @override
  String get accDhCancel => 'إلغاء';

  @override
  String get accDhSaveVendor => 'حفظ المورد';

  @override
  String get accDhDispatchDetails => 'تفاصيل الإرسال';

  @override
  String get accDhSentBy => 'أرسل بواسطة';

  @override
  String get accDhDeparture => 'المغادرة';

  @override
  String get accDhCarrier => 'الناقل';

  @override
  String get accDhDriver => 'السائق';

  @override
  String get accDhRecoveryVehicle => 'مركبة النقل';

  @override
  String get accDhOrigin => 'نقطة الانطلاق';

  @override
  String get accDhDestination => 'الوجهة';

  @override
  String get accDhEstimatedArrival => 'الوصول المتوقع';

  @override
  String get accDhLiveStatus => 'الحالة الحية';

  @override
  String get accDhRecordDispatch => 'تسجيل الإرسال';

  @override
  String get accDhOdometerKm => 'عداد المسافة (كم)';

  @override
  String get accDhEngineHours => 'ساعات المحرك';

  @override
  String get accDhFuel => 'الوقود %';

  @override
  String get accDhKeys => 'المفاتيح';

  @override
  String get accDhDocumentsSentOnePerLine =>
      'المستندات المرسلة (كل مستند في سطر)';

  @override
  String get accDhAccessoriesChecklistOnePerLine =>
      'الملحقات / قائمة التحقق (كل عنصر في سطر)';

  @override
  String get accDhOutgoingDamagePhotos => 'صور الأضرار عند التسليم';

  @override
  String get accDhOutgoingConditionSignedBy => 'موقع حالة التسليم';

  @override
  String get accDhOutgoingSignature => 'توقيع التسليم';

  @override
  String get accDhSaveDispatch => 'حفظ الإرسال';

  @override
  String get accDhVehicleHandoverCondition => 'حالة تسليم المركبة';

  @override
  String get accDhOdometer => 'عداد المسافة';

  @override
  String get accDhFuel2 => 'الوقود';

  @override
  String get accDhDocumentsSent => 'المستندات المرسلة';

  @override
  String get accDhDocuments => 'مستندات';

  @override
  String get accDhAccessoriesChecklist => 'الملحقات / قائمة التحقق';

  @override
  String get accDhItems => 'عناصر';

  @override
  String get accDhPhotos => 'صور';

  @override
  String get accDhWorkshopReceipt => 'استلام الورشة';

  @override
  String get accDhCompletedByVendor => 'أكملها المورد';

  @override
  String get accDhArrived => 'الوصول';

  @override
  String get accDhReceivedBy => 'المستلم';

  @override
  String get accDhIncomingOdometer => 'عداد المسافة عند الوصول';

  @override
  String get accDhIncomingEngineHours => 'ساعات المحرك عند الوصول';

  @override
  String get accDhIncomingFuel => 'الوقود عند الوصول';

  @override
  String get accDhConditionMatchesDispatch => 'الحالة تطابق التسليم';

  @override
  String get accDhYes => 'نعم';

  @override
  String get accDhNo => 'لا';

  @override
  String get accDhAdditionalDamageRemarks => 'أضرار إضافية / ملاحظات';

  @override
  String get accDhReceivingPhotos => 'صور الاستلام';

  @override
  String get accDhCustodyAccepted => 'تم قبول العهدة';

  @override
  String get accDhVendorReceiverSignature => 'توقيع مستلم المورد';

  @override
  String get accDhSenderDriverSignature => 'توقيع المرسل / السائق';

  @override
  String get accDhCompletedByVendor2 => 'يكملها المورد';

  @override
  String get accDhNoDispatchLegIsRecordedYet =>
      'لم يُسجل إرسال بعد. سجّل الإرسال أولاً؛ يُوقع الاستلام عليه.';

  @override
  String get accDhArrivedDateTime => 'تاريخ / وقت الوصول *';

  @override
  String get accDhReceivedByName => 'المستلم (الاسم) *';

  @override
  String get accDhDesignation => 'الوظيفة *';

  @override
  String get accDhIncomingOdometerKm => 'عداد المسافة عند الوصول';

  @override
  String get accDhIncomingFuel2 => 'الوقود عند الوصول %';

  @override
  String get accDhUploadReceivingPhotos => 'رفع صور الاستلام *';

  @override
  String get accDhUploadSignedHandoverPaper => 'رفع ورقة التسليم الموقعة *';

  @override
  String get accDhVendorReceiverSignature2 => 'توقيع مستلم المورد *';

  @override
  String get accDhSenderDriverSignatureCaptured =>
      'توقيع المرسل / السائق (مسجل)';

  @override
  String get accDhIAcceptCustodyOfThisVehicle => 'أقبل عهدة هذه المركبة';

  @override
  String get accDhSignAndAcceptVehicle => 'التوقيع واستلام المركبة';

  @override
  String get accDhCompleteAllRequiredFieldsToEnable =>
      'أكمل جميع الحقول المطلوبة للتفعيل';

  @override
  String get accDhMissing => 'الناقص';

  @override
  String get accDhArrivedDateTime2 => 'وقت الوصول';

  @override
  String get accDhDesignation2 => 'الوظيفة';

  @override
  String get accDhSignedHandoverPaper => 'ورقة التسليم';

  @override
  String get accDhVendorReceiverSignature3 => 'توقيع المستلم';

  @override
  String get accDhCustodyCheckbox => 'مربع قبول العهدة';

  @override
  String get accDhComplete => 'مكتمل';

  @override
  String get accDhNext => 'التالي';

  @override
  String get accDhPending => 'قيد الانتظار';

  @override
  String get accDhDispatched => 'تم الإرسال';

  @override
  String get accDhArrived2 => 'وصلت';

  @override
  String get accDhSignedAcceptance => 'الاستلام الموقع';

  @override
  String get accDhVendorAssessmentQuotationStarts =>
      'يبدأ تقييم المورد / عرض السعر';

  @override
  String get accDhPick => 'اختيار';

  @override
  String get accDhUseNow => 'الآن';

  @override
  String get accDhAttached => 'مرفقة';

  @override
  String get accDhCamera => 'الكاميرا';

  @override
  String get accDhGallery => 'المعرض';

  @override
  String get accTlAddTimelineNote => 'إضافة ملاحظة';

  @override
  String get accTlNote => 'الملاحظة';

  @override
  String get accTlSaveNote => 'حفظ الملاحظة';

  @override
  String get accTlNotifyParticipants => 'إشعار المشاركين';

  @override
  String get accTlThisLogsTheNotificationOnThe =>
      'يسجل هذا الإشعار في سجل القضية. التسليم للأشخاص يتم عبر محرك إشعارات الخادم.';

  @override
  String get accTlSubject => 'الموضوع';

  @override
  String get accTlMessage => 'الرسالة';

  @override
  String get accTlLogNotification => 'تسجيل الإشعار';

  @override
  String get accTlManageRecipientGroups => 'إدارة مجموعات المستلمين';

  @override
  String get accTlRecipientsAreSetByAdminPer =>
      'يحدد المسؤول المستلمين لكل حدث ودور. المجموعات أدناه هي الأدوار التي يصل إليها كل حدث؛ العضوية من ملفات المستخدمين.';

  @override
  String get accTlVisibility => 'اطلاع';

  @override
  String get accTlTime => 'الوقت';

  @override
  String get accTlBy => 'بواسطة';

  @override
  String get accTlTo => 'إلى';

  @override
  String get accTlStatus => 'الحالة';

  @override
  String get accTlElapsed => 'المدة';

  @override
  String get accTlCaseTimelineNotifications => 'سجل القضية والإشعارات';

  @override
  String get accTlOpen => 'مفتوحة';

  @override
  String get accTlCurrentOwner => 'المسؤول الحالي';

  @override
  String get accTlNextSla => 'المهلة التالية';

  @override
  String get accTlDueIn => 'متبقي للموعد';

  @override
  String get accTlAddTimelineNote2 => 'إضافة ملاحظة للسجل';

  @override
  String get accTlNotifyParticipants2 => 'إشعار المشاركين';

  @override
  String get accTlNotProvisionedYetOnThisDatabase =>
      'غير مفعل بعد في قاعدة البيانات';

  @override
  String get accTlCouldNotBeReadTheFeed => 'تعذرت قراءته؛ السجل لا يتضمنه';

  @override
  String get accTlCommunications => 'المراسلات';

  @override
  String get accTlEvidence => 'الأدلة';

  @override
  String get accTlSlaClocks => 'مهل الخدمة';

  @override
  String get accTlDispatchLeg => 'الإرسال';

  @override
  String get accTlGpsFix => 'موقع GPS';

  @override
  String get accTlTimeline => 'السجل الزمني';

  @override
  String get accTlNotifications => 'الإشعارات';

  @override
  String get accTlParticipants => 'المشاركون';

  @override
  String get accTlAll => 'الكل';

  @override
  String get accTlActions => 'الإجراءات';

  @override
  String get accTlDocuments => 'المستندات';

  @override
  String get accTlSla => 'المهل';

  @override
  String get accTlEmails => 'البريد';

  @override
  String get accTlCompleted => 'مكتمل';

  @override
  String get accTlInTransit => 'قيد النقل';

  @override
  String get accTlNoRecordedEventsForThisFilter =>
      'لا توجد أحداث مسجلة لهذا المرشح.';

  @override
  String get accTlNotificationDeliveryLog => 'سجل تسليم الإشعارات';

  @override
  String get accTlNoNotificationsRecordedForThisCase =>
      'لا توجد إشعارات مسجلة لهذه القضية.';

  @override
  String get accTlTrigger => 'المحفز';

  @override
  String get accTlRecipients => 'المستلمون';

  @override
  String get accTlChannel => 'القناة';

  @override
  String get accTlShowStatus => 'عرض الحالة';

  @override
  String get accTlViewAllNotifications => 'عرض جميع الإشعارات';

  @override
  String get accTlManageRecipientGroups2 => 'إدارة مجموعات المستلمين';

  @override
  String get accTlRecipientsAreSetByAdminPer2 =>
      'يحدد المسؤول المستلمين لكل حدث ودور.';

  @override
  String get accTlParticipantsAndOwnership => 'المشاركون والمسؤولية';

  @override
  String get accTlBy2 => 'بواسطة';

  @override
  String get accTlTo2 => 'إلى';

  @override
  String get accTlSlaMet => 'تم الالتزام بالمهلة';

  @override
  String get accDhChangeNotSaved => 'تعذر حفظ التغيير. حاول مرة أخرى.';

  @override
  String get accDhContactOpenFailed =>
      'تعذر فتح جهة اتصال الورشة على هذا الجهاز.';

  @override
  String get accDhRecordDepartureFirst => 'سجل وقت المغادرة أولاً.';

  @override
  String get accTlLoadFailed => 'تعذر تحميل السجل. حاول مرة أخرى.';

  @override
  String accTlOverdueBy(String elapsed) {
    return 'متأخر $elapsed';
  }

  @override
  String tyreMockRecordsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count إطار',
      many: '$count إطارًا',
      few: '$count إطارات',
      two: 'إطاران',
      one: 'إطار واحد',
      zero: 'لا توجد إطارات',
    );
    return '$_temp0';
  }

  @override
  String get tyreMockTabAll => 'الكل';

  @override
  String get tyreMockTabInstalled => 'مركّب';

  @override
  String get tyreMockTabRemoved => 'مُزال';

  @override
  String get tyreMockTabScrapped => 'مُتلف';

  @override
  String get tyreMockShowingInstalled => 'عرض الإطارات المركّبة';

  @override
  String get tyreMockShowingRemoved => 'عرض الإطارات المُزالة';

  @override
  String get tyreMockShowingScrapped => 'عرض الإطارات المُتلفة';

  @override
  String get tyreMockShowingAll => 'عرض جميع الإطارات';

  @override
  String tyreMockLoadedAt(String time) {
    return 'تم التحميل $time';
  }

  @override
  String get tyreMockSortTooltip => 'ترتيب';

  @override
  String get tyreMockSortNewest => 'الأحدث تركيبًا';

  @override
  String get tyreMockSortOldest => 'الأقدم تركيبًا';

  @override
  String tyreMockSitePill(String value) {
    return 'الموقع: $value';
  }

  @override
  String tyreMockRiskPill(String value) {
    return 'المخاطر: $value';
  }

  @override
  String get tyreMockMetricFitted => 'تاريخ التركيب';

  @override
  String get tyreMockMetricRemoved => 'تاريخ الإزالة';

  @override
  String get tyreMockMetricTread => 'عمق النقشة';

  @override
  String get tyreMockMetricKmRun => 'الكيلومترات المقطوعة';

  @override
  String tyreMockKmValue(String value) {
    return '$value كم';
  }

  @override
  String tyreMockHoursValue(String value) {
    return '$value ساعة';
  }

  @override
  String get tyreMockScanSerial => 'مسح الرقم التسلسلي للإطار';

  @override
  String get tyreMockInspectionTitle => 'فحص الإطارات';

  @override
  String get tyreMockInspectionProgress => 'تقدم الفحص';

  @override
  String tyreMockProgressComplete(int percent) {
    return 'مكتمل بنسبة $percent%';
  }

  @override
  String get tyreMockMachineMeter => 'عداد الآلة';

  @override
  String get tyreMockPreviousTyre => 'الإطار السابق';

  @override
  String get tyreMockNextTyre => 'الإطار التالي';

  @override
  String get fleetMockClassVehicles => 'المركبات';

  @override
  String get fleetMockClassPlant => 'المعدات والآلات';

  @override
  String get fleetMockClassStationary => 'ثابتة';

  @override
  String fleetMockActiveAssets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أصول نشطة',
      one: 'أصل نشط واحد',
      zero: 'لا توجد أصول نشطة',
    );
    return '$_temp0';
  }

  @override
  String get fleetMockScopeAllSites => 'جميع المواقع المصرح بها';

  @override
  String get fleetMockScopeAllCountries => 'جميع الدول';

  @override
  String get fleetMockScanAssetQr => 'مسح رمز الأصل';

  @override
  String get fleetMockTabTimeline => 'السجل الزمني';

  @override
  String get fleetMockTabCosts => 'التكاليف';

  @override
  String get fleetMockPeriodYtd => 'منذ بداية العام';

  @override
  String get fleetMockPeriod12m => 'آخر 12 شهرًا';

  @override
  String get fleetMockPeriod90d => 'آخر 90 يومًا';

  @override
  String get fleetMockPeriod30d => 'آخر 30 يومًا';

  @override
  String get fleetMockTimelineAll => 'جميع الأحداث';

  @override
  String get fleetMockTimelineWorkOrders => 'أوامر العمل';

  @override
  String get fleetMockTimelineInspections => 'الفحوصات';

  @override
  String get fleetMockTimelineWashes => 'الغسيل';

  @override
  String get fleetMockTimelineTyres => 'الإطارات';

  @override
  String get fleetMockTimelineAccidents => 'الحوادث';

  @override
  String get fleetMockEventWorkOrder => 'تم فتح بطاقة عمل';

  @override
  String get fleetMockEventInspection => 'فحص الإطارات';

  @override
  String get fleetMockEventWash => 'غسيل المركبة';

  @override
  String get fleetMockEventTyreFitted => 'تم تركيب إطار';

  @override
  String get fleetMockEventTyreRemoved => 'تمت إزالة إطار';

  @override
  String get fleetMockEventAccident => 'تم الإبلاغ عن حادث';

  @override
  String fleetMockEventPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صور',
      one: 'صورة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get fleetMockTimelineEmptyTitle => 'لا يوجد سجل في هذه الفترة';

  @override
  String get fleetMockTimelineEmptyBody =>
      'لم يتم تسجيل أي شيء لهذا الأصل في الفترة المحددة.';

  @override
  String get fleetMockTimelinePartial =>
      'تعذر تحميل جزء من السجل. قد تكون القائمة غير مكتملة.';

  @override
  String get fleetMockSnapshotTitle => 'ملخص مالي';

  @override
  String get fleetMockOpenFinReport => 'فتح التقرير المالي الكامل';

  @override
  String get fleetMockFinReportTitle => 'التقرير المالي';

  @override
  String fleetMockFinScopeNote(String currency) {
    return 'تقرير لأصل واحد، القيم معروضة بعملة $currency فقط';
  }

  @override
  String fleetMockFinVsYear(String year) {
    return 'مقارنة بنفس الفترة من $year';
  }

  @override
  String get fleetMockFinTotalOperating => 'إجمالي تكلفة التشغيل';

  @override
  String get fleetMockFinMaintenance => 'الصيانة';

  @override
  String get fleetMockFinCostPerKm => 'التكلفة لكل كم';

  @override
  String get fleetMockFinCostPerHour => 'التكلفة لكل ساعة تشغيل';

  @override
  String get fleetMockFinDowntime => 'فترة التوقف';

  @override
  String fleetMockFinHours(String hours) {
    return '$hours ساعة';
  }

  @override
  String get fleetMockFinNotMeasurable => 'غير قابل للقياس';

  @override
  String get fleetMockFinNoKmReadings => 'يتطلب قراءتين للعداد في الفترة';

  @override
  String get fleetMockFinNotRecorded => 'غير مسجل';

  @override
  String get fleetMockFinNoComparison => 'لا توجد بيانات للمقارنة';

  @override
  String get fleetMockFinCostTrend => 'اتجاه التكلفة';

  @override
  String fleetMockFinMonthlyCost(String currency) {
    return 'التكلفة الشهرية ($currency)';
  }

  @override
  String get fleetMockFinComposition => 'تركيبة التكلفة';

  @override
  String get fleetMockFinBucketParts => 'قطع الغيار';

  @override
  String get fleetMockFinBucketLubricants => 'الزيوت ومواد التشحيم';

  @override
  String get fleetMockFinBucketTyres => 'الإطارات';

  @override
  String get fleetMockFinBucketLabour => 'العمالة';

  @override
  String get fleetMockFinRecentEntries => 'أحدث قيود التكلفة';

  @override
  String fleetMockFinViewAll(int count) {
    return 'عرض جميع قيود التكلفة ($count)';
  }

  @override
  String get fleetMockFinShowFewer => 'عرض أقل';

  @override
  String fleetMockFinLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count بنود',
      one: 'بند واحد',
    );
    return '$_temp0';
  }

  @override
  String get fleetMockFinExport => 'تصدير التقرير';

  @override
  String get fleetMockFinExportError => 'تعذر تصدير التقرير. حاول مرة أخرى.';

  @override
  String get fleetMockFinNoCostTitle => 'لا توجد تكاليف مسجلة';

  @override
  String get fleetMockFinNoCostBody =>
      'لم يتم تسجيل أي بنود مصروفات أو عمالة لهذا الأصل في الفترة المحددة.';

  @override
  String get fleetMockFinMixedTitle => 'أكثر من عملة';

  @override
  String fleetMockFinMixedBody(String currencies) {
    return 'تستخدم بنود تكلفة هذا الأصل العملات $currencies. لا تُجمع المبالغ عبر عملات مختلفة. اختر دولة واحدة لعرض أرقامها.';
  }

  @override
  String get fleetMockFinLabourMissing =>
      'لم يتم تضمين العمالة من بطاقات العمل.';

  @override
  String get fleetMockFinSourceNote =>
      'قطع الغيار والزيوت والإطارات من سجل المصروفات. العمالة وفترة التوقف من بطاقات العمل. لا توجد ميزانية مسجلة لهذا الأصل.';

  @override
  String get fleetMockFinMeters => 'العدادات خلال الفترة';

  @override
  String get fleetMockFinDistance => 'المسافة';

  @override
  String get fleetMockFinRunningHours => 'ساعات التشغيل';

  @override
  String get myWorkAllSites => 'كل المواقع المخصصة';

  @override
  String myWorkAnswered(int answered, int total) {
    return 'تمت الإجابة على $answered/$total';
  }

  @override
  String get myWorkApprovalQueues => 'قوائم الاعتماد';

  @override
  String get myWorkAssignedTo => 'مسند إلى';

  @override
  String get myWorkChecklistApprovals => 'اعتمادات قوائم الفحص العامة';

  @override
  String get myWorkCompletedEmpty => 'لا يوجد عمل مكتمل بعد';

  @override
  String myWorkContentAvailable(String languages) {
    return 'المحتوى متوفر بـ $languages';
  }

  @override
  String get myWorkContentLanguage => 'لغة محتوى قائمة الفحص';

  @override
  String get myWorkDayEmpty => 'لا يوجد شيء مخطط لهذا اليوم';

  @override
  String get myWorkDraftSaved => 'تم حفظ المسودة';

  @override
  String myWorkDueOn(String date) {
    return 'مستحق في $date';
  }

  @override
  String get myWorkDueToday => 'مستحق اليوم';

  @override
  String get myWorkEmptyBody => 'يظهر هنا العمل المسند إليك أو إلى دورك.';

  @override
  String get myWorkEmptyFiltered => 'لا يوجد عمل يطابق هذا الفلتر';

  @override
  String get myWorkEmptyTitle => 'لا يوجد شيء مسند';

  @override
  String get myWorkFieldPlanTitle => 'خطة العمل الميداني لليوم';

  @override
  String get myWorkFilterAll => 'كل الأنواع';

  @override
  String get myWorkFilterTooltip => 'التصفية حسب النوع';

  @override
  String get myWorkHistory => 'عرض سجل عملي';

  @override
  String get myWorkInspectionApprovals => 'اعتمادات فحص الإطارات';

  @override
  String get myWorkKindChecklist => 'قائمة فحص';

  @override
  String get myWorkKindCorrective => 'إجراء تصحيحي';

  @override
  String get myWorkKindDraft => 'مسودة قائمة فحص';

  @override
  String get myWorkKindInspection => 'فحص الإطارات';

  @override
  String get myWorkKindWorkOrder => 'أمر عمل';

  @override
  String myWorkLateDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String myWorkLateHours(int count) {
    return '$count س';
  }

  @override
  String myWorkLateMinutes(int count) {
    return '$count د';
  }

  @override
  String get myWorkLoadError => 'تعذر تحميل عملي الآن.';

  @override
  String get myWorkNoDueDate => 'لا يوجد تاريخ استحقاق';

  @override
  String get myWorkNotRecorded => 'غير مسجل';

  @override
  String get myWorkOverdueBy => 'متأخر بمقدار';

  @override
  String myWorkPartial(String sources) {
    return 'تعذر التحقق من بعض العمل: $sources.';
  }

  @override
  String get myWorkPriority => 'الأولوية';

  @override
  String get myWorkReportIssue => 'الإبلاغ عن مشكلة';

  @override
  String get myWorkResume => 'استئناف';

  @override
  String get myWorkRetry => 'إعادة المحاولة';

  @override
  String get myWorkSearchHint => 'ابحث عن مهمة أو أصل أو موقع';

  @override
  String get myWorkSearchTooltip => 'بحث';

  @override
  String get myWorkSectionComingUp => 'القادم';

  @override
  String get myWorkSectionCompleted => 'مكتمل';

  @override
  String get myWorkSectionDueToday => 'مستحق اليوم';

  @override
  String get myWorkSectionInProgress => 'قيد التنفيذ';

  @override
  String get myWorkSectionOverdue => 'متأخر';

  @override
  String get myWorkSectionWorkOrders => 'أوامر العمل';

  @override
  String get myWorkSourceApprovals => 'قوائم الاعتماد';

  @override
  String get myWorkSourceChecklists => 'قوائم الفحص';

  @override
  String get myWorkSourceCorrective => 'الإجراءات التصحيحية';

  @override
  String get myWorkSourceDrafts => 'المسودات على هذا الجهاز';

  @override
  String get myWorkSourcePlans => 'خطط الفحص';

  @override
  String get myWorkSourceWorkOrders => 'أوامر العمل';

  @override
  String get myWorkStart => 'ابدأ';

  @override
  String get myWorkStartInspection => 'بدء الفحص';

  @override
  String get myWorkStatAssigned => 'مسند';

  @override
  String get myWorkStatCompleted => 'مكتمل';

  @override
  String get myWorkStatDueToday => 'مستحق اليوم';

  @override
  String get myWorkStatOverdue => 'متأخر';

  @override
  String get myWorkStatTasks => 'المهام';

  @override
  String get myWorkStateCompleted => 'مكتمل';

  @override
  String get myWorkStateDueToday => 'مستحق اليوم';

  @override
  String get myWorkStateInProgress => 'قيد التنفيذ';

  @override
  String get myWorkStateOverdue => 'متأخر';

  @override
  String get myWorkStateUpcoming => 'قادم';

  @override
  String get myWorkStatus => 'الحالة';

  @override
  String myWorkSyncPending(int count) {
    return '$count بانتظار المزامنة';
  }

  @override
  String get myWorkTabAssigned => 'مسند';

  @override
  String get myWorkTabCompleted => 'مكتمل';

  @override
  String get myWorkTabInProgress => 'قيد التنفيذ';

  @override
  String get myWorkTasksTitle => 'مهامي';

  @override
  String get myWorkTyreWorkflowTag => 'سير عمل متخصص للإطارات';

  @override
  String get myWorkView => 'عرض';

  @override
  String get clMockDueNow => 'مستحق الآن';

  @override
  String get clMockDueTomorrow => 'مستحق غدًا';

  @override
  String clMockDueOn(String date) {
    return 'مستحق في $date';
  }

  @override
  String get clMockCadenceDaily => 'يومي';

  @override
  String get clMockCadenceWeekly => 'أسبوعي';

  @override
  String get clMockCadenceMonthly => 'شهري';

  @override
  String clMockCadenceEveryDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'كل $count يوم',
      one: 'كل يوم',
    );
    return '$_temp0';
  }

  @override
  String get clMockMeterRowTitle => 'قراءة العداد وساعات التشغيل';

  @override
  String clMockMeterLastRecorded(String date) {
    return 'آخر تسجيل $date';
  }

  @override
  String get clMockMeterNoReading => 'لم تُسجل أي قراءة بعد';

  @override
  String get clMockMeterRecord => 'تسجيل';

  @override
  String get clMockPendingApproval => 'بانتظار الموافقة';

  @override
  String get clMockAwaitingYourApproval => 'بانتظار موافقتك';

  @override
  String get clMockReviewerLabel => 'المراجع';

  @override
  String clMockSubmittedOn(String date) {
    return 'أُرسلت $date';
  }

  @override
  String clMockFilledBy(String name) {
    return 'عبّأها $name';
  }

  @override
  String get clMockOperatorSignatureCaptured => 'تم التقاط توقيع المشغل';

  @override
  String get clMockOperatorSignatureMissing => 'لا يوجد توقيع للمشغل';

  @override
  String get clMockRungInProgress => 'قيد التنفيذ';

  @override
  String get clMockRungPending => 'معلّق';

  @override
  String get clMockInspectionOutcome => 'نتيجة الفحص';

  @override
  String get clMockPass => 'ناجح';

  @override
  String get clMockFail => 'فشل';

  @override
  String get clMockNotApplicable => 'غير منطبق';

  @override
  String get clMockNoChecksScored => 'لا تحتوي هذه الورقة على بنود نجاح أو فشل';

  @override
  String get clMockRequiredFields => 'الحقول المطلوبة';

  @override
  String get clMockPhotos => 'الصور';

  @override
  String get clMockSignatures => 'التواقيع';

  @override
  String get clMockFindingsTitle => 'ملاحظات تحتاج إلى مراجعة';

  @override
  String clMockFindingNote(String note) {
    return 'ملاحظة: $note';
  }

  @override
  String clMockPhotosAttached(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صور مرفقة',
      one: 'صورة واحدة مرفقة',
      zero: 'لا توجد صور مرفقة',
    );
    return '$_temp0';
  }

  @override
  String get clMockSectionGeneral => 'عام';

  @override
  String clMockSectionFindings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ملاحظات',
      one: 'ملاحظة واحدة',
    );
    return '$_temp0';
  }

  @override
  String clMockSectionPassed(int passed, int total) {
    return '$passed/$total ناجح';
  }

  @override
  String get clMockSectionComplete => 'مكتمل';

  @override
  String clMockSectionAnswered(int answered, int total) {
    return '$answered/$total مُجاب';
  }

  @override
  String get clMockViewAllAnswers => 'عرض كل إجابات القائمة';

  @override
  String get clMockHideAllAnswers => 'إخفاء إجابات القائمة';

  @override
  String get clMockReviewerAction => 'إجراء المراجع';

  @override
  String get clMockDecisionNote => 'ملاحظة القرار';

  @override
  String get clMockDecisionNoteHint => 'مطلوبة عند الإرجاع للتصحيح';

  @override
  String get clMockReturnForCorrection => 'إرجاع للتصحيح';

  @override
  String get clMockApprove => 'موافقة';

  @override
  String get clMockApproveNeeds => 'وقّع وأدخل اسمك للموافقة';

  @override
  String get clMockDecisionRecorded =>
      'يُسجل القرار والملاحظة والتوقيع والوقت.';

  @override
  String get clMockSavedSignatureApplied =>
      'تم إدراج توقيعك المحفوظ. ما زالت الموافقة تتطلب ضغطتك.';

  @override
  String get clMockProfileVerified => 'حساب موثّق';

  @override
  String get clMockPendingDrafts => 'مسودات معلّقة';

  @override
  String get clMockActiveSite => 'الموقع النشط';

  @override
  String get clMockCountryCurrency => 'الدولة والعملة';

  @override
  String get clMockRolesAccess => 'أدواري وصلاحياتي';

  @override
  String clMockModuleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count وحدات',
      one: 'وحدة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get clMockChecklistLanguage => 'لغة محتوى القوائم';

  @override
  String get clMockChecklistLanguageCaption => 'مستقلة عن لغة التطبيق';

  @override
  String get clMockSectionSecurity => 'الأمان والهوية';

  @override
  String get clMockSavedSignature => 'توقيعي المحفوظ';

  @override
  String get clMockSignatureNotSaved => 'غير محفوظ';

  @override
  String get clMockSignatureCaptured => 'محفوظ';

  @override
  String clMockSignatureCapturedOn(String date) {
    return 'محفوظ · حُدّث $date';
  }

  @override
  String get clMockSignatureSheetHint =>
      'تملأ شاشات الموافقة هذا نيابةً عنك، وتبقى أنت من يضغط على موافقة.';

  @override
  String get clMockSignatureSave => 'حفظ كتوقيعي';

  @override
  String get clMockSignatureRemove => 'إزالة التوقيع المحفوظ';

  @override
  String get clMockSignatureRemoveTitle => 'هل تريد إزالة توقيعك المحفوظ؟';

  @override
  String get clMockSignatureRemoveMessage =>
      'ستبدأ الموافقات بمربع توقيع فارغ حتى تحفظ توقيعًا جديدًا.';

  @override
  String get clMockSignatureSaveFailed =>
      'تعذّر تحديث توقيعك. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get clMockOfflineDrafts => 'المسودات دون اتصال';

  @override
  String clMockDraftsStored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count محفوظة على هذا الجهاز',
      one: 'مسودة واحدة محفوظة على هذا الجهاز',
      zero: 'لا يوجد',
    );
    return '$_temp0';
  }

  @override
  String myWorkFixIncomplete(String sources) {
    return 'تم تحميل جزء فقط من $sources الخاصة بك، لذا قد يكون بعض العمل مفقودًا.';
  }

  @override
  String get assetsFixFinIncompleteTitle => 'الأرقام غير مكتملة';

  @override
  String assetsFixFinIncompleteBody(int n) {
    return 'الأرقام غير مكتملة: تم تسجيل أكثر من $n قيد لهذا الأصل في هذه الفترة، لذلك لا تُعرض الإجماليات. اختر فترة أقصر.';
  }

  @override
  String get clFixMeterUnreadable => 'تعذر التحقق من آخر قراءة';

  @override
  String get assetsFixFinUnlabelledTitle => 'العملة غير مسجلة';

  @override
  String assetsFixFinUnlabelledBody(int n) {
    return 'بنود التكلفة بدون عملة في هذه الفترة: $n. لا تُعرض الإجماليات لأن عملتها غير معروفة.';
  }

  @override
  String assetsFixChartSummary(int months, String month, String value) {
    return 'مخطط التكلفة الشهرية، $months شهر. أعلى شهر: $month، $value.';
  }

  @override
  String assetsFixChartSummaryEmpty(int months) {
    return 'مخطط التكلفة الشهرية، $months شهر. لا توجد تكلفة مسجلة.';
  }

  @override
  String get profileFixSignatureCouldNotCheck => 'تعذّر التحقق';

  @override
  String get profileFixSignatureRemoveFailed =>
      'تعذّرت إزالة توقيعك. تحقّق من الاتصال وحاول مرة أخرى.';

  @override
  String get designAccZoneArea => 'المنطقة';

  @override
  String get designAccZoneDamageType => 'نوع الضرر';

  @override
  String get designAccZoneLevel => 'المستوى';

  @override
  String get designAccZoneCorrectionNote => 'ملاحظة التصحيح (اختيارية)';

  @override
  String get designAccZoneNote => 'ملاحظة (اختيارية)';

  @override
  String get designAccZonePhotoUpdateFailed => 'تعذر تحديث صور الضرر عن قرب.';

  @override
  String get designAccZoneSelectedArea => 'المنطقة المحددة';

  @override
  String designAccZoneSelectedAreaNumber(int number) {
    return 'المنطقة المحددة $number';
  }

  @override
  String get designAccZoneFinderSuggestion => 'اقتراح Finder';

  @override
  String get designAccZoneConfirm => 'تأكيد';

  @override
  String get designAccZoneCorrect => 'تصحيح';

  @override
  String get designAccZoneConfirmedByReporter => 'تم التأكيد بواسطة المبلّغ';

  @override
  String get designAccZoneCorrectedByReporter => 'تم التصحيح بواسطة المبلّغ';

  @override
  String get designAccZoneCloseUpPhotos => 'صور الضرر عن قرب';

  @override
  String get designAccZoneAddedFromEvidence => 'تُضاف من خطوة الأدلة';

  @override
  String designAccZoneAttachedCount(int count) {
    return '$count مرفقة';
  }

  @override
  String get designAccZoneAddCloseUp => 'إضافة صورة قريبة';

  @override
  String get designAccZoneAddAnother => 'إضافة أخرى';

  @override
  String get designAccZoneSaveAndContinue => 'حفظ المنطقة والمتابعة';

  @override
  String get designAccZoneRemove => 'إزالة';

  @override
  String get designAccZoneSaveMarked => 'حفظ المنطقة المحددة';

  @override
  String get designAccDamageTypeDent => 'انبعاج';

  @override
  String get designAccDamageTypeScratch => 'خدش';

  @override
  String get designAccDamageTypeCracked => 'متشقق';

  @override
  String get designAccDamageTypeBroken => 'مكسور';

  @override
  String get designAccDamageTypeMissing => 'مفقود';

  @override
  String get designAccDamageTypeBent => 'منحنٍ';

  @override
  String get designAccDamageTypeOther => 'أخرى';

  @override
  String designAccReportStepLead(int step) {
    return 'الخطوة $step';
  }

  @override
  String designAccReportStepTail(int total, String label) {
    return ' من $total: $label';
  }

  @override
  String get designAccReportStepIdentifyAsset => 'تحديد الأصل';

  @override
  String get designAccReportStepIncident => 'تفاصيل الحادث';

  @override
  String get designAccReportStepPeople => 'الأشخاص والجهات الرسمية';

  @override
  String get designAccReportStepDamage => 'تحديد الضرر';

  @override
  String get designAccReportStepEvidence => 'الأدلة';

  @override
  String get designAccReportStepDocuments => 'المستندات';

  @override
  String get designAccReportStepReview => 'المراجعة والإرسال';

  @override
  String get designAccReportStepDone => 'مكتملة';

  @override
  String get designAccReportStepCurrent => 'الخطوة الحالية';

  @override
  String get designAccReportStepTodo => 'لم تبدأ';

  @override
  String get accClaimTitle => 'تسجيل مطالبة التأمين';

  @override
  String get accClaimRouteInternal => 'تقييم الإصلاح في الورشة الداخلية';

  @override
  String get accClaimRouteOnSite => 'تقييم الإصلاح في الموقع';

  @override
  String get accClaimDocAccidentReport => 'تقرير الحادث PDF';

  @override
  String get accClaimDocFleetValidation => 'تحقق الأسطول';

  @override
  String get accClaimDocWorkshopAssessment => 'تقييم الورشة PDF';

  @override
  String get accClaimDocDamagePhotos => 'صور الأضرار';

  @override
  String get accClaimDocPoliceNajm => 'تقرير الشرطة / نجم';

  @override
  String get accClaimDocRegistration => 'استمارة المركبة';

  @override
  String get accClaimDocLicence => 'رخصة القيادة';

  @override
  String get accClaimDocPolicy => 'وثيقة التأمين';

  @override
  String get accClaimDocReceived => 'مستلم';

  @override
  String get accClaimDocMissing => 'مفقود';

  @override
  String accClaimDocCount(int count) {
    return 'تم استلام $count';
  }

  @override
  String accClaimProgress(int received, int total) {
    return '$received من $total من المستندات المطلوبة';
  }

  @override
  String get accClaimLockedHint => 'أكمل جميع المستندات المطلوبة للتفعيل';

  @override
  String get accClaimNumberPending => 'يضاف عند إصداره من شركة التأمين';

  @override
  String get accClaimNumberOptional =>
      'رقم المطالبة لدى شركة التأمين (اختياري)';

  @override
  String get accClaimEditDetails => 'تعديل تفاصيل المطالبة';

  @override
  String get accClaimDoneEditing => 'انتهى التعديل';

  @override
  String get accClaimStatus => 'حالة المطالبة';

  @override
  String get accClaimStatusNotRegistered => 'غير مسجلة';

  @override
  String get accClaimStatusRegistered => 'مسجلة';

  @override
  String get accClaimUpdateRecoveryLink => 'تحديث مبلغ الاسترداد';

  @override
  String get accClaimSourceInsurer => 'شركة التأمين';

  @override
  String get accClaimSourceThirdParty => 'طرف ثالث';

  @override
  String get accClaimSourceDriver => 'السائق';

  @override
  String get accClaimSourceOther => 'أخرى';

  @override
  String accClaimNotifyPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count شخصًا',
      few: '$count أشخاص',
      two: 'شخصان',
      one: 'شخص واحد',
    );
    return '$_temp0';
  }

  @override
  String get accClaimNotifyVisibility => 'للاطلاع';

  @override
  String get accClaimTeamFleet => 'الأسطول';

  @override
  String get accClaimTeamWorkshop => 'الورشة';

  @override
  String get accClaimTeamInsurance => 'التأمين';

  @override
  String get accClaimTeamCommandCenter => 'مركز القيادة';

  @override
  String get accClaimTeamPmvManager => 'مدير المركبات';

  @override
  String get accClaimRegisterShort => 'تسجيل المطالبة';

  @override
  String accClaimRegisterConfirmNoNumber(String insurer, String policyNo) {
    return 'سيتم تسجيل المطالبة لدى $insurer بموجب الوثيقة $policyNo على الحالة. أضف رقم المطالبة عند إصداره من شركة التأمين. لا يمكن التراجع عن ذلك من التطبيق.';
  }

  @override
  String get accClaimRegisteredNoNumberSnack =>
      'تم تسجيل المطالبة لدى شركة التأمين.';

  @override
  String accRptPlateChip(String plate) {
    return 'اللوحة $plate';
  }

  @override
  String get accRptSelectedAsset => 'الأصل المحدد';

  @override
  String get accRptReadOnly => 'للقراءة فقط';

  @override
  String get accRptIncidentSiteInfo =>
      'موقع الحادث هو المكان الذي وقع فيه الحادث. يسجل بشكل منفصل ولا ينسخ أبدا من الموقع الأساسي للأصل.';

  @override
  String get accRptSelectIncidentSite => 'اختر موقع الحادث / المكان';

  @override
  String get accRptSiteSheetTitle => 'موقع الحادث / المكان';

  @override
  String get accRptSiteSheetHint => 'ابحث عن موقع في الأسطول أو اكتب مكانا';

  @override
  String accRptUseTypedSite(String site) {
    return 'استخدم \"$site\"';
  }

  @override
  String get accRptFleetSites => 'مواقع الأسطول';

  @override
  String get accRptNoFleetSites =>
      'لا يوجد موقع مطابق في الأسطول. اكتب الموقع أو المكان أعلاه.';

  @override
  String get accRptScanAsset => 'امسح رمز QR / الباركود للأصل';

  @override
  String get accRptScanHint =>
      'وجه الكاميرا نحو رمز QR أو الباركود الموجود على الأصل.';

  @override
  String get accRptScanCameraUnavailable =>
      'الكاميرا غير متاحة. اكتب رمز الأصل أدناه بدلا من ذلك.';

  @override
  String get accRptScanTypeCode => 'أو اكتب رمز الأصل';

  @override
  String get accRptScanFindAsset => 'ابحث عن الأصل';

  @override
  String accRptScanNotFound(String code) {
    return '$code لا يطابق أصلا واحدا في الأسطول. اختره من النتائج أدناه.';
  }

  @override
  String get accRptTitle => 'الإبلاغ عن حادث';

  @override
  String get accountDeletionCopyCatalog =>
      'title=حذف حسابي~subtitle=طلب حذف حسابك وبياناتك الشخصية~intro=يؤدي هذا إلى إرسال طلب إلى المسؤول لحذف حسابك والبيانات الشخصية المرتبطة به. لا يتم حذف حسابك على الفور.~what=يتم إلغاء وصولك إلى التطبيق عند الطلب. تُحذف بيانات ملفك الشخصي؛ وقد يتم الاحتفاظ ببعض سجلات الأسطول التي أُنشئت لمؤسستك كسجلات تجارية أو تدقيقية مع إزالة هويتك منها.~timeline=تكتمل الطلبات المؤكدة خلال نحو 30 يومًا.~reason=السبب (اختياري)~confirm=اكتب DELETE للتأكيد~word=DELETE~submit=إرسال طلب الحذف~cancel=إلغاء~successTitle=تم إرسال الطلب~successBody=تم تسجيل طلب حذف حسابك. سيقوم المسؤول بتنفيذه خلال نحو 30 يومًا.~errorTitle=تعذّر إرسال الطلب~mismatch=اكتب DELETE تمامًا للتأكيد.~unavailable=حذف الحساب غير متاح حاليًا. يرجى مراسلتنا بالبريد لطلب الحذف.~failed=تعذّر إرسال طلبك. يرجى المحاولة مرة أخرى.~ok=حسنًا';

  @override
  String get homeOperationalSummary => 'الملخص التشغيلي';

  @override
  String get homeInspectionsDue => 'فحوصات مستحقة';

  @override
  String get homeTyresNeedAttention => 'إطارات تحتاج إلى اهتمام';

  @override
  String get homeApprovalsAwaitingYou => 'موافقات بانتظارك';

  @override
  String homePlanMoreToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أخرى اليوم',
      one: 'واحد آخر اليوم',
      zero: 'لا شيء آخر اليوم',
    );
    return '$_temp0';
  }

  @override
  String get profileAssignedTasks => 'المهام المسندة';

  @override
  String get profileMyActivity => 'نشاطي';

  @override
  String get tyreRecordsExportAction => 'تصدير';

  @override
  String get tyreRecordsExportStatus => 'الحالة';

  @override
  String tyreRecordsExportNote(int shown, int total) {
    return '$shown من $total سجل إطار محمّل على هذا الجهاز';
  }

  @override
  String get tyreRecordsExportError =>
      'تعذر إنشاء ملف التصدير. يرجى المحاولة مرة أخرى.';

  @override
  String get fleet360TabDocuments => 'المستندات';

  @override
  String fleet360AlertServiceDueKm(String km) {
    return 'الصيانة مستحقة بعد $km كم';
  }

  @override
  String fleet360AlertServiceDueHours(String hours) {
    return 'الصيانة مستحقة بعد $hours ساعة';
  }

  @override
  String fleet360AlertServiceDueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'الصيانة مستحقة بعد $days يوم',
      one: 'الصيانة مستحقة غداً',
      zero: 'الصيانة مستحقة اليوم',
    );
    return '$_temp0';
  }

  @override
  String get fleet360AlertServiceOverdue => 'الصيانة متأخرة';

  @override
  String fleet360AlertTyreActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count إجراءات إطارات',
      one: 'إجراء إطار واحد',
    );
    return '$_temp0';
  }

  @override
  String get fleet360EventInspectionDone => 'اكتمل فحص الإطارات';

  @override
  String get fleet360EventWashDone => 'اكتمل الغسيل';

  @override
  String fleet360EventTyreFittedAt(String position) {
    return 'تم تركيب إطار في $position';
  }

  @override
  String fleet360EventTyreRemovedFrom(String position) {
    return 'تمت إزالة إطار من $position';
  }

  @override
  String fleet360EventSerial(String serial) {
    return 'الرقم التسلسلي: $serial';
  }

  @override
  String fleet360EventAccidentCase(String reference) {
    return 'حالة الحادث $reference';
  }

  @override
  String fleet360EventAccidentCaseClosed(String reference) {
    return 'تم إغلاق حالة الحادث $reference';
  }

  @override
  String fleet360SnapshotTitle(String year) {
    return 'اللمحة المالية، $year حتى تاريخه';
  }

  @override
  String get fleet360TotalMaintenance => 'إجمالي الصيانة';

  @override
  String get fleet360BucketExternal => 'إصلاحات خارجية';

  @override
  String get fleet360ShareError => 'تعذرت مشاركة الملخص. حاول مرة أخرى.';

  @override
  String get fleet360DocRegistration => 'التسجيل';

  @override
  String get fleet360DocInsurance => 'التأمين';

  @override
  String get fleet360DocOperatingCard => 'بطاقة التشغيل';

  @override
  String get fleet360DocDriverLicence => 'رخصة السائق';

  @override
  String fleet360DocIssued(String date) {
    return 'صدر في $date';
  }

  @override
  String fleet360DocExpires(String date) {
    return 'ينتهي في $date';
  }

  @override
  String get fleet360DocExpired => 'منتهي';

  @override
  String get fleet360DocExpiringSoon => 'ينتهي قريباً';

  @override
  String get fleet360DocValid => 'ساري';

  @override
  String get fleet360DocNoExpiry => 'لا يوجد تاريخ انتهاء مسجل';

  @override
  String get fleet360DocsEmptyTitle => 'لا توجد مستندات مسجلة';

  @override
  String get fleet360DocsEmptyBody =>
      'لا توجد تفاصيل تسجيل أو تأمين أو بطاقة تشغيل أو رخصة مسجلة لهذا الأصل.';

  @override
  String get inspectionModuleTyre => 'فحص الإطارات';

  @override
  String get inspectionModuleMachine => 'فحص المعدة';

  @override
  String get fleetListDueSoon => 'مستحق قريبا';

  @override
  String get fleetListDueSoonUnavailable => 'تعذر التحقق من البنود المستحقة';

  @override
  String get fleetListFiltersTitle => 'عوامل التصفية';

  @override
  String fleetListFiltersActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'عوامل التصفية، $count مفعلة',
      one: 'عوامل التصفية، 1 مفعل',
      zero: 'عوامل التصفية',
    );
    return '$_temp0';
  }

  @override
  String get fleetListSortAssetNo => 'رقم الأصل';

  @override
  String get fleetListSortServiceDue => 'الصيانة المستحقة أولا';

  @override
  String get fleetListSortTyreActions => 'الأكثر إجراءات إطارات';

  @override
  String get pushNotificationOpen => 'فتح';

  @override
  String get pushNotificationFallbackTitle => 'إشعار جديد';

  @override
  String get pmWoStatusNew => 'جديد';

  @override
  String get pmWoStatusAssigned => 'مُسند';

  @override
  String get pmWoStatusInProgress => 'قيد التنفيذ';

  @override
  String get pmWoStatusWaitingForParts => 'بانتظار قطع الغيار';

  @override
  String get pmWoStatusQualityInspection => 'فحص الجودة';

  @override
  String get pmWoStatusCompleted => 'مكتمل';

  @override
  String get pmWoStatusClosed => 'مغلق';

  @override
  String get pmWoStatusCancelled => 'ملغى';

  @override
  String get pmWoStatusOverdue => 'متأخر';

  @override
  String get pmWoStatusOnHold => 'معلّق';

  @override
  String get pmWoStatusOpen => 'مفتوح';

  @override
  String get recordsRiskLow => 'منخفض';

  @override
  String get recordsRiskMedium => 'متوسط';

  @override
  String get recordsRiskHigh => 'مرتفع';

  @override
  String get recordsRiskCritical => 'حرج';

  @override
  String get problemReportAction => 'الإبلاغ عن مشكلة';

  @override
  String get problemReportSectionHelp => 'المساعدة';

  @override
  String get problemReportIntro =>
      'أخبرنا في جملة واحدة بما حدث. يُرسَل معها تلقائيًا إصدار التطبيق وطراز هاتفك وهذه الشاشة.';

  @override
  String get problemReportDescriptionLabel => 'ما الذي حدث؟';

  @override
  String get problemReportDescriptionHint =>
      'مثال: تبقى قائمة الإطارات فارغة بعد اختيار الموقع';

  @override
  String get problemReportDescriptionTooShort =>
      'اكتب 10 أحرف على الأقل ليفهم الفريق المشكلة.';

  @override
  String get problemReportDescriptionTooLong => 'اجعله أقل من 2000 حرف.';

  @override
  String get problemReportTypeLabel => 'نوع المشكلة';

  @override
  String get problemReportTypeRequired => 'اختر نوع المشكلة.';

  @override
  String get problemReportTypeBug => 'شيء لا يعمل';

  @override
  String get problemReportTypeData => 'البيانات تبدو خاطئة';

  @override
  String get problemReportTypeAccess => 'لا أستطيع فتح شيء';

  @override
  String get problemReportTypeSlow => 'إنه بطيء جدًا';

  @override
  String get problemReportTypeOther => 'شيء آخر';

  @override
  String get problemReportSeverityLabel => 'إلى أي حد يعيق عملك؟ (اختياري)';

  @override
  String get problemReportSeverityLow => 'منخفض: إزعاج بسيط';

  @override
  String get problemReportSeverityMedium => 'متوسط: يبطئ عملي';

  @override
  String get problemReportSeverityHigh => 'مرتفع: لا أستطيع إنهاء عملي';

  @override
  String get problemReportSeverityCritical => 'حرج: كثير من الأشخاص متوقفون';

  @override
  String get problemReportAttachedTitle => 'يُرسَل مع بلاغك';

  @override
  String get problemReportAttachedVersion => 'إصدار التطبيق';

  @override
  String get problemReportAttachedDevice => 'الهاتف';

  @override
  String get problemReportAttachedScreen => 'الشاشة';

  @override
  String get problemReportSend => 'إرسال البلاغ';

  @override
  String get problemReportSentTitle => 'تم إرسال البلاغ';

  @override
  String get problemReportSentMessage =>
      'شكرًا لك. سيراجعه الفريق، وستصلك رسالة في التطبيق عند إصلاحه.';

  @override
  String get problemReportNeedsSignal =>
      'لا توجد إشارة. لم يُرسَل بلاغك. أرسله مرة أخرى عند توفر الإشارة.';

  @override
  String get problemReportSignedOut =>
      'يُرجى تسجيل الدخول مرة أخرى لإرسال بلاغ.';

  @override
  String get problemReportNotAllowed =>
      'لا يمكن لحسابك إرسال البلاغات. يُرجى التحدث إلى المسؤول.';

  @override
  String get problemReportTooMany =>
      'لقد أرسلت بلاغات كثيرة خلال الساعة الماضية. يُرجى المحاولة لاحقًا.';

  @override
  String get problemReportInvalid =>
      'تعذّر قبول البلاغ. راجع الوصف وحاول مرة أخرى.';

  @override
  String get problemReportUnavailable => 'الإبلاغ غير متاح على هذا الخادم بعد.';

  @override
  String get problemReportFailed =>
      'تعذّر إرسال بلاغك. يُرجى المحاولة مرة أخرى.';

  @override
  String get qrLoginAction => 'تسجيل الدخول على جهاز كمبيوتر';

  @override
  String get qrLoginScanIntro =>
      'على جهاز الكمبيوتر، افتح صفحة تسجيل الدخول إلى TyrePulse واختر رمز الهاتف، ثم وجّه هذه الكاميرا نحو الرمز الظاهر على الشاشة.';

  @override
  String get qrLoginConfirmTitle => 'تسجيل الدخول على هذا الكمبيوتر؟';

  @override
  String qrLoginConfirmMessage(String name) {
    return 'هل تريد تسجيل الدخول إلى TyrePulse على هذا الكمبيوتر باسم $name؟';
  }

  @override
  String get qrLoginYourAccount => 'حسابك';

  @override
  String get qrLoginApprove => 'موافقة';

  @override
  String get qrLoginSending => 'جارٍ إرسال ردّك...';

  @override
  String get qrLoginWaiting => 'بانتظار ردّك';

  @override
  String get qrLoginApprovedTitle => 'تم تسجيل الدخول على الكمبيوتر';

  @override
  String get qrLoginApprovedMessage =>
      'سيفتح TyrePulse على الكمبيوتر خلال ثوانٍ. إذا لم تقصد ذلك، سجّل الخروج على الكمبيوتر.';

  @override
  String get qrLoginDeclinedTitle => 'تم رفض تسجيل الدخول';

  @override
  String get qrLoginDeclinedMessage =>
      'لم يتم تسجيل الدخول على الكمبيوتر، ولا يمكن استخدام هذا الرمز مرة أخرى.';

  @override
  String get qrLoginFailedTitle => 'لم يتم تسجيل الدخول على الكمبيوتر';

  @override
  String get qrLoginNotACodeTitle => 'ليس رمز تسجيل دخول';

  @override
  String get qrLoginNotACodeMessage =>
      'هذا ليس رمز تسجيل دخول TyrePulse للكمبيوتر. امسح الرمز الظاهر في صفحة تسجيل الدخول إلى TyrePulse.';

  @override
  String get qrLoginExpired =>
      'انتهت صلاحية هذا الرمز. صلاحية الرمز دقيقتان. حدّث الرمز على الكمبيوتر وامسحه مرة أخرى.';

  @override
  String get qrLoginInvalid =>
      'لم يتم التعرّف على هذا الرمز. حدّث الرمز على الكمبيوتر وامسحه مرة أخرى.';

  @override
  String get qrLoginConsumed =>
      'تم استخدام هذا الرمز لتسجيل الدخول من قبل. حدّث الرمز على الكمبيوتر إذا أردت تسجيل الدخول مرة أخرى.';

  @override
  String get qrLoginAlreadyDecided =>
      'تم الرد على هذا الرمز من قبل. حدّث الرمز على الكمبيوتر وامسحه مرة أخرى.';

  @override
  String get qrLoginNotAllowed =>
      'حسابك غير معتمد أو مقفل، لذا لا يمكنه تسجيل الدخول على كمبيوتر. يُرجى التواصل مع المسؤول.';

  @override
  String get qrLoginSignedOut =>
      'أنت غير مسجّل الدخول على هذا الهاتف. سجّل الدخول هنا أولاً ثم امسح الرمز مرة أخرى.';

  @override
  String get qrLoginNeedsSignal =>
      'لا يوجد اتصال. انتقل إلى مكان فيه إشارة وامسح الرمز مرة أخرى قبل انتهاء صلاحيته.';

  @override
  String get qrLoginUnavailable =>
      'تسجيل الدخول على الكمبيوتر غير متاح على هذا الخادم بعد.';

  @override
  String get qrLoginFailed =>
      'حدث خطأ ما. حدّث الرمز على الكمبيوتر وحاول مرة أخرى.';

  @override
  String get qrLoginScanAgain => 'امسح رمزاً آخر';

  @override
  String get qrLoginChecking => 'جارٍ التحقق من الرمز...';

  @override
  String qrLoginBrowserOnOs(String browser, String os) {
    return '$browser على $os';
  }

  @override
  String get qrLoginUnknownBrowser => 'متصفح غير معروف';

  @override
  String qrLoginIpAddress(String ip) {
    return 'عنوان IP: $ip';
  }

  @override
  String qrLoginRequestedAgo(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'طُلب قبل $seconds ثانية',
      one: 'طُلب قبل ثانية واحدة',
    );
    return '$_temp0';
  }

  @override
  String get qrLoginWarning =>
      'وافق فقط إذا كنت تسجّل الدخول على هذا الكمبيوتر بنفسك الآن.';

  @override
  String get qrLoginPickNumber => 'اضغط على الرقم الظاهر على الكمبيوتر';

  @override
  String qrLoginApproveNumber(String number) {
    return 'موافقة بالرقم $number';
  }

  @override
  String get qrLoginDecline => 'رفض';

  @override
  String get qrLoginMismatch =>
      'هذا الرقم غير مطابق. تم إلغاء الرمز؛ أنشئ رمزاً جديداً على الكمبيوتر.';

  @override
  String get qrLoginAdmin =>
      'تسجيل الدخول عبر رمز QR غير متاح لحسابات المسؤولين. سجّل الدخول بكلمة المرور.';

  @override
  String get checklistDetailTitle => 'تفاصيل قائمة الفحص';

  @override
  String checklistDetailSubmittedOn(String date) {
    return 'أُرسلت في $date';
  }

  @override
  String get checklistDetailReviewNote => 'ملاحظة المراجع';

  @override
  String get checklistDetailOpen => 'فتح قائمة الفحص';

  @override
  String checklistDetailScoreOnly(int pct) {
    return 'النتيجة: $pct%';
  }

  @override
  String get checklistDetailPhotoUnavailable =>
      'الصورة غير متاحة على هذا الجهاز';

  @override
  String get workshopStatusCopyCatalog =>
      'title=حالة الورشة~subtitle=المركبات في تقرير الورشة اليومي~noAccess=ليس لديك صلاحية الوصول إلى حالة الورشة. اطلب ذلك من المسؤول.~loading=جارٍ تحميل مركبات الورشة~loadFailed=تعذر تحميل مركبات الورشة.~searchHint=ابحث بالأصل أو الموقع أو المرحلة أو طلب المواد أو أمر الشراء~mine=الخاصة بي~all=الكل~vehicles=المركبات~notUpdatedToday=لم تُحدَّث اليوم~neverUpdated=لم تُحدَّث أبدًا~truncated=تعذر تحميل جزء من التقرير فقط. ضيّق البحث أو حاول لاحقًا.~emptyMineTitle=لا توجد مركبات مسندة إليك~emptyMineMessage=لا توجد مركبة في التقرير الحالي تحددك كمسؤول.~emptyTitle=لا توجد مركبات لعرضها~emptyMessage=لا توجد مركبة في التقرير الحالي مطابقة.~showAll=عرض كل المركبات~noAsset=لا يوجد رمز أصل~assignedToYou=مسندة إليك~assignedToSomeone=مسندة إلى شخص آخر~unassigned=غير مسندة~responsible=المسؤول~assignToMe=إسناد إليّ~noStage=بلا مرحلة~daysUnknown=أيام التوقف غير معروفة~daysDown=أيام توقف~released=تم الإفراج~nothingChanged=لم يتغير شيء.~saved=تم تحديث المركبة.~saveFailed=تعذر حفظ التحديث. حاول مرة أخرى.~staleTitle=حدّثها شخص آخر~staleMessage=قام شخص آخر بتحديث هذه المركبة بعد فتحك لها. أعد التحميل لرؤية أحدث التفاصيل ثم أجرِ تعديلك مرة أخرى.~cancel=إلغاء~reload=إعادة التحميل~goneMessage=لم تعد هذه المركبة ضمن التقرير المتاح لك.~discardTitle=تجاهل التغييرات؟~discardMessage=لم يتم حفظ تغييراتك على هذه المركبة.~keepEditing=متابعة التعديل~discard=تجاهل~readOnly=يمكنك عرض هذه المركبة لكن لا يمكنك تحديثها.~stage=المرحلة الحالية~delayReason=سبب التأخير~detailedReason=السبب التفصيلي~partsStatus=حالة قطع الغيار~mrNumber=رقم طلب المواد~poNumber=رقم أمر الشراء~expectedPartDate=التاريخ المتوقع لوصول القطعة~expectedReleaseDate=التاريخ المتوقع للإفراج~workDone=العمل المنجز~actionTaken=الإجراء المتخذ~nextAction=الإجراء التالي~blocker=العائق~remarks=ملاحظات~save=حفظ التحديث~notSet=غير محدد~clearDate=مسح التاريخ~complaint=الشكوى~lastUpdatedBy=آخر تحديث بواسطة~nobody=لا أحد بعد~err_detailRequired=اكتب السبب التفصيلي عندما يكون سبب التأخير أخرى.~err_notInList=اختر قيمة من القائمة.~err_invalidDate=أدخل تاريخًا صحيحًا.~err_dateRange=أدخل تاريخًا واقعيًا.~err_releaseBeforePart=لا يمكن أن يكون تاريخ الإفراج قبل تاريخ وصول القطعة.~err_tooLong=هذا النص طويل جدًا.~sec_stage=المرحلة والتأخير~sec_parts=قطع الغيار~sec_work=العمل والإفراج';

  @override
  String get workshopStatusVocabCatalog =>
      'newly_reported=مُبلغ عنها حديثًا~waiting_for_diagnosis=بانتظار التشخيص~diagnosis_in_progress=التشخيص جارٍ~repair_in_progress=الإصلاح جارٍ~waiting=قيد الانتظار~waiting_for_parts=بانتظار قطع الغيار~waiting_for_approval=بانتظار الموافقة~waiting_for_manpower=بانتظار العمالة~waiting_for_external_vendor=بانتظار مورد خارجي~external_repair=إصلاح خارجي~testing=الاختبار~road_test=اختبار الطريق~qc_inspection=مراقبة الجودة / الفحص~ready_for_release=جاهزة للإفراج~operational_hold=إيقاف تشغيلي~waiting_for_spare_parts=بانتظار قطع الغيار الاحتياطية~spare_parts_not_available=قطع الغيار غير متوفرة~mr_pending=طلب المواد معلّق~po_pending=أمر الشراء معلّق~supplier_delivery_pending=تسليم المورد معلّق~technician_not_available=الفني غير متوفر~specialist_technician_required=مطلوب فني متخصص~waiting_for_workshop_bay=بانتظار حجرة الورشة~waiting_for_tools_equipment=بانتظار الأدوات / المعدات~sent_to_external_workshop=أُرسلت إلى ورشة خارجية~waiting_for_budget_approval=بانتظار موافقة الميزانية~waiting_for_vehicle_recovery_towing=بانتظار سحب / استرجاع المركبة~waiting_for_site_to_release_vehicle=بانتظار إفراج الموقع عن المركبة~waiting_for_testing=بانتظار الاختبار~waiting_for_road_test=بانتظار اختبار الطريق~waiting_for_qc_inspection=بانتظار مراقبة الجودة / الفحص~accident_repair=إصلاح حادث~warranty_claim=مطالبة ضمان~major_engine_repair=إصلاح كبير للمحرك~major_gearbox_repair=إصلاح كبير لعلبة التروس~electrical_issue=مشكلة كهربائية~hydraulic_issue=مشكلة هيدروليكية~tyre_related=متعلق بالإطارات~body_repair=إصلاح الهيكل~no_operator_driver=لا يوجد مشغل / سائق~other=أخرى~not_required=غير مطلوب~required=مطلوب~checking_store=جارٍ التحقق من المخزن~available_in_store=متوفر في المخزن~mr_raised=تم رفع طلب المواد~mr_approved=تمت الموافقة على طلب المواد~po_issued=تم إصدار أمر الشراء~supplier_confirmed=أكد المورد~in_transit=قيد الشحن~partially_received=مستلمة جزئيًا~received=مستلمة~not_available=غير متوفرة~alternative_part_under_review=قطعة بديلة قيد المراجعة';

  @override
  String inspectionMeterBelowPreviousOdometer(String value) {
    return 'أقل من آخر قراءة مسجلة ($value كم). سيتم الحفظ على أي حال - تأكد من صحتها.';
  }

  @override
  String inspectionMeterBelowPreviousHours(String value) {
    return 'أقل من آخر قراءة مسجلة ($value ساعة). سيتم الحفظ على أي حال - تأكد من صحتها.';
  }

  @override
  String get inspectionPhotoUnavailable => 'الصورة غير متاحة على هذا الجهاز';

  @override
  String get inspectionPhotoOpenLabel => 'فتح الصورة';

  @override
  String get inspectionPhotoSaveAction => 'حفظ الصورة';

  @override
  String get inspectionPhotoShareAction => 'مشاركة';

  @override
  String get inspectionPhotoSaved => 'تم حفظ الصورة';

  @override
  String get inspectionPhotoActionFailed =>
      'تعذر الحصول على الصورة. تحقق من الاتصال وحاول مرة أخرى.';

  @override
  String get inspectionRaiseActionButton => 'إنشاء إجراء';

  @override
  String get inspectionRaiseActionNeedsSync =>
      'يمكن إنشاء إجراء بعد مزامنة هذا الفحص.';

  @override
  String inspectionRaiseActionTitle(String assetNo) {
    return 'إنشاء إجراء لـ $assetNo';
  }

  @override
  String inspectionRaiseActionVehicle(String assetNo) {
    return 'المركبة $assetNo. يتم إنشاء الإجراءات لهذه المركبة فقط.';
  }

  @override
  String inspectionRaiseActionAlreadyRaised(int count) {
    return '$count تم إنشاؤها مسبقاً من هذا الفحص.';
  }

  @override
  String get inspectionRaiseActionNothingTitle => 'لا يوجد ما يمكن إنشاؤه';

  @override
  String get inspectionRaiseActionNothingMessage =>
      'كل ملاحظة في هذا الفحص لها إجراء بالفعل.';

  @override
  String get inspectionActionInstructionLabel => 'كيف يجب تنفيذه';

  @override
  String get inspectionActionCommentLabel => 'ملاحظة أو تعليق';

  @override
  String get inspectionActionCommentHint => 'أي شيء يجب أن يعرفه الشخص';

  @override
  String inspectionActionDueDate(String date) {
    return 'الاستحقاق $date';
  }

  @override
  String get inspectionAssignToLabel => 'إسناد إلى';

  @override
  String get inspectionAssigneeNone => 'لم يتم الإسناد بعد';

  @override
  String get inspectionAssigneeTyreMen => 'فنيو الإطارات';

  @override
  String get inspectionAssigneeDrivers => 'السائقون';

  @override
  String get inspectionAssigneeSupervisors => 'المشرفون';

  @override
  String get inspectionAssigneeEveryone => 'الجميع';

  @override
  String get inspectionAssigneeSearchHint => 'ابحث بالاسم';

  @override
  String get inspectionAssigneeLoadFailed => 'تعذر تحميل الأشخاص.';

  @override
  String get inspectionAssigneeNoMatch => 'لا يوجد تطابق.';

  @override
  String inspectionRaiseActionSubmit(int count) {
    return 'إنشاء $count إجراء';
  }

  @override
  String get inspectionRaiseActionFailed =>
      'تعذر إنشاء الإجراء. حاول مرة أخرى.';

  @override
  String get inspectionRaiseActionLoadFailed =>
      'تعذر التحقق من الإجراءات الموجودة.';

  @override
  String inspectionRaiseActionDone(int created, int skipped, int failed) {
    return 'تم إنشاء $created، موجود مسبقاً $skipped، فشل $failed.';
  }

  @override
  String get loginForgotTitle => 'إعادة تعيين كلمة المرور';

  @override
  String get loginForgotPrompt =>
      'أدخل اسم المستخدم أو الرقم الوظيفي. سيقوم مسؤول شركتك بتعيين كلمة مرور جديدة لك.';

  @override
  String get loginForgotIdentifierLabel => 'اسم المستخدم أو الرقم الوظيفي';

  @override
  String get loginForgotIdentifierRequired =>
      'أدخل اسم المستخدم أو الرقم الوظيفي.';

  @override
  String get loginForgotSubmit => 'إرسال الطلب';

  @override
  String get loginForgotSent =>
      'تم إرسال طلبك إلى مسؤول شركتك. سيقوم بتعيين كلمة مرور جديدة لك.';

  @override
  String get loginForgotFailed =>
      'تعذر إرسال الطلب. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get wfBlockCauseTitle => 'لماذا توقف هذا العمل؟';

  @override
  String get wfBlockCauseWaitingStock => 'بانتظار المخزون أو القطع';

  @override
  String get wfBlockCauseWaitingEquipment => 'بانتظار الأدوات أو المعدات';

  @override
  String get wfBlockCauseVehicleUnavailable => 'المركبة غير متاحة';

  @override
  String get wfBlockCauseSafetyHold => 'إيقاف لأسباب السلامة';

  @override
  String get wfBlockCauseWaitingApproval => 'بانتظار الموافقة';

  @override
  String get wfBlockCauseWaitingManpower => 'بانتظار عمالة إضافية';

  @override
  String get wfBlockCauseOther => 'سبب آخر';

  @override
  String get wfBlockCauseNotRecorded => 'السبب غير مسجل';

  @override
  String get wfBlockCauseRequired => 'اختر سبب توقف العمل.';

  @override
  String get wfBlockNoteLabel => 'التفاصيل (مطلوبة)';

  @override
  String get wfDialogCancel => 'إلغاء';

  @override
  String get wfRefusedInvalidTransition =>
      'كانت المهمة قد تغيرت عند وصول هذا التحديث.';

  @override
  String get wfRefusedNotFound => 'لم تعد هذه المهمة متاحة لك.';

  @override
  String get wfRefusedForbidden => 'لا يستطيع ذلك إلا الموظف المكلّف.';

  @override
  String get wfRefusedNoteRequired => 'يلزم إدخال ملاحظة لهذا التحديث.';

  @override
  String get wfRefusedKeyReuse =>
      'تعارض هذا التحديث مع تحديث سابق. حدّث الصفحة وحاول مرة أخرى.';

  @override
  String get wfRefusedSelfReview => 'لا يمكنك مراجعة عمل كُلّفت به.';

  @override
  String get wfRefusedEvidenceRequired =>
      'يتطلب هذا العمل دليلًا قبل إكماله. أرفق صورة أو مستندًا ثم حاول مرة أخرى.';

  @override
  String get wfRefusedRecordRequired =>
      'يجب ربط هذا العمل بسجله قبل التحقق منه.';

  @override
  String get wfRefusedReviewNoteRequired =>
      'يلزم إدخال ملاحظة مراجعة للتحقق من هذا العمل.';

  @override
  String get wfRefusedRecordNotFound => 'تعذر العثور على السجل المرتبط.';

  @override
  String get wfRefusedAssetMismatch => 'السجل يخص أصلًا مختلفًا.';

  @override
  String get wfRefusedRecordAlreadyLinked =>
      'هذا السجل مرتبط بالفعل بمهمة أخرى.';

  @override
  String get wfRefusedRecordTypeMismatch =>
      'هذا السجل ليس من النوع الذي يحتاجه هذا العمل.';

  @override
  String get wfRefusedUnknown => 'لم يقبل الخادم هذا التحديث.';

  @override
  String wfRefusedCurrentStatus(String status) {
    return 'الحالة الحالية: $status.';
  }

  @override
  String wfAssetLine(String asset) {
    return 'الأصل $asset';
  }

  @override
  String wfTyreLine(String serial) {
    return 'الإطار $serial';
  }

  @override
  String wfTyrePositionLine(String position) {
    return 'الموضع $position';
  }

  @override
  String wfRecordNeeded(String record) {
    return 'يحتاج إلى $record مرتبط قبل المراجعة';
  }

  @override
  String wfRecordLinked(String record) {
    return '$record مرتبط';
  }

  @override
  String get wfRecordTyreRecord => 'سجل إطار';

  @override
  String get wfRecordTyreServiceEvent => 'حدث خدمة إطار';

  @override
  String get wfRecordWorkOrder => 'أمر عمل';

  @override
  String get wfRecordInspection => 'فحص';

  @override
  String wfEvidenceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ملف دليل',
      many: '$count ملف دليل',
      few: '$count ملفات دليل',
      two: 'ملفا دليل',
      one: 'ملف دليل واحد',
      zero: 'لا يوجد دليل بعد',
    );
    return '$_temp0';
  }

  @override
  String get wfEvidenceCountUnavailable => 'عدد الأدلة غير متاح';

  @override
  String get wfEvidenceAdd => 'إضافة دليل';

  @override
  String get wfEvidenceTakePhoto => 'التقاط صورة';

  @override
  String get wfEvidenceChoosePhoto => 'اختيار صورة';

  @override
  String get wfEvidenceChoosePdf => 'اختيار ملف PDF';

  @override
  String get wfEvidenceUploading => 'جارٍ رفع الدليل...';

  @override
  String get wfEvidenceUploaded => 'تم رفع الدليل.';

  @override
  String get wfEvidenceFailed =>
      'تعذر رفع الدليل. تحقق من الاتصال وحاول مرة أخرى.';

  @override
  String get wfEvidenceTooLarge =>
      'يجب أن يكون حجم الدليل بين 1 بايت و10 ميغابايت.';

  @override
  String get wfEvidenceUnsupported => 'يمكن إرفاق ملفات JPG أو PNG أو PDF فقط.';

  @override
  String get wfEvidenceOnlineOnly =>
      'يُرفع الدليل فورًا ويحتاج إلى اتصال، ولا يُحفظ لوقت لاحق.';

  @override
  String get wfEvidenceNotAllowed =>
      'لا يمكن إضافة دليل إلا عندما يكون العمل مقبولًا أو قيد التنفيذ أو متوقفًا.';

  @override
  String get wfEvidenceUnavailable =>
      'لا يمكن إضافة دليل من البيانات المحفوظة. حدّث الصفحة أثناء الاتصال وحاول مرة أخرى.';

  @override
  String get handoverNavTitle => 'تسليم المركبة';

  @override
  String get handoverNewAction => 'تسليم جديد';

  @override
  String get handoverTabMine => 'تسليماتي';

  @override
  String get handoverTabToSign => 'بانتظار التوقيع';

  @override
  String get handoverPendingSync => 'بعض التسليمات بانتظار المزامنة.';

  @override
  String get handoverEmptyMineTitle => 'لا توجد تسليمات بعد';

  @override
  String get handoverEmptyMineMessage =>
      'ابدأ تسليم مركبة لتسجيل تسلّم أو تسليم.';

  @override
  String get handoverEmptyToSignTitle => 'لا شيء للتوقيع';

  @override
  String get handoverEmptyToSignMessage =>
      'ستظهر هنا التسليمات التي تنتظر توقيعك.';

  @override
  String get handoverListLoadFailed => 'تعذّر تحميل التسليمات.';

  @override
  String get handoverDetailTitle => 'التسليم';

  @override
  String get handoverNotFoundTitle => 'التسليم غير موجود';

  @override
  String get handoverNotFoundMessage => 'لم يعد هذا التسليم متاحًا.';

  @override
  String get handoverDocumentNoLabel => 'رقم المستند';

  @override
  String get handoverFromDriverLabel => 'من السائق';

  @override
  String get handoverToDriverLabel => 'إلى السائق';

  @override
  String get handoverOdometerLabel => 'عدّاد المسافة';

  @override
  String get handoverFuelLabel => 'مستوى الوقود';

  @override
  String get handoverConditionLabel => 'الحالة';

  @override
  String get handoverCleanlinessLabel => 'النظافة';

  @override
  String get handoverCapturedLabel => 'وقت التسجيل';

  @override
  String get handoverTypeLabel => 'نوع التسليم';

  @override
  String get handoverTypeCheckout => 'تسليم (خروج)';

  @override
  String get handoverTypeCheckin => 'تسلّم (دخول)';

  @override
  String get handoverConditionExcellent => 'ممتازة';

  @override
  String get handoverConditionGood => 'جيدة';

  @override
  String get handoverConditionFair => 'متوسطة';

  @override
  String get handoverConditionPoor => 'سيئة';

  @override
  String get handoverCleanlinessClean => 'نظيفة';

  @override
  String get handoverCleanlinessAcceptable => 'مقبولة';

  @override
  String get handoverCleanlinessDirty => 'متسخة';

  @override
  String get handoverPhotosLabel => 'الصور';

  @override
  String get handoverNotesLabel => 'ملاحظات';

  @override
  String get handoverNotesHint => 'أي شيء يستحق التسجيل حول التسليم';

  @override
  String get handoverSignatureLabel => 'توقيع السائق';

  @override
  String get handoverSignatureMissing => 'لم يُسجَّل توقيع السائق.';

  @override
  String get handoverReviewNoteLabel => 'ملاحظة المراجعة';

  @override
  String get handoverStatusColumn => 'الحالة';

  @override
  String get handoverSignoffTitle => 'التوقيعات';

  @override
  String get handoverRungDriver => 'السائق';

  @override
  String get handoverRungSupervisor => 'مشرف الأسطول';

  @override
  String get handoverRungIncharge => 'مسؤول الأسطول';

  @override
  String get handoverRungSigned => 'موقّع';

  @override
  String get handoverRungWaiting => 'بالانتظار';

  @override
  String get handoverRungPending => 'معلّق';

  @override
  String get handoverYourDecisionTitle => 'قرارك';

  @override
  String get handoverSignatureSignLabel => 'وقّع في الأسفل';

  @override
  String get handoverSigningAs => 'التوقيع باسم';

  @override
  String get handoverSignNoteLabel => 'ملاحظة (اختياري)';

  @override
  String get handoverSignNoteHint => 'أضف ملاحظة لهذا القرار';

  @override
  String get handoverSignApprove => 'اعتماد';

  @override
  String get handoverSignReturn => 'إعادة';

  @override
  String get handoverSignNeededTitle => 'التوقيع مطلوب';

  @override
  String get handoverSignNeededMessage => 'ارسم توقيعك قبل الاعتماد.';

  @override
  String get handoverReasonNeededTitle => 'السبب مطلوب';

  @override
  String get handoverReasonNeededMessage =>
      'أضف ملاحظة توضّح سبب إعادة هذا التسليم.';

  @override
  String get handoverSignedTitle => 'تم التوقيع';

  @override
  String get handoverSignedMessage => 'تم تسجيل توقيعك.';

  @override
  String get handoverReturnedTitle => 'تمت الإعادة';

  @override
  String get handoverReturnedMessage => 'تمت إعادة هذا التسليم للتصحيح.';

  @override
  String get handoverSignFailedTitle => 'تعذّر التسجيل';

  @override
  String get handoverSignFailedMessage => 'تعذّر تسجيل القرار. حاول مرة أخرى.';

  @override
  String get handoverStayHere => 'البقاء هنا';

  @override
  String get handoverBackToList => 'العودة إلى القائمة';

  @override
  String get handoverStatusDraft => 'مسودة';

  @override
  String get handoverStatusPendingSupervisor => 'بانتظار المشرف';

  @override
  String get handoverStatusPendingIncharge => 'بانتظار المسؤول';

  @override
  String get handoverStatusApproved => 'معتمد';

  @override
  String get handoverStatusRejected => 'مُعادة';

  @override
  String get handoverDamageSectionTitle => 'الأضرار';

  @override
  String get handoverNoDamage => 'لا أضرار مسجّلة';

  @override
  String get handoverAddDamage => 'إضافة ضرر';

  @override
  String get handoverDamageAddTitle => 'إضافة ضرر';

  @override
  String get handoverDamageEditTitle => 'تعديل الضرر';

  @override
  String get handoverDamageViewLabel => 'الجهة';

  @override
  String get handoverDamageTypeLabel => 'نوع الضرر';

  @override
  String get handoverDamageLevelLabel => 'الشدّة';

  @override
  String get handoverDamageNoteLabel => 'ملاحظة';

  @override
  String get handoverDamageNoteHint => 'صِف الضرر';

  @override
  String get handoverDamagePhotoLabel => 'صورة الضرر';

  @override
  String get handoverDamagePhotoStored => 'تم إرفاق صورة';

  @override
  String get handoverDamageSave => 'حفظ الضرر';

  @override
  String get handoverViewFront => 'الأمام';

  @override
  String get handoverViewRear => 'الخلف';

  @override
  String get handoverViewLeft => 'اليسار';

  @override
  String get handoverViewRight => 'اليمين';

  @override
  String get handoverViewTop => 'الأعلى';

  @override
  String get handoverDamageScratch => 'خدش';

  @override
  String get handoverDamageDent => 'انبعاج';

  @override
  String get handoverDamageCrack => 'شرخ';

  @override
  String get handoverDamageChip => 'كسر صغير';

  @override
  String get handoverDamageBroken => 'مكسور';

  @override
  String get handoverDamageMissing => 'مفقود';

  @override
  String get handoverDamageRust => 'صدأ';

  @override
  String get handoverDamageOther => 'أخرى';

  @override
  String get handoverLevelMinor => 'طفيف';

  @override
  String get handoverLevelModerate => 'متوسط';

  @override
  String get handoverLevelSevere => 'كبير';

  @override
  String get handoverViewColumn => 'الجهة';

  @override
  String get handoverDamageColumn => 'الضرر';

  @override
  String get handoverLevelColumn => 'الشدّة';

  @override
  String get handoverAddPhoto => 'إضافة صورة';

  @override
  String get handoverPhotoCamera => 'الكاميرا';

  @override
  String get handoverPhotoGallery => 'المعرض';

  @override
  String get handoverNewTitle => 'تسليم جديد';

  @override
  String get handoverStepVehicle => 'المركبة';

  @override
  String get handoverStepCondition => 'الحالة';

  @override
  String get handoverStepPhotos => 'الصور';

  @override
  String get handoverStepSignature => 'التوقيع';

  @override
  String get handoverStepReview => 'المراجعة';

  @override
  String get handoverVehicleLabel => 'المركبة';

  @override
  String get handoverScanAsset => 'مسح الأصل';

  @override
  String get handoverSelectedAsset => 'المركبة المختارة';

  @override
  String get handoverVehicleSearchHint => 'ابحث برقم الأصل';

  @override
  String get handoverVehicleStartTyping => 'اكتب حرفين على الأقل للبحث.';

  @override
  String get handoverVehicleNoMatch => 'لا توجد مركبة تطابق البحث.';

  @override
  String get handoverVehicleLoadFailed => 'تعذّر تحميل المركبات.';

  @override
  String get handoverDriverHint => 'اسم السائق';

  @override
  String get handoverSignatureHint => 'اطلب من السائق التوقيع.';

  @override
  String get handoverNext => 'التالي';

  @override
  String get handoverSubmit => 'إرسال التسليم';

  @override
  String get handoverNeedsVehicle => 'اختر مركبة أولًا.';

  @override
  String get handoverNeedsDriver => 'أدخل السائق المسلّم أو المستلم.';

  @override
  String get handoverNeedsType => 'اختر نوع التسليم.';

  @override
  String get handoverNeedsCondition => 'حدّد حالة المركبة.';

  @override
  String get handoverNeedsSignature => 'التقط توقيع السائق.';

  @override
  String get handoverInvalidNumber => 'أدخل رقمًا صحيحًا.';

  @override
  String get handoverInvalidFuel => 'يجب أن يكون مستوى الوقود بين 0 و100.';

  @override
  String get handoverSubmittedTitle => 'تم إرسال التسليم';

  @override
  String get handoverSubmittedMessage => 'تم إرسال التسليم للتوقيع.';

  @override
  String get handoverQueuedTitle => 'حُفظ دون اتصال';

  @override
  String get handoverQueuedMessage => 'ستتم مزامنة التسليم عند عودة الاتصال.';

  @override
  String get handoverQueuedWarningTitle => 'حُفظ، الصور معلّقة';

  @override
  String get handoverQueuedWarningMessage =>
      'تم حفظ التسليم لكن بعض الصور ما زالت بانتظار الرفع.';

  @override
  String get handoverSubmitFailedTitle => 'تعذّر الإرسال';

  @override
  String get handoverSubmitFailedMessage =>
      'تعذّر إرسال التسليم. تم حفظه وستتم إعادة المحاولة.';

  @override
  String get handoverSharePdf => 'مشاركة PDF';

  @override
  String get handoverPdfTitle => 'تقرير تسليم المركبة';

  @override
  String get handoverPdfDetailsTitle => 'تفاصيل التسليم';

  @override
  String get handoverPdfSignaturesTitle => 'التوقيعات';

  @override
  String get handoverPdfSignaturePending => 'معلّق';

  @override
  String get handoverPdfShareFailed => 'تعذّرت مشاركة التقرير.';

  @override
  String get handoverSignatureSaved => 'تم حفظ التوقيع';

  @override
  String get handoverSignatureRedraw => 'ارسم توقيعًا جديدًا';

  @override
  String handoverPdfGenerated(String date) {
    return 'تم الإنشاء في $date';
  }

  @override
  String get mfaTitle => 'التحقق بخطوتين';

  @override
  String get mfaMessage =>
      'أدخل الرمز المكوّن من 6 أرقام من تطبيق المصادقة لإكمال تسجيل الدخول.';

  @override
  String get mfaCodeLabel => 'رمز التحقق';

  @override
  String get mfaVerifyAction => 'تحقق';

  @override
  String get mfaCodeIncomplete => 'أدخل أرقام الرمز الستة كاملة.';

  @override
  String get mfaCodeInvalid =>
      'لم يُقبل هذا الرمز. راجع تطبيق المصادقة وحاول مرة أخرى.';

  @override
  String get mfaVerifyUnavailable =>
      'تعذّر التحقق من الرمز الآن. تحقق من الاتصال وحاول مرة أخرى.';

  @override
  String get wfOfflineNote =>
      'غير متصل: تُعرض المهام المحفوظة. تُحفظ تحديثاتك وتُرسل عند عودة الاتصال.';

  @override
  String get wfPendingSync => 'بانتظار المزامنة: سيُرسل عند اتصالك بالإنترنت.';

  @override
  String get wfSignInRequired => 'سجّل الدخول لتحديث المهام.';

  @override
  String get wfUpdated => 'تم التحديث.';

  @override
  String get wfSavedOffline =>
      'حُفظ على هذا الجهاز. سيُرسل عند اتصالك بالإنترنت.';

  @override
  String get wfUpdateUnavailable => 'هذا التحديث غير متاح لهذه المهمة حاليًا.';

  @override
  String wfNotAccepted(String action) {
    return 'لم يُقبل: $action';
  }

  @override
  String get wfDismiss => 'تجاهل';

  @override
  String get wfActionAccept => 'قبول';

  @override
  String get wfActionStart => 'بدء';

  @override
  String get wfActionBlock => 'إيقاف';

  @override
  String get wfActionResume => 'استئناف';

  @override
  String get wfActionComplete => 'إكمال';

  @override
  String get teamActionTitle => 'متابعة مُسندة إليك';

  @override
  String get teamActionFallbackTitle => 'إجراء';

  @override
  String teamActionStatusDue(String status, String due) {
    return 'الحالة: $status · الاستحقاق: $due';
  }

  @override
  String get teamActionDueNotSet => 'غير محدد';

  @override
  String get teamActionBlockReason => 'سبب التعطّل';

  @override
  String get teamActionCompletionDetails => 'تفاصيل الإنجاز';

  @override
  String teamActionEvidenceCount(int count) {
    return 'الأدلة ($count)';
  }

  @override
  String get teamActionEvidenceFallback => 'دليل';

  @override
  String teamActionResolution(String text) {
    return 'ما تم إنجازه: $text';
  }

  @override
  String get teamActionUploading => 'جارٍ الرفع...';

  @override
  String get teamActionSelectPhoto => 'إضافة صورة';

  @override
  String get teamActionAttachFile => 'إرفاق PDF أو ملف';

  @override
  String get teamActionStartWork => 'بدء العمل';

  @override
  String get teamActionBlocked => 'متعطّل';

  @override
  String get teamActionStatusOpen => 'مفتوح';

  @override
  String get teamActionStatusAcknowledged => 'مقبول';

  @override
  String get teamActionStatusInProgress => 'قيد التنفيذ';

  @override
  String get teamActionStatusEscalated => 'مُصعَّد';

  @override
  String get teamActionStatusPendingApproval => 'بانتظار الاعتماد';

  @override
  String get teamActionStatusResolved => 'مكتمل';

  @override
  String get teamActionStatusDismissed => 'مُستبعد';

  @override
  String get teamActionSignIn => 'سجّل الدخول لعرض هذه المهمة.';

  @override
  String get teamActionNotYours => 'هذا الإجراء غير مُسند إلى حسابك.';

  @override
  String get teamActionBlockTooShort =>
      'اكتب خمسة أحرف على الأقل توضّح سبب التعطّل.';

  @override
  String get teamActionResolutionTooShort =>
      'صف العمل المنجز بعشرة أحرف على الأقل.';

  @override
  String get teamActionPhotoTooLarge =>
      'يجب أن تكون الصورة أقل من 10 ميغابايت.';

  @override
  String get teamActionFileType =>
      'يمكن إرفاق ملفات PDF أو JPG أو PNG أو WEBP فقط.';

  @override
  String get teamActionFileSize => 'يجب ألا يتجاوز الملف 10 ميغابايت.';

  @override
  String get teamActionPhotoUploaded => 'تم رفع الصورة.';

  @override
  String get teamActionOpenFailed => 'تعذّر فتح المرفق. حاول مرة أخرى.';

  @override
  String get teamActionLoadFailed =>
      'تعذّر تحميل هذه المهمة. تحقق من الاتصال وحاول مرة أخرى.';

  @override
  String get teamActionSaveFailed =>
      'لم يُحفظ التغيير. تحقق من الاتصال وحاول مرة أخرى.';

  @override
  String get teamActionUploadFailed =>
      'تعذّر رفع الملف. تحقق من الاتصال وحاول مرة أخرى.';

  @override
  String get teamMessageTitle => 'رسالة الفريق';

  @override
  String get teamMessageSignIn => 'سجّل الدخول لعرض هذه الرسالة.';

  @override
  String get teamMessageUnavailable => 'هذه الرسالة غير متاحة لهذا الحساب.';

  @override
  String get teamMessageLoadFailed => 'تعذّر تحميل هذه الرسالة. حاول مرة أخرى.';

  @override
  String get teamMessageActionFailed =>
      'لم تتم العملية. تحقق من الاتصال وحاول مرة أخرى.';

  @override
  String get teamMessageAcknowledged => 'تم الإقرار بالاستلام';

  @override
  String get teamMessageAckRequired => 'الإقرار بالاستلام مطلوب';

  @override
  String get teamMessageAcknowledge => 'إقرار بالاستلام';

  @override
  String get teamMessageReplyLabel => 'الرد على الفريق';

  @override
  String get teamMessageSend => 'إرسال الرد';

  @override
  String get inventoryCopyCatalog =>
      'myAuditsTitle=عمليات الجرد الخاصة بي~audit=جرد المخزون~noAudits=لا توجد عمليات جرد مسندة~noAuditsBody=لا توجد عملية جرد مسندة إليك حاليا.~draftsUnreadable=تعذرت قراءة عمليات الجرد المحفوظة على هذا الهاتف الآن. لم يتغير شيء. حاول مرة أخرى.~unsyncedLines=%n سطر جرد محفوظة على هذا الهاتف ولم ترسل بعد. اضغط للفتح.~unsyncedLines_one=سطر جرد واحد محفوظ على هذا الهاتف ولم يرسل بعد. اضغط للفتح.~pendingN=%n غير مرسلة~overdue=متأخر~due=الاستحقاق~notCounting=هذه العملية غير مفتوحة للجرد.~notProvisionedTitle=عمليات جرد المخزون غير مهيأة بعد~notProvisionedBody=لم يفعل الخادم جرد المخزون بعد. يجب على المسؤول إكمال إعداد المخزون.~loadFailed=تعذر التحميل.~countTitle=جرد أعمى~resumed=تم الاستئناف: %n سطر من جلستك السابقة.~noLocations=لا توجد مواقع في هذه العملية.~progress=المواقع المجرودة: %a من %b~linesDone=%n سطر مجرود~linesDone_one=سطر مجرود واحد~unexpectedN=%n غير متوقع~scanLocation=امسح ملصق الموقع أولا~scanItem=امسح صنفا أو رقما تسلسليا أو باركود~scanCamera=المسح بالكاميرا~locations=المواقع~atLocation=الجرد في~scanningSerialsOf=مسح الأرقام التسلسلية لـ~stopSerials=إيقاف~serialTracked=متتبع بالرقم التسلسلي~linesN=%n سطر~linesN_one=سطر واحد~myLines=جردي هنا~noLinesHere=لم يجرد شيء في هذا الموقع بعد.~confirmedZero=صفر (مؤكد)~notCountedYet=لم يجرد بعد~unexpected=صنف غير متوقع~unexpectedHint=ليس في قائمة هذا الموقع. ستتم مراجعته.~photosN=%n صور~photosN_one=صورة واحدة~submitN=إرسال %n سطر مجرود~submitN_one=إرسال سطر مجرود واحد~submitDone=تم إرسال %n سطر.~submitDone_one=تم إرسال سطر واحد.~submitNothing=أكمل سطرا قبل الإرسال.~submitOffline=لا يوجد اتصال. جردك محفوظ على هذا الهاتف؛ أرسله مرة أخرى عند توفر الإشارة.~submitQueued=لا يوجد اتصال. سترسل %n من البنود المعدودة تلقائيا عند عودة الاتصال.~submitQueued_one=لا يوجد اتصال. سيرسل بند معدود واحد تلقائيا عند عودة الاتصال.~submitPartial=لم تقبل بعض السطور أو تعذر رفع صورها. راجع السطور المعلمة.~submitFailed=تعذر إرسال الجرد. لا يزال محفوظا على هذا الهاتف.~draftSaveFailed=تعذر على الهاتف حفظ الجرد الآن. لا تغلق التطبيق؛ حاول مرة أخرى.~serialCounted=تم جرد الرقم التسلسلي.~scan_locationSelected=تم اختيار الموقع.~scan_serialItemSelected=الآن امسح الرقم التسلسلي لكل وحدة.~scan_locationOutOfScope=هذا الموقع ليس ضمن هذه العملية.~scan_duplicateSerial=هذا الرقم التسلسلي مجرود بالفعل في هذه العملية.~scan_needsLocation=امسح ملصق الموقع قبل جرد الأصناف.~countedQty=الكمية المجرودة~confirmZero=لم يوجد شيء هنا~confirmZeroHint=ضع علامة فقط بعد التحقق: الخانة الفارغة ليست جردا بصفر.~serialOne=وحدة واحدة برقم تسلسلي.~condition=الحالة~condition_good=جيد~condition_damaged=تالف~condition_repairable=قابل للإصلاح~condition_quarantine=حجر~condition_scrap=خردة~remarks=ملاحظات (اختياري)~photo=صورة~addPhoto=إضافة صورة~photoFailed=تعذر التقاط الصورة.~removeLine=إزالة~saveLine=حفظ~enterQty=أدخل الكمية المجرودة أو ضع علامة لم يوجد شيء هنا.~invalidQty=لا يمكن أن تكون الكميات سالبة.~confirmZeroFirst=للصفر، ضع علامة لم يوجد شيء هنا.~state_draft=على الهاتف~state_submitted=مرسل~state_rejected=غير مقبول~status_draft=مسودة~status_scheduled=مجدول~status_assigned=مسند~status_in_progress=قيد التنفيذ~status_counting_completed=اكتمل الجرد~status_reconciliation=مطابقة~status_recount=إعادة جرد~status_investigation=تحقيق~status_approval=بانتظار الموافقة~status_adjustment_posted=تم ترحيل التسوية~status_closed=مغلق~status_cancelled=ملغى~status_rejected=مرفوض~status_unknown=الحالة غير مسجلة~type_full=جرد كامل~type_partial=جرد جزئي~type_cycle=جرد دوري~type_category=جرد فئة~type_high_value=جرد عالي القيمة~type_surprise=جرد مفاجئ~type_bin=جرد رف~type_tyre_serial=جرد أرقام الإطارات~type_vehicle_tyre=جرد إطارات المركبات~transfersTitle=تحويلات المخزون~transfer=تحويل~noTransfers=لا توجد تحويلات~noTransfersBody=لا توجد تحويلات مخزون مرئية لك.~tstatus_dispatched=مرسل~tstatus_in_transit=في الطريق~tstatus_partially_received=مستلم جزئيا~tstatus_completed=مكتمل~tstatus_cancelled=ملغى~tstatus_unknown=الحالة غير مسجلة~dispatchTitle=إرسال مخزون~scanFrom=امسح ملصق موقع المصدر~scanTo=امسح ملصق موقع الوجهة~from=من~to=إلى~items=الأصناف~noItemsScanned=لم يتم مسح أي صنف بعد.~needFrom=امسح الموقع الذي يخرج منه المخزون.~needTo=امسح الموقع الذي يذهب إليه المخزون.~sameLocation=يجب أن يكون المصدر والوجهة موقعين مختلفين.~needLines=أضف سطرا واحدا على الأقل.~dispatchSend=إرسال~dispatchDone=تم إرسال التحويل.~transferOffline=لا يوجد اتصال. لم يرسل شيء؛ حاول مرة أخرى عند توفر الإشارة.~transferFailed=تعذر حفظ التحويل.~receiveTitle=استلام تحويل~noLines=لا يحتوي هذا التحويل على سطور.~outstanding=متبقي للوصول~outstandingUnknown=الكمية المرسلة غير مسجلة~receiveSend=تأكيد الاستلام~receiveDone=تم تسجيل الاستلام.~manualSendNote=تبقى أعدادك على هذا الهاتف حتى يؤكدها الخادم. عند انقطاع الاتصال ترسل البنود المكتملة (مع صورها) تلقائيا عند عودة الاتصال. اضغط إرسال لإرسالها الآن.~finishCounting=إنهاء الجرد~finishNote=عند جرد كل المواقع وإرسالها، أنهِ الجرد حتى تتم مطابقته. لا يمكنك إضافة أعداد بعد ذلك.~finishUnsent=لا يزال %n من البنود على هذا الهاتف. أرسلها قبل إنهاء الجرد.~finishUnsent_one=لا يزال بند واحد على هذا الهاتف. أرسله قبل إنهاء الجرد.~finishNotOpen=الجرد غير مفتوح في هذا التدقيق، لذا لا يمكن إنهاؤه.~finishOffline=لا يوجد اتصال. إنهاء الجرد يحتاج إلى إشارة؛ لم يتغير شيء.~finishConfirmTitle=إنهاء الجرد؟~finishConfirmBody=سينتقل التدقيق إلى المطابقة ولن يمكن إضافة أعداد أخرى. تأكد من جرد كل المواقع.~finishCancel=متابعة الجرد~finishDone=تم إنهاء الجرد. التدقيق جاهز للمطابقة.~finishFailed=تعذر إنهاء الجرد. حاول مرة أخرى.~pi_title=الجرد الفعلي~pi_entry=الجرد الفعلي~pi_pendingN=%n بانتظار الإرسال~pi_startLead=سجّل ما هو موجود على الرفوف. لا شيء هنا يغيّر المخزون الرسمي؛ يعتمد المدير الرصيد الافتتاحي لاحقاً.~pi_store=المستودع~pi_start=بدء الجرد الفعلي~pi_pickStore=اختر المستودع أولاً.~pi_scanHint=امسح ملصق الرف أو الباركود أو الرقم أو رقم OEM أو البديل~pi_scanned=الممسوح~pi_change=تغيير~pi_variantUnknown=المادة (النوع غير معروف)~pi_describe=لم يُعثر عليه؟ صف الصنف~pi_ref_description=الوصف~pi_ref_manufacturer=المصنّع~pi_ref_oem=رقم قطعة OEM~pi_ref_aftermarket=رقم القطعة البديلة~pi_ref_company_sku=رقم الشركة~pi_unidentifiedHint=لا يلزم سعر أو أمر شراء. الأصناف غير المعرّفة تحصل على مرجع مؤقت ولا تُصرف حتى تُراجع.~pi_qty=الكمية~pi_uom=الوحدة~pi_condition=الحالة~pi_ownership=الملكية~pi_locationHint=الرف أو الخانة~pi_remarks=ملاحظات~pi_photoRole=الصورة تُظهر~pi_takePhoto=التقاط صورة~pi_photosN=%n صور~pi_saveNext=حفظ والتالي~pi_leave=العودة إلى الجلسات~pi_ledgerRule=تبقى الأصناف المحفوظة على هذا الهاتف حتى تُرسل. لا يتغير المخزون الرسمي إلا بعد اعتماد الرصيد الافتتاحي من شخص آخر.~pi_noMatch=لا توجد مادة معتمدة مطابقة. صف الصنف واحفظه.~pi_searchOffline=غير متصل: صف الصنف وسيُرسل لاحقاً.~pi_qtyInvalid=أدخل كمية صفراً أو أكثر.~pi_savedLocal=تم الحفظ. جاهز للصنف التالي.~pi_saveFailed=تعذّر على الهاتف حفظ الصنف. لم يُفقد شيء؛ حاول مرة أخرى.~pi_cls_genuine=أصلي~pi_cls_oes=مورّد أصلي OES~pi_cls_aftermarket=بديل~pi_cls_unknown=غير موثّق~pi_cond_new=جديد~pi_cond_used=مستعمل~pi_cond_refurbished=مجدد~pi_cond_repairable=قابل للإصلاح~pi_cond_damaged=تالف~pi_cond_scrap=خردة~pi_cond_unknown=غير معروف~pi_own_owned=ملك الشركة~pi_own_consignment=أمانة~pi_own_supplier=ملك المورد~pi_own_customer=ملك العميل~pi_own_unknown=غير معروف~pi_role_item=الصنف~pi_role_label=الملصق~pi_role_location=الموقع~pi_role_packaging=التغليف~pi_role_damage=التلف~pi_role_other=أخرى~pi_attention=صنف يحتاج انتباهاً~pi_dismiss=تجاهل~pi_err_photo_missing=حُذف ملف صورة من الهاتف قبل إرساله. الصنف نفسه محفوظ؛ اختر تجاهل لقبول الصورة المفقودة.~pi_err_photo_read_failed=تعذّرت قراءة صورة الآن. تبقى على الهاتف وستُرسل لاحقاً.~pi_noStores=لم يُعدّ أي مستودع لك بعد. اطلب من المسؤول إضافة المستودع من الويب.~pi_scanStoreLabel=أو امسح ملصق المستودع أو الرف~pi_bin=الرف~pi_clearBin=إلغاء الرف~pi_binUnknown=لم يُعثر على هذا الملصق. اختر المستودع من القائمة.~pi_binOtherStore=هذا الرف يتبع مستودعاً آخر.~pi_binOffline=بدون اتصال: تم حفظ الرف وسيُتحقق منه عند الإرسال.~pi_captureTitle=الجرد الفعلي الأولي~pi_online=متصل~pi_offline=غير متصل~pi_location=الموقع~pi_chooseBin=اضغط لاختيار الرف~pi_scanBin=امسح ملصق الرف~pi_searchHint=امسح الباركود / ابحث برقم الشركة أو OEM أو رقم القطعة...~pi_ref_part_number=رقم قطعة المصنّع~pi_classification=التصنيف~pi_clsPick_genuine=أصلي OEM~pi_clsPick_aftermarket=بديل~pi_clsPick_unknown=غير معروف~pi_clsFromCatalog=محدد من المادة المعتمدة~pi_photoEvidence=صور الإثبات (صورة واحدة على الأقل مطلوبة)~pi_slot_label=رقم القطعة~pi_photoRequired=التقط صورة واحدة على الأقل قبل الحفظ.~pi_removePhoto=إزالة الصورة~pi_saveCountNext=حفظ وجرد الصنف التالي~pi_moreDetails=تفاصيل إضافية~pi_qtyMinus=إنقاص الكمية (اضغط مطولاً لعشرة)~pi_qtyPlus=زيادة الكمية (اضغط مطولاً لعشرة)~jc_menu=صرف أو إرجاع~jc_issueTitle=صرف إلى بطاقة العمل~jc_returnTitle=إرجاع من بطاقة العمل~jc_stockLine=بند المخزون~jc_jobCard=رقم بطاقة العمل~jc_find=تحقق من بطاقة العمل~jc_asset=الأصل~jc_status=الحالة~jc_notFound=لا توجد بطاقة عمل بهذا الرقم ضمن صلاحياتك.~jc_lookupFailed=تعذّر التحقق من بطاقة العمل. تحقق من الاتصال وحاول مرة أخرى.~jc_checkFirst=تحقق من بطاقة العمل قبل الإرسال.~jc_closed=بطاقة العمل هذه مغلقة. لا يمكن صرف مواد عليها.~jc_qty=الكمية~jc_reason=السبب~jc_reasonOptional=السبب (اختياري)~jc_onHand=المتوفر~jc_available=المتاح~jc_send=صرف المخزون~jc_sendReturn=إرجاع المخزون~jc_needStock=اختر بند مخزون.~jc_needJobCard=أدخل رقم بطاقة العمل.~jc_needQty=أدخل كمية أكبر من صفر.~jc_moreThanOnHand=هذه الكمية أكثر من المتاح في هذا البند.~jc_needReason=اذكر سبب الإرجاع.~jc_issued=تم صرف المخزون إلى بطاقة العمل.~jc_returned=تم إرجاع المخزون من بطاقة العمل.~jc_alreadyPosted=تم تسجيل هذا من قبل. لم يُسجَّل مرتين.~jc_shortage=المخزون غير كافٍ: المتاح %n. لم يُسجَّل شيء.~jc_reserved=محجوز لبطاقة العمل هذه: %n. يستخدم الصرف هذا الحجز.~jc_reservedOldest=(%n حجوزات، يُستخدم الأقدم أولاً.)~jc_noReservation=لا يوجد حجز مفتوح لبطاقة العمل هذه على بند المخزون هذا.~jc_reservationFailed=تعذّر التحقق من الحجوزات. لا يزال بالإمكان إرسال الصرف.~jc_offline=لا يوجد اتصال. لم يُسجَّل شيء؛ حاول مرة أخرى عند الاتصال.~jc_failed=تعذّر تحريك المخزون. يرجى المحاولة مرة أخرى.~jc_onlineNote=يتطلب اتصالاً. لا يتحرك المخزون إلا بعد تأكيد الخادم.~jc_returnNote=يقتصر الإرجاع على ما صُرف لهذه البطاقة من هذا البند، ويعود بتكلفة الصرف نفسها.~sr_entry=استلام بضاعة~sr_title=استلام بضاعة~sr_intro=سجّل ما وصل مقابل أمر شراء معتمد. لا تدخل الكمية إلى المخزون إلا بعد موافقة شخص آخر.~sr_noLines=لا توجد بنود مفتوحة في أوامر الشراء~sr_noLinesBody=لا يوجد شيء مفتوح للاستلام في مواقعك. يجب أن يكون أمر الشراء معتمدًا أو صادرًا للمورّد وفيه بنود، وأن تكون مواقعك مخصصة لك بالاسم.~sr_search=ابحث برقم أمر الشراء أو رمز الصنف أو اسمه~sr_open=المتبقي %n~sr_ordered=كمية أمر الشراء %n~sr_mine=آخر استلاماتي~sr_status_pending=بانتظار الموافقة~sr_status_approved=معتمد وأُدخل في المخزون~sr_status_rejected=مرفوض~sr_status_cancelled=مسحوب~sr_formTitle=تسجيل التسليم~sr_qtyReceived=الكمية المستلمة~sr_qtyRejected=الكمية المرفوضة~sr_rejectionReason=سبب الرفض~sr_location=موقع الاستلام~sr_noLocation=لا يوجد موقع استلام في هذا الموقع. اطلب من المسؤول إضافته.~sr_deliveryNoteNo=رقم إشعار التسليم (اختياري)~sr_notes=ملاحظات (اختياري)~sr_photo=صورة إشعار التسليم (اختياري)~sr_photoTaken=تم إرفاق الصورة~sr_photoRemove=إزالة الصورة~sr_noPrice=سعر الوحدة والتكلفة محددان في أمر الشراء، ولا يمكنك تعديلهما.~sr_send=إرسال للموافقة~sr_sent=تم إرسال الاستلام للموافقة~sr_alreadySent=تم إرسال هذا الاستلام من قبل~sr_withdraw=سحب~sr_withdrawn=تم سحب الاستلام~sr_offline=لا يوجد اتصال. لم يُرسل شيء. أعد المحاولة عند الاتصال، ولن يُسجّل الاستلام نفسه مرتين.~sr_failed=تعذّر إرسال الاستلام. أعد المحاولة.~sr_photoFailed=تعذّر رفع الصورة. لم يُرسل شيء. أعد المحاولة أو أزل الصورة.~sr_qtyRequired=أدخل الكمية المستلمة.~sr_qtyPositive=يجب أن تكون الكمية أكبر من صفر.~sr_qtyTooLarge=هذه الكمية كبيرة جدًا.~sr_rejectedRange=لا يمكن أن تكون الكمية المرفوضة سالبة أو أكبر من المستلمة.~sr_reasonRequired=اذكر سبب رفض البضاعة.~sr_overOpen=أكثر من الكمية المتبقية في هذا البند.~sr_locationRequired=اختر موقع الاستلام.~sr_noteTooLong=رقم إشعار التسليم طويل جدًا.~sr_onlineNote=يعمل مع الاتصال فقط. لا يتغير المخزون حتى يوافق شخص آخر.~sr_qtyInvalid=اكتب الكمية رقمًا فقط، مثل 12 أو 2.5، دون فواصل.~sr_rejectedInvalid=اكتب الكمية المرفوضة رقمًا فقط، أو اتركها فارغة.~sr_photoOffline=لا يوجد اتصال. اتصل قبل التقاط الصورة، فهي تُرفع مع الاستلام.~sr_withdrawTitle=سحب هذا الاستلام؟~sr_withdrawBody=لن يُرسل للموافقة ولن يتغير المخزون. يمكنك تسجيل التسليم مرة أخرى.~sr_keep=إبقاؤه~sr_errSite=هذا الموقع غير مخصص لك بالاسم. اطلب من المسؤول إضافته إلى مواقعك.~sr_errPoStatus=أمر الشراء هذا لم يُعتمد ولم يصدر للمورّد بعد.~sr_errLineClosed=بند أمر الشراء هذا مغلق بالفعل.~sr_errNotKeeper=لا يمكن تسجيل البضاعة المستلمة إلا لأمين مستودع معتمد.~sr_more=المزيد~sr_noMatch=لا يوجد بند مفتوح يطابق بحثك.~removePhoto=إزالة الصورة~sr_photoKept=الصورة محفوظة على هذا الهاتف. أرسل مرة أخرى عند توفر الاتصال.~corr_action=تصحيح المخزون هنا~corr_title=تصحيح المخزون هنا~corr_note=لا يتغير المخزون الآن. يراجع شخص آخر طلبك وصورك، ولا يُصحح المخزون إلا بعد الموافقة.~corr_inSystem=في النظام~corr_countedShort=المعدود الآن~corr_difference=الفرق~corr_countedNow=الكمية في هذا الموقع الآن~corr_reasonPick=لماذا يوجد اختلاف؟~corr_r_miscounted=خطأ في العد~corr_r_found_elsewhere=وُجد في موقع آخر~corr_r_damaged=تالف~corr_r_missing=مفقود~corr_r_wrong_item=صنف خاطئ~corr_r_entry_error=خطأ في الإدخال~corr_r_other=أخرى~corr_noteOptional=ملاحظة (اختياري)~corr_noteRequired=اذكر ما الخطأ~corr_photos=الصور (صورة واحدة على الأقل)~corr_photoHint=صوّر الرف أو الخانة لإظهار الموجود فعلاً. حتى 6 صور.~corr_moveToggle=وُجد جزء منه في موقع آخر~corr_moveHint=تُضاف الكمية الموجودة هناك إلى ذلك الموقع عند الموافقة.~corr_moveTo=وُجد في~corr_moveQty=الكمية الموجودة هناك~corr_blindNote=عد أعمى: لا تظهر كمية النظام. أدخل ما عددته.~corr_send=إرسال للموافقة~corr_sent=أُرسل للموافقة.~corr_savedOffline=حُفظ على هذا الهاتف. يُرسل تلقائياً عند عودة الاتصال.~corr_saveFailed=تعذر حفظ الطلب على هذا الهاتف. حاول مرة أخرى.~corr_currentFailed=تعذرت قراءة الكمية في هذا الموقع. تحقق من الاتصال وحاول مرة أخرى.~corr_qtyRequired=أدخل الكمية في هذا الموقع الآن.~corr_reasonRequired=اذكر ما الخطأ (3 أحرف على الأقل).~corr_reasonTooLong=اجعل الملاحظة أقل من 1000 حرف.~corr_qtyInvalid=يجب أن تكون الكمية رقماً، صفراً أو أكثر.~corr_moveQtyInvalid=أدخل عدد ما وُجد في الموقع الآخر.~corr_moveSame=يجب أن يكون الموقع الآخر مختلفاً.~corr_movePick=اختر الموقع الذي وُجد فيه.~corr_noChange=الكمية مطابقة للنظام. لا يوجد ما يُصحح.~corr_photoRequired=التقط صورة واحدة على الأقل.~corr_photoTooMany=حتى 6 صور.~corr_photoFailed=تعذر التقاط الصورة أو رفعها. حاول مرة أخرى.~corr_photoLost=حُذفت صورة من هذا الهاتف قبل إرسالها. أعد تقديم الطلب.~corr_failed=تعذر إرسال الطلب. حاول مرة أخرى.~corr_notSetUp=تصحيحات المخزون غير مفعلة على الخادم بعد.~corr_offline=لا يوجد اتصال. سيُرسل عند عودة الاتصال.~corr_alreadyOpen=يوجد طلب تصحيح بانتظار القرار لهذا الموقع.~corr_notYours=لا يطلب التصحيح من هذا القيد إلا من سجّله.~corr_notFound=لم يُعثر على هذا القيد أو الموقع.~corr_changed=تغير المخزون هنا منذ فتحته. حدّث الصفحة وأعد العد.~corr_stale=تغير المخزون منذ هذا الطلب. اطلب إعادة العد.~corr_ownRequest=لا يمكنك البت في طلبك.~corr_adminOnly=لا يرحّل تصحيح المخزون إلا المسؤول.~corr_noApprove=تحتاج صلاحية الموافقة على تسويات المخزون.~corr_alreadyDecided=تم البت في هذا الطلب مسبقاً.~corr_rejectNote=اذكر سبب الرفض.~corr_scope=هذا الموقع خارج مواقعك.~corr_itemSection=التصحيحات~corr_reviewOpen=مراجعة الطلبات~corr_reviewTitle=تصحيحات مخزون للمراجعة~corr_reviewEmpty=لا توجد طلبات تصحيح بانتظار القرار.~corr_search=ابحث برمز الصنف أو الاسم أو الموقع~corr_noMatch=لا يوجد طلب منتظر يطابق بحثك.~corr_none=لا توجد تصحيحات لهذا الصنف.~corr_waitingPhone=بانتظار الإرسال من هذا الهاتف.~corr_movedLine=%q وُجد في %l~corr_by=طلبه %n~corr_decidedBy=قرره %n~corr_yours=طلبك: يبت فيه شخص آخر.~corr_approve=موافقة وتصحيح~corr_reject=رفض~corr_rejectTitle=رفض هذا التصحيح؟~corr_rejectWhy=لماذا يُرفض؟~corr_cancel=إلغاء~corr_approved=تمت الموافقة. صُحح المخزون.~corr_rejected=رُفض. لم يتغير المخزون.~corr_s_submitted=بانتظار القرار~corr_s_approved=موافق عليه~corr_s_rejected=مرفوض~corr_s_cancelled=مسحوب~corr_lastCounted=عُدّ %d~corr_lastMoved=تحرك %d~corr_locationsN=%n مواقع~retry=حاول مرة أخرى~pi_fitsVehicle=تناسب المركبة~pi_neededAt=مطلوبة في~pi_useUnread=تعذر تحميل تفاصيل المركبة والمواقع.~home_storeTools=المزيد من أدوات المخزن~pi_noAccess=لا يمكن فتح الجرد الفعلي: صلاحية جرد المخزون متوقفة لحسابك. اطلب من المسؤول تفعيلها.';

  @override
  String get captchaSemanticLabel => 'التحقق الأمني';

  @override
  String get captchaLoading => 'جارٍ تحميل التحقق الأمني...';

  @override
  String get captchaPrompt => 'أكمل التحقق الأمني للمتابعة.';

  @override
  String get captchaSolved => 'اكتمل التحقق الأمني.';

  @override
  String get captchaExpired => 'انتهت صلاحية التحقق الأمني. حاول مرة أخرى.';

  @override
  String get captchaLoadFailed =>
      'تعذر تحميل التحقق الأمني. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get captchaTimedOut =>
      'يستغرق التحقق الأمني وقتًا طويلًا. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get captchaRefused =>
      'لم يتم قبول التحقق الأمني. أكمله مرة أخرى ثم أعد المحاولة.';

  @override
  String vehicle360TyreMapFrom(String date) {
    return 'من الفحص بتاريخ $date';
  }

  @override
  String get vehicle360TyreMapLoadFailed => 'تعذّر تحميل قراءات الإطارات';

  @override
  String get inspectionMeterLooksLikeDate =>
      'هذا تاريخ وليس قراءة. اتركه فارغاً إذا لم يكن للآلة عداد.';

  @override
  String get approvalsBulkSelect => 'تحديد';

  @override
  String get approvalsBulkSelectAll => 'تحديد الكل';

  @override
  String approvalsBulkApproveSelected(int count) {
    return 'اعتماد $count محددة';
  }

  @override
  String get approvalsBulkNoSignatureTitle => 'احفظ توقيعك أولاً';

  @override
  String get approvalsBulkNoSignatureMessage =>
      'اعتماد عدة فحوصات معاً يوقّع كل واحد بتوقيعك المحفوظ. ارسم توقيعك واحفظه في الملف الشخصي ثم حاول مرة أخرى.';

  @override
  String get approvalsBulkSignatureUnavailable =>
      'تعذّر التحقق من توقيعك المحفوظ. تحقق من الاتصال وحاول مرة أخرى.';

  @override
  String approvalsBulkConfirmTitle(int count) {
    return 'اعتماد $count فحوصات؟';
  }

  @override
  String get approvalsBulkConfirmMessage =>
      'يُوقّع كل فحص بتوقيعك المحفوظ. الفحوصات التي تنقصها قراءات الإطارات تُتخطّى وتبقى قيد الانتظار.';

  @override
  String get approvalsBulkResultTitle => 'انتهى الاعتماد الجماعي';

  @override
  String approvalsBulkResultMessage(
      int approved, int skipped, int decided, int failed) {
    return 'تم الاعتماد: $approved\nتم التخطي لنقص قراءات الإطارات: $skipped\nقرّر فيها شخص آخر: $decided\nفشل: $failed';
  }

  @override
  String approvalsBulkProgress(int done, int total) {
    return 'جارٍ اعتماد $done من $total';
  }

  @override
  String get driverChargeSectionTitle => 'المبالغ المطلوبة مني';

  @override
  String get driverChargeNone => 'لا توجد مبالغ مسجلة على هذا السائق.';

  @override
  String driverChargeOutstanding(String amount) {
    return 'المتبقي: $amount';
  }

  @override
  String get driverChargeFilterAll => 'الكل';

  @override
  String get driverChargeLoadError =>
      'تعذر تحميل المبالغ. تحقق من الاتصال وأعد المحاولة.';

  @override
  String get driverChargeLoadMore => 'تحميل المزيد';

  @override
  String driverChargeDetailTitle(String number) {
    return 'مطالبة $number';
  }

  @override
  String get driverChargeAmount => 'المبلغ';

  @override
  String get driverChargeDeducted => 'المخصوم حتى الآن';

  @override
  String get driverChargeStatusLabel => 'الحالة';

  @override
  String get driverChargeCategoryLabel => 'الفئة';

  @override
  String get driverChargeLinkedRecord => 'السجل المرتبط';

  @override
  String get driverChargeVehicle => 'المركبة';

  @override
  String get driverChargeIncident => 'تاريخ ووقت الواقعة';

  @override
  String get driverChargeIssuedAt => 'تاريخ الإصدار';

  @override
  String get driverChargeNotifiedAt => 'تاريخ إبلاغك';

  @override
  String get driverChargeBasis => 'السبب المكتوب للمطالبة';

  @override
  String get driverChargeEvidence => 'الأدلة';

  @override
  String get driverChargeNoEvidence =>
      'لا توجد أدلة مدرجة. تعتمد المطالبة على السجل المرتبط.';

  @override
  String get driverChargeSignatures => 'التواقيع';

  @override
  String driverChargeSignedBy(String name, String time) {
    return 'وقّع $name في $time (وقت الخادم)';
  }

  @override
  String get driverChargeSignatureHidden =>
      'صورة التوقيع غير معروضة لمستوى صلاحيتك.';

  @override
  String get driverChargeDecisions => 'المراجعات والقرارات';

  @override
  String get driverChargeNoDecisions => 'لم تسجل أي مراجعة بعد.';

  @override
  String get driverChargeSchedule => 'جدول الخصم';

  @override
  String get driverChargeNoSchedule => 'لا يوجد خصم مجدول.';

  @override
  String driverChargeInstalmentLine(
      String month, String amount, String status) {
    return '$month: $amount ($status)';
  }

  @override
  String driverChargeCapLine(String percent) {
    return 'لا يجوز أن يتجاوز أي قسط شهري $percent% من الراتب.';
  }

  @override
  String get driverChargeAppealTitle => 'الاعتراض';

  @override
  String get driverChargeNoAppeal => 'لم يقدم أي اعتراض.';

  @override
  String driverChargeAppealFiled(String time) {
    return 'قدم الاعتراض في $time';
  }

  @override
  String driverChargeAppealOutcome(String outcome) {
    return 'النتيجة: $outcome';
  }

  @override
  String get driverChargeAppealPending =>
      'بانتظار قرار من شخص لم يصدر هذه المطالبة ولم يراجعها.';

  @override
  String get driverChargeTimeline => 'السجل الكامل';

  @override
  String get driverChargeSharePdf => 'مشاركة الإشعار بصيغة PDF';

  @override
  String get driverChargePdfFailed => 'تعذر إنشاء ملف الإشعار. أعد المحاولة.';

  @override
  String get driverChargeRespond => 'الرد على هذه المطالبة';

  @override
  String get driverChargeAccept => 'قبول';

  @override
  String get driverChargeDispute => 'اعتراض على المطالبة';

  @override
  String get driverChargeStatementTitle => 'الإقرار الذي توقع عليه';

  @override
  String get driverChargeStatementLanguage => 'لغة الإقرار الذي توقع عليه';

  @override
  String get driverChargeStatementReadAloud =>
      'إذا كنت لا تستطيع القراءة، اطلب من مشرفك أن يقرأها لك قبل التوقيع.';

  @override
  String get driverChargePhotosTitle => 'صور هذه المطالبة';

  @override
  String get driverChargePhotosNone => 'لا توجد صور مرفقة بهذه المطالبة.';

  @override
  String get driverChargePhotoUnavailable => 'تعذر تحميل الصورة.';

  @override
  String get driverChargePhotosSeen => 'انظر إلى الصور قبل أن تجيب.';

  @override
  String get driverChargeKsaRule =>
      'يطبق نظام العمل السعودي على هذه المطالبة. التلف أو الفقد: فقط إذا كان بسبب خطئك أو مخالفتك لتعليمات الشركة، وليس بسبب طرف آخر أو قوة قاهرة، وبحد أقصى أجر 5 أيام في الشهر. أي مطالبة أخرى، ومنها المخالفة المرورية: فقط بموافقتك الكتابية. مجموع الخصومات: بحد أقصى نصف الأجر. لديك 15 يوم عمل من يوم استلامك هذه المطالبة للاعتراض.';

  @override
  String get driverChargeOtherRule =>
      'يطبق حد الشركة على هذه المطالبة. هذه القاعدة لا تزال تحتاج إلى تأكيد قانوني في هذه الدولة.';

  @override
  String get driverChargeBlockNoFault =>
      'نظام العمل السعودي (المادة 91): التلف كان بسبب طرف آخر أو قوة قاهرة، لذا لا يخصم من السائق أبدا.';

  @override
  String get driverChargeFaultForceMajeure => 'قوة قاهرة (لا يخصم)';

  @override
  String get driverChargeFaultThirdParty => 'خطأ طرف آخر (لا يخصم)';

  @override
  String get driverChargeFaultInstruction => 'مخالفة تعليمات الشركة';

  @override
  String get driverChargeFaultDriver => 'خطأ السائق نفسه';

  @override
  String get driverChargeFaultNone => 'غير مسجلة';

  @override
  String get driverChargeFaultTitle => 'نتيجة التحقق من الخطأ (المادة 91)';

  @override
  String get driverChargePdfFontFailed =>
      'تعذر تحميل الحروف العربية والأردية، لذا لم تصنع الورقة. تحقق من الاتصال بالإنترنت وحاول مرة أخرى.';

  @override
  String get driverChargePhotoOpen => 'افتح الصورة بحجم أكبر';

  @override
  String get driverChargePhotoRetry => 'إعادة المحاولة';

  @override
  String get driverChargePhotosWait => 'انتظر حتى تحمل كل الصور قبل أن توقع.';

  @override
  String get driverChargePhotosBlocked =>
      'تعذر تحميل صورة. يجب أن ترى كل الصور قبل أن توقع. اضغط إعادة المحاولة.';

  @override
  String get driverChargeOtherRuleDriver =>
      'يطبق حد الخصم الخاص بالشركة على هذه المطالبة.';

  @override
  String driverChargeObjectionUntil(String date) {
    return 'يمكنك الاعتراض حتى $date.';
  }

  @override
  String get driverChargeLangEnglish => 'English';

  @override
  String get driverChargeLangArabic => 'العربية';

  @override
  String get driverChargeLangUrdu => 'اردو';

  @override
  String driverChargeStatementConsent(String amount) {
    return 'أنا السائق المذكور اسمه في هذه الورقة. اطلعت على هذه المطالبة: السبب والأدلة والصور. أوافق على أنني ملزم بدفع مبلغ $amount إجمالا عن هذه المطالبة. وأوافق على أن تخصم الشركة هذا المبلغ من راتبي على أجزاء شهرية. لن يزيد جزء أي شهر عن الحد الشهري الذي يسمح به النظام، وسيعرض علي مبلغ كل شهر قبل خصمه. هذه الموافقة تخص هذه المطالبة فقط. ويحق لي الاعتراض خلال المدة المكتوبة في هذه الورقة.';
  }

  @override
  String get driverChargeStatementDispute =>
      'أنا السائق المذكور اسمه في هذه الورقة. استلمت هذه المطالبة واطلعت على السبب والأدلة والصور. لا أوافق على هذه المطالبة للأسباب التي كتبتها. توقيعي يثبت فقط أنني استلمت هذه الورقة، ولا يعني أنني موافق. ويحق لي الاعتراض خلال المدة المكتوبة في هذه الورقة.';

  @override
  String get driverChargeStatementWitness =>
      'رأيت أن ورقة هذه المطالبة سلمت إلى السائق المذكور اسمه فيها، وأن السائق رفض التوقيع عليها أو الرد. تاريخ ووقت هذا السجل يحددهما النظام.';

  @override
  String get driverChargeBlockTitle => 'لا يمكن جدولة الخصم بعد';

  @override
  String get driverChargeBlockConsent =>
      'نظام العمل السعودي (المادة 92): لا يجوز خصم هذه المطالبة من الراتب إلا بموافقة السائق الكتابية. السائق لم يوافق، لذلك لا يمكن خصمها.';

  @override
  String get driverChargeBlockObjection =>
      'يوجد اعتراض مفتوح. يجب البت فيه أولا.';

  @override
  String driverChargeBlockWindow(String date) {
    return 'لا يزال بإمكان السائق الاعتراض حتى $date. لا يمكن جدولة أي خصم قبل ذلك.';
  }

  @override
  String driverChargeBlockWindowKsa(String date) {
    return 'نظام العمل السعودي (المادة 91): للسائق 15 يوم عمل للاعتراض، حتى $date. لا يمكن جدولة أي خصم قبل ذلك.';
  }

  @override
  String get driverChargeStatementMissing =>
      'تعذر تحميل الإقرار. حدّث الصفحة قبل التوقيع.';

  @override
  String get driverChargeAcknowledge =>
      'قرأت هذا الإقرار وأوافق على التوقيع عليه.';

  @override
  String get driverChargeExplanation => 'لماذا تعترض على هذه المطالبة؟';

  @override
  String get driverChargeSignBelow => 'وقّع أدناه';

  @override
  String get driverChargeSubmit => 'التوقيع والإرسال';

  @override
  String get driverChargeAppealAction => 'الاعتراض على هذه المطالبة';

  @override
  String get driverChargeAppealReason => 'أسباب اعتراضك';

  @override
  String get driverChargeAppealSubmit => 'إرسال الاعتراض';

  @override
  String get driverChargeAppealOnce =>
      'يمكنك الاعتراض على المطالبة مرة واحدة فقط. يقرر في الاعتراض شخص لم يصدرها ولم يعتمدها.';

  @override
  String get driverChargeIssueExplanation =>
      'اكتب 10 أحرف على الأقل لتوضيح سبب اعتراضك.';

  @override
  String get driverChargeIssueAck => 'أكد أنك قرأت الإقرار.';

  @override
  String get driverChargeIssueSignature => 'وقّع قبل الإرسال.';

  @override
  String get driverChargeIssueReason =>
      'اكتب 10 أحرف على الأقل لأسباب الاعتراض.';

  @override
  String get driverChargeOffline =>
      'أنت غير متصل. يسجل الرد على المطالبة عبر الاتصال فقط، لذلك لم يحفظ شيء. اتصل بالإنترنت وأعد المحاولة.';

  @override
  String get driverChargeSaved => 'سجل ردك بوقت الخادم.';

  @override
  String get driverChargeAppealSaved => 'سجل اعتراضك.';

  @override
  String get driverChargeStaffReadOnly =>
      'تسجل الإشعارات والمراجعات والجدولة والخصومات عبر الويب. تعرضها هذه الشاشة للاطلاع فقط.';

  @override
  String get driverChargeNoActions =>
      'لا يوجد إجراء مطلوب منك على هذه المطالبة.';

  @override
  String get driverChargeStatusIssued => 'صدرت ولم ترسل إليك بعد';

  @override
  String get driverChargeStatusNotified => 'بانتظار ردك';

  @override
  String get driverChargeStatusAccepted => 'قبلها السائق';

  @override
  String get driverChargeStatusDisputed => 'اعترض عليها السائق';

  @override
  String get driverChargeStatusRefused => 'سجل الرفض بحضور شاهد';

  @override
  String get driverChargeStatusSupervisorApproved => 'اعتمدها المشرف';

  @override
  String get driverChargeStatusFinanceApproved => 'اعتمدتها المالية';

  @override
  String get driverChargeStatusUnderAppeal => 'قيد الاعتراض';

  @override
  String get driverChargeStatusScheduled => 'الخصم مجدول';

  @override
  String get driverChargeStatusDeducted => 'خصمت بالكامل';

  @override
  String get driverChargeStatusWaived => 'تم الإعفاء';

  @override
  String get driverChargeStatusCancelled => 'ألغيت لأنها صدرت خطأ';

  @override
  String get driverChargeCatTrafficFine => 'مخالفة مرورية';

  @override
  String get driverChargeCatAccidentDamage => 'ضرر حادث';

  @override
  String get driverChargeCatTyreDamage => 'ضرر إطار';

  @override
  String get driverChargeCatMissingItem => 'قطعة مفقودة';

  @override
  String get driverChargeCatHandoverDamage => 'ضرر عند التسليم';

  @override
  String get driverChargeCatOther => 'أخرى';

  @override
  String get driverChargeSrcAccident => 'ملف حادث';

  @override
  String get driverChargeSrcHandover => 'تسليم مركبة';

  @override
  String get driverChargeSrcInspection => 'فحص';

  @override
  String get driverChargeSrcChecklist => 'قائمة تحقق';

  @override
  String get driverChargeSrcTyre => 'سجل إطار';

  @override
  String get driverChargeSrcFine => 'سجل مخالفة مرورية';

  @override
  String get driverChargeSrcNone => 'لا يوجد سجل مرتبط';

  @override
  String get driverChargeReplaced =>
      'ألغيت هذه المطالبة لأنها صدرت خطأ واستبدلت بمطالبة أخرى.';

  @override
  String get handoverAuthSignaturesTitle => 'تواقيع السائقين';

  @override
  String get handoverAuthHanding => 'المسلّم';

  @override
  String get handoverAuthReceiving => 'المستلم';

  @override
  String get handoverAuthNotSigned => 'لم يوقع';

  @override
  String handoverAuthSignedLine(String name, String time) {
    return '$name، وقّع في $time (وقت الخادم)';
  }

  @override
  String get handoverAuthSignHanding => 'التوقيع بصفتي السائق المسلّم';

  @override
  String get handoverAuthSignReceiving => 'التوقيع بصفتي السائق المستلم';

  @override
  String get handoverAuthSignerName => 'اسم الشخص الموقّع';

  @override
  String get handoverAuthSignerHint =>
      'مطلوب فقط إذا لم يختر السائق من سجل السائقين.';

  @override
  String get handoverAuthHandingFirst =>
      'يوقع السائق المسلّم أولاً ثم السائق المستلم.';

  @override
  String get handoverAuthFrozen => 'سجل موقّع. المحتوى مقفل ولا يمكن تغييره.';

  @override
  String get handoverAuthLocation => 'موقع التسليم';

  @override
  String handoverAuthLocationCaptured(String coords) {
    return 'سجله الجهاز: $coords';
  }

  @override
  String get handoverAuthLocationDenied => 'رفض إذن الموقع.';

  @override
  String get handoverAuthLocationUnavailable => 'تعذرت قراءة الموقع.';

  @override
  String get handoverAuthLocationNone =>
      'لم يسجل موقع بعد. يسجل الموقع مع كل توقيع.';

  @override
  String get handoverAuthOpenMap => 'فتح في الخريطة';

  @override
  String get handoverAuthReadingLocation => 'جارٍ قراءة موقع الجهاز...';

  @override
  String get handoverAuthSignSubmit => 'تسجيل التوقيع';

  @override
  String get handoverAuthOffline =>
      'أنت غير متصل. يسجل توقيع التسليم عبر الاتصال فقط، لذلك لم يحفظ شيء. اتصل بالإنترنت وأعد المحاولة.';

  @override
  String get handoverAuthSigned => 'سجل التوقيع بوقت الخادم.';

  @override
  String handoverAuthDocumentNo(String number) {
    return 'رقم المستند $number';
  }

  @override
  String get handoverAuthHourMeter => 'عداد الساعات (ساعة)';

  @override
  String get handoverAuthSite => 'الموقع';

  @override
  String get handoverAuthDriverRegister => 'اختيار من سجل السائقين';

  @override
  String get handoverAuthDriverNotListed => 'غير موجود في السجل';

  @override
  String get handoverAuthSigningStepInfo =>
      'يوقع السائقان في صفحة التسليم بعد حفظه وأثناء الاتصال. يختم كل توقيع بوقت الخادم وموقع الجهاز، ويقفل السجل بعد التوقيع الأول.';

  @override
  String get handoverAuthOpenToSign =>
      'حفظ التسليم كمسودة. افتحه الآن لجمع التوقيعين.';

  @override
  String get handoverAuthLegacySignature =>
      'توقيع السائق المسجل قبل التوقيع من الطرفين';

  @override
  String get handoverAuthNotAvailable =>
      'التوقيع من الطرفين غير متاح على الخادم بعد. اسأل المسؤول.';

  @override
  String get storeHistoryCopyCatalog =>
      'historyTitle=سجل المخزن~itemTitle=صنف المخزون~onHand=المتوفر~reserved=المحجوز~available=المتاح~minLevel=الحد الأدنى~criticalLevel=الحد الحرج~levelsNote=يحدد المسؤول حدود إعادة الطلب من الويب.~recent=آخر الحركات~fullHistory=السجل الكامل~loadMore=عرض المزيد~noMovements=لا توجد حركات بعد~noMovementsBody=تظهر هنا الاستلامات والصرف والتحويلات والجرد لهذا الصنف بعد ترحيلها.~noMatch=لا توجد حركات تطابق هذه المرشحات~noMatchBody=وسّع نطاق التواريخ أو امسح أحد المرشحات.~balanceAfter=الرصيد~by=بواسطة~ref=المرجع~unknownUser=غير مسجل~cat_receipt=استلام~cat_issue=صرف~cat_returned=إرجاع~cat_transfer=تحويل~cat_adjustment=تسوية~cat_count=جرد~cat_opening=رصيد افتتاحي~cat_erpLedger=دفتر ERP~cat_other=أخرى~filter_all=كل الأنواع~dateRange=التواريخ~anyDate=أي تاريخ~allLocations=كل المواقع~location=الموقع~searchItem=ابحث عن صنف~clearFilters=مسح المرشحات~type=النوع~stockIn=الوارد~stockOut=الصادر~net=صافي التغير~openingsNote=الأرصدة الافتتاحية لا تُحسب ضمن الوارد.~byMonth=حسب الشهر~summaryFailed=تعذر تحميل الإجماليات.~summaryCapped=الحركات كثيرة جداً لحساب الإجمالي. ضيّق نطاق التواريخ.~receive=استلام مخزون~type_receipt=استلام (مخزون جديد)~type_returned=إرجاع إلى المخزن~quantity=الكمية~reference=المرجع (إذن استلام، أمر عمل)~reason=ملاحظة~post=ترحيل~cancel=إلغاء~postedTitle=تم ترحيل المخزون~postedBody=الرصيد الجديد~done=تم~receiveNote=يُرحّل مباشرة إلى دفتر المخزون. يتحقق الخادم من صلاحيتك لهذا النوع.~qtyRequired=أدخل الكمية~qtyPositive=يجب أن تكون الكمية أكبر من صفر~qtyWhole=استخدم عدداً صحيحاً~qtyTooLarge=الكمية كبيرة جداً~refTooLong=المرجع طويل جداً~postOffline=لا يوجد اتصال. لم يُرحّل شيء؛ أعد المحاولة عند الاتصال.~postFailed=تعذر ترحيل الحركة.~loadFailed=تعذر تحميل سجل المخزون.~openItem=فتح تفاصيل الصنف';

  @override
  String handoverAuthOnBehalf(String name) {
    return 'أوقّع نيابة عن $name';
  }

  @override
  String get handoverAuthOnBehalfRequired => 'أكد أنك توقع نيابة عن هذا الشخص.';

  @override
  String get handoverAuthBlocked =>
      'حسابك مرتبط بالسائق الآخر في هذا التسليم، لذلك لا يمكنك التوقيع عن هذا الطرف. اترك هذا التوقيع للسائق أو للمشرف.';

  @override
  String get handoverAuthSignedOnBehalf => 'وقّع عنه مشرف نيابة عنه';

  @override
  String get handoverAuthSentBack =>
      'أعيد للتصحيح. حذفت التواقيع. صحح التسليم ووقّع مرة أخرى.';

  @override
  String get handoverAuthBadSignature =>
      'تعذرت قراءة التوقيع. امسحه ووقّع مرة أخرى.';

  @override
  String get driverChargeWitnessConfirm => 'تأكيد الرفض الذي شهدته';

  @override
  String get driverChargeWitnessIntro =>
      'سميت شاهداً على رفض السائق التوقيع على هذا الإشعار. أكد فقط ما رأيته بنفسك.';

  @override
  String get driverChargeWitnessPending =>
      'سجل الرفض. بانتظار تأكيد الشاهد المسمى من حسابه.';

  @override
  String get driverChargeWitnessSaved => 'سجل تأكيدك كشاهد بوقت الخادم.';

  @override
  String get handoverAuthReceivingOtherAccount =>
      'قدمت توقيع التسليم من هذا الحساب. يجب أن يأتي توقيع الاستلام من شخص آخر: حساب السائق المستلم نفسه أو مشرف مختلف.';

  @override
  String get handoverAuthSiteRequired =>
      'أدخل الموقع. لا يوجد موقع لهذه المركبة في سجل الأسطول.';

  @override
  String get handoverAuthSiteFromRegister =>
      'مأخوذ من سجل الأسطول لهذه المركبة.';

  @override
  String get signatureSignAgain =>
      'التوقيع قصير جداً ولا يمكن قراءته. يرجى التوقيع مرة أخرى بتوقيعك الكامل.';

  @override
  String get driverChargeLinkUnverified =>
      'الربط بالسجل المصدر غير مؤكد من السجل';

  @override
  String get driverChargeAppealClosedDeducted =>
      'بدأت الخصومات، لذلك لم يعد ممكناً الاعتراض على هذه المطالبة هنا. يمكن للمدير أو المالية الإعفاء من المتبقي.';

  @override
  String get profileSyncQueueTitle => 'قائمة المزامنة';

  @override
  String get syncQueueStatPending => 'قيد الانتظار';

  @override
  String get syncQueueStatAttention => 'تحتاج إلى متابعة';

  @override
  String get syncQueueStatSent => 'تم الإرسال';

  @override
  String get syncQueueStatSentCaption => 'لا يزال على هذا الجهاز';

  @override
  String syncQueueLastAttempt(String time) {
    return 'آخر محاولة مزامنة: $time';
  }

  @override
  String get syncQueueNoAttempt =>
      'لم تُسجَّل أي محاولة مزامنة على هذا الجهاز بعد';

  @override
  String get syncQueueRunning => 'تجري المزامنة الآن';

  @override
  String get syncQueueSyncNow => 'زامن الآن';

  @override
  String get syncQueueOfflineReason =>
      'أنت غير متصل. عملك محفوظ على هذا الهاتف وسيُرسل عند عودة الاتصال.';

  @override
  String get syncQueueNothingToSend => 'لا يوجد شيء بانتظار الإرسال.';

  @override
  String get syncQueueRequested =>
      'تم طلب المزامنة. تتحدّث هذه القائمة مع إرسال العناصر.';

  @override
  String get syncQueueRequestFailed => 'تعذّر بدء المزامنة. حاول مرة أخرى.';

  @override
  String get syncQueueEmptyTitle => 'تمت مزامنة كل شيء';

  @override
  String get syncQueueEmptyMessage =>
      'لا يوجد شيء من هذا الجهاز بانتظار الإرسال.';

  @override
  String get syncQueueLoadFailedTitle => 'تعذّرت قراءة قائمة المزامنة';

  @override
  String get syncQueueLoadFailedMessage =>
      'عملك المنتظر لا يزال على هذا الهاتف. حاول مرة أخرى.';

  @override
  String get syncQueueSectionItems => 'العناصر في القائمة';

  @override
  String syncTypeInspection(String asset) {
    return 'فحص $asset';
  }

  @override
  String syncQueueItemQueued(String time) {
    return 'أُضيف إلى القائمة $time';
  }

  @override
  String syncQueueAttempts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count محاولة',
      many: '$count محاولة',
      few: '$count محاولات',
      two: 'محاولتان',
      one: 'محاولة واحدة',
      zero: 'لم تتم المحاولة بعد',
    );
    return '$_temp0';
  }

  @override
  String syncQueueNextAttempt(String time) {
    return 'المحاولة التالية $time';
  }

  @override
  String get syncQueueStateWaiting => 'بانتظار الإرسال';

  @override
  String get syncQueueStateSending => 'يُرسل الآن';

  @override
  String get syncQueueStateRetrying => 'ستتم إعادة المحاولة';

  @override
  String get syncQueueStateOnHold => 'معلّق';

  @override
  String get syncQueueStateNeedsAttention => 'تحتاج إلى متابعة';

  @override
  String get syncQueueStateSent => 'تم الإرسال';

  @override
  String get syncQueueRetry => 'إعادة المحاولة';

  @override
  String get syncQueueRetried => 'أُعيد إلى القائمة.';

  @override
  String get syncQueueRetryNotNeeded =>
      'لم يعد هذا العنصر بانتظار إعادة المحاولة.';

  @override
  String get syncQueueRetryFailed =>
      'تعذّرت إعادة محاولة هذا العنصر. حاول مرة أخرى.';

  @override
  String get syncQueueErrorFallback => 'تعذّر إرسال هذا العنصر.';

  @override
  String get syncTypeTyreChange => 'تغيير إطار';

  @override
  String get syncTypeWorkOrder => 'أمر عمل';

  @override
  String get syncTypeRca => 'تحليل السبب الجذري';

  @override
  String get syncTypeReportIssue => 'مشكلة مُبلَّغ عنها';

  @override
  String get syncTypeStockAdjust => 'جرد المخزون';

  @override
  String get syncTypeWorkOrderStatus => 'حالة أمر العمل';

  @override
  String get syncTypeCorrectiveActionStatus => 'حالة الإجراء التصحيحي';

  @override
  String get syncTypeChecklistSubmission => 'قائمة تحقق';

  @override
  String get syncTypeChecklistAssignmentStatus => 'تكليف قائمة التحقق';

  @override
  String get syncTypeOdometerLog => 'قراءة العدّاد';

  @override
  String get syncTypeEngineHoursLog => 'قراءة ساعات المحرك';

  @override
  String get syncTypeReportAccident => 'تقرير حادث';

  @override
  String get syncTypeWashRecord => 'غسيل مركبة';

  @override
  String get syncTypeWorkshopEvent => 'نشاط الورشة';

  @override
  String get syncTypeInventoryCountLine => 'بند جرد المخزون';

  @override
  String get syncTypeUnknown => 'إدخال غير معروف';

  @override
  String get profileDraftsTitle => 'المسودات';

  @override
  String get profileDraftsEmptyTitle => 'لا توجد مسودات';

  @override
  String get profileDraftsEmptyMessage =>
      'تظهر هنا قوائم التحقق والفحوصات غير المكتملة التي تبدؤها على هذا الهاتف.';

  @override
  String get profileDraftsLoadFailedTitle => 'تعذّرت قراءة مسوداتك';

  @override
  String get profileDraftsLoadFailedMessage =>
      'مسوداتك لا تزال على هذا الهاتف. حاول مرة أخرى.';

  @override
  String get profileDraftKindChecklist => 'قائمة تحقق';

  @override
  String get profileDraftKindInspection => 'فحص';

  @override
  String profileDraftEdited(String time) {
    return 'آخر تعديل $time';
  }

  @override
  String get profileDraftNoAsset => 'لم يتم اختيار أصل بعد';

  @override
  String get profileDraftResume => 'متابعة';

  @override
  String get profileDraftDiscard => 'تجاهل';

  @override
  String get profileDraftDiscardTitle => 'هل تريد تجاهل هذه المسودة؟';

  @override
  String get profileDraftDiscardMessage =>
      'سيُحذف كل ما سُجِّل في هذه المسودة من هذا الهاتف، بما في ذلك الصور والتواقيع. لا يمكن التراجع عن ذلك.';

  @override
  String get profileDraftDiscarded => 'تم تجاهل المسودة.';

  @override
  String get profileDraftDiscardFailed => 'تعذّر تجاهل المسودة. حاول مرة أخرى.';

  @override
  String get syncQueueInspectionRetried =>
      'تمت محاولة إرسال فحوصاتك مرة أخرى. الحالة أدناه محدّثة.';

  @override
  String get accidentTasksTitle => 'مهام الحوادث الخاصة بي';

  @override
  String get accidentTasksAssignedToMe => 'مسندة إليّ';

  @override
  String get accidentTasksForMyTeam => 'لفريقي';

  @override
  String get accidentTasksEmpty => 'لا يوجد ما ينتظرك في حالات الحوادث.';

  @override
  String get accidentTasksNotOn => 'تتبع مهام الحوادث غير مفعّل بعد.';

  @override
  String get accidentTasksLoading => 'جارٍ تحميل مهامك...';

  @override
  String get accidentTasksOverdue => 'متأخرة';

  @override
  String get accidentTasksDueSoon => 'مستحقة قريبًا';

  @override
  String get accidentTasksOnTime => 'في الوقت';

  @override
  String get accidentTasksNoTarget => 'بلا هدف زمني';

  @override
  String accidentTasksCase(String ref) {
    return 'الحالة $ref';
  }

  @override
  String accidentTasksInStep(String days) {
    return '$days في هذه الخطوة';
  }

  @override
  String accidentTasksDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      many: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String get accidentTasksToday => 'اليوم';

  @override
  String accidentTasksDue(String time) {
    return 'مستحقة $time';
  }

  @override
  String accidentTasksSummary(String open, String overdue) {
    return '$open مفتوحة، $overdue متأخرة';
  }

  @override
  String get accidentRegisterMine => 'الخاصة بي';

  @override
  String get accidentTasksRoleNames =>
      'admin=مسؤول~manager=مدير~director=مدير تنفيذي~inspector=مفتّش~tyre_man=فنّي إطارات~reporter=معدّ تقارير~driver=سائق~mechanic=ميكانيكي~electrician=كهربائي~maintenance_supervisor=مشرف الصيانة~workshop_supervisor=مشرف الورشة~tyre_data_collector=جامع بيانات الإطارات~pmv_manager=مدير المعدات والمركبات~workshop_area_manager=مدير منطقة الورشة~workshop_maintenance_area_manager=مدير منطقة صيانة الورشة~fleet_supervisor=مشرف الأسطول~fleet_incharge=مسؤول الأسطول~store_keeper=أمين المستودع';

  @override
  String get devicesTitle => 'الأجهزة';

  @override
  String get devicesProfileRowValue => 'المقاييس والماسحات والطابعات';

  @override
  String get devicesIntro =>
      'المقاييس والماسحات المحمولة وطابعات الملصقات المضافة على هذا الهاتف. أنت وحدك ترى هذه القائمة.';

  @override
  String get devicesEmptyTitle => 'لا توجد أجهزة بعد';

  @override
  String get devicesEmptyMessage =>
      'أضف مقياس عمق المداس أو الضغط، أو ماسحاً محمولاً، أو طابعة ملصقات.';

  @override
  String get devicesLoadFailed =>
      'تعذرت قراءة الأجهزة المحفوظة على هذا الهاتف.';

  @override
  String get devicesAdd => 'إضافة جهاز';

  @override
  String get devicesKindTread => 'مقياس عمق المداس';

  @override
  String get devicesKindPressure => 'مقياس ضغط الإطار';

  @override
  String get devicesKindCombined => 'مقياس المداس والضغط';

  @override
  String get devicesKindScanner => 'ماسح باركود أو RFID محمول';

  @override
  String get devicesKindRfid => 'قارئ RFID بتردد UHF';

  @override
  String get devicesKindPrinter => 'طابعة ملصقات';

  @override
  String get devicesTransportBle => 'بلوتوث';

  @override
  String get devicesTransportHid => 'وضع لوحة المفاتيح';

  @override
  String get devicesTransportNetwork => 'الشبكة';

  @override
  String get devicesTransportSimulator => 'محاكي (للاختبار فقط)';

  @override
  String get devicesBluetoothOff =>
      'البلوتوث مغلق. شغّله لإضافة جهاز بلوتوث أو استخدامه.';

  @override
  String get devicesPermissionDenied =>
      'لا يُسمح لتطبيق Tyre Pulse باستخدام البلوتوث. اسمح بذلك، أو فعّله من إعدادات الهاتف.';

  @override
  String get devicesBluetoothUnsupported =>
      'لا يدعم هذا الهاتف البلوتوث منخفض الطاقة. ما زالت أجهزة وضع لوحة المفاتيح والشبكة تعمل.';

  @override
  String get devicesAllowBluetooth => 'السماح بالبلوتوث';

  @override
  String get devicesScanning => 'جارٍ البحث عن الأجهزة القريبة…';

  @override
  String get devicesScanNone =>
      'لم يُعثر على أجهزة. أيقظ الجهاز وأبقه قريباً من الهاتف.';

  @override
  String get devicesScanAgain => 'البحث مجدداً';

  @override
  String get devicesUnnamed => 'جهاز بلا اسم';

  @override
  String get devicesChooseKind => 'ما نوع هذا الجهاز؟';

  @override
  String get devicesChooseConnection => 'كيف يتصل؟';

  @override
  String get devicesNameLabel => 'اسم الجهاز';

  @override
  String get devicesHostLabel => 'عنوان IP للطابعة';

  @override
  String get devicesPortLabel => 'المنفذ';

  @override
  String get devicesLanguageLabel => 'لغة الطابعة';

  @override
  String get devicesLabelSizeLabel => 'حجم الملصق';

  @override
  String get devicesSave => 'حفظ الجهاز';

  @override
  String get devicesFieldRequired => 'املأ هذا الحقل.';

  @override
  String get devicesHidHint =>
      'اقرن الجهاز أولاً بالهاتف كلوحة مفاتيح من إعدادات البلوتوث في الهاتف، ثم احفظه هنا.';

  @override
  String get devicesTest => 'اختبار';

  @override
  String get devicesTestRead => 'قراءة مرة واحدة';

  @override
  String get devicesTestPrint => 'طباعة ملصق تجريبي';

  @override
  String get devicesTestLabelName => 'ملصق اختبار Tyre Pulse';

  @override
  String devicesTestReading(String value) {
    return 'تمت القراءة: $value';
  }

  @override
  String get devicesTestPrinted => 'أُرسل الملصق التجريبي إلى الطابعة.';

  @override
  String get devicesForget => 'إزالة';

  @override
  String devicesForgetConfirm(String name) {
    return 'هل تريد إزالة $name؟ يمكنك إضافته لاحقاً.';
  }

  @override
  String devicesBattery(int level) {
    return 'البطارية $level%';
  }

  @override
  String get devicesErrorNotConnected =>
      'لم يتصل الجهاز. تأكد من تشغيله وقربه.';

  @override
  String get devicesErrorTimeout => 'لم يستجب الجهاز في الوقت المحدد.';

  @override
  String get devicesErrorNoReading =>
      'لم تصل أي قراءة. خذ القياس على المقياس وحاول مجدداً.';

  @override
  String get devicesErrorUnreadable =>
      'أرسل الجهاز بيانات لا يستطيع التطبيق قراءتها. تحتاج إعداداته إلى مواصفات الشركة المصنعة.';

  @override
  String get devicesErrorNotConfigured => 'تنقص هذا الجهاز إعدادات الاتصال.';

  @override
  String get devicesErrorPrintFailed =>
      'تعذرت طباعة الملصق. تأكد من وجود ورق وأن الطابعة تعمل.';

  @override
  String get devicesErrorUnsupported => 'لا يستطيع هذا الجهاز القيام بذلك.';

  @override
  String get devicesErrorVendorSdk =>
      'يحتاج هذا القارئ إلى برنامج الشركة المصنعة، وهو غير مثبت بعد. استخدمه في وضع لوحة المفاتيح حالياً.';

  @override
  String get gaugeReadPressure => 'قراءة الضغط من المقياس';

  @override
  String get gaugeReadTread => 'قراءة المداس من المقياس';

  @override
  String get gaugeNoGauge =>
      'لا يوجد مقياس مُعد لهذه القراءة. أضف واحداً من الملف الشخصي > الأجهزة.';

  @override
  String get gaugePickTitle => 'اختر مقياساً';

  @override
  String gaugeReadingFrom(String device) {
    return 'جارٍ القراءة من $device…';
  }

  @override
  String get gaugeConfirmTitle => 'استخدام هذه القراءة؟';

  @override
  String gaugeConfirmBody(String device, String value, String position) {
    return 'قاس $device القيمة $value على $position.';
  }

  @override
  String gaugeConfirmReplace(String old) {
    return 'سيحل هذا محل القيمة المُدخلة مسبقاً ($old).';
  }

  @override
  String get gaugeUseReading => 'استخدام القراءة';

  @override
  String get gaugeHidTitle => 'أرسل القراءة';

  @override
  String gaugeHidMessage(String device) {
    return 'اضغط زر الإرسال على $device. ستظهر القيمة أدناه.';
  }

  @override
  String get gaugeHidField => 'القيمة من المقياس';

  @override
  String gaugeValuePsi(String value) {
    return '$value psi';
  }

  @override
  String gaugeValueMm(String value) {
    return '$value مم';
  }

  @override
  String get hidScannerReady =>
      'الماسح المحمول جاهز: اضغط الزناد للبحث عن إطار أو أصل.';

  @override
  String get labelPrint => 'طباعة ملصق';

  @override
  String get labelChoosePrinter => 'طباعة الملصق على';

  @override
  String get labelPrintPdf => 'طابعة النظام أو PDF';

  @override
  String labelPrinted(String printer) {
    return 'أُرسل الملصق إلى $printer.';
  }

  @override
  String get labelUnicodeNote =>
      'النص العربي أو الأردي على هذا الملصق يُطبع بشكل صحيح فقط عبر طابعة النظام أو PDF.';

  @override
  String syncQueuePhotoFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تعذّر رفع $count صور',
      one: 'تعذّر رفع صورة',
    );
    return '$_temp0';
  }

  @override
  String get syncQueuePhotoRetry => 'إعادة رفع الصورة';

  @override
  String get syncQueuePhotoRetried =>
      'ستُعاد محاولة رفع الصورة في المزامنة التالية.';

  @override
  String get syncQueuePhotoRemove => 'إرسال بدون هذه الصورة';

  @override
  String get syncQueuePhotoRemoveTitle => 'الإرسال بدون هذه الصورة؟';

  @override
  String get syncQueuePhotoRemoveMessage =>
      'هذه الصورة دليل على السجل. إذا أزلتها فسيُرسل السجل بدونها ولا يمكن استعادتها من القائمة. التقطها من جديد من السجل إن أمكن.';

  @override
  String get syncQueuePhotoRemoveConfirm => 'إزالة الصورة';

  @override
  String get syncQueuePhotoRemoved => 'أُزيلت الصورة. سيُرسل السجل بدونها.';

  @override
  String get syncQueuePhotoActionFailed => 'لم ينجح ذلك. حاول مرة أخرى.';

  @override
  String get fleetListOffRoadFilter => 'خارج الخدمة';

  @override
  String inspectionPickerCollapsedNote(int assets, int rows) {
    return '$assets رقم أصل من $rows سجلا في السجل. الرقم المستخدم في أكثر من دولة يظهر مرة واحدة: اختر الدولة لفحص المعدة الصحيحة.';
  }

  @override
  String get workshopIntakeCopyCatalog =>
      'title=استقبال المركبات~subtitle=أضف المركبات وأكد المركبات الموجهة إليك~open=استقبال المركبات~waitingBanner=%n% مركبات بانتظار تأكيدك~waitingBannerOne=مركبة واحدة بانتظار تأكيدك~tabWaiting=بانتظاري~tabAdd=إضافة مركبة~noAccess=تحتاج صلاحية إضافة مركبات الورشة أو تأكيدها. اطلبها من المسؤول.~loading=جارٍ تحميل المركبات~loadFailed=تعذر تحميل المركبات.~emptyTitle=لا شيء بانتظارك~emptyMessage=تظهر هنا المركبات الجديدة الموجهة إليك. اسحب للأسفل للتحقق مجدداً.~enteredBy=أدخلها %name%~system=النظام~jobCard=بطاقة العمل~ownEntry=أنت من أدخلها. يؤكدها مشرف آخر.~confirm=تأكيد~return=إرجاع~confirmed=تم تأكيد المركبة.~confirmFailed=تعذر تأكيد المركبة.~notRouted=هذه المركبة غير موجهة إليك.~alreadyConfirmed=أكد شخص آخر هذه المركبة مسبقاً.~refused=لا يمكنك تأكيد مركبة أدخلتها بنفسك.~returnTitle=إرجاع إلى من أدخلها~reason=السبب~reasonHint=ما الذي يحتاج إلى تصحيح؟~reasonShort=اكتب 5 أحرف على الأقل.~returned=تم إرجاع المركبة.~returnFailed=تعذر إرجاع المركبة.~cancel=إلغاء~assetCode=رقم الأصل~assetRequired=أدخل رقم الأصل.~site=موقع الورشة~siteHint=من سجل الأسطول. غيّره فقط إذا كانت المركبة في موقع آخر.~complaint=الشكوى~jobCardNo=رقم بطاقة العمل (اختياري)~workType=نوع العمل~priority=الأولوية~notSet=غير محدد~send=إرسال إلى المشرف~sent=تم الإرسال. يصل إشعار إلى المشرف المناوب.~updatedRow=تم التحديث.~sameRow=لم يتغير شيء.~listedRow=هذه المركبة موجودة في قائمة الورشة.~invalidRow=تحقق من رقم الأصل.~releasedRow=تم الإفراج عن هذه المركبة مسبقاً.~sendFailed=تعذر إرسال المركبة. تحقق من الشبكة وحاول مجدداً.~pickCountry=اختر دولة واحدة أولاً. تُدخل المركبات لكل دولة.~wt_Repair=إصلاح~wt_Emergency=عطل~wt_Preventive Maintenance=صيانة وقائية~wt_Service=خدمة~wt_Tyre Change=تغيير إطار~wt_Inspection=فحص~wt_Other=أخرى~pr_Low=منخفضة~pr_Medium=متوسطة~pr_High=عالية~pr_Critical=حرجة~src_sheet=الجدول المشترك~src_phone=الهاتف~src_manual=إدخال يدوي~src_erp=بطاقة عمل ERP~src_excel_upload=ملف Excel اليومي~plate=اللوحة~vehicleType=النوع~make=الصنع~plateMissing=اللوحة غير مسجلة في سجل الأسطول~typeMissing=النوع غير مسجل في سجل الأسطول~notInRegister=غير موجود في سجل الأسطول~lookupFailed=تعذر البحث عن المركبة. تحقق من الشبكة.~lookingUp=جارٍ البحث عن المركبة...~siteChanged=تم التغيير من موقع السجل %site%~openItem=التعبئة من بند مفتوح~noItem=لا شيء، اكتبه~noOpenItems=لا يوجد طلب إصلاح أو عطل أو أمر عمل مفتوح. اكتب الشكوى.~from_repair_request=طلب إصلاح %ref%~from_corrective_action=عطل: %ref%~from_work_order=أمر عمل %ref%';

  @override
  String get washStepVehicle => 'المركبة';

  @override
  String get washStepType => 'نوع الغسيل';

  @override
  String get washStepPhotos => 'الصور';

  @override
  String get washStepReview => 'المراجعة والحفظ';

  @override
  String get washStepOptional => 'اختياري';

  @override
  String washStepProgress(int done, int total) {
    return 'تم إنجاز $done من $total خطوات';
  }

  @override
  String washLoggedBy(String name, String time) {
    return 'سجّله $name · اليوم $time';
  }

  @override
  String get washLoggedByNote =>
      'يُسجَّل تلقائيًا من حساب تسجيل الدخول ولا يمكن تغييره.';

  @override
  String get washLoggedBySelf => 'أنت';

  @override
  String get washMissingVehicle => 'اختر مركبة';

  @override
  String get washMissingType => 'اختر نوع الغسيل';

  @override
  String get washMissingEvidence => 'أكمل تفاصيل المواد الكيميائية';

  @override
  String washLastWash(String date) {
    return 'آخر غسيل $date';
  }

  @override
  String washDaysSince(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'منذ $count يوم',
      many: 'منذ $count يومًا',
      few: 'منذ $count أيام',
      two: 'منذ يومين',
      one: 'منذ يوم واحد',
      zero: 'غُسلت اليوم',
    );
    return '$_temp0';
  }

  @override
  String get washNoHistoryForAsset => 'لا يوجد غسيل مسجل بعد';

  @override
  String get washDueBadge => 'مستحقة للغسيل';

  @override
  String washOverdueBadge(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'متأخرة $days يوم',
      many: 'متأخرة $days يومًا',
      few: 'متأخرة $days أيام',
      two: 'متأخرة يومين',
      one: 'متأخرة يومًا واحدًا',
    );
    return '$_temp0';
  }

  @override
  String get washUpToDateBadge => 'محدّثة';

  @override
  String get washHistoryChecking => 'جارٍ التحقق من سجل الغسيل...';

  @override
  String get washHistoryUnavailable => 'تعذر التحقق من سجل الغسيل';

  @override
  String get washTypeExteriorDesc => 'غسيل الهيكل الخارجي';

  @override
  String get washTypeInteriorDesc => 'تنظيف المقصورة';

  @override
  String get washTypeFullDesc => 'من الداخل والخارج';

  @override
  String get washTypeEngineBayDesc => 'إزالة الشحوم من حجرة المحرك';

  @override
  String get washTypeUndercarriageDesc => 'الشاسيه والعجلات';

  @override
  String get washTypeSteamDesc => 'تنظيف بالبخار';

  @override
  String get washTypeWaterlessDesc => 'رشّ ومسح بدون ماء';

  @override
  String washProductsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مادة',
      many: '$count مادة',
      few: '$count مواد',
      two: 'مادتان',
      one: 'مادة واحدة',
      zero: 'لا توجد مواد',
    );
    return '$_temp0';
  }

  @override
  String get washPhotosBefore => 'قبل الغسيل';

  @override
  String get washPhotosAfter => 'بعد الغسيل';

  @override
  String washPhotosCount(int count, int max) {
    return '$count من $max صور';
  }

  @override
  String get washPhotosOptional => 'اختياري. صور قبل وبعد تثبت أن الغسيل تم.';

  @override
  String get washReviewTitle => 'راجع قبل الحفظ';

  @override
  String get washSavedTitle => 'تم حفظ الغسيل';

  @override
  String get washSavedOfflineMessage =>
      'أنت غير متصل. تم حفظ الغسيل على هذا الهاتف وسيُرفع تلقائيًا عند توفر الشبكة.';

  @override
  String get washSavedOnlineMessage =>
      'تم الحفظ على هذا الهاتف ويجري الرفع الآن. راجع المزامنة إن لم يظهر.';

  @override
  String get washLogAnother => 'تسجيل غسيل آخر';

  @override
  String get washHistoryTitle => 'سجل الغسيل';

  @override
  String get washStatLastSevenDays => 'آخر 7 أيام';

  @override
  String get washStatThisMonth => 'هذا الشهر';

  @override
  String get washStatTopAsset => 'الأكثر غسلًا هذا الشهر';

  @override
  String get washStatNone => 'لا يوجد بعد';

  @override
  String washCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count غسلة',
      many: '$count غسلة',
      few: '$count غسلات',
      two: 'غسيلان',
      one: 'غسيل واحد',
      zero: 'لا غسيل',
    );
    return '$_temp0';
  }

  @override
  String get washFilterAllDates => 'كل التواريخ';

  @override
  String get washFilterSevenDays => '7 أيام';

  @override
  String get washFilterThirtyDays => '30 يومًا';

  @override
  String get washFilterPickDates => 'اختر التواريخ';

  @override
  String get washFilterAllTypes => 'كل الأنواع';

  @override
  String get washFilterClear => 'مسح عوامل التصفية';

  @override
  String get washHistoryNoMatch => 'لا يوجد غسيل يطابق عوامل التصفية';

  @override
  String washPhotoCountShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صورة',
      many: '$count صورة',
      few: '$count صور',
      two: 'صورتان',
      one: 'صورة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get washChangeVehicle => 'تغيير المركبة';

  @override
  String get washTypeHint =>
      'الغسيل يشمل المركبة كاملة دائماً. اختر شامل إذا نُظفت المقصورة من الداخل أيضاً.';

  @override
  String get washTypeExteriorHint => 'الجزء الخارجي من المركبة كاملة';

  @override
  String get washTypeFullHint =>
      'الجزء الخارجي من المركبة كاملة والمقصورة من الداخل';

  @override
  String get washCostLabel => 'التكلفة';

  @override
  String get washCostNoCharge => 'بدون تكلفة · غسيل داخلي';

  @override
  String washRecordedAsType(String type) {
    return 'يُسجَّل كـ $type';
  }

  @override
  String get washMissingPhotos => 'التقط صور قبل وبعد';

  @override
  String get washPhotosRequired =>
      'صورة واحدة على الأقل قبل الغسيل وأخرى بعده، تُلتقط بالكاميرا الآن. تُختم كل صورة بوقتها وموقعها.';

  @override
  String washPhotoStamp(String time, String place) {
    return '$time · $place';
  }

  @override
  String get washGpsNone => 'بدون موقع';

  @override
  String get washReadOnlyNote =>
      'لا يمكن تعديل هذا السجل من الهاتف. تتم التصحيحات عبر الويب بواسطة مسؤول، ويُحفظ كل تغيير في سجل التدقيق.';

  @override
  String get washRecordIdLabel => 'رقم السجل';

  @override
  String get washCapturedOnDevice => 'وقت الالتقاط على الجهاز';

  @override
  String get washSiteFromVehicle => 'مأخوذ من سجل المركبة ولا يمكن تغييره هنا.';

  @override
  String get washAuditTitle => 'سجل التدقيق';

  @override
  String washNextDue(String date) {
    return 'الغسيل التالي مستحق في $date';
  }

  @override
  String get washVerificationLabel => 'تحقق المشرف';

  @override
  String get washVerificationPending => 'بانتظار تحقق المشرف';

  @override
  String washVerificationVerified(String name, String time) {
    return 'تحقق منه $name في $time';
  }

  @override
  String get washVerificationNotRequired => 'لا يلزم تحقق: سجّله مشرف';

  @override
  String get washVerificationUnknown => 'غير مفعّل على الخادم بعد';

  @override
  String get washVerifyAction => 'تحقق من هذا الغسيل';

  @override
  String get washVerifyNoteHint => 'ملاحظة (اختياري)';

  @override
  String get washVerifyDone => 'تم التحقق من الغسيل';

  @override
  String get washVerifyFailed => 'تعذر التحقق من هذا الغسيل. حاول مرة أخرى.';

  @override
  String get washVerifyOwnEntry =>
      'أنت من سجّل هذا الغسيل، لذا يجب أن يتحقق منه مشرف آخر.';

  @override
  String get washPendingBadge => 'بانتظار التحقق';

  @override
  String get syncSheetAllSynced => 'تمت المزامنة بالكامل';

  @override
  String syncSheetLastAttempt(String ago) {
    return 'آخر محاولة $ago';
  }

  @override
  String get syncSheetNoAttempt => 'لا توجد محاولة مزامنة بعد';

  @override
  String syncSheetWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count بالانتظار',
      one: 'عنصر واحد بالانتظار',
    );
    return '$_temp0';
  }

  @override
  String syncSheetNeedsAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تحتاج إلى متابعة',
      one: 'عنصر واحد يحتاج إلى متابعة',
    );
    return '$_temp0';
  }

  @override
  String sheetSeeAll(int count) {
    return 'عرض الكل ($count)';
  }

  @override
  String get timeAgoJustNow => 'الآن';

  @override
  String timeAgoMinutes(int count) {
    return 'منذ $count دقيقة';
  }

  @override
  String timeAgoHours(int count) {
    return 'منذ $count ساعة';
  }

  @override
  String timeAgoDays(int count) {
    return 'منذ $count يوم';
  }

  @override
  String get tyreEditorEyebrow => 'موضع الإطار';

  @override
  String tyrePosNameWithRole(String side, String axle, String role) {
    return '$side، $axle، $role';
  }

  @override
  String tyrePosNameNoRole(String side, String axle) {
    return '$side، $axle';
  }

  @override
  String get tyrePosSideLeft => 'يسار';

  @override
  String get tyrePosSideRight => 'يمين';

  @override
  String tyrePosAxleFront(String number) {
    return 'المحور الأمامي $number';
  }

  @override
  String tyrePosAxleRearNumbered(String number) {
    return 'المحور الخلفي $number';
  }

  @override
  String get tyrePosAxleRear => 'المحور الخلفي';

  @override
  String get tyrePosAxleCentre => 'المحور الأوسط';

  @override
  String get tyrePosAxleRearCentre => 'المحور الخلفي الأوسط';

  @override
  String get tyrePosAxleRearmost => 'المحور الخلفي الأخير';

  @override
  String get tyrePosRoleInner => 'داخلي';

  @override
  String get tyrePosRoleOuter => 'خارجي';

  @override
  String get tyreEditorSectionMeasurements => 'القياسات';

  @override
  String get tyreEditorSectionTyre => 'الإطار';

  @override
  String get tyreEditorFittedTitle => 'الإطار المركّب';

  @override
  String tyreEditorFittedOn(String date) {
    return 'رُكّب في $date';
  }

  @override
  String tyreEditorKmAtFitment(String km) {
    return '$km كم عند التركيب';
  }

  @override
  String tyreEditorKmRun(String km) {
    return 'قطع $km كم منذ التركيب';
  }

  @override
  String get tyreEditorFittedSerialMissing => 'الرقم التسلسلي غير مسجّل';

  @override
  String get tyreEditorFittedNotLoaded => 'لم يتم تحميل الإطار المركّب';

  @override
  String get tyreEditorFittedNotLoadedHint =>
      'تعذّرت قراءة سجل الإطارات. لا يزال بإمكانك تسجيل هذه العجلة.';

  @override
  String get tyreEditorFittedNone => 'لا يوجد إطار مسجّل لهذا الموضع';

  @override
  String tyreEditorSerialDiffers(String serial) {
    return 'يختلف عن الإطار المسجّل ($serial)';
  }

  @override
  String get tyreEditorUnitPsi => 'psi';

  @override
  String get tyreEditorUnitMm => 'مم';

  @override
  String get tyreEditorNumberInvalid => 'أدخل رقماً.';

  @override
  String get tyreEditorPressureRange => 'أدخل ضغطاً من 0 إلى 200 psi.';

  @override
  String get tyreEditorTreadRange => 'أدخل عمق مداس من 0 إلى 30 مم.';

  @override
  String get tyreEditorPressureUnusual =>
      'ضغط غير معتاد للإطار. تحقّق من القراءة.';

  @override
  String get tyreEditorTreadUnusual => 'عمق مداس غير معتاد. تحقّق من القراءة.';

  @override
  String tyreEditorPreviousReading(String date, String values) {
    return 'آخر فحص $date: $values';
  }

  @override
  String tyreEditorPreviousReadingUndated(String values) {
    return 'آخر فحص: $values';
  }

  @override
  String get tyreEditorConditionSelected => 'محدد';

  @override
  String get tyreEditorPositionMap => 'الموضع على المركبة';

  @override
  String get introTagline => 'إدارة إطارات الأسطول';

  @override
  String get introSkip => 'تخطي';

  @override
  String get introSkipSemantics => 'تخطي المقدمة';

  @override
  String get profileReplayIntro => 'إعادة عرض المقدمة';

  @override
  String get accidentIssueAssetMissing =>
      'اختر أصلاً من الأسطول أو أدخل رقم الأصل.';

  @override
  String get accidentIssueSiteRequired => 'موقع الحادث مطلوب.';

  @override
  String get accidentIssueEventTypeRequired => 'اختر نوع الحدث.';

  @override
  String get accidentIssueNarrativeRequired => 'صِف ما حدث.';

  @override
  String get accidentIssueFutureIncident =>
      'لا يمكن أن يكون تاريخ الحادث ووقته في المستقبل.';

  @override
  String get accidentIssueDriverNameRequired => 'اسم السائق مطلوب.';

  @override
  String get accidentIssueSafetyQuestions =>
      'أجب عن جميع أسئلة الأشخاص والسلامة.';

  @override
  String get accidentIssuePassengerCount => 'سجّل عدد الركاب.';

  @override
  String get accidentIssueInjuryDetails => 'سجّل عدد الإصابات وتفاصيلها.';

  @override
  String get accidentIssueEmergencyDetails => 'سجّل تفاصيل الاستجابة للطوارئ.';

  @override
  String get accidentIssueThirdPartyNajmQuestions =>
      'أجب عن أسئلة الطرف الثالث ونجم.';

  @override
  String get accidentIssueThirdPartyDetails =>
      'سجّل الطرف الثالث وبيانات الاتصال والمركبة أو اللوحة.';

  @override
  String get accidentIssueThirdPartyInvoice => 'سجّل رقم فاتورة الطرف الثالث.';

  @override
  String get accidentIssueNajmReference => 'سجّل مرجع نجم.';

  @override
  String accidentIssuePhotosMissing(int count) {
    return 'لا تزال $count من الصور المطلوبة ناقصة.';
  }

  @override
  String get tyreActionRotateNeedsIdentityMessage =>
      'يتطلب التدوير الرقم التسلسلي للإطار أو رقم الأصل.';

  @override
  String get workOrderStatusClosed => 'مغلق';

  @override
  String get workOrderStatusCancelled => 'ملغى';

  @override
  String get workOrderStatusOnHold => 'معلّق';

  @override
  String get workOrderStatusWaitingParts => 'بانتظار قطع الغيار';

  @override
  String get handoverFullCopyCatalog =>
      'typeTitle=ما نوع التسليم؟~type_shift_change=تبديل الوردية~type_reassignment=من سائق إلى سائق~type_to_workshop=إلى الورشة~type_from_workshop=من الورشة~type_site_transfer=نقل بين المواقع~type_yard_in=دخول الساحة~type_yard_out=خروج من الساحة~type_checkout=تسليم~type_checkin=استلام~hint_shift_change=سائقا النهار والليل يتبادلان المركبة نفسها~hint_reassignment=تنتقل المركبة إلى سائق جديد~hint_to_workshop=يترك السائق المركبة في الورشة~hint_from_workshop=تعيد الورشة المركبة بعد الإصلاح~hint_site_transfer=تنتقل المركبة إلى موقع آخر~hint_yard_in=تُركن المركبة في الساحة~hint_yard_out=تغادر المركبة الساحة~shift=الوردية~shift_day=نهار~shift_night=ليل~needShift=اختر وردية النهار أو الليل.~toSite=إلى الموقع~toSiteHint=الموقع الذي تذهب إليه المركبة~needToSite=اختر الموقع الذي تذهب إليه المركبة.~people=السائقون~giverLabel=المسلِّم~receiverLabel=المستلِم~step_vehicle=المركبة~step_previous=الوردية السابقة~step_meters=العدادات~step_checklist=الفحص حول المركبة~step_equipment=المعدات~step_documents=المستندات~step_damage=الأضرار~step_outcome=النتيجة~step_signatures=التواقيع~step_review=المراجعة~stepOf=الخطوة %i% من %n%~prevTitle=ما تركه السائق السابق~prevLoading=جارٍ التحقق من آخر تسليم...~prevNone=لا يوجد تسليم سابق لهذه المركبة.~prevUnavailable=لا يمكن عرض آخر تسليم على هذا الخادم بعد. يمكنك المتابعة.~prevOffline=أنت غير متصل، لذا لا يمكن التحقق من آخر تسليم. يمكنك المتابعة.~prevFailed=تعذر تحميل آخر تسليم. يمكنك المتابعة.~prevRetry=حاول مرة أخرى~prevNeedVehicle=اختر مركبة أولاً.~prevBy=سلّمها %name%~prevAt=بتاريخ %date%~prevUnfit=اعتبر السائق السابق هذه المركبة غير صالحة للقيادة.~prevDefects=الأعطال المبلّغ عنها~prevDamage=الأضرار المسجلة~prevDamageCount=%n% علامات ضرر~prevReadings=آخر القراءات~prevNoIssues=لم يُبلّغ عن أي أعطال أو أضرار.~prevNotes=ملاحظات~prevReviewed=راجعت هذه المشكلات~needReviewed=أكّد أنك راجعت ما أبلغ عنه السائق السابق.~adblue=أدبلو (%)~invalidAdblue=يجب أن يكون أدبلو رقماً من 0 إلى 100.~meterLower=لا يمكن أن تكون أقل من آخر قراءة (%v%).~lastReading=آخر قراءة: %v%~checkIntro=قيّم كل بند. العطل يحتاج إلى صورة وملاحظة.~checklistFor=قائمة الفحص لـ: %c%~class_general=شاحنة~class_mixer=خلاطة~class_pump=مضخة خرسانة~check_ok=سليم~check_defect=عطل~check_na=لا ينطبق~checkProgress=تم فحص %d% من %n%~needAllChecks=قيّم كل بنود الفحص حول المركبة.~defectNeedsPhoto=أضف صورة لكل عطل.~defectNeedsNote=صف كل عطل.~defectNote=ما المشكلة؟~defectPhoto=أضف صورة~defectPhotoAdded=أُضيفت الصورة~defectPhotoRetake=التقط الصورة مجدداً~ci_tyres_wheel_nuts=الإطارات وصواميل العجلات~ci_lights_indicators=الأضواء والإشارات~ci_mirrors=المرايا~ci_glass_wipers=الزجاج والمساحات~ci_brakes_air=المكابح وتسرب الهواء~ci_fluids_leaks=مستويات السوائل والتسرب~ci_horn=البوق~ci_seat_belt=حزام الأمان~ci_exhaust_smoke=دخان العادم~ci_body_load=الهيكل والحمولة~ci_drum=الحلة (البرميل)~ci_chute_pins=المزلق والمسامير~ci_travel_latch=قفل الحلة أثناء السير~ci_water_tank_pump=خزان الماء والمضخة~ci_hydraulics_pto=الهيدروليك ومأخذ القدرة~ci_boom=الذراع~ci_outriggers=الأرجل الثابتة~ci_hoses_clamps=الخراطيم والمشابك~ci_remote=جهاز التحكم عن بعد~equipIntro=تحقق مما هو موجود في المركبة.~eq_fire_extinguisher=طفاية الحريق~eq_first_aid_kit=حقيبة الإسعافات الأولية~eq_warning_triangle=مثلث التحذير~eq_jack=الرافعة~eq_spare_tyre=الإطار الاحتياطي~eq_wheel_spanner=مفتاح العجلات~eq_keys=المفاتيح~eq_fuel_card=بطاقة الوقود~eq_radio_tablet=جهاز اللاسلكي أو اللوحي~present=موجود~missing=مفقود~count=العدد~expiry=تاريخ الانتهاء~pickDate=اختر التاريخ~expired=منتهية الصلاحية~docIntro=ما المستندات الموجودة في المركبة؟~doc_registration=الاستمارة~doc_insurance=التأمين~doc_operating_card=بطاقة التشغيل~doc_driver_card=بطاقة السائق~carried=في المركبة~notCarried=ليست في المركبة~damageIntro=سجّل الأضرار التي تراها. حدّد إن كانت مسجلة من قبل.~carriedOver=مسجل من قبل~newDamage=جديد~markCarried=كان مسجلاً قبل هذا التسليم~fitTitle=هل المركبة صالحة للقيادة؟~fit=صالحة للقيادة~unfit=غير صالحة للقيادة~needFit=اختر صالحة أو غير صالحة للقيادة.~unfitWarn=سيُبلَّغ المشرفون بأن هذه المركبة غير صالحة للقيادة.~sigIntro=بعد الإرسال يوقّع المسلِّم والمستلِم على التسليم المحفوظ. التوقيع يحتاج إلى اتصال.~sigGiver=يوقّع المسلِّم أولاً~sigReceiver=يوقّع المستلِم ثانياً~sigWitness=إذا لم يكن أحد السائقين حاضراً، يوقّع المشرف عنه كشاهد على التسليم المحفوظ.~reviewDefects=الأعطال~reviewEquipmentMissing=المعدات المفقودة~reviewDocsMissing=مستندات ليست في المركبة~reviewFit=صالحة للقيادة~reviewReviewed=تمت مراجعة المشكلات السابقة~yes=نعم~no=لا~none=لا شيء~recvTitle=قرارك~recvIntro=افحص المركبة، ثم اقبل التسليم أو ارفضه.~accept=قبول~acceptNotes=قبول مع ملاحظات~refuse=رفض~recvNote=ملاحظاتك~recvReason=لماذا ترفض؟~needReason=اذكر سبب الرفض.~needNote=أضف ملاحظاتك.~recvReviewed=راجعت ما أبلغ عنه السائق السابق~recvSend=إرسال القرار~recvDone=تم حفظ قرارك.~recvFailed=تعذر حفظ قرارك. حاول مرة أخرى.~recvUnavailable=قبول التسليم غير متاح على هذا الخادم بعد.~recvOffline=أنت غير متصل. اتصل لإرسال قرارك.~recvForbidden=يمكن فقط للسائق المستلم أو الحساب الذي وقّع عنه أو المشرف اتخاذ القرار.~recvAlready=تم اتخاذ قرار بشأن هذا التسليم مسبقاً.~decisionLabel=المستلِم~decision_pending=بانتظار المستلِم~decision_accepted=مقبول~decision_accepted_with_notes=مقبول مع ملاحظات~decision_refused=مرفوض~receiverNoteLabel=ملاحظة المستلِم~photosWaiting=%n% صور بانتظار الرفع~photosWaitingOne=صورة واحدة بانتظار الرفع~recordsWaiting=%n% عمليات تسليم بانتظار الإرسال~recordsWaitingOne=عملية تسليم واحدة بانتظار الإرسال~savedPhotosLater=تم حفظ التسليم. سيتم رفع %n% صور عندما يسمح الاتصال.~detailChecklist=الفحص حول المركبة~detailEquipment=المعدات~detailDocuments=المستندات~notChecked=لم يُفحص~offlineBanner=أنت غير متصل. يُحفظ التسليم على هذا الهاتف ويُرسل عند عودة الاتصال.~odometerJump=العداد أعلى بـ %v% كم من آخر قراءة. تحقق منه قبل المتابعة.~unfitNeedsNote=اشرح في الملاحظات لماذا المركبة غير صالحة للقيادة.~equipUnanswered=حدد لكل بند من المعدات هل هو موجود أم مفقود.~keysCount=أدخل عدد المفاتيح التي سُلّمت.~docsUnanswered=حدد لكل مستند هل هو في المركبة أم لا.~toSiteSame=يجب أن يختلف الموقع الذي تنتقل إليه المركبة عن موقعها الحالي.~photosRefused=%a%: رفض الخادم %n% صور. ما زالت محفوظة على هذا الهاتف. اطلب من المشرف مراجعة هذا التسليم.~photosRefusedOne=%a%: رفض الخادم صورة واحدة. ما زالت محفوظة على هذا الهاتف. اطلب من المشرف مراجعة هذا التسليم.~recvNotSignedYet=لم يوقّع السائق المسلِّم بعد. يمكنك اتخاذ القرار بعد توقيعه.~savedNotOpened=تم حفظ التسليم. سيظهر في قائمة التسليمات خلال لحظات. افتحه هناك لجمع التوقيعين.~meterBelowRegister=لا يمكن أن تكون أقل من قراءة سجل الأسطول (%v%).~savedTitle=تم حفظ التسليم';

  @override
  String get stockBrandCopyCatalog =>
      'brandLabel=العلامة التجارية~brandHint=ابحث عن العلامة التجارية الموجودة على الرف أو اكتبها~brandNew=علامة تجارية جديدة~brandsFailed=تعذر تحميل العلامات التجارية المعروفة. لا يزال بإمكانك كتابة واحدة.~brandNotSet=بدون علامة تجارية~brandChange=تغيير العلامة التجارية~brandDialogTitle=العلامة التجارية على الرف~brandNote=تُرسل العلامة التجارية المختلفة مع الجرد للموافقة. لا يتغير شيء حتى تتم الموافقة عليها.~brandSent=أُرسل تغيير العلامة التجارية للموافقة.~brandKeptWithCount=حُفظت العلامة التجارية مع الجرد للمراجع.~brandNotSent=تعذر إرسال تغيير العلامة التجارية. عيّنها من بطاقة الصنف عند الاتصال بالإنترنت.~brandReason=علامة تجارية شوهدت على الرف أثناء جرد المخزون.~genuineUnknown=غير معروف~notSure=غير متأكد~useBrand=استخدم هذه العلامة التجارية';

  @override
  String get storeBrandAddNew => 'إضافة علامة تجارية جديدة';

  @override
  String get storeBrandAddTitle => 'إضافة علامة تجارية جديدة';

  @override
  String get storeBrandAddHint =>
      'اسم العلامة التجارية كما هو مكتوب على القطعة';

  @override
  String get storeBrandAddTooShort => 'اكتب حرفين على الأقل.';

  @override
  String get storeBrandAddTooLong => 'اجعلها 60 حرفًا أو أقل.';

  @override
  String storeBrandAddDuplicate(String name) {
    return '$name موجودة في القائمة بالفعل. اخترها بدلًا من ذلك.';
  }

  @override
  String get storeBrandAddConfirm => 'إضافة العلامة التجارية';

  @override
  String get piItemDetails => 'تفاصيل الصنف';

  @override
  String get piItemDetailsHint =>
      'العلامة التجارية والحالة وما يصل إلى 3 صور وملاحظات للمراجع.';

  @override
  String get piBrandLabel => 'العلامة التجارية';

  @override
  String get piBrandHint =>
      'ابحث عن العلامة التجارية الموجودة على القطعة أو اكتبها';

  @override
  String get piBrandNew => 'علامة تجارية جديدة';

  @override
  String get piBrandsFailed =>
      'تعذر تحميل العلامات التجارية المعروفة. لا يزال بإمكانك كتابة واحدة.';

  @override
  String get piQtyTypeHint => 'اكتب الكمية أو استخدم - و +';

  @override
  String workshopStatusDaysDown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'متوقفة $count يوم',
      many: 'متوقفة $count يومًا',
      few: 'متوقفة $count أيام',
      two: 'متوقفة يومين',
      one: 'متوقفة يومًا واحدًا',
    );
    return '$_temp0';
  }

  @override
  String pmDaysOverdue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'متأخر $count يوم',
      many: 'متأخر $count يومًا',
      few: 'متأخر $count أيام',
      two: 'متأخر يومين',
      one: 'متأخر يومًا واحدًا',
    );
    return '$_temp0';
  }

  @override
  String pmDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم متبقٍ',
      many: '$count يومًا متبقيًا',
      few: '$count أيام متبقية',
      two: 'يومان متبقيان',
      one: 'يوم واحد متبقٍ',
    );
    return '$_temp0';
  }

  @override
  String handoverSavedPhotosLater(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم حفظ التسليم. سيتم رفع $count صورة عندما يسمح الاتصال.',
      many: 'تم حفظ التسليم. سيتم رفع $count صورة عندما يسمح الاتصال.',
      few: 'تم حفظ التسليم. سيتم رفع $count صور عندما يسمح الاتصال.',
      two: 'تم حفظ التسليم. سيتم رفع صورتين عندما يسمح الاتصال.',
      one: 'تم حفظ التسليم. سيتم رفع صورة واحدة عندما يسمح الاتصال.',
    );
    return '$_temp0';
  }

  @override
  String get numberPadDone => 'تم';

  @override
  String get numberPadKeyboard => 'لوحة المفاتيح';

  @override
  String get numberPadOpen => 'لوحة الأرقام';

  @override
  String get numberPadDecimalPoint => 'الفاصلة العشرية';

  @override
  String get numberPadBackspace => 'حذف آخر رقم';

  @override
  String get numberPadClearHint => 'مسح الكل';

  @override
  String get numberPadEmptyValue => 'لم يتم إدخال شيء';

  @override
  String get numberPadUnitHours => 'ساعة';

  @override
  String get numberPadHyphen => 'شرطة';

  @override
  String get numberPadMinus => 'علامة السالب';
}
