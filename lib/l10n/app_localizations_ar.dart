// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get errorNoInternet => 'مفيش اتصال بالإنترنت، اتأكد وجرّب تاني';

  @override
  String get errorTimeout =>
      'السيرفر اتأخر في الرد، اتأكد من الإنترنت وجرّب تاني';

  @override
  String get errorUnauthorized => 'مش مسموح لك بالعملية دي، سجّل دخولك تاني';

  @override
  String get errorBadData => 'فيه مشكلة في البيانات، جرّب تاني';

  @override
  String get errorServer => 'حصلت مشكلة عندنا، جرّب تاني';

  @override
  String get errorServiceUnavailable =>
      'الخدمة مش متاحة دلوقتي، اتأكد من الإنترنت وجرّب كمان شوية';

  @override
  String get errorTooManyRequests => 'طلبت كتير ورا بعض، استنى شوية وجرّب تاني';

  @override
  String get errorOrderChanged =>
      'العميل لسه معدّل الطلب ده، راجعه واقبله تاني';

  @override
  String get errorOrderTaken => 'سواق تاني سبقك وقبل الطلب ده، شوف طلب غيره';

  @override
  String get errorBillPending =>
      'اكتب الحساب الأول، ولو محتاج موافقة استنى رد العميل';

  @override
  String get errorBillObjected =>
      'العميل اعترض على الفاتورة دي، عدّل المبلغ أو صوّر الفاتورة تاني';

  @override
  String get errorPhotoMissing =>
      'لازم صورة الفاتورة قبل التسليم، صوّرها من شاشة «عدّل الحساب»';

  @override
  String get errorApplicationIncomplete =>
      'طلبك ناقص، كمّل البيانات والصور وابعته تاني';

  @override
  String get errorChangePending =>
      'استنى رد العميل على البديل، أو اسحب الاقتراح';

  @override
  String get errorChangeReplaced =>
      'الاقتراح ده اتغيّر، راجع آخر حاجة في الطلب';

  @override
  String get errorCodeLocked => 'الكود اتقفل بعد محاولات كتير، كلّم الدعم';

  @override
  String get errorErrandChanged =>
      'العميل عدّل الطلب، اقرا التفاصيل الجديدة وابعت عرضك تاني';

  @override
  String get errorErrandLocked => 'الطلب ده اتقفل على التغيير، راجع آخر حالة';

  @override
  String get errorOfferClosed => 'العرض ده اتقفل ومبقاش متاح';

  @override
  String get errorWrongStatus => 'حالة الطلب اتغيّرت، راجع آخر حالة';

  @override
  String get errorInvalidInput => 'فيه بيانات مش صحيحة، راجعها وجرّب تاني';

  @override
  String get errorNotAllowed => 'مش مسموح لك بالعملية دي';

  @override
  String get errorWrongCodeLast => 'الكود مش صحيح، والمحاولات خلصت. كلّم الدعم';

  @override
  String errorWrongCodeTriesLeft(int left) {
    return 'الكود مش صحيح، فاضل لك $left محاولات';
  }

  @override
  String get errorWrongCode => 'الكود مش صحيح';

  @override
  String get errorLoadData => 'مقدرناش نحمّل بياناتك، جرّب تاني';

  @override
  String get pageNotReady => 'الصفحة دي لسه مش جاهزة';

  @override
  String get sessionExpired => 'جلستك انتهت، سجّل دخولك تاني';

  @override
  String get accountDisabled => 'الحساب ده موقوف';

  @override
  String get appUpdateReady =>
      'فيه تحديث جديد جاهز، وهيشتغل لما تقفل التطبيق وتفتحه تاني';

  @override
  String get errorSignOut => 'مقدرناش نسجّل خروجك، جرّب تاني';

  @override
  String get loadingMessage => 'جاري التحميل...';

  @override
  String get phoneInvalid => 'رقم الموبايل مش صحيح';

  @override
  String get phoneRequired => 'اكتب رقم موبيلك';

  @override
  String get phoneWrongPrefix => 'الرقم لازم يبدأ بـ 010 أو 011 أو 012 أو 015';

  @override
  String phoneTooLong(int length) {
    return 'رقم الموبايل مينفعش يزيد عن $length رقم';
  }

  @override
  String get today => 'النهاردة';

  @override
  String get tomorrow => 'بكرة';

  @override
  String get yesterday => 'امبارح';

  @override
  String distanceInMeters(String distance) {
    return '$distance متر';
  }

  @override
  String distanceInKilometers(String distance) {
    return '$distance كم';
  }

  @override
  String buttonLoading(String title) {
    return '$title، جاري التحميل';
  }

  @override
  String get close => 'اقفل';

  @override
  String get tryAgain => 'جرّب تاني';

  @override
  String get back => 'رجوع';

  @override
  String get loading => 'جاري التحميل';

  @override
  String get somethingWentWrong => 'حصلت مشكلة';

  @override
  String get applicationDraftTitle => 'كمّل بياناتك ومستنداتك';

  @override
  String get applicationDraftMessage =>
      'لما تبعتها هنراجعها ونفعّل حسابك ككابتن.';

  @override
  String get applicationDraftAction => 'كمّل التسجيل';

  @override
  String get documentIdFront => 'وش البطاقة';

  @override
  String get documentIdBack => 'ضهر البطاقة';

  @override
  String get documentSelfie => 'صورة شخصية';

  @override
  String get documentLicense => 'الرخصة';

  @override
  String get documentVehiclePhoto => 'صورة المركبة';

  @override
  String get yourDocuments => 'مستنداتك';

  @override
  String get accountNotApprovedYet => 'الحساب لسه متوافقش عليه';

  @override
  String get applicationPendingTitle => 'حسابك قيد المراجعة';

  @override
  String get applicationPendingSubtitle => 'مستنداتك وصلت · هنبلغك أول ما نخلص';

  @override
  String get applicationPendingStatus => 'قيد المراجعة';

  @override
  String get reviewUsuallyTakes => 'المراجعة عادة بتاخد لحد 24 ساعة';

  @override
  String applicationSentAt(String time) {
    return 'اتبعت $time';
  }

  @override
  String get documentUploaded => 'مرفوع';

  @override
  String get checkAgain => 'اتأكد تاني';

  @override
  String get applicationRejectedTitle => 'مستنداتك محتاجة تعديل';

  @override
  String get applicationRejectedSubtitle => 'الحساب مش هيتفعل لحد ما تصلحها';

  @override
  String get rejected => 'مرفوض';

  @override
  String get documentAccepted => 'مقبول';

  @override
  String get correctApplication => 'صلّح وابعت تاني';

  @override
  String get reviewStepReceived => 'استلمنا مستنداتك';

  @override
  String get reviewStepDone => 'خلص';

  @override
  String get reviewStepTeam => 'مراجعة الفريق';

  @override
  String get reviewStepNow => 'شغال دلوقتي';

  @override
  String get reviewStepActivation => 'تفعيل الحساب';

  @override
  String get reviewStepLater => 'بعد المراجعة';

  @override
  String get accountStillActivating =>
      'اتوافق على حسابك بس لسه بيتفعّل، جرّب تاني بعد شوية';

  @override
  String get errorSignInToSeeAccount => 'سجّل دخولك تاني عشان تشوف حسابك';

  @override
  String get tabAccount => 'حسابي';

  @override
  String get appearance => 'شكل التطبيق';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'غامق';

  @override
  String get themeSystem => 'زي الموبايل';

  @override
  String get tabAvailable => 'المتاح';

  @override
  String get tabErrands => 'الإيرند';

  @override
  String get tabWallet => 'المحفظة';

  @override
  String get appName => 'جبها كابتن';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get errorTryAgain => 'حصلت مشكلة، جرّب تاني';

  @override
  String get errorSignIn => 'مقدرناش ندخّلك، جرّب تاني';

  @override
  String get errorSendCode => 'مقدرناش نبعت الكود، جرّب تاني';

  @override
  String get errorVerifyCode => 'مقدرناش نأكد الكود، جرّب تاني';

  @override
  String get errorSaveData => 'مقدرناش نحفظ بياناتك، جرّب تاني';

  @override
  String get errorChangePassword => 'مقدرناش نغيّر الباسورد، جرّب تاني';

  @override
  String get errorWrongSmsCode => 'الكود مش صحيح، راجعه وجرّب تاني';

  @override
  String get errorWrongPassword => 'الباسورد مش صحيح، جرّب تاني';

  @override
  String get errorCodeExpired => 'الكود انتهى، اطلب كود جديد';

  @override
  String get errorTooManyTries => 'حاولت كتير، استنى شوية وجرّب تاني';

  @override
  String get errorRecentLoginNeeded => 'عدّى وقت كتير، ارجع واطلب كود جديد';

  @override
  String get errorFeeOwed =>
      'فيه مبلغ قديم على الرقم ده من حساب اتحذف. تواصل مع الدعم عشان نقفله وتقدر تعمل حساب جديد';

  @override
  String get createAccountTitle => 'إنشاء حساب';

  @override
  String get createAccountSubtitle => 'دقيقة واحدة وحسابك يبقى جاهز';

  @override
  String get name => 'الاسم';

  @override
  String get nameHint => 'اسمك زي ما تحب نناديك بيه';

  @override
  String get nameRequired => 'اكتب اسمك';

  @override
  String get phoneNumber => 'رقم الموبايل';

  @override
  String choosePassword(int digits) {
    return 'اعمل باسورد من $digits أرقام';
  }

  @override
  String get choosePasswordHint => 'هتدخل بيه المرة الجاية بدل الكود';

  @override
  String get agreeToTerms => 'أوافق على الشروط وسياسة الخصوصية';

  @override
  String get createAccount => 'إنشاء الحساب';

  @override
  String get signedOutTitle => 'اتسجّل خروجك';

  @override
  String get welcome => 'أهلاً بيك';

  @override
  String get loginSubtitle => 'اكتب رقم موبايلك عشان تدخل أو تعمل حساب جديد';

  @override
  String get continueAction => 'كمّل';

  @override
  String get continueMeansAgreement =>
      'بالمتابعة إنت موافق على الشروط وسياسة الخصوصية';

  @override
  String get welcomeBack => 'أهلاً بيك تاني';

  @override
  String enterPasswordOf(String phone) {
    return 'اكتب الباسورد بتاع رقم $phone';
  }

  @override
  String get signIn => 'دخول';

  @override
  String get forgotPassword => 'نسيت الباسورد؟';

  @override
  String get changeNumber => 'غيّر الرقم';

  @override
  String get newPasswordTitle => 'باسورد جديد';

  @override
  String newPasswordSubtitle(int digits) {
    return 'اكتب باسورد جديد من $digits أرقام، هتدخل بيه المرة الجاية';
  }

  @override
  String get saveAndSignIn => 'احفظ وادخل';

  @override
  String get termsDataTitle => 'بياناتك';

  @override
  String get termsDataBody =>
      'بنحفظ الاسم والموبايل والعناوين وتفاصيل الطلبات. تقدر تطلب حذف حسابك من الإعدادات.';

  @override
  String get termsPriceTitle => 'السعر قبل التأكيد';

  @override
  String get termsPriceBody =>
      'السعر النهائي بيظهر قبل ما تأكد، وبيتحسب بمسافة الطريق كله، بدون رسوم انتظار.';

  @override
  String get termsPaymentTitle => 'الدفع';

  @override
  String get termsPaymentBody =>
      'كاش للسواق عند التسليم. خدمة «اقضي لي خدمة» بتتدفع كاش لما الخدمة تخلص.';

  @override
  String get termsCancellationTitle => 'الإلغاء';

  @override
  String get termsCancellationBody =>
      'مجاني قبل قبول السواق. بعد القبول مجاني دقيقتين، وبعدها رسم بقيمة الحد الأدنى.';

  @override
  String get termsCodeTitle => 'كود التسليم';

  @override
  String get termsCodeBody =>
      'الكود بيظهر عندك أنت بس، وبتسلّمه للسواق بعد ما يوصّل الطلب.';

  @override
  String get termsAndPrivacy => 'الشروط والخصوصية';

  @override
  String get terms => 'الشروط';

  @override
  String get privacy => 'الخصوصية';

  @override
  String get agreeAndContinue => 'موافق وكمّل';

  @override
  String get newCodeSent => 'بعتنالك كود جديد';

  @override
  String get verifyPhoneTitle => 'تأكيد الموبايل';

  @override
  String codeSentTo(int digits, String phone) {
    return 'بعتنالك كود من $digits أرقام على $phone';
  }

  @override
  String resendCodeAfter(String time) {
    return 'تقدر تطلب كود جديد بعد $time';
  }

  @override
  String get resendCode => 'ابعت كود جديد';

  @override
  String get confirm => 'تأكيد';

  @override
  String get codeValidityTitle => 'الكود صالح 5 دقايق';

  @override
  String get codeValidityMessage =>
      'عندك 5 محاولات بس، وبعدها هتحتاج تطلب كود جديد';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get errorSendMessage => 'الرسالة ما اتبعتتش، جرّب تاني';

  @override
  String get messageNotSent => 'الرسالة دي ما اتبعتتش';

  @override
  String get chatTitle => 'محادثة الطلب';

  @override
  String get chatReadOnly => 'الطلب خلص، فالمحادثة بقت للقراءة بس';

  @override
  String orderNumbered(String number) {
    return 'طلب $number';
  }

  @override
  String get you => 'أنت';

  @override
  String get customer => 'العميل';

  @override
  String get chatPhoto => 'صورة من المحادثة';

  @override
  String get chatCodeQuestion => 'وصلك الكود؟';

  @override
  String get chatPrivacyNote => 'ممنوع تشارك رقم العميل مع حد';

  @override
  String get chatHint => 'اكتب رسالتك';

  @override
  String get send => 'ابعت';

  @override
  String get chatEmptyTitle => 'مفيش رسايل لسه';

  @override
  String get chatEmptyMessage =>
      'اكتب للعميل أي حاجة تخص الطلب. أرقام الموبايل بتتخفي علشان خصوصيتكم.';

  @override
  String chatNewestOnly(int count) {
    return 'دي آخر $count رسالة';
  }

  @override
  String get messageRead => 'اتقرت';

  @override
  String get messageSent => 'اتبعتت';

  @override
  String get messageSending => 'بتتبعت...';

  @override
  String get errorMakeOffer => 'مقدرناش نبعت العرض، جرّب تاني';

  @override
  String get errorWithdrawOffer => 'مقدرناش نسحب العرض، جرّب تاني';

  @override
  String get errorStartErrand => 'مقدرناش نبدأ الخدمة، جرّب تاني';

  @override
  String get errorFinishErrand => 'مقدرناش ننهي الخدمة، جرّب تاني';

  @override
  String get errorOpenCamera =>
      'مقدرناش نفتح الكاميرا، اتأكد إنك سمحت للتطبيق يستخدمها';

  @override
  String get errorUploadPhoto => 'مقدرناش نرفع الصورة، جرّب تاني';

  @override
  String get errorReadClock => 'مقدرناش نعرف الوقت الفاضل';

  @override
  String get errandFinishedToast => 'بعتنا للعميل إن الخدمة خلصت';

  @override
  String get errandProofTitle => 'إثبات التنفيذ';

  @override
  String get errandProofIntro => 'صوّر صورة واضحة تثبت إنك نفّذت الخدمة.';

  @override
  String get errandProofTake => 'صوّر إثبات التنفيذ';

  @override
  String get replacePhoto => 'استبدل الصورة';

  @override
  String get noteToCustomer => 'ملاحظة للعميل (اختياري)';

  @override
  String get errandProofNoteHint => 'مثلاً: سلّمت الورق للأمن';

  @override
  String uploadingPhotoPercent(int percent) {
    return 'بنرفع الصورة $percent%';
  }

  @override
  String get errandProofSend => 'ارفع الإثبات وأنهي الخدمة';

  @override
  String get errandProofPhoto => 'صورة إثبات التنفيذ';

  @override
  String get photoPreviewFailed => 'مقدرناش نعرض الصورة';

  @override
  String get withdrawOfferQuestion => 'تسحب عرضك؟';

  @override
  String get withdrawOfferConfirm => 'أيوه، اسحبه';

  @override
  String get offerSentToast => 'عرضك وصل للعميل';

  @override
  String get offerWithdrawn => 'سحبت عرضك';

  @override
  String get errandStartedToast => 'بدأت الخدمة';

  @override
  String get errandDetailsTitle => 'تفاصيل الخدمة';

  @override
  String get changeOffer => 'غيّر عرضك';

  @override
  String get withdrawOffer => 'اسحب عرضك';

  @override
  String acceptForPrice(String price) {
    return 'اقبل بـ $price';
  }

  @override
  String get sendAnotherOffer => 'ابعت عرض تاني';

  @override
  String get startErrand => 'ابدأ الخدمة';

  @override
  String get finishErrand => 'خلصت الخدمة';

  @override
  String get errandsTitle => 'اقضي لي خدمة';

  @override
  String get myOffers => 'عروضي';

  @override
  String get errandsEmptyTitle => 'مفيش طلبات خدمة دلوقتي';

  @override
  String get errandsEmptyMessage => 'أول ما عميل يطلب خدمة هتظهر هنا.';

  @override
  String get myOffersEmptyTitle => 'لسه ما بعتش عروض';

  @override
  String get myOffersEmptyMessage => 'العروض اللي تبعتها هتلاقيها هنا بحالتها.';

  @override
  String get requestUnavailableTitle => 'الطلب ده مبقاش متاح';

  @override
  String get errandGoneMessage => 'العميل اختار حد تاني، أو الطلب اتقفل.';

  @override
  String get loadingCustomer => 'بنجيب بيانات العميل…';

  @override
  String get errandOpenTitle => 'مفتوح، مستني عروض';

  @override
  String get errandOpenMessage =>
      'العنوان ورقم العميل بيظهروا للسواق اللي العميل يختاره بس.';

  @override
  String get offerAccepted => 'العميل قبل عرضك';

  @override
  String errandAcceptedMessage(String amount) {
    return 'هتاخد $amount كاش من العميل لما الخدمة تخلص. ابدأ لما تكون جاهز.';
  }

  @override
  String get errandInProgress => 'الخدمة شغالة';

  @override
  String errandInProgressCashMessage(String amount) {
    return 'لما تخلص، صوّر إثبات التنفيذ وخد $amount كاش من العميل.';
  }

  @override
  String get errandFinishedTitle => 'مستنيين تأكيد العميل';

  @override
  String errandFinishedCashMessage(String amount) {
    return 'بعت إن الخدمة خلصت. خد $amount كاش من العميل، وهو هيأكد من عنده.';
  }

  @override
  String get errandCompletedTitle => 'الخدمة خلصت';

  @override
  String errandCompletedCashMessage(String amount) {
    return 'العميل أكّد إن الخدمة خلصت ودفع $amount كاش.';
  }

  @override
  String get errandAwaitingPaymentTitle => 'العميل قبل عرضك، ومستنيين الدفع';

  @override
  String get errandAwaitingPaymentMessage =>
      'متبدأش دلوقتي: لسه مفيش فلوس محجوزة. الدفع جوه التطبيق لسه مش متاح، ولو الوقت خلص من غير دفع الطلب بيتقفل.';

  @override
  String get errandPaidTitle => 'الدفع اتأكد';

  @override
  String errandPaidMessage(String amount) {
    return '$amount محجوزة لحد ما الخدمة تخلص. ابدأ لما تكون جاهز.';
  }

  @override
  String errandInProgressHeldMessage(String amount) {
    return 'لما تخلص، صوّر إثبات التنفيذ. $amount محجوزة.';
  }

  @override
  String errandFinishedHeldMessage(String amount) {
    return 'بعت إن الخدمة خلصت. $amount لسه محجوزة لحد ما العميل يأكد.';
  }

  @override
  String errandCompletedHeldMessage(String amount) {
    return 'العميل أكّد، ومبلغ الخدمة $amount. المحفظة وتحويل الفلوس لسه مش متاحين في التطبيق.';
  }

  @override
  String get requestClosed => 'الطلب اتقفل';

  @override
  String get customerPrice => 'سعر العميل';

  @override
  String get agreedPrice => 'السعر المتفق عليه';

  @override
  String offersOpenUntil(String time) {
    return 'العروض مفتوحة لحد $time';
  }

  @override
  String yourNoteToCustomer(String note) {
    return 'ملاحظتك للعميل: $note';
  }

  @override
  String get yourOffer => 'عرضك';

  @override
  String get customerPhoneCopied => 'نسخنا رقم العميل';

  @override
  String get callCustomer => 'اتصل بالعميل';

  @override
  String get callRecipient => 'اتصل بالمستلم';

  @override
  String get directionsToPickup => 'الاتجاهات لمكان الاستلام';

  @override
  String get directionsToCustomer => 'الاتجاهات للعميل';

  @override
  String get directionsToRecipient => 'الاتجاهات للمستلم';

  @override
  String get dialerFailed => 'مقدرناش نفتح الاتصال، اطلب الرقم بنفسك';

  @override
  String get mapsFailed => 'مقدرناش نفتح الخريطة، جرب تاني';

  @override
  String serviceTimeAt(String time) {
    return 'المعاد: $time';
  }

  @override
  String get copyNumber => 'انسخ الرقم';

  @override
  String get offerPending => 'مستني رد العميل';

  @override
  String get offerRejected => 'العميل اختار عرض تاني';

  @override
  String get offerUnpaid => 'العميل ما دفعش في الوقت';

  @override
  String get offerExpired => 'العرض انتهى';

  @override
  String get offerAwaitingPayment => 'مستني الدفع';

  @override
  String get offerChosen => 'اختارك، تقدر تبدأ';

  @override
  String get offerPaid => 'اتأكد، تقدر تبدأ';

  @override
  String get offerAwaitingConfirmation => 'مستني تأكيد العميل';

  @override
  String get offerDone => 'خلصت';

  @override
  String get closedUnpaid => 'العميل ما دفعش في الوقت، فالطلب اتقفل.';

  @override
  String get closedByCustomer => 'العميل لغى الطلب.';

  @override
  String get closedByAdmin => 'الإدارة لغت الطلب.';

  @override
  String get closedNoAcceptance => 'وقت الطلب خلص من غير ما العميل يختار.';

  @override
  String get closedOther => 'الطلب ده اتقفل.';

  @override
  String get requestUnavailable => 'طلب مبقاش متاح';

  @override
  String yourOfferPrice(String price) {
    return 'عرضك $price';
  }

  @override
  String get offerHowItWorks =>
      'العميل بيشوف عرضك مع باقي العروض. لو قبله تقدر تبدأ على طول، وهيدفعلك كاش لما الخدمة تخلص.';

  @override
  String get confirmOffer => 'تأكيد العرض';

  @override
  String get sameAsCustomerPrice => 'بنفس سعر العميل';

  @override
  String get sendOffer => 'ابعت العرض';

  @override
  String customerPriceOf(String price) {
    return 'سعر العميل $price';
  }

  @override
  String get yourOfferInPounds => 'عرضك (ج.م)';

  @override
  String get offerPriceHint => 'مثلاً 150';

  @override
  String get offerPriceInvalid => 'اكتب سعر أكبر من صفر';

  @override
  String get offerNoteHint => 'مثلاً: محتاج وقت أطول';

  @override
  String get customerDecides => 'العميل هو اللي بيختار';

  @override
  String get showMore => 'اعرض كمان';

  @override
  String paymentTimeLeft(String time) {
    return 'فاضل للعميل $time على الدفع';
  }

  @override
  String get paymentTimeOver => 'وقت الدفع خلص، والطلب بيتقفل';

  @override
  String get errorProofNotReceived => 'الصورة موصلتش، اضغط تاني علشان نرفعها';

  @override
  String get errorMarkRead => 'مقدرناش نسجّل القراءة، جرّب تاني';

  @override
  String get errorSetUpNotifications => 'مقدرناش نظبط الإشعارات، جرّب تاني';

  @override
  String get markAllRead => 'قراءة الكل';

  @override
  String get earlier => 'قبل كده';

  @override
  String get notificationsEmptyTitle => 'مفيش إشعارات لسه';

  @override
  String get notificationsEmptyMessage => 'أي جديد في شغلك هيظهر هنا';

  @override
  String get unread => 'مش مقروء';

  @override
  String get pushEnableLater =>
      'تقدر تفعّل الإشعارات في أي وقت من إعدادات الموبايل';

  @override
  String get pushOffTitle => 'الإشعارات مقفولة';

  @override
  String get pushOffMessage =>
      'فعّلها عشان توصلك رسايل العملاء وأخبار الإيرند أول بأول';

  @override
  String get pushEnable => 'فعّل الإشعارات';

  @override
  String get errorLoadPhoto => 'مقدرناش نحمّل الصورة، جرّب تاني';

  @override
  String get errorOrderNotFound => 'مش لاقيين الطلب ده';

  @override
  String get errorAcceptOrder => 'مقدرناش نقبل الطلب، جرّب تاني';

  @override
  String get errorAdvanceOrder => 'مقدرناش نغيّر حالة الطلب، جرّب تاني';

  @override
  String get errorSubmitBill => 'مقدرناش نبعت الحساب، جرّب تاني';

  @override
  String get errorProposeChange => 'مقدرناش نبعت الاقتراح، جرّب تاني';

  @override
  String get errorWithdrawChange => 'مقدرناش نسحب الاقتراح، جرّب تاني';

  @override
  String get errorConfirmDelivery => 'مقدرناش نأكّد التسليم، جرّب تاني';

  @override
  String get errorAddProof => 'مقدرناش نضيف الصورة للطلب، جرّب تاني';

  @override
  String get errorTellSupport => 'مقدرناش نبلّغ الدعم، جرّب تاني';

  @override
  String get errorCameraNotOpened =>
      'الكاميرا مافتحتش، اتأكد إنك سامح للتطبيق يستخدمها';

  @override
  String get errorPhotoNotUploaded => 'الصورة مااترفعتش، جرّب تاني';

  @override
  String get availableOrderTitle => 'طلب متاح';

  @override
  String get orderGoneMessage => 'سواق تاني قبله، أو العميل لغاه.';

  @override
  String get acceptOrder => 'اقبل الطلب';

  @override
  String get buyFrom => 'هتشتري من';

  @override
  String get itemCount => 'عدد الأصناف';

  @override
  String get customerBudget => 'ميزانية العميل';

  @override
  String get pickUpFrom => 'هتستلم من';

  @override
  String get storeOrderPrice => 'تمن الأوردر';

  @override
  String get unknown => 'مش معروف';

  @override
  String get youWillDeliver => 'هتوصّل';

  @override
  String get trip => 'المشوار';

  @override
  String get distance => 'المسافة';

  @override
  String get delivery => 'التوصيل';

  @override
  String get customerHiddenUntilAccepted =>
      'اسم العميل والعنوان بالتفصيل هيظهروا بعد ما تقبل الطلب.';

  @override
  String get deliverOrderTitle => 'تسليم الطلب';

  @override
  String get deliverOrderIntro =>
      'سلّم الطلب وحصّل الفلوس الأول، وبعدها اطلب كود التسليم من اللي بيستلم. الكود 6 أرقام.';

  @override
  String get codeLockedTitle => 'الكود اتقفل';

  @override
  String get codeLockedMessage =>
      'المحاولات خلصت. دوس «بلّغ الدعم» وهما هيراجعوا الطلب ويأكّدوا التسليم. ماتمشيش من غير ما تتفق معاهم.';

  @override
  String get tellSupport => 'بلّغ الدعم';

  @override
  String get confirmDelivery => 'أكّد التسليم';

  @override
  String get deliveryProofTake => 'صوّر إثبات التسليم (اختياري)';

  @override
  String get deliveryProofHint => 'صورة واضحة للحاجة وهي بتتسلّم';

  @override
  String get deliveryProofAdded => 'صورة الإثبات اتضافت للطلب';

  @override
  String get uploadPhoto => 'ارفع الصورة';

  @override
  String get billTitle => 'فاتورة الطلب';

  @override
  String get billObjectedTitle => 'العميل اعترض على الحساب';

  @override
  String get billPhotoTake => 'صوّر الفاتورة';

  @override
  String get billPhotoTakeAnother => 'صوّر فاتورة تانية';

  @override
  String get billPhotoHint => 'خلّي الفاتورة واضحة والأرقام كلها ظاهرة';

  @override
  String get billPhotoReceived =>
      'صورة الفاتورة وصلت. لو المبلغ بس اللي غلط، عدّله وابعت.';

  @override
  String get billAmount => 'المبلغ اللي دفعته (ج.م)';

  @override
  String billAmountBefore(String amount) {
    return 'كتبت قبل كده $amount';
  }

  @override
  String get billAmountHint => 'مثلاً 185.50';

  @override
  String get billAmountInvalid => 'اكتب المبلغ صح، زي 185.50';

  @override
  String get billAmountNote => 'اكتب المبلغ من الفاتورة نفسها، من غير التوصيل.';

  @override
  String get overBudgetTitle => 'أكتر من ميزانية العميل';

  @override
  String overBudgetMessage(String budget) {
    return 'ميزانيته $budget. الطلب هيقف لحد ما يوافق.';
  }

  @override
  String get billAddedTitle => 'المبلغ هيتضاف لسعر التوصيل ويظهر للعميل';

  @override
  String get billAddedMessage => 'لو المبلغ غلط، العميل بيعترض من شاشة الطلب.';

  @override
  String get billPhotoFirst => 'صوّر الفاتورة الأول';

  @override
  String get confirmBill => 'تأكيد الفاتورة';

  @override
  String get orderDetailsTitle => 'تفاصيل الطلب';

  @override
  String get customerChat => 'محادثة العميل';

  @override
  String get withdrawSuggestion => 'اسحب الاقتراح';

  @override
  String get enterBill => 'اكتب الحساب';

  @override
  String get editBill => 'عدّل الحساب';

  @override
  String get deliverWithCode => 'سلّم بكود العميل';

  @override
  String get workingOn => 'شغّال عليه';

  @override
  String get ordersEmptyTitle => 'مفيش طلبات دلوقتي';

  @override
  String get ordersEmptyMessage => 'أول ما ييجي طلب جديد هيظهر هنا لوحده.';

  @override
  String get distanceFromYou => 'بعيد عنك';

  @override
  String aboutDistance(String distance) {
    return 'حوالي $distance';
  }

  @override
  String deliverToAddress(String address) {
    return 'التوصيل إلى: $address';
  }

  @override
  String replacementFor(String item) {
    return 'بديل لـ $item';
  }

  @override
  String get itemChangeIntro => 'الصنف مش هيتغيّر غير لما العميل يوافق.';

  @override
  String get item => 'الصنف';

  @override
  String get replacementNameHint => 'اسم البديل';

  @override
  String get itemNameRequired => 'اكتب اسم الصنف';

  @override
  String get quantity => 'الكمية';

  @override
  String quantityInvalid(int max) {
    return 'اكتب كمية من 1 لـ $max';
  }

  @override
  String get totalPriceInPounds => 'السعر كله بالجنيه (اختياري)';

  @override
  String get itemPriceHint => 'مثلاً 25';

  @override
  String get itemPriceInvalid => 'اكتب السعر صح، أو سيبه فاضي';

  @override
  String get itemNoteHint => 'مثلاً: النوع اللي طلبته خلص';

  @override
  String get sendToCustomer => 'ابعت للعميل';

  @override
  String get orderAcceptedToast => 'الطلب بقى معاك';

  @override
  String get orderAdvancedToast => 'حالة الطلب اتغيّرت';

  @override
  String get billReceived => 'الحساب وصل للعميل';

  @override
  String get billOverBudgetToast =>
      'الحساب زاد عن الميزانية، استنى موافقة العميل';

  @override
  String get changeProposedToast => 'الاقتراح وصل للعميل، استنى ردّه';

  @override
  String get changeWithdrawnToast => 'سحبت الاقتراح';

  @override
  String get orderDeliveredToast => 'الطلب اتسلّم، تسلم إيدك';

  @override
  String get supportToldToast => 'وصلت للدعم، وهيتواصلوا معاك';

  @override
  String get shopsInOrder => 'المحلات بالترتيب';

  @override
  String get shop => 'المحل';

  @override
  String get storeOrderNumber => 'رقم الأوردر عندهم';

  @override
  String get photoFromCustomer => 'صورة من العميل';

  @override
  String get customerPhoto => 'صورة العميل';

  @override
  String get pickUpAt => 'الاستلام من';

  @override
  String get parcel => 'الحاجة';

  @override
  String get details => 'تفاصيل';

  @override
  String get customerNote => 'ملاحظة العميل';

  @override
  String get orderCancelledTitle => 'الطلب اتلغى';

  @override
  String get orderCancelledMessage =>
      'ماتكمّلش فيه. لو الحاجة معاك كلّم الدعم.';

  @override
  String get orderDeliveredTitle => 'الطلب اتسلّم';

  @override
  String get orderDeliveredMessage => 'خلصت الطلب ده، وتقدر تقبل غيره.';

  @override
  String itemSwap(String newName, String oldName) {
    return '«$newName» بدل «$oldName»';
  }

  @override
  String get changePendingTitle => 'مستنيين رد العميل';

  @override
  String changePendingMessage(String swap) {
    return 'اقترحت $swap. ماتشتريش البديل قبل ما يوافق.';
  }

  @override
  String get changeApprovedTitle => 'العميل وافق على البديل';

  @override
  String changeApprovedMessage(String swap) {
    return 'هات $swap.';
  }

  @override
  String get changeRefusedTitle => 'الاقتراح مااتقبلش';

  @override
  String changeRefusedMessage(String swap) {
    return 'ماتجيبش $swap.';
  }

  @override
  String get billOpenMessage => 'تقدر تكمّل. لو اعترض هنقولك هنا.';

  @override
  String get billOverBudgetTitle => 'الحساب زاد عن الميزانية';

  @override
  String get billOverBudgetMessage => 'الطلب واقف لحد ما العميل يوافق.';

  @override
  String get billApprovedTitle => 'العميل وافق على الحساب';

  @override
  String get billApprovedMessage => 'الحساب ده نهائي.';

  @override
  String get billObjectedMessage => 'عدّل الحساب، أو استنى لما يوافق عليه.';

  @override
  String get deliverTo => 'التوصيل إلى';

  @override
  String get money => 'الفلوس';

  @override
  String get itemsPrice => 'تمن الحاجات';

  @override
  String get serviceFee => 'رسوم الخدمة';

  @override
  String get outstandingFee => 'رسم إلغاء قديم (للشركة)';

  @override
  String get outstandingFeeNote =>
      'حصّله من العميل مع الحساب، وهو من حق الشركة مش ليك.';

  @override
  String get customerDiscount => 'خصم للعميل';

  @override
  String get customerDiscountNote =>
      'الخصم على الشركة مش عليك، وبيتحسبلك في محفظتك.';

  @override
  String get collectFromCustomer => 'تحصّل من العميل';

  @override
  String get totalNotSet => 'الإجمالي لسه ما اتحددش';

  @override
  String get items => 'الأصناف';

  @override
  String get suggestReplacement => 'اقترح بديل';

  @override
  String get orderTypeBuy => 'شراء حاجات';

  @override
  String get orderTypePickup => 'استلام أوردر';

  @override
  String get orderTypeSend => 'توصيل حاجة';

  @override
  String get orderTypeErrand => 'إيرند';

  @override
  String get startBuying => 'ابدأ الشراء';

  @override
  String get startPickup => 'رايح أستلم الأوردر';

  @override
  String get startSend => 'رايح أستلم الحاجة';

  @override
  String get startTask => 'ابدأ المهمة';

  @override
  String get leaveAfterBuying => 'اشتريت كله، رايح للعميل';

  @override
  String get leaveAfterPickup => 'استلمت الأوردر، رايح للعميل';

  @override
  String get leaveAfterSend => 'استلمت الحاجة، رايح للمستلم';

  @override
  String get goingToCustomer => 'رايح للعميل';

  @override
  String get statusAccepted => 'قبلته';

  @override
  String get statusPreparing => 'بيتجهّز';

  @override
  String get statusOnTheWay => 'في الطريق';

  @override
  String get statusDelivered => 'اتسلّم';

  @override
  String get statusCancelled => 'اتلغى';

  @override
  String get takenPhoto => 'الصورة اللي صوّرتها';

  @override
  String get changePhoto => 'استبدال الصورة';

  @override
  String enlargePhoto(String title) {
    return 'كبّر $title';
  }

  @override
  String get storePaidTitle => 'الحساب مدفوع، متدفعش حاجة للمحل';

  @override
  String get storePaidWithFeeMessage =>
      'هتحصّل من العميل رسوم التوصيل ورسم الإلغاء القديم بس.';

  @override
  String get storePaidMessage => 'هتحصّل من العميل رسوم التوصيل بس.';

  @override
  String get errorCameraPermission =>
      'الكاميرا مفتحتش. اتأكد من إعدادات الموبايل إنك سامح للتطبيق بيها';

  @override
  String get errorPhotoUploadFailed => 'الصورة متترفعتش، جرّب تاني';

  @override
  String get errorSubmitApplication => 'مقدرناش نبعت طلبك، جرّب تاني';

  @override
  String get signupIncomplete => 'فيه حاجات ناقصة، كمّلها وابعت تاني';

  @override
  String get signupTitle => 'تسجيل السواق';

  @override
  String get idNameRequired => 'اكتب اسمك زي ما هو في البطاقة';

  @override
  String get idNameNotFull => 'اكتب اسمك بالكامل، زي البطاقة';

  @override
  String get idNameLettersOnly => 'اكتب الاسم حروف بس';

  @override
  String get idNameTooLong => 'الاسم طويل زيادة';

  @override
  String get idName => 'الاسم زي البطاقة';

  @override
  String get idNameHint => 'اسمك بالكامل';

  @override
  String get signupDocumentsTitle => 'بعد كده هنطلب منك صور المستندات';

  @override
  String get signupDocumentsMessage =>
      'البطاقة من الوش والضهر، وصورة ليك. وكل ده بيتراجع من الإدارة قبل التفعيل.';

  @override
  String get signupNeedsTitle => 'اللي هتحتاجه في الخطوات الجاية';

  @override
  String get signupNeedsId => 'البطاقة من الوش والضهر';

  @override
  String get signupNeedsSelfie => 'صورة شخصية، ومستندات نوع التوصيل';

  @override
  String get signupNeedsTime => 'كله من الموبايل في 5 دقايق';

  @override
  String get photoAccepted => 'مقبولة، مش محتاجة تتصور تاني';

  @override
  String get photoTakenHidden => 'اتصورت، ومبنعرضهاش تاني عشان خصوصيتك';

  @override
  String get photoTaken => 'اتصورت';

  @override
  String get takePhotoAgain => 'صوّر تاني';

  @override
  String get openCamera => 'افتح الكاميرا';

  @override
  String photoStillUploading(String photo) {
    return 'استنى لحد ما $photo تترفع';
  }

  @override
  String photoNotUploaded(String photo) {
    return '$photo متترفعتش، جرّب تاني';
  }

  @override
  String photoNeededFirst(String photo) {
    return 'محتاجين $photo الأول';
  }

  @override
  String get selfieTitle => 'صوّر نفسك دلوقتي';

  @override
  String get selfieSubtitle => 'عشان نتأكد إن اللي بيسجّل هو صاحب البطاقة';

  @override
  String get idBackTitle => 'صوّر ضهر البطاقة';

  @override
  String get idBackSubtitle => 'نفس الشروط، من غير ما تغطي حاجة';

  @override
  String get idFrontTitle => 'صوّر وش البطاقة';

  @override
  String get idFrontSubtitle => 'خليها واضحة ومفيش لمعة عليها';

  @override
  String get selfieRulesTitle => 'قواعد الصورة';

  @override
  String get selfieRuleFace => 'وشك كله يبان، في مكان منوّر';

  @override
  String get selfieRuleFilters => 'مفيش فلاتر ولا صور قديمة';

  @override
  String get selfieRuleReview => 'الصورة بتتراجع مع البطاقة';

  @override
  String get idBackRulesTitle => 'خد بالك';

  @override
  String get idBackRuleValid => 'البطاقة لازم تكون سارية مش منتهية';

  @override
  String get idBackRuleOriginal => 'مش بنقبل صورة شاشة أو نسخة مصوّرة';

  @override
  String get idBackRulePrivacy => 'بياناتك بتتشفّر ومحدش بيشوفها غير المراجعة';

  @override
  String get idFrontRulesTitle => 'إزاي تصوّرها صح';

  @override
  String get idFrontRuleSurface => 'حطها على سطح مستوي وإضاءة كويسة';

  @override
  String get idFrontRuleEdges => 'ممنوع قص الأطراف أو تغطية رقم البطاقة';

  @override
  String get idFrontRuleRetake => 'لو مش واضحة، هنطلب منك تعيدها';

  @override
  String get reviewMissingFirst => 'كمّل الحاجات الناقصة الأول';

  @override
  String get reviewReadyTitle => 'كل حاجة جاهزة';

  @override
  String get reviewMissingTitle => 'لسه فيه حاجات ناقصة';

  @override
  String get reviewReadySubtitle => 'بص على بياناتك قبل ما تبعتها للإدارة';

  @override
  String get reviewCorrectSubtitle =>
      'لو الاسم أو نوع التوصيل أو رقم اللوحة فيه غلط، دوس عليه وعدّله قبل ما تبعت';

  @override
  String get reviewMissingSubtitle => 'دوس على كل حاجة ناقصة عشان تكمّلها';

  @override
  String get sendForActivation => 'ابعت للتفعيل';

  @override
  String get mobile => 'الموبايل';

  @override
  String get deliveryMethod => 'نوع التوصيل';

  @override
  String get plateNumber => 'رقم اللوحة';

  @override
  String get documents => 'المستندات';

  @override
  String get photoAcceptedShort => 'مقبولة';

  @override
  String get afterSendingTitle => 'بعد الإرسال';

  @override
  String get afterSendingReview => 'الإدارة بتراجع بياناتك ومستنداتك';

  @override
  String get afterSendingTime => 'المراجعة بتاخد لحد 24 ساعة';

  @override
  String get afterSendingNotice => 'هيجيلك إشعار على الموبايل بالنتيجة';

  @override
  String get afterSendingMissing => 'لو في مستند ناقص، هنقولك ترفعه تاني';

  @override
  String get noOrdersYetTitle => 'مش هتستلم طلبات قبل التفعيل';

  @override
  String get noOrdersYetMessage =>
      'أول ما الإدارة توافق، الطلبات هتظهر لك على طول';

  @override
  String get missing => 'ناقص';

  @override
  String get vehicleMotorcycle => 'موتوسيكل بنزين';

  @override
  String get vehicleElectricMotorcycle => 'موتوسيكل كهربا';

  @override
  String get vehicleScooter => 'سكوتر';

  @override
  String get vehicleCar => 'عربية';

  @override
  String get vehicleBicycle => 'عجلة';

  @override
  String get vehicleOnFoot => 'مشي';

  @override
  String get theMotorcycle => 'الموتوسيكل';

  @override
  String get theCar => 'العربية';

  @override
  String get theBicycle => 'العجلة';

  @override
  String get theDelivery => 'التوصيل';

  @override
  String get motorcycleNeeds => 'رخصة + صورة الموتوسيكل ورقم اللوحة';

  @override
  String get carNeeds => 'رخصة + صورة العربية ورقم اللوحة';

  @override
  String get electricMotorcycleNeeds => 'صورة الموتوسيكل بس، من غير رخصة';

  @override
  String get bicycleNeeds => 'صورة العجلة بس';

  @override
  String get nothingMoreNeeded => 'مفيش مستندات زيادة';

  @override
  String photoOfVehicle(String vehicle) {
    return 'صورة $vehicle';
  }

  @override
  String get idFrontHint => 'الاسم والرقم لازم يبانوا';

  @override
  String get idBackHint => 'الضهر لازم يبان كامل';

  @override
  String get selfieHint => 'من غير نظارة شمس أو كاب';

  @override
  String get licenseHint => 'صورة الرخصة سارية';

  @override
  String get plateHint => 'رقم اللوحة لازم يبان واضح';

  @override
  String get bicycleHint => 'المركبة كلها باينة';

  @override
  String get signupIdTitle => 'صورة البطاقة';

  @override
  String get signupSelfieTitle => 'صورة ليك';

  @override
  String get signupVehicleTitle => 'بتوصّل بإيه؟';

  @override
  String vehicleDocuments(String vehicle) {
    return 'مستندات $vehicle';
  }

  @override
  String get signupReviewTitle => 'مراجعة وإرسال';

  @override
  String get signupLastStep => 'آخر خطوة';

  @override
  String get signupCorrection => 'تعديل البيانات';

  @override
  String get next => 'التالي';

  @override
  String get retakePhotosTitle => 'محتاجين منك تصوّر تاني';

  @override
  String get plateRequired => 'اكتب رقم اللوحة';

  @override
  String get plateInvalid => 'اكتب رقم اللوحة زي ما هو، مثلاً أ ب ج 1234';

  @override
  String requiredDocuments(String documents) {
    return 'المطلوب: $documents';
  }

  @override
  String get continueToReview => 'كمّل للمراجعة';

  @override
  String get plateExample => 'مثلاً أ ب ج 1234';

  @override
  String get platePhotoTitle => 'رقم اللوحة هو أهم حاجة في الصورة';

  @override
  String get platePhotoMessage => 'لو الرقم مش مقروء، المراجعة هترجعلك';

  @override
  String get onFootMessage => 'البطاقة وصورتك كفاية للتفعيل';

  @override
  String get uploadedSoFar => 'اللي اترفع';

  @override
  String photoMissing(String photo) {
    return '$photo · ناقصة';
  }

  @override
  String get onFootChangeTitle => 'تقدر تغيّر نوع المركبة';

  @override
  String get onFootChangeMessage =>
      'ارجع واختار نوع تاني في أي وقت قبل ما تبعت طلبك';

  @override
  String get vehicleRequired => 'اختار بتوصّل بإيه الأول';

  @override
  String get waitForPhoto => 'استنى لحد ما الصورة تترفع';

  @override
  String get chooseVehicle => 'اختار نوع التوصيل';

  @override
  String get chooseVehicleSubtitle =>
      'المستندات اللي هنطلبها بتتغير حسب اختيارك';

  @override
  String get vehicleChangeTitle => 'ممكن تغيّر نوع التوصيل قبل ما تبعت';

  @override
  String get vehicleChangeMessage => 'بس لازم ترفع مستندات النوع الجديد';

  @override
  String get locationForCustomerTitle => 'خلّي العميل يشوف مكانك';

  @override
  String get locationForCustomerMessage =>
      'العميل بيتابعك على الخريطة لحد ما الطلب يوصل، وبنوقف نبعتله مكانك أول ما الطلب يخلص. والإدارة بتشوف مكانك طول ما أنت أونلاين. كل ده والتطبيق مفتوح بس.';

  @override
  String get locationForOrdersTitle => 'شوف الأقرب ليك الأول';

  @override
  String get locationForOrdersMessage =>
      'محتاجين مكانك علشان نرتّب لك الطلبات من الأقرب للأبعد. والإدارة بتشوفه طول ما أنت أونلاين والتطبيق مفتوح.';

  @override
  String get openAppSettings => 'افتح إعدادات التطبيق';

  @override
  String get turnOnLocation => 'شغّل الموقع في الموبايل';

  @override
  String get allowLocation => 'اسمح بالموقع';

  @override
  String get frozenTitle => 'الحركات المتجمّدة';

  @override
  String get frozenEmpty => 'مفيش حركات متجمّدة';

  @override
  String get settlementTitle => 'تفاصيل التسوية';

  @override
  String get settledEntries => 'الحركات اللي اتحاسبت';

  @override
  String get settlementEmpty => 'مفيش حركات في التسوية دي';

  @override
  String get thisWeek => 'الأسبوع ده';

  @override
  String get thisMonth => 'الشهر ده';

  @override
  String get all => 'الكل';

  @override
  String get statement => 'كشف الحساب';

  @override
  String get statementEmpty => 'مفيش حركات في المدة دي';

  @override
  String get walletAllTime => 'إجمالي كل شغلك';

  @override
  String get earned => 'مستحقاتك';

  @override
  String get commission => 'العمولة';

  @override
  String get cashCollected => 'كاش حصّلته';

  @override
  String get earnedNote => 'مستحقاتك فيها تمن الحاجات اللي دفعته للمحلات.';

  @override
  String get walletAllTimeNote =>
      'دي أرقام من أول ما اشتغلت، ورصيدك بيتغيّر كمان بالتسويات.';

  @override
  String get newestEntries => 'آخر الحركات';

  @override
  String get walletEmptyTitle => 'مفيش حركات لسه';

  @override
  String get walletEmptyMessage => 'أول ما تخلّص طلب أو خدمة هيظهر حسابها هنا.';

  @override
  String get balanceOwedTitle => 'عليك للشركة';

  @override
  String get balanceOwedMessage => 'دي فلوس للشركة معاك، لسه ما اتسوّتش.';

  @override
  String get balanceDueTitle => 'ليك عند الشركة';

  @override
  String get balanceDueMessage => 'دي فلوس الشركة لسه هتدهالك.';

  @override
  String get balanceZeroTitle => 'حسابك خالص';

  @override
  String get balanceZeroMessage => 'مفيش فلوس عليك ولا ليك.';

  @override
  String get frozenCardTitle => 'في حركات متجمّدة';

  @override
  String get frozenCardNote => 'مش هتدخل في التسوية لحد ما الشركة تراجعها.';

  @override
  String get frozenCardAction => 'شوفها وشوف السبب';

  @override
  String get weekSettlement => 'تسوية أسبوع';

  @override
  String get balanceCorrection => 'تصحيح في الرصيد';

  @override
  String get frozen => 'متجمّد';

  @override
  String freezeReason(String reason) {
    return 'سبب التجميد: $reason';
  }

  @override
  String reasonOf(String reason) {
    return 'السبب: $reason';
  }

  @override
  String correctionAdded(String amount) {
    return 'لصالحك: اتضاف لرصيدك $amount';
  }

  @override
  String correctionTaken(String amount) {
    return 'عليك: اتخصم من رصيدك $amount';
  }

  @override
  String correctionReason(String reason) {
    return 'سبب التصحيح: $reason';
  }

  @override
  String dateRange(String start, String end) {
    return 'من $start لـ $end';
  }

  @override
  String settlementYouPaid(String amount) {
    return 'إنت دفعت للشركة $amount';
  }

  @override
  String settlementCompanyPaid(String amount) {
    return 'الشركة دفعتلك $amount';
  }

  @override
  String get settlementNothingOwed => 'مكانش في فلوس مستحقة على حد';

  @override
  String get paymentReference => 'رقم العملية';

  @override
  String get seeSettlementEntries => 'شوف حركات التسوية';

  @override
  String errorWalletDebt(String amount) {
    return 'عليك $amount للشركة. سدّدهم من المحفظة علشان تستقبل طلبات جديدة';
  }

  @override
  String get errorWalletDebtUnknown =>
      'عليك فلوس للشركة. سدّدها من المحفظة علشان تستقبل طلبات جديدة';

  @override
  String get errorAccountBusy => 'لسه عندك شغل مفتوح، خلّصه الأول وجرّب تاني';

  @override
  String get debtStopsTitle => 'الطلبات الجديدة واقفة عندك';

  @override
  String debtStopsMessage(String amount) {
    return 'عليك $amount للشركة. سدّدهم علشان تستقبل طلبات جديدة تاني. الطلبات اللي معاك كمّلها عادي.';
  }

  @override
  String get payDebt => 'سدّد المديونية';

  @override
  String debtNotice(String amount, String limit) {
    return 'عليك $amount للشركة. لو المبلغ وصل $limit، الطلبات الجديدة هتقف لحد ما تسدّد.';
  }

  @override
  String debtNoticeNoLimit(String amount) {
    return 'عليك $amount للشركة، سدّدهم علشان الطلبات الجديدة ما تقفش.';
  }

  @override
  String get bonus => 'مكافأة';

  @override
  String get walletDeposit => 'شحن المحفظة';

  @override
  String depositNoteOf(String note) {
    return 'الملاحظة: $note';
  }

  @override
  String get depositPayTo => 'ادفع على';

  @override
  String get depositHowTitle => 'المسؤول بيراجع الطلب الأول';

  @override
  String get depositHowMessage =>
      'بعد الموافقة، المبلغ بيسدّد اللي عليك الأول، والباقي بيفضل رصيد ليك للعمولات الجاية.';

  @override
  String get depositAmount => 'المبلغ اللي دفعته بالجنيه';

  @override
  String get depositAmountHint => 'مثلاً: 100';

  @override
  String get depositAmountInvalid => 'اكتب مبلغ صحيح أكبر من صفر';

  @override
  String get depositAmountTooBig => 'المبلغ ده أكبر من المسموح';

  @override
  String get depositNote => 'دفعت إزاي؟';

  @override
  String get depositNoteHint => 'مثلاً: تحويل من رقم محفظتي';

  @override
  String get depositNoteMissing => 'اكتب دفعت إزاي';

  @override
  String get depositPhoto => 'صورة إثبات الدفع';

  @override
  String get depositPhotoHint =>
      'صورة التحويل أو الإيصال، والمبلغ والتاريخ ظاهرين';

  @override
  String get depositPhotoFirst => 'ضيف صورة إثبات الدفع الأول';

  @override
  String get depositFromCamera => 'صوّر بالكاميرا';

  @override
  String get depositFromGallery => 'اختار من الصور';

  @override
  String get depositSend => 'ابعت الطلب';

  @override
  String get depositSentToast => 'طلبك وصل، والمسؤول هيراجعه';

  @override
  String get depositRequests => 'طلبات الشحن';

  @override
  String get depositRequestsEmpty => 'مفيش طلبات شحن لسه';

  @override
  String get depositPending => 'بيتراجع';

  @override
  String get depositApproved => 'اتوافق عليه';

  @override
  String get depositRejected => 'اترفض';

  @override
  String depositRejectedWhy(String reason) {
    return 'سبب الرفض: $reason';
  }

  @override
  String get errorSendDeposit => 'مقدرناش نبعت طلب الشحن، جرّب تاني';

  @override
  String get errorDepositPhotoUsed =>
      'الصورة دي مستخدمة في طلب شحن تاني. ضيف صورة إثبات الدفعة دي';

  @override
  String get errorDepositSavedBefore =>
      'ممكن تكون أول محاولة اتسجّلت ببيانات تانية. راجع طلبات الشحن تحت قبل ما تبعت تاني';

  @override
  String get errorLoadDeposits => 'مقدرناش نحمّل طلبات الشحن دلوقتي';

  @override
  String get earningsTitle => 'أرباحك';

  @override
  String get lastYear => 'آخر سنة';

  @override
  String get earningsNet => 'صافي ربحك';

  @override
  String get earningsOrders => 'طلبات خلّصتها';

  @override
  String get earningsErrands => 'خدمات خلّصتها';

  @override
  String get earningsDeliveryFees => 'التوصيل';

  @override
  String get earningsErrandsTotal => 'الخدمات';

  @override
  String get earningsBonuses => 'المكافآت';

  @override
  String get earningsCommission => 'عمولة التطبيق (بتتخصم)';

  @override
  String get earningsNote => 'من غير تمن الحاجات اللي دفعته للمحلات.';

  @override
  String get earningsJobs => 'الشغل اللي خلّصته';

  @override
  String get earningsJobsEmpty => 'مفيش شغل خلص في المدة دي';

  @override
  String get missingConfigTitle => 'النسخة دي ناقصها إعدادات Firebase';

  @override
  String get missingConfigMessage =>
      'مش هينفع تسجّل دخولك منها. نزّل نسخة تانية أو كلّم اللي بعتهالك.';

  @override
  String priceInPounds(String amount) {
    return '$amount ج.م';
  }

  @override
  String timeMorning(String time) {
    return '$time ص';
  }

  @override
  String timeEvening(String time) {
    return '$time م';
  }

  @override
  String dayAndTime(String day, String time) {
    return '$day $time';
  }

  @override
  String uploadingPhoto(String percent) {
    return 'بنرفع الصورة... $percent';
  }

  @override
  String frozenOwed(String amount) {
    return 'من رصيدك $amount عليك متجمّدين.';
  }

  @override
  String frozenDue(String amount) {
    return 'من رصيدك $amount ليك متجمّدين.';
  }

  @override
  String get signupSideFront => 'الوش';

  @override
  String get signupSideBack => 'الضهر';

  @override
  String signupStep(int number, int count) {
    return 'خطوة $number من $count';
  }

  @override
  String signupStepOfSide(int number, int count, String side) {
    return 'خطوة $number من $count · $side';
  }

  @override
  String get filterOrders => 'الطلبات';

  @override
  String get online => 'أونلاين';

  @override
  String get offline => 'أوفلاين';

  @override
  String get onlineHint =>
      'بتستقبل الطلبات والخدمات الجديدة، والإدارة بتشوف مكانك طول ما أنت أونلاين والتطبيق مفتوح';

  @override
  String get offlineHint => 'مش هيجيلك طلبات جديدة، وطلباتك الشغالة مكملة عادي';

  @override
  String get offlineTitle => 'أنت أوفلاين دلوقتي';

  @override
  String get offlineMessage =>
      'ارجع أونلاين عشان تشوف الطلبات والخدمات الجديدة';

  @override
  String get goOnline => 'ارجع أونلاين';

  @override
  String get newOrderTitle => 'طلب جديد متاح';

  @override
  String get errorSaveChoice => 'مقدرناش نحفظ اختيارك، جرّب تاني';

  @override
  String get language => 'اللغة';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get support => 'الدعم';

  @override
  String get talkToSupport => 'كلّم الدعم';

  @override
  String get supportContacts => 'بيانات التواصل';

  @override
  String get gebhaTeam => 'فريق جبها';

  @override
  String get supportEmptyTitle => 'أهلًا بيك! نقدر نساعدك في إيه؟';

  @override
  String get supportEmptyMessage =>
      'اكتب سؤالك أو مشكلتك، وفريق جبها هيرد عليك هنا.';

  @override
  String get supportClosedNote => 'المحادثة دي خلصت، فبقت للقراءة بس';

  @override
  String get newSupportChat => 'ابدأ محادثة جديدة';

  @override
  String get supportHint =>
      'لو في مشكلة كلّمنا. بيانات التواصل في موقعنا، اضغط على أي سطر علشان تنسخه.';

  @override
  String get supportPhone => 'رقم الدعم';

  @override
  String get supportEmail => 'إيميل الدعم';

  @override
  String get supportWebsite => 'موقع جبها';

  @override
  String get copied => 'اتنسخ';

  @override
  String nextToPlace(String place) {
    return 'جنب $place';
  }

  @override
  String get routeTitle => 'خط سيرك';

  @override
  String get refreshRoute => 'رتّب المحلات من مكاني دلوقتي';

  @override
  String get routeRefreshed => 'رتبنالك أقصر طريق من مكانك دلوقتي';

  @override
  String get routeRefreshedNoPlace =>
      'مش عارفين مكانك دلوقتي، فرتبنا المحلات لحد العميل بس';

  @override
  String get routeLineNote => 'الخط بيوضح الترتيب بس، مش الشوارع';

  @override
  String routeTotal(String distance) {
    return 'الطريق كله حوالي $distance';
  }

  @override
  String stopFromYou(String distance) {
    return 'حوالي $distance من مكانك';
  }

  @override
  String stopFromLast(String distance) {
    return 'حوالي $distance من اللي قبله';
  }

  @override
  String shopOrdinal(String number) {
    String _temp0 = intl.Intl.selectLogic(number, {
      '1': 'أول محل',
      '2': 'تاني محل',
      '3': 'تالت محل',
      '4': 'رابع محل',
      '5': 'خامس محل',
      '6': 'سادس محل',
      '7': 'سابع محل',
      'other': 'محل رقم $number',
    });
    return '$_temp0';
  }

  @override
  String get customerHome => 'بيت العميل';

  @override
  String get nextStop => 'المحطة الجاية';

  @override
  String get stopVisited => 'خلصته';

  @override
  String get markStop => 'خلصت المحل ده';

  @override
  String get unmarkStop => 'لسه مخلصتوش';

  @override
  String get stopWithoutPlace => 'مكانه مش متحدد على الخريطة، امشي بالعنوان';

  @override
  String get directions => 'اتجاهات';

  @override
  String get openWholeRoute => 'افتح المسار كله';

  @override
  String get openNextStop => 'افتح طريق المحطة الجاية';

  @override
  String get zoomIn => 'قرّب الخريطة';

  @override
  String get zoomOut => 'بعّد الخريطة';

  @override
  String get showWholeRoute => 'اعرض المسار كله';

  @override
  String get yourPlace => 'مكانك';

  @override
  String get shopCount => 'عدد المحلات';

  @override
  String get shopsDistance => 'المشوار على المحلات';

  @override
  String get addProfilePhoto => 'ضيف صورتك';

  @override
  String get changeProfilePhoto => 'غيّر صورتك';

  @override
  String get removeProfilePhoto => 'شيل الصورة';

  @override
  String get profilePhotoCamera => 'صوّر بالكاميرا';

  @override
  String get profilePhotoGallery => 'اختار من الصور';

  @override
  String get editProfile => 'تعديل بياناتي';

  @override
  String get reviewedDetailsNote =>
      'الاسم والرقم اتراجعوا مع مستنداتك. لو فيهم غلط كلّم الدعم.';

  @override
  String get yourPhoto => 'صورتك';

  @override
  String get savingPhoto => 'بنحفظ صورتك';

  @override
  String get errorSavePhoto => 'مقدرناش نحفظ صورتك، جرّب تاني';

  @override
  String get errorRemovePhoto => 'مقدرناش نشيل صورتك، جرّب تاني';

  @override
  String get errorOpenGallery =>
      'مقدرناش نفتح الصور، اتأكد إنك سمحت للتطبيق بيها';

  @override
  String get fleetSessionEnded =>
      'دخولك على الموبايل ده انتهى. لو ورديتك لسه شغالة، اطلب كود جديد من الإدارة';

  @override
  String get fleetDrivers => 'مناديب جبها';

  @override
  String get shiftCode => 'كود الوردية';

  @override
  String get shiftCodeHint =>
      'اكتب الكود اللي خدته من الإدارة عشان تبدأ ورديتك';

  @override
  String get shiftCodeEnter => 'ادخل الوردية';

  @override
  String get shiftCodeOnceTitle => 'الكود بيشتغل مرة واحدة';

  @override
  String get shiftCodeOnceMessage =>
      'ومدته قصيرة. لو انتهى أو مش شغال، اطلب كود جديد من الإدارة';

  @override
  String get errorShiftCode =>
      'الكود مش شغال، راجعه أو اطلب كود جديد من الإدارة';

  @override
  String errorShiftCodeTriesLeft(int left) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: 'الكود مش شغال، راجعه. فاضل لك $left محاولة',
      few: 'الكود مش شغال، راجعه. فاضل لك $left محاولات',
      two: 'الكود مش شغال، راجعه. فاضل لك محاولتين',
      one: 'الكود مش شغال، راجعه. فاضل لك محاولة واحدة',
      zero: 'الكود مش شغال، والمحاولات خلصت. اطلب كود جديد من الإدارة',
    );
    return '$_temp0';
  }

  @override
  String get errorShiftCodeLocked =>
      'كتبت أكواد غلط كتير، استنى شوية وجرّب تاني';

  @override
  String errorShiftCodeLockedUntil(String time) {
    return 'كتبت أكواد غلط كتير، جرّب تاني الساعة $time';
  }

  @override
  String get errorFleetOff => 'خدمة مناديب جبها مقفولة دلوقتي، كلّم الإدارة';

  @override
  String get errorOpenOrder =>
      'معاك طلب لسه مفتوح، خلّصه الأول وبعدين سلّم المركبة';

  @override
  String get errorShiftChanged => 'حالة الوردية اتغيّرت، راجع آخر حالة';

  @override
  String get errorShiftPhotoMissing => 'فيه صورة ناقصة، صوّرها وابعت تاني';

  @override
  String get errorPhotosUnavailable => 'رفع الصور مش متاح دلوقتي، كلّم الإدارة';

  @override
  String errorOdometerLow(String km) {
    return 'قراءة العداد أقل من آخر قراءة ($km)، راجعها';
  }

  @override
  String errorOdometerJump(String km) {
    return 'قراءة العداد بعيدة عن آخر قراءة ($km)، راجعها وأكدها';
  }

  @override
  String get errorOdometerWrong => 'راجع قراءة العداد';

  @override
  String get myShift => 'ورديتي';

  @override
  String get shiftSettings => 'الإعدادات';

  @override
  String get shiftAwaitingPickup => 'مستنيين تستلم المركبة';

  @override
  String get shiftActive => 'ورديتك شغالة';

  @override
  String get shiftReturning => 'بتسلّم المركبة';

  @override
  String get shiftSettling => 'ورديتك بتتراجع';

  @override
  String get shiftClosed =>
      'الإدارة قفلت ورديتك. لورديتك الجاية هتاخد كود جديد';

  @override
  String get shiftCancelled =>
      'الوردية دي اتلغت. كلّم الإدارة لو محتاج كود جديد';

  @override
  String get shiftNextPickup =>
      'الخطوة الجاية: تصوّر العداد والبنزين والمركبة من كل ناحية، وتأكد الاستلام';

  @override
  String get shiftNextWork =>
      'لما تخلّص شغلك، افتح الإعدادات واضغط «تسليم المركبة»';

  @override
  String get shiftNextReturn =>
      'الخطوة الجاية: تركن المركبة، وتصوّرها هي والعداد والبنزين، وتأكد التسليم';

  @override
  String get shiftNextReview =>
      'سلّمت المركبة، والإدارة بتراجعها. هتخرج لوحدك لما الوردية تتقفل';

  @override
  String get shiftStepPickup => 'استلام المركبة';

  @override
  String get shiftStepWork => 'الشغل';

  @override
  String get shiftStepReturn => 'تسليم المركبة';

  @override
  String get shiftStepReview => 'مراجعة الإدارة';

  @override
  String get shiftStepDone => 'خلص';

  @override
  String get shiftStepNow => 'دلوقتي';

  @override
  String get shiftStepLater => 'بعدين';

  @override
  String get shiftVehicle => 'المركبة';

  @override
  String get shiftVehicleType => 'النوع';

  @override
  String get shiftVehicleModel => 'الموديل';

  @override
  String get shiftLastKm => 'آخر قراءة للعداد';

  @override
  String get shiftStartKm => 'العداد عند الاستلام';

  @override
  String get shiftDriver => 'بياناتك';

  @override
  String get shiftDriverName => 'الاسم';

  @override
  String get shiftLicenseUntil => 'رخصتك سارية لحد';

  @override
  String get shiftStartedAt => 'بدأت الوردية';

  @override
  String get returnVehicle => 'تسليم المركبة';

  @override
  String get returnHint => 'لما تخلّص طلباتك كلها، ابدأ التسليم من هنا';

  @override
  String get returnBeforePickup => 'هتقدر تسلّم المركبة بعد ما تأكد استلامها';

  @override
  String get returnStartedHint => 'بدأت التسليم. لو هتكمّل شغل، ارجع للوردية';

  @override
  String get returnCancel => 'ارجع للوردية';

  @override
  String get shiftNoSignOut => 'هتفضل داخل لحد ما الإدارة تقفل الوردية';

  @override
  String get errorSaveShiftWork =>
      'مقدرناش نحفظ الصور على الموبايل، اتأكد إن فيه مساحة وجرّب تاني';

  @override
  String get errorShiftWorkWaiting => 'فيه صور لسه بتتبعت، استنى لما توصل';

  @override
  String get shiftWorkWaitingTitle => 'صورك محفوظة على الموبايل';

  @override
  String get shiftWorkWaitingMessage =>
      'هنفضل نبعتها لوحدنا لحد ما توصل. متمسحش التطبيق';

  @override
  String get shiftWorkRefusedTitle => 'اللي بعته محتاج يتراجع';

  @override
  String get vehiclePhotosPickup => 'صوّر المركبة واستلمها';

  @override
  String get vehiclePhotosReturn => 'صوّر المركبة وسلّمها';

  @override
  String get vehicleConfirmPickup => 'أكد الاستلام';

  @override
  String get vehicleConfirmReturn => 'أكد التسليم';

  @override
  String vehicleFormStep(int number, int count, String page) {
    return 'خطوة $number من $count: $page';
  }

  @override
  String get vehicleOdometer => 'العداد';

  @override
  String get vehicleFuel => 'البنزين';

  @override
  String get vehicleSides => 'المركبة من كل ناحية';

  @override
  String get vehicleReview => 'مراجعة';

  @override
  String get vehicleReviewHint =>
      'راجع الصور والأرقام. لو فيه حاجة غلط، دوس عليها وعدّلها';

  @override
  String get vehiclePhotoOdometer => 'صورة العداد';

  @override
  String get vehiclePhotoOdometerHint => 'قرّب لحد ما الأرقام تبان كلها';

  @override
  String get vehiclePhotoFuel => 'صورة مؤشر البنزين';

  @override
  String get vehiclePhotoFuelHint => 'شغّل الكونتاكت عشان المؤشر يبان';

  @override
  String get vehiclePhotoFront => 'صورة المركبة من قدام';

  @override
  String get vehiclePhotoBack => 'صورة المركبة من ورا';

  @override
  String get vehiclePhotoLeft => 'صورة الناحية الشمال';

  @override
  String get vehiclePhotoRight => 'صورة الناحية اليمين';

  @override
  String get vehiclePhotoSideHint => 'خلّي الناحية كلها تبان في الصورة';

  @override
  String get vehiclePhotoPlace => 'صورة المركبة في مكانها';

  @override
  String get vehiclePhotoPlaceHint => 'اركن المركبة، وبيّن المكان حواليها';

  @override
  String get vehicleOdometerReading => 'قراءة العداد بالكيلومتر';

  @override
  String get vehicleOdometerHint => 'اكتب الرقم زي ما هو على العداد';

  @override
  String get vehicleOdometerNeeded => 'اكتب قراءة العداد الأول';

  @override
  String vehicleLastReading(String km) {
    return 'آخر قراءة: $km';
  }

  @override
  String get vehicleReadingIsRight => 'القراءة صح، ابعت';

  @override
  String get vehicleFuelQuestion => 'البنزين قد إيه؟';

  @override
  String get vehicleFuelNeeded => 'اختار مستوى البنزين الأول';

  @override
  String get fuelEmpty => 'فاضي';

  @override
  String get fuelQuarter => 'ربع';

  @override
  String get fuelHalf => 'نص';

  @override
  String get fuelThreeQuarters => '3 ترباع';

  @override
  String get fuelFull => 'مليان';

  @override
  String get vehicleFormSaved => 'اتحفظت على الموبايل، وبنبعتها دلوقتي';

  @override
  String get locationForPhotosTitle => 'بيّن الصور اتاخدت فين';

  @override
  String get locationForPhotosMessage =>
      'لو سمحت بالموقع، مكانك هيتسجل مع كل صورة تاخدها هنا. وتقدر تصوّر من غيره';

  @override
  String get returnContinue => 'كمّل التسليم';

  @override
  String shiftWorkProgress(int sent, int total) {
    return 'اتبعت $sent من $total صور';
  }

  @override
  String get shiftWorkSendNow => 'ابعت دلوقتي';

  @override
  String get shiftWorkCorrect => 'راجعها وابعت تاني';

  @override
  String get vehiclePlace => 'مكان المركبة';

  @override
  String get addShopBill => 'إضافة حساب';

  @override
  String get payShop => 'ادفع للمحل';

  @override
  String get costNotKnown => 'مش معروف';

  @override
  String enterBillOf(String shop) {
    return 'صوّر فاتورة $shop';
  }

  @override
  String get billPartialTitle => 'لسه فيه محل من غير فاتورة';

  @override
  String get billPartialMessage =>
      'صوّر فاتورة كل محل تمنه مش معروف واكتب سعرها، علشان الإجمالي يطلع للعميل وتقدر تتحرك.';

  @override
  String get billPartialToast => 'الفاتورة اتحفظت، فاضل باقي المحلات';

  @override
  String get errorShiftMoney => 'مش قادرين نجيب حساب الوردية، جرّب تاني';

  @override
  String get errorRefuseOrder => 'مش قادرين نرجّع الطلب، جرّب تاني';

  @override
  String get errorExpensePending => 'في مصروف لسه الإدارة ماراجعتهوش';

  @override
  String get errorDepositPending => 'في كاش سلّمته ولسه ماتأكدش';

  @override
  String get errorAmountChanged => 'الأرقام اتغيرت، راجعها وأكد تاني';

  @override
  String get fleetOrders => 'طلبات الوردية';

  @override
  String get fleetNoOpenOrder => 'مفيش طلب معاك دلوقتي. الطلب هييجي لوحده.';

  @override
  String fleetDeliveredCount(int count) {
    return 'سلّمت في الوردية دي: $count';
  }

  @override
  String get refuseOrder => 'ارفض الطلب';

  @override
  String get refuseOrderReason => 'سبب الرفض';

  @override
  String get refuseOrderReasonHint => 'مثلًا: المركبة فيها مشكلة';

  @override
  String get orderRefusedToast => 'رجّعنا الطلب للإدارة';

  @override
  String get writeReason => 'اكتب السبب';

  @override
  String get fleetCodeLockedMessage =>
      'المحاولات خلصت. كلّم الإدارة وهما هيراجعوا الطلب ويأكّدوا التسليم. ماتمشيش من غير ما تتفق معاهم.';

  @override
  String get moneyTitle => 'الكاش والمصاريف';

  @override
  String get moneyCard => 'حساب الوردية';

  @override
  String get moneyExpectedCash => 'الكاش اللي المفروض معاك';

  @override
  String get moneyCashLimit => 'أقصى كاش معاك';

  @override
  String get cashNearTitle => 'قربت من حد الكاش';

  @override
  String get cashNearMessage => 'سلّم كاش للإدارة قبل ما توصل للحد.';

  @override
  String get cashFullTitle => 'وصلت حد الكاش';

  @override
  String get cashFullMessage =>
      'مش هييجيلك طلبات كاش لحد ما تسلّم كاش والإدارة تأكده.';

  @override
  String get moneyOpeningFloat => 'العهدة أول الوردية';

  @override
  String get moneyFares => 'أجرة التوصيل';

  @override
  String get moneyWalletFares => 'أجرة مدفوعة من المحفظة';

  @override
  String get moneyFees => 'رسوم';

  @override
  String get moneyDiscounts => 'خصومات للعملاء';

  @override
  String get moneyGoodsCollected => 'تمن مشتريات حصّلته';

  @override
  String get moneyGoodsPaid => 'تمن مشتريات دفعته';

  @override
  String get moneyFuel => 'بنزين معتمد';

  @override
  String get moneyOtherExpenses => 'مصاريف تانية معتمدة';

  @override
  String get moneyDeposited => 'كاش سلّمته';

  @override
  String get moneyShare => 'نسبتك';

  @override
  String get moneyYouPay => 'هتسلّم للإدارة';

  @override
  String get moneyYouGet => 'ليك عند الإدارة';

  @override
  String moneyPending(int expenses, int deposits) {
    return 'مستني مراجعة الإدارة: $expenses مصاريف، $deposits تسليم كاش';
  }

  @override
  String get confirmAccounts => 'أأكد الأرقام دي';

  @override
  String get confirmedAccounts => 'أكدت الحساب. الإدارة هتقفل الوردية.';

  @override
  String get addExpense => 'سجّل مصروف';

  @override
  String get askApproval => 'اطلب موافقة على مصروف';

  @override
  String get handCash => 'سلّم كاش';

  @override
  String get expensesSection => 'المصاريف';

  @override
  String get approvalsSection => 'طلبات الموافقة';

  @override
  String get depositsSection => 'الكاش المسلّم';

  @override
  String get nothingYet => 'مفيش حاجة لسه';

  @override
  String get recordPending => 'مستني المراجعة';

  @override
  String get recordApproved => 'اتقبل';

  @override
  String get recordRejected => 'اترفض';

  @override
  String get recordCancelled => 'اتلغى';

  @override
  String get recordUsed => 'اتصرف';

  @override
  String get cashDeposit => 'تسليم كاش';

  @override
  String get expenseFuel => 'بنزين';

  @override
  String get expenseMaintenance => 'صيانة';

  @override
  String get expenseTyres => 'كاوتش';

  @override
  String get expenseWash => 'غسيل';

  @override
  String get expenseOther => 'مصروف تاني';

  @override
  String get expenseType => 'نوع المصروف';

  @override
  String get amountInPounds => 'المبلغ بالجنيه';

  @override
  String get amountHint => 'مثلًا 150';

  @override
  String get writeAmount => 'اكتب مبلغ صح';

  @override
  String get litres => 'عدد اللترات';

  @override
  String get litresHint => 'مثلًا 5.5';

  @override
  String get writeLitres => 'اكتب عدد اللترات';

  @override
  String get expenseNote => 'ملاحظة';

  @override
  String get expenseNoteHint => 'اختياري';

  @override
  String get photoBefore => 'العداد قبل التموين';

  @override
  String get photoPump => 'عداد الماكينة';

  @override
  String get photoAfter => 'العداد بعد التموين';

  @override
  String get photoReceipt => 'الإيصال';

  @override
  String get photoExpenseHint => 'صوّرها بالكاميرا وتكون واضحة';

  @override
  String get noBeforeReason => 'ماصورتش قبل التموين ليه؟';

  @override
  String get noBeforeReasonHint => 'اكتبه لو مفيش صورة قبل التموين';

  @override
  String get expensePhotosMissing => 'صوّر كل الصور المطلوبة';

  @override
  String get sendExpense => 'ابعت المصروف';

  @override
  String get expenseSaved => 'حفظنا المصروف، وهيتبعت للإدارة';

  @override
  String get expenseApprovalUsed => 'هيتسجل على موافقة الإدارة';

  @override
  String get approvalNote => 'هتصرف في إيه؟';

  @override
  String get approvalNoteHint => 'مثلًا: تغيير كاوتش ورا';

  @override
  String get sendRequest => 'ابعت الطلب';

  @override
  String get requestSaved => 'حفظنا الطلب، وهيتبعت للإدارة';

  @override
  String get depositHint => 'اكتب المبلغ اللي هتسلّمه للإدارة';

  @override
  String get taskWaiting => 'مستني يتبعت';

  @override
  String get taskRefused => 'الإدارة ماستلمتهوش';

  @override
  String get taskRemove => 'امسحه';

  @override
  String get taskConfirmReading => 'القراءة صح، ابعتها';

  @override
  String get taskApprovalNeeded =>
      'المبلغ محتاج موافقة قبل ما تدفعه. اطلب موافقة وبعدين سجّله تاني.';

  @override
  String taskApprovalAbove(String amount) {
    return 'أي مصروف فوق $amount محتاج موافقة قبلها. اطلب موافقة وسجّله تاني.';
  }

  @override
  String get taskPhotoMissing => 'صورة ناقصة، سجّله تاني';

  @override
  String get taskShiftChanged => 'الوردية اتغيرت قبل ما يوصل';

  @override
  String get taskInvalid => 'البيانات مش مقبولة، سجّله تاني';

  @override
  String get emergency => 'طوارئ';

  @override
  String get emergencyReport => 'بلّغ عن طوارئ';

  @override
  String get emergencyIntro =>
      'هنبعت مكانك للإدارة على طول، ومش هييجيلك طلبات جديدة.';

  @override
  String get emergencyAccident => 'حادثة';

  @override
  String get emergencyBreakdown => 'عطل';

  @override
  String get emergencyTheft => 'سرقة';

  @override
  String get emergencyNote => 'إيه اللي حصل؟';

  @override
  String get emergencySend => 'ابعت البلاغ';

  @override
  String get emergencySaved => 'حفظنا البلاغ، وهيتبعت حالًا';

  @override
  String get emergencyOpenTitle => 'بلاغك وصل للإدارة';

  @override
  String get emergencyOpenMessage =>
      'مش هييجيلك طلبات جديدة لحد ما الإدارة تقفل البلاغ.';

  @override
  String get emergencyWaitingTitle => 'البلاغ لسه ماوصلش';

  @override
  String get emergencyWaitingMessage =>
      'هنبعته أول ما النت يرجع. لو الأمر عاجل، اتصل بالإدارة.';

  @override
  String get statementsTitle => 'كشف حسابك';

  @override
  String get monthStatements => 'الكشف الشهري';

  @override
  String get closedShifts => 'الورديات المقفولة';

  @override
  String get monthSalary => 'المرتب';

  @override
  String get monthBonus => 'المكافأة';

  @override
  String get monthCarried => 'فرق مرحّل';

  @override
  String get monthTotal => 'الإجمالي';

  @override
  String get monthSharesPaid => 'نِسب خدتها في الورديات';

  @override
  String get monthShiftCount => 'عدد الورديات';

  @override
  String get monthPaid => 'اتدفع';

  @override
  String get monthDraft => 'لسه بيتراجع';

  @override
  String get correction => 'تصحيح';

  @override
  String get sharePaid => 'النسبة اللي خدتها';

  @override
  String get cashReceived => 'الكاش اللي سلّمته';

  @override
  String get errorScores => 'مش قادرين نجيب تقييمك، جرّب تاني';

  @override
  String get scoresTitle => 'تقييمك ومكافأتك';

  @override
  String get scoreTotal => 'التقييم';

  @override
  String get scorePunctuality => 'الالتزام بالمواعيد';

  @override
  String get scoreRating => 'تقييم العملاء';

  @override
  String get scoreSpeed => 'سرعة التوصيل';

  @override
  String get scoreAcceptance => 'قبول الطلبات';

  @override
  String get scoreOrders => 'طلبات سلّمتها';

  @override
  String get scoreNotMeasured => 'مش محسوب';

  @override
  String get scoreBonusPending => 'لسه بتتراجع';
}
