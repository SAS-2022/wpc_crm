// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'WPC CRM';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get signInFailed => 'البريد الإلكتروني أو كلمة المرور غير صحيحة';

  @override
  String get language => 'اللغة';

  @override
  String get noAccessTitle => 'لا توجد صلاحية';

  @override
  String get noAccessBody =>
      'حسابك غير مُعد أو تم إيقافه. تواصل مع مدير المبيعات.';

  @override
  String welcome(String name) {
    return 'مرحباً، $name';
  }

  @override
  String get roleSalesExec => 'مندوب مبيعات';

  @override
  String get roleKam => 'مدير حسابات رئيسية';

  @override
  String get roleSalesManager => 'مدير المبيعات';

  @override
  String get roleGm => 'المدير العام';

  @override
  String get clients => 'العملاء';

  @override
  String get map => 'الخريطة';

  @override
  String get visits => 'الزيارات';

  @override
  String get liveTracking => 'التتبع المباشر';

  @override
  String get dashboard => 'لوحة المعلومات';

  @override
  String get users => 'المستخدمون';

  @override
  String get comingSoon => 'قريباً';

  @override
  String get addUser => 'إضافة مستخدم';

  @override
  String get editUser => 'تعديل مستخدم';

  @override
  String get name => 'الاسم';

  @override
  String get phone => 'الجوال';

  @override
  String get role => 'الدور';

  @override
  String get keyAccountManager => 'مدير الحسابات الرئيسية';

  @override
  String get none => 'لا يوجد';

  @override
  String get active => 'نشط';

  @override
  String get inactive => 'غير نشط';

  @override
  String get save => 'حفظ';

  @override
  String get required => 'مطلوب';

  @override
  String get invalidEmail => 'بريد إلكتروني غير صالح';

  @override
  String get passwordTooShort => '6 أحرف على الأقل';

  @override
  String get hrLimitedUserNote =>
      'يمكن للموارد البشرية هنا تعديل الاسم وتاريخ الالتحاق والقسم والحضور ومواقع العمل والعمل الإضافي وجدول العمل. باقي البيانات يعدّلها مدير المبيعات / المدير العام.';

  @override
  String get saved => 'تم الحفظ';

  @override
  String errorWithMessage(String message) {
    return 'خطأ: $message';
  }

  @override
  String get noUsers => 'لا يوجد مستخدمون بعد';

  @override
  String clientsCount(int count, int green) {
    return '$count عميل · $green تمت زيارتهم مؤخراً';
  }

  @override
  String get allSalespeople => 'كل مندوبي المبيعات';

  @override
  String get unassigned => 'غير مُسند';

  @override
  String get search => 'بحث';

  @override
  String get noClients => 'لا يوجد عملاء';

  @override
  String get importClients => 'استيراد العملاء';

  @override
  String get importPickFile => 'اختر ملف التصدير من أودو (.xlsx أو .csv)';

  @override
  String get importReading => 'جارٍ قراءة الملف…';

  @override
  String importResolving(int done, int total) {
    return 'جارٍ قراءة المواقع $done/$total';
  }

  @override
  String get importNew => 'عملاء جدد';

  @override
  String get importUpdated => 'عملاء محدَّثون';

  @override
  String get importUnchanged => 'بدون تغيير';

  @override
  String get importNoLocation => 'عملاء جدد بدون موقع';

  @override
  String get importUnresolved =>
      'عملاء جدد – رابط الموقع غير مقروء (حُفظوا بدون موقع)';

  @override
  String get importDuplicates => 'نفس الرقم الضريبي، تم الدمج';

  @override
  String get importUnknownSalespeople => 'مندوبو أودو غير المرتبطين بمستخدم';

  @override
  String get importConfirm => 'استيراد';

  @override
  String importDone(int added, int updated) {
    return 'اكتمل الاستيراد: $added مضاف، $updated محدَّث';
  }

  @override
  String get importResolverUnavailable =>
      'تعذّرت قراءة روابط المواقع المختصرة (خدمة الخادم غير متاحة). تم حفظ هؤلاء العملاء بدون موقع.';

  @override
  String get latitude => 'خط العرض';

  @override
  String get longitude => 'خط الطول';

  @override
  String get address => 'العنوان';

  @override
  String get city => 'المدينة';

  @override
  String get mobile => 'الجوال';

  @override
  String get salesExecutive => 'مندوب المبيعات';

  @override
  String get openInMaps => 'فتح في خرائط جوجل';

  @override
  String get editClient => 'تعديل العميل';

  @override
  String get lastVisit => 'آخر زيارة';

  @override
  String get never => 'أبداً';

  @override
  String get tags => 'الوسوم';

  @override
  String get vat => 'الرقم الضريبي';

  @override
  String get odooSalesperson => 'مندوب أودو';

  @override
  String get odooSalespersonName => 'اسم المندوب في أودو';

  @override
  String get odooSalespersonHelp =>
      'كما يظهر في ملف أودو تماماً، مثل Sami Mansour @ Sales';

  @override
  String get details => 'التفاصيل';

  @override
  String get invalidNumber => 'رقم غير صالح';

  @override
  String get mergedContacts => 'جهات اتصال مدمجة';

  @override
  String get noLocation => 'بدون موقع';

  @override
  String get statusAll => 'الكل';

  @override
  String get zoomIn => 'تكبير';

  @override
  String get zoomOut => 'تصغير';

  @override
  String get showAllClients => 'عرض كل العملاء';

  @override
  String get addVisit => 'إضافة زيارة';

  @override
  String get saveVisit => 'حفظ الزيارة';

  @override
  String get visitNotes => 'ما الذي تم في الزيارة';

  @override
  String get visitNotesHint =>
      'المنتجات التي تمت مناقشتها، الطلبات، المتابعات…';

  @override
  String get visitNotesRequired => 'اكتب ما تم في الزيارة';

  @override
  String get visitSaved => 'تم حفظ الزيارة';

  @override
  String get visitAlreadyTodayTitle => 'تمت زيارته اليوم';

  @override
  String visitAlreadyToday(String time) {
    return 'لقد حفظت زيارة لهذا العميل اليوم الساعة $time. زيارة واحدة فقط لكل عميل في اليوم: افتحها لإضافة صور أو تعليقات.';
  }

  @override
  String get openVisit => 'فتح الزيارة';

  @override
  String get gettingLocation => 'جارٍ تحديد موقعك…';

  @override
  String get locationUnavailable => 'الموقع غير متاح. شغّل GPS وحاول مرة أخرى.';

  @override
  String get locationPermissionDenied =>
      'تم رفض إذن الموقع. اسمح به من إعدادات الجوال.';

  @override
  String locationAccuracy(int meters) {
    return 'دقة GPS ±$meters م';
  }

  @override
  String distanceFromClient(String distance) {
    return '$distance من العميل';
  }

  @override
  String farFromClientWarning(String distance) {
    return 'أنت على بعد $distance من هذا العميل. سيتم تمييز الزيارة بأنها بعيدة عن العميل. هل تريد الحفظ؟';
  }

  @override
  String get mockedLocationWarning =>
      'تم اكتشاف موقع وهمي. سيتم تمييز هذه الزيارة.';

  @override
  String get setClientLocationHere => 'تعيين موقع العميل إلى موقعي الحالي';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get cancel => 'إلغاء';

  @override
  String get saveAnyway => 'حفظ على أي حال';

  @override
  String get myLocation => 'موقعي';

  @override
  String get visitHistory => 'الزيارات';

  @override
  String get noVisits => 'لا توجد زيارات بعد';

  @override
  String farFlag(String distance) {
    return 'بعيد عن العميل ($distance)';
  }

  @override
  String get fakeGpsFlag => 'موقع وهمي';

  @override
  String get emailInUse =>
      'هذا البريد لديه حساب بالفعل. أدخل كلمة المرور المستخدمة في المرة الأولى، أو احذف الحساب من Firebase Console ← Authentication ثم حاول مرة أخرى.';

  @override
  String get delete => 'حذف';

  @override
  String deleteUserTitle(String name) {
    return 'حذف $name؟';
  }

  @override
  String get deleteUserBody =>
      'سيُحذف المستخدم نهائيًا: حساب الدخول (يمكن استخدام البريد مرة أخرى) والملف الشخصي وبيانات الموقع. يصبح عملاؤه غير مُسندين ويفقد فريقه مدير الحسابات. تبقى زياراته وخططه وسجل حضوره وإجازاته.';

  @override
  String get userDeleted => 'تم حذف المستخدم';

  @override
  String savedWithClients(int count) {
    return 'تم الحفظ · تم إسناد $count عميل من أودو';
  }

  @override
  String get pickOnMap => 'اختيار على الخريطة';

  @override
  String get pickOnMapHint => 'حرّك الخريطة حتى يكون الدبوس على موقع العميل';

  @override
  String get useThisLocation => 'استخدام هذا الموقع';

  @override
  String get useMyLocation => 'استخدام موقعي';

  @override
  String get importLocationsOnly => 'استيراد المواقع فقط (اسم العميل + الموقع)';

  @override
  String get chooseFile => 'اختيار ملف';

  @override
  String get locationSheetColumns =>
      'يجب أن يحتوي الملف على صف عناوين يتضمن:\n• اسم العميل (\"Name\" أو \"Complete Name\") أو \"Tax ID\"\n• الموقع: رابط خرائط جوجل (\"Location\" أو \"Google Pin\")، أو نص مثل \"24.71, 46.67\"، أو عمودي \"Latitude\" و\"Longitude\"';

  @override
  String get shortLinksUnavailable =>
      'لا يمكن قراءة روابط خرائط جوجل المختصرة حتى يتم تفعيل خدمة الخادم. استخدم روابط كاملة أو إحداثيات حالياً.';

  @override
  String get locationsToSet => 'عملاء سيتم تعيين موقعهم';

  @override
  String get locationsToReplace => 'عملاء سيتغير موقعهم';

  @override
  String get clientNotFound => 'لا يوجد عميل مطابق';

  @override
  String get sameNameSeveralClients =>
      'الاسم يطابق أكثر من عميل (أضف الرقم الضريبي)';

  @override
  String get locationUnreadable => 'تعذّرت قراءة الموقع';

  @override
  String get replaceExistingLocations =>
      'استبدال المواقع المعيّنة مسبقاً أيضاً';

  @override
  String updateLocationsButton(int count) {
    return 'تحديث $count موقع';
  }

  @override
  String locationsUpdated(int count) {
    return 'تم تحديث $count موقع';
  }

  @override
  String get everyone => 'الجميع';

  @override
  String withKam(String name) {
    return 'مع مدير الحسابات $name';
  }

  @override
  String kamWasThere(String name) {
    return '$name (مدير الحسابات) كان في هذه الزيارة';
  }

  @override
  String markedHoursLater(int hours) {
    return 'تم التمييز بعد $hours ساعة من الزيارة';
  }

  @override
  String get iWasThere => 'كنت في هذه الزيارة';

  @override
  String get remove => 'إزالة';

  @override
  String visitedBy(String name) {
    return 'زيارة بواسطة $name';
  }

  @override
  String get openClient => 'فتح';

  @override
  String get comments => 'التعليقات';

  @override
  String get noComments => 'لا توجد تعليقات بعد';

  @override
  String get writeComment => 'اكتب تعليقاً…';

  @override
  String get send => 'إرسال';

  @override
  String get pasteMapsLink => 'لصق رابط خرائط جوجل';

  @override
  String get pasteMapsLinkHint => 'https://maps.app.goo.gl/… أو 24.63, 46.80';

  @override
  String get linkUnreadable =>
      'تعذّرت قراءة الموقع من هذا الرابط. افتحه في خرائط جوجل، ثم مشاركة ← نسخ الرابط، والصقه.';

  @override
  String get justNow => 'الآن';

  @override
  String minutesAgo(int m) {
    return 'قبل $m دقيقة';
  }

  @override
  String hoursAgo(int h) {
    return 'قبل $h ساعة';
  }

  @override
  String liveUpdated(String ago) {
    return 'مباشر · آخر تحديث $ago';
  }

  @override
  String get liveGpsOff => 'متصل، لكن GPS مغلق';

  @override
  String liveNoFix(String ago) {
    return 'متصل، لا يوجد موقع جديد منذ $ago';
  }

  @override
  String liveOffline(String ago) {
    return 'غير متصل · آخر ظهور $ago';
  }

  @override
  String get liveNotAlways =>
      'الموقع غير مضبوط على \"السماح طوال الوقت\" في هذا الجوال';

  @override
  String get noTrackedStaff => 'لا يوجد موظفو مبيعات لعرضهم';

  @override
  String get noLocationYet => 'لم يصل أي موقع بعد';

  @override
  String get showEveryone => 'عرض الجميع';

  @override
  String get callPhone => 'اتصال';

  @override
  String get sharingOn => 'مشاركة الموقع مفعّلة';

  @override
  String get sharingIncomplete => 'مشاركة الموقع مفعّلة، لكنها تحتاج إلى ضبط';

  @override
  String get sharingOff => 'مشاركة الموقع متوقفة';

  @override
  String get issueGpsOff => 'GPS مغلق';

  @override
  String get issueLocationDenied => 'إذن الموقع غير مسموح';

  @override
  String get issueNotAlways => 'اضبط الموقع على \"السماح طوال الوقت\"';

  @override
  String get issueNotifications => 'اسمح بالإشعارات (لاستمرار المشاركة)';

  @override
  String get issueBattery => 'أوقف تحسين البطارية لهذا التطبيق';

  @override
  String get fix => 'إصلاح';

  @override
  String get xiaomiHint =>
      'في أجهزة شاومي أو هواوي أو أوبو افتح أيضاً إعدادات التطبيق ← فعّل التشغيل التلقائي واضبط توفير البطارية على \"بلا قيود\".';

  @override
  String get appSettings => 'إعدادات التطبيق';

  @override
  String get home => 'الرئيسية';

  @override
  String get more => 'المزيد';

  @override
  String get myPlan => 'خطتي';

  @override
  String planOf(String name) {
    return 'خطة $name';
  }

  @override
  String get addToTodaysPlan => 'إضافة إلى خطة اليوم';

  @override
  String get onTodaysPlan => 'في خطة اليوم';

  @override
  String get moveToSalesperson => 'نقل إلى مندوب آخر';

  @override
  String get clientType => 'النوع';

  @override
  String get clientTypeCompany => 'شركة';

  @override
  String get clientTypeIndividual => 'فرد';

  @override
  String get companyId => 'رقم السجل التجاري';

  @override
  String get notSet => 'غير محدد';

  @override
  String get importFillOnly => 'تعبئة الحقول الناقصة فقط';

  @override
  String get importFillOnlyHint =>
      'الشخص المسؤول، شركة / فرد، ورقم السجل التجاري للعملاء الحاليين، فقط إذا كانت فارغة. لا يتغير أي شيء آخر ولا يُضاف عملاء جدد.';

  @override
  String get filters => 'الفلاتر';

  @override
  String get advancedFilters => 'فلاتر متقدمة';

  @override
  String get fewerFilters => 'فلاتر أقل';

  @override
  String get showMoreFilters => 'عرض المزيد';

  @override
  String get showLessFilters => 'عرض أقل';

  @override
  String salespeopleInRegion(String region) {
    return 'مندوبو المبيعات الذين لديهم عملاء في $region';
  }

  @override
  String get clearFilters => 'مسح الكل';

  @override
  String get clientTags => 'تصنيفات العملاء';

  @override
  String get tagFilterAny =>
      'يعرض العملاء الذين لديهم أي من التصنيفات المختارة.';

  @override
  String tagClientsTitle(int count) {
    return 'تصنيفات $count عميل';
  }

  @override
  String get tagClientsHelp =>
      'اضغط على التصنيف مرة لإضافته ومرتين لإزالته. التصنيفات الأخرى تبقى كما هي.';

  @override
  String get tagWillAdd => 'ستتم إضافته';

  @override
  String get tagWillRemove => 'ستتم إزالته';

  @override
  String tagsUpdatedCount(int count) {
    return 'تم تحديث التصنيفات لـ $count عميل';
  }

  @override
  String get addTag => 'إضافة تصنيف';

  @override
  String get editTag => 'تعديل التصنيف';

  @override
  String get tagNameEn => 'الاسم (إنجليزي)';

  @override
  String get tagNameAr => 'الاسم (عربي)';

  @override
  String get tagDuplicate => 'يوجد تصنيف بهذا الاسم';

  @override
  String deleteTagTitle(String name) {
    return 'حذف \"$name\"؟';
  }

  @override
  String deleteTagBody(int count) {
    return 'ستتم إزالته من $count عميل. لا يمكن التراجع عن ذلك.';
  }

  @override
  String get clientTagsHelp =>
      'التصنيفات تصف نشاط العميل (مصنع، معرض، …). استخدمها لتصفية قائمة العملاء والخريطة. صنّف العملاء من شاشة التعديل، أو اختر عدة عملاء من القائمة.';

  @override
  String clientsCountShort(int count) {
    return '$count عميل';
  }

  @override
  String get addToPlan => 'إضافة إلى الخطة';

  @override
  String get today => 'اليوم';

  @override
  String get nothingPlanned => 'لا يوجد شيء مخطط لهذا اليوم';

  @override
  String planSummary(int done, int total, int pending) {
    return 'تم $done من $total · $pending بانتظار الموافقة';
  }

  @override
  String get waitingApproval => 'بانتظار الموافقة';

  @override
  String get rejected => 'مرفوض';

  @override
  String get done => 'تم';

  @override
  String get toDo => 'مطلوب';

  @override
  String get approve => 'موافقة';

  @override
  String get reject => 'رفض';

  @override
  String get chooseClient => 'اختر عميلاً';

  @override
  String get clientVisit => 'زيارة عميل';

  @override
  String get task => 'مهمة';

  @override
  String get noteOptional => 'ملاحظة (اختياري)';

  @override
  String get taskDescription => 'ما المطلوب إنجازه';

  @override
  String get needsApprovalHint =>
      'سيوافق مدير الحسابات على هذا قبل احتسابه في خطتك.';

  @override
  String get todaysPlan => 'خطة اليوم';

  @override
  String get openPlan => 'فتح الخطة';

  @override
  String monthProgress(String month) {
    return 'التقدم · $month';
  }

  @override
  String visitsOfTarget(int count, int target) {
    return '$count من $target زيارة';
  }

  @override
  String visitsThisMonth(int count) {
    return '$count زيارة هذا الشهر';
  }

  @override
  String get planTasksDone => 'مهام مخططة منجزة';

  @override
  String get missedTasks => 'مهام فائتة';

  @override
  String get rideAlongs => 'زيارات مع مدير الحسابات';

  @override
  String get flaggedVisits => 'زيارات مميزة بتنبيه';

  @override
  String get coverage => 'تغطية العملاء';

  @override
  String waitingForYourApproval(int count) {
    return 'بانتظار موافقتك ($count)';
  }

  @override
  String get myTeam => 'فريقي';

  @override
  String teamLine(int done, int total, String visits) {
    return 'اليوم $done/$total · زيارات الشهر $visits';
  }

  @override
  String get noKamHint =>
      'لم يتم تعيين مدير حسابات لك بعد، لذا يوافق مدير المبيعات على خطتك.';

  @override
  String get monthlyVisitTarget => 'هدف الزيارات الشهري';

  @override
  String get monthlyVisitTargetHelp => 'اتركه فارغاً بدون هدف';

  @override
  String get paceOnTrack => 'على المسار';

  @override
  String get paceSlightlyBehind => 'متأخر قليلاً';

  @override
  String get paceBehind => 'متأخر';

  @override
  String get completedVisits => 'الزيارات المنجزة';

  @override
  String get target => 'الهدف';

  @override
  String get targetPace => 'وتيرة الهدف';

  @override
  String barTooltip(String name, int done, int target, int expected) {
    return '$name: $done زيارة · الهدف $target · المتوقع حتى اليوم $expected';
  }

  @override
  String get thisMonth => 'هذا الشهر';

  @override
  String get lastMonth => 'الشهر الماضي';

  @override
  String get customRange => 'تواريخ مخصصة';

  @override
  String get noTargetSet => 'لا يوجد هدف';

  @override
  String coverageDetail(int green, int total) {
    return '$green من $total عميل تمت زيارتهم مؤخراً';
  }

  @override
  String get planCompletion => 'إنجاز الخطة';

  @override
  String tasksDetail(int done, int total) {
    return '$done من $total مهمة مخططة';
  }

  @override
  String get flaggedDetail => 'بعيدة عن العميل أو موقع وهمي';

  @override
  String get visitsVsTarget => 'الزيارات مقابل الهدف';

  @override
  String get progressVsTarget => 'التقدم مقابل وتيرة الهدف';

  @override
  String get statusRecent => 'تمت زيارته مؤخراً';

  @override
  String get statusDueSoon => 'مستحق قريباً';

  @override
  String get statusOverdue => 'متأخر';

  @override
  String get plannedToday => 'مخطط اليوم';

  @override
  String get category => 'التصنيف';

  @override
  String categoryName(String c) {
    return 'التصنيف $c';
  }

  @override
  String categoryRule(String c, int green, int yellow) {
    return '$c · أخضر حتى $green يوم، أصفر حتى $yellow يوم';
  }

  @override
  String get visitStatus => 'حالة الزيارة';

  @override
  String get visitFrequency => 'وتيرة الزيارات';

  @override
  String get visitFrequencyHelp =>
      'عدد الأيام منذ آخر زيارة قبل أن يتحول العميل إلى الأصفر ثم الأحمر. العملاء الذين لم تتم زيارتهم يظهرون بالأحمر.';

  @override
  String get greenUpTo => 'أخضر حتى (أيام)';

  @override
  String get yellowUpTo => 'أصفر حتى (أيام)';

  @override
  String get yellowAfterGreen => 'يجب أن يكون أكبر من الأخضر';

  @override
  String get redAfter => 'أحمر بعد ذلك';

  @override
  String get importDefaultCategory =>
      'التصنيف للعملاء الجدد (إذا لم يحتوِ الملف على عمود التصنيف)';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get noNotifications => 'لا توجد إشعارات';

  @override
  String get markAllRead => 'تعليم الكل كمقروء';

  @override
  String notifPlanSubmitted(String name, int count, String day) {
    return 'أضاف $name $count عنصر إلى خطته ليوم $day – بانتظار موافقتك';
  }

  @override
  String notifPlanApproved(String name, String day) {
    return 'وافق $name على خطتك ليوم $day';
  }

  @override
  String notifPlanRejected(String name, String day) {
    return 'رفض $name عنصراً في خطتك ليوم $day';
  }

  @override
  String notifPlanChanged(String name, String day) {
    return 'عدّل $name خطتك ليوم $day';
  }

  @override
  String planUpdated(int count) {
    return 'تمت إضافة $count إلى الخطة';
  }

  @override
  String planSentForApproval(int count) {
    return 'تمت إضافة $count وإرسالها للموافقة';
  }

  @override
  String saveCount(int count) {
    return 'حفظ ($count)';
  }

  @override
  String get showOnMap => 'عرض على الخريطة';

  @override
  String get share => 'مشاركة';

  @override
  String shareTitle(String name, String day) {
    return '$name – خطة يوم $day';
  }

  @override
  String get tasks => 'المهام';

  @override
  String get route => 'المسار';

  @override
  String approveAll(int count) {
    return 'الموافقة على الكل ($count)';
  }

  @override
  String get removeFromPlan => 'إزالة من الخطة';

  @override
  String planClientsWithoutLocation(int count) {
    return '$count من العملاء المخططين بدون موقع ولا يظهرون على الخريطة';
  }

  @override
  String get clear => 'مسح';

  @override
  String get clearPlanTitle => 'مسح الخطة؟';

  @override
  String clearPlanUnapproved(int count) {
    return 'إزالة $count عنصر لم تتم الموافقة عليها بعد؟';
  }

  @override
  String clearPlanAll(int count) {
    return 'إزالة جميع العناصر ($count) من خطة هذا اليوم؟ سيتم إشعار مندوب المبيعات.';
  }

  @override
  String get addClient => 'إضافة عميل';

  @override
  String get clientName => 'اسم العميل';

  @override
  String get clientAdded => 'تمت إضافة العميل';

  @override
  String get possibleDuplicate => 'قد يكون العميل موجوداً';

  @override
  String possibleDuplicateBody(String name) {
    return '\"$name\" موجود في التطبيق بنفس الاسم أو الرقم الضريبي. هل تريد إضافة عميل جديد على أي حال؟';
  }

  @override
  String get addAnyway => 'إضافة على أي حال';

  @override
  String get contact => 'التواصل';

  @override
  String get addPhoneTitle => 'أضف رقم تواصل';

  @override
  String addPhoneMessage(String client) {
    return 'لا يوجد رقم هاتف لـ $client. أضف رقماً لحفظ هذه الزيارة.';
  }

  @override
  String addPhoneMessageCall(String client) {
    return 'لا يوجد رقم هاتف لـ $client. أضف رقماً لحفظ هذه المكالمة.';
  }

  @override
  String get pickFromContacts => 'اختر من جهات اتصال الهاتف';

  @override
  String get phoneNumberInvalid => 'أدخل رقم هاتف (من 7 إلى 15 رقماً)';

  @override
  String get saudiPhoneInvalid =>
      'أدخل رقم جوال سعودي: 05X XXX XXXX (10 أرقام)';

  @override
  String get phoneNumberSaved => 'تم حفظ رقم التواصل';

  @override
  String get saveAndContinue => 'حفظ ومتابعة';

  @override
  String get contactPerson => 'الشخص المسؤول';

  @override
  String get addAnotherContact => 'إضافة جهة اتصال أخرى';

  @override
  String contactNumbered(int n) {
    return 'جهة الاتصال $n';
  }

  @override
  String get locationSection => 'الموقع';

  @override
  String get salesSection => 'المبيعات';

  @override
  String get notes => 'ملاحظات';

  @override
  String get directions => 'الاتجاهات';

  @override
  String get addedInApp => 'أضيف من التطبيق';

  @override
  String get noContactDetails => 'لا توجد بيانات تواصل بعد';

  @override
  String get coordinates => 'الإحداثيات';

  @override
  String daysAgo(int days) {
    return 'قبل $days يوم';
  }

  @override
  String get importLinkedContacts => 'أشخاص تواصل مرتبطون بشركة';

  @override
  String get accountSection => 'الحساب';

  @override
  String get receivable => 'مستحق لنا';

  @override
  String get payable => 'مستحق علينا';

  @override
  String get street => 'الشارع';

  @override
  String get region => 'المنطقة';

  @override
  String get country => 'الدولة';

  @override
  String get teamPlansToday => 'خطط الفريق اليوم';

  @override
  String get attachments => 'الصور والملفات';

  @override
  String get noAttachments => 'لا توجد صور أو ملفات بعد';

  @override
  String get addAttachment => 'إضافة صورة أو ملف';

  @override
  String get takePhoto => 'التقاط صورة';

  @override
  String get chooseFromGallery => 'اختيار من المعرض';

  @override
  String get uploading => 'جارٍ الرفع…';

  @override
  String deleteAttachmentConfirm(String name) {
    return 'حذف $name؟';
  }

  @override
  String fileTooLarge(String name) {
    return 'حجم $name أكبر من 20 ميغابايت';
  }

  @override
  String visitPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صورة أو ملف',
      many: '$count صورة أو ملفاً',
      few: '$count صور أو ملفات',
      two: 'صورتان أو ملفان',
      one: 'صورة أو ملف واحد',
      zero: 'لا توجد صور',
    );
    return '$_temp0';
  }

  @override
  String addUnmatchedClients(int count) {
    return 'إضافة $count من الصفوف غير المطابقة كعملاء جدد';
  }

  @override
  String newClientsAssignedTo(String name, int noLocation) {
    return 'مُسند إلى $name · $noLocation بدون موقع';
  }

  @override
  String importApplyButton(int added, int updated) {
    return 'إضافة $added عميل · تحديث $updated موقع';
  }

  @override
  String importApplyDone(int added, int updated) {
    return 'تمت إضافة $added عميل · تحديث $updated موقع';
  }

  @override
  String get newVisit => 'زيارة جديدة';

  @override
  String get searchVisits => 'ابحث باسم العميل أو الملاحظات';

  @override
  String get yesterday => 'أمس';

  @override
  String get thisWeek => 'هذا الأسبوع';

  @override
  String get allTime => 'الكل';

  @override
  String get visitsTotal => 'الزيارات';

  @override
  String get withKamCount => 'مع مدير الحسابات';

  @override
  String get noVisitsHint => 'اضغط \"زيارة جديدة\" لتسجيل زيارة لدى عميل';

  @override
  String get noMatchingVisits => 'لا توجد زيارات تطابق هذه الفلاتر';

  @override
  String get planProgress => 'تقدم الخطة';

  @override
  String get missed => 'فائتة';

  @override
  String get noPlanItems => 'لا توجد عناصر في الخطة لهذه الفترة';

  @override
  String get clientVisitsCard => 'زيارات العملاء';

  @override
  String get visitedLabel => 'تمت زيارتهم';

  @override
  String get notVisitedYet => 'لم تتم زيارتهم بعد';

  @override
  String get noAssignedClients => 'لا يوجد عملاء مسندون';

  @override
  String ofTotal(int total) {
    return 'من $total';
  }

  @override
  String visitedOfClients(int visited, int total, int pending) {
    return 'تمت زيارة $visited من $total عميل · $pending متبقٍ';
  }

  @override
  String get reports => 'التقارير';

  @override
  String get tripDetails => 'تفاصيل الرحلة';

  @override
  String get routeHistory => 'سجل المسار';

  @override
  String get person => 'الشخص';

  @override
  String get clientsVisitedColumn => 'العملاء الذين تمت زيارتهم';

  @override
  String get ownClientsVisited => 'زيارة عملائه';

  @override
  String get onSchedule => 'ضمن الموعد';

  @override
  String unvisitedInPeriod(int count) {
    return 'لم تتم زيارتهم في هذه الفترة ($count)';
  }

  @override
  String get allClientsVisited => 'تمت زيارة جميع العملاء في هذه الفترة';

  @override
  String showAllCount(int count) {
    return 'عرض الكل ($count)';
  }

  @override
  String get importHistory => 'عمليات الاستيراد';

  @override
  String get noImports => 'لا توجد عمليات استيراد بعد';

  @override
  String importBatchLine(int added, int updated, int unchanged) {
    return '$added جديد · $updated محدّث · $unchanged بدون تغيير';
  }

  @override
  String importedByName(String name) {
    return 'بواسطة $name';
  }

  @override
  String get distance => 'المسافة';

  @override
  String get firstLocation => 'أول موقع';

  @override
  String get lastLocation => 'آخر موقع';

  @override
  String locationPointsCount(int count) {
    return '$count نقطة';
  }

  @override
  String fakeGpsPoints(int count) {
    return '$count نقطة GPS مزيفة';
  }

  @override
  String get noRouteData => 'لا توجد مواقع مسجلة لهذا اليوم';

  @override
  String get choosePerson => 'اختر شخصًا';

  @override
  String get previousDay => 'اليوم السابق';

  @override
  String get nextDay => 'اليوم التالي';

  @override
  String trackingGaps(int count) {
    return '$count انقطاع في التتبع';
  }

  @override
  String get hiddenClients => 'العملاء المخفيون';

  @override
  String get hideClient => 'إخفاء العميل';

  @override
  String get unhideClient => 'إظهار مجددًا';

  @override
  String get hideClientTitle => 'إخفاء هذا العميل؟';

  @override
  String get hideClientBody =>
      'سيتم استبعادهم من قوائم العملاء والخريطة والخطط والزيارات وجميع الإحصائيات للجميع. تبقى زياراتهم وبياناتهم محفوظة. لإظهارهم مجددًا استخدم تصفية \"المخفيون\" في العملاء.';

  @override
  String get clientHiddenBanner => 'مخفي: مستبعد من القوائم والإحصائيات';

  @override
  String get clientHidden => 'تم إخفاء العميل';

  @override
  String get clientUnhidden => 'تم إظهار العميل مجددًا';

  @override
  String get selectClients => 'تحديد العملاء';

  @override
  String selectedCount(int count) {
    return 'تم تحديد $count';
  }

  @override
  String get selectAll => 'تحديد الكل';

  @override
  String hideClientsTitle(int count) {
    return 'إخفاء $count عميل؟';
  }

  @override
  String clientsHiddenCount(int count) {
    return 'تم إخفاء $count عميل';
  }

  @override
  String clientsUnhiddenCount(int count) {
    return 'تم إظهار $count عميل مجددًا';
  }

  @override
  String get liveOffDuty => 'خارج الدوام · لا تتم مشاركة الموقع';

  @override
  String get workHours => 'ساعات العمل';

  @override
  String get workHoursHelp =>
      'تتم مشاركة مواقع الفريق الميداني في هذه الأيام والساعات فقط (بتوقيت السعودية). خارجها لا يُرسل أي موقع ويظهر الموظفون خارج الدوام.';

  @override
  String get workDays => 'أيام العمل';

  @override
  String get startTime => 'البداية';

  @override
  String get endTime => 'النهاية';

  @override
  String get endAfterStart => 'يجب أن يكون وقت النهاية بعد وقت البداية';

  @override
  String get transferClients => 'نقل';

  @override
  String transferClientsTitle(int count) {
    return 'نقل $count عميل إلى';
  }

  @override
  String get transferClientTitle => 'نقل العميل إلى';

  @override
  String get transferPlanNote =>
      'تُحذف عناصر الخطة المفتوحة لهؤلاء العملاء من اليوم فصاعداً من خطة المندوب الحالي. تبقى الخطط والزيارات السابقة كما هي.';

  @override
  String transferSkipped(int count) {
    return '$count من العملاء المحددين ليسوا ضمن فريقك وسيتم تجاوزهم.';
  }

  @override
  String get transferNoneAllowed =>
      'لا ينتمي أي من العملاء المحددين إلى فريقك.';

  @override
  String get noTransferTargets => 'لا يوجد مندوبو مبيعات للنقل إليهم';

  @override
  String clientsTransferredCount(int count, String name) {
    return 'تم نقل $count عميل إلى $name';
  }

  @override
  String get transferHistory => 'سجل النقل';

  @override
  String transferBy(String name, String when) {
    return 'بواسطة $name · $when';
  }

  @override
  String notifClientsTransferredIn(String name, int count) {
    return 'نقل $name $count عميل إليك';
  }

  @override
  String notifClientsTransferredOut(String name, int count, String other) {
    return 'نقل $name $count من عملائك إلى $other';
  }

  @override
  String get teamPlans => 'خطط الفريق';

  @override
  String get noTeamMembers => 'لا يوجد أعضاء في الفريق بعد';

  @override
  String get viewAll => 'عرض الكل';

  @override
  String notifGpsOff(String name) {
    return 'أوقف $name خدمة الموقع (GPS)';
  }

  @override
  String notifLocationDenied(String name) {
    return 'ألغى $name إذن الموقع للتطبيق';
  }

  @override
  String notifLocationNotAlways(String name) {
    return 'سمح $name بالموقع أثناء استخدام التطبيق فقط – يتوقف التتبع في الخلفية';
  }

  @override
  String get visitDetails => 'تفاصيل الزيارة';

  @override
  String get otherPhoneTitle => 'موقعك يُشارك من هاتف آخر';

  @override
  String get otherPhoneBody =>
      'هاتف آخر مسجّل الدخول بحسابك يشارك موقعك، لذلك لا يرسل هذا الهاتف شيئًا. إذا كان هذا هو هاتف عملك، اضغط \"استخدم هذا الهاتف\".';

  @override
  String get useThisPhone => 'استخدم هذا الهاتف';

  @override
  String otherTrackIgnored(int count) {
    return 'تم تجاهل $count نقطة من هاتف آخر';
  }

  @override
  String reportNewClients(int count) {
    return 'عملاء جدد ($count)';
  }

  @override
  String get reportNoNewClients => 'لم تتم إضافة عملاء في هذه الفترة.';

  @override
  String get reportAddedInApp => 'أضيفوا في التطبيق';

  @override
  String get reportImported => 'مستوردون';

  @override
  String reportAddedBy(String name) {
    return 'أضافه $name';
  }

  @override
  String get reportRouting => 'أداء المسارات والكفاءة';

  @override
  String get reportNoRoutingDays =>
      'لا يوجد يوم فيه زيارتان أو أكثر في هذه الفترة.';

  @override
  String get reportAvgEfficiency => 'متوسط الكفاءة';

  @override
  String get reportDaysCounted => 'الأيام';

  @override
  String get reportVisitsPerDay => 'زيارات / يوم';

  @override
  String get reportShortestOrderDays => 'أقصر ترتيب';

  @override
  String get reportExtraDistance => 'مسافة إضافية';

  @override
  String get reportNeededTook => 'المطلوب / الفعلي';

  @override
  String get reportLowestDays => 'أقل الأيام';

  @override
  String get reportRoutingHelp =>
      'الأيام التي فيها زيارتان أو أكثر. يُقسَّم موقع كل يوم إلى وقت عند العملاء، والقيادة، والمكتب، والغداء (حتى 60 دقيقة وقت الظهر)، والتوقف في مكان آخر (15 دقيقة فأكثر)، وبدون بيانات موقع. معيار الفريق هو الوسيط لمتوسطات المندوبين: مدة الزيارة، وسرعة القيادة، وكم تطول الطرق عن الخط المستقيم. الكفاءة = المطلوب (عدد الزيارات × مدة الزيارة + أقصر مسار بتلك السرعة) ÷ المستغرق (من الوصول لأول عميل حتى مغادرة آخر عميل، دون الغداء والمكتب)، بحد أقصى 100%. الأيام بلا موقع تُحسب من أوقات تسجيل الزيارات.';

  @override
  String get reportCatalogs => 'توزيع الكتالوجات';

  @override
  String get reportNoCatalogs =>
      'لم يتم تسليم كتالوجات أو ستاندات في هذه الفترة.';

  @override
  String get reportTotal => 'الإجمالي';

  @override
  String get reportClientsReached => 'العملاء';

  @override
  String get reportCatalogsDue => 'عملاء مستحقون لواحد جديد';

  @override
  String reportDueNever(String item, int due, int never) {
    return '$item: $due مستحق · $never لم يُسلَّم';
  }

  @override
  String get reportCatalogsHelp =>
      'من التسليمات في الزيارات والمسجّلة في صفحات العملاء، محسوبة لمن سلّمها. اضغط على صنف لرؤية العملاء المستحقين.';

  @override
  String get givenSwitchCatalog => 'كتالوج سواتش';

  @override
  String get givenBookletCatalog => 'كتالوج كتيّب';

  @override
  String get givenDisplayStand => 'ستاند عرض';

  @override
  String get givenA4Samples => 'عينات A4';

  @override
  String get itemsGiven => 'الكتالوجات والستاندات المسلّمة';

  @override
  String get givenNever => 'لم يُسلَّم';

  @override
  String givenLast(int qty, String date) {
    return 'آخر مرة: $qty في $date';
  }

  @override
  String givenTotal(int count) {
    return '$count إجمالًا';
  }

  @override
  String givenDueOn(String date) {
    return 'الجديد مستحق في $date';
  }

  @override
  String get givenDue => 'مستحق';

  @override
  String get givenDueSoon => 'مستحق قريبًا';

  @override
  String get givenItemsSettings => 'الكتالوجات والستاندات';

  @override
  String get givenItemsHelp =>
      'بعد كم يومًا يجب أن يحصل العميل على واحد جديد. العملاء الذين تجاوزوا ذلك يظهر لهم \"مستحق\" في صفحتهم وعند تسجيل الزيارة وفي الفلتر.';

  @override
  String get givenEveryDaysSuffix => 'يوم';

  @override
  String get givenDueFilter => 'مستحق كتالوج / ستاند جديد';

  @override
  String get givenHistory => 'السجل';

  @override
  String get givenRecord => 'تسجيل كتالوج / ستاند مسلّم';

  @override
  String get givenRecordedByHand => 'مسجّل يدويًا';

  @override
  String get givenAtVisit => 'في زيارة';

  @override
  String get givenOn => 'تاريخ التسليم';

  @override
  String get quantity => 'الكمية';

  @override
  String get notAssignedTitle => 'غير مُسند إلى مندوب مبيعات';

  @override
  String notAssignedBody(int count, String names) {
    return '$count من العملاء المختارين بدون مندوب مبيعات، فلا يمكن إضافتهم إلى خطة: $names. انقلهم إلى أحد المندوبين أولًا.';
  }

  @override
  String get moveThemFirst => 'نقلهم';

  @override
  String planTheOthers(int count) {
    return 'خطط للـ $count الباقين';
  }

  @override
  String planNotAllowed(int count) {
    return '$count عملاء يتبعون أشخاصًا خارج فريقك ولن تتم إضافتهم.';
  }

  @override
  String planSelectedTitle(int count) {
    return 'إضافة $count عملاء إلى الخطط';
  }

  @override
  String get planSelectedHint =>
      'يُضاف كل عميل إلى خطة المندوب الذي يتبعه، معتمدًا، ويتم إشعاره.';

  @override
  String plannedFromSelection(int count, int plans) {
    return 'تمت إضافة $count عملاء إلى $plans خطط';
  }

  @override
  String alreadyOnPlanCount(int count) {
    return '$count موجودون في الخطة مسبقًا';
  }

  @override
  String get dupSameCompanyId => 'نفس رقم السجل التجاري';

  @override
  String get duplicatesFoundBody => 'هؤلاء العملاء يشبهون العميل الذي تضيفه:';

  @override
  String get duplicateOverrideHint =>
      'إذا تحققت وكان عميلًا مختلفًا، يمكنك إضافته.';

  @override
  String get duplicateAskManager =>
      'إذا كان عميلًا مختلفًا، اطلب من مدير المبيعات إضافته.';

  @override
  String get notDuplicateAdd => 'ليس مكررًا – أضف';

  @override
  String get useThisClient => 'استخدم هذا العميل';

  @override
  String addNewClientNamed(String name) {
    return 'إضافة \"$name\" كعميل جديد';
  }

  @override
  String get selectClientsToMove => 'اختيار عملاء للتخطيط أو النقل';

  @override
  String get tapPinsToSelect => 'اضغط على الدبابيس لاختيار العملاء';

  @override
  String get selectSeveralToMove => 'اختيار عدة عملاء للتخطيط أو النقل';

  @override
  String get showRouteMap => 'عرض على خريطة المسار';

  @override
  String get shortestOrderHint => 'الأرقام تتبع أقصر مسار';

  @override
  String get efficiency => 'الكفاءة';

  @override
  String efficiencyDetail(String needed, String took) {
    return 'المطلوب نحو $needed بوتيرة الفريق (متوسط مدة الزيارة الوسيط + أقصر مسار بسرعة القيادة الوسيطة)، واستغرق $took من الوصول إلى أول عميل حتى مغادرة آخر عميل، دون الغداء ووقت المكتب';
  }

  @override
  String get efficiencyBestOrder => 'تمت الزيارات بترتيب أقصر مسار';

  @override
  String efficiencyOtherOrder(String shortest, String taken) {
    return 'أقصر ترتيب: $shortest بين الزيارات بدلًا من $taken';
  }

  @override
  String notifNotificationsOff(String name) {
    return 'أوقف $name الإشعارات لتطبيق WPC CRM';
  }

  @override
  String get logNotificationsOff => 'تم إيقاف الإشعارات';

  @override
  String get logNotificationsOn => 'تم تشغيل الإشعارات';

  @override
  String notifBatteryOptimized(String name) {
    return 'فعّل $name تحسين البطارية لتطبيق WPC CRM – قد يتوقف التتبع';
  }

  @override
  String get close => 'إغلاق';

  @override
  String get showLocation => 'عرض الموقع';

  @override
  String get deleteVisitTitle => 'حذف الزيارة';

  @override
  String get deleteVisitBody =>
      'سيتم حذف الزيارة وتعليقاتها وصورها وملفاتها لدى الجميع، وتعود عناصر الخطة التي أنجزتها مفتوحة. لا يمكن التراجع عن ذلك.';

  @override
  String get visitDeleted => 'تم حذف الزيارة';

  @override
  String get colourBy => 'التلوين حسب';

  @override
  String get salesperson => 'المندوب';

  @override
  String notifPlanItemsAdded(String name, int count, String day) {
    return 'أضاف $name $count عنصر إلى خطتك ليوم $day';
  }

  @override
  String notifTrackingOffline(String name) {
    return '$name غير متصل منذ أكثر من 30 دقيقة خلال ساعات العمل';
  }

  @override
  String get trackingLog => 'سجل التتبع';

  @override
  String get trackingLogEmpty => 'لا توجد تغييرات مسجلة لهذا اليوم';

  @override
  String get logOffline => 'انقطع الاتصال';

  @override
  String get logQuiet => 'توقف الهاتف عن الإرسال';

  @override
  String get logWoken => 'أيقظه فحص التنبيه – عاد للإرسال';

  @override
  String get logResumed => 'عاد للإرسال';

  @override
  String get logRestarted => 'أغلق الهاتف التطبيق – أُعيد تشغيله تلقائياً';

  @override
  String get logRestartedIos =>
      'كان التطبيق مغلقاً – أعاد الآيفون تشغيله بعد تحرك الهاتف';

  @override
  String get logNoAnswer => 'لم يستجب لفحص التنبيه – تم إبلاغ المديرين';

  @override
  String notifPhoneNoAnswer(String name, String time, int minutes) {
    return 'لم يرسل هاتف $name شيئاً منذ الساعة $time ($minutes دقيقة) ولم يستجب لفحص التنبيه – قد يكون التطبيق مغلقاً أو الهاتف مطفأً أو بلا شبكة';
  }

  @override
  String get logOnline => 'عاد متصلاً';

  @override
  String get logGpsOff => 'تم إيقاف GPS';

  @override
  String get logGpsOn => 'تم تشغيل GPS';

  @override
  String get logOnDuty => 'بدأت ساعات العمل';

  @override
  String get logOffDuty => 'انتهت ساعات العمل';

  @override
  String get logBatteryOn => 'تم تفعيل تحسين البطارية';

  @override
  String get logBatteryOff => 'تم إيقاف تحسين البطارية';

  @override
  String logPermission(String value) {
    return 'إذن الموقع: $value';
  }

  @override
  String get permissionAlways => 'السماح طوال الوقت';

  @override
  String get permissionWhileInUse => 'أثناء استخدام التطبيق فقط';

  @override
  String get permissionDenied => 'مرفوض';

  @override
  String logLasted(String duration) {
    return 'لمدة $duration';
  }

  @override
  String durationMinutes(int m) {
    return '$m دقيقة';
  }

  @override
  String durationHoursMinutes(int h, int m) {
    return '$h س $m د';
  }

  @override
  String get addTask => 'إضافة مهمة';

  @override
  String get commentOptional => 'تعليق (اختياري)';

  @override
  String get markDone => 'تم';

  @override
  String get markNotDone => 'لم تتم';

  @override
  String get visitTasksLabel => 'مهام عند العميل';

  @override
  String checklistProgress(int done, int total) {
    return '$done/$total مهام';
  }

  @override
  String get possibleDuplicates => 'عملاء مكررون محتملون';

  @override
  String get dupSameVat => 'نفس الرقم الضريبي';

  @override
  String get dupSameName => 'نفس الاسم';

  @override
  String get dupSamePhone => 'نفس رقم الهاتف';

  @override
  String get dupSimilarName => 'اسم مشابه';

  @override
  String get dupNearby => 'نفس المكان';

  @override
  String get noDuplicates => 'لا يوجد عملاء مكررون محتملون';

  @override
  String get notDuplicates => 'ليسوا مكررين';

  @override
  String get markedNotDuplicates => 'تم تمييزهم كعملاء مختلفين';

  @override
  String get mergeClients => 'دمج';

  @override
  String get mergeClientsTitle => 'دمج العملاء';

  @override
  String get mergeHint =>
      'اختر العميل الذي سيبقى. سيُحذف الآخرون: تنتقل زياراتهم وبنود الخطط والملفات وجهات الاتصال والأسماء إلى العميل المتبقي، وتُكمل بياناته الفارغة منهم. يبقى اسم العميل المتبقي وفئته ومندوبه. لا يمكن التراجع عن ذلك.';

  @override
  String get mergeKeep => 'إبقاء هذا العميل';

  @override
  String mergeCount(int count) {
    return 'دمج $count';
  }

  @override
  String clientsMerged(int count) {
    return 'تم دمج $count عملاء في عميل واحد';
  }

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get personalInfo => 'المعلومات الشخصية';

  @override
  String get emailChangeByAdmin =>
      'لتغيير بريدك الإلكتروني أو دورك، تواصل مع مدير المبيعات.';

  @override
  String get changePassword => 'تغيير كلمة المرور';

  @override
  String get currentPassword => 'كلمة المرور الحالية';

  @override
  String get newPassword => 'كلمة المرور الجديدة';

  @override
  String get confirmNewPassword => 'تأكيد كلمة المرور الجديدة';

  @override
  String get passwordsDontMatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get wrongCurrentPassword => 'كلمة المرور الحالية غير صحيحة';

  @override
  String get passwordChanged => 'تم تغيير كلمة المرور';

  @override
  String get resetPasswordByEmail => 'إعادة تعيين كلمة المرور عبر البريد';

  @override
  String get resetPasswordInfo =>
      'نسيت كلمة المرور الحالية؟ سنرسل لك رابطاً عبر البريد لتعيين كلمة جديدة.';

  @override
  String get sendResetLink => 'إرسال الرابط';

  @override
  String resetEmailSent(String email) {
    return 'تم إرسال رابط إعادة التعيين إلى $email';
  }

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get resetEmailSentIfExists =>
      'إذا كان لهذا البريد حساب، فقد أُرسل إليه رابط إعادة التعيين.';

  @override
  String get tooManyAttempts => 'محاولات كثيرة. حاول لاحقاً.';

  @override
  String get updateRequiredTitle => 'التحديث مطلوب';

  @override
  String get updateRequiredBody =>
      'يتوفر إصدار جديد من WPC CRM. يرجى تحديث التطبيق للمتابعة.';

  @override
  String get updateNow => 'حدّث الآن';

  @override
  String get exportClients => 'تصدير إلى Excel';

  @override
  String get exportClientsTitle => 'تصدير العملاء إلى Excel';

  @override
  String exportClientsBody(int count) {
    return '$count عميل (القائمة الحالية مع البحث والفلاتر). اختر الأعمدة:';
  }

  @override
  String exportColumnsCount(int selected, int total) {
    return '$selected من $total عمود';
  }

  @override
  String get exportSelectNone => 'مسح';

  @override
  String get exportButton => 'تصدير';

  @override
  String get exportLegalName => 'الاسم القانوني';

  @override
  String get exportVisitStatus => 'حالة الزيارة';

  @override
  String get exportDaysSinceVisit => 'أيام منذ آخر زيارة';

  @override
  String get exportOtherContacts => 'جهات اتصال أخرى';

  @override
  String get exportMapsLink => 'رابط خرائط Google';

  @override
  String get exportGooglePin => 'دبوس Google من Odoo';

  @override
  String get exportOdooTags => 'وسوم Odoo';

  @override
  String get exportCurrency => 'العملة';

  @override
  String get exportSource => 'المصدر';

  @override
  String get exportSourceImport => 'استيراد Odoo';

  @override
  String get exportHidden => 'مخفي';

  @override
  String get exportAddedOn => 'تاريخ الإضافة';

  @override
  String get yes => 'نعم';

  @override
  String get no => 'لا';

  @override
  String get call => 'مكالمة';

  @override
  String get calls => 'مكالمات';

  @override
  String get logCall => 'تسجيل مكالمة';

  @override
  String get saveCall => 'حفظ المكالمة';

  @override
  String get callSaved => 'تم حفظ المكالمة';

  @override
  String get callNotes => 'ما الذي تمت مناقشته في المكالمة';

  @override
  String get callNotesHint => 'طلبات، متابعات، الزيارة القادمة…';

  @override
  String get callNotesRequired => 'اكتب ما تمت مناقشته في المكالمة';

  @override
  String get callFromApp => 'اتصال من التطبيق';

  @override
  String get callLoggedByHand => 'مسجلة يدويًا';

  @override
  String callDuration(String duration) {
    return 'حوالي $duration خارج التطبيق';
  }

  @override
  String get notThisCall => 'ليست هذه المكالمة';

  @override
  String logThisCall(String duration) {
    return 'عدت من مكالمة ($duration). هل تريد تسجيلها؟';
  }

  @override
  String calledBy(String name) {
    return 'مكالمة بواسطة $name';
  }

  @override
  String get visitsAndCalls => 'الزيارات والمكالمات';

  @override
  String get visitsPlusCalls => 'الزيارات + المكالمات';

  @override
  String visitsAndCallsDetail(int visits, int calls) {
    return '$visits زيارة + $calls مكالمة';
  }

  @override
  String barTooltipCalls(
    String name,
    int done,
    int calls,
    int target,
    int expected,
  ) {
    return '$name: $done زيارة + $calls مكالمة · الهدف $target · المتوقع حتى اليوم $expected';
  }

  @override
  String get roleHr => 'الموارد البشرية';

  @override
  String get roleAccounting => 'المحاسبة';

  @override
  String get roleProcurement => 'المشتريات';

  @override
  String get roleUnknown => 'دور غير معروف';

  @override
  String get updateAppForRole =>
      'حسابك يستخدم دورًا لا يعرفه هذا الإصدار من التطبيق. يرجى تحديث التطبيق (Google Play / TestFlight) أو إعادة تحميل صفحة الويب.';

  @override
  String get backOfficeHomeBody => 'سيظهر هنا حضورك وطلبات إجازاتك.';

  @override
  String get hrArea => 'الموارد البشرية';

  @override
  String get myLeave => 'إجازاتي';

  @override
  String get myLeaveHint => 'الأرصدة والطلبات';

  @override
  String get myRequests => 'طلباتي';

  @override
  String get myReportedAbsences => 'الغيابات المبلَّغ عنها';

  @override
  String get openAbsence => 'فتح الغياب';

  @override
  String get newLeaveRequest => 'طلب جديد';

  @override
  String get noLeaveRequests => 'لا توجد طلبات';

  @override
  String get leaveRequests => 'الطلبات';

  @override
  String get leaveBalances => 'الأرصدة';

  @override
  String get leaveTypesAndHolidays => 'أنواع الإجازات والعطل';

  @override
  String leaveBalanceYear(int year) {
    return 'رصيد الإجازات $year';
  }

  @override
  String leavePendingDays(String days) {
    return '$days يوم بانتظار الموافقة';
  }

  @override
  String leaveRemainingOf(String left, String total) {
    return 'متبقي $left من $total';
  }

  @override
  String leaveDaysCount(String days) {
    return '$days يوم';
  }

  @override
  String leaveLeftAfter(String days) {
    return 'يتبقى $days بعد هذا الطلب';
  }

  @override
  String get leaveOverBalance =>
      'هذا أكثر من الأيام المتبقية. الموارد البشرية تقرر ما إذا كان مسموحًا.';

  @override
  String waitingFor(String who) {
    return 'بانتظار $who';
  }

  @override
  String get waitingForMe => 'بانتظاري';

  @override
  String get pendingStatus => 'قيد الانتظار';

  @override
  String get leaveApprovedStatus => 'موافق عليه';

  @override
  String get leaveCancelledStatus => 'ملغى';

  @override
  String leaveWaitingForYou(int count) {
    return 'طلبات بانتظار موافقتك ($count)';
  }

  @override
  String get requestType => 'النوع';

  @override
  String get pickLeaveDates => 'اختر التواريخ';

  @override
  String get halfDay => 'نصف يوم';

  @override
  String get countsCalendarDays => 'تُحسب كل الأيام';

  @override
  String get countsWorkDays => 'تُحسب أيام العمل فقط';

  @override
  String get leaveReasonOptional => 'السبب (اختياري)';

  @override
  String get leaveRequestDetails => 'ما الذي تحتاجه؟';

  @override
  String get leaveReasonRequired => 'اكتب ما تحتاجه';

  @override
  String leaveDocumentRequired(String document) {
    return 'مطلوب: $document';
  }

  @override
  String get approvalOrder => 'ترتيب الموافقات';

  @override
  String get noApproverYet =>
      'لا يوجد من يوافق على هذا الطلب بعد. اطلب من المدير العام إضافة مستخدم للموارد البشرية.';

  @override
  String get leaveAcrossYears =>
      'لا يمكن أن يتجاوز الطلب نهاية السنة. أرسل طلبًا لكل سنة.';

  @override
  String get leaveNoWorkDays => 'لا توجد أيام عمل في هذه التواريخ.';

  @override
  String get sendRequest => 'إرسال الطلب';

  @override
  String get leaveRequestSent => 'تم إرسال الطلب';

  @override
  String get approveRequest => 'الموافقة على الطلب';

  @override
  String get rejectRequest => 'رفض الطلب';

  @override
  String get rejectReason => 'السبب';

  @override
  String get cancelRequest => 'إلغاء الطلب';

  @override
  String get leaveAlreadyDecided => 'تم اتخاذ قرار في هذه الخطوة مسبقًا.';

  @override
  String get leaveTypesHint =>
      'القيم المبدئية حسب نظام العمل السعودي – يرجى من الموارد البشرية مراجعتها. اضغط على النوع لتعديله.';

  @override
  String get noYearlyLimit => 'بدون حد سنوي';

  @override
  String daysPerYear(int days) {
    return '$days يوم في السنة';
  }

  @override
  String get unpaid => 'بدون راتب';

  @override
  String get otherRequest => 'طلب (بدون أيام)';

  @override
  String needsDocumentNamed(String document) {
    return 'يتطلب: $document';
  }

  @override
  String get addLeaveType => 'إضافة نوع';

  @override
  String get editLeaveType => 'تعديل النوع';

  @override
  String get nameEnglish => 'الاسم (إنجليزي)';

  @override
  String get nameArabic => 'الاسم (عربي)';

  @override
  String get isLeaveType => 'إجازة (لها تواريخ)';

  @override
  String get isLeaveTypeHint => 'أوقفه لطلبات مثل تعريف بالراتب';

  @override
  String get daysPerYearLabel => 'أيام في السنة';

  @override
  String get daysPerYearHelper => 'فارغ = بدون حد';

  @override
  String get paidLeave => 'مدفوعة الأجر';

  @override
  String get needsDocument => 'يتطلب مستندًا';

  @override
  String get documentNameEnglish => 'المستند (إنجليزي)';

  @override
  String get documentNameArabic => 'المستند (عربي)';

  @override
  String get publicHolidays => 'العطل الرسمية';

  @override
  String get publicHolidaysHint => 'لا تُحسب هذه الأيام من الإجازة.';

  @override
  String get addHoliday => 'إضافة عطلة';

  @override
  String get tapTypeToEdit =>
      'اضغط على النوع لتحديد أيام هذا الموظف أو إضافة تعديل.';

  @override
  String get daysThisYear => 'أيام هذه السنة لهذا الموظف';

  @override
  String daysThisYearHelper(int days) {
    return 'فارغ = $days يوم حسب النوع';
  }

  @override
  String get adjustDays => 'إضافة أو خصم أيام';

  @override
  String get adjustDaysHelper => 'مثال: 5 مرحّلة، أو -2';

  @override
  String get adjustNote => 'ملاحظة';

  @override
  String get adjustments => 'التعديلات';

  @override
  String notifLeaveRequested(String owner) {
    return 'طلب من $owner – بانتظار موافقتك';
  }

  @override
  String notifLeaveApproved(String name) {
    return 'وافق $name على طلبك';
  }

  @override
  String notifLeaveStepApproved(String name) {
    return 'وافق $name على طلبك – بانتظار الموافقة النهائية';
  }

  @override
  String notifLeaveReminder(String owner, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days يوم',
      few: '$days أيام',
      two: 'يومين',
      one: 'يوم واحد',
    );
    return 'تذكير: طلب $owner بانتظار موافقتك منذ $_temp0';
  }

  @override
  String notifLeaveUpdateSent(String owner) {
    return 'طلب إجازة جديد من $owner – للعلم';
  }

  @override
  String notifLeaveUpdateStepApproved(String name, String owner) {
    return 'وافق $name على طلب $owner – بانتظار الموافقة النهائية';
  }

  @override
  String notifLeaveUpdateApproved(String name, String owner) {
    return 'أعطى $name الموافقة النهائية على طلب $owner';
  }

  @override
  String notifLeaveUpdateRejected(String name, String owner) {
    return 'رفض $name طلب $owner';
  }

  @override
  String notifLeaveUpdateCancelled(String owner) {
    return 'أُلغي طلب $owner';
  }

  @override
  String notifLeaveRejected(String name) {
    return 'رفض $name طلبك';
  }

  @override
  String get addLocation => 'إضافة موقع';

  @override
  String get editLocation => 'تعديل الموقع';

  @override
  String get locationType => 'التصنيف';

  @override
  String get noLocationType => 'بدون تصنيف';

  @override
  String get mainLocationType => 'تصنيف الموقع الرئيسي';

  @override
  String get moreLocationsOnClientPage =>
      'أضف مواقع أخرى (مصنع، معرض، …) من صفحة العميل';

  @override
  String get mainLocation => 'رئيسي';

  @override
  String get makeMainLocation => 'جعله الموقع الرئيسي';

  @override
  String locationNumber(int n) {
    return 'الموقع $n';
  }

  @override
  String deleteLocationTitle(String name) {
    return 'حذف \"$name\"؟';
  }

  @override
  String get visitLocation => 'موقع الزيارة';

  @override
  String get nearestLocation => 'الأقرب';

  @override
  String get locationTypes => 'أنواع المواقع';

  @override
  String get locationTypesHelp =>
      'تصنيفات مواقع العميل، مثل مكتب ومصنع ومعرض. حذف تصنيف يترك مواقعه بدون تصنيف.';

  @override
  String get otherLocations => 'مواقع أخرى';

  @override
  String get saveClientFirstForLocations =>
      'احفظ العميل أولاً، ثم أضف مواقع أخرى هنا.';

  @override
  String get setMainLocationFirst =>
      'حدد الموقع الرئيسي واحفظه أولاً، ثم أضف مواقع أخرى.';

  @override
  String visitsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count زيارة',
      few: '$count زيارات',
      two: 'زيارتان',
      one: 'زيارة واحدة',
      zero: 'لا زيارات',
    );
    return '$_temp0';
  }

  @override
  String callsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مكالمة',
      few: '$count مكالمات',
      two: 'مكالمتان',
      one: 'مكالمة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get deleteClient => 'حذف العميل';

  @override
  String deleteClientTitle(String name) {
    return 'حذف $name؟';
  }

  @override
  String get deleteClientBody =>
      'سيتم حذف العميل وعناصر الخطط والصور والملفات الخاصة به. لا يمكن التراجع عن ذلك.';

  @override
  String deleteClientWithVisits(int count) {
    return 'لدى هذا العميل $count زيارة. تبقى الزيارات في قائمة الزيارات والتقارير، ويُحذف العميل وعناصر الخطط والصور والملفات الخاصة به. لا يمكن التراجع عن ذلك.\n\nأدخل كلمة المرور للتأكيد.';
  }

  @override
  String get yourPassword => 'كلمة المرور الخاصة بك';

  @override
  String get wrongPassword => 'كلمة المرور غير صحيحة';

  @override
  String clientDeleted(String name) {
    return 'تم حذف $name';
  }

  @override
  String get documents => 'المستندات';

  @override
  String get docCr => 'السجل التجاري';

  @override
  String get docVat => 'شهادة ضريبة القيمة المضافة';

  @override
  String get docNationalAddress => 'العنوان الوطني';

  @override
  String get docsHelp =>
      'ارفع ملف PDF من المنصة (الأفضل) أو صورة واضحة. يقرأ التطبيق الأرقام والعنوان ويعرض تعبئة الحقول.';

  @override
  String get docNotAdded => 'غير مضاف';

  @override
  String docWillUpload(String name) {
    return '$name – يُرفع عند الحفظ';
  }

  @override
  String get upload => 'رفع';

  @override
  String get replace => 'استبدال';

  @override
  String get docUnreadable =>
      'تم إرفاق المستند، لكن تعذّرت قراءة أي نص منه. عبّئ الحقول يدويًا.';

  @override
  String get docPhotoOnWeb =>
      'تم إرفاق المستند. تُقرأ الصور في تطبيق الجوال فقط؛ على الويب ارفع ملف PDF لتعبئة الحقول.';

  @override
  String get docNothingFound =>
      'تم إرفاق المستند، لكن لم يُعثر فيه على رقم سجل أو رقم ضريبي أو عنوان.';

  @override
  String docFoundTitle(String document) {
    return 'ما تم العثور عليه في $document';
  }

  @override
  String get docFoundHelp =>
      'تحقق من القيم قبل تعبئتها. الحقول المحددة تستبدل ما في النموذج.';

  @override
  String docCurrentValue(String value) {
    return 'الحالي: $value';
  }

  @override
  String get docFill => 'تعبئة';

  @override
  String get clientStatus => 'حالة العميل';

  @override
  String get clientStatusActive => 'نشط';

  @override
  String get clientStatusClosed => 'مغلق';

  @override
  String get clientStatusNotWorking => 'لا يتعامل معنا';

  @override
  String get changeClientStatus => 'تغيير حالة العميل';

  @override
  String get clientStatusReason => 'السبب (اختياري)';

  @override
  String get clientStatusNeedsApproval =>
      'سيوافق مدير الحسابات أو مدير المبيعات أو المدير العام على التغيير.';

  @override
  String get sendForApproval => 'إرسال للموافقة';

  @override
  String get clientStatusChanged => 'تم تغيير حالة العميل';

  @override
  String get clientStatusRequestSent => 'تم الإرسال للموافقة';

  @override
  String get clientStatusRequestCancelled => 'تم إلغاء الطلب';

  @override
  String get clientStatusApproved => 'تمت الموافقة';

  @override
  String get clientStatusRejected => 'تم الرفض';

  @override
  String clientStatusSince(String status, String date) {
    return '$status منذ $date';
  }

  @override
  String clientStatusWaiting(String status) {
    return 'بانتظار الموافقة: $status';
  }

  @override
  String clientStatusAsked(String name, String status) {
    return 'طلب $name تحويل هذا العميل إلى $status';
  }

  @override
  String clientStatusRejectedEntry(String status) {
    return '$status – مرفوض';
  }

  @override
  String clientStatusRequestedBy(String name) {
    return 'بطلب من $name';
  }

  @override
  String clientStatusDecidedBy(String name) {
    return 'بواسطة $name';
  }

  @override
  String get clientStatusHistory => 'سجل الحالة';

  @override
  String get clientStatusRequests => 'طلبات تغيير الحالة';

  @override
  String get clientStatusFilterHelp =>
      'العملاء المغلقون ومن لا يتعاملون معنا يظهرون فقط عند تحديدهم هنا.';

  @override
  String notifClientStatusRequested(String name, String client, String status) {
    return 'طلب $name تحويل $client إلى $status – بانتظار موافقتك';
  }

  @override
  String notifClientStatusApproved(String name, String client, String status) {
    return 'وافق $name: $client أصبح $status';
  }

  @override
  String notifClientStatusRejected(String name, String client, String status) {
    return 'رفض $name تحويل $client إلى $status';
  }

  @override
  String get transferredClients => 'العملاء المنقولون';

  @override
  String get transfersHelp =>
      'العملاء الذين نُقلوا من مندوب إلى آخر، وهل زارهم المندوب الجديد أو اتصل بهم منذ ذلك.';

  @override
  String lastNDays(int n) {
    return 'آخر $n يوم';
  }

  @override
  String get transfersNotVisitedOnly => 'لم تتم زيارتهم بعد';

  @override
  String transfersSummary(int total, int visited, int waiting) {
    return '$total منقول · $visited تمت زيارتهم · $waiting لم تتم بعد';
  }

  @override
  String get transfersNone => 'لم يُنقل أي عميل في هذه الفترة.';

  @override
  String transferMovedBy(String name, String date) {
    return 'نقله $name · $date';
  }

  @override
  String transferVisitedAfter(String date, int days) {
    return 'تمت الزيارة $date · بعد $days يوم من النقل';
  }

  @override
  String transferCalledAfter(String date, int days) {
    return 'تم الاتصال $date · بعد $days يوم من النقل';
  }

  @override
  String transferNotVisited(int days) {
    return 'لم تتم الزيارة · $days يوم منذ النقل';
  }

  @override
  String get transferMovedAgain => 'نُقل مرة أخرى لاحقاً';

  @override
  String get newSalesperson => 'المندوب الجديد';

  @override
  String get movedBy => 'نقلها';

  @override
  String movedByName(String name) {
    return 'نقلها: $name';
  }

  @override
  String get motionDriving => 'يقود';

  @override
  String get motionWalking => 'يمشي';

  @override
  String get motionStopped => 'متوقف';

  @override
  String motionIdleFor(String time) {
    return 'متوقف منذ $time';
  }

  @override
  String get appVersion => 'إصدار التطبيق';

  @override
  String get newerVersionAvailable => 'يتوفر إصدار أحدث';

  @override
  String get updateApp => 'تحديث';

  @override
  String latestAppVersion(String version) {
    return 'أحدث إصدار: $version';
  }

  @override
  String get everyoneUpToDate => 'جميع الجوالات على أحدث إصدار';

  @override
  String peopleOnOlderVersion(int n) {
    return '$n على إصدار أقدم';
  }

  @override
  String remindAll(int n) {
    return 'تذكير ($n)';
  }

  @override
  String get remindToUpdate => 'تذكير بالتحديث';

  @override
  String remindedWait(int seconds) {
    return 'تم التذكير – انتظر $seconds ث';
  }

  @override
  String get noAppVersion => 'لم يُبلَّغ عن إصدار التطبيق بعد';

  @override
  String updateRemindersSent(int n) {
    return 'تم إرسال التذكير إلى $n';
  }

  @override
  String notifUpdateReminder(String name) {
    return 'يطلب $name تحديث تطبيق WPC CRM إلى أحدث إصدار – اضغط للتحديث';
  }

  @override
  String get linkedClients => 'العملاء المرتبطون';

  @override
  String get mainCompany => 'الشركة الرئيسية';

  @override
  String get branch => 'فرع';

  @override
  String get linkToMainCompany => 'ربط بشركة رئيسية';

  @override
  String get addBranch => 'إضافة فرع';

  @override
  String get unlinkClient => 'إلغاء الربط';

  @override
  String moveBranchConfirm(String branch, String from, String to) {
    return '$branch فرع من $from. نقله ليصبح تحت $to؟';
  }

  @override
  String get noLinkedClients =>
      'لا يوجد عملاء مرتبطون. اربط فرعاً من صفحة العميل.';

  @override
  String branchCount(int n) {
    return '$n فرع';
  }

  @override
  String get addCompany => 'إضافة شركة';

  @override
  String get addWorkSite => 'إضافة موقع عمل';

  @override
  String get allow => 'سماح';

  @override
  String get allowAlwaysForAttendance =>
      'اسمح بالموقع \"دائماً\" ليتم تسجيل حضورك تلقائياً عند وصولك';

  @override
  String get atTheSite => 'في موقع العمل';

  @override
  String get attendance => 'الحضور';

  @override
  String get autoCheckInHelp =>
      'يُسجَّل حضورك تلقائياً عند وصولك إلى موقع العمل.';

  @override
  String get checkIn => 'تسجيل حضور';

  @override
  String get checkInAgain => 'تسجيل حضور مرة أخرى';

  @override
  String get checkOut => 'تسجيل انصراف';

  @override
  String get checkOutAuto => 'أُغلق تلقائياً (لم يُرصد خروج)';

  @override
  String get checkOutConfirm => 'تسجيل الانصراف الآن؟ ينتهي يومك في هذا الوقت.';

  @override
  String get checkOutEndOfDay => 'نهاية يوم العمل';

  @override
  String get checkOutLeft => 'غادر الموقع';

  @override
  String get checkOutLeftEarly => 'غادر مبكراً';

  @override
  String get checkOutManual => 'انصراف يدوي';

  @override
  String get companies => 'الشركات';

  @override
  String get company => 'الشركة';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get editWorkSite => 'تعديل موقع العمل';

  @override
  String get noCompanies =>
      'لا توجد شركات بعد. أضف الشركات التي يمكن اختيارها عند التسجيل.';

  @override
  String get noOneAssignedToSites =>
      'لم يُعيَّن أحد لموقع عمل بعد. عيّن الأشخاص من المزيد ← مواقع العمل أو من صفحة المستخدم.';

  @override
  String get noWorkSiteAssigned => 'لم يتم تعيينك لموقع عمل.';

  @override
  String get noWorkSites => 'لا توجد مواقع عمل بعد.';

  @override
  String get notCheckedIn => 'لم يسجّل حضوراً';

  @override
  String get overtimeAllowed => 'العمل الإضافي مسموح';

  @override
  String get overtimeMax => 'أقصى عمل إضافي في اليوم';

  @override
  String get overtimeMaxHelp =>
      'ما يزيد على ذلك لا يُحتسب (يُسجَّل كوقت بقاء بعد الدوام). الافتراضي: 3 ساعات.';

  @override
  String hoursCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ساعة',
      few: '$n ساعات',
      two: 'ساعتان',
      one: 'ساعة واحدة',
    );
    return '$_temp0';
  }

  @override
  String notifOvertimeStarted(String name, String site, String time) {
    return '$name ما زال في $site بعد نهاية الدوام ($time) – يُحتسب العمل الإضافي';
  }

  @override
  String notifOvertimeStartedSelf(String site, String time) {
    return 'انتهى دوامك الساعة $time وما زلت في $site – يُحتسب العمل الإضافي. اضغط «تسجيل انصراف» عند المغادرة.';
  }

  @override
  String get overtimeAllowedHelp =>
      'يُحتسب العمل الإضافي بعد بدئه: يُسأل موظفو الموقع بعد 10 دقائق من نهاية الدوام، ويبدأ تلقائياً للسائقين الذين ما زالوا في الطريق. يعتمده المدير لاحقاً.';

  @override
  String get attendanceRequired => 'الحضور مطلوب';

  @override
  String get attendanceRequiredHelp =>
      'يسجّل الحضور والانصراف في مواقع العمل. عند الإيقاف: لا يُسجَّل الحضور (عادةً فريق المبيعات).';

  @override
  String get position => 'المسمى الوظيفي';

  @override
  String get positionHint => 'مثال: محاسب، سائق، مهندس موقع';

  @override
  String get radiusHelp =>
      'المسافة التي تُعد \"في الموقع\". تحتاج الجوالات 100 م على الأقل لرصد الوصول والمغادرة بدقة.';

  @override
  String get registerEmailInUse =>
      'هذا البريد لديه حساب بالفعل. سجّل الدخول أو استخدم \"نسيت كلمة المرور؟\".';

  @override
  String get registerHelp =>
      'للأشخاص الذين ليس لديهم حساب في الشركة. بعد التسجيل يوافق مدير المبيعات أو المدير العام على حسابك.';

  @override
  String get registrationPendingBanner => 'حساب مسجّل – بانتظار الموافقة';

  @override
  String get registrationPendingHelp =>
      'راجع البيانات واختر الدور والشركة ومواقع العمل ثم وافق.';

  @override
  String get registrationRejected => 'تم رفض التسجيل';

  @override
  String get registrationRejectedBody =>
      'لم تتم الموافقة على تسجيلك. تواصل مع مديرك إذا كان ذلك خطأ.';

  @override
  String get registrationRejectedShort => 'غير موافق عليه';

  @override
  String get registrationRejectedTitle => 'لم تتم الموافقة على التسجيل';

  @override
  String get renameCompany => 'إعادة تسمية الشركة';

  @override
  String get roleDriver => 'سائق';

  @override
  String get roleEngineer => 'مهندس';

  @override
  String get roleWorker => 'عامل';

  @override
  String get waitingForApprovalTitle => 'بانتظار الموافقة';

  @override
  String get workSiteNameHint => 'مثال: المكتب الرئيسي، المستودع';

  @override
  String get workSiteNeedsNameAndPlace =>
      'أدخل اسم موقع العمل واختر مكانه على الخريطة.';

  @override
  String get workSiteNoPlace => 'لم يُحدَّد المكان بعد';

  @override
  String get workSites => 'مواقع العمل';

  @override
  String attendanceAbsent(int n) {
    return 'لم يحضر: $n';
  }

  @override
  String attendanceIn(int n) {
    return 'حاضر: $n';
  }

  @override
  String attendanceOut(int n) {
    return 'انصرف: $n';
  }

  @override
  String checkedInAt(String site) {
    return 'تم تسجيل الحضور في $site';
  }

  @override
  String checkedInSince(String time, String site) {
    return 'حضور الساعة $time · $site';
  }

  @override
  String checkedOutAt(String time) {
    return 'انصراف الساعة $time';
  }

  @override
  String deleteWorkSiteConfirm(String name) {
    return 'حذف $name؟ سيُلغى تعيين الأشخاص المرتبطين به.';
  }

  @override
  String inSince(String time) {
    return 'حاضر منذ $time';
  }

  @override
  String leftSiteAt(String time) {
    return 'غادر الموقع الساعة $time';
  }

  @override
  String notAtWorkSite(String distance) {
    return 'لست في موقع العمل (على بعد $distance).';
  }

  @override
  String notifRegistrationRequested(String name) {
    return 'سجّل $name حساباً – بانتظار موافقتك';
  }

  @override
  String overtimeTime(String time) {
    return 'إضافي $time';
  }

  @override
  String peopleAtSite(int n) {
    return 'العاملون هنا ($n)';
  }

  @override
  String peopleCount(int n) {
    return '$n شخص';
  }

  @override
  String radiusMeters(int m) {
    return 'نصف القطر $m م';
  }

  @override
  String rejectRegistrationConfirm(String name) {
    return 'رفض تسجيل $name؟ لن يتمكن من استخدام التطبيق.';
  }

  @override
  String waitingForApprovalBody(String name) {
    return 'شكراً $name. تم إنشاء حسابك وسيوافق عليه مدير المبيعات أو المدير العام، وبعدها يمكنك استخدام التطبيق.';
  }

  @override
  String workedTime(String time) {
    return 'عمل $time';
  }

  @override
  String get positions => 'المسميات الوظيفية';

  @override
  String get positionsHelp =>
      'المسميات الوظيفية التي يختارها الأشخاص عند التسجيل أو التي تحددها في صفحة المستخدم.';

  @override
  String get addPosition => 'إضافة مسمى';

  @override
  String deletePositionBody(int count) {
    return 'لدى $count شخص هذا المسمى وسيظهر كمحذوف. لا يمكن التراجع عن ذلك.';
  }

  @override
  String get moreSectionSales => 'المبيعات الميدانية';

  @override
  String get moreSectionPeople => 'الموظفون والحضور';

  @override
  String get moreSectionSettings => 'الإعدادات';

  @override
  String get searchUsers => 'ابحث بالاسم أو البريد أو الهاتف أو المسمى';

  @override
  String get olderAppVersion => 'تطبيق قديم';

  @override
  String usersShown(int shown, int total) {
    return '$shown من $total مستخدم';
  }

  @override
  String get noUsersMatch => 'لا يوجد مستخدمون مطابقون للبحث أو الفلاتر.';

  @override
  String get dayMissed => 'غياب – لا يوجد تسجيل حضور';

  @override
  String get dayOnLeave => 'في إجازة';

  @override
  String get dayOff => 'يوم عطلة';

  @override
  String daysAttended(int n) {
    return 'حضور $n';
  }

  @override
  String daysMissed(int n) {
    return 'غياب $n';
  }

  @override
  String get leaveLegend => 'إجازة';

  @override
  String monthHours(String time) {
    return '$time هذا الشهر';
  }

  @override
  String checkedInFor(String time) {
    return '$time حتى الآن';
  }

  @override
  String get noWorkSiteYet =>
      'لم يتم تعيينك في موقع عمل بعد. اطلب من مديرك إضافتك.';

  @override
  String sendGap(String from, String to) {
    return 'لم يُرسل موقعك من $from إلى $to اليوم – أوقف الجوال التطبيق مؤقتاً. راجع الإعدادات أدناه.';
  }

  @override
  String get issueBackgroundRestricted =>
      'استخدام البطارية لتطبيق WPC CRM مضبوط على \"مقيّد\": اضبطه على \"غير مقيّد\"';

  @override
  String get issueAppSleeping =>
      'وضع أندرويد تطبيق WPC CRM في وضع السكون – اسمح له بالعمل في الخلفية';

  @override
  String get phoneSetupTitle => 'إعداد إضافي على هذا الجوال';

  @override
  String get phoneSetupXiaomi =>
      'تقوم أجهزة Xiaomi / Redmi / POCO بإيقاف التطبيقات تلقائياً. فعّل التشغيل التلقائي (Autostart) لتطبيق WPC CRM واضبط توفير البطارية على \"بلا قيود\".';

  @override
  String get phoneSetupSamsung =>
      'تضع سامسونج التطبيقات في وضع السكون. من الإعدادات ← البطارية ← حدود الاستخدام في الخلفية، أزل WPC CRM من \"التطبيقات الخاملة\" و\"التطبيقات الخاملة بعمق\" وأضفه إلى \"التطبيقات التي لا تخمل أبداً\".';

  @override
  String get phoneSetupHuawei =>
      'توقف أجهزة Huawei / Honor التطبيقات في الخلفية. من الإعدادات ← البطارية ← تشغيل التطبيقات، اضبط WPC CRM على الإدارة اليدوية وفعّل التشغيل التلقائي والتشغيل الثانوي والتشغيل في الخلفية.';

  @override
  String get phoneSetupOppo =>
      'توقف أجهزة Oppo / Realme التطبيقات في الخلفية. اسمح بالتشغيل التلقائي لتطبيق WPC CRM، ومن إعدادات البطارية اسمح بالنشاط في الخلفية.';

  @override
  String get phoneSetupVivo =>
      'توقف أجهزة Vivo التطبيقات في الخلفية. اسمح بالتشغيل التلقائي و\"استهلاك طاقة عالٍ في الخلفية\" لتطبيق WPC CRM.';

  @override
  String get phoneSetupOneplus =>
      'توقف أجهزة OnePlus التطبيقات في الخلفية. اضبط تحسين البطارية لتطبيق WPC CRM على \"عدم التحسين\" واسمح بالتشغيل التلقائي.';

  @override
  String get openSettings => 'فتح الإعدادات';

  @override
  String get phoneSetupDone => 'تم الإعداد';

  @override
  String get pickWorkDays => 'اختر يوم عمل واحداً على الأقل';

  @override
  String get ownWorkSchedule => 'جدول عمل خاص';

  @override
  String get ownWorkScheduleHelp =>
      'يُحتسب الحضور والتأخير ونهاية اليوم حسب هذه الأيام والساعات.';

  @override
  String companyWorkHoursNote(String hours) {
    return 'عند الإيقاف: ساعات عمل الشركة ($hours)';
  }

  @override
  String stayedAfterTime(String time) {
    return 'بقي بعد الدوام $time (غير محتسب)';
  }

  @override
  String lateBy(String time) {
    return 'متأخر $time';
  }

  @override
  String lateDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n أيام تأخير',
      one: 'يوم تأخير واحد',
    );
    return '$_temp0';
  }

  @override
  String notifCheckedIn(String name, String time) {
    return 'سجّل $name حضوره الساعة $time';
  }

  @override
  String notifCheckedInSelf(String time) {
    return 'تم تسجيل حضورك الساعة $time';
  }

  @override
  String notifMinutesLate(int n) {
    return 'متأخر $n دقيقة';
  }

  @override
  String notifAttendanceLate(String time) {
    return 'لم تسجّل حضورك بعد – بدأ يوم عملك الساعة $time. يرجى الحضور إلى العمل قريباً.';
  }

  @override
  String get attendanceReport => 'التقرير الشهري';

  @override
  String get attendanceReportEmpty =>
      'لا يوجد موظفون يتطلبون الحضور بعد. فعّل \"الحضور مطلوب\" واختر موقع عمل في نموذج المستخدم.';

  @override
  String get reportEmployee => 'الموظف';

  @override
  String get reportSchedule => 'الجدول';

  @override
  String get reportWorkDays => 'أيام العمل';

  @override
  String get reportMissed => 'غياب';

  @override
  String get reportLateDays => 'أيام التأخير';

  @override
  String get reportLateHours => 'التأخير (ساعات)';

  @override
  String get reportLateMinutes => 'التأخير (دقائق)';

  @override
  String get reportWorkedHours => 'ساعات العمل';

  @override
  String get reportOvertimeApprovedHours => 'العمل الإضافي المعتمد (ساعات)';

  @override
  String get reportOvertimeHours => 'العمل الإضافي (ساعات)';

  @override
  String get reportStayedAfterHours =>
      'البقاء بعد الدوام بدون عمل إضافي (ساعات)';

  @override
  String get reportDate => 'التاريخ';

  @override
  String get reportStatus => 'الحالة';

  @override
  String get reportSite => 'موقع العمل';

  @override
  String get reportCheckOutType => 'طريقة انتهاء اليوم';

  @override
  String get dayAttended => 'حاضر';

  @override
  String reportSummaryLine(int attended, int workDays, int missed, int leave) {
    return 'حضر $attended من $workDays · غياب $missed · إجازة $leave';
  }

  @override
  String reportLateLine(int days, String time) {
    return 'تأخر $days مرة ($time)';
  }

  @override
  String reportStayedLine(String time) {
    return 'بقي بعد الدوام $time';
  }

  @override
  String get noClientsFound => 'لا يوجد عملاء مطابقون';

  @override
  String get searchContact => 'جهة الاتصال';

  @override
  String get searchOtherName => 'اسم آخر';

  @override
  String get salesTeam => 'فريق المبيعات';

  @override
  String get drivers => 'السائقون';

  @override
  String salesTeamCount(int n) {
    return 'فريق المبيعات ($n)';
  }

  @override
  String driversCount(int n) {
    return 'السائقون ($n)';
  }

  @override
  String get searchClientsHint =>
      'ابحث بالاسم، جهة الاتصال، الهاتف، الرقم الضريبي، السجل التجاري، المندوب';

  @override
  String searchResultsOnMap(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n عملاء',
      one: 'عميل واحد',
    );
    return '$_temp0';
  }

  @override
  String get noDriversYet =>
      'لا يوجد سائقون بعد. امنح مستخدماً دور السائق في صفحة المستخدمين، وسيظهر هنا بعد تثبيت أحدث إصدار من التطبيق على هاتفه.';

  @override
  String minutesShort(int n) {
    return '$n د';
  }

  @override
  String kmPerHour(int n) {
    return '$n كم/س';
  }

  @override
  String get reportBenchmarkDefault =>
      'معيار الفريق (قيم ثابتة حتى تتوفر أيام كافية من بيانات الموقع)';

  @override
  String reportBenchmarkTitle(int n) {
    return 'معيار الفريق · الوسيط لـ $n مندوبين';
  }

  @override
  String get reportBenchVisit => 'مدة الزيارة';

  @override
  String get reportBenchSpeed => 'سرعة القيادة';

  @override
  String get reportBenchRoad => 'الطرق مقابل الخط المستقيم';

  @override
  String reportBenchExample(String time) {
    return '10 زيارات بينها 30 كم (خط مستقيم) ≈ $time';
  }

  @override
  String get reportBenchPartly =>
      'بعض القيم ما زالت ثابتة (30 دقيقة للزيارة، 40 كم/س، الطرق 1.4×) حتى يتوفر لمندوبين اثنين على الأقل يومان من بيانات الموقع.';

  @override
  String get reportTimeSplit => 'أين ذهب يوم العمل';

  @override
  String get deliveries => 'التسليمات';

  @override
  String get deliveryStopsNote =>
      'توقفات مدتها 5 دقائق أو أكثر على بعد 200 م من موقع عميل. الأوقات من GPS السائق: من الوصول إلى المغادرة.';

  @override
  String deliveryFromPin(int meters) {
    return 'على بعد $meters م من الدبوس';
  }

  @override
  String get noDeliveriesFound =>
      'لم يُعثر على توقفات عند مواقع العملاء في هذا اليوم.';

  @override
  String get deliveryLocationOther => 'موقع آخر';

  @override
  String get timeAtClients => 'عند العملاء';

  @override
  String get timeDriving => 'القيادة';

  @override
  String get timeOffice => 'المكتب';

  @override
  String get timeLunch => 'الغداء';

  @override
  String get timeStopped => 'توقف في مكان آخر';

  @override
  String get timeNoData => 'بدون بيانات موقع';

  @override
  String get reportNoGpsDay => 'بدون موقع – من أوقات التسجيل';

  @override
  String efficiencyDetailNoGps(String needed, String took) {
    return 'المطلوب نحو $needed بوتيرة الفريق، واستغرق $took (بدون بيانات موقع: من أول تسجيل إلى آخر تسجيل مع زيارة واحدة)';
  }

  @override
  String get roleLogisticsManager => 'مدير اللوجستيات';

  @override
  String get roleWarehouseSupervisor => 'مشرف المستودع';

  @override
  String get roleFactoryManager => 'مدير المصنع';

  @override
  String get roleOperator => 'مشغل';

  @override
  String get driversPage => 'السائقون';

  @override
  String get routeHistoryToday => 'سجل المسار';

  @override
  String get checkInNeedsLocation => 'لتسجيل الحضور، فعّل:';

  @override
  String get checkInGpsOff => 'خدمة الموقع (GPS) في الهاتف';

  @override
  String get checkInNoPermission => 'إذن الموقع للتطبيق';

  @override
  String get checkInNotAlways => 'الوصول إلى الموقع \"السماح طوال الوقت\"';

  @override
  String get mapView => 'عرض الخريطة';

  @override
  String get mapViewMap => 'خريطة';

  @override
  String get mapViewSatellite => 'قمر صناعي';

  @override
  String get mapViewHybrid => 'مختلط (قمر صناعي + أسماء)';

  @override
  String get settingsSectionTracking => 'التتبع وساعات العمل';

  @override
  String get settingsSectionClients => 'العملاء والزيارات';

  @override
  String get settingsSectionPeople => 'الموظفون والحضور';

  @override
  String get trackingSchedules => 'جداول التتبع';

  @override
  String trackingSchedulesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أشخاص لديهم جدول خاص',
      one: 'شخص واحد لديه جدول خاص',
      zero: 'الجميع يتبع ساعات عمل الشركة',
    );
    return '$_temp0';
  }

  @override
  String trackingSchedulesHelp(String hours) {
    return 'من تتم مشاركة موقعه مباشرة ومتى. افتراضياً يتبع فريق المبيعات ساعات عمل الشركة ($hours)، ويُتتبع السائقون طوال اليوم ولا يُتتبع باقي الموظفين مباشرة. اضغط على شخص لتفعيل التتبع أو إيقافه له، أو لتحديد أيام وساعات خاصة به.';
  }

  @override
  String get noTrackedPeople => 'لا يوجد أحد يُتتبع بعد.';

  @override
  String get trackingAllDay => 'طوال اليوم، كل يوم';

  @override
  String get trackingAllDayDriver => 'طوال اليوم (سائق)';

  @override
  String get trackingCompanyHours => 'ساعات عمل الشركة';

  @override
  String trackingScheduleOf(String name) {
    return 'ساعات التتبع · $name';
  }

  @override
  String get trackingModeStandard => 'افتراضي';

  @override
  String get trackingModeOwn => 'ساعات خاصة';

  @override
  String get trackingModeAllDay => 'طوال اليوم';

  @override
  String get trackingStandardDriverHelp =>
      'تبقى سيارة الشركة مع السائقين، لذلك يُشارك موقعهم طوال اليوم.';

  @override
  String trackingStandardHelp(String hours) {
    return 'يُشارك الموقع خلال ساعات عمل الشركة: $hours.';
  }

  @override
  String get trackingAllDayHelp =>
      'يُشارك الموقع في جميع الأوقات، حتى في أيام الإجازة. تُرسل تنبيهات التتبع فقط خلال ساعات عمل الشركة.';

  @override
  String get trackingOwnHelp =>
      'يُشارك الموقع في هذه الأيام والساعات فقط، وتتبعها أيضًا تنبيهات التتبع وعدم الاتصال.';

  @override
  String get trackingHours => 'ساعات التتبع';

  @override
  String get settingTrackingInterval => 'فترة إرسال الموقع';

  @override
  String get settingTrackingIntervalHelp =>
      'كم مرة يرسل الهاتف المُتتبع موقعه. فترة أقصر = مسارات أدق واستهلاك أكثر للبطارية.';

  @override
  String get settingOfflineAlert => 'تنبيه عدم الاتصال بعد';

  @override
  String get settingOfflineAlertHelp =>
      'يُبلَّغ مدير الحسابات أو المدراء إذا بقي الهاتف المُتتبع غير متصل هذه المدة خلال وقت العمل.';

  @override
  String get settingVisitRadius => 'حد مسافة تسجيل الزيارة';

  @override
  String get settingVisitRadiusHelp =>
      'تُعلَّم الزيارات المسجلة على مسافة أبعد من هذه عن العميل بأنها بعيدة.';

  @override
  String get settingLateGrace => 'مهلة التأخير في الحضور';

  @override
  String get settingLateGraceHelp =>
      'يُعد تسجيل الحضور في حدود هذه المدة بعد بداية الدوام في الوقت.';

  @override
  String get settingGivenDueSoon => 'تنبيه \"قريب الاستحقاق\" للكتالوجات';

  @override
  String get settingGivenDueSoonHelp =>
      'تظهر الكتالوجات والستاندات \"قريبة الاستحقاق\" قبل هذا العدد من الأيام من موعد الجديد.';

  @override
  String valueSeconds(int count) {
    return '$count ث';
  }

  @override
  String valueMinutes(int count) {
    return '$count د';
  }

  @override
  String valueMeters(int count) {
    return '$count م';
  }

  @override
  String valueDays(int count) {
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
  String settingRange(String min, String max) {
    return 'أدخل قيمة من $min إلى $max';
  }

  @override
  String settingDefault(String value) {
    return 'الافتراضي: $value';
  }

  @override
  String get resetToDefault => 'إعادة إلى الافتراضي';

  @override
  String get deleteUser => 'حذف المستخدم';

  @override
  String get checkInBatteryOptimized =>
      'السماح لتطبيق WPC CRM بالعمل في الخلفية (إيقاف تحسين البطارية)';

  @override
  String get checkInAutostartOff => 'التشغيل التلقائي متوقف لتطبيق WPC CRM';

  @override
  String get allowBackgroundForAttendance =>
      'اسمح للتطبيق بالعمل في الخلفية ليُسجَّل حضورك عند وصولك إلى موقع العمل';

  @override
  String get openAutostart => 'التشغيل التلقائي';

  @override
  String get openBatterySaver => 'توفير البطارية';

  @override
  String get locationDisclosureTitle => 'استخدام الموقع في الخلفية';

  @override
  String get locationDisclosureTracking =>
      'يجمع تطبيق WPC CRM بيانات الموقع لعرض موقعك لمدرائك على خريطة الفريق المباشرة، وحفظ سجل مسارك اليومي، والتأكد من أن زيارات العملاء تتم عند العميل، خلال ساعات عملك، حتى عندما يكون التطبيق مغلقًا أو غير مستخدم.';

  @override
  String get locationDisclosureAttendance =>
      'يجمع تطبيق WPC CRM بيانات الموقع لتسجيل حضورك تلقائيًا عند وصولك إلى موقع العمل وتسجيل مغادرتك له، حتى عندما يكون التطبيق مغلقًا أو غير مستخدم. ولموظفي المكتب يسجّل التطبيق أيضًا موقعك من الساعة 08:00 إلى 18:00 في أيام عملك، لتكون أوقات وصولك وحضورك صحيحة، ولا يظهر على أي خريطة مباشرة.';

  @override
  String get locationDisclosureNext =>
      'يُستخدم موقعك فقط لعملك مع الشركة ولا يُستخدم للإعلانات. في الشاشة التالية اختر \"السماح طوال الوقت\".';

  @override
  String get locationDisclosureNo => 'لا، شكرًا';

  @override
  String get locationDisclosureContinue => 'متابعة';

  @override
  String get addToWhosePlan => 'إضافة إلى خطة من اليوم؟';

  @override
  String personsPlan(String name) {
    return 'خطة $name';
  }

  @override
  String addToPersonsPlanToday(String name) {
    return 'إضافة إلى خطة $name اليوم';
  }

  @override
  String onPersonsPlanToday(String name) {
    return 'في خطة $name اليوم';
  }

  @override
  String addedToPersonsPlan(String name) {
    return 'أُضيف إلى خطة $name لليوم';
  }

  @override
  String get dayView => 'يوم';

  @override
  String get weekView => 'أسبوع';

  @override
  String get monthView => 'شهر';

  @override
  String get clearAllFilters => 'مسح كل الفلاتر';

  @override
  String workedOf(String worked, String scheduled) {
    return '$worked من $scheduled';
  }

  @override
  String get stillIn => 'ما زال في الدوام';

  @override
  String startAt(String time) {
    return 'البداية $time';
  }

  @override
  String get notInYet => 'لم يحضر بعد';

  @override
  String checkedInAtTime(String time) {
    return 'سجّل الحضور $time';
  }

  @override
  String get onSite => 'في الموقع';

  @override
  String get notOnSite => 'خارج الموقع';

  @override
  String get leftTheSite => 'غادر الموقع';

  @override
  String get checkedOutTitle => 'سجّل الانصراف';

  @override
  String get workedSoFar => 'ساعات العمل حتى الآن';

  @override
  String delaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count متأخرًا',
      few: '$count متأخرين',
      two: 'متأخران',
      one: 'متأخر واحد',
      zero: 'التأخير',
    );
    return '$_temp0';
  }

  @override
  String get noDelays => 'لم يتأخر أحد';

  @override
  String get searchByName => 'ابحث بالاسم';

  @override
  String get viewStatus => 'الحالة';

  @override
  String get viewWorkedHours => 'الساعات';

  @override
  String get viewDelays => 'التأخير';

  @override
  String get noOneMatches => 'لا أحد مطابق';

  @override
  String get mrScore => 'النقاط';

  @override
  String get mrHowScored =>
      'النقاط من 100: كل جزء يعطي نقاطه × نسبة تحقيق الهدف، حتى 100%.';

  @override
  String get mrTargetAchieved => 'تحقق الهدف';

  @override
  String get mrTargetMissed => 'لم يتحقق الهدف';

  @override
  String get mrNoTarget => 'لا يوجد هدف';

  @override
  String get mrWorkDays => 'أيام العمل الميداني';

  @override
  String get mrVisitsPerDay => 'زيارات في اليوم';

  @override
  String get mrClientsVisited => 'العملاء الذين تمت زيارتهم';

  @override
  String get mrFirstVisits => 'زيارات أولى';

  @override
  String get mrRevisited => 'زيارات متكررة';

  @override
  String get mrNewClients => 'عملاء جدد';

  @override
  String mrEfficiencyHint(int days) {
    return 'الوقت اللازم للزيارات بوتيرة الفريق ÷ الوقت الفعلي، متوسط $days أيام فيها زيارتان أو أكثر';
  }

  @override
  String get mrDrivingKmColumn => 'كم القيادة يوميًا';

  @override
  String get mrClientType => 'نوع العميل';

  @override
  String get mrClient => 'العميل';

  @override
  String get mrNoVisits => 'لا توجد زيارات في هذه الفترة';

  @override
  String get mrClientTypes => 'أنواع العملاء الذين تمت زيارتهم';

  @override
  String get mrTypesHint => 'عملاء · زيارات';

  @override
  String get mrNoTag => 'بدون نوع';

  @override
  String get mrAverageDay => 'اليوم المتوسط';

  @override
  String mrAverageDayHint(int days) {
    return 'من $days أيام بمسار تحديد الموقع';
  }

  @override
  String get mrNoGps => 'لا توجد مسارات لتحديد الموقع في هذه الفترة';

  @override
  String get mrTimePerClient => 'الوقت عند كل عميل';

  @override
  String get mrAtClientsDay => 'عند العملاء يوميًا';

  @override
  String get mrDrivingDay => 'القيادة يوميًا';

  @override
  String mrDayStartEnd(String start, String end) {
    return '$start – $end';
  }

  @override
  String get mrFirstToLast => 'من أول عميل إلى آخر عميل';

  @override
  String mrKm(String km) {
    return '$km كم';
  }

  @override
  String get mrDistance => 'المسافة المقطوعة';

  @override
  String mrGpsDays(int days) {
    return '$days أيام بنظام GPS';
  }

  @override
  String get transfersShowMap => 'عرض على الخريطة';

  @override
  String get transfersShowList => 'عرض كقائمة';

  @override
  String transfersNoLocation(int count) {
    return '$count من هؤلاء العملاء بلا موقع ولا يظهرون على الخريطة';
  }

  @override
  String get transferLegendVisited => 'تمت زيارته';

  @override
  String get transferLegendCalled => 'تم الاتصال';

  @override
  String get transferLegendWaiting => 'لم تتم زيارته بعد';

  @override
  String get transferLegendLate => 'لم تتم زيارته منذ 14 يومًا أو أكثر';

  @override
  String get transferPinHelp =>
      'الدبابيس: لون المندوب الجديد وأحرفه الأولى؛ والحلقة تبين هل زاره.';

  @override
  String mrFirstVisitList(int count) {
    return 'زيارة لأول مرة ($count)';
  }

  @override
  String mrRevisitedList(int count) {
    return 'زيارة متكررة ($count)';
  }

  @override
  String get mrFirstVisitsHint =>
      'زيارة أولى = لم يزر أحد العميل من قبل في التطبيق. زيارة متكررة = تمت زيارته قبل هذه الفترة، أو زاره زميل في وقت سابق منها.';

  @override
  String mrPoints(String points) {
    return '$points / 100';
  }

  @override
  String get reportPdfTitle => 'تقرير المبيعات';

  @override
  String rankOfTeam(int rank, int count) {
    return 'المرتبة $rank من $count';
  }

  @override
  String get keyNumbers => 'الأرقام الرئيسية';

  @override
  String get scoreBreakdown => 'تفاصيل النقاط';

  @override
  String pdfCreated(String date) {
    return 'أُنشئ في $date';
  }

  @override
  String pdfPage(int page, int pages) {
    return 'صفحة $page من $pages';
  }

  @override
  String get downloadPdfs => 'تنزيل تقارير PDF';

  @override
  String get pdfChoosePeople => 'ملف PDF لكل مندوب';

  @override
  String pdfDownloadCount(int count) {
    return 'تنزيل ($count)';
  }

  @override
  String get pdfOne => 'تقرير PDF';

  @override
  String get mrFirstAndRevisited => 'الزيارات الأولى والمتكررة';

  @override
  String get scoreInfoTitle => 'كيف تُحسب النقاط';

  @override
  String get scoreInfoIntro =>
      'حتى 100 نقطة. كل جزء يعطي نقاطه × المحقق ÷ الهدف، حتى حده الأقصى. الأهداف شهرية وتنخفض مع الفترات الأقصر والعطل والإجازات. النقاط المتساوية تتشارك المرتبة، ومدراء الحسابات مرتبون فيما بينهم بأهدافهم الخاصة.';

  @override
  String get scoreInfoPart => 'الجزء';

  @override
  String get scoreInfoMax => 'الحد الأقصى';

  @override
  String get scoreInfoHow => 'طريقة القياس';

  @override
  String get scoreInfoPoints => 'النقاط';

  @override
  String get scoreInfoExample =>
      'مثال: 216 زيارة ومكالمة مع هدف 240 = 90%، أي 0.9 × 30 = 27 نقطة. تُحدد النقاط والأهداف في إعدادات التطبيق ← النقاط.';

  @override
  String scoreFor(String name, String points) {
    return 'نقاط $name: $points / 100';
  }

  @override
  String get salesExecutivesSection => 'مندوبو المبيعات';

  @override
  String get kamSection => 'مدراء الحسابات الرئيسية';

  @override
  String get kamSectionNote =>
      'مرتبون فيما بينهم بنفس نقاط مندوبي المبيعات (زياراتهم ومكالماتهم ومبيعاتهم الخاصة) وبأهدافهم الخاصة. الزيارات مع فريقهم والفريق (زيارات ومكالمات مندوبيهم) معروضة ولا تدخل في النقاط.';

  @override
  String get kamVisitsWithTeam => 'زيارات مع فريقه';

  @override
  String get kamTeamSize => 'أعضاء الفريق';

  @override
  String get kamTeamVisits => 'زيارات ومكالمات الفريق';

  @override
  String firstAndRevisitedShort(int first, int revisited) {
    return '$first أولى · $revisited متكررة';
  }

  @override
  String onScheduleShort(String value) {
    return 'ضمن الموعد $value';
  }

  @override
  String get moreActions => 'المزيد';

  @override
  String get settingAwayGrace => 'مدة الابتعاد عن الموقع قبل تسجيل الانصراف';

  @override
  String get settingAwayGraceHelp =>
      'من لا يُسمح لهم بمغادرة موقع العمل ويبقون بعيدين أكثر من هذه المدة يُسجَّل انصرافهم وقت مغادرتهم. العودة تسجّل حضورهم من جديد.';

  @override
  String get leaveSiteAllowed => 'مسموح بمغادرة الموقع';

  @override
  String get leaveSiteAllowedHelp =>
      'مغادرة الموقع خلال يوم العمل لا تسجّل الانصراف (عادة فريق المبيعات والسائقون).';

  @override
  String leaveSiteNotAllowedHelp(int minutes) {
    return 'الابتعاد عن الموقع أكثر من $minutes دقيقة ← يُسجَّل الانصراف وقت المغادرة. العودة تسجّل الحضور من جديد، ولا يُحتسب وقت الغياب.';
  }

  @override
  String get checkOutLeftSite => 'غادر الموقع';

  @override
  String get absenceSick => 'مريض';

  @override
  String get absenceTired => 'متعب';

  @override
  String get absenceCantCome => 'لا أستطيع الحضور';

  @override
  String get absencePickReason => 'اختر السبب';

  @override
  String get absenceWriteReason => 'اكتب السبب';

  @override
  String get absenceSent => 'تم الإرسال. تم إبلاغ الموارد البشرية ومديرك.';

  @override
  String get absenceTitle => 'لن أحضر إلى العمل';

  @override
  String get tomorrow => 'غداً';

  @override
  String get absenceReasonField => 'السبب';

  @override
  String get absenceSickHelp =>
      'أرفق تقريرك الطبي (الآن أو لاحقاً). لا تقبل الموارد البشرية اليوم كإجازة مرضية إلا بالتقرير.';

  @override
  String get absenceSend => 'إرسال';

  @override
  String absentToday(String reason) {
    return 'لن أحضر اليوم · $reason';
  }

  @override
  String absentOn(String date, String reason) {
    return 'لن أحضر يوم $date · $reason';
  }

  @override
  String get absenceUndoConfirm => 'هل تريد التراجع عن هذا الغياب؟';

  @override
  String get absenceUndo => 'تراجع';

  @override
  String get sickReportMissing =>
      'لم يُرفق التقرير الطبي بعد – مطلوب لاعتماد الإجازة المرضية';

  @override
  String get attachSickReport => 'إرفاق التقرير الطبي';

  @override
  String get openRequest => 'فتح الطلب';

  @override
  String get absenceButton => 'لن تحضر إلى العمل؟';

  @override
  String dayReportedAbsent(String reason) {
    return 'أبلغ بالغياب: $reason';
  }

  @override
  String daysReportedAbsent(int count) {
    return '$count غياب مُبلّغ عنه';
  }

  @override
  String get reportedAbsent => 'أبلغ بالغياب';

  @override
  String leaveDocumentMissingMine(String document) {
    return 'أرفق $document – لا يمكن اعتماد الطلب بدونه.';
  }

  @override
  String leaveDocumentMissing(String document) {
    return 'بانتظار $document – يمكن اعتماده بعد إرفاقه.';
  }

  @override
  String notifAbsenceReported(String name, String day, String reason) {
    return '$name لن يحضر إلى العمل يوم $day – $reason';
  }

  @override
  String get asSickLeave => 'إجازة مرضية';

  @override
  String get asAnnualLeave => 'إجازة سنوية';

  @override
  String get absenceWaiting => 'بانتظار الموارد البشرية';

  @override
  String absenceAcceptedAs(String leave) {
    return 'مقبول ك$leave';
  }

  @override
  String get absenceRejectedText => 'غير مقبول – يُحتسب يوم غياب';

  @override
  String get absenceWaitingManager => 'بانتظار موافقة المدير';

  @override
  String get absenceWaitingChip => 'بانتظار القرار';

  @override
  String absenceWaitingForManager(String who) {
    return 'بانتظار $who (المدير المباشر)';
  }

  @override
  String get absenceRejectedByManager =>
      'لم يقبله المدير – يُحسب يوم غياب (ويمكن للموارد البشرية تغيير ذلك)';

  @override
  String get absenceManagerDecide => 'موافقتك';

  @override
  String get absenceManagerHelp =>
      'عند الموافقة يُرسل إلى الموارد البشرية لتقرر هل يُحسب إجازة مرضية أم سنوية. وعند الرفض يُحسب يوم غياب، ويمكن للموارد البشرية تغيير ذلك.';

  @override
  String get absenceHrMayChange =>
      'لم يقبله المدير. يمكنك قبوله كإجازة، أو تأكيد الرفض.';

  @override
  String get absenceApproveTitle => 'الموافقة على هذا الغياب؟';

  @override
  String get absenceRejectTitle => 'رفض هذا الغياب؟';

  @override
  String get attachDocument => 'إرفاق مستند';

  @override
  String documentsCount(int count) {
    return '$count مستند';
  }

  @override
  String get rejectAbsence => 'رفض';

  @override
  String acceptAbsenceAs(String leave) {
    return 'قبول ك$leave';
  }

  @override
  String get rejectAbsenceHelp => 'يُحتسب اليوم يوم غياب.';

  @override
  String get acceptAbsenceHelp =>
      'يُحفظ طلب إجازة معتمد لهذا اليوم ويُخصم من رصيده، ويُبلَّغ مديره المباشر.';

  @override
  String get absenceNotFound => 'تم التراجع عن هذا الغياب.';

  @override
  String get sickReportMissingMine =>
      'أرفق تقريرك الطبي – لا يمكن قبول اليوم كإجازة مرضية بدونه.';

  @override
  String get decideAbsence => 'القرار';

  @override
  String get sickNeedsDocument =>
      'الإجازة المرضية تحتاج إلى مستند مرفق (تقرير طبي).';

  @override
  String annualLeaveLeft(String days) {
    return 'المتبقي من الإجازة السنوية: $days يوم';
  }

  @override
  String absencesWaiting(int count) {
    return 'غيابات بانتظار القرار ($count)';
  }

  @override
  String notifAbsenceAccepted(String name, String day, String leave) {
    return 'قبل $name غيابك يوم $day ك$leave';
  }

  @override
  String notifAbsenceRejected(String name, String day) {
    return 'لم يقبل $name غيابك يوم $day – يُحتسب يوم غياب';
  }

  @override
  String notifTeamOnLeave(String name, String dates) {
    return '$name في إجازة: $dates';
  }

  @override
  String get corrected => 'تم التصحيح';

  @override
  String get checkOutInFuture =>
      'وقت الانصراف هذا لم يحن بعد. اتركه فارغًا: يسجّل الهاتف وقت المغادرة.';

  @override
  String overtimeEndUnknown(String time) {
    return 'نهاية العمل الإضافي غير مؤكدة · آخر تواجد $time';
  }

  @override
  String get overtimeEndUnknownHelp =>
      'لم يُسجَّل خروج أو وصول ولم يؤكد الهاتف مكانه بعد ذلك، لذا يتوقف العمل الإضافي عند هذا الوقت. إذا عمل لوقت أطول، صحّح هذا اليوم.';

  @override
  String awayTime(String time) {
    return 'غائب $time (غير محتسب)';
  }

  @override
  String correctedBy(String name) {
    return 'صحّحه $name';
  }

  @override
  String get correctDay => 'تصحيح هذا اليوم';

  @override
  String get removeCorrection => 'إزالة التصحيح';

  @override
  String get openUser => 'فتح المستخدم';

  @override
  String get correctionNoteNeeded => 'اكتب سبب تصحيح اليوم';

  @override
  String correctDayOf(String name) {
    return 'تصحيح يوم $name';
  }

  @override
  String get correctDayHelp =>
      'يحل محل ما سجّله الهاتف. بدون وقت انصراف تبقى أحداث الهاتف اللاحقة محتسبة.';

  @override
  String get checkOutFromPhone => 'من الهاتف';

  @override
  String get add => 'إضافة';

  @override
  String get correctionNote => 'سبب التصحيح';

  @override
  String get identityReason => 'أكّد هويتك لتسجيل الحضور أو الانصراف';

  @override
  String get identityLocked =>
      'محاولات كثيرة – افتح الهاتف برمز PIN ثم حاول مجدداً.';

  @override
  String get absencesTab => 'الغيابات';

  @override
  String get absenceAcceptedFilter => 'مقبولة';

  @override
  String get absenceRejectedFilter => 'غير مقبولة';

  @override
  String get noAbsences => 'لا توجد غيابات هنا.';

  @override
  String transfersWaiting(int count) {
    return 'لم تتم زيارتها بعد ($count)';
  }

  @override
  String transfersArchived(int count) {
    return 'المؤرشفة ($count)';
  }

  @override
  String get transfersAllVisited =>
      'تمت زيارة كل العملاء المنقولين – راجع المؤرشفة.';

  @override
  String get transfersNoneArchived =>
      'لا شيء في الأرشيف بعد. ينتقل العميل إلى هنا بعد أن يزوره البائع الجديد أو يتصل به، أو عند نقله مرة أخرى.';

  @override
  String get deletedUser => 'مستخدم محذوف';

  @override
  String get emailOrUsername => 'البريد الإلكتروني أو اسم المستخدم';

  @override
  String get username => 'اسم المستخدم';

  @override
  String get signInWith => 'يسجّل الدخول باستخدام';

  @override
  String get usernameHelp =>
      'أحرف إنجليزية وأرقام و . _ - (من 3 إلى 30). يسجّل الدخول به دون حاجة إلى بريد إلكتروني.';

  @override
  String get invalidUsername => 'من 3 إلى 30 حرفًا (a–z) أو أرقامًا أو . _ -';

  @override
  String get usernameInUse => 'اسم المستخدم هذا مستخدم بالفعل. اختر اسمًا آخر.';

  @override
  String get setPassword => 'تعيين كلمة المرور';

  @override
  String setPasswordFor(String name) {
    return 'كلمة مرور جديدة لـ $name';
  }

  @override
  String passwordSetFor(String name) {
    return 'تم تغيير كلمة مرور $name. أخبره بكلمة المرور الجديدة.';
  }

  @override
  String get usernameResetByManager =>
      'لا يمكن إرسال رابط إعادة التعيين لحسابات اسم المستخدم. اطلب من مديرك تعيين كلمة مرور جديدة.';

  @override
  String get usernameAccountInfo =>
      'نسيت كلمة المرور؟ اطلب من مديرك تعيين كلمة مرور جديدة.';

  @override
  String get reservedEmail =>
      'لا يمكن استخدام هذا العنوان. أدخل بريدك الإلكتروني.';

  @override
  String get selectRole => 'اختر الدور';

  @override
  String get usernameAvailable => 'متاح';

  @override
  String get usernameTaken => 'مستخدم لحساب آخر';

  @override
  String get isManager => 'مدير';

  @override
  String get isManagerHelp =>
      'يمكن اختياره مديراً مباشراً لموظفين آخرين، مثل مدير الحسابات.';

  @override
  String isManagerByRole(String role) {
    return 'مدير بحكم الدور ($role): يعتمد إجازات فريقه وساعاته الإضافية.';
  }

  @override
  String get directManager => 'المدير المباشر';

  @override
  String directManagerAuto(String names) {
    return 'تلقائي ($names)';
  }

  @override
  String get directManagerHelp =>
      'يوافق على الانصراف المبكر ويُبلَّغ عند إجازة الموظف أو غيابه.';

  @override
  String get askLeaveEarly => 'طلب انصراف مبكر';

  @override
  String askLeaveEarlyHelp(String time, String names) {
    return 'ينتهي يوم عملك الساعة $time. يجب أن يوافق $names قبل أن تسجّل الانصراف.';
  }

  @override
  String earlyRequestSent(String names) {
    return 'أُرسل الطلب إلى $names';
  }

  @override
  String earlyWaiting(String names) {
    return 'طلبت الانصراف مبكراً – بانتظار $names';
  }

  @override
  String earlyApproved(String name) {
    return 'وافق $name – يمكنك تسجيل الانصراف';
  }

  @override
  String earlyRejected(String name) {
    return 'لم يوافق $name على الانصراف المبكر';
  }

  @override
  String get earlyAskAgain => 'اطلب مرة أخرى';

  @override
  String earlyRequestsWaiting(int count) {
    return 'طلبات انصراف مبكر ($count)';
  }

  @override
  String notifEarlyCheckoutRequested(String name) {
    return 'يطلب $name الانصراف مبكراً اليوم';
  }

  @override
  String notifEarlyCheckoutApproved(String name) {
    return 'وافق $name على انصرافك المبكر – يمكنك تسجيل الانصراف الآن';
  }

  @override
  String notifEarlyCheckoutRejected(String name) {
    return 'لم يوافق $name على انصرافك المبكر';
  }

  @override
  String get balanceColType => 'الإجازة';

  @override
  String get balanceColEntitled => 'المستحق';

  @override
  String get balanceColUsed => 'المستخدم';

  @override
  String get balanceColWaiting => 'بانتظار الموافقة';

  @override
  String get balanceColLeft => 'المتبقي';

  @override
  String get pageAccess => 'صلاحيات الصفحات';

  @override
  String get pageAccessSubtitle => 'الأدوار التي يمكنها فتح كل صفحة';

  @override
  String get pageAccessHelp =>
      'الصفحات المظللة متاحة للدور؛ اضغط على الصفحة للسماح بها أو إزالتها (يُحفظ فوراً). الصفحات الرمادية بقفل لا يمكن منحها لهذا الدور لأن بياناتها محمية عنه (مثلاً السائقون لا يرون العملاء).';

  @override
  String get pageAccessLocked =>
      'مفعّلة دائماً لمدير المبيعات والمدير العام، حتى لا يُمنع أحد من الإعدادات.';

  @override
  String get pageAccessMarkedManagers =>
      'من حُدّد كـ\"مدير\" يرى دائماً حضور فريقه.';

  @override
  String get settingsSectionAccess => 'الصلاحيات';

  @override
  String get pageNotForRole =>
      'غير متاحة لهذا الدور: بيانات هذه الصفحة محمية عنه.';

  @override
  String get showSalespeople => 'إظهار المندوبين';

  @override
  String get hideSalespeople => 'إخفاء المندوبين';

  @override
  String get searchAreaHint => 'منطقة، مثل الرياض، السلام';

  @override
  String get searchAreaHelp => 'اضغط إدخال للانتقال إليها';

  @override
  String get searchAreaGo => 'انتقال';

  @override
  String areaNotFound(String query) {
    return 'لم يُعثر على مكان باسم \"$query\"';
  }

  @override
  String get areaSearchFailed =>
      'تعذّر البحث عن المكان. تحقق من الإنترنت وحاول مرة أخرى.';

  @override
  String get searchArea => 'منطقة';

  @override
  String searchAsArea(String text) {
    return 'ابحث عن \"$text\" كمنطقة';
  }

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get vehicles => 'المركبات';

  @override
  String get addVehicle => 'إضافة مركبة';

  @override
  String get editVehicle => 'تعديل المركبة';

  @override
  String get noVehicles =>
      'لا توجد مركبات بعد. أضف مركبات الشركة مع سائقيها ومواعيد التجديد.';

  @override
  String get vehiclePlate => 'رقم اللوحة';

  @override
  String get vehiclePlateRequired => 'أدخل رقم اللوحة';

  @override
  String get vehicleMake => 'الشركة المصنّعة';

  @override
  String get vehicleModel => 'الطراز';

  @override
  String get vehicleYear => 'سنة الصنع';

  @override
  String get vehicleColor => 'اللون';

  @override
  String get vehicleVin => 'رقم الهيكل';

  @override
  String get vehicleFirstReading => 'قراءة العداد الآن (كم، اختياري)';

  @override
  String get renewals => 'التجديدات';

  @override
  String get renewalRegistration => 'تسجيل المركبة (الاستمارة)';

  @override
  String get renewalInsurance => 'التأمين';

  @override
  String get renewalInspection => 'الفحص الدوري';

  @override
  String get renewalNotSet => 'غير محدد';

  @override
  String renewalDaysLeft(int days) {
    return 'متبقٍ $days يوم';
  }

  @override
  String get renewalExpiresToday => 'ينتهي اليوم';

  @override
  String renewalExpiredAgo(int days) {
    return 'منتهٍ منذ $days يوم';
  }

  @override
  String renewalUntil(String date) {
    return 'حتى $date';
  }

  @override
  String get renewalExpiry => 'تاريخ الانتهاء';

  @override
  String get markRenewed => 'تم التجديد';

  @override
  String renewDialogTitle(String item) {
    return 'تجديد $item';
  }

  @override
  String get renewDialogHint => 'تاريخ الانتهاء الجديد';

  @override
  String get changeDate => 'تغيير التاريخ';

  @override
  String get setDate => 'تحديد التاريخ';

  @override
  String get renewalHistory => 'سجل التجديد';

  @override
  String renewalHistoryRow(String item, String date) {
    return 'تجديد $item حتى $date';
  }

  @override
  String needsRenewalFilter(int count) {
    return 'تجديد أو زيت مستحق ($count)';
  }

  @override
  String get showInactiveVehicles => 'إظهار غير النشطة';

  @override
  String get mileage => 'المسافة المقطوعة';

  @override
  String kmValue(String km) {
    return '$km كم';
  }

  @override
  String odometerEstimate(String km) {
    return '≈ $km كم الآن';
  }

  @override
  String lastReading(String km, String date) {
    return 'آخر قراءة $km كم بتاريخ $date';
  }

  @override
  String gpsKmSince(String km) {
    return '+ $km كم منذ ذلك (من GPS السائقين)';
  }

  @override
  String gpsKmNoReading(String km) {
    return '$km كم قطعها سائقوها (GPS) منذ تعيينهم';
  }

  @override
  String get noReadingYet =>
      'لا توجد قراءة للعداد بعد – سجّل قراءة ليقدّر التطبيق المسافة.';

  @override
  String get gpsKmHelp =>
      'كيلومترات GPS خطوط مستقيمة بين مواقع السائقين، تُحسب من اليوم التالي لآخر قراءة، لذا تكون أقل قليلاً من العداد. سجّل قراءة من حين لآخر لتصحيحها.';

  @override
  String get recordReading => 'تسجيل قراءة';

  @override
  String get odometerKm => 'قراءة العداد (كم)';

  @override
  String get readingNote => 'ملاحظة (اختياري)';

  @override
  String readingLower(String km) {
    return 'هذه القراءة أقل من القراءة السابقة ($km كم). هل تريد الحفظ؟';
  }

  @override
  String get readings => 'القراءات';

  @override
  String deleteReadingConfirm(String km) {
    return 'حذف القراءة $km كم؟';
  }

  @override
  String get noDriverAssigned => 'لا يوجد سائق';

  @override
  String get changeDrivers => 'تغيير السائقين';

  @override
  String driverOnOtherVehicle(String plate) {
    return 'حالياً على $plate – سينتقل إلى هذه المركبة';
  }

  @override
  String get noDriverUsers => 'لا يوجد سائقون بعد – أضف مستخدمين بدور سائق.';

  @override
  String deleteVehicleConfirm(String plate) {
    return 'حذف المركبة $plate؟ ستُحذف قراءاتها وسجل تجديدها أيضاً.';
  }

  @override
  String vehicleRenewalsDue(int count) {
    return 'تجديدات وتغيير زيت مستحقة للمركبات ($count)';
  }

  @override
  String notifVehicleRenewalDue(
    String vehicle,
    String item,
    int days,
    String date,
  ) {
    return '$vehicle: ينتهي $item بعد $days يوم ($date)';
  }

  @override
  String notifVehicleRenewalExpired(String vehicle, String item, String date) {
    return '$vehicle: انتهى $item ($date)';
  }

  @override
  String get settingVehicleRenewal => 'تذكير تجديد المركبات';

  @override
  String get settingVehicleRenewalHelp =>
      'يتلقى المدير العام ومدير المبيعات ومدير الخدمات اللوجستية تذكيراً قبل هذا العدد من الأيام من انتهاء تسجيل المركبة أو تأمينها أو فحصها الدوري أو بطاقة التشغيل، ويبقى في صفحتهم الرئيسية حتى يُدخل التاريخ الجديد.';

  @override
  String get settingsSectionHr => 'الموارد البشرية';

  @override
  String get department => 'القسم';

  @override
  String get departments => 'الأقسام';

  @override
  String departmentAutomatic(String name) {
    return 'تلقائي ($name)';
  }

  @override
  String get noDepartment => 'بدون قسم';

  @override
  String get addDepartment => 'إضافة قسم';

  @override
  String get departmentsHelp =>
      'الأقسام التي ينتمي إليها الموظفون. تصفّي الموارد البشرية الموظفين حسبها، وإلى أن يُختار قسم يأخذ الموظف قسم دوره.';

  @override
  String deleteDepartmentBody(int count) {
    return '$count موظف في هذا القسم، وسيظهر كقسم محذوف. لا يمكن التراجع.';
  }

  @override
  String get joiningDate => 'تاريخ الالتحاق';

  @override
  String get joiningDateNotSet => 'لم يُحدد تاريخ الالتحاق';

  @override
  String joinedOn(String date) {
    return 'التحق في $date';
  }

  @override
  String get leaveYearCalendarHint =>
      'لا يوجد تاريخ التحاق: تُحسب أرصدة الإجازات حسب السنة الميلادية (1 يناير – 31 ديسمبر).';

  @override
  String get leaveYearJoiningHint =>
      'تبدأ أرصدة الإجازات من جديد كل سنة في تاريخ الالتحاق. الأيام السنوية المستهلكة بالزيادة تُخصم من السنة التالية، والأيام المتبقية تُرحّل فقط إذا سمحت الموارد البشرية بذلك.';

  @override
  String leaveBalancePeriod(String period) {
    return 'رصيد الإجازات $period';
  }

  @override
  String get balanceColCarried => 'مرحّل';

  @override
  String leaveCarriedDays(String days) {
    return '$days من السنة الماضية';
  }

  @override
  String get pastLeaveYears => 'سنوات الإجازة السابقة';

  @override
  String annualTaken(String used, String of) {
    return 'السنوية: $used من $of يوم';
  }

  @override
  String carriedToNextYear(String days) {
    return '$days للسنة التالية';
  }

  @override
  String pastYearRow(String used, String of, String left) {
    return '$used من $of · متبقٍ $left';
  }

  @override
  String get annualCarryOver => 'ترحيل الإجازة السنوية';

  @override
  String get annualCarryOverOn =>
      'الأيام المتبقية في نهاية سنة الإجازة تُرحّل إلى السنة التالية. الأيام المستهلكة بالزيادة تُخصم دائماً من السنة التالية.';

  @override
  String get annualCarryOverOff =>
      'الأيام المتبقية في نهاية سنة الإجازة تسقط (يُعاد ضبط الرصيد). الأيام المستهلكة بالزيادة تُخصم دائماً من السنة التالية.';

  @override
  String overtimeQuestion(String time) {
    return 'انتهى دوامك الساعة $time. هل ستعمل وقتاً إضافياً؟';
  }

  @override
  String overtimeQuestionHelp(String time) {
    return 'يُحتسب العمل الإضافي من $time عند بدئه وأنت في موقع العمل.';
  }

  @override
  String get overtimeDeclinedText => 'لا عمل إضافي اليوم – هل غيّرت رأيك؟';

  @override
  String get startOvertime => 'بدء العمل الإضافي';

  @override
  String get notToday => 'ليس اليوم';

  @override
  String get later => 'لاحقاً';

  @override
  String get overtimeNotAtSite =>
      'أنت لست في موقع العمل – لا يمكن بدء العمل الإضافي إلا هناك.';

  @override
  String overtimeStartedToast(String time) {
    return 'بدأ العمل الإضافي – يُحتسب من $time';
  }

  @override
  String overtimeSince(String time, String duration) {
    return 'عمل إضافي منذ $time · $duration';
  }

  @override
  String get driveOvertimeTitle => 'بدأ العمل الإضافي';

  @override
  String driveOvertimeRunning(String time) {
    return 'عمل إضافي منذ $time – ينتهي عند وصولك إلى المنزل أو موقع العمل.';
  }

  @override
  String overtimeWaiting(String duration) {
    return 'عمل إضافي $duration · بانتظار الاعتماد';
  }

  @override
  String overtimeApprovedText(String duration) {
    return 'العمل الإضافي المعتمد: $duration';
  }

  @override
  String overtimeApprovedBy(String duration, String name) {
    return 'اعتمد $name مدة $duration';
  }

  @override
  String get approveOvertime => 'اعتماد العمل الإضافي';

  @override
  String overtimeRecorded(String duration, String from, String to) {
    return 'المسجّل: $duration ($from – $to)';
  }

  @override
  String overtimeToApprove(int count) {
    return 'عمل إضافي بانتظار الاعتماد ($count)';
  }

  @override
  String get overtimeApprovedMinutes => 'العمل الإضافي المعتمد';

  @override
  String get rejectOvertime => 'رفض';

  @override
  String get overtimeRejectedText => 'لم يُعتمد العمل الإضافي';

  @override
  String overtimeRejectedBy(String name) {
    return 'رفض $name العمل الإضافي';
  }

  @override
  String get overtimeRejectHelp =>
      'الرفض لا يحتسب أي وقت من هذا العمل الإضافي. لاحتساب جزء منه غيّر المدة ثم اعتمده.';

  @override
  String get settingDriveHomeGrace =>
      'طريق العودة إلى المنزل بعد الدوام (السائقون)';

  @override
  String get settingDriveHomeGraceHelp =>
      'السائق الذي ما زال يقود عند نهاية الدوام ويصل إلى منزله خلال هذه المدة يكون في طريق العودة: لا عمل إضافي. إذا كان في موقع العمل أو المنزل عند النهاية: لا عمل إضافي. الوصول إلى موقع العمل بعد النهاية، أو إلى المنزل بعد هذه المدة، يُحتسب عملًا إضافيًا من نهاية الدوام.';

  @override
  String get setHomeLocationTitle => 'حدّد موقع منزلك';

  @override
  String get setHomeLocationText =>
      'مطلوب لحساب العمل الإضافي: طريق العودة إلى المنزل بعد الدوام ليس عملًا إضافيًا. وأنت في المنزل اضغط \"استخدام موقعي\"، أو اختره على الخريطة. بعد الحفظ لا يغيّره إلا مديرك.';

  @override
  String get homeLocationSaved => 'تم حفظ موقع المنزل';

  @override
  String get checkOutArrivedHome => 'وصل إلى المنزل (عمل إضافي أثناء القيادة)';

  @override
  String get checkOutArrivedSite =>
      'وصل إلى موقع العمل (عمل إضافي أثناء القيادة)';

  @override
  String get checkOutOvertimeCap => 'بلغ الحد الأقصى للعمل الإضافي';

  @override
  String get homeLocation => 'موقع المنزل';

  @override
  String get homeLocationHelp =>
      'ينتهي العمل الإضافي للسائق عند وصوله إلى هنا أو إلى موقع العمل؛ الوصول إلى المنزل بعد نهاية الدوام بقليل هو طريق العودة وليس عملًا إضافيًا.';

  @override
  String get homeLocationNotSet => 'غير محدد';

  @override
  String notifOvertimeAsk(String time, String site) {
    return 'انتهى دوامك الساعة $time وما زلت في $site. هل ستعمل وقتاً إضافياً؟ اضغط لبدئه.';
  }

  @override
  String notifOvertimeAskReminder(String time) {
    return 'تذكير: انتهى دوامك الساعة $time. هل ستعمل وقتاً إضافياً؟ اضغط لبدئه.';
  }

  @override
  String notifOvertimeConfirmed(String name, String site, String time) {
    return 'بدأ $name العمل الإضافي$site (من $time) – اعتمده من صفحة الحضور';
  }

  @override
  String notifDriveOvertime(String name, String time) {
    return '$name ما زال يقود بعد نهاية الدوام ($time) – بدأ العمل الإضافي';
  }

  @override
  String notifDriveOvertimeSelf(String time) {
    return 'انتهى دوامك الساعة $time وأنت في الطريق – بدأ العمل الإضافي. ينتهي عند وصولك إلى المنزل أو موقع العمل.';
  }

  @override
  String get renewalOperatingCard => 'بطاقة التشغيل';

  @override
  String get oilChange => 'تغيير الزيت';

  @override
  String get oilIntervalKm => 'تغيير الزيت كل (كم، اختياري)';

  @override
  String oilEvery(String km) {
    return 'كل $km كم';
  }

  @override
  String oilNextAt(String km) {
    return 'التالي عند $km كم';
  }

  @override
  String oilLastChange(String km, String date) {
    return 'آخر تغيير عند $km كم بتاريخ $date';
  }

  @override
  String oilKmLeft(String km) {
    return 'باقي $km كم';
  }

  @override
  String oilOverdue(String km) {
    return 'مستحق – تجاوز $km كم';
  }

  @override
  String get oilNoChangeYet => 'لم يُسجّل تغيير زيت';

  @override
  String get oilNotTracked =>
      'حدّد كل كم كيلومتر يُغيَّر الزيت، فيُذكَّر المدير العام ومدير المبيعات ومدير الخدمات اللوجستية قبل موعده.';

  @override
  String get setOilInterval => 'تحديد المسافة';

  @override
  String get recordOilChange => 'تم تغيير الزيت';

  @override
  String get recordOilChangeTitle => 'تسجيل تغيير الزيت';

  @override
  String deleteOilChangeConfirm(String km) {
    return 'حذف تغيير الزيت عند $km كم؟ تبقى قراءة العداد.';
  }

  @override
  String notifVehicleOilDueSoon(String vehicle, int km, String at) {
    return '$vehicle: تغيير الزيت بعد $km كم (عند $at كم)';
  }

  @override
  String notifVehicleOilDue(String vehicle, String at) {
    return '$vehicle: حان موعد تغيير الزيت (كان عند $at كم)';
  }

  @override
  String get settingOilDueSoon => 'تذكير تغيير الزيت';

  @override
  String get settingOilDueSoonHelp =>
      'يُذكَّر المدير العام ومدير المبيعات ومدير الخدمات اللوجستية قبل موعد تغيير زيت المركبة بهذا العدد من الكيلومترات (تقدير من آخر قراءة وكيلومترات GPS لسائقيها)، ومرة أخرى عند حلول الموعد؛ ويبقى في صفحتهم الرئيسية حتى يُسجَّل التغيير.';

  @override
  String get lastOilChangeKm => 'آخر تغيير زيت عند (كم، اختياري)';

  @override
  String get lastOilChangeDay => 'تاريخ آخر تغيير زيت';

  @override
  String oilOdometerHelp(String km) {
    return 'تقدير التطبيق الآن ≈ $km كم. أدخل قراءة العداد: إن اختلفت يُعتمد رقمك كعداد المركبة.';
  }

  @override
  String get oilOdometerHelpNoEstimate =>
      'أدخل قراءة العداد؛ وتُعتمد أيضاً كعداد المركبة.';

  @override
  String oilMileageCorrected(String km, String estimate) {
    return 'صُحّح العداد إلى $km كم (كان التقدير $estimate كم)';
  }

  @override
  String arrivedByGps(String time) {
    return 'محسوب من وقت الوصول إلى الموقع (GPS) · تم الضغط على تسجيل الحضور الساعة $time';
  }

  @override
  String get atSiteNotCheckedInTitle => 'أنت في موقع العمل';

  @override
  String atSiteNotCheckedIn(String site) {
    return 'أنت في $site ولم تسجّل حضورك. سجّل حضورك الآن.';
  }

  @override
  String notifAtSite(String site, String time) {
    return 'أنت في $site منذ الساعة $time ولم تسجّل حضورك – سجّل الحضور';
  }

  @override
  String get earlyCheckoutsTab => 'الخروج المبكر';

  @override
  String get noEarlyCheckouts => 'لا توجد طلبات خروج مبكر';

  @override
  String approvedByName(String name) {
    return 'وافق عليه $name';
  }

  @override
  String rejectedByName(String name) {
    return 'رفضه $name';
  }

  @override
  String get yourTurn => 'دورك';

  @override
  String get calIn => 'دخول';

  @override
  String get calOut => 'خروج';

  @override
  String get calWorked => 'العمل';

  @override
  String get calAway => 'خارج الموقع';

  @override
  String get calLate => 'تأخير';

  @override
  String get calOvertime => 'إضافي';

  @override
  String get calAfterHours => 'بعد الدوام';

  @override
  String calMore(int n) {
    return '+$n أخرى';
  }

  @override
  String get calOvertimeWaiting => 'بانتظار الموافقة';

  @override
  String calOvertimeApproved(String time) {
    return 'تمت الموافقة $time';
  }

  @override
  String get personMonthEmpty => 'لا يوجد حضور لهذا الشخص في هذا الشهر.';

  @override
  String leaveDocumentLater(String document) {
    return '$document – أرفقها الآن أو لاحقاً';
  }

  @override
  String leaveTicketMissingMine(String document) {
    return 'أرفق $document عندما تتوفر لديك.';
  }

  @override
  String leaveTicketMissing(String document) {
    return 'لم تُرفق $document بعد.';
  }

  @override
  String get documentCanComeLater =>
      'يمكن إرفاقه لاحقاً (غير مطلوب للإرسال أو الموافقة)';

  @override
  String departureTimeOn(String day) {
    return 'وقت المغادرة يوم $day';
  }

  @override
  String get setTime => 'حدد الوقت';

  @override
  String departureHelp(String end, String day) {
    return 'ستغادر بعد الدوام ($end) يوم $day؟ لا يُحسب ذلك اليوم.';
  }

  @override
  String departureAfterWork(String start) {
    return 'بعد ساعات العمل – تُحسب الإجازة من $start';
  }

  @override
  String departureDuringWork(String day) {
    return 'خلال ساعات العمل – يُحسب $day يوم إجازة';
  }

  @override
  String travelAfterWorkOn(String day, String time) {
    return 'المغادرة $day الساعة $time';
  }

  @override
  String get companyDocs => 'مستندات الشركة';

  @override
  String get moreSectionCompany => 'الشركة';

  @override
  String get moreOptions => 'خيارات أخرى';

  @override
  String get docSectionOfficial => 'المستندات الرسمية';

  @override
  String get docSectionOfficialHint =>
      'السجل التجاري، شهادة الضريبة، العنوان الوطني … لكل شركة';

  @override
  String get docSectionExpiring => 'خدمات لها تاريخ انتهاء';

  @override
  String get docSectionExpiringHint =>
      'التأمين الصحي، مقيم … مع تذكير بالتجديد (للإدارة فقط)';

  @override
  String get docSectionProduct => 'مستندات المنتجات';

  @override
  String get docSectionProductHint => 'ملف الشركة، النشرات الفنية، الشهادات';

  @override
  String docFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ملفاً',
      few: '$count ملفات',
      two: 'ملفان',
      one: 'ملف واحد',
      zero: 'لا ملفات',
    );
    return '$_temp0';
  }

  @override
  String get docEmpty => 'لا يوجد شيء هنا بعد.';

  @override
  String get docEmptyEditable =>
      'لا يوجد شيء هنا بعد. اضغط + لإضافة ملفات أو مجلد.';

  @override
  String get docNoResults => 'لا يوجد مستند مطابق.';

  @override
  String get docNotFound => 'هذا المستند غير موجود أو لا يمكنك فتحه.';

  @override
  String get docSearchHint => 'ابحث في المستندات';

  @override
  String get docUploadFiles => 'رفع ملفات';

  @override
  String get docNewFolder => 'مجلد جديد';

  @override
  String get docEditFolder => 'تعديل المجلد';

  @override
  String get docFolderName => 'اسم المجلد';

  @override
  String get docAddFile => 'إضافة مستند';

  @override
  String get docEditDetails => 'تعديل التفاصيل';

  @override
  String get docName => 'اسم المستند';

  @override
  String get docNoCompany => 'بدون شركة';

  @override
  String get docEmployee => 'الموظف';

  @override
  String get docForCompany => 'الشركة (بدون موظف)';

  @override
  String get docNumber => 'رقم المستند';

  @override
  String get docIssueDate => 'تاريخ الإصدار';

  @override
  String get docExpiryDate => 'تاريخ الانتهاء';

  @override
  String get docExpiryRequired => 'اختر تاريخ الانتهاء';

  @override
  String get docUpload => 'رفع';

  @override
  String get docManagementOnly => 'للإدارة فقط';

  @override
  String get docManagementOnlyHint => 'مخفي عن فريق المبيعات';

  @override
  String get docSalesCanSee => 'يمكن لفريق المبيعات رؤيته ومشاركته';

  @override
  String get docNoExpiry => 'بدون تاريخ انتهاء';

  @override
  String docValidUntil(String date) {
    return 'ساري حتى $date';
  }

  @override
  String docExpiresIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'ينتهي بعد $days يوماً',
      few: 'ينتهي بعد $days أيام',
      two: 'ينتهي بعد يومين',
      one: 'ينتهي غداً',
    );
    return '$_temp0';
  }

  @override
  String get docExpiresToday => 'ينتهي اليوم';

  @override
  String docExpiredAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'انتهى منذ $days يوماً',
      few: 'انتهى منذ $days أيام',
      two: 'انتهى منذ يومين',
      one: 'انتهى أمس',
    );
    return '$_temp0';
  }

  @override
  String get docShare => 'مشاركة';

  @override
  String get docSelectToShare => 'اختر ملفات للمشاركة';

  @override
  String get docOpen => 'فتح';

  @override
  String docRenewTitle(String name) {
    return 'تجديد $name';
  }

  @override
  String get docNewExpiry => 'تاريخ الانتهاء الجديد';

  @override
  String get docNewFileOptional => 'ملف المستند الجديد (اختياري)';

  @override
  String get docOldFileKept => 'يُحفظ الملف الحالي في السجل';

  @override
  String get docReplaceFile => 'استبدال الملف';

  @override
  String get docFileReplaced => 'تم استبدال الملف – القديم في السجل';

  @override
  String get docMove => 'نقل';

  @override
  String docMoveTo(String name) {
    return 'نقل $name إلى';
  }

  @override
  String docDeleteTitle(String name) {
    return 'حذف $name؟';
  }

  @override
  String get docDeleteFileText => 'سيُحذف الملف ونسخه السابقة للجميع.';

  @override
  String docDeleteFolderText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'سيُحذف المجلد و$count ملفات فيه للجميع.',
      one: 'سيُحذف المجلد والملف الذي فيه للجميع.',
      zero: 'سيُحذف المجلد للجميع.',
    );
    return '$_temp0';
  }

  @override
  String get docLocation => 'المجلد';

  @override
  String get docLastChange => 'آخر تعديل';

  @override
  String get docHistory => 'السجل';

  @override
  String docRenewedTo(String date) {
    return 'تم التجديد – ساري حتى $date';
  }

  @override
  String docWasUntil(String date) {
    return 'كان حتى $date';
  }

  @override
  String docReplacedOn(String date) {
    return 'استُبدل $date';
  }

  @override
  String docRenewalsDue(int count) {
    return 'مستندات تحتاج تجديد ($count)';
  }

  @override
  String notifCompanyDocDue(String name, int days, String date) {
    return 'ينتهي $name بعد $days يوماً ($date)';
  }

  @override
  String notifCompanyDocExpired(String name, String date) {
    return 'انتهى $name ($date)';
  }

  @override
  String get settingDocRenewal => 'تذكير تجديد المستندات';

  @override
  String get settingDocRenewalHelp =>
      'يُذكَّر الموارد البشرية والمدير العام ومدير المبيعات قبل انتهاء الخدمة أو الاشتراك بهذا العدد من الأيام، ثم قبل 15 يوماً، ثم كل يوم بعد انتهائه، ويبقى في صفحتهم الرئيسية حتى يُجدَّد.';

  @override
  String get docShareFailed =>
      'تعذّر تجهيز الملف للمشاركة. تحقق من الاتصال وحاول مرة أخرى.';

  @override
  String productionLogisticsCount(int n) {
    return 'الإنتاج واللوجستيات ($n)';
  }

  @override
  String get productionLogisticsNote =>
      'الموقع المسجّل للحضور، من 08:00 إلى 18:00 في أيام العمل، كل 30 ثانية.';

  @override
  String get noProductionLogisticsStaff =>
      'لا يوجد موظفو إنتاج أو لوجستيات لهم موقع عمل بعد. يظهرون هنا عند تسجيل حضورهم في موقع عمل.';

  @override
  String get noPositionRecordedToday => 'لم يُسجَّل أي موقع اليوم';

  @override
  String lastPositionRecorded(String ago) {
    return 'آخر موقع $ago';
  }

  @override
  String get productionLogistics => 'الإنتاج واللوجستيات';

  @override
  String get catalogsPage => 'الكتالوجات والستاندات';

  @override
  String get catalogsGivenInPeriod => 'المُسلَّم خلال فترة';

  @override
  String get catalogsClientsHelp =>
      'صف لكل عميل حصل على كتالوج أو ستاند أو عينات. أعمدة الأصناف: العدد الإجمالي وتاريخ آخر تسليم (الأحمر = حان موعد واحد جديد). اضغط على عنوان العمود للترتيب، وعلى الصف لفتح العميل.';

  @override
  String get catalogsUpToDate => 'محدّث';

  @override
  String catalogsClientsShown(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n عميل',
      one: 'عميل واحد',
    );
    return '$_temp0';
  }

  @override
  String get catalogsNoClients => 'لا يوجد عملاء لعرضهم.';

  @override
  String get catalogsNeverVisited => 'لم تتم زيارته';

  @override
  String get catalogsPeriodHelp =>
      'كل الكتالوجات والستاندات والعينات المسلّمة خلال الفترة، في الزيارات أو المسجّلة في صفحات العملاء، محسوبة لمن سلّمها. اضغط على مندوب لعرض ما سلّمه فقط.';

  @override
  String get catalogsBySalesperson => 'حسب المندوب';

  @override
  String catalogsHandovers(int n) {
    return 'عمليات التسليم ($n)';
  }

  @override
  String catalogsShowAll(int n) {
    return 'عرض الكل ($n)';
  }

  @override
  String get catalogsType => 'نوع الكتالوج';

  @override
  String get catalogsAllTypes => 'كل الأنواع';

  @override
  String get catalogsStatus => 'الحالة';

  @override
  String get catalogsAnyStatusShort => 'أي حالة';

  @override
  String get catalogsAllCities => 'كل المدن';

  @override
  String get catalogsItemColumnHelp =>
      'العدد الإجمالي وتاريخ آخر تسليم. الأحمر = حان موعد واحد جديد.';

  @override
  String get catalogsCalls => 'المكالمات';

  @override
  String get catalogsDate => 'التاريخ';

  @override
  String get catalogsHow => 'الطريقة';

  @override
  String get allCompanies => 'كل الشركات';

  @override
  String otherEmployeesCount(int n) {
    return 'موظفون آخرون ($n)';
  }

  @override
  String get noOtherEmployees =>
      'لا يوجد موظفون آخرون لديهم موقع عمل بعد. يظهرون هنا بعد تسجيل حضورهم في موقع العمل.';

  @override
  String get mapPeople => 'الأشخاص على الخريطة';

  @override
  String get mapPeopleSales => 'المندوبون';

  @override
  String get mapPeopleDrivers => 'السائقون';

  @override
  String get mapPeopleStaff => 'موظفون آخرون';

  @override
  String get phoneStatus => 'حالة الهواتف';

  @override
  String get phoneStatusShowMap => 'عرض على الخريطة';

  @override
  String get phoneStatusProblemsOnly => 'المشاكل فقط';

  @override
  String get phoneStatusNoReport =>
      'إعدادات الهاتف غير مُبلغ عنها – يلزم أحدث إصدار من التطبيق';

  @override
  String phoneStatusUpdated(String time) {
    return 'تم التحديث $time';
  }

  @override
  String phoneStatusStale(String time) {
    return 'آخر تقرير $time';
  }

  @override
  String get phoneStatusAllGood => 'كل شيء جيد';

  @override
  String phoneStatusProblems(int n) {
    return '$n بحاجة إلى إصلاح';
  }

  @override
  String get phoneStatusSearch => 'ابحث بالاسم';

  @override
  String get phoneStatusNoPeople => 'لا يوجد أحد لعرضه';

  @override
  String get phoneStatusNote =>
      'ترسل الهواتف حالتها عند فتح التطبيق، وكل 5 دقائق أثناء فتحه، وكل دقيقتين أثناء مشاركة الموقع. «توقف عن الإرسال» = هاتف يجب أن يشارك موقعه الآن ولم يرسل شيئًا منذ 15 دقيقة. على شبكة Wi-Fi لا يمكن للهاتف معرفة ما إذا كانت بيانات الجوال مفعّلة أيضًا.';

  @override
  String phoneStatusApp(String version) {
    return 'التطبيق $version';
  }

  @override
  String get checkGps => 'GPS';

  @override
  String get checkLocation => 'إذن الموقع';

  @override
  String get checkPrecise => 'الموقع الدقيق';

  @override
  String get checkNetwork => 'الإنترنت';

  @override
  String get checkNotifications => 'الإشعارات';

  @override
  String get checkBattery => 'تحسين البطارية';

  @override
  String get checkBackground => 'العمل في الخلفية';

  @override
  String get checkCamera => 'الكاميرا';

  @override
  String get valueOn => 'مفعّل';

  @override
  String get valueOff => 'متوقف';

  @override
  String get valueAllowed => 'مسموح';

  @override
  String get valueNotAllowed => 'غير مسموح';

  @override
  String get valueNotReported => 'غير معروف';

  @override
  String get locationAlways => 'دائمًا';

  @override
  String get locationWhileInUse => 'أثناء استخدام التطبيق فقط';

  @override
  String get locationDenied => 'مرفوض';

  @override
  String get precisePrecise => 'دقيق';

  @override
  String get preciseApproximate => 'تقريبي';

  @override
  String get networkWifi => 'Wi-Fi';

  @override
  String get networkMobile => 'بيانات الجوال';

  @override
  String get networkNone => 'لا يوجد إنترنت';

  @override
  String get networkOther => 'أخرى';

  @override
  String get batteryOptimizedValue => 'مفعّل – قد يوقف التطبيق';

  @override
  String get batteryUnrestricted => 'متوقف (بدون قيود)';

  @override
  String get backgroundRestrictedValue => 'مقيّد';

  @override
  String get backgroundSleeping => 'وضعه أندرويد في السكون';

  @override
  String get phoneStatusNoPhone => 'لم يسجّل الدخول على هاتف بعد';

  @override
  String phoneStatusLastHeard(String time) {
    return 'آخر إشارة من الهاتف $time';
  }

  @override
  String phoneStatusStopped(String time) {
    return 'توقف عن الإرسال · آخر إشارة $time';
  }

  @override
  String get phoneStatusStoppedNever => 'توقف عن الإرسال · لم يصل شيء';

  @override
  String phoneStatusStoppedCount(int n) {
    return '$n توقفوا عن الإرسال';
  }

  @override
  String get phoneStatusOldApp =>
      'إصدار أقدم من التطبيق: المعروف فقط GPS وإذن الموقع والإشعارات والبطارية';

  @override
  String fromPhoneStatus(int n) {
    return 'من حالة الهواتف ($n)';
  }

  @override
  String get filterGpsOff => 'GPS مغلق';

  @override
  String get filterNoInternet => 'بدون إنترنت';

  @override
  String get filterBatteryOptimized => 'تحسين البطارية مفعّل';

  @override
  String get filterAppClosed => 'أغلق الهاتف التطبيق';

  @override
  String get filterNotRecording => 'لا يرسل الموقع';

  @override
  String get filterNoPermission => 'الموقع ليس \"طوال الوقت\"';

  @override
  String get filterApproximate => 'موقع تقريبي';

  @override
  String get filterBackground => 'الخلفية مقيّدة';

  @override
  String get filterNotificationsOff => 'الإشعارات مغلقة';

  @override
  String get filterNeverSignedIn => 'لم يسجّل الدخول من هاتف';

  @override
  String get docSectionSubscription => 'الاشتراكات';

  @override
  String get docSectionSubscriptionHint =>
      'حسابات المواقع مع تذكير بالتجديد (للإدارة فقط)';

  @override
  String get docAddSubscription => 'إضافة اشتراك';

  @override
  String get docAddService => 'إضافة خدمة';

  @override
  String get docHealthInsurance => 'التأمين الصحي';

  @override
  String get docHealthInsuranceHint =>
      'يشمل جميع الموظفين؛ يمكن تغيير فئة كل موظف';

  @override
  String get docUsualClass => 'الفئة المعتادة';

  @override
  String get docUsualClassHint => 'فئة معظم الموظفين';

  @override
  String get docLoginUrl => 'صفحة الدخول (الرابط)';

  @override
  String get docLoginSteps => 'طريقة الدخول';

  @override
  String get docUsername => 'اسم المستخدم';

  @override
  String get docPassword => 'كلمة المرور';

  @override
  String get docPolicyNumber => 'رقم الوثيقة';

  @override
  String docClassValue(String cls) {
    return 'الفئة $cls';
  }

  @override
  String get docNoFile => 'لا يوجد ملف مرفق';

  @override
  String get docAttachFile => 'إرفاق ملف';

  @override
  String docInsuredEmployees(int count) {
    return 'الموظفون المشمولون ($count)';
  }

  @override
  String get docInsuredHint =>
      'يشمل التأمين كل موظف نشط ما لم يذكر سجله في الموارد البشرية غير ذلك.';

  @override
  String get docInsuredHintEdit =>
      'يشمل التأمين كل موظف نشط ما لم يذكر سجله في الموارد البشرية غير ذلك. اضغط على الموظف لتغيير فئته (الخط العريض = فئة خاصة به).';

  @override
  String docClassOf(String name) {
    return 'فئة التأمين – $name';
  }

  @override
  String get docInsuranceClass => 'فئة التأمين';

  @override
  String docClassEmptyHint(String cls) {
    return 'فارغ = الفئة المعتادة ($cls)';
  }

  @override
  String get copy => 'نسخ';

  @override
  String get copied => 'تم النسخ';

  @override
  String get optional => 'اختياري';

  @override
  String get edit => 'تعديل';

  @override
  String get idTypeIqama => 'الإقامة';

  @override
  String get idTypeNationalId => 'الهوية الوطنية';

  @override
  String get idNumber => 'رقم الهوية';

  @override
  String get idExpiryDate => 'تاريخ انتهاء الهوية';

  @override
  String get idExpiryNotSet => 'لا يوجد تاريخ انتهاء';

  @override
  String get idNotEntered => 'غير مدخلة';

  @override
  String get idReminderHint =>
      'يتم تذكير الموارد البشرية والمدير العام ومدير المبيعات قبل الانتهاء بـ 30 و15 يوماً، وكل يوم بعد انتهائها.';

  @override
  String get employeeRecordTitle => 'الهوية والجنسية والتأمين';

  @override
  String get nationality => 'الجنسية';

  @override
  String get insuranceNotCovered => 'غير مشمول';

  @override
  String get insuranceNoPolicy =>
      'لم يُدخل تأمين صحي (مستندات الشركة ← خدمات لها تاريخ انتهاء)';

  @override
  String insuranceUsual(String name) {
    return 'تأمين الشركة ($name)';
  }

  @override
  String idRenewalsDue(int count) {
    return 'إقامات / هويات للتجديد ($count)';
  }

  @override
  String notifIdDue(String name, String idType, int days, String date) {
    return '$name: تنتهي $idType بعد $days يوماً ($date)';
  }

  @override
  String notifIdExpired(String name, String idType, String date) {
    return '$name: انتهت $idType ($date)';
  }

  @override
  String get regionEastern => 'الشرقية';

  @override
  String get regionCentral => 'الوسطى';

  @override
  String get regionWestern => 'الغربية';

  @override
  String get employeesMap => 'خريطة الموظفين';

  @override
  String get allSites => 'كل المواقع';

  @override
  String get onTime => 'في الموعد';

  @override
  String lateByLong(String time) {
    return 'متأخر $time';
  }

  @override
  String get notOnAttendance => 'لا يُسجَّل حضوره';

  @override
  String get locationNotShared => 'لا يشارك موقعه';

  @override
  String get attendanceToday => 'الحضور اليوم';

  @override
  String get locationTitle => 'الموقع';

  @override
  String siteName(String name) {
    return 'الموقع: $name';
  }

  @override
  String employeesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n موظف',
      many: '$n موظفًا',
      few: '$n موظفين',
      two: 'موظفان',
      one: 'موظف واحد',
    );
    return '$_temp0';
  }

  @override
  String get employeesMapNote =>
      'مواقع كل من في صفحة الحضور ممن يشارك هاتفه موقعه أو يسجّله. اضغط على الشخص لعرض حالة هاتفه وحضوره.';

  @override
  String get clientMap => 'خريطة العملاء';

  @override
  String get supervisesTitle => 'يشرف على';

  @override
  String get supervisesNone => 'لا أحد بعد';

  @override
  String get supervisesChoose => 'اختر الأشخاص';

  @override
  String get supervisesNote =>
      'السائقون والعمال الذين يتابعهم مشرف المستودع: يرى حضورهم وحالة هواتفهم ومواقعهم على خريطة الموظفين.';

  @override
  String get editMenu => 'ترتيب القائمة';

  @override
  String get editMenuHint => 'اسحب العناصر بالترتيب الذي تريده.';

  @override
  String get menuOrderSaved => 'تم حفظ ترتيب القائمة';

  @override
  String get quietGpsOff => 'الموقع (GPS) مغلق في الجوال';

  @override
  String get quietNoPermission => 'إذن الموقع ليس «السماح طوال الوقت»';

  @override
  String get quietNotRecording => 'الجوال يعمل لكن التطبيق لا يرسل الموقع';

  @override
  String get quietNoInternet => 'لا يوجد إنترنت في الجوال';

  @override
  String get quietAppClosed =>
      'أغلق الجوال التطبيق (توفير البطارية / التشغيل التلقائي)';

  @override
  String quietAsOf(String reason, String ago) {
    return '$reason (آخر تقرير من الجوال $ago)';
  }

  @override
  String focusZoomLevel(int n) {
    return 'المستوى $n';
  }

  @override
  String get settingMapFocusZoom => 'تقريب الخريطة عند الضغط';

  @override
  String get settingMapFocusZoomHelp =>
      'مدى التقريب في خريطة الموظفين والتتبع المباشر وسجل المسارات عند الضغط على شخص أو موقع عمل: 12 = منطقة واسعة، 16 = الشوارع (الافتراضي)، 20 = مبنى واحد.';

  @override
  String quietLine(String reason, String ago) {
    return '$reason · آخر موقع $ago';
  }

  @override
  String quietLineNone(String reason) {
    return '$reason · لا يوجد موقع اليوم';
  }

  @override
  String phoneSetupGuideTitle(String brand) {
    return 'إعداد الجوال – $brand';
  }

  @override
  String get phoneSetupGuideNote =>
      'نفّذ هذه الخطوات مرة واحدة حتى لا يوقف الجوال تطبيق WPC CRM في الخلفية. قد تختلف أسماء القوائم قليلاً بين إصدارات الجوالات.';

  @override
  String get openAppInfo => 'إعدادات التطبيق';

  @override
  String get phoneSetupShowSteps => 'خطوات الإعداد';

  @override
  String get phoneSetupMotorola =>
      'توقف أجهزة Motorola التطبيقات في الخلفية. اضبط استخدام البطارية لتطبيق WPC CRM على «غير مقيد» واقفله في التطبيقات الأخيرة.';

  @override
  String get phoneSetupTranssion =>
      'توقف أجهزة Tecno / Infinix / itel التطبيقات في الخلفية. فعّل التشغيل التلقائي لتطبيق WPC CRM واضبط استخدام البطارية على «غير مقيد».';

  @override
  String siteTripsSummary(int count, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مرة',
      few: '$count مرات',
      two: 'مرتين',
      one: 'مرة واحدة',
    );
    return 'خرج وعاد $_temp0 ($time)';
  }

  @override
  String get siteTripsTitle => 'خرج من الموقع وعاد';

  @override
  String siteTripLine(String left, String back, String time) {
    return 'خرج $left – عاد $back · $time';
  }

  @override
  String get requestBreak => 'طلب استراحة';

  @override
  String breakDialogHelp(String names) {
    return 'يجب أن يوافق $names على استراحتك قبل مغادرة الموقع. مغادرة الموقع بدون استراحة موافق عليها تُسجَّل كمغادرة بدون إذن.';
  }

  @override
  String get breakLength => 'مدة الاستراحة';

  @override
  String breakMinutes(int count) {
    return '$count دقيقة';
  }

  @override
  String get breakReasonOptional => 'السبب (اختياري)';

  @override
  String breakRequestSent(String names) {
    return 'تم إرسال طلب الاستراحة إلى $names';
  }

  @override
  String breakWaiting(int minutes, String names) {
    return 'استراحة ($minutes دقيقة) – بانتظار $names';
  }

  @override
  String breakApprovedLine(String name, int minutes) {
    return 'وافق $name على استراحتك ($minutes دقيقة) – يمكنك مغادرة الموقع';
  }

  @override
  String breakRejectedLine(String name) {
    return 'لم يوافق $name على استراحتك';
  }

  @override
  String breakRequestsWaiting(int count) {
    return 'طلبات الاستراحة ($count)';
  }

  @override
  String get breakNoApprover =>
      'لا يوجد مشرف للموافقة على الاستراحات بعد – اطلب من الموارد البشرية تحديده.';

  @override
  String get breakAfterCheckIn => 'سجّل الحضور لطلب استراحة.';

  @override
  String breakOnlyWorkHours(String time) {
    return 'يمكن طلب الاستراحة في أيام العمل حتى $time.';
  }

  @override
  String get breaksTitle => 'الاستراحات ومغادرة الموقع';

  @override
  String breakAskedLine(String time, int minutes) {
    return 'طُلبت الساعة $time · $minutes دقيقة';
  }

  @override
  String get breakStatusPending => 'بانتظار الموافقة';

  @override
  String breakStatusApproved(String name) {
    return 'وافق $name';
  }

  @override
  String breakStatusRejected(String name) {
    return 'رفض $name';
  }

  @override
  String get breakStatusExpired => 'لم يتم الرد في ذلك اليوم';

  @override
  String get leftWithoutPermission => 'غادر بدون إذن';

  @override
  String leftWithoutPermissionCount(int count) {
    return 'غادر بدون إذن $count مرة';
  }

  @override
  String exitOnBreak(int minutes) {
    return 'في استراحة (تمت الموافقة على $minutes دقيقة)';
  }

  @override
  String exitBreakOver(String time) {
    return 'تجاوز الاستراحة بـ $time';
  }

  @override
  String get exitBreakWaiting => 'الاستراحة لم تُعتمد بعد';

  @override
  String get exitBreakRefused =>
      'لم تتم الموافقة على الاستراحة – غادر بدون إذن';

  @override
  String exitStillOut(String time) {
    return 'خارج الموقع منذ $time';
  }

  @override
  String notifBreakRequested(String name, int minutes) {
    return 'يطلب $name استراحة لمدة $minutes دقيقة';
  }

  @override
  String notifBreakApproved(String name, int minutes) {
    return 'وافق $name على استراحتك ($minutes دقيقة) – يمكنك مغادرة الموقع';
  }

  @override
  String notifBreakRejected(String name) {
    return 'لم يوافق $name على استراحتك';
  }

  @override
  String get overtimePermission => 'صلاحية العمل الإضافي';

  @override
  String get overtimePermissionHelp =>
      'فقط الأشخاص المفعّلون هنا يستحقون العمل الإضافي. أما الآخرون فلا يُحتسب لهم الوقت بعد نهاية الدوام حتى لو بقوا.';

  @override
  String get overtimePermissionNone =>
      'لا يوجد موظفون تابعون لك لتحديد العمل الإضافي لهم.';

  @override
  String overtimeUpTo(String time) {
    return 'حتى $time يومياً';
  }

  @override
  String get settingBreakAllowance => 'وقت الاستراحة اليومي';

  @override
  String get settingBreakAllowanceHelp =>
      'العمال والمشغلون ومشرفو المستودعات: الوقت خارج الموقع حتى هذا المقدار يومياً (استراحات موافق عليها) جزء من يوم العمل – بدون خصم أو تنبيه. ما يزيد عنه يُخصم من الساعات المحتسبة ويظهر كتنبيه. كل استراحة ما زالت تحتاج إلى موافقة.';

  @override
  String breakTimeLine(String time, String allowance) {
    return 'الاستراحات اليوم: $time من $allowance';
  }

  @override
  String breakOverWarning(String time) {
    return 'تجاوز الاستراحة بـ $time – تم الخصم';
  }

  @override
  String breakLeftToday(String time) {
    return 'المتبقي من استراحة اليوم: $time';
  }

  @override
  String get breakNoneLeftToday =>
      'انتهى وقت استراحة اليوم – أي وقت إضافي خارج الموقع يُخصم من ساعاتك.';

  @override
  String reportBreakOverLine(int count, String time) {
    return 'تجاوز الاستراحة في $count يوم (خُصم $time)';
  }

  @override
  String get reportBreakOverDays => 'تجاوز الاستراحة (أيام)';

  @override
  String get reportBreakOverHours => 'تجاوز الاستراحة، مخصوم (ساعات)';

  @override
  String get reportBreakMinutes => 'الاستراحات (دقيقة)';

  @override
  String get reportBreakOverMinutes => 'تجاوز الاستراحة، مخصوم (دقيقة)';

  @override
  String get calBreakOver => 'تجاوز الاستراحة';

  @override
  String notifVisitComment(String name, String client, String comment) {
    return 'علّق $name على زيارتك إلى $client: «$comment»';
  }

  @override
  String notifVisitReply(String name, String client, String comment) {
    return 'ردّ $name على زيارة $client: «$comment»';
  }

  @override
  String get all => 'الكل';

  @override
  String get date => 'التاريخ';

  @override
  String get notFound => 'غير موجود';

  @override
  String get reasonOptional => 'السبب (اختياري)';

  @override
  String get employee => 'الموظف';

  @override
  String get payroll => 'الرواتب';

  @override
  String annualEarnedLine(String earned, String yearly, String monthly) {
    return 'المكتسب حتى الآن $earned من $yearly ($monthly شهريًا)';
  }

  @override
  String annualDaysHelper(int base, int senior, int years) {
    return 'فارغ = $base يومًا في السنة ($senior بعد $years سنوات خدمة). تُكتسب شهريًا من تاريخ الالتحاق.';
  }

  @override
  String deleteLeaveTypeTitle(String name) {
    return 'حذف «$name»؟';
  }

  @override
  String get deleteLeaveTypeBody =>
      'لن يتمكن الموظفون من طلب هذا النوع بعد الآن. تحتفظ الطلبات السابقة باسم النوع.';

  @override
  String get hrActionsTitle => 'الإنذارات والخصومات';

  @override
  String get hrKindWarning => 'إنذار';

  @override
  String get hrKindDeduction => 'خصم';

  @override
  String get hrKindReward => 'مكافأة';

  @override
  String get hrKindNote => 'ملاحظة';

  @override
  String get warningVerbal => 'تنبيه شفهي';

  @override
  String get warningFirst => 'إنذار كتابي أول';

  @override
  String get warningSecond => 'إنذار كتابي ثانٍ';

  @override
  String get warningLast => 'إنذار نهائي';

  @override
  String get warningLevel => 'درجة الإنذار';

  @override
  String warningLevelSuggested(int days) {
    return 'مقترحة حسب إنذارات آخر $days يومًا';
  }

  @override
  String warningsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count إنذار',
      few: '$count إنذارات',
      two: 'إنذاران',
      one: 'إنذار واحد',
    );
    return '$_temp0 مسجلة';
  }

  @override
  String amountSar(String amount) {
    return '$amount ريال';
  }

  @override
  String daysOfSalary(String days) {
    return '$days يوم من الراتب';
  }

  @override
  String get amountSarLabel => 'المبلغ (ريال)';

  @override
  String get daysOfSalaryLabel => 'أو أيام من الراتب';

  @override
  String get deductionAmount => 'المخصوم';

  @override
  String get rewardAmount => 'المكافأة';

  @override
  String get payrollMonth => 'شهر الراتب';

  @override
  String payrollMonthOf(String month) {
    return 'راتب $month';
  }

  @override
  String get payrollMonthHelper => 'الرواتب غير مفعّلة بعد؛ ستستخدم هذا الشهر';

  @override
  String get hrActionCancelled => 'ملغى';

  @override
  String get cancelHrAction => 'إلغاء';

  @override
  String get cancelHrActionTitle => 'إلغاء هذا السجل؟';

  @override
  String get restoreHrAction => 'استعادة';

  @override
  String get deleteHrActionTitle => 'حذف هذا السجل؟';

  @override
  String get deleteHrActionBody =>
      'سيُحذف السجل ومستنداته نهائيًا. للاحتفاظ به دون احتسابه، ألغِه بدلًا من ذلك.';

  @override
  String get recordedBy => 'سجّله';

  @override
  String get showCancelled => 'إظهار الملغاة';

  @override
  String get noHrActions => 'لا توجد سجلات';

  @override
  String get searchEmployeeOrTitle => 'ابحث عن موظف أو عنوان';

  @override
  String get newHrAction => 'سجل جديد';

  @override
  String get editHrAction => 'تعديل السجل';

  @override
  String get chooseEmployee => 'اختر الموظف';

  @override
  String get hrTitleRequired => 'أدخل العنوان';

  @override
  String get amountOrDaysRequired => 'أدخل مبلغًا أو أيامًا من الراتب';

  @override
  String get hrActionTitleLabel => 'العنوان / السبب';

  @override
  String get hrActionTitleHint => 'مثال: تأخر 3 مرات هذا الأسبوع';

  @override
  String get hrAttachAfterSave =>
      'يمكن إرفاق المستندات (الإنذار الموقّع، الإثبات) بعد الحفظ.';

  @override
  String get payrollNotActive => 'الرواتب غير مفعّلة بعد';

  @override
  String get payrollNotActiveBody =>
      'هذا القسم مُجهّز وسيُفعّل لاحقًا. الخصومات والمكافآت المسجلة في الإنذارات والخصومات تحمل شهر الراتب، لذا ستُحتسب.';

  @override
  String get payrollPlanSalary =>
      'راتب كل موظف: الأساسي والسكن والمواصلات والبدلات الأخرى';

  @override
  String get payrollPlanDeductions =>
      'خصومات ومكافآت الشهر (مبلغ أو أيام من الراتب، اليوم = الراتب الشهري ÷ 30)';

  @override
  String get payrollPlanPayslips => 'قسائم الرواتب الشهرية';

  @override
  String get noAccess => 'ليس لديك صلاحية الوصول';

  @override
  String get searchEmployee => 'ابحث عن موظف';

  @override
  String get payrollEmployees => 'الرواتب المُدخلة';

  @override
  String get payrollGross => 'الإجمالي';

  @override
  String get payrollDeductions => 'الخصومات';

  @override
  String get payrollRewards => 'المكافآت';

  @override
  String get payrollNet => 'الصافي';

  @override
  String get payrollHint =>
      'اضغط على موظف لإدخال راتبه. الخصومات والمكافآت من قسم الإنذارات والخصومات لشهر الراتب هذا (يوم الراتب = الشهري ÷ 30). مرئي لك فقط.';

  @override
  String get salaryBasic => 'الأساسي';

  @override
  String get salaryHousing => 'بدل السكن';

  @override
  String get salaryTransport => 'بدل المواصلات';

  @override
  String get salaryOther => 'بدلات أخرى';

  @override
  String get salaryNotSet => 'لم يُدخل الراتب';

  @override
  String get salary => 'الراتب';

  @override
  String salaryOf(String name) {
    return 'الراتب · $name';
  }

  @override
  String get allowanceName => 'اسم البدل';

  @override
  String get addAllowance => 'إضافة بدل';

  @override
  String get sar => 'ريال';

  @override
  String get total => 'الإجمالي';

  @override
  String get hrGateTitle => 'من الموارد البشرية';

  @override
  String hrGateMore(int count) {
    return '$count سجلات للقراءة، واحدًا تلو الآخر';
  }

  @override
  String get hrGateBody =>
      'يرجى قراءة ما سبق. بالضغط على «موافق ومقبول» تؤكد أنك قرأته وقبلته؛ ويُحفظ ذلك في سجلك لدى الموارد البشرية وتُبلَّغ به. يُفتح التطبيق بعد ذلك.';

  @override
  String get hrAgreedAccepted => 'موافق ومقبول';

  @override
  String hrAcceptedOn(String date) {
    return 'قبله الموظف $date';
  }

  @override
  String get hrAccepted => 'مقبول';

  @override
  String get hrAwaitingAcceptance => 'بانتظار قبول الموظف';

  @override
  String get hrInternalOnly => 'داخلي (لم يُرسل للموظف)';

  @override
  String get hrEmployeeAcceptance => 'قبول الموظف';

  @override
  String get hrSendNote => 'إرسال إلى الموظف';

  @override
  String get hrSendNoteHint =>
      'يجب أن يقرأها ويضغط «موافق ومقبول» قبل استخدام التطبيق';

  @override
  String get hrWillBeSent =>
      'يُبلَّغ الموظف ويجب أن يضغط «موافق ومقبول» قبل استخدام التطبيق؛ وتُبلَّغ الموارد البشرية عند قبوله.';

  @override
  String get hrWillAskAgain =>
      'سبق أن قبل الموظف هذا السجل. إذا غيّرت محتواه فسيُطلب منه قبوله مرة أخرى.';

  @override
  String notifHrActionIssued(String kind, String title) {
    return 'أرسلت لك الموارد البشرية $kind: «$title» – افتح التطبيق لقراءته وقبوله';
  }

  @override
  String notifHrActionAccepted(String name, String kind, String title) {
    return 'قبل $name $kind: «$title»';
  }

  @override
  String phoneChecksFromLastReport(String ago) {
    return 'آخر تقرير $ago – الإعدادات أدناه من ذلك الوقت وليست الآن';
  }

  @override
  String get addPastLeave => 'تسجيل إجازة';

  @override
  String get pastLeaveHelp =>
      'إجازة لم يطلبها الموظف في التطبيق: أُخذت سابقاً أو جارية الآن أو محجوزة مسبقاً. تُحفظ كإجازة معتمدة وتُحتسب من رصيد سنة الإجازة الخاصة بها.';

  @override
  String get pastLeaveType => 'نوع الإجازة';

  @override
  String get pastLeavePickDates => 'اختر التواريخ';

  @override
  String get pastLeaveDaysUsed => 'الأيام المستخدمة';

  @override
  String get pastLeaveDaysHint =>
      'محسوبة من أيام عمل الموظف والعطل الرسمية؛ غيّرها إذا لزم.';

  @override
  String get pastLeaveOneYear =>
      'يجب أن تكون التواريخ في سنة إجازة واحدة. أدخل كل سنة على حدة.';

  @override
  String get pastLeaveRecorded => 'سجلتها الموارد البشرية (بدون طلب)';

  @override
  String get deletePastLeave => 'حذف هذا السجل السابق؟';

  @override
  String deleteHolidayQ(String name) {
    return 'حذف $name؟';
  }

  @override
  String get publicHolidaysByYearHint =>
      'العطل بأسمائها، سنة بسنة. تتغير مواعيد العيد كل عام: أضف تواريخ كل سنة بالاسم نفسه. لا تُحسب أيام العطل إجازة ولا غياباً.';

  @override
  String noHolidaysThisYear(int year) {
    return 'لا توجد عطل مُدخلة لعام $year';
  }

  @override
  String get holidayNoName => 'بدون اسم';

  @override
  String holidayDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوماً',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String holidaysFromOtherYears(int year) {
    return 'من سنوات أخرى — أضفها بتواريخ $year:';
  }

  @override
  String get editHoliday => 'تعديل العطلة';

  @override
  String get holidayName => 'اسم العطلة';

  @override
  String holidayLastTime(int year, String dates) {
    return 'في $year: $dates';
  }

  @override
  String get overtimeDays => 'عمل إضافي في يوم محدد';

  @override
  String get overtimeDaysArchived => 'المؤرشفة';

  @override
  String get overtimeDaysArchivedHelp =>
      'تنتقل أيام العمل الإضافي إلى هنا تلقائيًا بعد يوم واحد من انتهائها.';

  @override
  String get overtimeDaysArchivedNone => 'لا يوجد شيء مؤرشف بعد.';

  @override
  String get overtimeDaysOlder => 'عرض الأقدم';

  @override
  String get overtimeDaysHelp =>
      'اسمح بالعمل الإضافي في تاريخ واحد، مثل يوم جمعة، دون جعله يوم عمل. في يوم الإجازة أو العطلة يُحتسب كل الوقت من الوصول حتى المغادرة عملاً إضافياً؛ وفي يوم العمل يُحتسب الوقت بعد نهاية الدوام دون \"بدء العمل الإضافي\". ويبقى بانتظار الاعتماد.';

  @override
  String get allowOvertimeDay => 'السماح بعمل إضافي في يوم';

  @override
  String get pickDay => 'اختر اليوم';

  @override
  String allowedBy(String name) {
    return 'سمح به $name';
  }

  @override
  String removeOvertimeDayQ(String name, String date) {
    return 'إلغاء العمل الإضافي لـ $name يوم $date؟';
  }

  @override
  String allowForCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'سماح لـ $count شخصاً',
      few: 'سماح لـ $count أشخاص',
      two: 'سماح لشخصين',
      one: 'سماح لشخص واحد',
      zero: 'سماح',
    );
    return '$_temp0';
  }

  @override
  String overtimeDayToday(String name) {
    return 'سمح لك $name بالعمل الإضافي اليوم – يُحتسب وقتك في الموقع عملاً إضافياً';
  }

  @override
  String notifOvertimeDayAllowed(String name, String date) {
    return 'سمح لك $name بالعمل الإضافي يوم $date – يُحتسب وقتك في الموقع عملاً إضافياً';
  }

  @override
  String get userLogTitle => 'سجل المستخدمين';

  @override
  String userLogTitleFor(String name) {
    return 'السجل: $name';
  }

  @override
  String get userLogSearch => 'ابحث بالمستخدم أو بمن أجرى التغيير';

  @override
  String get userLogNote =>
      'كل مستخدم أُضيف أو سجّل أو اعتُمد أو تغيّر أو عُيّنت له كلمة مرور أو حُذف، ومن قام بذلك. يُسجَّل منذ 8 نوفمبر 2026؛ التغييرات من إصدارات أقدم للتطبيق تظهر \"غير معروف\".';

  @override
  String get userLogEmpty => 'لا توجد تغييرات مسجّلة بعد';

  @override
  String get userLogUnknownActor => 'غير معروف (إصدار أقدم من التطبيق)';

  @override
  String userLogRegistered(String target) {
    return '$target سجّل بنفسه (إنشاء حساب)';
  }

  @override
  String userLogCreated(String actor, String target) {
    return '$actor أضاف $target';
  }

  @override
  String userLogApproved(String actor, String target) {
    return '$actor اعتمد $target';
  }

  @override
  String userLogRejected(String actor, String target) {
    return '$actor رفض $target';
  }

  @override
  String userLogUpdated(String actor, String target) {
    return '$actor عدّل $target';
  }

  @override
  String userLogDeleted(String actor, String target) {
    return '$actor حذف $target';
  }

  @override
  String userLogPasswordSet(String actor, String target) {
    return '$actor عيّن كلمة مرور جديدة لـ $target';
  }

  @override
  String userLogHours(String h) {
    return '$h س';
  }

  @override
  String get userLogHistory => 'السجل';

  @override
  String get userLogFieldName => 'الاسم';

  @override
  String get userLogFieldEmail => 'البريد الإلكتروني';

  @override
  String get userLogFieldPhone => 'الهاتف';

  @override
  String get userLogFieldRole => 'الدور';

  @override
  String get userLogFieldPosition => 'الوظيفة المطلوبة';

  @override
  String get userLogFieldActive => 'نشط';

  @override
  String get userLogFieldApproval => 'الاعتماد';

  @override
  String get userLogFieldKam => 'مدير الحسابات الرئيسية';

  @override
  String get userLogFieldManager => 'المدير المباشر';

  @override
  String get userLogFieldIsManager => 'مدير';

  @override
  String get userLogFieldSupervisor => 'مشرف المستودع';

  @override
  String get userLogFieldOdooName => 'الاسم في Odoo';

  @override
  String get userLogFieldTarget => 'الهدف الشهري';

  @override
  String get userLogFieldCompany => 'الشركة';

  @override
  String get userLogFieldSites => 'مواقع العمل';

  @override
  String get userLogFieldOvertime => 'العمل الإضافي مسموح';

  @override
  String get userLogFieldOvertimeMax => 'أقصى عمل إضافي في اليوم';

  @override
  String get userLogFieldAttendance => 'الحضور مطلوب';

  @override
  String get userLogFieldLeaveSite => 'مسموح بمغادرة الموقع';

  @override
  String get userLogFieldSchedule => 'جدول عمل خاص';

  @override
  String get userLogFieldHome => 'موقع المنزل';

  @override
  String get userLogFieldJoining => 'تاريخ الالتحاق';

  @override
  String get userLogFieldDepartment => 'القسم';

  @override
  String get otFilterEveryone => 'الجميع';

  @override
  String otFilterAll(int n) {
    return 'العمل الإضافي ($n)';
  }

  @override
  String otFilterApproved(int n) {
    return 'معتمد ($n)';
  }

  @override
  String otFilterPending(int n) {
    return 'بانتظار الاعتماد ($n)';
  }

  @override
  String otFilterRejected(int n) {
    return 'غير معتمد ($n)';
  }

  @override
  String get otSectionApproved => 'عمل إضافي معتمد';

  @override
  String get otSectionPending => 'عمل إضافي بانتظار الاعتماد';

  @override
  String get otSectionRejected => 'عمل إضافي غير معتمد';

  @override
  String otSectionTotal(int n, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n شخصاً',
      few: '$n أشخاص',
      two: 'شخصان',
      one: 'شخص واحد',
    );
    return '$_temp0 · $time';
  }

  @override
  String get otSectionEmpty => 'لا أحد هذا الشهر';

  @override
  String otDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n يوماً',
      few: '$n أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String get otStateApproved => 'معتمد';

  @override
  String get otStatePending => 'بانتظار الاعتماد';

  @override
  String get otStateRejected => 'غير معتمد';

  @override
  String get reportOvertimePendingHours => 'عمل إضافي بانتظار الاعتماد (ساعات)';

  @override
  String get reportOvertimeRejectedHours => 'عمل إضافي غير معتمد (ساعات)';

  @override
  String get reportOvertimeStatus => 'حالة العمل الإضافي';

  @override
  String get bottomTabs => 'الأزرار السفلية';

  @override
  String get bottomTabsHint =>
      'اختر حتى 4 أزرار للشريط أسفل الشاشة على الهاتف. «المزيد» هو دائماً الزر الأخير. اسحب لتغيير الترتيب.';

  @override
  String get bottomTabsYours => 'أزرارك';

  @override
  String get bottomTabsAdd => 'إضافة زر';

  @override
  String get bottomTabsFull => 'الحد الأقصى 5 أزرار. احذف زراً لإضافة آخر.';

  @override
  String get bottomTabsSaved => 'تم حفظ الأزرار السفلية';

  @override
  String get bottomTabsMoreFixed => 'دائماً الزر الأخير';

  @override
  String get bottomTabsKeepOne => 'أبقِ زراً واحداً على الأقل غير «المزيد».';

  @override
  String get bottomTabsPhonesOnly =>
      'تُستخدم على الهاتف. على الويب تُستخدم القائمة الجانبية (تعديل القائمة في أسفلها).';

  @override
  String get clientTypeTags => 'النوع';

  @override
  String get clientTypeTagsHelp => 'نوع العميل – اختر نوعًا واحدًا على الأقل';

  @override
  String get pickClientType => 'اختر نوعًا واحدًا على الأقل';

  @override
  String get phoneOrMobileRequired => 'أدخل رقم هاتف أو جوال';

  @override
  String get clientLocationRequired =>
      'حدد الموقع: موقعي الحالي أو الاختيار على الخريطة أو لصق رابط الخرائط';

  @override
  String get fillRequiredFields => 'املأ الحقول المطلوبة المعلّمة بـ *';

  @override
  String get settingMinOvertime => 'أقل مدة للعمل الإضافي';

  @override
  String get settingMinOvertimeHelp =>
      'العمل الإضافي الأقصر من هذه المدة لا يُحتسب ولا يظهر للموافقة، ويُسجَّل الوقت كوقت بعد الدوام';

  @override
  String get shortName => 'الاسم المختصر';

  @override
  String shortNameHelp(String auto) {
    return 'يظهر في فلاتر الخرائط. اتركه فارغًا لاستخدام $auto';
  }

  @override
  String get siteCompanyHelp =>
      'عند اختيار هذه الشركة في الخرائط تظهر مواقعها فقط';

  @override
  String get editCompany => 'تعديل الشركة';

  @override
  String get routeHistoryPickPerson => 'اضغط على شخص لعرض سجل مساره';

  @override
  String get routeHistoryAllPeople => 'الجميع';

  @override
  String get orgChart => 'الهيكل التنظيمي';

  @override
  String get orgChartTree => 'عرض كشجرة';

  @override
  String get orgChartList => 'عرض كقائمة';

  @override
  String get orgChartReset => 'العودة إلى البداية';

  @override
  String get orgChartFoldAll => 'طي كل الفرق';

  @override
  String get orgChartUnfoldAll => 'فتح كل الفرق';

  @override
  String orgChartTeam(int direct, int total) {
    return '$direct يتبعون مباشرة · $total في الفريق';
  }

  @override
  String orgChartAlsoUnder(String names) {
    return 'يتبع أيضاً: $names';
  }

  @override
  String get orgChartOpenUser => 'فتح المستخدم';

  @override
  String get teamAlerts => 'متابعات الفريق';

  @override
  String teamAlertsWaiting(int count) {
    return 'بانتظار الإجراء ($count)';
  }

  @override
  String teamAlertsHandled(int count) {
    return 'تمت معالجتها ($count)';
  }

  @override
  String teamAlertsCardTitle(int count) {
    return 'بانتظار إجرائك ($count)';
  }

  @override
  String get teamAlertsViewAll => 'عرض الكل';

  @override
  String alertLate(String time) {
    return 'لم يسجّل حضوره – بدأ يوم العمل الساعة $time';
  }

  @override
  String alertBreak(int minutes) {
    return 'طلب استراحة لمدة $minutes دقيقة';
  }

  @override
  String get alertBreakAsked => 'طلب استراحة';

  @override
  String get alertEarlyCheckout => 'طلب الانصراف مبكراً';

  @override
  String get alertAbsence => 'أبلغ أنه لن يحضر إلى العمل';

  @override
  String get alertWaitingForYou => 'بانتظارك';

  @override
  String alertSentUp(String names) {
    return 'أُرسلت إلى $names';
  }

  @override
  String get alertHandled => 'تمت المعالجة';

  @override
  String get alertNoActionTaken => 'لم يُتخذ إجراء';

  @override
  String alertLevel(int level) {
    return 'المستوى $level';
  }

  @override
  String get alertActionTitle => 'الإجراء المتخذ';

  @override
  String get alertNotFound => 'لم يتم العثور على هذه المتابعة';

  @override
  String get alertOpenRequest => 'فتح الطلب';

  @override
  String get alertStepsTitle => 'من تم إبلاغه';

  @override
  String get alertTopReached =>
      'وصلت إلى أعلى مستوى – لا يوجد من يُبلَّغ بعد ذلك';

  @override
  String get alertDayOver => 'انتهى اليوم – لا مزيد من التذكيرات';

  @override
  String alertNextLevelAt(String time) {
    return 'إذا لم يُسجَّل إجراء، يُبلَّغ المستوى التالي الساعة $time';
  }

  @override
  String get alertOnlyTold => 'يمكن فقط لمن تم إبلاغهم تسجيل الإجراء.';

  @override
  String get alertWhatDone => 'ماذا فعلت؟';

  @override
  String get alertTaken => 'تم اتخاذ إجراء';

  @override
  String get alertPickAction => 'اختر الإجراء المتخذ';

  @override
  String get alertNoteRequired => 'اكتب ما تم القيام به';

  @override
  String get alertNoteLabel => 'تفاصيل (اختياري)';

  @override
  String get alertNoteNoAction => 'سبب عدم اتخاذ إجراء (اختياري)';

  @override
  String get alertSaved => 'تم الحفظ';

  @override
  String get alertDecideOnHome =>
      'للموافقة على الطلب نفسه أو رفضه، استخدم بطاقته في الصفحة الرئيسية – وهذا يغلق هذه المتابعة أيضاً.';

  @override
  String get alertAutoApproved => 'تمت الموافقة على الطلب';

  @override
  String get alertAutoRejected => 'تم رفض الطلب';

  @override
  String get alertAutoCancelled => 'سحب الموظف الطلب – لا يلزم شيء';

  @override
  String get presetCalled => 'اتصلت بالموظف';

  @override
  String get presetToldInAdvance => 'أبلغني مسبقاً';

  @override
  String get presetReminded => 'ذكّرته';

  @override
  String get presetTalked => 'تحدثت معه';

  @override
  String get presetAskedDocument => 'طلبت مستنداً (مثل تقرير طبي)';

  @override
  String get presetToHr => 'أحلته إلى الموارد البشرية';

  @override
  String get presetApproved => 'وافقت عليه';

  @override
  String get presetRejected => 'رفضته';

  @override
  String get presetOther => 'أخرى';

  @override
  String notifTeamAlertFirst(String name, String time) {
    return 'لم يسجّل $name حضوره بعد – بدأ يوم عمله الساعة $time. اضغط لتسجيل الإجراء المتخذ.';
  }

  @override
  String notifTeamAlertEscalated(
    int minutes,
    String name,
    String what,
    String first,
  ) {
    return 'لم يُتخذ إجراء بعد ($minutes دقيقة): $name – $what. أُبلغ $first أولاً. اضغط لاتخاذ إجراء.';
  }

  @override
  String get settingAlertEscalate => 'تصعيد المتابعات';

  @override
  String get settingAlertEscalateHelp =>
      'عندما يتأخر موظف أو يطلب استراحة أو انصرافاً مبكراً أو يبلغ عن غياب، يُبلَّغ من يتبع لهم. إذا لم يسجّل أي منهم إجراءً خلال هذه المدة، يُبلَّغ من فوقهم، وهكذا حتى أعلى مستوى.';

  @override
  String get alertNothingWaiting => 'لا يوجد شيء هنا';

  @override
  String get alertAutoCheckedIn =>
      'سجّل حضوره – تتابعه الموارد البشرية من خلال الحضور';

  @override
  String get alertLateClosesOnCheckIn =>
      'إذا سجّل حضوره، تُغلق هذه المتابعة تلقائياً ولا يُبلَّغ من هم أعلى – تتابع الموارد البشرية التأخير من خلال الحضور.';

  @override
  String alertWaitingFor(String names) {
    return 'بانتظار $names';
  }

  @override
  String get extraRoles => 'لديه أيضاً هذه الأدوار';

  @override
  String get extraRolesHelp =>
      'كل دور إضافي يضيف صفحاته وصلاحياته وإشعاراته. الدور الرئيسي أعلاه يحدد الصفحة الرئيسية وتتبع الموقع والحضور ولمن يتبع.';

  @override
  String get siteKind => 'نوع المكان';

  @override
  String get siteKindOffice => 'مكتب';

  @override
  String get siteKindWarehouse => 'مستودع';

  @override
  String get siteKindShowroom => 'صالة عرض';

  @override
  String get siteKindFactory => 'مصنع';

  @override
  String get radiusSmallNote =>
      'تحت 100 م يرصد الجوال الوصول عند نحو 100 م، ويبقى تسجيل الحضور بحاجة إلى موقع GPS داخل نصف القطر.';

  @override
  String get registeredFrom => 'سُجّل من';

  @override
  String get registeredFromUnknown =>
      'غير مسجّل: تم التسجيل قبل 12 نوفمبر 2026 أو من إصدار أقدم للتطبيق.';

  @override
  String registeredFromIp(String ip) {
    return 'عنوان IP ‏$ip';
  }

  @override
  String get registeredFromEmulator => 'محاكي وليس جوالاً حقيقياً';

  @override
  String registeredFromApp(String version) {
    return 'التطبيق $version';
  }

  @override
  String get registeredFromWeb => 'متصفح الويب';

  @override
  String get employmentContract => 'عقد العمل';

  @override
  String get contractNone => 'لم يُرفع عقد بعد.';

  @override
  String get contractUpload => 'رفع العقد';

  @override
  String get contractReplace => 'استبدال';

  @override
  String get contractOpen => 'فتح';

  @override
  String contractUploadedOn(String date) {
    return 'رُفع في $date';
  }

  @override
  String get contractCardHint =>
      'عند رفع العقد تُقرأ منه الرواتب والبدلات إلى كشف الرواتب وتُقفل: لا يغيّرها إلا عقد جديد.';

  @override
  String get contractReading => 'جارٍ قراءة العقد…';

  @override
  String contractReviewTitle(String name) {
    return 'الراتب من العقد · $name';
  }

  @override
  String get contractReviewHint =>
      'المبالغ المحددة تحدّث الراتب. راجعها مع العقد قبل الحفظ.';

  @override
  String get contractNothingFound =>
      'تعذّرت قراءة أي مبالغ من هذا العقد. أدخلها أدناه أو احفظ الملف فقط.';

  @override
  String get contractUnreadable =>
      'تعذّرت قراءة نص من هذا الملف (الصور والصفحات الممسوحة تُقرأ في تطبيق الجوال فقط). أدخل المبالغ أدناه أو احفظ الملف فقط.';

  @override
  String contractTotalMismatch(String total, String parts) {
    return 'إجمالي العقد ($total) لا يطابق المبالغ المقروءة ($parts).';
  }

  @override
  String get contractYearly => 'مكتوب كمبلغ سنوي، مقسوم على 12';

  @override
  String get contractPercent => 'نسبة من الراتب الأساسي';

  @override
  String contractNow(String amount) {
    return 'حالياً $amount';
  }

  @override
  String get contractOthersReplace =>
      'البدلات الأخرى المحددة تحل محل البدلات الحالية.';

  @override
  String get contractAddOther => 'إضافة بدل';

  @override
  String get contractSaved => 'حُفظ العقد وحُدّث الراتب';

  @override
  String get contractSavedFileOnly => 'حُفظ العقد';

  @override
  String get salaryFromContract => 'من عقد العمل';

  @override
  String get salaryLockedHint =>
      'المبالغ المقفلة مأخوذة من عقد العمل. ارفع عقداً جديداً لتغييرها.';

  @override
  String get roleForkliftDriver => 'سائق رافعة شوكية';

  @override
  String atTheSiteCount(int n) {
    return 'في الموقع ($n)';
  }

  @override
  String outsideTheSiteCount(int n) {
    return 'خارج الموقع ($n)';
  }

  @override
  String issueIdExpired(int n) {
    return 'هوية منتهية ($n)';
  }

  @override
  String issueIdExpiring(int n) {
    return 'هوية تنتهي قريباً ($n)';
  }

  @override
  String issueMissingDetails(int n) {
    return 'بيانات ناقصة ($n)';
  }

  @override
  String issueNoSalary(int n) {
    return 'بدون راتب ($n)';
  }

  @override
  String issueNoContract(int n) {
    return 'بدون عقد ($n)';
  }

  @override
  String issueNoInsurance(int n) {
    return 'بدون تأمين صحي ($n)';
  }

  @override
  String missingDetailsList(String items) {
    return 'ناقص: $items';
  }

  @override
  String get contractColumn => 'العقد';

  @override
  String get idColumn => 'الإقامة / الهوية';

  @override
  String get projects => 'المشاريع';

  @override
  String get addProject => 'إضافة مشروع';

  @override
  String get editProject => 'تعديل المشروع';

  @override
  String get searchProjects => 'البحث في المشاريع';

  @override
  String get ledByMe => 'بقيادتي';

  @override
  String get noProjectsYet => 'لا توجد مشاريع بعد.';

  @override
  String get noMatches => 'لا توجد نتائج.';

  @override
  String get projectNotFound => 'هذا المشروع لم يعد موجوداً.';

  @override
  String get projectStageInitiated => 'بدأ';

  @override
  String get projectStageSamples => 'تم تقديم العينات';

  @override
  String get projectStageApproved => 'معتمد';

  @override
  String get projectStageRejected => 'مرفوض';

  @override
  String get projectStage => 'المرحلة';

  @override
  String get projectDetails => 'المشروع';

  @override
  String get projectName => 'اسم المشروع';

  @override
  String get contractingCompany => 'شركة المقاولات';

  @override
  String get projectLead => 'قائد المشروع';

  @override
  String get change => 'تغيير';

  @override
  String get addedBy => 'أضافه';

  @override
  String get projectLocation => 'الموقع';

  @override
  String get projectNoLocation => 'لا يوجد موقع بعد';

  @override
  String get projectLocationLater => 'غير محدد – يمكن إضافته لاحقاً.';

  @override
  String get clearLocationButton => 'إزالة الموقع';

  @override
  String get designerAndContact => 'المصمم وجهة الاتصال';

  @override
  String get designerAndContactOptional => 'المصمم وجهة الاتصال (اختياري)';

  @override
  String get designerName => 'اسم المصمم';

  @override
  String get designerPhone => 'هاتف المصمم';

  @override
  String get designerEmail => 'بريد المصمم';

  @override
  String get contactPhone => 'هاتف جهة الاتصال';

  @override
  String get linkClients => 'ربط عملاء';

  @override
  String get searchClients => 'البحث عن عملاء';

  @override
  String get typeToSearchClients => 'اكتب اسم العميل للبحث عنه.';

  @override
  String get noClientsLinked => 'لا يوجد عملاء مرتبطون بعد.';

  @override
  String get clientNotYours => 'عميل لدى مندوب آخر';

  @override
  String get materialsFromCollection => 'مواد من مجموعتنا';

  @override
  String get material => 'المادة';

  @override
  String get addMaterial => 'إضافة مادة';

  @override
  String get materialProposed => 'مقترحة';

  @override
  String get materialApproved => 'معتمدة';

  @override
  String get markApproved => 'اعتماد';

  @override
  String get markProposed => 'إرجاع إلى مقترحة';

  @override
  String get noMaterialsYet => 'لا توجد مواد بعد.';

  @override
  String get materialsEmpty =>
      'لا توجد منتجات بعد – اطلب من مدير المبيعات استيرادها من أودو.';

  @override
  String get materialsEmptyAdmin =>
      'لا توجد منتجات بعد – استوردها من الإعدادات ← الاستيراد ← المنتجات.';

  @override
  String get removedMaterial => 'مادة محذوفة';

  @override
  String get samplesSubmitted => 'العينات المقدمة';

  @override
  String get recordSamples => 'تسجيل عينات';

  @override
  String get otherSample => 'أخرى (صف العينة)';

  @override
  String get sampleDescription => 'ما الذي تم تقديمه';

  @override
  String get noSamplesYet => 'لم تقدم عينات بعد.';

  @override
  String get projectHistory => 'السجل';

  @override
  String get changeProjectLead => 'تغيير قائد المشروع';

  @override
  String get deleteProject => 'حذف المشروع';

  @override
  String get deleteProjectBody =>
      'سيتم حذف المشروع وموادّه وعيّناته. يبقى العملاء.';

  @override
  String get chooseProjects => 'اختيار مشاريع';

  @override
  String get projectFilterHelp =>
      'يعرض العملاء المرتبطين بالمشاريع أو المراحل المختارة.';

  @override
  String get noProjectsForClient => 'غير مرتبط بأي مشروع.';

  @override
  String projectLeadIs(String name) {
    return 'القائد: $name';
  }

  @override
  String materialsCount(int count) {
    return '$count مواد';
  }

  @override
  String samplesCount(int count) {
    return '$count عينات';
  }

  @override
  String moveProjectToStage(String stage) {
    return 'النقل إلى \"$stage\"؟';
  }

  @override
  String projectMovedTo(String stage) {
    return 'تغيرت المرحلة إلى $stage';
  }

  @override
  String deleteProjectQ(String name) {
    return 'حذف $name؟';
  }

  @override
  String linkedClientsCount(int count) {
    return 'العملاء ($count)';
  }

  @override
  String leadChanged(String from, String to) {
    return 'القائد: $from ← $to';
  }

  @override
  String get importData => 'الاستيراد';

  @override
  String get importDataSubtitle => 'العملاء ومواقعهم وغيرها من أودو / إكسل';

  @override
  String get importHubHelp =>
      'اختر ما تريد استيراده. يعرض كل استيراد معاينة للتغييرات قبل الحفظ.';

  @override
  String get importClientsSubtitle =>
      'ملف جهات الاتصال من أودو (إكسل / CSV): يضيف عملاء جدداً ويحدّث الموجودين';

  @override
  String get importLocationsTitle => 'مواقع العملاء';

  @override
  String get importLocationsSubtitle =>
      'اسم العميل (أو الرقم الضريبي) + الموقع: يحدّث مواقع العملاء الموجودين';

  @override
  String get importProducts => 'المنتجات';

  @override
  String get designerOffice => 'مكتب التصميم';

  @override
  String get designerOffices => 'مكاتب التصميم';

  @override
  String get consultant => 'الاستشاري';

  @override
  String get consultants => 'الاستشاريون';

  @override
  String get contractors => 'شركات المقاولات';

  @override
  String get addContractor => 'إضافة شركة مقاولات';

  @override
  String get addDesignerOffice => 'إضافة مكتب تصميم';

  @override
  String get addConsultant => 'إضافة استشاري';

  @override
  String get noContactsYet => 'لا توجد جهات اتصال بعد';

  @override
  String get addContact => 'إضافة جهة اتصال';

  @override
  String get editContact => 'تعديل جهة الاتصال';

  @override
  String get contactName => 'الاسم';

  @override
  String get contactTitle => 'المسمى الوظيفي / الدور';

  @override
  String get products => 'المنتجات';

  @override
  String get searchProducts => 'البحث في المنتجات ورموز الألوان والألوان';

  @override
  String get noProductsYet =>
      'لا توجد منتجات بعد – يستوردها مدير المبيعات من أودو (الإعدادات ← الاستيراد ← المنتجات).';

  @override
  String get productsWithoutDecor => 'الإكسسوارات ومنتجات أخرى';

  @override
  String get productPanels => 'ألواح';

  @override
  String get productEdgeBands => 'أشرطة الحواف';

  @override
  String get productLaminates => 'لامينيت';

  @override
  String get productSamples => 'عينات';

  @override
  String get productAccessories => 'إكسسوارات';

  @override
  String get chooseDecor => 'اختر الديكور';

  @override
  String get searchDecors => 'رمز اللون أو اللون أو المنتج';

  @override
  String get anyProductOfDecor => 'الديكور (بدون منتج محدد)';

  @override
  String get otherDecor => 'ديكور آخر';

  @override
  String get importProductsSubtitle =>
      'ملف \"Product Variant\" من أودو (CSV / إكسل): مجموعتنا حسب الديكور مع الأسعار';

  @override
  String get productImportHelp =>
      'في أودو: المبيعات ← المنتجات ← متغيرات المنتج، حدد الكل، تصدير (CSV أو إكسل). الاسم مطلوب؛ يُستخدم رمز اللون (= الديكور) واللون وسعر البيع ووحدة القياس؛ يتم تجاهل المخزون والقيمة الإجمالية. أضف \"المرجع الداخلي\" إلى التصدير ليبقى المنتج مطابقاً إذا تغير اسمه. تُستبعد الآلات وعناصر الاختبار. لا يُحذف شيء.';

  @override
  String get productImportNoRef =>
      'لا يحتوي هذا الملف على عمود المرجع الداخلي، لذا تتم المطابقة بالاسم: المنتج الذي يتغير اسمه في أودو سيُضاف كمنتج جديد.';

  @override
  String get productImportNewList => 'منتجات جديدة';

  @override
  String get productImportUpdatedList => 'منتجات تغيرت';

  @override
  String get productImportExcluded => 'مستبعدة (آلات، عناصر اختبار)';

  @override
  String get productImportDuplicates => 'صفوف مكررة (تُستورد مرة واحدة)';

  @override
  String get productImportNotInFile =>
      'موجودة في التطبيق وليست في هذا الملف (تبقى)';

  @override
  String productImportNew(int count) {
    return '$count جديد';
  }

  @override
  String productImportUpdated(int count) {
    return '$count تغيّر';
  }

  @override
  String productImportUnchanged(int count) {
    return '$count بدون تغيير';
  }

  @override
  String decorsCount(int count) {
    return '$count ديكور';
  }

  @override
  String productsCount(int count) {
    return '$count منتج';
  }

  @override
  String productImportSave(int count) {
    return 'حفظ $count منتج';
  }

  @override
  String productImportDone(int added, int updated) {
    return 'تم استيراد المنتجات: $added جديد، $updated تغيّر';
  }

  @override
  String get selectClientsToPlan => 'تحديد عدة عملاء لإضافتهم إلى خطتك';

  @override
  String get planSelectedOwnHint =>
      'تُضاف إلى خطتك لذلك اليوم وتنتظر موافقة مدير الحسابات.';

  @override
  String get recentProjects => 'أحدث المشاريع';

  @override
  String viewAllCount(int count) {
    return 'عرض الكل ($count)';
  }

  @override
  String get kamTeamColumn => 'زيارات ومكالمات الفريق';

  @override
  String kamTeamMembers(int count) {
    return '$count أعضاء';
  }

  @override
  String get trackedLive => 'يتم تتبعه مباشرة';

  @override
  String get notTrackedLive => 'لا يتم تتبعه';

  @override
  String get notTrackedLiveRecorded =>
      'لا يتم تتبعه مباشرة · يُسجَّل الموقع للحضور';

  @override
  String get trackingSetForPerson => 'مضبوط لهذا الشخص (ليس الافتراضي لدوره)';

  @override
  String get trackLiveLocation => 'تتبع الموقع مباشرة';

  @override
  String get trackingRoleDefaultOn => 'مفعّل كما لكل من لديه هذا الدور';

  @override
  String get trackingRoleDefaultOff => 'متوقف كما لكل من لديه هذا الدور';

  @override
  String get trackingTurnedOnForPerson =>
      'مفعّل لهذا الشخص (دوره لا يُتتبع عادة)';

  @override
  String get trackingTurnedOffForPerson =>
      'متوقف لهذا الشخص (دوره يُتتبع عادة)';

  @override
  String get notTrackedHelp =>
      'لا تتم مشاركة موقعه. يحتاج هاتفه إلى فتح التطبيق مرة بعد هذا التغيير.';

  @override
  String get notTrackedRecordedHelp =>
      'لا تتم المشاركة مباشرة. إذا كان يسجل الحضور فما زال موقعه يُسجَّل من 08:00 إلى 18:00 لفحوصات الحضور.';

  @override
  String get trackingOnForPersonHelp =>
      'يظهر في التتبع المباشر وسجل المسار مثل فريق المبيعات؛ يطلب هاتفه إذن الموقع \"طوال الوقت\" ويشاركه في الساعات أدناه. تُبلَّغ مشاكل التتبع والهواتف التي لا ترد إلى مديري المبيعات.';

  @override
  String get trackingBackToRole => 'العودة إلى افتراضي الدور';

  @override
  String get liveLocationTracking => 'تتبع الموقع المباشر';

  @override
  String clientBreakdownTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عميل',
      one: 'عميل واحد',
    );
    return '$_temp0 · حسب النوع والوسم';
  }

  @override
  String get noTag => 'بدون وسم';

  @override
  String get leaveNotesLabel => 'ملاحظات (اختياري)';

  @override
  String get leaveNotesHelp =>
      'سيرى هذه الملاحظة الموظف ومن يوافق بعدك (مثل الموارد البشرية) والمطّلعون على الطلب.';

  @override
  String get leaveEarlierNotes => 'ملاحظات الموافقات السابقة';

  @override
  String leaveNoteFrom(String name, String note) {
    return 'ملاحظة من $name: «$note»';
  }

  @override
  String get clientBreakdownShow => 'الأنواع والوسوم';

  @override
  String get clientBreakdownHide => 'إخفاء الدليل';

  @override
  String get alsoVisitedBy => 'يزوره أيضاً';

  @override
  String get addVisitor => 'اطلب من شخص زيارته';

  @override
  String get allLocations => 'كل المواقع';

  @override
  String get visitorLocationsGone => 'حُذفت مواقعه';

  @override
  String visitingForOwner(String owner) {
    return 'تزور هذا العميل نيابة عن $owner';
  }

  @override
  String get visitorHelp =>
      'يرى المواقع المحددة فقط لهذا العميل، ويمكنه تسجيل الزيارة والمكالمات والكتالوجات هناك. تُحتسب الزيارات له، ويُبلَّغ مندوب العميل. يبقى العميل مع مندوبه.';

  @override
  String addToPlanOfToday(String name) {
    return 'أضف إلى خطة $name اليوم';
  }

  @override
  String addedToPlanOf(String name) {
    return 'أُضيف إلى خطة $name لليوم';
  }

  @override
  String notifClientVisitAssigned(String name, String client, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مواقع',
      one: 'موقع واحد',
    );
    return 'طلب منك $name زيارة $client ($_temp0)';
  }

  @override
  String notifClientVisitAssignedAll(String name, String client) {
    return 'طلب منك $name زيارة $client';
  }

  @override
  String notifClientVisitedByOther(String name, String client) {
    return 'زار $name عميلك $client';
  }

  @override
  String notifClientCalledByOther(String name, String client) {
    return 'اتصل $name بعميلك $client';
  }

  @override
  String get visitorLinkedClients => 'الشركات والمعارض المرتبطة';

  @override
  String locationsCount(int count) {
    return '$count مواقع';
  }

  @override
  String get locationName => 'الاسم (اختياري)';

  @override
  String get locationNameHelp => 'للتمييز بين المواقع، مثل \"معرض العليا\"';

  @override
  String visitedByPeople(String names) {
    return 'يزوره $names';
  }

  @override
  String get askToVisit => 'اطلب الزيارة';

  @override
  String askToVisitSummary(int clients, int locations) {
    String _temp0 = intl.Intl.pluralLogic(
      clients,
      locale: localeName,
      other: '$clients عملاء',
      one: 'عميل واحد',
    );
    String _temp1 = intl.Intl.pluralLogic(
      locations,
      locale: localeName,
      other: '$locations مواقع',
      one: 'موقع واحد',
    );
    return '$_temp0 · $_temp1 محددة';
  }

  @override
  String askToVisitSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عملاء مستبعدون',
      one: 'عميل واحد مستبعد',
    );
    return '$_temp0: لا يمكنك تعيين زوار لهم';
  }

  @override
  String askToVisitOwnSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منهم',
      one: 'واحد منهم',
    );
    return '$_temp0 له أصلاً ويبقى كما هو';
  }

  @override
  String get askToVisitNotAllowed => 'لا يمكنك تعيين زوار لهؤلاء العملاء';

  @override
  String askToVisitDone(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عملاء',
      one: 'عميلاً واحداً',
    );
    return 'يزور $name الآن $_temp0';
  }

  @override
  String get endOvertime => 'إنهاء العمل الإضافي';

  @override
  String get checkOutLastJob => 'غادر آخر مكان عمل (عمل إضافي خارج الموقع)';

  @override
  String fieldOvertimeQuestion(String time) {
    return 'انتهى دوامك الساعة $time – هل ما زلت تعمل؟';
  }

  @override
  String fieldOvertimeConfirmHelp(String time) {
    return 'لست في المنزل، لذلك يُسجَّل عملك الإضافي من الساعة $time. أكّد أنك تعمل، واضغط «إنهاء العمل الإضافي» عند الانتهاء. طريق العودة إلى المنزل لا يُحتسب.';
  }

  @override
  String fieldOvertimeStartHelp(String time) {
    return 'تعمل خارج الموقع؟ ابدأ العمل الإضافي – يُحتسب من الساعة $time حتى تضغط «إنهاء العمل الإضافي». حدّد موقع منزلك ليُنهيه التطبيق عند وصولك إلى المنزل.';
  }

  @override
  String get imWorking => 'نعم، أعمل';

  @override
  String get notWorking => 'لا أعمل';

  @override
  String fieldOvertimeRunning(String time) {
    return 'عمل إضافي خارج الموقع منذ $time – اضغط «إنهاء العمل الإضافي» عند الانتهاء';
  }

  @override
  String notifFieldOvertime(String name, String time) {
    return '$name ما زال يعمل خارج الموقع بعد نهاية الدوام ($time) – يُسجَّل العمل الإضافي';
  }

  @override
  String notifFieldOvertimeAsk(String time) {
    return 'انتهى دوامك الساعة $time ولست في المنزل – يُسجَّل عملك الإضافي. أكّد أنك تعمل.';
  }

  @override
  String notifFieldOvertimeStartAsk(String time) {
    return 'انتهى دوامك الساعة $time. هل ما زلت تعمل؟ ابدأ العمل الإضافي من التطبيق.';
  }

  @override
  String get fieldOvertimeNotConfirmed =>
      'خارج الموقع · لم يؤكده الموظف – راجع سجل المسار قبل الاعتماد';

  @override
  String get fieldOvertimeConfirmed => 'خارج الموقع · أكّده الموظف';

  @override
  String get workFromHome => 'العمل من المنزل';

  @override
  String wfhCounts(String ratio) {
    return 'كل $ratio أيام عمل من المنزل تُحتسب يوماً واحداً من الإجازة السنوية';
  }

  @override
  String get wfhNote =>
      'يجب على الموظفين العاملين من المنزل أن يكونوا متاحين على Microsoft Teams من الساعة 8:00 صباحاً حتى 5:00 مساءً يومياً، وأن يكون لديهم اتصال بالإنترنت طوال الوقت.';

  @override
  String wfhDaysCount(String workDays, String days) {
    return '$workDays أيام عمل من المنزل = $days أيام من الإجازة السنوية';
  }

  @override
  String get wfhRatioTitle => 'العمل من المنزل';

  @override
  String wfhRatioValue(String ratio) {
    return '$ratio أيام عمل من المنزل = يوم واحد من الإجازة السنوية';
  }

  @override
  String get wfhRatioLabel => 'أيام العمل من المنزل لكل يوم إجازة سنوية';

  @override
  String get wfhRatioHelp =>
      'مثلاً 2: يومان من العمل من المنزل يُحتسبان يوماً واحداً من الإجازة السنوية. يُطبّق على الطلبات المرسلة بعد التغيير.';

  @override
  String get wfhRatioRange => 'بين 1 و10';

  @override
  String get dayWorkingFromHome => 'يعمل من المنزل · في إجازة';

  @override
  String get wfhLegend => 'العمل من المنزل';

  @override
  String wfhDaysInMonth(int count) {
    return 'منها $count من المنزل';
  }

  @override
  String get clientBreakdownHeading => 'العملاء حسب النوع والوسم';

  @override
  String clientBreakdownWho(int count, String who) {
    return '$count عميل · $who';
  }

  @override
  String get askToVisitAddToPlan => 'أضفها أيضاً إلى خطة الزيارات';

  @override
  String askToVisitPlanned(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أضيف $count عملاء',
      one: 'أضيف عميل واحد',
    );
    return '$_temp0 إلى خطة $name';
  }

  @override
  String get visitsCalendar => 'تقويم الزيارات';

  @override
  String get visitKind => 'زيارة';

  @override
  String calVisitsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count زيارات',
      one: 'زيارة واحدة',
    );
    return '$_temp0';
  }

  @override
  String calCallsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مكالمات',
      one: 'مكالمة واحدة',
    );
    return '$_temp0';
  }

  @override
  String calTargetLine(int done, int target) {
    return '$done من الهدف $target';
  }

  @override
  String calFieldDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أيام في الميدان',
      one: 'يوم واحد في الميدان',
    );
    return '$_temp0';
  }

  @override
  String calClientsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عملاء',
      one: 'عميل واحد',
    );
    return '$_temp0';
  }

  @override
  String get kamMeetings => 'اجتماعات مديري الحسابات';

  @override
  String get kamMeeting => 'اجتماع';

  @override
  String get kamMeetingsTab => 'الاجتماعات';

  @override
  String get kamTasksTab => 'المهام';

  @override
  String get kamMyTasksTab => 'مهامي';

  @override
  String get kamNewMeeting => 'اجتماع جديد';

  @override
  String get kamEditMeeting => 'تعديل الاجتماع';

  @override
  String get kamAllKams => 'كل مديري الحسابات';

  @override
  String get kamLabel => 'مدير الحساب';

  @override
  String get kamPickKam => 'اختر مدير الحساب';

  @override
  String get kamMeetingTime => 'موعد الاجتماع';

  @override
  String get kamConclusion => 'خلاصة الاجتماع';

  @override
  String get kamConclusionHelp =>
      'ما تمت مناقشته والاتفاق عليه. يمكن إضافتها بعد الاجتماع.';

  @override
  String get kamNoConclusion => 'لم تُكتب خلاصة بعد.';

  @override
  String get kamTaskHint => 'مهمة لمدير الحساب';

  @override
  String get kamTaskAddDue => 'تاريخ الاستحقاق (اختياري)';

  @override
  String get kamTaskNoDue => 'بدون تاريخ استحقاق';

  @override
  String get kamTaskAlreadyDone => 'منجزة';

  @override
  String get kamTaskRemove => 'حذف المهمة';

  @override
  String get kamAddTask => 'إضافة مهمة';

  @override
  String get kamTaskMarkDone => 'تم الإنجاز';

  @override
  String get kamTaskComment => 'تعليق';

  @override
  String get kamTaskCommentHelp => 'مطلوب: ما الذي تم إنجازه والنتيجة.';

  @override
  String get kamTaskCommentRequired => 'اكتب تعليقًا لتأكيد الإنجاز';

  @override
  String get kamTaskDoneSaved => 'تم تأكيد إنجاز المهمة';

  @override
  String get kamTaskReopen => 'إعادة فتح';

  @override
  String get kamMeetingUpcoming => 'اجتماع قادم';

  @override
  String get kamUpcoming => 'قادم';

  @override
  String get kamNoMeetings => 'لا توجد اجتماعات بعد.';

  @override
  String get kamNoMeetingsManager =>
      'لا توجد اجتماعات بعد. اضغط \"اجتماع جديد\" لتحديد اجتماع.';

  @override
  String get kamNoTasks => 'لا توجد مهام.';

  @override
  String get kamNoOpenTasks => 'لا توجد مهام مفتوحة.';

  @override
  String get kamMeetingNotFound => 'تم حذف هذا الاجتماع أو لا يمكنك فتحه.';

  @override
  String get kamDeleteMeeting => 'حذف الاجتماع؟';

  @override
  String kamTaskOverdue(String date) {
    return 'متأخرة منذ $date';
  }

  @override
  String kamTaskDue(String date) {
    return 'مستحقة $date';
  }

  @override
  String kamTaskDoneOn(String date) {
    return 'أُنجزت $date';
  }

  @override
  String kamMeetingBy(String name) {
    return 'حدده $name';
  }

  @override
  String kamTasksDoneOf(int done, int total) {
    return '$done من $total منجزة';
  }

  @override
  String kamOpenTasks(int count) {
    return 'مهام مفتوحة ($count)';
  }

  @override
  String kamAllTasks(int count) {
    return 'الكل ($count)';
  }

  @override
  String kamUpcomingMeetings(int count) {
    return 'القادمة ($count)';
  }

  @override
  String kamPastMeetings(int count) {
    return 'الاجتماعات السابقة ($count)';
  }

  @override
  String kamDeleteMeetingConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مهام',
      one: 'مهمته',
    );
    return 'سيتم حذف الاجتماع و$_temp0.';
  }

  @override
  String notifKamMeeting(String name, String day, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: ' مع $count مهام',
      one: ' مع مهمة واحدة',
      zero: '',
    );
    return 'حدد $name اجتماعًا معك بتاريخ $day$_temp0';
  }

  @override
  String notifKamTasksAdded(String name, int count, String day) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مهام',
      one: 'مهمة',
    );
    return 'أضاف $name $_temp0 إلى اجتماعك بتاريخ $day';
  }

  @override
  String notifKamTaskDone(String name, String task, String comment) {
    return 'أنهى $name «$task»: «$comment»';
  }

  @override
  String get overtimeRecordedKind => 'تسجيل البقاء بعد الدوام';

  @override
  String get overtimeAssignedKind => 'تخصيص ساعات (السائقون)';

  @override
  String get overtimeRecordedHelp =>
      'يُسجَّل الوقت الذي يبقونه بعد نهاية الدوام عملاً إضافياً وينتظر الموافقة.';

  @override
  String get overtimeAssignedHelp =>
      'للسائقين فقط. الساعات التي تخصّصها هي عملهم الإضافي في ذلك اليوم، معتمدة فوراً وتُحتسب حتى دون تسجيل حضور. البقاء بعد الدوام في ذلك اليوم لا يُسجَّل عملاً إضافياً.';

  @override
  String get overtimeAssignedHoursLabel => 'ساعات العمل الإضافي';

  @override
  String overtimeAssignedHours(String hours) {
    return 'مخصّص: $hours';
  }

  @override
  String overtimeAssignedToday(String name, String hours) {
    return 'خصّص لك $name $hours عملاً إضافياً اليوم – البقاء بعد الدوام لا يُسجَّل عملاً إضافياً';
  }

  @override
  String notifOvertimeAssigned(String name, String date, String hours) {
    return 'خصّص لك $name $hours عملاً إضافياً يوم $date – البقاء بعد الدوام في ذلك اليوم لا يُسجَّل عملاً إضافياً';
  }

  @override
  String get announcements => 'الإعلانات';

  @override
  String get announcement => 'إعلان';

  @override
  String get announcementNew => 'إعلان جديد';

  @override
  String get announcementTitle => 'العنوان';

  @override
  String get announcementMessage => 'الرسالة';

  @override
  String get announcementMustRead => 'يجب قراءته';

  @override
  String get announcementMustReadHelp =>
      'يغطي التطبيق حتى يمرّر الشخص إلى النهاية ويضغط «قرأت هذا»';

  @override
  String get announcementOptionalHelp =>
      'يظهر مرة واحدة كنافذة منبثقة ويمكن إغلاقه';

  @override
  String get announcementPhonesNote =>
      'تصل الهواتف إشعارات فورية الآن؛ وتظهر النافذة المنبثقة على الهواتف بعد التحديث القادم للتطبيق. على الموقع تظهر فوراً.';

  @override
  String announcementSendTo(int count) {
    return 'إلى الجميع ($count شخصاً)';
  }

  @override
  String announcementConfirm(int count) {
    return 'إرسال هذا الإعلان إلى $count شخصاً؟ لا يمكن تغييره بعد الإرسال.';
  }

  @override
  String announcementSent(int count) {
    return 'أُرسل إلى $count شخصاً';
  }

  @override
  String announcementReadBy(int read, int total) {
    return 'قرأه $read من $total';
  }

  @override
  String get announcementRead => 'قرأه';

  @override
  String get announcementNotRead => 'لم يقرأه بعد';

  @override
  String get announcementNone => 'لم تُرسل أي إعلانات بعد';

  @override
  String announcementFrom(String name) {
    return 'إعلان من $name';
  }

  @override
  String get announcementIHaveRead => 'قرأت هذا';

  @override
  String get announcementScrollHint => 'مرّر إلى النهاية للمتابعة';

  @override
  String announcementsWaiting(int count) {
    return '$count للقراءة';
  }

  @override
  String get announcementDeleteTitle => 'حذف الإعلان؟';

  @override
  String get announcementDeleteBody => 'من لم يقرأه بعد لن يراه بعد الآن.';

  @override
  String get announcementSendToLabel => 'إرسال إلى';

  @override
  String get announcementPeople => 'أشخاص';

  @override
  String announcementRecipientCount(int count) {
    return 'سيستلمه $count شخصاً';
  }

  @override
  String announcementToEveryone(int count) {
    return 'الجميع ($count شخصاً)';
  }

  @override
  String announcementToDepartments(String departments, int count) {
    return '$departments ($count شخصاً)';
  }

  @override
  String announcementToPeople(String names) {
    return '$names';
  }

  @override
  String get announcementEnglish => 'الإنجليزية';

  @override
  String get announcementArabic => 'العربية';

  @override
  String get announcementLanguageHelp =>
      'اكتبه بالإنجليزية أو العربية أو كلتيهما. يستلم كل شخص اللغة المضبوطة على هاتفه / التطبيق؛ وإذا كتبت لغة واحدة فقط يستلمها الجميع بها.';

  @override
  String get announcementNoText => 'اكتب العنوان والرسالة بلغة واحدة على الأقل';

  @override
  String announcementPushed(int sent, int people) {
    return 'تم إرسال الإشعار إلى $sent هاتف لـ $people شخص';
  }

  @override
  String announcementNoPhone(int count) {
    return '$count لم يصلهم الإشعار – سيرونه عند فتح التطبيق';
  }

  @override
  String get announcementNoPhoneTag => 'لم يصل إلى هاتفه';

  @override
  String get announcementPushPending => 'جارٍ إرسال الإشعار…';

  @override
  String announcementRemind(int count) {
    return 'ذكّر $count لم يقرؤوه';
  }

  @override
  String announcementRemindConfirm(int count) {
    return 'إرسال الإعلان مرة أخرى إلى $count لم يقرؤوه؟';
  }

  @override
  String get announcementReminderSent => 'تم إرسال التذكير';

  @override
  String announcementReminders(int count, String date) {
    return 'التذكيرات المرسلة: $count · آخرها $date';
  }

  @override
  String get changeLeave => 'تعديل الإجازة';

  @override
  String get changeLeaveHelp =>
      'صحّح هذه الإجازة الموافق عليها. يُعاد حساب الرصيد من النوع والتواريخ والأيام الجديدة، ويُبلَّغ الموظف.';

  @override
  String get changeLeaveReason => 'سبب التعديل (مطلوب)';

  @override
  String get cancelApprovedLeave => 'إلغاء هذه الإجازة';

  @override
  String get cancelApprovedLeaveHelp =>
      'لن تُحتسب الإجازة بعد الآن: تعود أيامها إلى الرصيد ولا تظهر كإجازة في الحضور. تبقى في السجل كإجازة ملغاة، ويُبلَّغ الموظف.';

  @override
  String get leaveChangesTitle => 'تعديلات بعد الموافقة';

  @override
  String leaveChangedBy(String name) {
    return 'عدّلها $name';
  }

  @override
  String leaveCancelledBy(String name) {
    return 'ألغاها $name';
  }

  @override
  String leaveWasBefore(String before) {
    return 'كانت: $before';
  }

  @override
  String get absenceLeaveChangeThere =>
      'هذه الإجازة ناتجة عن غياب مُبلَّغ عنه – عدّلها من صفحة الغياب.';

  @override
  String notifLeaveChangedByHr(String name) {
    return 'عدّل $name إجازتك الموافق عليها';
  }

  @override
  String notifLeaveCancelledByHr(String name) {
    return 'ألغى $name إجازتك الموافق عليها';
  }

  @override
  String get changeAbsenceDecision => 'تغيير القرار';

  @override
  String get absenceChangeWarning =>
      'يحل هذا محل القرار السابق (والإجازة الناتجة عنه)، ويُبلَّغ الموظف.';

  @override
  String get absenceEarlierDecisions => 'قرارات سابقة';

  @override
  String absenceChangedBy(String name, String time) {
    return 'غيّره $name $time';
  }

  @override
  String get absenceWeather => 'الطقس / الطرق';

  @override
  String get asExcusedLeave => 'غياب بعذر (لا يُخصم)';

  @override
  String get loansTab => 'السلف والقروض';

  @override
  String get loanKindAdvance => 'سلفة على الراتب';

  @override
  String get loanKindLoan => 'قرض';

  @override
  String get loanKindOther => 'دفعة أخرى';

  @override
  String get loanStatusPending => 'بانتظار موافقة المدير العام';

  @override
  String get loanStatusRejected => 'رفضه المدير العام';

  @override
  String get loanStatusCancelled => 'ملغاة';

  @override
  String get loanPaidOff => 'مسدَّدة بالكامل';

  @override
  String get loanFilterActive => 'قيد السداد';

  @override
  String get loanFilterClosed => 'مرفوضة / ملغاة';

  @override
  String loanRemaining(String amount) {
    return 'المتبقي $amount ريال';
  }

  @override
  String loanRepaid(String amount) {
    return 'المسدَّد $amount ريال';
  }

  @override
  String loanPaymentsRange(int count, String from, String to) {
    return '$count دفعات · $from – $to';
  }

  @override
  String loanDueInMonth(String month, String amount) {
    return 'يُخصم في $month: $amount ريال';
  }

  @override
  String loanOutstanding(String amount) {
    return 'المتبقي للسداد: $amount ريال';
  }

  @override
  String get noLoans => 'لا توجد سلف أو قروض';

  @override
  String loansWaitingForYou(int count) {
    return 'سلف وقروض بانتظار موافقتك ($count)';
  }

  @override
  String get loanApproveTitle => 'الموافقة على هذه السلفة / القرض؟';

  @override
  String get loanRejectTitle => 'رفض هذه السلفة / القرض؟';

  @override
  String get loanCancelTitle => 'إلغاء هذه السلفة / القرض؟';

  @override
  String get loanCancelBody => 'لن يُخصم شيء بعد الآن، وتبقى في السجل.';

  @override
  String get loanCancel => 'إلغاء السلفة / القرض';

  @override
  String get loanDeleteTitle => 'حذف هذه السلفة / القرض؟';

  @override
  String get loanNothingDeducted => 'لا يُخصم شيء قبل موافقة المدير العام.';

  @override
  String get loanNotOwnApproval => 'يوافق مدير عام آخر على سلفتك أو قرضك.';

  @override
  String get loanReason => 'السبب';

  @override
  String get loanReasonHint => 'مثل: الإيجار، إصلاح السيارة (اختياري)';

  @override
  String get loanDateGiven => 'تاريخ الصرف';

  @override
  String get loanProgress => 'السداد';

  @override
  String get loanSchedule => 'جدول السداد';

  @override
  String get loanDeducted => 'خُصم';

  @override
  String get loanThisMonth => 'راتب هذا الشهر';

  @override
  String get loanUpcoming => 'قادم';

  @override
  String loanScheduleTotal(String total, String amount) {
    return 'مجموع الدفعات $total من $amount ريال';
  }

  @override
  String loanScheduleOff(String diff) {
    return 'فرق $diff ريال';
  }

  @override
  String get loanHistory => 'السجل';

  @override
  String loanLogCreated(String name) {
    return 'سجّلها $name';
  }

  @override
  String loanLogChanged(String name) {
    return 'عدّلها $name';
  }

  @override
  String loanLogApproved(String name) {
    return 'وافق عليها $name';
  }

  @override
  String loanLogRejected(String name) {
    return 'رفضها $name';
  }

  @override
  String loanLogCancelled(String name) {
    return 'ألغاها $name';
  }

  @override
  String get newLoan => 'سلفة / قرض جديد';

  @override
  String get editLoan => 'تعديل السلفة / القرض';

  @override
  String loanMonthlySalary(String amount) {
    return 'الراتب الشهري $amount ريال';
  }

  @override
  String loanOtherOpen(String amount) {
    return 'سلف / قروض أخرى لم تُسدَّد: $amount ريال';
  }

  @override
  String get loanAmountLabel => 'المبلغ المصروف (ريال)';

  @override
  String get loanStartMonth => 'أول خصم';

  @override
  String get loanPaymentsCount => 'عدد الدفعات';

  @override
  String get loanSplitEqually => 'تقسيم بالتساوي';

  @override
  String get loanAddPayment => 'إضافة دفعة';

  @override
  String get loanProblemNoAmount => 'أدخل المبلغ';

  @override
  String get loanProblemNoInstallments => 'أضف دفعة واحدة على الأقل';

  @override
  String get loanProblemZero => 'كل دفعة تحتاج إلى مبلغ';

  @override
  String get loanProblemSameMonth => 'دفعتان في الشهر نفسه';

  @override
  String get loanProblemTotal => 'يجب أن يساوي مجموع الدفعات المبلغ';

  @override
  String get loanNeedsApproval =>
      'يجب أن يوافق المدير العام قبل أي خصم من الراتب.';

  @override
  String get loanChangeNeedsApproval =>
      'حفظ أي تعديل يعيدها إلى المدير العام للموافقة، ويتوقف الخصم حتى ذلك الحين.';

  @override
  String notifLoanRequested(
    String name,
    String employee,
    String kind,
    String amount,
  ) {
    return 'يطلب $name موافقتك على $kind لـ $employee بمبلغ $amount ريال';
  }

  @override
  String notifLoanApproved(
    String name,
    String employee,
    String kind,
    String amount,
  ) {
    return 'وافق $name على $kind لـ $employee بمبلغ $amount ريال';
  }

  @override
  String notifLoanRejected(
    String name,
    String employee,
    String kind,
    String amount,
  ) {
    return 'رفض $name $kind لـ $employee بمبلغ $amount ريال';
  }

  @override
  String get archivedUsers => 'المؤرشفون';

  @override
  String get archivedUser => 'مؤرشف';

  @override
  String get archiveUser => 'أرشفة المستخدم';

  @override
  String get restoreUser => 'استعادة من الأرشيف';

  @override
  String archiveUserTitle(String name) {
    return 'أرشفة $name؟';
  }

  @override
  String get archiveUserBody =>
      'لمن ترك الشركة. يُعطَّل الحساب (لا يمكنه تسجيل الدخول) ولا يظهر في أي مكان في التطبيق، ولا حتى في قائمة المستخدمين — إلا تحت خيار \"المؤرشفون\". تبقى زياراته وحضوره وإجازاته وسجلاته الأخرى في السجل. يمكنك استعادته لاحقاً.';

  @override
  String restoreUserTitle(String name) {
    return 'استعادة $name؟';
  }

  @override
  String get restoreUserBody =>
      'يعود إلى قائمة المستخدمين ويبقى غير نشط. فعّل \"نشط\" واحفظ إذا كان سيستخدم التطبيق مجدداً.';

  @override
  String get userArchived => 'تمت أرشفة المستخدم';

  @override
  String get userRestored => 'تمت استعادة المستخدم – ما زال غير نشط';

  @override
  String archivedOn(String date) {
    return 'أُرشف في $date';
  }

  @override
  String archivedByName(String name) {
    return 'بواسطة $name';
  }

  @override
  String get archivedUserNote => 'استعده لتغيير حالة النشاط';

  @override
  String userLogArchived(String actor, String target) {
    return '$actor أرشف $target';
  }

  @override
  String userLogRestored(String actor, String target) {
    return '$actor استعاد $target من الأرشيف';
  }

  @override
  String get odooPage => 'أودو';

  @override
  String get odooReadOnlyNote =>
      'للقراءة فقط: لا يتغير شيء في أودو أو في النظام';

  @override
  String get odooMatchRules =>
      'المطابقة بهذا الترتيب: الاسم ← الرقم الضريبي ← السجل التجاري ← الهاتف. إذا وجدت خطوة أكثر من عميل، تختار الخطوة التالية من بينهم.';

  @override
  String get odooCheckNow => 'فحص المطابقة';

  @override
  String get odooChecking => 'جارٍ قراءة أودو وعملاء النظام…';

  @override
  String get odooNoReport =>
      'لا يوجد فحص بعد. اقرأ جهات اتصال أودو وطابقها مع عملاء النظام.';

  @override
  String odooLastChecked(String when) {
    return 'آخر فحص $when';
  }

  @override
  String odooFailed(String error) {
    return 'تعذّرت قراءة أودو: $error';
  }

  @override
  String get odooContacts => 'جهات اتصال أودو';

  @override
  String get odooCrmClients => 'عملاء النظام';

  @override
  String odooCompared(int total) {
    return 'تمت مقارنتها (من $total في أودو)';
  }

  @override
  String get odooAllClients => 'كل العملاء';

  @override
  String get odooMatched => 'متطابقة';

  @override
  String get odooSeveral => 'أكثر من احتمال';

  @override
  String get odooNotMatched => 'غير متطابقة';

  @override
  String get odooCustomers => 'منها عملاء';

  @override
  String get odooMatchedBySeveral => 'طابقها أكثر من جهة اتصال في أودو';

  @override
  String odooLeftOut(int archived, int oldCompany, int children) {
    return 'مستبعدة: $archived مؤرشفة، $oldCompany من \"DONT USE - SC\"، $children جهات اتصال فرعية';
  }

  @override
  String get odooStepName => 'الاسم';

  @override
  String get odooStepVat => 'الرقم الضريبي';

  @override
  String get odooStepCr => 'السجل التجاري';

  @override
  String get odooStepPhone => 'الهاتف';

  @override
  String get odooFilterDifferences => 'رقم ضريبي / سجل مختلف';

  @override
  String odooTabMatched(int n) {
    return 'متطابقة ($n)';
  }

  @override
  String odooTabSeveral(int n) {
    return 'أكثر من احتمال ($n)';
  }

  @override
  String odooTabOdooOnly(int n) {
    return 'في أودو وليست في النظام ($n)';
  }

  @override
  String odooTabCrmOnly(int n) {
    return 'في النظام وليست في أودو ($n)';
  }

  @override
  String odooMatchedBy(String steps) {
    return 'طوبقت بـ $steps';
  }

  @override
  String odooDiffers(String what) {
    return '$what مختلف';
  }

  @override
  String odooSharedWith(int n) {
    return '+$n جهات اتصال أخرى في أودو على هذا العميل';
  }

  @override
  String odooPossible(int n) {
    return '$n عملاء محتملون';
  }

  @override
  String get odooNotCustomer => 'ليس عميلاً في أودو';

  @override
  String odooShowingFirst(int shown, int total) {
    return 'يظهر $shown من $total. ابحث لتضييق القائمة.';
  }

  @override
  String get odooSearch => 'ابحث بالاسم أو الرقم الضريبي أو السجل أو الهاتف';

  @override
  String get odooSourceManual => 'أضيف في التطبيق';

  @override
  String get odooSourceImport => 'مستورد';

  @override
  String get odooHidden => 'مخفي';

  @override
  String odooBalanceAfter(String amount) {
    return 'الرصيد $amount';
  }

  @override
  String get odooByDecor => 'حسب الديكور';

  @override
  String get odooByMonth => 'حسب الشهر';

  @override
  String get odooByProduct => 'حسب المنتج';

  @override
  String get odooClientTile => 'أودو: عروض الأسعار والطلبات وكشف الحساب';

  @override
  String get odooClientTileSubtitle => 'ظاهر لك وحدك حالياً';

  @override
  String odooClosingBalance(String amount) {
    return 'الرصيد الختامي $amount';
  }

  @override
  String get odooColBalance => 'الرصيد';

  @override
  String get odooColCredit => 'دائن';

  @override
  String get odooColDate => 'التاريخ';

  @override
  String get odooColDebit => 'مدين';

  @override
  String get odooColDue => 'الاستحقاق';

  @override
  String get odooColEntry => 'القيد';

  @override
  String get odooColLabel => 'البيان';

  @override
  String get odooColOpen => 'المتبقي';

  @override
  String get odooCompany => 'الشركة';

  @override
  String odooContactsLinked(String names) {
    return 'جهة الاتصال في أودو: $names';
  }

  @override
  String get odooCopied => 'تم النسخ';

  @override
  String get odooCopy => 'نسخ';

  @override
  String get odooCreditLimit => 'حد الائتمان';

  @override
  String odooCreditTotal(String amount) {
    return 'دائن $amount';
  }

  @override
  String get odooCustomDates => 'اختر التواريخ';

  @override
  String odooCustomerRef(String ref) {
    return 'مرجع العميل: $ref';
  }

  @override
  String odooDebitTotal(String amount) {
    return 'مدين $amount';
  }

  @override
  String get odooDecor => 'الديكور';

  @override
  String get odooDelivered => 'تم التسليم';

  @override
  String odooDeliveredQty(String qty) {
    return 'تم تسليم $qty';
  }

  @override
  String odooDiscount(String pct) {
    return 'خصم $pct%';
  }

  @override
  String get odooDue => 'المستحق';

  @override
  String odooDueOn(String date) {
    return 'يستحق $date';
  }

  @override
  String get odooEmptyQuotation => 'فارغ';

  @override
  String get odooInvoiced => 'مفوتر';

  @override
  String get odooLast12Months => 'آخر 12 شهراً';

  @override
  String get odooLastOrder => 'آخر طلب';

  @override
  String odooLastSold(String date) {
    return 'آخرها $date';
  }

  @override
  String get odooLines => 'البنود';

  @override
  String get odooLinksNotSaved =>
      'لم تُحفظ بعد. الحفظ يربط كل عميل متطابق بجهة اتصاله في أودو؛ لا يتغير شيء في أودو أو في بيانات العملاء.';

  @override
  String odooLinksSaved(int n) {
    return 'حُفظت معرفات أودو لـ $n عميل';
  }

  @override
  String odooLinksSavedAt(int n, String when) {
    return '$n عميل مرتبط $when';
  }

  @override
  String get odooLinksTitle => 'معرفات أودو للعملاء المتطابقين';

  @override
  String get odooNoDecor => 'بدون ديكور (إكسسوارات)';

  @override
  String get odooNoEntries => 'لا توجد قيود';

  @override
  String get odooNoOrders => 'لا توجد أوامر بيع';

  @override
  String get odooNoQuotations => 'لا توجد عروض أسعار';

  @override
  String get odooNoSales => 'لا توجد مبيعات';

  @override
  String get odooNotDelivered => 'لم يُسلَّم';

  @override
  String get odooNotLinked =>
      'هذا العميل غير مرتبط بأودو بعد. راجع المطابقة في صفحة أودو واحفظ المعرفات.';

  @override
  String odooOpenAmount(String amount) {
    return 'المتبقي $amount';
  }

  @override
  String get odooOpenItemsOnly => 'البنود المفتوحة فقط';

  @override
  String odooOpenTotal(String amount) {
    return 'المتبقي $amount';
  }

  @override
  String odooOpeningBalance(String amount) {
    return 'الرصيد الافتتاحي $amount';
  }

  @override
  String odooOrdersCount(int n) {
    return '$n طلبات';
  }

  @override
  String get odooOverdue => 'متأخر السداد';

  @override
  String get odooPartlyDelivered => 'سُلّم جزئياً';

  @override
  String get odooPaymentTerms => 'شروط الدفع';

  @override
  String odooProductsCount(int n) {
    return '$n منتجات';
  }

  @override
  String get odooReadAgain => 'اقرأ من أودو مجدداً';

  @override
  String odooReadAt(String when) {
    return 'قُرئ من أودو $when';
  }

  @override
  String get odooReadingClient => 'جارٍ قراءة هذا العميل من أودو…';

  @override
  String odooSalesTotal(String amount) {
    return 'المبيعات $amount (بدون الضريبة)';
  }

  @override
  String get odooSalesUntaxed => 'المبيعات (بدون الضريبة)';

  @override
  String get odooSaveLinks => 'حفظ معرفات أودو';

  @override
  String odooSaveLinksConfirm(int n) {
    return 'ربط $n عميل بجهات اتصالهم في أودو؟ لا يتغير شيء في أودو أو في بيانات العملاء، ويمكن إعادة الحفظ بعد فحص جديد.';
  }

  @override
  String get odooSearchOrders => 'ابحث برقم الطلب أو المنتج';

  @override
  String get odooSearchProducts => 'ابحث بالمنتج أو الرمز أو اللون';

  @override
  String odooShowCancelled(int n) {
    return 'ملغاة ($n)';
  }

  @override
  String odooShowEmptyQuotations(int n) {
    return 'عروض أسعار فارغة ($n)';
  }

  @override
  String get odooStateCancelled => 'ملغى';

  @override
  String get odooStateOrder => 'أمر بيع';

  @override
  String get odooStateQuotation => 'عرض سعر';

  @override
  String get odooStateSent => 'عرض سعر مُرسل';

  @override
  String odooTabOrders(int n) {
    return 'أوامر البيع ($n)';
  }

  @override
  String odooTabQuotations(int n) {
    return 'عروض الأسعار ($n)';
  }

  @override
  String get odooTabSalesHistory => 'سجل المبيعات';

  @override
  String get odooTabStatement => 'كشف الحساب';

  @override
  String get odooThisYear => 'هذا العام';

  @override
  String get odooToInvoice => 'بانتظار الفوترة';

  @override
  String odooToInvoiceCount(int n) {
    return 'بانتظار الفوترة ($n)';
  }

  @override
  String get odooTotal => 'الإجمالي';

  @override
  String get odooUntaxed => 'بدون الضريبة';

  @override
  String get odooUpselling => 'فرصة بيع إضافي';

  @override
  String odooValidUntil(String date) {
    return 'صالح حتى $date';
  }

  @override
  String get odooVat => 'الضريبة';

  @override
  String get odooWebhookHelp =>
      'في أودو، قاعدة أتمتة على أوامر البيع والفواتير والمدفوعات (عند الإنشاء والتعديل) بإجراء \"Send Webhook Notification\" إلى هذا العنوان تُبلغ النظام بالعميل الذي تغيّر. احفظ العنوان سراً.';

  @override
  String get odooWebhookNone => 'لم يصل شيء بعد';

  @override
  String odooWebhookReceived(String model, int n, String when) {
    return 'وصل $n، آخرها $when ($model)';
  }

  @override
  String get odooWebhookShow => 'إظهار العنوان';

  @override
  String get odooWebhookTitle => 'التحديثات من أودو (Webhook)';

  @override
  String get odooColItem => 'وصف الصنف';

  @override
  String get odooColQty => 'الكمية';

  @override
  String get odooColPrice => 'السعر';

  @override
  String get odooColDiscount => 'الخصم';

  @override
  String get odooColTotalValue => 'القيمة الإجمالية';

  @override
  String get odooSharePdf => 'مشاركة PDF';

  @override
  String get odooNoPdfYet =>
      'لا يوجد رابط PDF لهذا المستند في أودو بعد: يظهر بعد مشاركته أو إرساله من أودو.';

  @override
  String get odooStatementPdf => 'كشف الحساب PDF';

  @override
  String get odooStJournal => 'دفتر اليومية';

  @override
  String get odooStDueDate => 'تاريخ الاستحقاق';

  @override
  String get odooStMatching => 'المطابقة';

  @override
  String get odooStTaxId => 'الرقم الضريبي';

  @override
  String get odooStPartner => 'الشريك';

  @override
  String get odooStPeriod => 'الفترة';

  @override
  String get odooStCurrency => 'العملة';

  @override
  String get odooStatementTitle => 'كشف حساب';

  @override
  String get odooStatementAllEntries => 'كل القيود';

  @override
  String odooStatementPeriod(String from, String to) {
    return 'من $from إلى $to';
  }

  @override
  String odooPrintedOn(String date) {
    return 'طُبع في $date';
  }

  @override
  String get odooOpeningBalanceLabel => 'الرصيد الافتتاحي';

  @override
  String get odooClosingBalanceLabel => 'الرصيد الختامي';

  @override
  String get odooTabAnalytics => 'التحليلات';

  @override
  String get anMonthly => 'شهرًا بشهر';

  @override
  String get anFunnel => 'من الزيارة إلى الطلب';

  @override
  String get anRhythm => 'وتيرة الطلبات مقابل الزيارات';

  @override
  String get anVisitors => 'الزيارات حسب المندوب';

  @override
  String get anTopSold => 'الأكثر مبيعًا';

  @override
  String get anProducts => 'المنتجات';

  @override
  String get anColours => 'الألوان';

  @override
  String anPeriodNote(String period, int days) {
    return '$period · الزيارة منتجة إذا تبعها عرض سعر أو طلب خلال $days يومًا · المبالغ بدون ضريبة';
  }

  @override
  String anDays(int n) {
    return '$n يوم';
  }

  @override
  String get anOrders => 'الطلبات';

  @override
  String get anQuotations => 'عروض الأسعار';

  @override
  String anQuotesValue(int n, String value) {
    return 'من $n عرض سعر ($value)';
  }

  @override
  String get anQuoteToOrder => 'عرض السعر ← طلب';

  @override
  String get anVisitsCalls => 'الزيارات + المكالمات';

  @override
  String get anProductiveVisits => 'الزيارات المنتجة';

  @override
  String anOfVisits(int n, int total) {
    return '$n من $total زيارة';
  }

  @override
  String get anSalesPerVisit => 'المبيعات لكل زيارة';

  @override
  String anHintLate(int gap, int days) {
    return 'يطلب عادة كل $gap يومًا، لكن آخر طلب كان قبل $days يومًا — تستحق زيارة أو اتصالًا.';
  }

  @override
  String anHintVisitLess(int visit, int order) {
    return 'تتم زيارته تقريبًا كل $visit يومًا، بينما يطلب تقريبًا كل $order يومًا.';
  }

  @override
  String anHintLowProductive(int n) {
    return '$n زيارة في هذه الفترة، لكن قليلًا منها تبعه عرض سعر أو طلب.';
  }

  @override
  String anHintNoVisits(int n) {
    return '$n طلب في هذه الفترة دون أي زيارة.';
  }

  @override
  String anHintOpenQuotes(int n) {
    return '$n عرض سعر ما زال مفتوحًا — تابعها.';
  }

  @override
  String anQuoted(int n) {
    return 'عروض الأسعار ($n)';
  }

  @override
  String anSold(int n) {
    return 'المبيعات ($n)';
  }

  @override
  String anVisitsN(int n) {
    return '$n زيارة';
  }

  @override
  String anCallsN(int n) {
    return '$n مكالمة';
  }

  @override
  String get anLegendQuoted => 'عروض الأسعار';

  @override
  String get anLegendSold => 'المبيعات (طلبات مؤكدة)';

  @override
  String get anLegendVisits => 'الزيارات';

  @override
  String get anLegendCalls => 'المكالمات';

  @override
  String anCancelled(int n) {
    return '$n ملغى';
  }

  @override
  String anOpenQuotes(int n) {
    return '$n ما زال مفتوحًا';
  }

  @override
  String anVisitsPerOrder(String n) {
    return '$n زيارة لكل طلب';
  }

  @override
  String get anOrdersEvery => 'يطلب كل';

  @override
  String get anVisitedEvery => 'تتم زيارته كل';

  @override
  String anVisitToOrder(String days) {
    return 'من الزيارة إلى الطلب التالي: $days';
  }

  @override
  String anLastOrderAgo(String date, int days) {
    return 'آخر طلب $date (قبل $days يومًا)';
  }

  @override
  String get anRhythmNote =>
      'الفترات المعتادة (الوسيط) على كل المدة؛ الزيارة ← الطلب ضمن الفترة.';

  @override
  String get anUnknownPerson => 'غير معروف';

  @override
  String anVisitorLine(int visits, int productive, String pct) {
    return '$visits زيارة · $productive منتجة ($pct)';
  }

  @override
  String anMoreRows(int n) {
    return '+$n أخرى';
  }

  @override
  String get anChangeNote => 'الأسهم تقارن بنفس المدة التي سبقتها مباشرة.';

  @override
  String get anNew => 'جديد';

  @override
  String get anDashboardTitle => 'التحليلات';

  @override
  String get anReadOdooAgain => 'قراءة أودو مجددًا (حوالي دقيقة)';

  @override
  String get anReadingOdoo =>
      'جارٍ قراءة المبيعات من أودو… المرة الأولى تستغرق حوالي دقيقة.';

  @override
  String get anNoSalesperson => 'بدون مندوب';

  @override
  String get anThisMonth => 'هذا الشهر';

  @override
  String get anLast3Months => 'آخر 3 أشهر';

  @override
  String anPeoplePicked(int n) {
    return '$n مندوبين';
  }

  @override
  String anDashboardNote(int days) {
    return 'المبيعات تُحسب للمندوب الحالي للعميل وموقعه الرئيسي · الزيارة منتجة إذا تبعها عرض سعر أو طلب خلال $days يومًا · المبالغ بدون ضريبة';
  }

  @override
  String get anUnlinkedLeftOut =>
      'عملاء أودو غير المرتبطين بعميل في النظام غير محسوبين';

  @override
  String anUnlinkedIncluded(String amount) {
    return 'يشمل $amount من عملاء أودو غير مرتبطين بعميل في النظام';
  }

  @override
  String anProductsFrom(String date) {
    return 'مجاميع المنتجات محفوظة لمدة 24 شهرًا: معروضة من $date.';
  }

  @override
  String anLateTitle(int n) {
    return 'متأخر عن الطلب ($n)';
  }

  @override
  String get anLateHelp =>
      'طلب 3 مرات أو أكثر؛ آخر طلب تجاوز بكثير فترته المعتادة. الأعلى قيمة أولًا.';

  @override
  String anLateLine(int gap, int days, String amount) {
    return 'عادة كل $gap يومًا · آخر طلب قبل $days يومًا · $amount خلال 12 شهرًا';
  }

  @override
  String anVisitedNotBuyingTitle(int n) {
    return 'تمت زيارته ولا يشتري ($n)';
  }

  @override
  String anVisitedNotBuyingHelp(int n) {
    return '$n زيارات أو أكثر في الفترة دون عرض سعر أو طلب.';
  }

  @override
  String anBuyingNotVisitedTitle(int n) {
    return 'يشتري ولم تتم زيارته ($n)';
  }

  @override
  String anBuyingNotVisitedHelp(int days) {
    return 'اشترى في الفترة، دون زيارة أو اتصال خلال آخر $days يومًا.';
  }

  @override
  String get anNeverVisited => 'لم تتم زيارته';

  @override
  String anLastVisit(String date) {
    return 'آخر زيارة $date';
  }

  @override
  String anOpenQuotesTitle(int n) {
    return 'عروض أسعار مفتوحة ($n)';
  }

  @override
  String get anOpenQuotesHelp =>
      'لم تؤكد أو تُلغَ بعد (آخر 12 شهرًا)، الأكبر أولًا.';

  @override
  String anDaysOld(int n) {
    return 'عمره $n يوم';
  }

  @override
  String get anBuyingClients => 'العملاء المشترون';

  @override
  String get anVisitedClients => 'العملاء الذين تمت زيارتهم';

  @override
  String get anBySalesperson => 'حسب المندوب';

  @override
  String get anByRegion => 'حسب المنطقة';

  @override
  String get anLateShort => 'متأخر عن الطلب';

  @override
  String get anPeopleNote =>
      'مبيعات وزيارات ومكالمات عملاء كل مندوب الحاليين (من أي شخص). اضغط على صف لعرض هذا الشخص فقط.';

  @override
  String get anNoLocation => 'بدون موقع';

  @override
  String anRegionLine(
    int orders,
    int buying,
    int clients,
    int visits,
    int calls,
  ) {
    return '$orders طلب · $buying من $clients عميل يشترون · $visits زيارة + $calls مكالمة';
  }

  @override
  String get anNothingHere => 'لا يوجد شيء.';

  @override
  String get anShowFewer => 'عرض أقل';

  @override
  String anShowAll(int n) {
    return 'عرض الكل ($n)';
  }

  @override
  String get odooAnalyticsTile => 'التحليلات';

  @override
  String get searchGroupPages => 'الصفحات';

  @override
  String get searchGroupPeople => 'الموظفون';

  @override
  String get globalSearchHint => 'ابحث في الصفحات والعملاء والموظفين…';

  @override
  String get globalSearchTooltip => 'بحث (Ctrl+K)';

  @override
  String get workspaceFieldSales => 'المبيعات الميدانية';

  @override
  String get workspacePeople => 'الموظفون';

  @override
  String get workspaceSales => 'المبيعات';

  @override
  String get erpThisMonth => 'هذا الشهر';

  @override
  String get erpColumns => 'الأعمدة';

  @override
  String get erpExportExcel => 'تنزيل كملف Excel';

  @override
  String erpRowCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n صفوف',
      one: 'صف واحد',
    );
    return '$_temp0';
  }

  @override
  String get erpTotal => 'الإجمالي';

  @override
  String erpShowMore(int n) {
    return 'عرض $n أخرى';
  }

  @override
  String get erpTabLines => 'البنود';

  @override
  String get erpTabDetails => 'التفاصيل';

  @override
  String get erpColNumber => 'الرقم';

  @override
  String get erpColSalesperson => 'مندوب المبيعات';

  @override
  String get erpColContact => 'جهة الاتصال';

  @override
  String get erpColStatus => 'الحالة';

  @override
  String get erpColValidUntil => 'صالح حتى';

  @override
  String get erpFieldOrderDate => 'تاريخ الطلب';

  @override
  String get erpFieldCustomerRef => 'مرجع العميل';

  @override
  String get erpFieldInvoiceStatus => 'الفوترة';

  @override
  String get erpFieldDeliveryStatus => 'التسليم';

  @override
  String get erpAllCompanies => 'الشركتان';

  @override
  String get erpArchived => 'مؤرشف';

  @override
  String erpArchivedCount(int n) {
    return 'مؤرشفة ($n)';
  }

  @override
  String erpBuyerLine(int months, String last) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months أشهر',
      one: 'شهر واحد',
    );
    return 'اشترى في $_temp0 · آخرها $last';
  }

  @override
  String get erpBuyers => 'العملاء';

  @override
  String get erpByMonth => 'حسب الشهر';

  @override
  String get erpColBarcode => 'الباركود';

  @override
  String get erpColBrand => 'العلامة التجارية';

  @override
  String get erpColCategory => 'الفئة';

  @override
  String get erpColColor => 'اللون';

  @override
  String get erpColInStock => 'متوفر';

  @override
  String get erpColProduct => 'المنتج';

  @override
  String get erpColProducts => 'المنتجات';

  @override
  String get erpColRef => 'المرجع';

  @override
  String get erpColUom => 'الوحدة';

  @override
  String get erpCost => 'التكلفة';

  @override
  String erpDecorLine(int products, int inStock) {
    return '$products منتجات · $inStock متوفرة';
  }

  @override
  String get erpForecast => 'المتوقع';

  @override
  String get erpFree => 'متاح للاستخدام';

  @override
  String erpFreeOf(String qty, String uom) {
    return 'متاح للاستخدام: $qty $uom';
  }

  @override
  String erpInStockCount(int n) {
    return 'متوفر ($n)';
  }

  @override
  String get erpIncoming => 'وارد';

  @override
  String erpIncomingCount(int n) {
    return 'وارد ($n)';
  }

  @override
  String erpIncomingQty(String qty) {
    return 'وارد $qty';
  }

  @override
  String get erpLoadingSales => 'جارٍ تحميل المبيعات…';

  @override
  String get erpNoProducts => 'لا توجد منتجات';

  @override
  String get erpNoSales24 => 'لا مبيعات في آخر 24 شهرًا';

  @override
  String get erpNoStock => 'لا مخزون في أي مستودع';

  @override
  String get erpNotForSale => 'ليس للبيع';

  @override
  String erpNotForSaleCount(int n) {
    return 'ليس للبيع ($n)';
  }

  @override
  String get erpOnHand => 'في المخزن';

  @override
  String get erpOutOfStock => 'نفد المخزون';

  @override
  String erpOutOfStockCount(int n) {
    return 'نفد المخزون ($n)';
  }

  @override
  String get erpOutgoing => 'صادر';

  @override
  String get erpProducts => 'المنتجات';

  @override
  String get erpQtySold => 'الكمية المباعة';

  @override
  String get erpReserved => 'محجوز';

  @override
  String get erpSearchProducts => 'ابحث، مثل 291 18mm · starwood · PVC 22mm';

  @override
  String get erpService => 'خدمة';

  @override
  String erpServicesCount(int n) {
    return 'خدمات ($n)';
  }

  @override
  String get erpSold24 => 'المبيعات، 24 شهرًا (بدون الضريبة)';

  @override
  String erpSyncDone(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'تحديث $n منتجات',
      one: 'تحديث منتج واحد',
      zero: 'لا تغيير',
    );
    return 'تمت المزامنة: $_temp0';
  }

  @override
  String get erpSyncNow => 'اقرأ من Odoo الآن';

  @override
  String get erpSyncRunning => 'مزامنة جارية بالفعل';

  @override
  String erpSyncedAgo(String when) {
    return 'تمت المزامنة $when';
  }

  @override
  String get erpTabSales => 'المبيعات';

  @override
  String get erpTabStock => 'المخزون';

  @override
  String get erpTopCustomers => 'أكبر العملاء';

  @override
  String get erpVendor => 'المورد';

  @override
  String get erpVendorPrice => 'سعر المورد';

  @override
  String get erpViewDecors => 'الديكورات';

  @override
  String get erpViewProducts => 'المنتجات';

  @override
  String get erpWarehouse => 'المستودع';

  @override
  String get erpImportFromOdoo => 'تحديث من Odoo';

  @override
  String erpImportFromOdooHelp(String when) {
    return 'يستخدم المنتجات المزامنة من Odoo $when: المعروضة للبيع والنشطة، بدون الخدمات.';
  }

  @override
  String get erpImportSourceOdoo => 'Odoo (مزامنة)';

  @override
  String get workspaceProducts => 'المنتجات';

  @override
  String get erpCatType => 'النوع';

  @override
  String get erpCatThickness => 'السماكة';

  @override
  String get erpCatEdgeWidth => 'عرض الشريط';

  @override
  String erpUnderstoodSize(String size) {
    return 'سماكة $size ملم (أو عرض الشريط)';
  }

  @override
  String erpUnderstoodDecor(String code) {
    return 'ديكور $code';
  }

  @override
  String erpUnderstoodBrand(String brand) {
    return 'العلامة $brand';
  }

  @override
  String get erpDeliveryDraft => 'مسودة';

  @override
  String get erpDeliveryWaiting => 'بانتظار التوفر';

  @override
  String get erpDeliveryReady => 'جاهز';

  @override
  String get erpDeliveryDone => 'تم التسليم';

  @override
  String get erpLate => 'متأخر';

  @override
  String get erpUrgent => 'عاجل';

  @override
  String get erpShopSale => 'بيع من المعرض';

  @override
  String get erpSearchSales => 'ابحث بالرقم أو العميل أو المندوب أو المنتج…';

  @override
  String get erpSearchDeliveries => 'ابحث بالرقم أو الطلب أو العميل أو المنتج…';

  @override
  String get erpExpired => 'منتهي';

  @override
  String get erpColCustomer => 'العميل';

  @override
  String get erpColToDeliver => 'المتبقي للتسليم';

  @override
  String erpSentCount(int n) {
    return 'مرسل ($n)';
  }

  @override
  String erpExpiringCount(int n) {
    return 'ينتهي خلال 7 أيام ($n)';
  }

  @override
  String erpExpiredCount(int n) {
    return 'منتهي ($n)';
  }

  @override
  String erpWaitingDeliveryCount(int n) {
    return 'بانتظار التسليم ($n)';
  }

  @override
  String get erpNoDeliveries => 'لا توجد عمليات تسليم';

  @override
  String get erpColDeliveryDate => 'التاريخ';

  @override
  String get erpColCarrier => 'شركة الشحن';

  @override
  String erpToDoCount(int n) {
    return 'قيد التنفيذ ($n)';
  }

  @override
  String erpReadyCount(int n) {
    return 'جاهز ($n)';
  }

  @override
  String erpWaitingCount(int n) {
    return 'بانتظار التوفر ($n)';
  }

  @override
  String erpLateCount(int n) {
    return 'متأخر ($n)';
  }

  @override
  String erpShopSalesCount(int n) {
    return 'مبيعات المعرض ($n)';
  }

  @override
  String get erpColDemand => 'المطلوب';

  @override
  String get erpColReserved => 'محجوز';

  @override
  String get erpSalesOverview => 'نظرة عامة';

  @override
  String get erpQuotations => 'عروض الأسعار';

  @override
  String get erpOrders => 'الطلبات';

  @override
  String get erpDeliveries => 'التسليمات';

  @override
  String get erpQuotedThisMonth => 'عروض هذا الشهر';

  @override
  String get erpOrderedThisMonth => 'طلبات هذا الشهر';

  @override
  String get erpOpenQuotations => 'عروض أسعار مفتوحة';

  @override
  String get erpExpiringQuotations => 'عروض تنتهي هذا الأسبوع';

  @override
  String get erpWaitingDelivery => 'بانتظار التسليم';

  @override
  String get erpToInvoiceTitle => 'بانتظار الفوترة';

  @override
  String get erpLateDeliveries => 'تسليمات متأخرة';

  @override
  String get erpReadyDeliveries => 'جاهزة للتسليم';

  @override
  String erpViewAll(int n) {
    return 'عرض الكل ($n)';
  }

  @override
  String get erpNothingHere => 'لا شيء هنا';

  @override
  String get erpExclVat => 'بدون الضريبة';

  @override
  String erpNOrders(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n طلب',
      few: '$n طلبات',
      two: 'طلبان',
      one: 'طلب واحد',
      zero: 'لا طلبات',
    );
    return '$_temp0';
  }

  @override
  String erpNQuotations(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n عرض',
      few: '$n عروض',
      two: 'عرضان',
      one: 'عرض واحد',
      zero: 'لا عروض',
    );
    return '$_temp0';
  }

  @override
  String erpNDeliveries(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n تسليم',
      few: '$n تسليمات',
      two: 'تسليمان',
      one: 'تسليم واحد',
      zero: 'لا تسليمات',
    );
    return '$_temp0';
  }

  @override
  String erpSyncDoneRecords(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'تحديث $n سجل',
      one: 'تحديث سجل واحد',
      zero: 'لا تغييرات',
    );
    return 'تمت المزامنة: $_temp0';
  }

  @override
  String get erpOpenClient => 'فتح العميل';

  @override
  String get erpFieldScheduled => 'الموعد المخطط';

  @override
  String get erpFieldDoneAt => 'تاريخ التسليم';

  @override
  String get erpFieldDeadline => 'الموعد النهائي';

  @override
  String get erpFieldSource => 'المستند المصدر';

  @override
  String get erpFieldBackorderOf => 'طلب متأخر من';

  @override
  String get erpFieldTracking => 'رقم التتبع';

  @override
  String get erpFieldResponsible => 'المسؤول';

  @override
  String get erpFieldLocation => 'من الموقع';

  @override
  String get erpFieldOperation => 'نوع العملية';

  @override
  String get erpFieldCommitment => 'تاريخ التسليم الموعود';

  @override
  String get erpTabDeliveries => 'التسليمات';

  @override
  String get erpOpenLocation => 'فتح الموقع';

  @override
  String erpOpenOrder(String name) {
    return 'فتح الطلب $name';
  }

  @override
  String get erpFirstSync =>
      'تتم قراءة طلبات وتسليمات أودو لأول مرة. تحقق مرة أخرى بعد بضع دقائق.';

  @override
  String get erpNotFound => 'غير موجود في نسخة أودو';

  @override
  String get erpGoneFromOdoo => 'محذوف في أودو';

  @override
  String get erpPeriod => 'الفترة';

  @override
  String get erpSortBy => 'ترتيب حسب';

  @override
  String get erpAllTime => 'كل الأوقات';

  @override
  String get erpColCustomerRef => 'مرجع العميل';

  @override
  String get erpAgingCurrent => 'غير مستحق';

  @override
  String get erpCreditNote => 'إشعار دائن';

  @override
  String get erpPaid => 'مدفوع';

  @override
  String get erpInPayment => 'قيد الدفع';

  @override
  String get erpPartlyPaid => 'مدفوع جزئيًا';

  @override
  String get erpReversed => 'معكوس';

  @override
  String get erpNotPaid => 'غير مدفوع';

  @override
  String get erpSearchInvoices =>
      'ابحث بالرقم أو الطلب أو العميل أو المندوب أو المنتج…';

  @override
  String get erpNoInvoices => 'لا توجد فواتير';

  @override
  String get erpColSource => 'الطلب';

  @override
  String get erpColAmountDue => 'المبلغ المستحق';

  @override
  String erpUnpaidCount(int n) {
    return 'غير مدفوعة ($n)';
  }

  @override
  String erpOverdueCount(int n) {
    return 'متأخرة ($n)';
  }

  @override
  String erpCreditNotesCount(int n) {
    return 'إشعارات دائنة ($n)';
  }

  @override
  String erpDraftsCount(int n) {
    return 'مسودات ($n)';
  }

  @override
  String get erpSearchPayments =>
      'ابحث بالرقم أو العميل أو الفاتورة أو اليومية…';

  @override
  String get erpNoPayments => 'لا توجد دفعات';

  @override
  String get erpRefundToCustomer => 'استرداد للعميل';

  @override
  String get erpNotMatched => 'غير مطابقة مع فاتورة';

  @override
  String get erpColJournal => 'اليومية';

  @override
  String get erpColInvoices => 'الفواتير';

  @override
  String get erpColMemo => 'البيان';

  @override
  String get erpColAmount => 'المبلغ';

  @override
  String erpNotMatchedCount(int n) {
    return 'غير مطابقة ($n)';
  }

  @override
  String erpRefundsCount(int n) {
    return 'مستردات ($n)';
  }

  @override
  String get erpSearchCustomers => 'ابحث بالعميل أو المندوب أو الفاتورة…';

  @override
  String get erpNoCustomer => 'بدون عميل';

  @override
  String erpOldestDue(String date) {
    return 'أقدم استحقاق $date';
  }

  @override
  String get erpColTotalDue => 'إجمالي المستحق';

  @override
  String erpOver90Count(int n) {
    return 'أكثر من 90 يومًا ($n)';
  }

  @override
  String erpInCreditCount(int n) {
    return 'رصيد دائن ($n)';
  }

  @override
  String erpDaysLate(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'متأخر $n يومًا',
      few: 'متأخر $n أيام',
      two: 'متأخر يومين',
      one: 'متأخر يومًا واحدًا',
    );
    return '$_temp0';
  }

  @override
  String get erpCredit => 'دائن';

  @override
  String get erpColDaysLate => 'أيام التأخير';

  @override
  String get erpColOriginal => 'المبلغ الأصلي';

  @override
  String get workspaceAccounting => 'المحاسبة';

  @override
  String get erpInvoices => 'الفواتير';

  @override
  String get erpPayments => 'الدفعات';

  @override
  String get erpAging => 'أعمار الديون';

  @override
  String get erpCollections => 'التحصيل';

  @override
  String get erpReceivableTotal => 'المستحق من العملاء';

  @override
  String get erpDueNext30 => 'مستحق خلال 30 يومًا';

  @override
  String get erpInvoicedThisMonth => 'فواتير هذا الشهر';

  @override
  String get erpCollectedThisMonth => 'تحصيل هذا الشهر';

  @override
  String get erpUnmatchedPayments => 'دفعات غير مطابقة';

  @override
  String get erpUnmatchedPaymentsSub =>
      'في حسابات العملاء ولم تُطابق مع فاتورة بعد';

  @override
  String erpCreditNotesSub(String amount) {
    return 'إشعارات دائنة $amount';
  }

  @override
  String erpDraftInvoicesNote(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n فواتير مسودة في أودو (غير محسوبة)',
      one: 'فاتورة مسودة واحدة في أودو (غير محسوبة)',
    );
    return '$_temp0';
  }

  @override
  String get erpTopOverdue => 'العملاء الأكثر تأخرًا';

  @override
  String get erpAgingTitle => 'المستحقات حسب العمر (أيام التأخير)';

  @override
  String erpNInvoices(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n فاتورة',
      few: '$n فواتير',
      two: 'فاتورتان',
      one: 'فاتورة واحدة',
      zero: 'لا فواتير',
    );
    return '$_temp0';
  }

  @override
  String erpNPayments(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n دفعة',
      few: '$n دفعات',
      two: 'دفعتان',
      one: 'دفعة واحدة',
      zero: 'لا دفعات',
    );
    return '$_temp0';
  }

  @override
  String erpNCustomers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n عميلًا',
      few: '$n عملاء',
      two: 'عميلان',
      one: 'عميل واحد',
      zero: 'لا عملاء',
    );
    return '$_temp0';
  }

  @override
  String get erpOpenItems => 'البنود المفتوحة';

  @override
  String get erpStatement => 'كشف الحساب';

  @override
  String get erpPaidInvoices => 'الفواتير المدفوعة';

  @override
  String get erpFieldPaymentTerm => 'شروط الدفع';

  @override
  String get erpFieldReversedOf => 'يعكس';

  @override
  String get erpFieldMethod => 'طريقة الدفع';

  @override
  String get erpFieldDue => 'تاريخ الاستحقاق';

  @override
  String get erpCollectionsHint =>
      'العملاء المتأخرون لكل مندوب (مندوب العميل في النظام، وإلا مندوب أودو). اضغط على المندوب لعرض عملائه.';

  @override
  String get erpColCustomers => 'العملاء';

  @override
  String get erpColOver90 => 'أكثر من 90 يومًا';

  @override
  String get erpNotLinkedClient => 'غير مرتبط بعميل في النظام';

  @override
  String get erpAccountingFirstSync =>
      'تتم قراءة فواتير ودفعات أودو لأول مرة. تحقق مرة أخرى بعد بضع دقائق.';

  @override
  String get erpPosted => 'مُرحّل';

  @override
  String get erpNothingToInvoice => 'لا توجد طلبات بانتظار الفوترة';

  @override
  String get erpColDaysWaiting => 'أيام الانتظار';

  @override
  String erpFullyDeliveredCount(int n) {
    return 'تم التسليم بالكامل ($n)';
  }

  @override
  String erpPartlyDeliveredCount(int n) {
    return 'تسليم جزئي ($n)';
  }

  @override
  String erpWaitingOver30Count(int n) {
    return 'بانتظار أكثر من 30 يومًا ($n)';
  }

  @override
  String get erpColCollected => 'المحصّل';

  @override
  String get erpColPayments => 'الدفعات';

  @override
  String get erpCollectionsPeriodHint =>
      'المبالغ المتأخرة حتى اليوم. المحصّل = دفعات العملاء في الفترة المختارة (بعد خصم المبالغ المستردة)، تُحسب لمندوب العميل في النظام، وإلا لمندوب الفاتورة المدفوعة. اضغط على المندوب لعرض عملائه المتأخرين.';

  @override
  String get erpToInvoiceHint =>
      'طلبات مؤكدة يمكن فوترتها الآن في Odoo (تم تسليمها، أو المنتجات التي تُفوتر عند الطلب)، بدون ضريبة القيمة المضافة.';

  @override
  String get odooUsersTitle => 'مستخدمو Odoo';

  @override
  String get odooUsersHint =>
      'اربط كل شخص في التطبيق بمستخدمه في Odoo. عندها يعرض خيار \"لي\" في قوائم المبيعات والمحاسبة الطلبات والفواتير التي يكون فيها هو المندوب. كل مستخدم Odoo يرتبط بشخص واحد فقط.';

  @override
  String get odooUsersByOdooName => 'نفس اسم Odoo';

  @override
  String get odooUsersBySameName => 'نفس الاسم';

  @override
  String get odooUsersByNameWords => 'اسم مشابه';

  @override
  String get odooUsersNotLinked => 'غير مرتبط';

  @override
  String get odooUsersLinkedElsewhere => 'مرتبط بمستخدم Odoo آخر';

  @override
  String get odooUsersLinked => 'مرتبط';

  @override
  String get odooUsersLink => 'ربط';

  @override
  String get odooUsersFirstSync =>
      'لم تتم قراءة مستخدمي Odoo بعد. اضغط زر المزامنة (أعلى اليمين) أو انتظر المزامنة التالية (كل 15 دقيقة).';

  @override
  String odooUsersLinkAll(int n) {
    return 'ربط كل المقترحات ($n)';
  }

  @override
  String odooUsersShowArchived(int n) {
    return 'مستخدمو Odoo المؤرشفون ($n)';
  }

  @override
  String get odooUsersOdooUser => 'مستخدم Odoo';

  @override
  String get odooUsersAppPerson => 'الشخص في التطبيق';

  @override
  String get odooUsersSuggestion => 'اقتراح';

  @override
  String get odooUsersArchived => 'مؤرشف';

  @override
  String odooUsersSalesWithout(int n) {
    return 'موظفو مبيعات بدون مستخدم Odoo ($n)';
  }

  @override
  String erpMineCount(int n) {
    return 'لي ($n)';
  }

  @override
  String get workspacePurchasing => 'المشتريات';

  @override
  String get erpPurchaseOrders => 'أوامر الشراء';

  @override
  String get erpReceipts => 'الاستلامات';

  @override
  String get erpVendorBills => 'فواتير الموردين';

  @override
  String get erpLandedCosts => 'تكاليف الشحن والجمارك';

  @override
  String get erpVendors => 'الموردون';

  @override
  String get erpPurchaseFirstSync =>
      'لم تتم القراءة من أودو بعد. اضغط \"اقرأ أودو الآن\" في الأعلى.';

  @override
  String get erpPurchasedThisMonth => 'المشتريات هذا الشهر';

  @override
  String get erpToReceiveTitle => 'بانتظار الاستلام';

  @override
  String get erpLateReceipts => 'استلامات متأخرة';

  @override
  String erpReadyReceiptsSub(int n) {
    return '$n جاهزة للاستلام';
  }

  @override
  String get erpToBill => 'بانتظار الفاتورة';

  @override
  String get erpWeOwe => 'المستحق للموردين';

  @override
  String get erpWeOweSub => 'فواتير موردين مفتوحة';

  @override
  String erpNBills(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n فاتورة',
      few: '$n فواتير',
      two: 'فاتورتان',
      one: 'فاتورة واحدة',
      zero: 'لا فواتير',
    );
    return '$_temp0';
  }

  @override
  String get erpLandedThisMonth => 'تكاليف الشحن هذا الشهر';

  @override
  String get erpPayablesTitle => 'المستحق علينا حسب تاريخ الاستحقاق';

  @override
  String get erpOverdueBills => 'فواتير موردين متأخرة';

  @override
  String erpDueOn(String day) {
    return 'تستحق $day';
  }

  @override
  String get erpRecentLandedCosts => 'آخر تكاليف الشحن';

  @override
  String get erpOpenRfqs => 'طلبات عروض أسعار مفتوحة';

  @override
  String get erpVendorsHint =>
      'المشتريات = أوامر الشراء المؤكدة في الفترة، بالريال بدون الضريبة. بانتظار الاستلام والمستحق حتى اليوم.';

  @override
  String get erpPurchased12Months => 'المشتريات آخر 12 شهرًا';

  @override
  String get erpColToReceiveSar => 'بانتظار الاستلام (ريال)';

  @override
  String get erpColOwedSar => 'المستحق (ريال)';

  @override
  String get erpColLastOrder => 'آخر طلب';

  @override
  String get erpFileTooBig => 'الملف كبير جدًا للتنزيل هنا. افتحه في أودو.';

  @override
  String get erpNoFiles => 'لا ملفات مرفقة في أودو.';

  @override
  String get erpFilesHint => 'ملفات مرفقة في أودو (للقراءة فقط). اضغط للتنزيل.';

  @override
  String get erpPoRfq => 'طلب عرض سعر';

  @override
  String get erpPoRfqSent => 'أُرسل طلب العرض';

  @override
  String get erpPoOrder => 'أمر شراء';

  @override
  String get erpPoToApprove => 'بانتظار الموافقة';

  @override
  String get erpPoLocked => 'مقفل';

  @override
  String get erpColTotalSar => 'الإجمالي (ريال)';

  @override
  String get erpColToBillSar => 'بانتظار الفاتورة (ريال)';

  @override
  String get erpFieldArrived => 'وصل';

  @override
  String get erpColExpected => 'المتوقع';

  @override
  String get erpColBuyer => 'المشتري';

  @override
  String get erpOpenVendor => 'فتح المورد';

  @override
  String get erpTabFiles => 'الملفات';

  @override
  String get erpColVendor => 'المورد';

  @override
  String get erpFieldVendorRef => 'مرجع المورد';

  @override
  String get erpFieldOrderDeadline => 'تاريخ الطلب';

  @override
  String get erpFieldConfirmed => 'تاريخ التأكيد';

  @override
  String get erpColDeliverTo => 'التسليم إلى';

  @override
  String get erpFieldIncoterm => 'شروط التسليم الدولية';

  @override
  String get erpColCurrency => 'العملة';

  @override
  String get odooTax => 'الضريبة';

  @override
  String get erpReceived => 'تم الاستلام';

  @override
  String get erpColAmountDueSar => 'المبلغ المستحق (ريال)';

  @override
  String get erpColBillDate => 'تاريخ الفاتورة';

  @override
  String get erpColDue => 'الاستحقاق';

  @override
  String get erpDraft => 'مسودة';

  @override
  String get erpFieldBillRef => 'مرجع الفاتورة';

  @override
  String get erpFieldPaymentTerms => 'شروط الدفع';

  @override
  String get erpFieldJournal => 'دفتر اليومية';

  @override
  String get erpNoPurchaseOrder => 'بدون أمر شراء';

  @override
  String get erpShipmentTotal => 'إجمالي الشحنة';

  @override
  String get erpOpenBill => 'فتح الفاتورة';

  @override
  String get erpTabCosts => 'التكاليف';

  @override
  String erpSplitBy(String how) {
    return 'موزعة حسب $how';
  }

  @override
  String get erpSameShipment => 'نفس الشحنة';

  @override
  String get erpColBill => 'الفاتورة';

  @override
  String get erpFieldDescription => 'الوصف';

  @override
  String get erpBilled => 'مفوتر';

  @override
  String get erpColAmountSar => 'المبلغ (ريال)';

  @override
  String get erpColCostType => 'نوع التكلفة';

  @override
  String get erpColFiles => 'ملفات';

  @override
  String get erpColPurchasedSar => 'المشتريات (ريال)';

  @override
  String get erpColReceiptDate => 'التاريخ';

  @override
  String erpForeignCurrencyCount(int n) {
    return 'عملة أجنبية ($n)';
  }

  @override
  String get erpNoBills => 'لا فواتير موردين.';

  @override
  String get erpNoPurchaseOrders => 'لا أوامر شراء.';

  @override
  String get erpNoReceipts => 'لا استلامات.';

  @override
  String get erpNotReceived => 'لم يُستلم';

  @override
  String get erpPartlyReceived => 'استُلم جزئيًا';

  @override
  String erpRfqsCount(int n) {
    return 'طلبات العروض ($n)';
  }

  @override
  String get erpSearchBills =>
      'ابحث برقم الفاتورة أو المورد أو المرجع أو المنتج';

  @override
  String get erpSearchLandedCosts => 'ابحث بالرقم أو نوع التكلفة أو أمر الشراء';

  @override
  String get erpSearchPurchase =>
      'ابحث برقم أمر الشراء أو المورد أو المرجع أو المنتج';

  @override
  String get erpSearchReceipts =>
      'ابحث بالاستلام أو المورد أو أمر الشراء أو المنتج';

  @override
  String get erpSearchVendors => 'ابحث عن مورد';

  @override
  String erpToBillCount(int n) {
    return 'بانتظار الفاتورة ($n)';
  }

  @override
  String erpToReceiveCount(int n) {
    return 'بانتظار الاستلام ($n)';
  }

  @override
  String get erpVendorRefund => 'إشعار دائن من المورد';

  @override
  String erpVendorRefundsCount(int n) {
    return 'إشعارات دائنة من الموردين ($n)';
  }

  @override
  String erpWeOweCount(int n) {
    return 'مستحق علينا ($n)';
  }

  @override
  String erpWithFilesCount(int n) {
    return 'بها ملفات ($n)';
  }

  @override
  String erpWithoutPoCount(int n) {
    return 'بدون أمر شراء ($n)';
  }

  @override
  String get erpStatements => 'كشوف الحساب';

  @override
  String get erpCustomers => 'العملاء';

  @override
  String get erpSuppliers => 'الموردون';

  @override
  String get erpColLastActivity => 'آخر مستند';

  @override
  String erpLastActivity(String day) {
    return 'آخر مستند $day';
  }

  @override
  String get erpColOpenBalance => 'الرصيد المفتوح (ريال)';

  @override
  String erpOpenBalanceCount(int n) {
    return 'عليه رصيد مفتوح ($n)';
  }

  @override
  String get erpReadingStatement => 'جارٍ قراءة كشف الحساب من أودو…';

  @override
  String get erpWeOweThem => 'المستحق لهم';

  @override
  String get erpTheyOweUs => 'المستحق عليهم';

  @override
  String get erpVatNumber => 'الرقم الضريبي';

  @override
  String get erpReadOdooNow => 'اقرأ أودو الآن';

  @override
  String get srTitle => 'تقرير المبيعات';

  @override
  String get srPivot => 'جدول محوري';

  @override
  String get srGraph => 'رسم بياني';

  @override
  String get srMeasures => 'المقاييس';

  @override
  String get srMeasure => 'المقياس';

  @override
  String get srRows => 'الصفوف';

  @override
  String get srColumns => 'الأعمدة';

  @override
  String get srNone => 'لا شيء';

  @override
  String get srAddGroup => 'أضف تجميعًا';

  @override
  String get srSwap => 'بدّل الصفوف والأعمدة';

  @override
  String get srExpandAll => 'توسيع الكل';

  @override
  String get srCollapseAll => 'طي الكل';

  @override
  String get srTotal => 'الإجمالي';

  @override
  String get srOthers => 'أخرى';

  @override
  String get srBar => 'أعمدة';

  @override
  String get srLine => 'خطي';

  @override
  String get srPie => 'دائري';

  @override
  String get srStacked => 'مكدّس';

  @override
  String get srNoRows =>
      'تُقرأ بنود الطلبات لهذا التقرير مع مزامنة أودو القادمة (كل 15 دقيقة، أو \"اقرأ أودو الآن\").';

  @override
  String get srNothing => 'لا توجد بنود طلبات تطابق هذه الفلاتر.';

  @override
  String get srSalesOrders => 'أوامر البيع';

  @override
  String get srCancelled => 'ملغاة';

  @override
  String get srThisQuarter => 'هذا الربع';

  @override
  String get srLastYear => 'السنة الماضية';

  @override
  String get srUntaxed => 'الإجمالي قبل الضريبة';

  @override
  String get srTotalInclVat => 'الإجمالي شامل الضريبة';

  @override
  String get srQtyOrdered => 'الكمية المطلوبة';

  @override
  String get srQtyDelivered => 'الكمية المسلّمة';

  @override
  String get srQtyInvoiced => 'الكمية المفوترة';

  @override
  String get srQtyToInvoice => 'الكمية للفوترة';

  @override
  String get srAmountToInvoice => 'المبلغ للفوترة قبل الضريبة';

  @override
  String get srLineCount => 'عدد البنود';

  @override
  String get srOrderCount => 'الطلبات';

  @override
  String get srOrderDate => 'تاريخ الطلب';

  @override
  String get srTeam => 'فريق المبيعات';

  @override
  String get srCategory => 'فئة المنتج';

  @override
  String get srBrand => 'العلامة التجارية';

  @override
  String get srDecor => 'الديكور';

  @override
  String get srColor => 'اللون';

  @override
  String get srStatus => 'الحالة';

  @override
  String get srCompany => 'الشركة';

  @override
  String get srYear => 'السنة';

  @override
  String get srQuarter => 'الربع';

  @override
  String get srMonth => 'الشهر';

  @override
  String get srWeek => 'الأسبوع';

  @override
  String get srDay => 'اليوم';

  @override
  String get srDownload => 'تنزيل Excel';

  @override
  String get srReadAgain => 'اقرأ البنود مجددًا';

  @override
  String get srSearch => 'ابحث بالعميل، المندوب، المنتج، الديكور…';

  @override
  String srSummary(String lines, String orders) {
    return '$lines بند · $orders طلب';
  }

  @override
  String get srSortByGroup => 'ترتيب بالاسم';

  @override
  String srTopShown(int n) {
    return 'يظهر أول $n';
  }

  @override
  String get srDiscountPct => 'الخصم %';

  @override
  String get srDiscountAmount => 'مبلغ الخصم';

  @override
  String get srWeight => 'الوزن الإجمالي';

  @override
  String get srQtyToDeliver => 'الكمية للتسليم';

  @override
  String get srUnitPrice => 'سعر الوحدة';

  @override
  String get srAmountInvoiced => 'المبلغ المفوتر قبل الضريبة';

  @override
  String get srCount => 'العدد';

  @override
  String get srVolume => 'الحجم';

  @override
  String get srUom => 'وحدة القياس';

  @override
  String get srOrder => 'الطلب';

  @override
  String get srList => 'قائمة';

  @override
  String get srFavorites => 'المفضلة';

  @override
  String get srSaveFavorite => 'احفظ العرض الحالي…';

  @override
  String get srFavoriteName => 'الاسم';

  @override
  String get srUseByDefault => 'استخدمه افتراضيًا';

  @override
  String get srNoFavorites => 'لا توجد عروض محفوظة بعد';

  @override
  String get srSave => 'حفظ';

  @override
  String get srCancel => 'إلغاء';

  @override
  String get srGroupBy => 'تجميع حسب';

  @override
  String get srDeleteFavorite => 'حذف';

  @override
  String get erpAccessTitle => 'صلاحيات ERP';

  @override
  String get erpAccessSubtitle =>
      'ما يراه كل شخص في المنتجات والمبيعات والمحاسبة والمشتريات';

  @override
  String get erpAccessHint =>
      'حدّد هنا، في WPC، ما يحق لكل شخص رؤيته من بيانات أودو، لكل قسم على حدة. لا يرى أحد شيئًا حتى يُحدَّد له مستوى. التغييرات تُطبّق فورًا.';

  @override
  String get erpLevelNone => 'لا شيء';

  @override
  String get erpLevelOwn => 'الخاص به';

  @override
  String get erpLevelTeam => 'الفريق';

  @override
  String get erpLevelAll => 'الكل';

  @override
  String get erpLevelOwnHint =>
      'مستندات عملائه في WPC، والطلبات / الفواتير التي هو مندوبها في أودو (يتطلب ربط مستخدم أودو الخاص به).';

  @override
  String get erpLevelTeamHint =>
      'الخاصة به، ومستندات مندوبي المبيعات الذين هو مدير حساباتهم الرئيسي.';

  @override
  String get erpLevelAllHint => 'كل مستندات الشركتين.';

  @override
  String get erpAccessAreasHint =>
      'المبيعات = عروض الأسعار والطلبات وتسليماتها وتقرير المبيعات؛ التحليلات تتطلب المبيعات: الكل. التسليمات والاستلامات = كل التسليمات والاستلامات (المستودع) بدون الطلبات أو الأسعار. المشتريات تشمل أسعار الموردين. التكاليف = تكلفة المنتج في صفحة المنتج.';

  @override
  String get erpAreaStock => 'التسليمات والاستلامات';

  @override
  String get erpAccessCosts => 'التكاليف';

  @override
  String get erpAccessCostsHint =>
      'تكاليف المنتجات وأسعار الموردين في صفحات المنتجات (بيانات حساسة)';

  @override
  String get erpAccessPerson => 'الشخص';

  @override
  String get erpAccessDeveloper => 'المطوّر: يرى كل شيء';

  @override
  String erpAccessOdooUser(String name) {
    return 'مستخدم أودو: $name';
  }

  @override
  String get erpAccessNoOdooUser => 'لا يوجد مستخدم أودو مرتبط';

  @override
  String get erpAccessSearch => 'ابحث عن شخص';

  @override
  String erpAccessShowAll(int n) {
    return 'الجميع ($n)';
  }

  @override
  String erpAccessShowWith(int n) {
    return 'لديهم صلاحية ($n)';
  }

  @override
  String erpAccessShowWithout(int n) {
    return 'بدون صلاحية ($n)';
  }

  @override
  String get erpAccessFillDefaults => 'تعبئة من إعدادات الدور';

  @override
  String get erpAccessFillDefaultsBody =>
      'إعدادات الأدوار: مندوب المبيعات = المنتجات، المبيعات الخاصة به، المحاسبة الخاصة به؛ مدير الحسابات الرئيسية = نفس الشيء لفريقه؛ مدير المبيعات / المدير العام = كل شيء مع التكاليف؛ المحاسبة = المنتجات والمبيعات والمحاسبة والمشتريات (بدون التكاليف)؛ المشتريات = المنتجات والتسليمات والاستلامات والمشتريات مع التكاليف؛ مدير اللوجستيات = المنتجات والتسليمات والاستلامات. الأدوار الأخرى لا تحصل على شيء. يمكنك تعديل أي شخص بعد ذلك.';

  @override
  String erpAccessFillWithout(int n) {
    return 'من ليس لديهم صلاحية ($n)';
  }

  @override
  String erpAccessFillEveryone(int n) {
    return 'الجميع مع استبدال التعديلات ($n)';
  }

  @override
  String get erpAccessUseDefault => 'العودة لإعداد الدور';

  @override
  String get quoteTestBanner =>
      'قاعدة بيانات أودو التجريبية (wpc-test-data): عروض الأسعار هنا لا تصل إلى أودو الفعلي ولا تُرسل أي بريد.';

  @override
  String get quoteTestTitle => 'عروض أسعار تجريبية';

  @override
  String get quoteTestEmpty =>
      'لم يُنشأ أي عرض سعر من WPC بعد. اضغط \"عرض سعر جديد\" لتجربة واحد على قاعدة أودو التجريبية.';

  @override
  String get quoteNew => 'عرض سعر جديد';

  @override
  String get quoteCreate => 'إنشاء في أودو';

  @override
  String get quoteSaveChanges => 'حفظ في أودو';

  @override
  String get quoteEdit => 'تعديل';

  @override
  String quoteEditTitle(String name) {
    return 'تعديل $name';
  }

  @override
  String get quoteConfirm => 'تأكيد الطلب';

  @override
  String quoteConfirmAsk(String name) {
    return 'تأكيد $name كطلب بيع؟ سينشئ أودو التسليم الخاص به.';
  }

  @override
  String get quoteCancel => 'إلغاء';

  @override
  String quoteCancelAsk(String name) {
    return 'إلغاء $name؟ يُلغى تسليم الطلب المؤكد أيضًا. لن يُرسل أي بريد.';
  }

  @override
  String get quoteToDraft => 'إعادة إلى عرض سعر';

  @override
  String get quoteYes => 'نعم';

  @override
  String get quoteNotFound => 'عرض السعر غير موجود';

  @override
  String get demandColOrder => 'الطلب';

  @override
  String get demandColQuotation => 'عرض السعر';

  @override
  String get demandColValidUntil => 'صالح حتى';

  @override
  String get demandTotalReserved => 'إجمالي المحجوز';

  @override
  String get demandTotalQuoted => 'إجمالي المعروض';

  @override
  String demandColQty(String uom) {
    return 'الكمية ($uom)';
  }

  @override
  String get demandReservedFor => 'محجوز لـ';

  @override
  String get demandNothingReserved => 'لا يوجد شيء محجوز الآن.';

  @override
  String demandActiveQuotes(int count) {
    return 'عروض أسعار نشطة ($count)';
  }

  @override
  String demandQuotedTotal(String qty) {
    return '$qty مطلوب في العروض';
  }

  @override
  String get demandNoQuotes => 'لا يوجد عرض سعر نشط لهذا المنتج.';

  @override
  String get demandHiddenCustomer => 'عميل لمندوب آخر';

  @override
  String get demandTransfer => 'تحويل داخلي';

  @override
  String get demandProduction => 'تصنيع';

  @override
  String get demandPartial => 'محجوز جزئياً';

  @override
  String demandPartialOf(String qty) {
    return 'محجوز جزئياً – المطلوب $qty';
  }

  @override
  String demandValidUntil(String date) {
    return 'صالح حتى $date';
  }

  @override
  String get demandReading => 'جارٍ القراءة من أودو…';

  @override
  String demandReadAt(String time) {
    return 'من أودو الساعة $time';
  }

  @override
  String get quoteDocsChecking => 'جارٍ البحث في أودو عن التسليمات والفواتير…';

  @override
  String get quoteDocsCheck => 'البحث في أودو عن التسليمات والفواتير';

  @override
  String quoteDocsChecked(String time) {
    return 'قُرئت التسليمات والفواتير من أودو الساعة $time';
  }

  @override
  String get quoteInvoiceNoPdf => 'يُنشئ أودو ملف PDF للفاتورة بعد ترحيلها.';

  @override
  String quoteOpenQuotation(String name) {
    return 'فتح $name';
  }

  @override
  String get quoteNotAllowed =>
      'لا يحق لك إنشاء عروض أسعار. اطلب ذلك من مدير المبيعات (الإعدادات ← صلاحيات ERP).';

  @override
  String get quoteSending => 'جارٍ الإرسال إلى أودو…';

  @override
  String get quoteQueued => 'بانتظار دوره…';

  @override
  String get quoteRunning => 'أودو يعمل عليه…';

  @override
  String get quoteFailed => 'لم يقبله أودو';

  @override
  String get quoteConflictTitle => 'تغيّر في أودو';

  @override
  String get quoteConflict =>
      'عدّل أحدهم هذا الطلب في أودو بعد أن فتحته. تعرض الصفحة الآن أحدث نسخة: راجعها وحاول مجددًا.';

  @override
  String get quoteCustomer => 'العميل';

  @override
  String get quoteNotLinked =>
      'هذا العميل غير مرتبط بجهة اتصال في أودو بعد، لذا لا يمكن إنشاء عرض سعر له.';

  @override
  String get quoteOdooContact => 'جهة الاتصال في أودو';

  @override
  String quoteOdooContactIs(String name) {
    return 'جهة الاتصال في أودو: $name';
  }

  @override
  String get quoteCompany => 'الشركة';

  @override
  String get quoteCompanyWpc => 'Wood Panels Co';

  @override
  String get quoteCompanyServiceCenter => 'WPC Service Center';

  @override
  String get quoteOdooDefault => 'الافتراضي في أودو';

  @override
  String get quoteCustomerRef => 'مرجع العميل';

  @override
  String get quoteProduct => 'المنتج';

  @override
  String get quoteQty => 'الكمية';

  @override
  String get quotePrice => 'سعر الوحدة';

  @override
  String get quoteDiscount => 'الخصم';

  @override
  String get quotePriceHint =>
      'يبدأ السعر بسعر بيع المنتج؛ غيّره لإعطاء هذا العميل سعرًا آخر.';

  @override
  String get quoteAddLine => 'إضافة منتج';

  @override
  String get quoteRemoveLine => 'حذف السطر';

  @override
  String get quoteAddSection => 'إضافة قسم';

  @override
  String get quoteAddNote => 'إضافة ملاحظة';

  @override
  String get quoteSectionHint => 'عنوان القسم، مثل المطبخ';

  @override
  String get quoteNoteHint => 'ملاحظة تظهر في عرض السعر';

  @override
  String get quoteDescription => 'الوصف (يظهر تحت المنتج)';

  @override
  String get quoteAddDescription => 'إضافة وصف';

  @override
  String get quoteSubtotal => 'المجموع الفرعي';

  @override
  String get quoteNeedText => 'القسم أو الملاحظة يحتاج إلى نص';

  @override
  String get quoteTabHint =>
      'الضغط على Tab في آخر خانة من آخر سطر يضيف سطر منتج جديد. اسحب ⋮⋮ لنقل سطر أو قسم.';

  @override
  String get quoteDragHint => 'اسحب لنقل هذا السطر';

  @override
  String quotePdfSaved(String when) {
    return 'ملف PDF من أودو محفوظ في WPC ($when) – زر مشاركة PDF يستخدمه دون الرجوع إلى أودو';
  }

  @override
  String get quotePdfPreparing =>
      'جارٍ تجهيز ملف PDF – يرجى الانتظار. سيُفتح تلقائياً فور جاهزيته.';

  @override
  String get quotePdfPreparingShort => 'جارٍ تجهيز PDF…';

  @override
  String quoteLangIs(String lang) {
    return 'يُصدر أودو عرض السعر هذا باللغة $lang';
  }

  @override
  String get quoteLangArabic => 'العربية';

  @override
  String get quoteLangEnglish => 'الإنجليزية';

  @override
  String get quoteLangNotSet => 'لم تُحدَّد لغة للعميل في أودو';

  @override
  String get quoteLangChecking => 'جارٍ التحقق من لغة عرض السعر…';

  @override
  String get quoteLangUnknown => 'تعذّرت قراءة لغة العميل من أودو';

  @override
  String get quoteLangHint =>
      'لتغييرها، غيّر لغة العميل في جهة الاتصال الخاصة به في أودو';

  @override
  String quoteStockShort(
    String free,
    String uom,
    String warehouse,
    String asked,
  ) {
    return 'المتاح $free $uom فقط في $warehouse – المطلوب في عرض السعر $asked';
  }

  @override
  String quoteStockNone(String warehouse, String asked, String uom) {
    return 'غير متوفر في $warehouse – المطلوب في عرض السعر $asked $uom';
  }

  @override
  String quoteStockElsewhere(String list) {
    return 'متوفر بما يكفي في $list';
  }

  @override
  String quoteStockFrom(String warehouse) {
    return 'يُفحص المخزون في $warehouse';
  }

  @override
  String quoteStockFromAt(String warehouse, String when) {
    return 'يُفحص المخزون في $warehouse (المخزون حتى $when)';
  }

  @override
  String get quoteStockInfo => 'المخزون في كل المستودعات';

  @override
  String get quoteStockThisClient => 'لهذا العميل';

  @override
  String get quoteStockTotal => 'الإجمالي';

  @override
  String get quoteStockNotTracked => 'أودو لا يتتبع مخزون هذا المنتج.';

  @override
  String quoteStockAsOf(String when) {
    return 'المخزون حتى $when';
  }

  @override
  String get quoteTerms => 'الشروط والأحكام';

  @override
  String get quoteTemplate => 'قالب عرض السعر';

  @override
  String get quoteNoTemplate => 'بدون قالب';

  @override
  String get quoteEditTerms => 'تغيير الشروط لهذا العرض';

  @override
  String get quoteTermsFromTemplate => 'يضيف Odoo هذه الشروط من القالب.';

  @override
  String get quoteTermsLoading =>
      'جارٍ تحميل قوالب Odoo… (تظهر بعد مزامنة المنتجات التالية)';

  @override
  String get quoteTermsTab => 'الشروط';

  @override
  String get quoteNoTerms => 'لا توجد شروط في هذا العرض.';

  @override
  String get quoteNote => 'الشروط والأحكام / ملاحظة';

  @override
  String quoteEstimate(String amount) {
    return 'تقدير قبل الضريبة: $amount (أودو يحدد الأسعار النهائية)';
  }

  @override
  String get quoteNeedCustomer => 'اختر عميلًا مرتبطًا بأودو';

  @override
  String get quoteNeedCompany => 'اختر الشركة';

  @override
  String get quoteNeedLines => 'أضف منتجًا واحدًا على الأقل';

  @override
  String get quoteNeedProduct => 'اختر منتجًا';

  @override
  String get quoteBadQty => 'يجب أن تكون كل كمية أكبر من 0';

  @override
  String get quoteBadPrice => 'لا يمكن أن يكون السعر سالبًا';

  @override
  String get quoteBadDiscount => 'يجب أن يكون الخصم بين 0 و100 %';

  @override
  String get erpAccessQuotes => 'عروض الأسعار';

  @override
  String get erpAccessQuotesHint =>
      'يمكنه إنشاء عروض الأسعار وتعديلها وتأكيدها وإلغاؤها من WPC للعملاء الذين يغطيهم مستوى المبيعات (قاعدة أودو التجريبية حاليًا)';

  @override
  String get erpAccessPurchases => 'أوامر الشراء';

  @override
  String get erpAccessPurchasesHint =>
      'يمكنه إنشاء طلبات عروض الأسعار وأوامر الشراء وتعديلها وتأكيدها وإلغاؤها، وكتابة الحد الأدنى والأقصى المحسوبين في أودو (قاعدة الاختبار حالياً). يتطلب صلاحية المشتريات \"الكل\"';

  @override
  String get poTestTitle => 'طلبات عروض أسعار تجريبية';

  @override
  String get poTestEmpty =>
      'لا توجد طلبات عروض أسعار من WPC بعد. اضغط \"طلب عرض أسعار جديد\" – يُكتب في قاعدة اختبار أودو فقط، وليس الحية.';

  @override
  String get poNew => 'طلب عرض أسعار جديد';

  @override
  String get poCreate => 'إنشاء طلب عرض الأسعار';

  @override
  String get poDocsChecking => 'جارٍ التحقق من الاستلامات والفواتير في Odoo…';

  @override
  String get poDocsCheck => 'التحقق من الاستلامات والفواتير في Odoo';

  @override
  String poDocsChecked(String time) {
    return 'تمت قراءة الاستلامات والفواتير من Odoo الساعة $time';
  }

  @override
  String get poCreateOrder => 'إنشاء أمر شراء';

  @override
  String get poCreateOrderHint =>
      'ينشئ الأمر في Odoo ويؤكده مباشرة دون مرحلة طلب عرض الأسعار (للمنتجات التي تُشترى دون سؤال المورد أولاً)';

  @override
  String poEditTitle(String name) {
    return 'تعديل $name';
  }

  @override
  String get poConfirm => 'تأكيد الطلب';

  @override
  String poConfirmAsk(String name) {
    return 'تأكيد $name كأمر شراء؟';
  }

  @override
  String poCancelAsk(String name) {
    return 'إلغاء $name؟';
  }

  @override
  String get poToDraft => 'إرجاع إلى طلب عرض أسعار';

  @override
  String get poNotAllowed =>
      'لا يمكنك إنشاء أوامر شراء. اطلب من مدير المبيعات تفعيل \"أوامر الشراء\" لك في صلاحيات ERP.';

  @override
  String get poNeedVendor => 'اختر المورد';

  @override
  String get poTerms => 'الشروط والأحكام';

  @override
  String get poTermsHint =>
      'اختياري – الشحن، التغليف، الدفع … (تُطبع على الطلب)';

  @override
  String get poPriceHint =>
      'اترك السعر فارغاً ليستخدم أودو قائمة أسعار المورد. يعرض كل سطر ما هو مطلوب مسبقاً وعدد العملاء الذين لديهم الصنف في عرض سعر مفتوح.';

  @override
  String get poOdooPrice => 'سعر أودو';

  @override
  String poEstimate(String amount) {
    return 'تقدير (الأسعار المكتوبة): $amount';
  }

  @override
  String get poProductInfo => 'المخزون والطلبات والحد الأدنى والأقصى';

  @override
  String poAlreadyOrdered(String qty, String uom, String orders) {
    return 'مطلوب مسبقاً: $qty $uom لم تصل بعد في $orders';
  }

  @override
  String poQuotedBy(int customers, int orders, String qty, String uom) {
    String _temp0 = intl.Intl.pluralLogic(
      customers,
      locale: localeName,
      other: '$customers عملاء',
      one: 'عميل واحد',
    );
    String _temp1 = intl.Intl.pluralLogic(
      orders,
      locale: localeName,
      other: '$orders عروض أسعار مفتوحة',
      one: 'عرض سعر مفتوح واحد',
    );
    return 'معروض على $_temp0 في $_temp1 ($qty $uom)';
  }

  @override
  String poQuotedShort(int customers, String qty) {
    return '$customers عملاء · $qty';
  }

  @override
  String poFreeStock(String qty, String uom) {
    return 'متاح $qty $uom';
  }

  @override
  String poSoldMonth(String qty) {
    return 'يُباع $qty شهرياً';
  }

  @override
  String poMinMax(String min, String max) {
    return 'الحد الأدنى / الأقصى $min / $max';
  }

  @override
  String poVendorPrice(String price) {
    return 'سعر المورد $price';
  }

  @override
  String poBelowMin(String qty, String uom) {
    return 'أقل من الحد الأدنى – اطلب $qty $uom للوصول إلى الحد الأقصى';
  }

  @override
  String get poCoversMax => 'هذا الطلب يرفع المخزون إلى الحد الأقصى';

  @override
  String get poOnRfqs => 'في طلبات العروض';

  @override
  String get poOpenOrders => 'طلبات العروض وأوامر الشراء المفتوحة';

  @override
  String get poNoOpenOrders => 'لا يوجد شيء مطلوب.';

  @override
  String get poOpenQty => 'لم يصل بعد';

  @override
  String get poTestTag => 'تجريبي';

  @override
  String get poVendorPrices => 'أسعار الموردين (أودو)';

  @override
  String poMinQty(String qty) {
    return 'من $qty';
  }

  @override
  String get poStockPerWarehouse => 'المخزون في كل مستودع';

  @override
  String get reorderTitle => 'الحد الأدنى والأقصى';

  @override
  String get reorderEmpty => 'لا توجد منتجات مطابقة.';

  @override
  String get reorderFirstSync =>
      'تُقرأ بيانات التخطيط من أودو كل 15 دقيقة – اضغط \"اقرأ أودو الآن\" للقراءة الأولى.';

  @override
  String reorderToOrderShort(String qty, String uom) {
    return 'اطلب $qty $uom';
  }

  @override
  String reorderCardSold(String qty, String uom, String free) {
    return 'يُباع $qty $uom شهرياً · متاح $free';
  }

  @override
  String reorderCardMinMax(String calc, String odoo) {
    return 'الحد الأدنى / الأقصى $calc · أودو $odoo';
  }

  @override
  String get reorderColAverage => 'المباع شهرياً';

  @override
  String get reorderColOnOrder => 'مطلوب';

  @override
  String get reorderColQuoted => 'معروض على العملاء';

  @override
  String get reorderColLead => 'أيام التوريد';

  @override
  String get reorderColSuggested => 'الحد الأدنى / الأقصى (محسوب)';

  @override
  String get reorderColOdoo => 'الحد الأدنى / الأقصى في أودو';

  @override
  String get reorderColToOrder => 'للطلب';

  @override
  String reorderMonthsShort(String months) {
    return 'مخزون $months أشهر';
  }

  @override
  String reorderRfqShort(String qty) {
    return '+ $qty في طلبات العروض';
  }

  @override
  String reorderCustomers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n عملاء',
      one: 'عميل واحد',
    );
    return '$_temp0';
  }

  @override
  String get reorderNoSales => 'لا مبيعات';

  @override
  String reorderTestApplied(String minmax) {
    return 'قاعدة الاختبار: $minmax';
  }

  @override
  String reorderBelowCount(int n) {
    return 'أقل من الحد الأدنى ($n)';
  }

  @override
  String reorderDiffersCount(int n) {
    return 'يختلف عن أودو ($n)';
  }

  @override
  String reorderNoRuleCount(int n) {
    return 'لا قاعدة في أودو ($n)';
  }

  @override
  String reorderOnOrderCount(int n) {
    return 'مطلوب ($n)';
  }

  @override
  String reorderQuotedCount(int n) {
    return 'معروض على العملاء ($n)';
  }

  @override
  String reorderNoSalesCount(int n) {
    return 'بدون مبيعات ($n)';
  }

  @override
  String reorderApplyButton(int n) {
    return 'كتابة الحد الأدنى والأقصى في أودو ($n)';
  }

  @override
  String reorderRfqButton(int n) {
    return 'طلب عرض أسعار جديد بالأصناف الـ $n الأقل من الحد الأدنى';
  }

  @override
  String get reorderApplyTitle => 'كتابة الحد الأدنى والأقصى في أودو';

  @override
  String reorderApplyAsk(int n, String warehouse) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n منتجات',
      one: 'منتج واحد',
    );
    return 'كتابة الحد الأدنى والأقصى المحسوبين لـ $_temp0 في قواعد إعادة الطلب لـ $warehouse على قاعدة اختبار أودو؟ تُنشأ القواعد غير الموجودة.';
  }

  @override
  String get reorderApplyLimit =>
      'بحد أقصى 300 في المرة – تُكتب أول 300 معروضة.';

  @override
  String get reorderApply => 'كتابة';

  @override
  String reorderApplied(
    String updated,
    String created,
    String unchanged,
    String failed,
  ) {
    return 'قاعدة اختبار أودو: $updated عُدّلت، $created أُضيفت، $unchanged صحيحة مسبقاً، $failed فشلت';
  }

  @override
  String get reorderSummaryHint =>
      'اضغط على منتج لعرض طلباته وأسعار الموردين وعروض أسعار العملاء. تعمل الأزرار على المنتجات المعروضة (استخدم الفلاتر).';

  @override
  String get reorderSettingsTitle => 'إعدادات الحد الأدنى والأقصى';

  @override
  String reorderSettingsLine(
    int months,
    String cover,
    int lead,
    String warehouse,
  ) {
    return 'متوسط $months أشهر · الاحتفاظ بمخزون $cover أشهر · مدة التوريد $lead يوماً · $warehouse';
  }

  @override
  String get reorderFormula =>
      'الحد الأدنى = متوسط المباع شهرياً × أشهر المخزون المطلوبة. الحد الأقصى = الحد الأدنى + ما يُباع خلال مدة التوريد. رقم واحد لكل منتج للشركة كلها، مقرّب للأعلى إلى مضاعف الطلب في قاعدة أودو، ويُكتب في قاعدة مستودع إعادة التزويد.';

  @override
  String get reorderSalesMonths => 'أشهر المبيعات (المتوسط)';

  @override
  String get reorderCoverMonths => 'أشهر المخزون المطلوبة (الحد الأدنى)';

  @override
  String get reorderLeadDaysLabel => 'مدة التوريد (أيام)';

  @override
  String get reorderWarehouse => 'مستودع إعادة التزويد (قاعدة أودو)';

  @override
  String get reorderVendorLead => 'مدة التوريد لكل مورد';

  @override
  String get reorderVendorLeadAdd => 'مدة توريد مورد';

  @override
  String get reorderVendorLeadNone => 'نفس مدة التوريد لكل الموردين.';

  @override
  String reorderLeadDays(int n) {
    return '$n يوماً';
  }

  @override
  String get reorderSettingsSaved => 'تم حفظ إعدادات الحد الأدنى والأقصى';

  @override
  String get reorderMinMaxTitle => 'الحد الأدنى والأقصى';

  @override
  String reorderExplain(
    String avg,
    String uom,
    int months,
    String cover,
    String min,
    int lead,
    String max,
  ) {
    return 'يُباع $avg $uom شهرياً (متوسط $months أشهر). الحد الأدنى = $avg × $cover أشهر = $min. الحد الأقصى = الحد الأدنى + مبيعات $lead يوماً = $max.';
  }

  @override
  String get reorderOdooNone =>
      'لا توجد قاعدة إعادة طلب له في أودو في مستودع إعادة التزويد.';

  @override
  String reorderOdooIs(String min, String max) {
    return 'في أودو حالياً: الحد الأدنى $min، الحد الأقصى $max.';
  }

  @override
  String poLastPaid(
    String price,
    String uom,
    String vendor,
    String order,
    String date,
  ) {
    return 'آخر سعر شراء $price / $uom من $vendor · $order · $date';
  }

  @override
  String get poLastPrices => 'آخر أسعار الشراء';

  @override
  String get receiveTitle => 'استلام البضاعة';

  @override
  String get receiveCheck => 'قراءة الاستلامات المفتوحة من Odoo مرة أخرى';

  @override
  String get receiveChecking => 'جارٍ قراءة الاستلامات المفتوحة من Odoo…';

  @override
  String receiveChecked(String time) {
    return 'تمت القراءة من Odoo الساعة $time';
  }

  @override
  String get receiveSearch => 'ابحث عن استلام أو مورد أو أمر أو منتج';

  @override
  String get receiveEmpty => 'لا توجد استلامات بانتظار الاستلام';

  @override
  String receiveLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منتجات',
      one: 'منتج واحد',
    );
    return '$_temp0';
  }

  @override
  String receiveOrdered(String qty, String uom) {
    return 'المطلوب $qty $uom';
  }

  @override
  String get receiveReceived => 'المستلم';

  @override
  String receiveGot(String qty, String uom) {
    return 'تم استلام $qty $uom';
  }

  @override
  String get receiveAllOfIt => 'وصلت الكمية كاملة';

  @override
  String get receiveFillAll => 'وصل كل شيء';

  @override
  String get receiveClearAll => 'مسح الكل';

  @override
  String get receiveValidate => 'تأكيد الاستلام';

  @override
  String receiveExpected(String day) {
    return 'المتوقع $day';
  }

  @override
  String get receiveViewOnly =>
      'يمكنك رؤية هذا الاستلام لكن لا يمكنك تأكيده. اطلب ذلك من مدير المبيعات (الإعدادات ← صلاحيات ERP ← استلام البضاعة).';

  @override
  String receiveNotOpen(String state) {
    return 'حالة هذا الاستلام $state – لا يوجد ما يُستلم.';
  }

  @override
  String get receiveEnterQty => 'أدخل كمية مستلمة واحدة على الأقل';

  @override
  String get receiveShortTitle => 'لم يصل كل شيء';

  @override
  String get receiveShortBody =>
      'وصلت بعض المنتجات ناقصة. هل سيرسل المورد الباقي لاحقاً؟';

  @override
  String get receiveBackorder => 'نعم – احتفظ بالباقي كطلب متأخر';

  @override
  String get receiveNoBackorder => 'لا – أغلقه ناقصاً';

  @override
  String get receiveOverTitle => 'أكثر من المطلوب';

  @override
  String get receiveOverBody =>
      'بعض الكميات أكثر من المطلوب. هل تريد استلامها على أي حال؟';

  @override
  String get receiveAnyway => 'استلم على أي حال';

  @override
  String receiveDone(String name) {
    return 'تم استلام $name';
  }

  @override
  String receiveDoneBackorder(String name, String backorder) {
    return 'تم استلام $name – الباقي بانتظار الاستلام في $backorder';
  }

  @override
  String get erpAccessReceives => 'استلام البضاعة';

  @override
  String get erpAccessReceivesHint =>
      'يمكنه إدخال الكميات المستلمة وتأكيد الاستلامات (قاعدة اختبار أودو حالياً). يتطلب صلاحية التسليمات والاستلامات \"الكل\"';

  @override
  String receiveToReceive(int count) {
    return 'للاستلام ($count)';
  }

  @override
  String receiveReceivedTab(int count) {
    return 'تم استلامها ($count)';
  }

  @override
  String get receiveNoneReceived => 'لم يُستلم شيء خلال آخر 30 يوماً';

  @override
  String get returnToVendor => 'إرجاع إلى المورد';

  @override
  String returnTitle(String name) {
    return 'إرجاع – $name';
  }

  @override
  String returnSent(String qty, String uom) {
    return 'أُعيد $qty $uom';
  }

  @override
  String returnReturnedQty(String qty, String uom) {
    return 'أُرجع $qty $uom';
  }

  @override
  String returnOfReceipt(String name) {
    return 'إرجاع من $name';
  }

  @override
  String returnsTitle(int count) {
    return 'المرتجعات إلى المورد ($count)';
  }

  @override
  String get returnHowMany => 'كم سيُرجع؟';

  @override
  String get returnQtyLabel => 'إرجاع';

  @override
  String get returnAllOfIt => 'إرجاع الكمية كاملة';

  @override
  String returnAtMost(String qty) {
    return 'بحد أقصى $qty';
  }

  @override
  String get returnReasonTitle => 'السبب *';

  @override
  String get returnReasonDamaged => 'تالف';

  @override
  String get returnReasonWrongItem => 'صنف خاطئ';

  @override
  String get returnReasonExtra => 'أكثر من المطلوب';

  @override
  String get returnReasonQuality => 'مشكلة في الجودة';

  @override
  String get returnReasonOther => 'أخرى';

  @override
  String get returnNote => 'التفاصيل (اختياري)';

  @override
  String get returnNoteRequired => 'التفاصيل *';

  @override
  String get returnProblemQty => 'أدخل الكمية التي ستُرجع';

  @override
  String get returnProblemTooMuch => 'أكثر مما يمكن إرجاعه في أحد البنود';

  @override
  String get returnProblemReason => 'اختر سبباً';

  @override
  String get returnProblemNote => 'اكتب سبب إرجاع البضاعة';

  @override
  String get returnLowersReceived =>
      'تنخفض الكمية المستلمة في أمر الشراء بمقدار ما يُرجع، فيتوقع قسم المحاسبة إشعاراً دائناً أو بديلاً من المورد.';

  @override
  String returnConfirmTitle(String vendor) {
    return 'إرجاع إلى $vendor؟';
  }

  @override
  String get returnConfirmBody =>
      'تخرج البضاعة من المخزون الآن ويسجل Odoo عملية الإرجاع.';

  @override
  String returnDone(String name) {
    return 'تم الإرجاع – $name';
  }

  @override
  String get returnNothingLeft => 'أُرجع كل ما في هذا الاستلام بالفعل.';

  @override
  String get returnPill => 'مرتجع';

  @override
  String get erpAccessWarehouses => 'المستودعات';

  @override
  String get erpAccessWarehousesHint =>
      'الاستلام والمرتجعات: إيصالات هذه المستودعات فقط. بدون اختيار = كل المستودعات.';

  @override
  String erpAccessWarehousesOf(String name) {
    return 'مستودعات $name';
  }

  @override
  String get erpAccessAllWarehouses => 'كل المستودعات';

  @override
  String receiveOtherWarehouse(String warehouse) {
    return 'هذا الإيصال لمستودع $warehouse وليس من مستودعاتك – يمكنك الاطلاع عليه فقط.';
  }

  @override
  String get returnPhotosTitle => 'صور البضاعة المرتجعة (التلف، الملصقات)';

  @override
  String receivePhotosMax(int count) {
    return '$count ملفات كحد أقصى في المرة الواحدة';
  }

  @override
  String receivePhotosAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أضيفت $count ملفات وأرفقت في أودو',
      one: 'أضيف ملف واحد وأرفق في أودو',
    );
    return '$_temp0';
  }

  @override
  String receivePhotosTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'الصور وسند التسليم ($count)',
      zero: 'الصور وسند التسليم',
    );
    return '$_temp0';
  }

  @override
  String get receiveAddPhoto => 'إضافة صورة';

  @override
  String get receivePhotosHint =>
      'صوّر سند التسليم من المورد وأي تلف. تُرسل مع الاستلام وتُرفق به في أودو.';

  @override
  String get receivePhotosHintLater =>
      'أضف سند التسليم أو الصور الآن – تُرفق بالإيصال في أودو فوراً.';

  @override
  String get receivePhotoInOdoo => 'في أودو';

  @override
  String get receivePhotoWaiting => 'تُرسل مع الاستلام';

  @override
  String get erpAccessBills => 'فواتير الموردين';

  @override
  String get erpAccessBillsHint =>
      'يمكنه إدخال فواتير الموردين وتأكيدها وإعادتها إلى مسودة وإلغاؤها (قاعدة اختبار أودو حالياً). يتطلب صلاحية المشتريات \"الكل\"';

  @override
  String get billTestTitle => 'فواتير موردين تجريبية';

  @override
  String get billTestEmpty =>
      'لا توجد فواتير موردين في قاعدة الاختبار بعد. أنشئ واحدة من أمر شراء تجريبي مؤكَّد (\"إنشاء فاتورة\") أو ابدأ فاتورة بدون أمر.';

  @override
  String get billCreateFromPo => 'إنشاء فاتورة';

  @override
  String get billNoPo => 'فاتورة بدون أمر';

  @override
  String billForOrder(String order) {
    return 'فاتورة لـ $order';
  }

  @override
  String billEditTitle(String name) {
    return 'تعديل $name';
  }

  @override
  String get billDate => 'تاريخ الفاتورة';

  @override
  String get billDue => 'تاريخ الاستحقاق';

  @override
  String get billDueHint => 'فارغ = حسب شروط الدفع';

  @override
  String get billRef => 'مرجع الفاتورة';

  @override
  String get billRefHint => 'رقم فاتورة المورد';

  @override
  String get billLinesFromPo => 'بنود الأمر – الكمية المراد فوترتها';

  @override
  String get billZeroLeftOut =>
      'تبدأ بما استُلم ولم يُفوتر بعد. البنود المتروكة على 0 لا تُضاف إلى الفاتورة.';

  @override
  String billLineFacts(
    String ordered,
    String received,
    String billed,
    String uom,
  ) {
    return 'المطلوب $ordered · المستلم $received · المفوتر $billed $uom';
  }

  @override
  String get billTooMuch =>
      'أكثر مما يتوقع أودو فوترته (المستلم / المطلوب − المفوتر)';

  @override
  String get billTooMuchTitle => 'فوترة أكثر من المتوقع؟';

  @override
  String billTooMuchBody(String lines) {
    return 'هذه البنود تُفوتر أكثر مما استُلم أو طُلب ولم يُفوتر بعد: $lines. أودو يسمح بذلك.';
  }

  @override
  String get billLineProductOrText => 'منتج أو وصف';

  @override
  String get billLineText => 'الوصف';

  @override
  String get billAddLine => 'إضافة بند';

  @override
  String billUntaxedTotal(String amount) {
    return 'الإجمالي بدون ضريبة: $amount';
  }

  @override
  String get billTaxNote =>
      'يضيف أودو ضريبة القيمة المضافة حسب ضرائب الأمر / المنتج';

  @override
  String get billSaveDraft => 'حفظ كمسودة';

  @override
  String get billSaveConfirm => 'حفظ وتأكيد';

  @override
  String get billConfirm => 'تأكيد الفاتورة';

  @override
  String billConfirmAsk(String name) {
    return 'تأكيد $name؟ سيُرحّلها أودو إلى الحسابات.';
  }

  @override
  String get billToDraft => 'إعادة إلى مسودة';

  @override
  String get billCancel => 'إلغاء الفاتورة';

  @override
  String billCancelAsk(String name) {
    return 'إلغاء $name؟';
  }

  @override
  String get billNeedDate => 'اختر تاريخ الفاتورة';

  @override
  String get billDueBefore => 'تاريخ الاستحقاق قبل تاريخ الفاتورة';

  @override
  String get billNeedLines => 'أضف بنداً واحداً على الأقل بكمية';

  @override
  String get billBadPrice => 'كل بند يحتاج سعراً (0 أو أكثر)';

  @override
  String get billNeedProduct => 'اختر منتجاً أو اكتب وصفاً في كل بند';

  @override
  String get billNotAllowed =>
      'يمكنك رؤية فواتير الموردين لكن لا يمكنك إدخالها. اطلب من مدير المبيعات (الإعدادات ← صلاحيات ERP ← فواتير الموردين).';

  @override
  String billPostFailed(String error) {
    return 'حُفظت كمسودة، لكن أودو لم يؤكدها: $error';
  }

  @override
  String get vendorTestTitle => 'موردون تجريبيون';

  @override
  String get vendorTestEmpty => 'لم يُضف أي مورد من WPC بعد.';

  @override
  String get vendorNew => 'إضافة مورد';

  @override
  String get vendorAddNew => 'مورد جديد';

  @override
  String vendorEditTitle(String name) {
    return 'تعديل $name';
  }

  @override
  String get vendorIsCompany => 'شركة';

  @override
  String get vendorIsPerson => 'فرد';

  @override
  String get vendorName => 'الاسم';

  @override
  String get vendorVat => 'الرقم الضريبي';

  @override
  String get vendorCr => 'رقم السجل التجاري';

  @override
  String get vendorPhone => 'الهاتف';

  @override
  String get vendorMobile => 'الجوال';

  @override
  String get vendorEmail => 'البريد الإلكتروني';

  @override
  String get vendorStreet => 'الشارع';

  @override
  String get vendorCity => 'المدينة';

  @override
  String get vendorCountry => 'الدولة';

  @override
  String get vendorNoCountry => 'غير محددة';

  @override
  String get vendorCurrency => 'عملة الشراء';

  @override
  String get vendorCurrencyHint =>
      'يستخدمها أودو في طلبات عروض الأسعار لهذا المورد';

  @override
  String get vendorCurrencyDefault => 'عملة الشركة (ريال)';

  @override
  String get vendorNotes => 'ملاحظات';

  @override
  String get vendorNeedName => 'اكتب اسم المورد';

  @override
  String get vendorBadVat => 'الرقم الضريبي السعودي 15 رقماً يبدأ وينتهي بـ 3';

  @override
  String get vendorBadEmail => 'البريد الإلكتروني لا يبدو صحيحاً';

  @override
  String get vendorDuplicateNote =>
      'يرفض أودو مورداً له نفس الرقم الضريبي أو السجل التجاري أو الاسم لجهة موجودة – استخدمها بدلاً منه.';

  @override
  String vendorSaved(String name) {
    return 'حُفظ $name في أودو';
  }

  @override
  String get vendorBadVatForeign => 'الرقم الضريبي من 5 إلى 20 حرفًا ورقمًا';

  @override
  String get vendorBadCr => 'رقم السجل التجاري السعودي 10 أرقام';

  @override
  String get vendorBadCrForeign => 'رقم التسجيل من 3 إلى 20 حرفًا ورقمًا';

  @override
  String get vendorPhoneHint => '05X XXX XXXX أو 011 XXX XXXX أو + رمز الدولة';

  @override
  String get vendorMobileHint => '05X XXX XXXX أو + رمز الدولة';

  @override
  String get vendorPhoneHintForeign => 'مع رمز الدولة، مثل ‎+971 4 123 4567';

  @override
  String get vendorBadPhone => 'رقم الهاتف غير صحيح';

  @override
  String get vendorBadMobile => 'رقم الجوال السعودي 05X XXX XXXX';

  @override
  String get vendorPhoneNeedsCode =>
      'ابدأ الرقم الأجنبي برمز الدولة، مثل ‎+971…';

  @override
  String get vendorEmailHint => 'name@company.com';

  @override
  String get vendorBank => 'الحساب البنكي';

  @override
  String get vendorBankNote =>
      'اختياري. يستخدمه أودو للدفع لهذا المورد. يُرفض الحساب إذا كان لجهة أخرى في أودو.';

  @override
  String get vendorIban => 'الآيبان';

  @override
  String get vendorIbanOrAccount => 'الآيبان أو رقم الحساب';

  @override
  String get vendorBankName => 'البنك';

  @override
  String get vendorBic => 'سويفت / BIC';

  @override
  String get vendorHolder => 'صاحب الحساب';

  @override
  String vendorHolderHint(String name) {
    return 'اتركه فارغًا = $name';
  }

  @override
  String vendorBankFound(String bank, String bic) {
    return '$bank · $bic';
  }

  @override
  String get vendorNoAccount => 'اكتب الآيبان أو رقم الحساب';

  @override
  String get vendorBadIban =>
      'الآيبان السعودي يبدأ بـ SA ثم 22 خانة (24 في المجموع) – تحقق من الرقم';

  @override
  String get vendorBadIbanForeign => 'الآيبان غير صحيح – تحقق من الرقم';

  @override
  String get vendorBadAccount => 'رقم الحساب غير صحيح';

  @override
  String get vendorBadBic => 'رمز السويفت 8 أو 11 حرفًا ورقمًا';

  @override
  String billCreditFor(String bill) {
    return 'إشعار دائن للفاتورة $bill';
  }

  @override
  String billCreditForOrder(String order) {
    return 'إشعار دائن لـ $order';
  }

  @override
  String get billCreditForReturn => 'تسجيل الإشعار الدائن من المورد';

  @override
  String get billCreditFromPo => 'إشعار دائن';

  @override
  String billCreditLineFacts(String billed, String left, String uom) {
    return 'في الفاتورة: $billed · المتبقي للإشعار: $left $uom';
  }

  @override
  String get billCreditLinesFromBill => 'بنود الفاتورة – الكمية في الإشعار';

  @override
  String get billCreditLinesFromPo => 'بنود الطلب – الكمية في الإشعار';

  @override
  String get billCreditNoPo => 'إشعار دائن بدون فاتورة';

  @override
  String get billCreditNote => 'إشعار دائن';

  @override
  String get billCreditNotes => 'الإشعارات الدائنة';

  @override
  String get billCreditOver => 'أكثر من المتبقي للإشعار في هذا البند';

  @override
  String get billCreditPoHint =>
      'يبدأ بما فُوتر ولم يُستلم (مثل بضاعة أُرجعت للمورد). البنود المتروكة على 0 لا تُضاف إلى الإشعار.';

  @override
  String get billCreditRef => 'رقم إشعار المورد';

  @override
  String get billCreditRefHint => 'الرقم المكتوب على الإشعار الدائن من المورد';

  @override
  String billCreditTooMuch(String lines) {
    return 'أكثر من المتبقي للإشعار: $lines';
  }

  @override
  String get billCreditZeroLeftOut =>
      'اكتب الكمية في الإشعار لكل بند. البنود المتروكة على 0 لا تُضاف إلى الإشعار.';

  @override
  String get billDueVendorHint =>
      'فارغ = حسب شروط الدفع للمورد. إذا كانت للمورد شروط دفع لهذه الشركة يستخدمها أودو.';

  @override
  String get billFilesHint =>
      'أضف فاتورة المورد أو إشعاره الدائن (PDF أو صورة). تُرفق به في أودو عند الحفظ.';

  @override
  String get billFilesHintLater =>
      'أضف فاتورة المورد أو الإشعار الدائن أو أي مستندات – تُرفق في أودو فورًا.';

  @override
  String billFilesTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فاتورة المورد ومستنداته ($count)',
      zero: 'فاتورة المورد ومستنداته',
    );
    return '$_temp0';
  }

  @override
  String billOpenReversed(String name) {
    return 'فتح الفاتورة $name';
  }

  @override
  String get vendorNoPaymentTerms =>
      'بدون (يُكتب تاريخ الاستحقاق في كل فاتورة)';

  @override
  String get vendorPaymentTerms => 'شروط الدفع';

  @override
  String get vendorPaymentTermsNote =>
      'يحفظها أودو لكل شركة على حدة. تأخذها أوامر الشراء والفواتير الجديدة لهذا المورد، ويُحسب تاريخ الاستحقاق منها.';

  @override
  String vendorTermsFor(String company) {
    return 'شروط الدفع – $company';
  }

  @override
  String get odooTestClientTitle => 'عميل أودو (قاعدة الاختبار)';

  @override
  String get odooTestClientNone => 'غير موجود في قاعدة اختبار أودو بعد.';

  @override
  String get odooTestClientFind => 'ابحث أو أنشئ في أودو';

  @override
  String odooTestClientLinked(int id, String name) {
    return 'مرتبط بـ #$id $name';
  }

  @override
  String get odooTestClientViaLive => 'نفس جهة الاتصال في القاعدة الفعلية';

  @override
  String get odooTestClientViaMatch => 'وُجد بالمطابقة';

  @override
  String get odooTestClientViaCreated => 'أُنشئ من WPC';

  @override
  String get odooTestClientViaManual => 'اختير يدويًا';

  @override
  String get odooTestClientPush => 'أرسل بيانات النظام';

  @override
  String get odooTestClientUnlink => 'إلغاء الربط';

  @override
  String get odooTestClientSeveral =>
      'قد تكون عدة جهات اتصال في أودو هذا العميل – اختر واحدة:';

  @override
  String get odooTestClientLink => 'ربط';

  @override
  String odooTestClientTaken(int id, String name) {
    return '#$id $name مرتبط بعميل آخر';
  }

  @override
  String odooTestClientDiffers(String fields) {
    return 'قيم مختلفة في أودو: $fields';
  }

  @override
  String odooTestClientSent(String fields) {
    return 'أُرسل: $fields';
  }

  @override
  String get odooTestClientNothing => 'لا شيء للإرسال – القيم نفسها في أودو.';

  @override
  String odooTestClientSkipped(String reason) {
    return 'لم يُرسل – $reason';
  }

  @override
  String odooTestClientError(String error) {
    return 'فشلت آخر محاولة: $error';
  }

  @override
  String odooTestClientAt(String time) {
    return 'آخر تغيير $time';
  }

  @override
  String get odooTestSyncTitle => 'العملاء إلى أودو (قاعدة الاختبار)';

  @override
  String get odooTestSyncHelp =>
      'عند التشغيل يُنشأ العملاء المضافون في التطبيق كعملاء في نسخة اختبار أودو، أو يُربطون إن كانوا موجودين (بدون تكرار أبدًا)، وتُرسل تعديلات العملاء المرتبطين. العملاء المستوردون مستثنون ولا يُحذف شيء. تعرض صفحة كل عميل حالته.';

  @override
  String odooClientAddedToOdoo(String name) {
    return 'أُضيف $name إلى أودو (قاعدة الاختبار)';
  }

  @override
  String odooClientLinkedInOdoo(String name) {
    return 'رُبط $name بجهة اتصاله في أودو (قاعدة الاختبار)';
  }

  @override
  String odooClientNeedsCheck(String name) {
    return 'لم يُرسل $name إلى أودو – راجعه في صفحة العميل';
  }

  @override
  String get odooTestNightTitle => 'الفحص الليلي';

  @override
  String odooTestNightSummary(int onOdoo, int clients) {
    return '$onOdoo من $clients عميل موجودون في أودو';
  }

  @override
  String odooTestNightDetails(
    int created,
    int linked,
    int several,
    int noName,
    int failed,
  ) {
    return 'أُنشئ $created · رُبط $linked · $several بحاجة لاختيار · $noName بلا اسم · $failed فشل';
  }

  @override
  String odooTestNightWaiting(int count) {
    return 'بقي $count للإضافة – يكمل التشغيل التالي';
  }

  @override
  String odooTestNightLast(String time) {
    return 'آخر فحص $time';
  }

  @override
  String get odooTestNightRun => 'افحص الآن';

  @override
  String get odooTestNightNone =>
      'لم يُفحص بعد – يعمل كل ليلة من الساعة 00:00 ما دام المفتاح مشغلًا.';

  @override
  String get changeLogTitle => 'السجل';

  @override
  String get changeLogShow => 'عرض السجل';

  @override
  String get changeLogHide => 'إخفاء السجل';

  @override
  String get changeLogEmpty =>
      'لا توجد تغييرات مسجلة بعد. تُسجَّل التغييرات من 19/12/2026.';

  @override
  String get changeLogAutomatic => 'WPC (تلقائي)';

  @override
  String get changeLogUnknownPerson => 'غير معروف (إصدار أقدم من التطبيق)';

  @override
  String get changeLogEmptyValue => 'فارغ';

  @override
  String changeLogVia(String name) {
    return 'عبر $name';
  }

  @override
  String get changeLogFailed => 'فشل';

  @override
  String get changeLogConflict => 'تغيّر في أودو في هذه الأثناء';

  @override
  String get changeLogTest => 'قاعدة الاختبار';

  @override
  String get changeLogLess => 'عرض أقل';

  @override
  String changeLogMore(int count) {
    return 'عرض $count أخرى';
  }

  @override
  String get erpAccessLanded => 'تكاليف الشحن';

  @override
  String get erpAccessLandedHint =>
      'يمكنه إنشاء تكاليف الشحن من فواتير الموردين وتعديلها واعتمادها وإلغاؤها (قاعدة بيانات Odoo التجريبية حاليًا). يحتاج المشتريات \"الكل\"';

  @override
  String get erpAccessPayVendors => 'الدفع للموردين';

  @override
  String get erpAccessPayVendorsHint =>
      'يمكنه دفع فواتير الموردين والدفع للموردين بدون فاتورة (قاعدة بيانات Odoo التجريبية حاليًا). لا يمكن التراجع عن الدفعة من WPC. يحتاج المشتريات \"الكل\"';

  @override
  String get landedTestTitle => 'تكاليف الشحن التجريبية';

  @override
  String get landedHowItWorks =>
      'كما في Odoo: فاتورة مؤكدة فيها بنود تكاليف شحن (جمارك، شحن، تخليص، فسح، موانئ …) ← إنشاء تكلفة شحن ← اختيار عمليات الاستلام الخاصة بالشحنة ← يوزّع Odoo التكلفة على المنتجات ← الاعتماد يضيفها إلى قيمة المخزون.';

  @override
  String landedWaitingBills(int n) {
    return 'فواتير تنتظر تكلفة شحن ($n)';
  }

  @override
  String landedWaitingFilter(int n) {
    return 'تنتظر تكلفة الشحن ($n)';
  }

  @override
  String landedOnBill(String amount) {
    return 'تكاليف الشحن في الفاتورة: $amount';
  }

  @override
  String get landedCreate => 'إنشاء تكلفة شحن';

  @override
  String landedMade(int n) {
    return 'تكاليف الشحن ($n)';
  }

  @override
  String get landedTestEmpty =>
      'لا توجد تكاليف شحن من WPC بعد. افتح فاتورة تجريبية مؤكدة فيها بنود تكاليف شحن واضغط \"إنشاء تكلفة شحن\".';

  @override
  String landedComputeFailed(String error) {
    return 'تم الحفظ لكن Odoo لم يستطع توزيع التكلفة: $error';
  }

  @override
  String landedReceivedOn(String day) {
    return 'استُلم $day';
  }

  @override
  String landedEditTitle(String name) {
    return 'تعديل $name';
  }

  @override
  String landedNewTitle(String bill) {
    return 'تكلفة شحن من $bill';
  }

  @override
  String get landedSplitLabel => 'التوزيع حسب';

  @override
  String get landedNeedAmounts => 'كل تكلفة تحتاج مبلغًا (0 أو أكثر).';

  @override
  String landedReceiptsTitle(int n) {
    return 'عمليات الاستلام التي تُحمَّل عليها التكلفة ($n مختارة)';
  }

  @override
  String get landedReceiptsHint =>
      'عمليات الاستلام المستلمة لشركة الفاتورة، وأولها الخاصة بأوامر الشراء في الفاتورة. عادة استلام \"في البحر\" الخاص بالشحنة.';

  @override
  String get landedNeedReceipts => 'اختر عملية استلام واحدة على الأقل.';

  @override
  String get landedReceiptSearch => 'ابحث عن استلام أو أمر أو مورد أو منتج';

  @override
  String get landedNoReceipts => 'لا توجد عمليات استلام مستلمة.';

  @override
  String landedMoreReceipts(int n) {
    return '$n أخرى – ابحث لتضييق القائمة';
  }

  @override
  String get landedSaveCompute => 'حفظ وحساب';

  @override
  String get landedCreateCompute => 'إنشاء وحساب';

  @override
  String get landedPosted => 'مُرحّلة';

  @override
  String get landedNotComputed => 'غير محسوبة';

  @override
  String get landedValidate => 'اعتماد';

  @override
  String get landedValidateAsk =>
      'اعتماد تكلفة الشحن هذه؟ سيضيفها Odoo إلى قيمة مخزون المنتجات.';

  @override
  String get landedCancelAsk => 'إلغاء تكلفة الشحن هذه؟';

  @override
  String get landedColCost => 'التكلفة';

  @override
  String get landedTabProducts => 'المنتجات';

  @override
  String get landedNoSplitYet =>
      'لم يوزّع Odoo هذه التكلفة على المنتجات بعد. عدّل واحفظ لإعادة الحساب.';

  @override
  String get landedColBefore => 'القيمة قبل';

  @override
  String get landedColAdded => 'المضاف';

  @override
  String get landedColAfter => 'القيمة بعد';

  @override
  String get landedSplitEqual => 'بالتساوي';

  @override
  String get landedSplitQty => 'حسب الكمية';

  @override
  String get landedSplitCost => 'حسب التكلفة الحالية';

  @override
  String get landedSplitWeight => 'حسب الوزن';

  @override
  String get landedSplitVolume => 'حسب الحجم';

  @override
  String get payJournalsFailed => 'تعذّرت قراءة دفاتر البنك والنقد من Odoo.';

  @override
  String get payJournal => 'الدفع من (الدفتر)';

  @override
  String get payNeedJournal => 'اختر دفتر البنك أو النقد';

  @override
  String get payPickCompanyFirst => 'اختر الشركة أولًا';

  @override
  String get payDate => 'تاريخ الدفع';

  @override
  String get payAmount => 'المبلغ';

  @override
  String get payNeedAmount => 'أدخل المبلغ';

  @override
  String get payOverDue => 'أكثر من المبلغ المستحق';

  @override
  String payDueHint(String amount) {
    return 'المستحق: $amount';
  }

  @override
  String get payMemo => 'البيان';

  @override
  String get payConfirmTitle => 'الدفع للمورد؟';

  @override
  String get payNoUndo =>
      'يحتفظ Odoo بالدفعات في سجل التدقيق: لا يستطيع WPC التراجع عن هذه الدفعة. أي خطأ يُصحَّح في Odoo.';

  @override
  String get payConfirm => 'نعم، ادفع';

  @override
  String payBillTitle(String bill) {
    return 'دفع $bill';
  }

  @override
  String payPartial(String amount) {
    return 'يبقى $amount مفتوحًا على الفاتورة.';
  }

  @override
  String get payPay => 'دفع';

  @override
  String payAsk(String amount, String vendor) {
    return 'دفع $amount إلى $vendor؟';
  }

  @override
  String get payNewTitle => 'دفعة بدون فاتورة';

  @override
  String get payOnAccountHint =>
      'مثل دفعة المورد في Odoo: يبقى المبلغ \"على الحساب\" لدى المورد حتى تتم مطابقته مع فاتورة في Odoo.';

  @override
  String get payTestTitle => 'دفعات الموردين التجريبية';

  @override
  String get payWithoutBill => 'دفعة بدون فاتورة';

  @override
  String get payTestEmpty =>
      'لا توجد دفعات من WPC بعد. افتح فاتورة تجريبية مؤكدة واضغط \"دفع\"، أو ادفع لمورد بدون فاتورة.';

  @override
  String get payOnAccount => 'على الحساب';

  @override
  String get payInProcess => 'قيد المعالجة';

  @override
  String get payPaid => 'مدفوعة';

  @override
  String get payRejected => 'مرفوضة';

  @override
  String get payMethod => 'الطريقة';

  @override
  String get payTabPayments => 'الدفعات';

  @override
  String get atSeaTitle => 'في البحر';

  @override
  String get atSeaHint =>
      'الشحنات في الطريق إلى مستودع السعودية: عمليات الاستلام المفتوحة \"At Sea - KSA\" في Odoo (موعد الوصول = التاريخ المجدول للاستلام)، ولكل منتج الكمية الواردة إلى مستودع السعودية.';

  @override
  String atSeaShipments(int n) {
    return 'الشحنات ($n)';
  }

  @override
  String atSeaProducts(int n) {
    return 'المنتجات ($n)';
  }

  @override
  String get atSeaSearch => 'ابحث عن شحنة أو أمر أو مورد أو منتج';

  @override
  String atSeaLateCount(int n) {
    return '$n تجاوزت موعد الوصول – حدّث التاريخ في Odoo أو استلمها';
  }

  @override
  String get atSeaNone => 'لا يوجد شيء في البحر.';

  @override
  String atSeaQty(String qty) {
    return '$qty وحدة';
  }

  @override
  String atSeaEta(String day) {
    return 'الوصول $day';
  }

  @override
  String atSeaEtaPassed(int n) {
    return 'متأخرة $n يوم';
  }

  @override
  String invPdfTab(int n) {
    return 'الفواتير ($n)';
  }

  @override
  String get invPdfTabPlain => 'الفواتير';

  @override
  String get invPdfSearch => 'ابحث عن فاتورة أو أمر أو منتج';

  @override
  String get invPdfUnpaid => 'غير المدفوعة فقط';

  @override
  String invPdfDownload(int n) {
    return 'تنزيل ملفات PDF ($n)';
  }

  @override
  String invPdfHasPdf(int a, int b) {
    return '$a من $b لها ملف PDF في Odoo (يُنشأ عند طباعة الفاتورة أو إرسالها من Odoo)';
  }

  @override
  String invPdfTooMany(int n) {
    return 'حتى $n في المرة الواحدة: سيتم تنزيل أول $n';
  }

  @override
  String invPdfSelectAll(int n) {
    return 'تحديد الكل ($n)';
  }

  @override
  String get invPdfNoPdf => 'لا يوجد PDF في Odoo بعد';

  @override
  String get invPdfOpen => 'PDF';

  @override
  String get invPdfEmpty => 'لا توجد فواتير مؤكدة.';

  @override
  String invPdfReading(int done, int total) {
    return 'قراءة ملفات PDF من Odoo… $done من $total';
  }

  @override
  String get invPdfNone => 'لم يتم تنزيل أي PDF';

  @override
  String invPdfSome(int n, int total) {
    return 'تم تنزيل $n من $total ملف PDF';
  }

  @override
  String invPdfMissing(int n) {
    return '$n ليس لها PDF في Odoo بعد. ينشئه Odoo عند طباعة الفاتورة أو إرسالها؛ اطبعها أو أرسلها من Odoo ثم حاول مرة أخرى:';
  }

  @override
  String invPdfFailed(int n) {
    return 'تعذّرت قراءة $n من Odoo (حاول مرة أخرى):';
  }

  @override
  String notifKamTaskAdded(String name, String task) {
    return 'أضاف $name مهمة: «$task»';
  }

  @override
  String notifKamTaskReopened(String name, String task) {
    return 'أعاد $name فتح «$task»';
  }

  @override
  String get kamTaskAddedByKam => 'أضافها مدير الحسابات';

  @override
  String kamTaskAddedBy(String name) {
    return 'أضافها $name';
  }

  @override
  String get kamTaskNew => 'مهمة جديدة';

  @override
  String get kamTaskMeetingLabel => 'الاجتماع';

  @override
  String get kamTaskTextLabel => 'المهمة';

  @override
  String get kamTaskAddedSaved => 'تمت إضافة المهمة';

  @override
  String get kamTaskReopenedSaved => 'أعيد فتح المهمة';

  @override
  String get kamTaskDeleteConfirm => 'حذف هذه المهمة؟';

  @override
  String get kamTaskOpenMeeting => 'فتح الاجتماع';

  @override
  String get kamTaskStatusOpen => 'مفتوحة';

  @override
  String get kamTaskStatusDone => 'منجزة';

  @override
  String get kamTaskNoMeeting => 'بدون اجتماع – مهمة خاصة بي';

  @override
  String get kamTaskEdit => 'تعديل المهمة';

  @override
  String get kamTaskSaved => 'تم حفظ المهمة';

  @override
  String get waTitle => 'واتساب';

  @override
  String get waNoChats =>
      'لا توجد محادثات بعد. تظهر هنا الرسائل المرسلة إلى أرقام واتساب المتصلة.';

  @override
  String get waPickChat => 'اختر محادثة من القائمة.';

  @override
  String get waSearch => 'ابحث بالاسم أو الرقم أو العميل';

  @override
  String get waTypeMessage => 'اكتب رسالة';

  @override
  String get waSend => 'إرسال';

  @override
  String get waWindowClosed =>
      'آخر رسالة من العميل كانت قبل أكثر من 24 ساعة. يسمح واتساب الآن برسالة قالب معتمدة فقط (في خطوة لاحقة).';

  @override
  String waWindowOpen(String time) {
    return 'يمكنك الرد بحرية حتى $time';
  }

  @override
  String waMediaSaving(String type) {
    return 'جارٍ حفظ $type…';
  }

  @override
  String waMediaNotKept(String type) {
    return '$type – لم يُحفظ الملف';
  }

  @override
  String waMediaFailed(String type) {
    return '$type – تعذّر الحفظ';
  }

  @override
  String waMediaTooBig(String type) {
    return '$type – أكبر من أن يُحفظ';
  }

  @override
  String get waVoiceMessage => 'رسالة صوتية';

  @override
  String get waTypeImage => 'صورة';

  @override
  String get waTypeVideo => 'فيديو';

  @override
  String get waTypeAudio => 'ملف صوتي';

  @override
  String get waTypeSticker => 'ملصق';

  @override
  String get waTypeDocument => 'مستند';

  @override
  String get waPlay => 'تشغيل';

  @override
  String get waStop => 'إيقاف';

  @override
  String get waOpenFull => 'فتح';

  @override
  String get waPause => 'إيقاف مؤقت';

  @override
  String get waReply => 'رد';

  @override
  String get waForward => 'إعادة توجيه';

  @override
  String get waCopy => 'نسخ';

  @override
  String get waDownload => 'تنزيل';

  @override
  String get waDelete => 'حذف';

  @override
  String get waCopied => 'تم النسخ';

  @override
  String get waYou => 'أنت';

  @override
  String get waSomeone => 'شخص ما';

  @override
  String get waForwarded => 'مُعاد توجيهها';

  @override
  String get waQuoteMissing => 'الرسالة الأصلية غير معروضة';

  @override
  String get waDeletedShort => 'رسالة محذوفة';

  @override
  String waDeletedBy(String name, String time) {
    return 'حُذفت في WPC بواسطة $name · $time';
  }

  @override
  String get waDeleteTitle => 'حذف هذه الرسالة؟';

  @override
  String get waDeleteBody =>
      'تُحذف من WPC مع ملفها، ويبقى في المحادثة سطر \"حذفتها أنت\". ويبقى لدى العميل على هاتفه: لا يسمح واتساب للشركات باسترجاع رسالة.';

  @override
  String waActionFailed(String error) {
    return 'لم ينجح: $error';
  }

  @override
  String get waForwardTitle => 'إعادة توجيه إلى';

  @override
  String get waSearchChats => 'بحث في المحادثات';

  @override
  String get waForwardHint =>
      'يمكن الإرسال فقط إلى المحادثات التي كتب فيها العميل خلال آخر 24 ساعة (قاعدة واتساب).';

  @override
  String get waForwardWindowClosed => 'مرت 24 ساعة';

  @override
  String waForwardTo(int count) {
    return 'إعادة توجيه ($count)';
  }

  @override
  String waForwardSent(int count) {
    return 'أُرسلت إلى $count محادثات';
  }

  @override
  String waForwardClosed(int count) {
    return 'تم تخطي $count: مرت 24 ساعة';
  }

  @override
  String waReplyingTo(String name) {
    return 'الرد على $name';
  }

  @override
  String get waZoomIn => 'تكبير (+)';

  @override
  String get waZoomOut => 'تصغير (−)';

  @override
  String get waSendOnWhatsapp => 'إرسال عبر واتساب';

  @override
  String get waSendDocTitle => 'إرسال عبر واتساب';

  @override
  String get waNoNumbersYet => 'لا يوجد رقم واتساب مرتبط بعد.';

  @override
  String get waSendTo => 'إرسال إلى';

  @override
  String get waOtherNumber => 'رقم آخر';

  @override
  String get waPhoneNumber => 'رقم الواتساب';

  @override
  String get waPhoneHint => '‏05… أو مع + ورمز الدولة';

  @override
  String get waPhoneBad => 'ليس رقم واتساب صحيحاً';

  @override
  String get waSendFrom => 'إرسال من';

  @override
  String get waGreetName => 'اسم العميل (في التحية)';

  @override
  String get waGoesAsMessage =>
      'كتب العميل خلال آخر 24 ساعة: ستُرسل كرسالة عادية.';

  @override
  String get waGoesAsTemplate =>
      'لا توجد رسالة من العميل خلال آخر 24 ساعة: ستُرسل كقالب معتمد.';

  @override
  String get waParamNumber => 'الرقم';

  @override
  String get waParamValidUntil => 'صالح حتى';

  @override
  String get waParamDate => 'التاريخ';

  @override
  String get waParamAmount => 'المبلغ';

  @override
  String get waParamBalance => 'الرصيد';

  @override
  String get waParamMessage => 'الرسالة';

  @override
  String get waTplNotCreated => 'غير منشأ';

  @override
  String get waTplApproved => 'معتمد';

  @override
  String get waTplPending => 'بانتظار مراجعة ميتا';

  @override
  String get waTplRejected => 'مرفوض';

  @override
  String get waTemplateLabel => 'قالب';

  @override
  String get waSentAsTemplate => 'أُرسلت كقالب';

  @override
  String get waSentAsMessage => 'تم الإرسال';

  @override
  String get waOpenChat => 'فتح المحادثة';

  @override
  String get waTemplateNotApprovedYet =>
      'لم تعتمد ميتا هذا القالب بعد، ولم يكتب العميل خلال آخر 24 ساعة.';

  @override
  String get waRefresh => 'تحديث';

  @override
  String get waTemplatesTitle => 'قوالب الرسائل';

  @override
  String get waTemplatesIntro =>
      'تتيح القوالب إرسال عروض الأسعار والفواتير وكشوف الحساب والأخبار لعملاء لم يكتبوا خلال آخر 24 ساعة. تراجع ميتا كل قالب (من دقائق إلى يوم). عرض السعر والفاتورة وكشف الحساب رسائل خدمية؛ أما الأخبار فتسويقية: تكلفتها أعلى ولا تُرسل لمن ضغط \"إيقاف التحديثات\".';

  @override
  String get waCreateTemplates => 'إنشاء في ميتا';

  @override
  String get waTemplatesSent => 'أُرسلت إلى ميتا للمراجعة';

  @override
  String get waTemplatesAllSent => 'أُرسلت كل القوالب إلى ميتا.';

  @override
  String get waTemplateTexts => 'نصوص القوالب';

  @override
  String get waTemplateCol => 'القالب';

  @override
  String get waTemplateKind => 'النوع';

  @override
  String get waTplQuotation => 'عرض سعر';

  @override
  String get waTplInvoice => 'فاتورة';

  @override
  String get waTplStatement => 'كشف حساب';

  @override
  String get waTplNews => 'الأخبار والتحديثات';

  @override
  String get waTplUtility => 'خدمية';

  @override
  String get waTplMarketing => 'تسويقية';

  @override
  String get waTplPhotoOnTop => 'صورة';

  @override
  String get waTplPdfOnTop => 'ملف PDF';

  @override
  String get waNewsTitle => 'إرسال الأخبار';

  @override
  String get waNewsIntro =>
      'صورة مع نص قصير تُرسل لكل عميل بلغته (الإنجليزية أو العربية) بقالب الأخبار المعتمد. يمكن للعميل الضغط على \"إيقاف التحديثات\" فلا تصله أخبار بعدها.';

  @override
  String get waNewsBadPhoto => 'لا يمكن قراءة هذه الصورة';

  @override
  String get waNewsPickPhoto => 'اختيار صورة';

  @override
  String get waNewsChangePhoto => 'تغيير الصورة';

  @override
  String get waNewsTextEn => 'النص بالإنجليزية';

  @override
  String get waNewsTextAr => 'النص بالعربية';

  @override
  String get waNewsOneLine =>
      'قوالب واتساب لا تقبل أسطراً جديدة: تُدمج الأسطر بمسافات.';

  @override
  String get waNewsPreview => 'ما يصل للعملاء';

  @override
  String get waNewsChatOnly => 'محادثة واتساب، ليس عميلاً';

  @override
  String get waNewsOptedOut => 'أوقف التحديثات';

  @override
  String get waNewsMessageTab => 'الرسالة';

  @override
  String get waNewsConfirmBody =>
      'كل رسالة هي رسالة تسويقية مدفوعة لدى ميتا، ولا يمكن استرجاعها بعد الإرسال.';

  @override
  String waTemplateNotReady(String lang, String status) {
    return 'لم يكتب العميل خلال آخر 24 ساعة، لذا يلزم القالب ($lang)، وحالته: $status.';
  }

  @override
  String waNewsConfirmTitle(int count) {
    return 'إرسال الأخبار إلى $count شخص؟';
  }

  @override
  String waNewsProgress(int done, int count) {
    return 'أُرسلت $done من $count';
  }

  @override
  String waNewsSendTo(int count) {
    return 'إرسال إلى $count';
  }

  @override
  String waNewsSelectShown(int count) {
    return 'تحديد كل المعروض ($count)';
  }

  @override
  String waNewsPicked(int count) {
    return 'المستلمون ($count)';
  }

  @override
  String waNewsSent(int count) {
    return 'أُرسلت إلى $count';
  }

  @override
  String waNewsSkippedOptOut(int count) {
    return 'تم تخطي $count: أوقفوا التحديثات';
  }

  @override
  String waNewsNotApproved(int count) {
    return 'لم تُرسل $count: القالب غير معتمد';
  }

  @override
  String waNewsFailed(int count) {
    return 'فشل $count';
  }

  @override
  String get waPanelTitle => 'سجلات العميل';

  @override
  String get waPanelQuotations => 'عروض الأسعار';

  @override
  String get waPanelOrders => 'أوامر البيع';

  @override
  String get waPanelInvoices => 'الفواتير';

  @override
  String get waPanelVisits => 'الزيارات والمكالمات';

  @override
  String get waPanelStatement => 'كشف الحساب';

  @override
  String get waPanelStatementRow => 'كشف الحساب';

  @override
  String get waPanelStatementHint => 'يُقرأ من أودو عند الإرسال';

  @override
  String get waPanelDragHint => 'اسحب مستندًا إلى المحادثة لإرساله بصيغة PDF';

  @override
  String get waPanelNoPdf =>
      'لا يوجد ملف PDF لهذا المستند في أودو بعد: اطبعه أو أرسله من أودو أولًا';

  @override
  String waDropHere(String name) {
    return 'أفلت لإرسال $name';
  }

  @override
  String waPreparingDoc(String name) {
    return 'جارٍ تحضير $name…';
  }

  @override
  String get waMarkRead => 'تحديد كمقروء';

  @override
  String waMarkAllRead(int n) {
    return 'تحديد الكل كمقروء ($n)';
  }

  @override
  String get waPanelNone => 'لا يوجد بعد';

  @override
  String get waPanelShowLess => 'عرض أقل';

  @override
  String get waLocation => 'الموقع';

  @override
  String get waOpenInMaps => 'فتح في الخرائط';

  @override
  String waPanelShowAll(int n) {
    return 'عرض الكل ($n)';
  }

  @override
  String get waAllNumbers => 'كل الأرقام';

  @override
  String waOnNumber(String name, String phone) {
    return 'على رقم $name ($phone)';
  }

  @override
  String get waNumberName => 'اسم هذا الرقم';

  @override
  String get waNumberNameHint => 'مثال: معرض الرياض، وسام، التسويق';

  @override
  String get waBroadcastNumber => 'إرسال الأخبار من هذا الرقم';

  @override
  String get waBroadcastNumberHelp =>
      'رقم واحد فقط يرسل الأخبار للعملاء؛ تفعيله هنا يوقفه على الأرقام الأخرى.';

  @override
  String get waBroadcastLocked =>
      'تُرسل الأخبار دائمًا من هذا الرقم. يمكن تغييره من صفحة أرقام واتساب.';

  @override
  String get waBroadcastPickHint =>
      'نصيحة: اختر رقمًا واحدًا للأخبار من صفحة أرقام واتساب.';

  @override
  String get reorderInTransfer => 'قيد التحويل بين مستودعاتنا';

  @override
  String get reorderInTransferNote =>
      'يحجز أودو هذا المخزون لتحويلات بين مواقعنا (مثل KSA/Input ← KSA/Stock). غير محجوز لأي عميل، لذلك يُحسب هنا كمخزون متاح.';

  @override
  String get waFromPhone => 'أُرسلت من الهاتف';

  @override
  String get waFromHistory => 'سجل المحادثة';

  @override
  String get waOpenClient => 'فتح العميل';

  @override
  String get waNotAClient => 'لا يوجد عميل بهذا الرقم';

  @override
  String waSeveralClients(int n) {
    return '$n عملاء لديهم هذا الرقم';
  }

  @override
  String waSendFailed(String error) {
    return 'لم تُرسل: $error';
  }

  @override
  String waAttachment(String type) {
    return '$type – لم يُحفظ الملف';
  }

  @override
  String get waToday => 'اليوم';

  @override
  String get waYesterday => 'أمس';

  @override
  String get waNumbersTitle => 'أرقام واتساب';

  @override
  String get waConnect => 'ربط واتساب';

  @override
  String get waConnecting => 'جارٍ الربط…';

  @override
  String get waConnectWebOnly => 'تُربط الأرقام من لوحة التحكم على الويب.';

  @override
  String get waLoadingSignup => 'جارٍ تحميل تسجيل Meta…';

  @override
  String get waNoNumbers => 'لم يُربط أي رقم واتساب بعد.';

  @override
  String get waChangeConfigId => 'تغيير معرّف إعداد التسجيل المضمّن';

  @override
  String get waConfigMissingTitle => 'لم يُجهّز التسجيل المضمّن بعد';

  @override
  String get waConfigMissingHelp =>
      'في تطبيق Meta: Facebook Login for Business ← Configurations ← Create configuration، واختر \"WhatsApp Embedded Signup\". الصق معرّف الإعداد هنا.';

  @override
  String get waConfigIdLabel => 'معرّف الإعداد';

  @override
  String get waConfigIdHint => 'مثال: 1234567890123456';

  @override
  String get waConnectIntro =>
      'تفتح نافذة تسجيل Meta. سجّل الدخول بحساب فيسبوك الذي يدير واتساب الشركة، واختر حساب الأعمال والرقم، وأكمل جميع الخطوات.';

  @override
  String get waModeCoexistence =>
      'الاستمرار في استخدام تطبيق واتساب للأعمال على الهاتف';

  @override
  String get waModeCoexistenceHelp =>
      'موصى به. يستمر المندوب في المحادثة من الهاتف، وتصل كل رسالة أيضًا إلى النظام مع محادثات آخر 6 أشهر.';

  @override
  String get waModeApiOnly => 'النظام فقط (رقم جديد)';

  @override
  String get waModeApiOnlyHelp =>
      'لرقم غير مسجّل في واتساب بعد. يُستخدم بعدها من النظام فقط، وليس من تطبيق واتساب.';

  @override
  String get waNumberUsedBy => 'يستخدمه';

  @override
  String get waNobody => 'لا أحد';

  @override
  String get waConnectPopupNote =>
      'اسمح بالنوافذ المنبثقة لهذا الموقع إذا طلب المتصفح ذلك.';

  @override
  String get waContinueWithMeta => 'المتابعة مع Meta';

  @override
  String get waConnectCancelled => 'أُغلق التسجيل قبل اكتماله. لم يُربط شيء.';

  @override
  String waConnectMetaError(String error) {
    return 'أوقفت Meta التسجيل: $error';
  }

  @override
  String get waConnectFailed => 'لم يتم الربط';

  @override
  String get waConnectedTitle => 'تم ربط الرقم';

  @override
  String get waConnectedWithProblems => 'تم الربط، لكن بعض الخطوات فشلت';

  @override
  String get waConnectedByHand => 'مربوط يدويًا في Meta (مثل رقم الاختبار)';

  @override
  String waConnectedOn(String time) {
    return 'رُبط $time';
  }

  @override
  String waLastMessageAt(String time) {
    return 'آخر حدث رسائل $time';
  }

  @override
  String get waStepSubscribe => 'الرسائل تصل إلى النظام';

  @override
  String get waStepContacts => 'تمت مشاركة جهات الاتصال';

  @override
  String get waStepHistory => 'طُلب سجل المحادثات';

  @override
  String get waStepRegister => 'تم تسجيل الرقم';

  @override
  String get poke => 'تنبيه';

  @override
  String pokeTooltip(String name) {
    return 'تنبيه $name: تنبيه عالٍ على هاتفه';
  }

  @override
  String pokeSent(String name) {
    return 'تم تنبيه $name – يرنّ هاتفه بصوت عالٍ الآن.';
  }

  @override
  String pokeTooSoon(int min) {
    return 'تم التنبيه قبل قليل. يمكنك التنبيه مجددًا بعد $min دقيقة.';
  }

  @override
  String pokeBanner(String names) {
    return '$names بانتظارك – يرجى تسجيل الحضور.';
  }

  @override
  String get pokeYourManager => 'مديرك';

  @override
  String get pokeOnMyWay => 'أنا في الطريق';

  @override
  String notifPoke(String name) {
    return '$name بانتظارك – يرجى تسجيل الحضور الآن.';
  }

  @override
  String notifPokeGeneral(String name) {
    return '$name يطلبك – يرجى الرد الآن.';
  }

  @override
  String pokeBannerGeneral(String names) {
    return '$names يطلبك – يرجى الرد الآن.';
  }

  @override
  String notifPokeReply(String name) {
    return '$name في الطريق.';
  }

  @override
  String pokedBy(String name, String time) {
    return 'نبّهه $name الساعة $time';
  }

  @override
  String get pokeNoteLate =>
      'التنبيه يرنّ هاتفه بصوت عالٍ (بصوت المنبه على أندرويد)، مرة كل 5 دقائق.';

  @override
  String get pokeTitle => 'مديرك ينبهك';

  @override
  String get srRules => 'القواعد';

  @override
  String srRulesCount(int n) {
    return 'القواعد ($n)';
  }

  @override
  String get srAddRule => 'إضافة قاعدة';

  @override
  String get srNoRules =>
      'لا توجد قواعد بعد. القاعدة تُبقي بعض العملاء أو الدول أو مندوبي المبيعات فقط … أو تستبعدهم من التقرير.';

  @override
  String get srRuleKeepOnly => 'إبقاء فقط';

  @override
  String get srRuleLeaveOut => 'استبعاد';

  @override
  String srRuleOnly(String field, String values) {
    return '$field: فقط $values';
  }

  @override
  String srRuleWithout(String field, String values) {
    return '$field: بدون $values';
  }

  @override
  String srMoreValues(int n) {
    return '+$n أخرى';
  }

  @override
  String get srSelectAll => 'تحديد الكل';

  @override
  String get srClearValues => 'مسح';

  @override
  String get srOnlyThis => 'فقط';

  @override
  String get srAllValues => 'الكل';

  @override
  String srPickedOf(int picked, int total) {
    return '$picked من $total';
  }

  @override
  String get srSearchValues => 'بحث';

  @override
  String get srApply => 'تطبيق';

  @override
  String get srDeleteRule => 'حذف القاعدة';

  @override
  String get srEditRule => 'تعديل القاعدة';

  @override
  String get srRuleField => 'الحقل';

  @override
  String get srPickValue => 'اختر قيمة واحدة على الأقل';

  @override
  String get srSplitBy => 'تقسيم حسب';

  @override
  String get srCountry => 'الدولة';

  @override
  String get srState => 'المنطقة / الولاية';

  @override
  String get srRuleOff => 'متوقفة';

  @override
  String get srRulesNote =>
      'تُطبَّق القواعد على الجدول المحوري والقائمة والرسم البياني، وتُحفظ في المفضلة.';

  @override
  String get peopleMap => 'خريطة الأفراد';

  @override
  String get pmLiveNow => 'مباشر الآن';

  @override
  String get pmNotLive => 'غير مباشر';

  @override
  String get pmPhoneProblem => 'مشكلة في الهاتف';

  @override
  String get pmAllDepartments => 'كل الأقسام';

  @override
  String get pmPhoneAllGood => 'الهاتف: كل شيء سليم';

  @override
  String get pmOpenGoogleMaps => 'خرائط Google';

  @override
  String get waNoNumberForYou =>
      'لم يُربط لك رقم واتساب تابع للشركة بعد. اطلب من مديرك ربطه.';

  @override
  String waViewOnly(String name) {
    return 'يمكنك قراءة هذه المحادثة فقط. الرد من هذا الرقم متاح لمستخدمه: $name.';
  }

  @override
  String get scoreTime => 'الوقت مع العملاء';

  @override
  String get scoreSalesValue => 'قيمة المبيعات';

  @override
  String get scoreOrders => 'أوامر البيع';

  @override
  String get scoreVisitsHow =>
      'الزيارات + المكالمات ÷ الهدف. الهدف المحدد في صفحة المستخدم له الأولوية.';

  @override
  String get scoreTimeHow => 'الساعات لدى العملاء حسب GPS ÷ الهدف.';

  @override
  String get scoreNewClientsHow =>
      'العملاء الذين أضافهم ولهم زيارة أو مكالمة أو طلب ÷ الهدف.';

  @override
  String get scoreSalesValueHow =>
      'الطلبات المؤكدة لعملائه بالريال قبل الضريبة ÷ الهدف.';

  @override
  String get scoreOrdersHow => 'عدد الطلبات المؤكدة لعملائه ÷ الهدف.';

  @override
  String get scoreTimeHours => 'الوقت مع العملاء (ساعات)';

  @override
  String get scoreSalesValueSar => 'قيمة المبيعات (ريال قبل الضريبة)';

  @override
  String get scoreSettings => 'النقاط';

  @override
  String get scoreSettingsSubtitle => 'نقاط التقارير وأهدافها الشهرية';

  @override
  String get scorePoints => 'النقاط';

  @override
  String get scorePointsHelp =>
      'نقاط كل جزء عند تحقيق هدفه. يجب أن يكون المجموع 100؛ و0 يلغي الجزء.';

  @override
  String scorePointsTotal(int n) {
    return 'المجموع: $n من 100';
  }

  @override
  String get scoreTargets => 'الأهداف الشهرية';

  @override
  String get scoreTargetsHelp =>
      'المطلوب في شهر عمل كامل للحصول على كل النقاط. الفترات الأقصر والعطل والإجازات تخفض الأهداف.';

  @override
  String get scorePersonSales => 'هدف المبيعات لكل شخص';

  @override
  String get scorePersonSalesHelp =>
      'ريال شهريًا قبل الضريبة. فارغ = الهدف الشهري أعلاه.';

  @override
  String get scoreDoneTarget => 'المحقق / الهدف';

  @override
  String scoreNoSales(int max) {
    return 'ليس لديك صلاحية على أوامر البيع، لذلك النقاط من $max.';
  }

  @override
  String get rsTitle => 'أوامر البيع حسب المندوب';

  @override
  String get rsHelp =>
      'يُحتسب البيع لمندوب العميل في WPC CRM يوم الطلب، أيًا كان الاسم في أودو.';

  @override
  String get rsCrmSalesperson => 'المندوب في WPC';

  @override
  String get rsOdooSalesperson => 'المندوب في أودو';

  @override
  String get rsNobody => 'لا أحد';

  @override
  String get rsSame => 'متطابق';

  @override
  String get rsDifferent => 'مختلف في أودو';

  @override
  String get rsNoOwner => 'العميل بلا مندوب';

  @override
  String get rsNoClient => 'غير مرتبط بعميل في WPC';

  @override
  String rsIssuesCount(int n) {
    return 'للمراجعة ($n)';
  }

  @override
  String get rsNoAccess => 'ليس لديك صلاحية على أوامر البيع.';

  @override
  String rsWarning(int n, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n طلبات',
      one: 'طلب واحد',
    );
    return '$_temp0 باسم آخر في أودو ($value ريال)';
  }

  @override
  String rsUnassigned(int n, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n طلبات',
      one: 'طلب واحد',
    );
    return '$_temp0 لا تُحتسب لأحد ($value ريال)';
  }

  @override
  String rsOrdersShort(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n طلبات',
      one: 'طلب واحد',
    );
    return '$_temp0';
  }

  @override
  String get rsColumn => 'المبيعات (ريال)';
}
