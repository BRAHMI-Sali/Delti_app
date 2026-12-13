// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'Delti';

  @override
  String get navMyQueue => 'طابوري';

  @override
  String get navVisitors => 'الزوار';

  @override
  String get navMyService => 'خدمتي';

  @override
  String get cancel => 'إلغاء';

  @override
  String get update => 'تحديث';

  @override
  String get saveChanges => 'حفظ';

  @override
  String get saving => 'جارٍ الحفظ...';

  @override
  String get deleteAccount => 'حذف الحساب';

  @override
  String get changePassword => 'تغيير كلمة المرور';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get open => 'مفتوح';

  @override
  String get closed => 'مغلق';

  @override
  String get myQueueTitle => 'طابوري';

  @override
  String closesAt(String time) {
    return 'يغلق عند $time';
  }

  @override
  String get branchClosed => 'الفرع مغلق';

  @override
  String get queueIsActive => 'الطابور نشط';

  @override
  String get queueIsPaused => 'الطابور متوقف';

  @override
  String get suspendQueue => 'إيقاف الطابور';

  @override
  String get resumeQueue => 'استئناف الطابور';

  @override
  String get nowServing => 'يُخدَم الآن';

  @override
  String get waiting => 'في الانتظار';

  @override
  String get inService => 'قيد الخدمة';

  @override
  String get completedToday => 'المكتمل اليوم';

  @override
  String get next => 'التالي';

  @override
  String get callNextSubtitle => 'استدعاء الزائر التالي';

  @override
  String get skip => 'تخطي';

  @override
  String get markAbsent => 'تسجيل غياب';

  @override
  String get addWalkIn => 'إضافة زائر';

  @override
  String get registerVisitor => 'تسجيل زائر';

  @override
  String get addCustomerViaQr => 'إضافة عميل عبر QR';

  @override
  String get queueVisitors => 'زوار الطابور';

  @override
  String get servedToday => 'تمت خدمتهم اليوم';

  @override
  String get skippedToday => 'تم تخطيهم اليوم';

  @override
  String waitingTab(int count) {
    return 'الانتظار ($count)';
  }

  @override
  String historyTab(int count) {
    return 'السجل ($count)';
  }

  @override
  String get noVisitorsWaiting => 'لا يوجد زوار في الانتظار';

  @override
  String get noVisitorHistoryYet => 'لا يوجد سجل بعد';

  @override
  String get ticket => 'تذكرة';

  @override
  String get upNext => 'التالي';

  @override
  String positionInLine(int position) {
    return 'الترتيب #$position';
  }

  @override
  String servedAt(String time) {
    return 'تمت الخدمة $time';
  }

  @override
  String skippedAt(String time) {
    return 'تم التخطي $time';
  }

  @override
  String get visitorFallback => 'زائر';

  @override
  String get typeWalkIn => 'حضوري';

  @override
  String get typeQr => 'QR';

  @override
  String get typeApp => 'تطبيق';

  @override
  String get registerWalkInTitle => 'تسجيل زائر حضوري';

  @override
  String get walkInSubtitle => 'إصدار تذكرة فورية لزائر حضوري.';

  @override
  String get visitorNameOptional => 'اسم الزائر (اختياري)';

  @override
  String get issueTicket => 'إصدار التذكرة';

  @override
  String get branchQrTitle => 'رمز QR للفرع';

  @override
  String get branchQrSubtitle => 'امسح هذا الرمز للانضمام إلى الطابور.';

  @override
  String branchId(String id) {
    return 'معرّف الفرع: $id';
  }

  @override
  String get simulateScan => 'محاكاة المسح';

  @override
  String get qrClient => 'عميل QR';

  @override
  String get walkInGuest => 'زائر حضوري';

  @override
  String get qrGuest => 'ضيف QR';

  @override
  String get accountSettings => 'إعدادات الحساب';

  @override
  String get manageBranchSubtitle => 'إدارة الفرع وبيانات المسؤول';

  @override
  String get queueCounters => 'الطابور والشبابيك';

  @override
  String countersStatus(int counters, String status) {
    return '$counters شبابيك • $status';
  }

  @override
  String get closingHours => 'وقت الإغلاق';

  @override
  String closingHoursSubtitle(String time) {
    return 'يغلق عند $time';
  }

  @override
  String get privacyTerms => 'الخصوصية والشروط';

  @override
  String get privacySubtitle => 'خصوصيتك مهمة';

  @override
  String get logOut => 'تسجيل الخروج';

  @override
  String get avgService => 'متوسط الخدمة\nلكل زائر';

  @override
  String get servedTodayLabel => 'الزوار المُخدَمون\nاليوم';

  @override
  String minutesShort(int minutes) {
    return '$minutes د';
  }

  @override
  String get queueCountersTitle => 'الطابور والشبابيك';

  @override
  String get activeCounters => 'الشبابيك النشطة';

  @override
  String get walkInVisitors => 'الزوار الحضوريون';

  @override
  String get closeQueueNow => 'إغلاق الطابور الآن';

  @override
  String get reopenQueue => 'إعادة فتح الطابور';

  @override
  String get branchManagerInfo => 'معلومات الفرع والمسؤول';

  @override
  String get managerName => 'اسم المسؤول';

  @override
  String get emailAddress => 'البريد الإلكتروني';

  @override
  String get phoneOptional => 'رقم الهاتف (اختياري)';

  @override
  String get branchName => 'اسم الفرع';

  @override
  String get address => 'العنوان';

  @override
  String get city => 'المدينة';

  @override
  String get municipality => 'البلدية';

  @override
  String get municipalityHint => 'اختر البلدية';

  @override
  String get wilaya => 'الولاية';

  @override
  String get category => 'الفئة';

  @override
  String get categoryAlgeriePoste => 'بريد الجزائر';

  @override
  String get categoryBureau => 'مكتب';

  @override
  String get categoryHealth => 'صحة';

  @override
  String get categoryBank => 'بنك';

  @override
  String get categoryOther => 'أخرى';

  @override
  String get openingTime => 'وقت الفتح';

  @override
  String get closingTime => 'وقت الإغلاق';

  @override
  String get updateLoginPassword => 'تحديث كلمة المرور';

  @override
  String get currentPassword => 'كلمة المرور الحالية';

  @override
  String get newPassword => 'كلمة المرور الجديدة';

  @override
  String get confirmNewPassword => 'تأكيد كلمة المرور';

  @override
  String get passwordUpdated => 'تم تحديث كلمة المرور!';

  @override
  String get accountUpdated => 'تم تحديث الحساب بنجاح!';

  @override
  String get validationNameRequired => 'الاسم الكامل مطلوب';

  @override
  String get validationEmailInvalid => 'يرجى إدخال بريد إلكتروني صحيح';

  @override
  String get passwordRequired => 'أدخل كلمة المرور';

  @override
  String get passwordTooShort => 'يجب أن تكون كلمة المرور 6 أحرف على الأقل';

  @override
  String get passwordMismatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get language => 'اللغة';

  @override
  String get languageEnglish => 'الإنجليزية';

  @override
  String get languageFrench => 'الفرنسية';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageSystem => 'افتراضي النظام';

  @override
  String get errorNotProvider => 'هذا الحساب ليس حساب مقدم خدمة.';

  @override
  String get errorMissingService =>
      'لا يوجد فرع مرتبط بهذا الحساب. أكمل التسجيل أو أضف فرعاً من الإعدادات.';

  @override
  String get errorBranchClosed => 'الفرع مغلق. أعد فتحه من الإعدادات أولاً.';

  @override
  String get errorQueuePaused => 'الطابور متوقف. استأنفه قبل استدعاء الزوار.';

  @override
  String get errorQueueClosed => 'الطابور مغلق أو متوقف. لا يمكن إضافة زوار.';

  @override
  String get errorUpdateFailed => 'تعذر حفظ التغييرات. حاول مرة أخرى.';

  @override
  String get errorLoad => 'تعذر تحميل حساب مقدم الخدمة.';

  @override
  String get errorUnknown => 'حدث خطأ ما. حاول مرة أخرى.';

  @override
  String get noticeAccountUpdated => 'تم تحديث الحساب.';

  @override
  String get noticeQueueUpdated => 'تم تحديث الطابور.';

  @override
  String get noticeVisitorAdded => 'تمت إضافة الزائر إلى الطابور.';

  @override
  String get noticeVisitorServed => 'تمت خدمة الزائر.';

  @override
  String get noticeVisitorSkipped => 'تم تخطي الزائر.';

  @override
  String get providerProfile => 'ملف مقدم الخدمة';

  @override
  String get providerName => 'المسؤول';

  @override
  String get providerPhone => 'الهاتف';

  @override
  String get linkedBranch => 'الفرع المرتبط';

  @override
  String get role => 'الدور';

  @override
  String get providerRole => 'مقدم خدمة';

  @override
  String get noBranch => 'لا يوجد فرع مرتبط';

  @override
  String get deleteAccountQuestion => 'حذف الحساب؟';

  @override
  String get confirmPasswordTitle => 'تأكيد كلمة المرور';

  @override
  String get deleteAccountPrompt => 'أدخل كلمة المرور لحذف حساب Delti نهائياً.';

  @override
  String get deleteAccountProviderWarning =>
      'هل أنت متأكد من حذف الحساب؟ سيتم حذف بيانات الفرع والطابور النشط نهائياً.';

  @override
  String get deleteAccountClientWarning =>
      'هل أنت متأكد من حذف الحساب؟ سيتم حذف تذاكرك النشطة وسجل الانتظار نهائياً.';

  @override
  String get yesContinue => 'نعم، متابعة';

  @override
  String get deletePermanently => 'حذف نهائي';

  @override
  String get enterPassword => 'أدخل كلمة المرور';

  @override
  String get enterPasswordRequired => 'يرجى إدخال كلمة المرور';

  @override
  String get accountDeleted => 'تم حذف حسابك.';

  @override
  String get noticeSyncCompleted => 'اكتملت المزامنة.';

  @override
  String get syncOnline => 'متصل - تمت المزامنة';

  @override
  String get syncOffline => 'غير متصل - بيانات محفوظة';

  @override
  String get syncPending => 'مزامنة معلقة - تغييرات بانتظار المزامنة';

  @override
  String get syncFailed => 'فشلت المزامنة - يلزم إجراء';

  @override
  String get syncNow => 'مزامنة الآن';

  @override
  String pendingChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تغيير معلق',
      many: '$count تغييراً معلقاً',
      few: '$count تغييرات معلقة',
      two: 'تغييران معلقان',
      one: 'تغيير واحد معلق',
      zero: 'لا توجد تغييرات معلقة',
    );
    return '$_temp0';
  }

  @override
  String get qrDemoNotice => 'رمز QR جاهز. يتطلب المسح نقطة انضمام على الخادم.';

  @override
  String get welcomeBack => 'مرحباً بعودتك!';

  @override
  String get loginSubtitle => 'سجّل الدخول ببريدك الإلكتروني لإدارة الطوابير';

  @override
  String get userRole => 'مستخدم';

  @override
  String get emailHint => 'البريد الإلكتروني (مثال: name@gmail.com)';

  @override
  String get emailRequired => 'أدخل بريدك الإلكتروني';

  @override
  String get emailInvalid => 'أدخل بريداً إلكترونياً صحيحاً';

  @override
  String get passwordHint => 'كلمة المرور';

  @override
  String get signingIn => 'جارٍ تسجيل الدخول...';

  @override
  String get logIn => 'تسجيل الدخول';

  @override
  String get orText => 'أو';

  @override
  String get continueAsGuest => 'المتابعة كضيف';

  @override
  String get noAccountPrompt => 'ليس لديك حساب؟  ';

  @override
  String get signUpPrompt => 'إنشاء حساب';
}
