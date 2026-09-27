// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'Escape Call';

  @override
  String get settings => 'الإعدادات';

  @override
  String get newCall => 'مكالمة جديدة';

  @override
  String get noUpcomingCalls => 'لا توجد مكالمات قادمة';

  @override
  String get noUpcomingCallsHint =>
      'قم بجدولة مكالمة وهمية مع متصل ونغمة ووقت. ستظهر هنا حتى يرن الجرس أو تلغيها.';

  @override
  String get upcomingScheduledCalls => 'المكالمات المجدولة';

  @override
  String get cancelScheduledCallTitle => 'إلغاء المكالمة المجدولة؟';

  @override
  String cancelScheduledCallBody(String name) {
    return 'سيؤدي هذا إلى إزالة المكالمة الوهمية من $name وإلغاء الإشعار.';
  }

  @override
  String get keep => 'إبقاء';

  @override
  String get cancelCall => 'إلغاء المكالمة';

  @override
  String cancelledCallFrom(String name) {
    return 'تم إلغاء مكالمة $name';
  }

  @override
  String get edit => 'تعديل';

  @override
  String get cancel => 'إلغاء';

  @override
  String get previewNow => 'معاينة الآن';

  @override
  String get newFakeCall => 'مكالمة وهمية جديدة';

  @override
  String get editFakeCall => 'تعديل المكالمة الوهمية';

  @override
  String get save => 'حفظ';

  @override
  String get callType => 'نوع المكالمة';

  @override
  String get chooseCallerFromContacts => 'اختيار متصل من جهات الاتصال';

  @override
  String get openingContacts => 'جارٍ فتح جهات الاتصال…';

  @override
  String get contactsPickerHint =>
      'يستخدم منتقي جهات الاتصال في النظام — تتم مشاركة جهة الاتصال التي تختارها فقط مع التطبيق.';

  @override
  String get callerName => 'اسم المتصل';

  @override
  String get name => 'الاسم';

  @override
  String get nameHint => 'اضغط لكتابة اسم المتصل';

  @override
  String get enterName => 'أدخل اسمًا';

  @override
  String get enterValue => 'أدخل قيمة';

  @override
  String get callerNumber => 'رقم المتصل';

  @override
  String get phoneNumber => 'رقم الهاتف';

  @override
  String get scheduleDateTime => 'التاريخ والوقت';

  @override
  String get backgroundColor => 'لون الخلفية';

  @override
  String get dualSimLook => 'مظهر شريحتين';

  @override
  String get dualSimSubtitle => 'يعرض شارة SIM تجميلية على شاشة المكالمة';

  @override
  String get nightMode => 'الوضع الليلي';

  @override
  String get nightModeSubtitle => 'مظهر أغمق لشاشة المكالمة الوهمية';

  @override
  String get addPhoto => 'إضافة صورة';

  @override
  String get changePhoto => 'تغيير الصورة';

  @override
  String get removePhoto => 'إزالة الصورة';

  @override
  String get pickFutureTime => 'اختر وقتًا في المستقبل.';

  @override
  String scheduledFakeCallFrom(String name) {
    return 'تمت جدولة مكالمة وهمية من $name';
  }

  @override
  String updatedAndRescheduled(String name) {
    return 'تم تحديث وإعادة جدولة $name';
  }

  @override
  String savedButSchedulingFailed(String message) {
    return 'تم حفظ الملف الشخصي، لكن فشلت الجدولة: $message';
  }

  @override
  String couldNotOpenContacts(String error) {
    return 'تعذر فتح جهات الاتصال: $error';
  }

  @override
  String get ringtone => 'نغمة الرنين';

  @override
  String get ringtoneHint => 'نغمات مدمجة، أو اختر واحدة من هذا الجهاز.';

  @override
  String get bundled => 'مدمجة';

  @override
  String get fromDevice => 'من الجهاز';

  @override
  String get preview => 'معاينة';

  @override
  String get chooseDeviceRingtone => 'اختيار نغمة من الجهاز';

  @override
  String get ringtoneEscapeDefault => 'الافتراضية';

  @override
  String get ringtoneClassicPulse => 'نبضة كلاسيكية';

  @override
  String get ringtoneSoftChime => 'جرس ناعم';

  @override
  String get ringtoneMessenger => 'Messenger';

  @override
  String get ringtoneCustom => 'نغمة مخصصة';

  @override
  String get customVoice => 'صوت مخصص';

  @override
  String get customVoiceHint =>
      'مقطع اختياري يُشغَّل بعد الرد على المكالمة الوهمية.';

  @override
  String recording(String time) {
    return 'جارٍ التسجيل  $time';
  }

  @override
  String get voiceClipReady => 'المقطع الصوتي جاهز';

  @override
  String get noCustomVoiceYet => 'لا يوجد صوت مخصص بعد';

  @override
  String get removeRecording => 'حذف التسجيل';

  @override
  String get stop => 'إيقاف';

  @override
  String get recordCustomVoice => 'تسجيل صوت مخصص';

  @override
  String get micAccessTitle => 'الوصول إلى الميكروفون';

  @override
  String get micAccessBody =>
      'يحتاج Escape Call إلى الميكروفون لتسجيل مقطع صوتي قصير يُشغَّل عند الرد على المكالمة الوهمية.\n\nيبقى الصوت على هذا الجهاز — لا يتم رفع أي شيء.';

  @override
  String get continueAction => 'متابعة';

  @override
  String get notNow => 'ليس الآن';

  @override
  String get micBlockedTitle => 'الميكروفون محظور';

  @override
  String get micBlockedBody =>
      'إذن الميكروفون متوقف لتطبيق Escape Call. يمكنك تفعيله من إعدادات النظام لتسجيل صوت مخصص.';

  @override
  String get openSettings => 'فتح الإعدادات';

  @override
  String get micPermissionRequired => 'إذن الميكروفون مطلوب للتسجيل.';

  @override
  String get recordingEmpty => 'التسجيل فارغ — حاول مرة أخرى.';

  @override
  String couldNotStartRecording(String error) {
    return 'تعذر بدء التسجيل: $error';
  }

  @override
  String get appearance => 'المظهر';

  @override
  String get darkMode => 'الوضع الداكن';

  @override
  String get darkModeSubtitle => 'استخدام السمة الداكنة في جميع أنحاء التطبيق';

  @override
  String get language => 'اللغة';

  @override
  String get languageSubtitle => 'لغة التطبيق';

  @override
  String get languageSystem => 'افتراضي النظام';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageArabic => 'العربية';

  @override
  String get defaultRingtone => 'نغمة الرنين الافتراضية';

  @override
  String get defaultRingtoneHint => 'تُستخدم عند إنشاء مكالمة وهمية جديدة.';

  @override
  String get about => 'حول';

  @override
  String versionLabel(String version) {
    return 'الإصدار $version';
  }

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get opensInBrowser => 'يُفتح في المتصفح';

  @override
  String get aboutPrivacyBlurb =>
      'يخزّن Escape Call كل شيء على هذا الجهاز. لا يوجد حساب أو تسجيل دخول أو مزامنة سحابية.';

  @override
  String get couldNotOpenPrivacyLink => 'تعذر فتح رابط سياسة الخصوصية.';

  @override
  String get callTypePhone => 'مكالمة هاتفية';

  @override
  String get callTypePhoneShort => 'هاتف';

  @override
  String get callTypeWhatsApp => 'WhatsApp';

  @override
  String get callTypeMessenger => 'Messenger';

  @override
  String get incomingCall => 'مكالمة واردة';

  @override
  String get whatsappVoiceCall => 'مكالمة صوتية عبر WhatsApp';

  @override
  String get messengerVoiceCall => 'مكالمة صوتية عبر Messenger';

  @override
  String get audioCallFromMessenger => 'مكالمة صوتية من Messenger';

  @override
  String get onCall => 'في المكالمة';

  @override
  String get decline => 'رفض';

  @override
  String get answer => 'رد';

  @override
  String get accept => 'قبول';

  @override
  String get end => 'إنهاء';

  @override
  String get speaker => 'مكبر الصوت';

  @override
  String get mute => 'كتم';

  @override
  String get video => 'فيديو';

  @override
  String get swipeUpToAccept => 'اسحب لأعلى للقبول';

  @override
  String get slideToAnswer => 'اسحب للرد';

  @override
  String get mobile => 'جوال';

  @override
  String get sim1 => 'SIM 1';

  @override
  String get unknownCaller => 'غير معروف';

  @override
  String get allowNotificationsTitle => 'السماح بالإشعارات';

  @override
  String get allowNotificationsBody =>
      'يحتاج Escape Call إلى إذن الإشعارات لتنبيهك في الوقت المحدد — حتى عندما يكون التطبيق في الخلفية.';

  @override
  String get allow => 'سماح';

  @override
  String get allowExactAlarmsTitle => 'السماح بالمنبهات الدقيقة';

  @override
  String get allowExactAlarmsBody =>
      'على Android 12 والإصدارات الأحدث، يحتاج Escape Call إلى إذن «المنبهات والتذكيرات» حتى ترن المكالمة الوهمية في الوقت المحدد — حتى في وضع Doze / توفير البطارية.\n\nسيتم نقلك إلى إعدادات النظام لتفعيل ذلك.';

  @override
  String get allowFullScreenTitle => 'السماح بالمكالمات بملء الشاشة';

  @override
  String get allowFullScreenBody =>
      'لفتح المكالمة الوهمية فوق شاشة القفل مثل مكالمة حقيقية، يحتاج Android إلى إذن النية بملء الشاشة (مطلوب على Android 14+).\n\nسيتم نقلك إلى إعدادات النظام للسماح بذلك.';

  @override
  String get permissionStillRequiredTitle => 'الإذن ما زال مطلوبًا';

  @override
  String permissionStillRequiredBody(String labels) {
    return 'هذه الأذونات ما زالت متوقفة، لذا لا يمكن جدولة المكالمة الوهمية بشكل موثوق:\n\n• $labels';
  }

  @override
  String get ok => 'حسنًا';

  @override
  String get permNotifications => 'الإشعارات';

  @override
  String get permExactAlarms => 'المنبهات والتذكيرات (منبهات دقيقة)';

  @override
  String get permFullScreen => 'إشعارات بملء الشاشة';

  @override
  String get requiredPermissionsNotGranted => 'لم يتم منح الأذونات المطلوبة.';

  @override
  String get unableToScheduleInactive => 'تعذرت الجدولة — الشاشة لم تعد نشطة.';

  @override
  String get exactAlarmsNotAllowed =>
      'المنبهات الدقيقة غير مسموحة. فعّل المنبهات والتذكيرات في الإعدادات.';

  @override
  String get notificationsDisabled => 'الإشعارات متوقفة لهذا التطبيق.';

  @override
  String get fullScreenRequired =>
      'إذن النية بملء الشاشة مطلوب لمكالمات شاشة القفل.';

  @override
  String get failedToSchedule => 'فشلت جدولة المكالمة الوهمية.';

  @override
  String get unableToRescheduleInactive =>
      'تعذرت إعادة الجدولة — الشاشة لم تعد نشطة.';
}
