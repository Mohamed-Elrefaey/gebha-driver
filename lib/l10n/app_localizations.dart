import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @errorNoInternet.
  ///
  /// In ar, this message translates to:
  /// **'مفيش اتصال بالإنترنت، اتأكد وجرّب تاني'**
  String get errorNoInternet;

  /// No description provided for @errorTimeout.
  ///
  /// In ar, this message translates to:
  /// **'السيرفر اتأخر في الرد، اتأكد من الإنترنت وجرّب تاني'**
  String get errorTimeout;

  /// No description provided for @errorUnauthorized.
  ///
  /// In ar, this message translates to:
  /// **'مش مسموح لك بالعملية دي، سجّل دخولك تاني'**
  String get errorUnauthorized;

  /// No description provided for @errorBadData.
  ///
  /// In ar, this message translates to:
  /// **'فيه مشكلة في البيانات، جرّب تاني'**
  String get errorBadData;

  /// No description provided for @errorServer.
  ///
  /// In ar, this message translates to:
  /// **'حصلت مشكلة عندنا، جرّب تاني'**
  String get errorServer;

  /// No description provided for @errorServiceUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'الخدمة مش متاحة دلوقتي، اتأكد من الإنترنت وجرّب كمان شوية'**
  String get errorServiceUnavailable;

  /// No description provided for @errorTooManyRequests.
  ///
  /// In ar, this message translates to:
  /// **'طلبت كتير ورا بعض، استنى شوية وجرّب تاني'**
  String get errorTooManyRequests;

  /// No description provided for @errorOrderChanged.
  ///
  /// In ar, this message translates to:
  /// **'العميل لسه معدّل الطلب ده، راجعه واقبله تاني'**
  String get errorOrderChanged;

  /// No description provided for @errorOrderTaken.
  ///
  /// In ar, this message translates to:
  /// **'سواق تاني سبقك وقبل الطلب ده، شوف طلب غيره'**
  String get errorOrderTaken;

  /// No description provided for @errorBillPending.
  ///
  /// In ar, this message translates to:
  /// **'اكتب الحساب الأول، ولو محتاج موافقة استنى رد العميل'**
  String get errorBillPending;

  /// No description provided for @errorBillObjected.
  ///
  /// In ar, this message translates to:
  /// **'العميل اعترض على الفاتورة دي، عدّل المبلغ أو صوّر الفاتورة تاني'**
  String get errorBillObjected;

  /// No description provided for @errorPhotoMissing.
  ///
  /// In ar, this message translates to:
  /// **'لازم صورة الفاتورة قبل التسليم، صوّرها من شاشة «عدّل الحساب»'**
  String get errorPhotoMissing;

  /// No description provided for @errorApplicationIncomplete.
  ///
  /// In ar, this message translates to:
  /// **'طلبك ناقص، كمّل البيانات والصور وابعته تاني'**
  String get errorApplicationIncomplete;

  /// No description provided for @errorChangePending.
  ///
  /// In ar, this message translates to:
  /// **'استنى رد العميل على البديل، أو اسحب الاقتراح'**
  String get errorChangePending;

  /// No description provided for @errorChangeReplaced.
  ///
  /// In ar, this message translates to:
  /// **'الاقتراح ده اتغيّر، راجع آخر حاجة في الطلب'**
  String get errorChangeReplaced;

  /// No description provided for @errorCodeLocked.
  ///
  /// In ar, this message translates to:
  /// **'الكود اتقفل بعد محاولات كتير، كلّم الدعم'**
  String get errorCodeLocked;

  /// No description provided for @errorErrandChanged.
  ///
  /// In ar, this message translates to:
  /// **'العميل عدّل الطلب، اقرا التفاصيل الجديدة وابعت عرضك تاني'**
  String get errorErrandChanged;

  /// No description provided for @errorErrandLocked.
  ///
  /// In ar, this message translates to:
  /// **'الطلب ده اتقفل على التغيير، راجع آخر حالة'**
  String get errorErrandLocked;

  /// No description provided for @errorOfferClosed.
  ///
  /// In ar, this message translates to:
  /// **'العرض ده اتقفل ومبقاش متاح'**
  String get errorOfferClosed;

  /// No description provided for @errorWrongStatus.
  ///
  /// In ar, this message translates to:
  /// **'حالة الطلب اتغيّرت، راجع آخر حالة'**
  String get errorWrongStatus;

  /// No description provided for @errorInvalidInput.
  ///
  /// In ar, this message translates to:
  /// **'فيه بيانات مش صحيحة، راجعها وجرّب تاني'**
  String get errorInvalidInput;

  /// No description provided for @errorNotAllowed.
  ///
  /// In ar, this message translates to:
  /// **'مش مسموح لك بالعملية دي'**
  String get errorNotAllowed;

  /// No description provided for @errorWrongCodeLast.
  ///
  /// In ar, this message translates to:
  /// **'الكود مش صحيح، والمحاولات خلصت. كلّم الدعم'**
  String get errorWrongCodeLast;

  /// No description provided for @errorWrongCodeTriesLeft.
  ///
  /// In ar, this message translates to:
  /// **'الكود مش صحيح، فاضل لك {left} محاولات'**
  String errorWrongCodeTriesLeft(int left);

  /// No description provided for @errorWrongCode.
  ///
  /// In ar, this message translates to:
  /// **'الكود مش صحيح'**
  String get errorWrongCode;

  /// No description provided for @errorLoadData.
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نحمّل بياناتك، جرّب تاني'**
  String get errorLoadData;

  /// No description provided for @pageNotReady.
  ///
  /// In ar, this message translates to:
  /// **'الصفحة دي لسه مش جاهزة'**
  String get pageNotReady;

  /// No description provided for @sessionExpired.
  ///
  /// In ar, this message translates to:
  /// **'جلستك انتهت، سجّل دخولك تاني'**
  String get sessionExpired;

  /// No description provided for @accountDisabled.
  ///
  /// In ar, this message translates to:
  /// **'الحساب ده موقوف'**
  String get accountDisabled;

  /// No description provided for @appUpdateReady.
  ///
  /// In ar, this message translates to:
  /// **'فيه تحديث جديد جاهز، وهيشتغل لما تقفل التطبيق وتفتحه تاني'**
  String get appUpdateReady;

  /// No description provided for @errorSignOut.
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نسجّل خروجك، جرّب تاني'**
  String get errorSignOut;

  /// No description provided for @loadingMessage.
  ///
  /// In ar, this message translates to:
  /// **'جاري التحميل...'**
  String get loadingMessage;

  /// No description provided for @phoneInvalid.
  ///
  /// In ar, this message translates to:
  /// **'رقم الموبايل مش صحيح'**
  String get phoneInvalid;

  /// No description provided for @phoneRequired.
  ///
  /// In ar, this message translates to:
  /// **'اكتب رقم موبيلك'**
  String get phoneRequired;

  /// No description provided for @phoneWrongPrefix.
  ///
  /// In ar, this message translates to:
  /// **'الرقم لازم يبدأ بـ 010 أو 011 أو 012 أو 015'**
  String get phoneWrongPrefix;

  /// No description provided for @phoneTooLong.
  ///
  /// In ar, this message translates to:
  /// **'رقم الموبايل مينفعش يزيد عن {length} رقم'**
  String phoneTooLong(int length);

  /// No description provided for @today.
  ///
  /// In ar, this message translates to:
  /// **'النهاردة'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In ar, this message translates to:
  /// **'بكرة'**
  String get tomorrow;

  /// No description provided for @yesterday.
  ///
  /// In ar, this message translates to:
  /// **'امبارح'**
  String get yesterday;

  /// No description provided for @distanceInMeters.
  ///
  /// In ar, this message translates to:
  /// **'{distance} متر'**
  String distanceInMeters(String distance);

  /// No description provided for @distanceInKilometers.
  ///
  /// In ar, this message translates to:
  /// **'{distance} كم'**
  String distanceInKilometers(String distance);

  /// No description provided for @buttonLoading.
  ///
  /// In ar, this message translates to:
  /// **'{title}، جاري التحميل'**
  String buttonLoading(String title);

  /// No description provided for @close.
  ///
  /// In ar, this message translates to:
  /// **'اقفل'**
  String get close;

  /// No description provided for @tryAgain.
  ///
  /// In ar, this message translates to:
  /// **'جرّب تاني'**
  String get tryAgain;

  /// No description provided for @back.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get back;

  /// No description provided for @loading.
  ///
  /// In ar, this message translates to:
  /// **'جاري التحميل'**
  String get loading;

  /// No description provided for @somethingWentWrong.
  ///
  /// In ar, this message translates to:
  /// **'حصلت مشكلة'**
  String get somethingWentWrong;

  /// No description provided for @applicationDraftTitle.
  ///
  /// In ar, this message translates to:
  /// **'كمّل بياناتك ومستنداتك'**
  String get applicationDraftTitle;

  /// No description provided for @applicationDraftMessage.
  ///
  /// In ar, this message translates to:
  /// **'لما تبعتها هنراجعها ونفعّل حسابك ككابتن.'**
  String get applicationDraftMessage;

  /// No description provided for @applicationDraftAction.
  ///
  /// In ar, this message translates to:
  /// **'كمّل التسجيل'**
  String get applicationDraftAction;

  /// No description provided for @documentIdFront.
  ///
  /// In ar, this message translates to:
  /// **'وش البطاقة'**
  String get documentIdFront;

  /// No description provided for @documentIdBack.
  ///
  /// In ar, this message translates to:
  /// **'ضهر البطاقة'**
  String get documentIdBack;

  /// No description provided for @documentSelfie.
  ///
  /// In ar, this message translates to:
  /// **'صورة شخصية'**
  String get documentSelfie;

  /// No description provided for @documentLicense.
  ///
  /// In ar, this message translates to:
  /// **'الرخصة'**
  String get documentLicense;

  /// No description provided for @documentVehiclePhoto.
  ///
  /// In ar, this message translates to:
  /// **'صورة المركبة'**
  String get documentVehiclePhoto;

  /// No description provided for @yourDocuments.
  ///
  /// In ar, this message translates to:
  /// **'مستنداتك'**
  String get yourDocuments;

  /// No description provided for @accountNotApprovedYet.
  ///
  /// In ar, this message translates to:
  /// **'الحساب لسه متوافقش عليه'**
  String get accountNotApprovedYet;

  /// No description provided for @applicationPendingTitle.
  ///
  /// In ar, this message translates to:
  /// **'حسابك قيد المراجعة'**
  String get applicationPendingTitle;

  /// No description provided for @applicationPendingSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'مستنداتك وصلت · هنبلغك أول ما نخلص'**
  String get applicationPendingSubtitle;

  /// No description provided for @applicationPendingStatus.
  ///
  /// In ar, this message translates to:
  /// **'قيد المراجعة'**
  String get applicationPendingStatus;

  /// No description provided for @reviewUsuallyTakes.
  ///
  /// In ar, this message translates to:
  /// **'المراجعة عادة بتاخد لحد 24 ساعة'**
  String get reviewUsuallyTakes;

  /// No description provided for @applicationSentAt.
  ///
  /// In ar, this message translates to:
  /// **'اتبعت {time}'**
  String applicationSentAt(String time);

  /// No description provided for @documentUploaded.
  ///
  /// In ar, this message translates to:
  /// **'مرفوع'**
  String get documentUploaded;

  /// No description provided for @checkAgain.
  ///
  /// In ar, this message translates to:
  /// **'اتأكد تاني'**
  String get checkAgain;

  /// No description provided for @applicationRejectedTitle.
  ///
  /// In ar, this message translates to:
  /// **'مستنداتك محتاجة تعديل'**
  String get applicationRejectedTitle;

  /// No description provided for @applicationRejectedSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'الحساب مش هيتفعل لحد ما تصلحها'**
  String get applicationRejectedSubtitle;

  /// No description provided for @rejected.
  ///
  /// In ar, this message translates to:
  /// **'مرفوض'**
  String get rejected;

  /// No description provided for @documentAccepted.
  ///
  /// In ar, this message translates to:
  /// **'مقبول'**
  String get documentAccepted;

  /// No description provided for @correctApplication.
  ///
  /// In ar, this message translates to:
  /// **'صلّح وابعت تاني'**
  String get correctApplication;

  /// No description provided for @reviewStepReceived.
  ///
  /// In ar, this message translates to:
  /// **'استلمنا مستنداتك'**
  String get reviewStepReceived;

  /// No description provided for @reviewStepDone.
  ///
  /// In ar, this message translates to:
  /// **'خلص'**
  String get reviewStepDone;

  /// No description provided for @reviewStepTeam.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة الفريق'**
  String get reviewStepTeam;

  /// No description provided for @reviewStepNow.
  ///
  /// In ar, this message translates to:
  /// **'شغال دلوقتي'**
  String get reviewStepNow;

  /// No description provided for @reviewStepActivation.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل الحساب'**
  String get reviewStepActivation;

  /// No description provided for @reviewStepLater.
  ///
  /// In ar, this message translates to:
  /// **'بعد المراجعة'**
  String get reviewStepLater;

  /// No description provided for @accountStillActivating.
  ///
  /// In ar, this message translates to:
  /// **'اتوافق على حسابك بس لسه بيتفعّل، جرّب تاني بعد شوية'**
  String get accountStillActivating;

  /// No description provided for @errorSignInToSeeAccount.
  ///
  /// In ar, this message translates to:
  /// **'سجّل دخولك تاني عشان تشوف حسابك'**
  String get errorSignInToSeeAccount;

  /// No description provided for @tabAccount.
  ///
  /// In ar, this message translates to:
  /// **'حسابي'**
  String get tabAccount;

  /// No description provided for @appearance.
  ///
  /// In ar, this message translates to:
  /// **'شكل التطبيق'**
  String get appearance;

  /// No description provided for @themeLight.
  ///
  /// In ar, this message translates to:
  /// **'فاتح'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In ar, this message translates to:
  /// **'غامق'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In ar, this message translates to:
  /// **'زي الموبايل'**
  String get themeSystem;

  /// No description provided for @tabAvailable.
  ///
  /// In ar, this message translates to:
  /// **'المتاح'**
  String get tabAvailable;

  /// No description provided for @tabErrands.
  ///
  /// In ar, this message translates to:
  /// **'الإيرند'**
  String get tabErrands;

  /// No description provided for @tabWallet.
  ///
  /// In ar, this message translates to:
  /// **'المحفظة'**
  String get tabWallet;

  /// No description provided for @appName.
  ///
  /// In ar, this message translates to:
  /// **'جبها كابتن'**
  String get appName;

  /// No description provided for @notifications.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get notifications;

  /// No description provided for @errorTryAgain.
  ///
  /// In ar, this message translates to:
  /// **'حصلت مشكلة، جرّب تاني'**
  String get errorTryAgain;

  /// No description provided for @errorSignIn.
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش ندخّلك، جرّب تاني'**
  String get errorSignIn;

  /// No description provided for @errorSendCode.
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نبعت الكود، جرّب تاني'**
  String get errorSendCode;

  /// No description provided for @errorVerifyCode.
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نأكد الكود، جرّب تاني'**
  String get errorVerifyCode;

  /// No description provided for @errorSaveData.
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نحفظ بياناتك، جرّب تاني'**
  String get errorSaveData;

  /// No description provided for @errorChangePassword.
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نغيّر الباسورد، جرّب تاني'**
  String get errorChangePassword;

  /// No description provided for @errorWrongSmsCode.
  ///
  /// In ar, this message translates to:
  /// **'الكود مش صحيح، راجعه وجرّب تاني'**
  String get errorWrongSmsCode;

  /// No description provided for @errorWrongPassword.
  ///
  /// In ar, this message translates to:
  /// **'الباسورد مش صحيح، جرّب تاني'**
  String get errorWrongPassword;

  /// No description provided for @errorCodeExpired.
  ///
  /// In ar, this message translates to:
  /// **'الكود انتهى، اطلب كود جديد'**
  String get errorCodeExpired;

  /// No description provided for @errorTooManyTries.
  ///
  /// In ar, this message translates to:
  /// **'حاولت كتير، استنى شوية وجرّب تاني'**
  String get errorTooManyTries;

  /// No description provided for @errorRecentLoginNeeded.
  ///
  /// In ar, this message translates to:
  /// **'عدّى وقت كتير، ارجع واطلب كود جديد'**
  String get errorRecentLoginNeeded;

  /// No description provided for @errorFeeOwed.
  ///
  /// In ar, this message translates to:
  /// **'فيه مبلغ قديم على الرقم ده من حساب اتحذف. تواصل مع الدعم عشان نقفله وتقدر تعمل حساب جديد'**
  String get errorFeeOwed;

  /// No description provided for @createAccountTitle.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء حساب'**
  String get createAccountTitle;

  /// No description provided for @createAccountSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'دقيقة واحدة وحسابك يبقى جاهز'**
  String get createAccountSubtitle;

  /// No description provided for @name.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get name;

  /// No description provided for @nameHint.
  ///
  /// In ar, this message translates to:
  /// **'اسمك زي ما تحب نناديك بيه'**
  String get nameHint;

  /// No description provided for @nameRequired.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسمك'**
  String get nameRequired;

  /// No description provided for @phoneNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم الموبايل'**
  String get phoneNumber;

  /// No description provided for @choosePassword.
  ///
  /// In ar, this message translates to:
  /// **'اعمل باسورد من {digits} أرقام'**
  String choosePassword(int digits);

  /// No description provided for @choosePasswordHint.
  ///
  /// In ar, this message translates to:
  /// **'هتدخل بيه المرة الجاية بدل الكود'**
  String get choosePasswordHint;

  /// No description provided for @agreeToTerms.
  ///
  /// In ar, this message translates to:
  /// **'أوافق على الشروط وسياسة الخصوصية'**
  String get agreeToTerms;

  /// No description provided for @createAccount.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء الحساب'**
  String get createAccount;

  /// No description provided for @signedOutTitle.
  ///
  /// In ar, this message translates to:
  /// **'اتسجّل خروجك'**
  String get signedOutTitle;

  /// No description provided for @welcome.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً بيك'**
  String get welcome;

  /// No description provided for @loginSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'اكتب رقم موبايلك عشان تدخل أو تعمل حساب جديد'**
  String get loginSubtitle;

  /// No description provided for @continueAction.
  ///
  /// In ar, this message translates to:
  /// **'كمّل'**
  String get continueAction;

  /// No description provided for @continueMeansAgreement.
  ///
  /// In ar, this message translates to:
  /// **'بالمتابعة إنت موافق على الشروط وسياسة الخصوصية'**
  String get continueMeansAgreement;

  /// No description provided for @welcomeBack.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً بيك تاني'**
  String get welcomeBack;

  /// No description provided for @enterPasswordOf.
  ///
  /// In ar, this message translates to:
  /// **'اكتب الباسورد بتاع رقم {phone}'**
  String enterPasswordOf(String phone);

  /// No description provided for @signIn.
  ///
  /// In ar, this message translates to:
  /// **'دخول'**
  String get signIn;

  /// No description provided for @forgotPassword.
  ///
  /// In ar, this message translates to:
  /// **'نسيت الباسورد؟'**
  String get forgotPassword;

  /// No description provided for @changeNumber.
  ///
  /// In ar, this message translates to:
  /// **'غيّر الرقم'**
  String get changeNumber;

  /// No description provided for @newPasswordTitle.
  ///
  /// In ar, this message translates to:
  /// **'باسورد جديد'**
  String get newPasswordTitle;

  /// No description provided for @newPasswordSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'اكتب باسورد جديد من {digits} أرقام، هتدخل بيه المرة الجاية'**
  String newPasswordSubtitle(int digits);

  /// No description provided for @saveAndSignIn.
  ///
  /// In ar, this message translates to:
  /// **'احفظ وادخل'**
  String get saveAndSignIn;

  /// No description provided for @termsDataTitle.
  ///
  /// In ar, this message translates to:
  /// **'بياناتك'**
  String get termsDataTitle;

  /// No description provided for @termsDataBody.
  ///
  /// In ar, this message translates to:
  /// **'بنحفظ الاسم والموبايل والعناوين وتفاصيل الطلبات. تقدر تطلب حذف حسابك من الإعدادات.'**
  String get termsDataBody;

  /// No description provided for @termsPriceTitle.
  ///
  /// In ar, this message translates to:
  /// **'السعر قبل التأكيد'**
  String get termsPriceTitle;

  /// No description provided for @termsPriceBody.
  ///
  /// In ar, this message translates to:
  /// **'السعر النهائي بيظهر قبل ما تأكد، وبيتحسب بمسافة الطريق كله، بدون رسوم انتظار.'**
  String get termsPriceBody;

  /// No description provided for @termsPaymentTitle.
  ///
  /// In ar, this message translates to:
  /// **'الدفع'**
  String get termsPaymentTitle;

  /// No description provided for @termsPaymentBody.
  ///
  /// In ar, this message translates to:
  /// **'كاش للسواق عند التسليم. خدمة «اقضي لي خدمة» بتتدفع كاش لما الخدمة تخلص.'**
  String get termsPaymentBody;

  /// No description provided for @termsCancellationTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإلغاء'**
  String get termsCancellationTitle;

  /// No description provided for @termsCancellationBody.
  ///
  /// In ar, this message translates to:
  /// **'مجاني قبل قبول السواق. بعد القبول مجاني دقيقتين، وبعدها رسم بقيمة الحد الأدنى.'**
  String get termsCancellationBody;

  /// No description provided for @termsCodeTitle.
  ///
  /// In ar, this message translates to:
  /// **'كود التسليم'**
  String get termsCodeTitle;

  /// No description provided for @termsCodeBody.
  ///
  /// In ar, this message translates to:
  /// **'الكود بيظهر عندك أنت بس، وبتسلّمه للسواق بعد ما يوصّل الطلب.'**
  String get termsCodeBody;

  /// No description provided for @termsAndPrivacy.
  ///
  /// In ar, this message translates to:
  /// **'الشروط والخصوصية'**
  String get termsAndPrivacy;

  /// No description provided for @terms.
  ///
  /// In ar, this message translates to:
  /// **'الشروط'**
  String get terms;

  /// No description provided for @privacy.
  ///
  /// In ar, this message translates to:
  /// **'الخصوصية'**
  String get privacy;

  /// No description provided for @agreeAndContinue.
  ///
  /// In ar, this message translates to:
  /// **'موافق وكمّل'**
  String get agreeAndContinue;

  /// No description provided for @newCodeSent.
  ///
  /// In ar, this message translates to:
  /// **'بعتنالك كود جديد'**
  String get newCodeSent;

  /// No description provided for @verifyPhoneTitle.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الموبايل'**
  String get verifyPhoneTitle;

  /// No description provided for @codeSentTo.
  ///
  /// In ar, this message translates to:
  /// **'بعتنالك كود من {digits} أرقام على {phone}'**
  String codeSentTo(int digits, String phone);

  /// No description provided for @resendCodeAfter.
  ///
  /// In ar, this message translates to:
  /// **'تقدر تطلب كود جديد بعد {time}'**
  String resendCodeAfter(String time);

  /// No description provided for @resendCode.
  ///
  /// In ar, this message translates to:
  /// **'ابعت كود جديد'**
  String get resendCode;

  /// No description provided for @confirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get confirm;

  /// No description provided for @codeValidityTitle.
  ///
  /// In ar, this message translates to:
  /// **'الكود صالح 5 دقايق'**
  String get codeValidityTitle;

  /// No description provided for @codeValidityMessage.
  ///
  /// In ar, this message translates to:
  /// **'عندك 5 محاولات بس، وبعدها هتحتاج تطلب كود جديد'**
  String get codeValidityMessage;

  /// No description provided for @signOut.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get signOut;

  /// No description provided for @errorSendMessage.
  ///
  /// In ar, this message translates to:
  /// **'الرسالة ما اتبعتتش، جرّب تاني'**
  String get errorSendMessage;

  /// No description provided for @messageNotSent.
  ///
  /// In ar, this message translates to:
  /// **'الرسالة دي ما اتبعتتش'**
  String get messageNotSent;

  /// No description provided for @chatTitle.
  ///
  /// In ar, this message translates to:
  /// **'محادثة الطلب'**
  String get chatTitle;

  /// No description provided for @chatReadOnly.
  ///
  /// In ar, this message translates to:
  /// **'الطلب خلص، فالمحادثة بقت للقراءة بس'**
  String get chatReadOnly;

  /// No description provided for @orderNumbered.
  ///
  /// In ar, this message translates to:
  /// **'طلب {number}'**
  String orderNumbered(String number);

  /// No description provided for @you.
  ///
  /// In ar, this message translates to:
  /// **'أنت'**
  String get you;

  /// No description provided for @customer.
  ///
  /// In ar, this message translates to:
  /// **'العميل'**
  String get customer;

  /// No description provided for @chatPhoto.
  ///
  /// In ar, this message translates to:
  /// **'صورة من المحادثة'**
  String get chatPhoto;

  /// No description provided for @chatCodeQuestion.
  ///
  /// In ar, this message translates to:
  /// **'وصلك الكود؟'**
  String get chatCodeQuestion;

  /// No description provided for @chatPrivacyNote.
  ///
  /// In ar, this message translates to:
  /// **'ممنوع تشارك رقم العميل مع حد'**
  String get chatPrivacyNote;

  /// No description provided for @chatHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب رسالتك'**
  String get chatHint;

  /// No description provided for @send.
  ///
  /// In ar, this message translates to:
  /// **'ابعت'**
  String get send;

  /// No description provided for @chatEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'مفيش رسايل لسه'**
  String get chatEmptyTitle;

  /// No description provided for @chatEmptyMessage.
  ///
  /// In ar, this message translates to:
  /// **'اكتب للعميل أي حاجة تخص الطلب. أرقام الموبايل بتتخفي علشان خصوصيتكم.'**
  String get chatEmptyMessage;

  /// No description provided for @chatNewestOnly.
  ///
  /// In ar, this message translates to:
  /// **'دي آخر {count} رسالة'**
  String chatNewestOnly(int count);

  /// No description provided for @messageRead.
  ///
  /// In ar, this message translates to:
  /// **'اتقرت'**
  String get messageRead;

  /// No description provided for @messageSent.
  ///
  /// In ar, this message translates to:
  /// **'اتبعتت'**
  String get messageSent;

  /// No description provided for @messageSending.
  ///
  /// In ar, this message translates to:
  /// **'بتتبعت...'**
  String get messageSending;

  /// No description provided for @errorMakeOffer.
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نبعت العرض، جرّب تاني'**
  String get errorMakeOffer;

  /// No description provided for @errorWithdrawOffer.
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نسحب العرض، جرّب تاني'**
  String get errorWithdrawOffer;

  /// No description provided for @errorStartErrand.
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نبدأ الخدمة، جرّب تاني'**
  String get errorStartErrand;

  /// No description provided for @errorFinishErrand.
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش ننهي الخدمة، جرّب تاني'**
  String get errorFinishErrand;

  /// No description provided for @errorOpenCamera.
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نفتح الكاميرا، اتأكد إنك سمحت للتطبيق يستخدمها'**
  String get errorOpenCamera;

  /// No description provided for @errorUploadPhoto.
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نرفع الصورة، جرّب تاني'**
  String get errorUploadPhoto;

  /// No description provided for @errorReadClock.
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نعرف الوقت الفاضل'**
  String get errorReadClock;

  /// No description provided for @errandFinishedToast.
  ///
  /// In ar, this message translates to:
  /// **'بعتنا للعميل إن الخدمة خلصت'**
  String get errandFinishedToast;

  /// No description provided for @errandProofTitle.
  ///
  /// In ar, this message translates to:
  /// **'إثبات التنفيذ'**
  String get errandProofTitle;

  /// No description provided for @errandProofIntro.
  ///
  /// In ar, this message translates to:
  /// **'صوّر صورة واضحة تثبت إنك نفّذت الخدمة.'**
  String get errandProofIntro;

  /// No description provided for @errandProofTake.
  ///
  /// In ar, this message translates to:
  /// **'صوّر إثبات التنفيذ'**
  String get errandProofTake;

  /// No description provided for @replacePhoto.
  ///
  /// In ar, this message translates to:
  /// **'استبدل الصورة'**
  String get replacePhoto;

  /// No description provided for @noteToCustomer.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة للعميل (اختياري)'**
  String get noteToCustomer;

  /// No description provided for @errandProofNoteHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلاً: سلّمت الورق للأمن'**
  String get errandProofNoteHint;

  /// No description provided for @uploadingPhotoPercent.
  ///
  /// In ar, this message translates to:
  /// **'بنرفع الصورة {percent}%'**
  String uploadingPhotoPercent(int percent);

  /// No description provided for @errandProofSend.
  ///
  /// In ar, this message translates to:
  /// **'ارفع الإثبات وأنهي الخدمة'**
  String get errandProofSend;

  /// No description provided for @errandProofPhoto.
  ///
  /// In ar, this message translates to:
  /// **'صورة إثبات التنفيذ'**
  String get errandProofPhoto;

  /// No description provided for @photoPreviewFailed.
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نعرض الصورة'**
  String get photoPreviewFailed;

  /// No description provided for @withdrawOfferQuestion.
  ///
  /// In ar, this message translates to:
  /// **'تسحب عرضك؟'**
  String get withdrawOfferQuestion;

  /// No description provided for @withdrawOfferConfirm.
  ///
  /// In ar, this message translates to:
  /// **'أيوه، اسحبه'**
  String get withdrawOfferConfirm;

  /// No description provided for @offerSentToast.
  ///
  /// In ar, this message translates to:
  /// **'عرضك وصل للعميل'**
  String get offerSentToast;

  /// No description provided for @offerWithdrawn.
  ///
  /// In ar, this message translates to:
  /// **'سحبت عرضك'**
  String get offerWithdrawn;

  /// No description provided for @errandStartedToast.
  ///
  /// In ar, this message translates to:
  /// **'بدأت الخدمة'**
  String get errandStartedToast;

  /// No description provided for @errandDetailsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الخدمة'**
  String get errandDetailsTitle;

  /// No description provided for @changeOffer.
  ///
  /// In ar, this message translates to:
  /// **'غيّر عرضك'**
  String get changeOffer;

  /// No description provided for @withdrawOffer.
  ///
  /// In ar, this message translates to:
  /// **'اسحب عرضك'**
  String get withdrawOffer;

  /// No description provided for @acceptForPrice.
  ///
  /// In ar, this message translates to:
  /// **'اقبل بـ {price}'**
  String acceptForPrice(String price);

  /// No description provided for @sendAnotherOffer.
  ///
  /// In ar, this message translates to:
  /// **'ابعت عرض تاني'**
  String get sendAnotherOffer;

  /// No description provided for @startErrand.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الخدمة'**
  String get startErrand;

  /// No description provided for @finishErrand.
  ///
  /// In ar, this message translates to:
  /// **'خلصت الخدمة'**
  String get finishErrand;

  /// No description provided for @errandsTitle.
  ///
  /// In ar, this message translates to:
  /// **'اقضي لي خدمة'**
  String get errandsTitle;

  /// No description provided for @myOffers.
  ///
  /// In ar, this message translates to:
  /// **'عروضي'**
  String get myOffers;

  /// No description provided for @errandsEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'مفيش طلبات خدمة دلوقتي'**
  String get errandsEmptyTitle;

  /// No description provided for @errandsEmptyMessage.
  ///
  /// In ar, this message translates to:
  /// **'أول ما عميل يطلب خدمة هتظهر هنا.'**
  String get errandsEmptyMessage;

  /// No description provided for @myOffersEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لسه ما بعتش عروض'**
  String get myOffersEmptyTitle;

  /// No description provided for @myOffersEmptyMessage.
  ///
  /// In ar, this message translates to:
  /// **'العروض اللي تبعتها هتلاقيها هنا بحالتها.'**
  String get myOffersEmptyMessage;

  /// No description provided for @requestUnavailableTitle.
  ///
  /// In ar, this message translates to:
  /// **'الطلب ده مبقاش متاح'**
  String get requestUnavailableTitle;

  /// No description provided for @errandGoneMessage.
  ///
  /// In ar, this message translates to:
  /// **'العميل اختار حد تاني، أو الطلب اتقفل.'**
  String get errandGoneMessage;

  /// No description provided for @loadingCustomer.
  ///
  /// In ar, this message translates to:
  /// **'بنجيب بيانات العميل…'**
  String get loadingCustomer;

  /// No description provided for @errandOpenTitle.
  ///
  /// In ar, this message translates to:
  /// **'مفتوح، مستني عروض'**
  String get errandOpenTitle;

  /// No description provided for @errandOpenMessage.
  ///
  /// In ar, this message translates to:
  /// **'العنوان ورقم العميل بيظهروا للسواق اللي العميل يختاره بس.'**
  String get errandOpenMessage;

  /// No description provided for @offerAccepted.
  ///
  /// In ar, this message translates to:
  /// **'العميل قبل عرضك'**
  String get offerAccepted;

  /// No description provided for @errandAcceptedMessage.
  ///
  /// In ar, this message translates to:
  /// **'هتاخد {amount} كاش من العميل لما الخدمة تخلص. ابدأ لما تكون جاهز.'**
  String errandAcceptedMessage(String amount);

  /// No description provided for @errandInProgress.
  ///
  /// In ar, this message translates to:
  /// **'الخدمة شغالة'**
  String get errandInProgress;

  /// No description provided for @errandInProgressCashMessage.
  ///
  /// In ar, this message translates to:
  /// **'لما تخلص، صوّر إثبات التنفيذ وخد {amount} كاش من العميل.'**
  String errandInProgressCashMessage(String amount);

  /// No description provided for @errandFinishedTitle.
  ///
  /// In ar, this message translates to:
  /// **'مستنيين تأكيد العميل'**
  String get errandFinishedTitle;

  /// No description provided for @errandFinishedCashMessage.
  ///
  /// In ar, this message translates to:
  /// **'بعت إن الخدمة خلصت. خد {amount} كاش من العميل، وهو هيأكد من عنده.'**
  String errandFinishedCashMessage(String amount);

  /// No description provided for @errandCompletedTitle.
  ///
  /// In ar, this message translates to:
  /// **'الخدمة خلصت'**
  String get errandCompletedTitle;

  /// No description provided for @errandCompletedCashMessage.
  ///
  /// In ar, this message translates to:
  /// **'العميل أكّد إن الخدمة خلصت ودفع {amount} كاش.'**
  String errandCompletedCashMessage(String amount);

  /// No description provided for @errandAwaitingPaymentTitle.
  ///
  /// In ar, this message translates to:
  /// **'العميل قبل عرضك، ومستنيين الدفع'**
  String get errandAwaitingPaymentTitle;

  /// No description provided for @errandAwaitingPaymentMessage.
  ///
  /// In ar, this message translates to:
  /// **'متبدأش دلوقتي: لسه مفيش فلوس محجوزة. الدفع جوه التطبيق لسه مش متاح، ولو الوقت خلص من غير دفع الطلب بيتقفل.'**
  String get errandAwaitingPaymentMessage;

  /// No description provided for @errandPaidTitle.
  ///
  /// In ar, this message translates to:
  /// **'الدفع اتأكد'**
  String get errandPaidTitle;

  /// No description provided for @errandPaidMessage.
  ///
  /// In ar, this message translates to:
  /// **'{amount} محجوزة لحد ما الخدمة تخلص. ابدأ لما تكون جاهز.'**
  String errandPaidMessage(String amount);

  /// No description provided for @errandInProgressHeldMessage.
  ///
  /// In ar, this message translates to:
  /// **'لما تخلص، صوّر إثبات التنفيذ. {amount} محجوزة.'**
  String errandInProgressHeldMessage(String amount);

  /// No description provided for @errandFinishedHeldMessage.
  ///
  /// In ar, this message translates to:
  /// **'بعت إن الخدمة خلصت. {amount} لسه محجوزة لحد ما العميل يأكد.'**
  String errandFinishedHeldMessage(String amount);

  /// No description provided for @errandCompletedHeldMessage.
  ///
  /// In ar, this message translates to:
  /// **'العميل أكّد، ومبلغ الخدمة {amount}. المحفظة وتحويل الفلوس لسه مش متاحين في التطبيق.'**
  String errandCompletedHeldMessage(String amount);

  /// No description provided for @requestClosed.
  ///
  /// In ar, this message translates to:
  /// **'الطلب اتقفل'**
  String get requestClosed;

  /// No description provided for @customerPrice.
  ///
  /// In ar, this message translates to:
  /// **'سعر العميل'**
  String get customerPrice;

  /// No description provided for @agreedPrice.
  ///
  /// In ar, this message translates to:
  /// **'السعر المتفق عليه'**
  String get agreedPrice;

  /// No description provided for @offersOpenUntil.
  ///
  /// In ar, this message translates to:
  /// **'العروض مفتوحة لحد {time}'**
  String offersOpenUntil(String time);

  /// No description provided for @yourNoteToCustomer.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظتك للعميل: {note}'**
  String yourNoteToCustomer(String note);

  /// No description provided for @yourOffer.
  ///
  /// In ar, this message translates to:
  /// **'عرضك'**
  String get yourOffer;

  /// No description provided for @customerPhoneCopied.
  ///
  /// In ar, this message translates to:
  /// **'نسخنا رقم العميل'**
  String get customerPhoneCopied;

  /// No description provided for @callCustomer.
  ///
  /// In ar, this message translates to:
  /// **'اتصل بالعميل'**
  String get callCustomer;

  /// No description provided for @callRecipient.
  ///
  /// In ar, this message translates to:
  /// **'اتصل بالمستلم'**
  String get callRecipient;

  /// No description provided for @directionsToPickup.
  ///
  /// In ar, this message translates to:
  /// **'الاتجاهات لمكان الاستلام'**
  String get directionsToPickup;

  /// No description provided for @directionsToCustomer.
  ///
  /// In ar, this message translates to:
  /// **'الاتجاهات للعميل'**
  String get directionsToCustomer;

  /// No description provided for @directionsToRecipient.
  ///
  /// In ar, this message translates to:
  /// **'الاتجاهات للمستلم'**
  String get directionsToRecipient;

  /// No description provided for @dialerFailed.
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نفتح الاتصال، اطلب الرقم بنفسك'**
  String get dialerFailed;

  /// No description provided for @mapsFailed.
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نفتح الخريطة، جرب تاني'**
  String get mapsFailed;

  /// No description provided for @serviceTimeAt.
  ///
  /// In ar, this message translates to:
  /// **'المعاد: {time}'**
  String serviceTimeAt(String time);

  /// No description provided for @copyNumber.
  ///
  /// In ar, this message translates to:
  /// **'انسخ الرقم'**
  String get copyNumber;

  /// No description provided for @offerPending.
  ///
  /// In ar, this message translates to:
  /// **'مستني رد العميل'**
  String get offerPending;

  /// No description provided for @offerRejected.
  ///
  /// In ar, this message translates to:
  /// **'العميل اختار عرض تاني'**
  String get offerRejected;

  /// No description provided for @offerUnpaid.
  ///
  /// In ar, this message translates to:
  /// **'العميل ما دفعش في الوقت'**
  String get offerUnpaid;

  /// No description provided for @offerExpired.
  ///
  /// In ar, this message translates to:
  /// **'العرض انتهى'**
  String get offerExpired;

  /// No description provided for @offerAwaitingPayment.
  ///
  /// In ar, this message translates to:
  /// **'مستني الدفع'**
  String get offerAwaitingPayment;

  /// No description provided for @offerChosen.
  ///
  /// In ar, this message translates to:
  /// **'اختارك، تقدر تبدأ'**
  String get offerChosen;

  /// No description provided for @offerPaid.
  ///
  /// In ar, this message translates to:
  /// **'اتأكد، تقدر تبدأ'**
  String get offerPaid;

  /// No description provided for @offerAwaitingConfirmation.
  ///
  /// In ar, this message translates to:
  /// **'مستني تأكيد العميل'**
  String get offerAwaitingConfirmation;

  /// No description provided for @offerDone.
  ///
  /// In ar, this message translates to:
  /// **'خلصت'**
  String get offerDone;

  /// No description provided for @closedUnpaid.
  ///
  /// In ar, this message translates to:
  /// **'العميل ما دفعش في الوقت، فالطلب اتقفل.'**
  String get closedUnpaid;

  /// No description provided for @closedByCustomer.
  ///
  /// In ar, this message translates to:
  /// **'العميل لغى الطلب.'**
  String get closedByCustomer;

  /// No description provided for @closedByAdmin.
  ///
  /// In ar, this message translates to:
  /// **'الإدارة لغت الطلب.'**
  String get closedByAdmin;

  /// No description provided for @closedNoAcceptance.
  ///
  /// In ar, this message translates to:
  /// **'وقت الطلب خلص من غير ما العميل يختار.'**
  String get closedNoAcceptance;

  /// No description provided for @closedOther.
  ///
  /// In ar, this message translates to:
  /// **'الطلب ده اتقفل.'**
  String get closedOther;

  /// No description provided for @requestUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'طلب مبقاش متاح'**
  String get requestUnavailable;

  /// No description provided for @yourOfferPrice.
  ///
  /// In ar, this message translates to:
  /// **'عرضك {price}'**
  String yourOfferPrice(String price);

  /// No description provided for @offerHowItWorks.
  ///
  /// In ar, this message translates to:
  /// **'العميل بيشوف عرضك مع باقي العروض. لو قبله تقدر تبدأ على طول، وهيدفعلك كاش لما الخدمة تخلص.'**
  String get offerHowItWorks;

  /// No description provided for @confirmOffer.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد العرض'**
  String get confirmOffer;

  /// No description provided for @sameAsCustomerPrice.
  ///
  /// In ar, this message translates to:
  /// **'بنفس سعر العميل'**
  String get sameAsCustomerPrice;

  /// No description provided for @sendOffer.
  ///
  /// In ar, this message translates to:
  /// **'ابعت العرض'**
  String get sendOffer;

  /// No description provided for @customerPriceOf.
  ///
  /// In ar, this message translates to:
  /// **'سعر العميل {price}'**
  String customerPriceOf(String price);

  /// No description provided for @yourOfferInPounds.
  ///
  /// In ar, this message translates to:
  /// **'عرضك (ج.م)'**
  String get yourOfferInPounds;

  /// No description provided for @offerPriceHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلاً 150'**
  String get offerPriceHint;

  /// No description provided for @offerPriceInvalid.
  ///
  /// In ar, this message translates to:
  /// **'اكتب سعر أكبر من صفر'**
  String get offerPriceInvalid;

  /// No description provided for @offerNoteHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلاً: محتاج وقت أطول'**
  String get offerNoteHint;

  /// No description provided for @customerDecides.
  ///
  /// In ar, this message translates to:
  /// **'العميل هو اللي بيختار'**
  String get customerDecides;

  /// No description provided for @showMore.
  ///
  /// In ar, this message translates to:
  /// **'اعرض كمان'**
  String get showMore;

  /// No description provided for @paymentTimeLeft.
  ///
  /// In ar, this message translates to:
  /// **'فاضل للعميل {time} على الدفع'**
  String paymentTimeLeft(String time);

  /// No description provided for @paymentTimeOver.
  ///
  /// In ar, this message translates to:
  /// **'وقت الدفع خلص، والطلب بيتقفل'**
  String get paymentTimeOver;

  /// No description provided for @errorProofNotReceived.
  ///
  /// In ar, this message translates to:
  /// **'الصورة موصلتش، اضغط تاني علشان نرفعها'**
  String get errorProofNotReceived;

  /// No description provided for @errorMarkRead.
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نسجّل القراءة، جرّب تاني'**
  String get errorMarkRead;

  /// No description provided for @errorSetUpNotifications.
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نظبط الإشعارات، جرّب تاني'**
  String get errorSetUpNotifications;

  /// No description provided for @markAllRead.
  ///
  /// In ar, this message translates to:
  /// **'قراءة الكل'**
  String get markAllRead;

  /// No description provided for @earlier.
  ///
  /// In ar, this message translates to:
  /// **'قبل كده'**
  String get earlier;

  /// No description provided for @notificationsEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'مفيش إشعارات لسه'**
  String get notificationsEmptyTitle;

  /// No description provided for @notificationsEmptyMessage.
  ///
  /// In ar, this message translates to:
  /// **'أي جديد في شغلك هيظهر هنا'**
  String get notificationsEmptyMessage;

  /// No description provided for @unread.
  ///
  /// In ar, this message translates to:
  /// **'مش مقروء'**
  String get unread;

  /// No description provided for @pushEnableLater.
  ///
  /// In ar, this message translates to:
  /// **'تقدر تفعّل الإشعارات في أي وقت من إعدادات الموبايل'**
  String get pushEnableLater;

  /// No description provided for @pushOffTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات مقفولة'**
  String get pushOffTitle;

  /// No description provided for @pushOffMessage.
  ///
  /// In ar, this message translates to:
  /// **'فعّلها عشان توصلك رسايل العملاء وأخبار الإيرند أول بأول'**
  String get pushOffMessage;

  /// No description provided for @pushEnable.
  ///
  /// In ar, this message translates to:
  /// **'فعّل الإشعارات'**
  String get pushEnable;

  /// No description provided for @errorLoadPhoto.
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نحمّل الصورة، جرّب تاني'**
  String get errorLoadPhoto;

  /// No description provided for @errorOrderNotFound.
  ///
  /// In ar, this message translates to:
  /// **'مش لاقيين الطلب ده'**
  String get errorOrderNotFound;

  /// No description provided for @errorAcceptOrder.
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نقبل الطلب، جرّب تاني'**
  String get errorAcceptOrder;

  /// No description provided for @errorAdvanceOrder.
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نغيّر حالة الطلب، جرّب تاني'**
  String get errorAdvanceOrder;

  /// No description provided for @errorSubmitBill.
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نبعت الحساب، جرّب تاني'**
  String get errorSubmitBill;

  /// No description provided for @errorProposeChange.
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نبعت الاقتراح، جرّب تاني'**
  String get errorProposeChange;

  /// No description provided for @errorWithdrawChange.
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نسحب الاقتراح، جرّب تاني'**
  String get errorWithdrawChange;

  /// No description provided for @errorConfirmDelivery.
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نأكّد التسليم، جرّب تاني'**
  String get errorConfirmDelivery;

  /// No description provided for @errorAddProof.
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نضيف الصورة للطلب، جرّب تاني'**
  String get errorAddProof;

  /// No description provided for @errorTellSupport.
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نبلّغ الدعم، جرّب تاني'**
  String get errorTellSupport;

  /// No description provided for @errorCameraNotOpened.
  ///
  /// In ar, this message translates to:
  /// **'الكاميرا مافتحتش، اتأكد إنك سامح للتطبيق يستخدمها'**
  String get errorCameraNotOpened;

  /// No description provided for @errorPhotoNotUploaded.
  ///
  /// In ar, this message translates to:
  /// **'الصورة مااترفعتش، جرّب تاني'**
  String get errorPhotoNotUploaded;

  /// No description provided for @availableOrderTitle.
  ///
  /// In ar, this message translates to:
  /// **'طلب متاح'**
  String get availableOrderTitle;

  /// No description provided for @orderGoneMessage.
  ///
  /// In ar, this message translates to:
  /// **'سواق تاني قبله، أو العميل لغاه.'**
  String get orderGoneMessage;

  /// No description provided for @acceptOrder.
  ///
  /// In ar, this message translates to:
  /// **'اقبل الطلب'**
  String get acceptOrder;

  /// No description provided for @buyFrom.
  ///
  /// In ar, this message translates to:
  /// **'هتشتري من'**
  String get buyFrom;

  /// No description provided for @itemCount.
  ///
  /// In ar, this message translates to:
  /// **'عدد الأصناف'**
  String get itemCount;

  /// No description provided for @customerBudget.
  ///
  /// In ar, this message translates to:
  /// **'ميزانية العميل'**
  String get customerBudget;

  /// No description provided for @pickUpFrom.
  ///
  /// In ar, this message translates to:
  /// **'هتستلم من'**
  String get pickUpFrom;

  /// No description provided for @storeOrderPrice.
  ///
  /// In ar, this message translates to:
  /// **'تمن الأوردر'**
  String get storeOrderPrice;

  /// No description provided for @unknown.
  ///
  /// In ar, this message translates to:
  /// **'مش معروف'**
  String get unknown;

  /// No description provided for @youWillDeliver.
  ///
  /// In ar, this message translates to:
  /// **'هتوصّل'**
  String get youWillDeliver;

  /// No description provided for @trip.
  ///
  /// In ar, this message translates to:
  /// **'المشوار'**
  String get trip;

  /// No description provided for @distance.
  ///
  /// In ar, this message translates to:
  /// **'المسافة'**
  String get distance;

  /// No description provided for @delivery.
  ///
  /// In ar, this message translates to:
  /// **'التوصيل'**
  String get delivery;

  /// No description provided for @customerHiddenUntilAccepted.
  ///
  /// In ar, this message translates to:
  /// **'اسم العميل والعنوان بالتفصيل هيظهروا بعد ما تقبل الطلب.'**
  String get customerHiddenUntilAccepted;

  /// No description provided for @deliverOrderTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسليم الطلب'**
  String get deliverOrderTitle;

  /// No description provided for @deliverOrderIntro.
  ///
  /// In ar, this message translates to:
  /// **'سلّم الطلب وحصّل الفلوس الأول، وبعدها اطلب كود التسليم من اللي بيستلم. الكود 6 أرقام.'**
  String get deliverOrderIntro;

  /// No description provided for @codeLockedTitle.
  ///
  /// In ar, this message translates to:
  /// **'الكود اتقفل'**
  String get codeLockedTitle;

  /// No description provided for @codeLockedMessage.
  ///
  /// In ar, this message translates to:
  /// **'المحاولات خلصت. دوس «بلّغ الدعم» وهما هيراجعوا الطلب ويأكّدوا التسليم. ماتمشيش من غير ما تتفق معاهم.'**
  String get codeLockedMessage;

  /// No description provided for @tellSupport.
  ///
  /// In ar, this message translates to:
  /// **'بلّغ الدعم'**
  String get tellSupport;

  /// No description provided for @confirmDelivery.
  ///
  /// In ar, this message translates to:
  /// **'أكّد التسليم'**
  String get confirmDelivery;

  /// No description provided for @deliveryProofTake.
  ///
  /// In ar, this message translates to:
  /// **'صوّر إثبات التسليم (اختياري)'**
  String get deliveryProofTake;

  /// No description provided for @deliveryProofHint.
  ///
  /// In ar, this message translates to:
  /// **'صورة واضحة للحاجة وهي بتتسلّم'**
  String get deliveryProofHint;

  /// No description provided for @deliveryProofAdded.
  ///
  /// In ar, this message translates to:
  /// **'صورة الإثبات اتضافت للطلب'**
  String get deliveryProofAdded;

  /// No description provided for @uploadPhoto.
  ///
  /// In ar, this message translates to:
  /// **'ارفع الصورة'**
  String get uploadPhoto;

  /// No description provided for @billTitle.
  ///
  /// In ar, this message translates to:
  /// **'فاتورة الطلب'**
  String get billTitle;

  /// No description provided for @billObjectedTitle.
  ///
  /// In ar, this message translates to:
  /// **'العميل اعترض على الحساب'**
  String get billObjectedTitle;

  /// No description provided for @billPhotoTake.
  ///
  /// In ar, this message translates to:
  /// **'صوّر الفاتورة'**
  String get billPhotoTake;

  /// No description provided for @billPhotoTakeAnother.
  ///
  /// In ar, this message translates to:
  /// **'صوّر فاتورة تانية'**
  String get billPhotoTakeAnother;

  /// No description provided for @billPhotoHint.
  ///
  /// In ar, this message translates to:
  /// **'خلّي الفاتورة واضحة والأرقام كلها ظاهرة'**
  String get billPhotoHint;

  /// No description provided for @billPhotoReceived.
  ///
  /// In ar, this message translates to:
  /// **'صورة الفاتورة وصلت. لو المبلغ بس اللي غلط، عدّله وابعت.'**
  String get billPhotoReceived;

  /// No description provided for @billAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ اللي دفعته (ج.م)'**
  String get billAmount;

  /// No description provided for @billAmountBefore.
  ///
  /// In ar, this message translates to:
  /// **'كتبت قبل كده {amount}'**
  String billAmountBefore(String amount);

  /// No description provided for @billAmountHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلاً 185.50'**
  String get billAmountHint;

  /// No description provided for @billAmountInvalid.
  ///
  /// In ar, this message translates to:
  /// **'اكتب المبلغ صح، زي 185.50'**
  String get billAmountInvalid;

  /// No description provided for @billAmountNote.
  ///
  /// In ar, this message translates to:
  /// **'اكتب المبلغ من الفاتورة نفسها، من غير التوصيل.'**
  String get billAmountNote;

  /// No description provided for @overBudgetTitle.
  ///
  /// In ar, this message translates to:
  /// **'أكتر من ميزانية العميل'**
  String get overBudgetTitle;

  /// No description provided for @overBudgetMessage.
  ///
  /// In ar, this message translates to:
  /// **'ميزانيته {budget}. الطلب هيقف لحد ما يوافق.'**
  String overBudgetMessage(String budget);

  /// No description provided for @billAddedTitle.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ هيتضاف لسعر التوصيل ويظهر للعميل'**
  String get billAddedTitle;

  /// No description provided for @billAddedMessage.
  ///
  /// In ar, this message translates to:
  /// **'لو المبلغ غلط، العميل بيعترض من شاشة الطلب.'**
  String get billAddedMessage;

  /// No description provided for @billPhotoFirst.
  ///
  /// In ar, this message translates to:
  /// **'صوّر الفاتورة الأول'**
  String get billPhotoFirst;

  /// No description provided for @confirmBill.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الفاتورة'**
  String get confirmBill;

  /// No description provided for @orderDetailsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الطلب'**
  String get orderDetailsTitle;

  /// No description provided for @customerChat.
  ///
  /// In ar, this message translates to:
  /// **'محادثة العميل'**
  String get customerChat;

  /// No description provided for @withdrawSuggestion.
  ///
  /// In ar, this message translates to:
  /// **'اسحب الاقتراح'**
  String get withdrawSuggestion;

  /// No description provided for @enterBill.
  ///
  /// In ar, this message translates to:
  /// **'اكتب الحساب'**
  String get enterBill;

  /// No description provided for @editBill.
  ///
  /// In ar, this message translates to:
  /// **'عدّل الحساب'**
  String get editBill;

  /// No description provided for @deliverWithCode.
  ///
  /// In ar, this message translates to:
  /// **'سلّم بكود العميل'**
  String get deliverWithCode;

  /// No description provided for @workingOn.
  ///
  /// In ar, this message translates to:
  /// **'شغّال عليه'**
  String get workingOn;

  /// No description provided for @ordersEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'مفيش طلبات دلوقتي'**
  String get ordersEmptyTitle;

  /// No description provided for @ordersEmptyMessage.
  ///
  /// In ar, this message translates to:
  /// **'أول ما ييجي طلب جديد هيظهر هنا لوحده.'**
  String get ordersEmptyMessage;

  /// No description provided for @distanceFromYou.
  ///
  /// In ar, this message translates to:
  /// **'بعيد عنك'**
  String get distanceFromYou;

  /// No description provided for @aboutDistance.
  ///
  /// In ar, this message translates to:
  /// **'حوالي {distance}'**
  String aboutDistance(String distance);

  /// No description provided for @deliverToAddress.
  ///
  /// In ar, this message translates to:
  /// **'التوصيل إلى: {address}'**
  String deliverToAddress(String address);

  /// No description provided for @replacementFor.
  ///
  /// In ar, this message translates to:
  /// **'بديل لـ {item}'**
  String replacementFor(String item);

  /// No description provided for @itemChangeIntro.
  ///
  /// In ar, this message translates to:
  /// **'الصنف مش هيتغيّر غير لما العميل يوافق.'**
  String get itemChangeIntro;

  /// No description provided for @item.
  ///
  /// In ar, this message translates to:
  /// **'الصنف'**
  String get item;

  /// No description provided for @replacementNameHint.
  ///
  /// In ar, this message translates to:
  /// **'اسم البديل'**
  String get replacementNameHint;

  /// No description provided for @itemNameRequired.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسم الصنف'**
  String get itemNameRequired;

  /// No description provided for @quantity.
  ///
  /// In ar, this message translates to:
  /// **'الكمية'**
  String get quantity;

  /// No description provided for @quantityInvalid.
  ///
  /// In ar, this message translates to:
  /// **'اكتب كمية من 1 لـ {max}'**
  String quantityInvalid(int max);

  /// No description provided for @totalPriceInPounds.
  ///
  /// In ar, this message translates to:
  /// **'السعر كله بالجنيه (اختياري)'**
  String get totalPriceInPounds;

  /// No description provided for @itemPriceHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلاً 25'**
  String get itemPriceHint;

  /// No description provided for @itemPriceInvalid.
  ///
  /// In ar, this message translates to:
  /// **'اكتب السعر صح، أو سيبه فاضي'**
  String get itemPriceInvalid;

  /// No description provided for @itemNoteHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلاً: النوع اللي طلبته خلص'**
  String get itemNoteHint;

  /// No description provided for @sendToCustomer.
  ///
  /// In ar, this message translates to:
  /// **'ابعت للعميل'**
  String get sendToCustomer;

  /// No description provided for @orderAcceptedToast.
  ///
  /// In ar, this message translates to:
  /// **'الطلب بقى معاك'**
  String get orderAcceptedToast;

  /// No description provided for @orderAdvancedToast.
  ///
  /// In ar, this message translates to:
  /// **'حالة الطلب اتغيّرت'**
  String get orderAdvancedToast;

  /// No description provided for @billReceived.
  ///
  /// In ar, this message translates to:
  /// **'الحساب وصل للعميل'**
  String get billReceived;

  /// No description provided for @billOverBudgetToast.
  ///
  /// In ar, this message translates to:
  /// **'الحساب زاد عن الميزانية، استنى موافقة العميل'**
  String get billOverBudgetToast;

  /// No description provided for @changeProposedToast.
  ///
  /// In ar, this message translates to:
  /// **'الاقتراح وصل للعميل، استنى ردّه'**
  String get changeProposedToast;

  /// No description provided for @changeWithdrawnToast.
  ///
  /// In ar, this message translates to:
  /// **'سحبت الاقتراح'**
  String get changeWithdrawnToast;

  /// No description provided for @orderDeliveredToast.
  ///
  /// In ar, this message translates to:
  /// **'الطلب اتسلّم، تسلم إيدك'**
  String get orderDeliveredToast;

  /// No description provided for @supportToldToast.
  ///
  /// In ar, this message translates to:
  /// **'وصلت للدعم، وهيتواصلوا معاك'**
  String get supportToldToast;

  /// No description provided for @shopsInOrder.
  ///
  /// In ar, this message translates to:
  /// **'المحلات بالترتيب'**
  String get shopsInOrder;

  /// No description provided for @shop.
  ///
  /// In ar, this message translates to:
  /// **'المحل'**
  String get shop;

  /// No description provided for @storeOrderNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم الأوردر عندهم'**
  String get storeOrderNumber;

  /// No description provided for @photoFromCustomer.
  ///
  /// In ar, this message translates to:
  /// **'صورة من العميل'**
  String get photoFromCustomer;

  /// No description provided for @customerPhoto.
  ///
  /// In ar, this message translates to:
  /// **'صورة العميل'**
  String get customerPhoto;

  /// No description provided for @pickUpAt.
  ///
  /// In ar, this message translates to:
  /// **'الاستلام من'**
  String get pickUpAt;

  /// No description provided for @parcel.
  ///
  /// In ar, this message translates to:
  /// **'الحاجة'**
  String get parcel;

  /// No description provided for @details.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل'**
  String get details;

  /// No description provided for @customerNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة العميل'**
  String get customerNote;

  /// No description provided for @orderCancelledTitle.
  ///
  /// In ar, this message translates to:
  /// **'الطلب اتلغى'**
  String get orderCancelledTitle;

  /// No description provided for @orderCancelledMessage.
  ///
  /// In ar, this message translates to:
  /// **'ماتكمّلش فيه. لو الحاجة معاك كلّم الدعم.'**
  String get orderCancelledMessage;

  /// No description provided for @orderDeliveredTitle.
  ///
  /// In ar, this message translates to:
  /// **'الطلب اتسلّم'**
  String get orderDeliveredTitle;

  /// No description provided for @orderDeliveredMessage.
  ///
  /// In ar, this message translates to:
  /// **'خلصت الطلب ده، وتقدر تقبل غيره.'**
  String get orderDeliveredMessage;

  /// No description provided for @itemSwap.
  ///
  /// In ar, this message translates to:
  /// **'«{newName}» بدل «{oldName}»'**
  String itemSwap(String newName, String oldName);

  /// No description provided for @changePendingTitle.
  ///
  /// In ar, this message translates to:
  /// **'مستنيين رد العميل'**
  String get changePendingTitle;

  /// No description provided for @changePendingMessage.
  ///
  /// In ar, this message translates to:
  /// **'اقترحت {swap}. ماتشتريش البديل قبل ما يوافق.'**
  String changePendingMessage(String swap);

  /// No description provided for @changeApprovedTitle.
  ///
  /// In ar, this message translates to:
  /// **'العميل وافق على البديل'**
  String get changeApprovedTitle;

  /// No description provided for @changeApprovedMessage.
  ///
  /// In ar, this message translates to:
  /// **'هات {swap}.'**
  String changeApprovedMessage(String swap);

  /// No description provided for @changeRefusedTitle.
  ///
  /// In ar, this message translates to:
  /// **'الاقتراح مااتقبلش'**
  String get changeRefusedTitle;

  /// No description provided for @changeRefusedMessage.
  ///
  /// In ar, this message translates to:
  /// **'ماتجيبش {swap}.'**
  String changeRefusedMessage(String swap);

  /// No description provided for @billOpenMessage.
  ///
  /// In ar, this message translates to:
  /// **'تقدر تكمّل. لو اعترض هنقولك هنا.'**
  String get billOpenMessage;

  /// No description provided for @billOverBudgetTitle.
  ///
  /// In ar, this message translates to:
  /// **'الحساب زاد عن الميزانية'**
  String get billOverBudgetTitle;

  /// No description provided for @billOverBudgetMessage.
  ///
  /// In ar, this message translates to:
  /// **'الطلب واقف لحد ما العميل يوافق.'**
  String get billOverBudgetMessage;

  /// No description provided for @billApprovedTitle.
  ///
  /// In ar, this message translates to:
  /// **'العميل وافق على الحساب'**
  String get billApprovedTitle;

  /// No description provided for @billApprovedMessage.
  ///
  /// In ar, this message translates to:
  /// **'الحساب ده نهائي.'**
  String get billApprovedMessage;

  /// No description provided for @billObjectedMessage.
  ///
  /// In ar, this message translates to:
  /// **'عدّل الحساب، أو استنى لما يوافق عليه.'**
  String get billObjectedMessage;

  /// No description provided for @deliverTo.
  ///
  /// In ar, this message translates to:
  /// **'التوصيل إلى'**
  String get deliverTo;

  /// No description provided for @money.
  ///
  /// In ar, this message translates to:
  /// **'الفلوس'**
  String get money;

  /// No description provided for @itemsPrice.
  ///
  /// In ar, this message translates to:
  /// **'تمن الحاجات'**
  String get itemsPrice;

  /// No description provided for @serviceFee.
  ///
  /// In ar, this message translates to:
  /// **'رسوم الخدمة'**
  String get serviceFee;

  /// No description provided for @outstandingFee.
  ///
  /// In ar, this message translates to:
  /// **'رسم إلغاء قديم (للشركة)'**
  String get outstandingFee;

  /// No description provided for @outstandingFeeNote.
  ///
  /// In ar, this message translates to:
  /// **'حصّله من العميل مع الحساب، وهو من حق الشركة مش ليك.'**
  String get outstandingFeeNote;

  /// No description provided for @customerDiscount.
  ///
  /// In ar, this message translates to:
  /// **'خصم للعميل'**
  String get customerDiscount;

  /// No description provided for @customerDiscountNote.
  ///
  /// In ar, this message translates to:
  /// **'الخصم على الشركة مش عليك، وبيتحسبلك في محفظتك.'**
  String get customerDiscountNote;

  /// No description provided for @collectFromCustomer.
  ///
  /// In ar, this message translates to:
  /// **'تحصّل من العميل'**
  String get collectFromCustomer;

  /// No description provided for @totalNotSet.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي لسه ما اتحددش'**
  String get totalNotSet;

  /// No description provided for @items.
  ///
  /// In ar, this message translates to:
  /// **'الأصناف'**
  String get items;

  /// No description provided for @suggestReplacement.
  ///
  /// In ar, this message translates to:
  /// **'اقترح بديل'**
  String get suggestReplacement;

  /// No description provided for @orderTypeBuy.
  ///
  /// In ar, this message translates to:
  /// **'شراء حاجات'**
  String get orderTypeBuy;

  /// No description provided for @orderTypePickup.
  ///
  /// In ar, this message translates to:
  /// **'استلام أوردر'**
  String get orderTypePickup;

  /// No description provided for @orderTypeSend.
  ///
  /// In ar, this message translates to:
  /// **'توصيل حاجة'**
  String get orderTypeSend;

  /// No description provided for @orderTypeErrand.
  ///
  /// In ar, this message translates to:
  /// **'إيرند'**
  String get orderTypeErrand;

  /// No description provided for @startBuying.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الشراء'**
  String get startBuying;

  /// No description provided for @startPickup.
  ///
  /// In ar, this message translates to:
  /// **'رايح أستلم الأوردر'**
  String get startPickup;

  /// No description provided for @startSend.
  ///
  /// In ar, this message translates to:
  /// **'رايح أستلم الحاجة'**
  String get startSend;

  /// No description provided for @startTask.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ المهمة'**
  String get startTask;

  /// No description provided for @leaveAfterBuying.
  ///
  /// In ar, this message translates to:
  /// **'اشتريت كله، رايح للعميل'**
  String get leaveAfterBuying;

  /// No description provided for @leaveAfterPickup.
  ///
  /// In ar, this message translates to:
  /// **'استلمت الأوردر، رايح للعميل'**
  String get leaveAfterPickup;

  /// No description provided for @leaveAfterSend.
  ///
  /// In ar, this message translates to:
  /// **'استلمت الحاجة، رايح للمستلم'**
  String get leaveAfterSend;

  /// No description provided for @goingToCustomer.
  ///
  /// In ar, this message translates to:
  /// **'رايح للعميل'**
  String get goingToCustomer;

  /// No description provided for @statusAccepted.
  ///
  /// In ar, this message translates to:
  /// **'قبلته'**
  String get statusAccepted;

  /// No description provided for @statusPreparing.
  ///
  /// In ar, this message translates to:
  /// **'بيتجهّز'**
  String get statusPreparing;

  /// No description provided for @statusOnTheWay.
  ///
  /// In ar, this message translates to:
  /// **'في الطريق'**
  String get statusOnTheWay;

  /// No description provided for @statusDelivered.
  ///
  /// In ar, this message translates to:
  /// **'اتسلّم'**
  String get statusDelivered;

  /// No description provided for @statusCancelled.
  ///
  /// In ar, this message translates to:
  /// **'اتلغى'**
  String get statusCancelled;

  /// No description provided for @takenPhoto.
  ///
  /// In ar, this message translates to:
  /// **'الصورة اللي صوّرتها'**
  String get takenPhoto;

  /// No description provided for @changePhoto.
  ///
  /// In ar, this message translates to:
  /// **'استبدال الصورة'**
  String get changePhoto;

  /// No description provided for @enlargePhoto.
  ///
  /// In ar, this message translates to:
  /// **'كبّر {title}'**
  String enlargePhoto(String title);

  /// No description provided for @storePaidTitle.
  ///
  /// In ar, this message translates to:
  /// **'الحساب مدفوع، متدفعش حاجة للمحل'**
  String get storePaidTitle;

  /// No description provided for @storePaidWithFeeMessage.
  ///
  /// In ar, this message translates to:
  /// **'هتحصّل من العميل رسوم التوصيل ورسم الإلغاء القديم بس.'**
  String get storePaidWithFeeMessage;

  /// No description provided for @storePaidMessage.
  ///
  /// In ar, this message translates to:
  /// **'هتحصّل من العميل رسوم التوصيل بس.'**
  String get storePaidMessage;

  /// No description provided for @errorCameraPermission.
  ///
  /// In ar, this message translates to:
  /// **'الكاميرا مفتحتش. اتأكد من إعدادات الموبايل إنك سامح للتطبيق بيها'**
  String get errorCameraPermission;

  /// No description provided for @errorPhotoUploadFailed.
  ///
  /// In ar, this message translates to:
  /// **'الصورة متترفعتش، جرّب تاني'**
  String get errorPhotoUploadFailed;

  /// No description provided for @errorSubmitApplication.
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نبعت طلبك، جرّب تاني'**
  String get errorSubmitApplication;

  /// No description provided for @signupIncomplete.
  ///
  /// In ar, this message translates to:
  /// **'فيه حاجات ناقصة، كمّلها وابعت تاني'**
  String get signupIncomplete;

  /// No description provided for @signupTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل السواق'**
  String get signupTitle;

  /// No description provided for @idNameRequired.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسمك زي ما هو في البطاقة'**
  String get idNameRequired;

  /// No description provided for @idNameNotFull.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسمك بالكامل، زي البطاقة'**
  String get idNameNotFull;

  /// No description provided for @idNameLettersOnly.
  ///
  /// In ar, this message translates to:
  /// **'اكتب الاسم حروف بس'**
  String get idNameLettersOnly;

  /// No description provided for @idNameTooLong.
  ///
  /// In ar, this message translates to:
  /// **'الاسم طويل زيادة'**
  String get idNameTooLong;

  /// No description provided for @idName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم زي البطاقة'**
  String get idName;

  /// No description provided for @idNameHint.
  ///
  /// In ar, this message translates to:
  /// **'اسمك بالكامل'**
  String get idNameHint;

  /// No description provided for @signupDocumentsTitle.
  ///
  /// In ar, this message translates to:
  /// **'بعد كده هنطلب منك صور المستندات'**
  String get signupDocumentsTitle;

  /// No description provided for @signupDocumentsMessage.
  ///
  /// In ar, this message translates to:
  /// **'البطاقة من الوش والضهر، وصورة ليك. وكل ده بيتراجع من الإدارة قبل التفعيل.'**
  String get signupDocumentsMessage;

  /// No description provided for @signupNeedsTitle.
  ///
  /// In ar, this message translates to:
  /// **'اللي هتحتاجه في الخطوات الجاية'**
  String get signupNeedsTitle;

  /// No description provided for @signupNeedsId.
  ///
  /// In ar, this message translates to:
  /// **'البطاقة من الوش والضهر'**
  String get signupNeedsId;

  /// No description provided for @signupNeedsSelfie.
  ///
  /// In ar, this message translates to:
  /// **'صورة شخصية، ومستندات نوع التوصيل'**
  String get signupNeedsSelfie;

  /// No description provided for @signupNeedsTime.
  ///
  /// In ar, this message translates to:
  /// **'كله من الموبايل في 5 دقايق'**
  String get signupNeedsTime;

  /// No description provided for @photoAccepted.
  ///
  /// In ar, this message translates to:
  /// **'مقبولة، مش محتاجة تتصور تاني'**
  String get photoAccepted;

  /// No description provided for @photoTakenHidden.
  ///
  /// In ar, this message translates to:
  /// **'اتصورت، ومبنعرضهاش تاني عشان خصوصيتك'**
  String get photoTakenHidden;

  /// No description provided for @photoTaken.
  ///
  /// In ar, this message translates to:
  /// **'اتصورت'**
  String get photoTaken;

  /// No description provided for @takePhotoAgain.
  ///
  /// In ar, this message translates to:
  /// **'صوّر تاني'**
  String get takePhotoAgain;

  /// No description provided for @openCamera.
  ///
  /// In ar, this message translates to:
  /// **'افتح الكاميرا'**
  String get openCamera;

  /// No description provided for @photoStillUploading.
  ///
  /// In ar, this message translates to:
  /// **'استنى لحد ما {photo} تترفع'**
  String photoStillUploading(String photo);

  /// No description provided for @photoNotUploaded.
  ///
  /// In ar, this message translates to:
  /// **'{photo} متترفعتش، جرّب تاني'**
  String photoNotUploaded(String photo);

  /// No description provided for @photoNeededFirst.
  ///
  /// In ar, this message translates to:
  /// **'محتاجين {photo} الأول'**
  String photoNeededFirst(String photo);

  /// No description provided for @selfieTitle.
  ///
  /// In ar, this message translates to:
  /// **'صوّر نفسك دلوقتي'**
  String get selfieTitle;

  /// No description provided for @selfieSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'عشان نتأكد إن اللي بيسجّل هو صاحب البطاقة'**
  String get selfieSubtitle;

  /// No description provided for @idBackTitle.
  ///
  /// In ar, this message translates to:
  /// **'صوّر ضهر البطاقة'**
  String get idBackTitle;

  /// No description provided for @idBackSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'نفس الشروط، من غير ما تغطي حاجة'**
  String get idBackSubtitle;

  /// No description provided for @idFrontTitle.
  ///
  /// In ar, this message translates to:
  /// **'صوّر وش البطاقة'**
  String get idFrontTitle;

  /// No description provided for @idFrontSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'خليها واضحة ومفيش لمعة عليها'**
  String get idFrontSubtitle;

  /// No description provided for @selfieRulesTitle.
  ///
  /// In ar, this message translates to:
  /// **'قواعد الصورة'**
  String get selfieRulesTitle;

  /// No description provided for @selfieRuleFace.
  ///
  /// In ar, this message translates to:
  /// **'وشك كله يبان، في مكان منوّر'**
  String get selfieRuleFace;

  /// No description provided for @selfieRuleFilters.
  ///
  /// In ar, this message translates to:
  /// **'مفيش فلاتر ولا صور قديمة'**
  String get selfieRuleFilters;

  /// No description provided for @selfieRuleReview.
  ///
  /// In ar, this message translates to:
  /// **'الصورة بتتراجع مع البطاقة'**
  String get selfieRuleReview;

  /// No description provided for @idBackRulesTitle.
  ///
  /// In ar, this message translates to:
  /// **'خد بالك'**
  String get idBackRulesTitle;

  /// No description provided for @idBackRuleValid.
  ///
  /// In ar, this message translates to:
  /// **'البطاقة لازم تكون سارية مش منتهية'**
  String get idBackRuleValid;

  /// No description provided for @idBackRuleOriginal.
  ///
  /// In ar, this message translates to:
  /// **'مش بنقبل صورة شاشة أو نسخة مصوّرة'**
  String get idBackRuleOriginal;

  /// No description provided for @idBackRulePrivacy.
  ///
  /// In ar, this message translates to:
  /// **'بياناتك بتتشفّر ومحدش بيشوفها غير المراجعة'**
  String get idBackRulePrivacy;

  /// No description provided for @idFrontRulesTitle.
  ///
  /// In ar, this message translates to:
  /// **'إزاي تصوّرها صح'**
  String get idFrontRulesTitle;

  /// No description provided for @idFrontRuleSurface.
  ///
  /// In ar, this message translates to:
  /// **'حطها على سطح مستوي وإضاءة كويسة'**
  String get idFrontRuleSurface;

  /// No description provided for @idFrontRuleEdges.
  ///
  /// In ar, this message translates to:
  /// **'ممنوع قص الأطراف أو تغطية رقم البطاقة'**
  String get idFrontRuleEdges;

  /// No description provided for @idFrontRuleRetake.
  ///
  /// In ar, this message translates to:
  /// **'لو مش واضحة، هنطلب منك تعيدها'**
  String get idFrontRuleRetake;

  /// No description provided for @reviewMissingFirst.
  ///
  /// In ar, this message translates to:
  /// **'كمّل الحاجات الناقصة الأول'**
  String get reviewMissingFirst;

  /// No description provided for @reviewReadyTitle.
  ///
  /// In ar, this message translates to:
  /// **'كل حاجة جاهزة'**
  String get reviewReadyTitle;

  /// No description provided for @reviewMissingTitle.
  ///
  /// In ar, this message translates to:
  /// **'لسه فيه حاجات ناقصة'**
  String get reviewMissingTitle;

  /// No description provided for @reviewReadySubtitle.
  ///
  /// In ar, this message translates to:
  /// **'بص على بياناتك قبل ما تبعتها للإدارة'**
  String get reviewReadySubtitle;

  /// No description provided for @reviewCorrectSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'لو الاسم أو نوع التوصيل أو رقم اللوحة فيه غلط، دوس عليه وعدّله قبل ما تبعت'**
  String get reviewCorrectSubtitle;

  /// No description provided for @reviewMissingSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'دوس على كل حاجة ناقصة عشان تكمّلها'**
  String get reviewMissingSubtitle;

  /// No description provided for @sendForActivation.
  ///
  /// In ar, this message translates to:
  /// **'ابعت للتفعيل'**
  String get sendForActivation;

  /// No description provided for @mobile.
  ///
  /// In ar, this message translates to:
  /// **'الموبايل'**
  String get mobile;

  /// No description provided for @deliveryMethod.
  ///
  /// In ar, this message translates to:
  /// **'نوع التوصيل'**
  String get deliveryMethod;

  /// No description provided for @plateNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم اللوحة'**
  String get plateNumber;

  /// No description provided for @documents.
  ///
  /// In ar, this message translates to:
  /// **'المستندات'**
  String get documents;

  /// No description provided for @photoAcceptedShort.
  ///
  /// In ar, this message translates to:
  /// **'مقبولة'**
  String get photoAcceptedShort;

  /// No description provided for @afterSendingTitle.
  ///
  /// In ar, this message translates to:
  /// **'بعد الإرسال'**
  String get afterSendingTitle;

  /// No description provided for @afterSendingReview.
  ///
  /// In ar, this message translates to:
  /// **'الإدارة بتراجع بياناتك ومستنداتك'**
  String get afterSendingReview;

  /// No description provided for @afterSendingTime.
  ///
  /// In ar, this message translates to:
  /// **'المراجعة بتاخد لحد 24 ساعة'**
  String get afterSendingTime;

  /// No description provided for @afterSendingNotice.
  ///
  /// In ar, this message translates to:
  /// **'هيجيلك إشعار على الموبايل بالنتيجة'**
  String get afterSendingNotice;

  /// No description provided for @afterSendingMissing.
  ///
  /// In ar, this message translates to:
  /// **'لو في مستند ناقص، هنقولك ترفعه تاني'**
  String get afterSendingMissing;

  /// No description provided for @noOrdersYetTitle.
  ///
  /// In ar, this message translates to:
  /// **'مش هتستلم طلبات قبل التفعيل'**
  String get noOrdersYetTitle;

  /// No description provided for @noOrdersYetMessage.
  ///
  /// In ar, this message translates to:
  /// **'أول ما الإدارة توافق، الطلبات هتظهر لك على طول'**
  String get noOrdersYetMessage;

  /// No description provided for @missing.
  ///
  /// In ar, this message translates to:
  /// **'ناقص'**
  String get missing;

  /// No description provided for @vehicleMotorcycle.
  ///
  /// In ar, this message translates to:
  /// **'موتوسيكل بنزين'**
  String get vehicleMotorcycle;

  /// No description provided for @vehicleElectricMotorcycle.
  ///
  /// In ar, this message translates to:
  /// **'موتوسيكل كهربا'**
  String get vehicleElectricMotorcycle;

  /// No description provided for @vehicleScooter.
  ///
  /// In ar, this message translates to:
  /// **'سكوتر'**
  String get vehicleScooter;

  /// No description provided for @vehicleCar.
  ///
  /// In ar, this message translates to:
  /// **'عربية'**
  String get vehicleCar;

  /// No description provided for @vehicleBicycle.
  ///
  /// In ar, this message translates to:
  /// **'عجلة'**
  String get vehicleBicycle;

  /// No description provided for @vehicleOnFoot.
  ///
  /// In ar, this message translates to:
  /// **'مشي'**
  String get vehicleOnFoot;

  /// No description provided for @theMotorcycle.
  ///
  /// In ar, this message translates to:
  /// **'الموتوسيكل'**
  String get theMotorcycle;

  /// No description provided for @theCar.
  ///
  /// In ar, this message translates to:
  /// **'العربية'**
  String get theCar;

  /// No description provided for @theBicycle.
  ///
  /// In ar, this message translates to:
  /// **'العجلة'**
  String get theBicycle;

  /// No description provided for @theDelivery.
  ///
  /// In ar, this message translates to:
  /// **'التوصيل'**
  String get theDelivery;

  /// No description provided for @motorcycleNeeds.
  ///
  /// In ar, this message translates to:
  /// **'رخصة + صورة الموتوسيكل ورقم اللوحة'**
  String get motorcycleNeeds;

  /// No description provided for @carNeeds.
  ///
  /// In ar, this message translates to:
  /// **'رخصة + صورة العربية ورقم اللوحة'**
  String get carNeeds;

  /// No description provided for @electricMotorcycleNeeds.
  ///
  /// In ar, this message translates to:
  /// **'صورة الموتوسيكل بس، من غير رخصة'**
  String get electricMotorcycleNeeds;

  /// No description provided for @bicycleNeeds.
  ///
  /// In ar, this message translates to:
  /// **'صورة العجلة بس'**
  String get bicycleNeeds;

  /// No description provided for @nothingMoreNeeded.
  ///
  /// In ar, this message translates to:
  /// **'مفيش مستندات زيادة'**
  String get nothingMoreNeeded;

  /// No description provided for @photoOfVehicle.
  ///
  /// In ar, this message translates to:
  /// **'صورة {vehicle}'**
  String photoOfVehicle(String vehicle);

  /// No description provided for @idFrontHint.
  ///
  /// In ar, this message translates to:
  /// **'الاسم والرقم لازم يبانوا'**
  String get idFrontHint;

  /// No description provided for @idBackHint.
  ///
  /// In ar, this message translates to:
  /// **'الضهر لازم يبان كامل'**
  String get idBackHint;

  /// No description provided for @selfieHint.
  ///
  /// In ar, this message translates to:
  /// **'من غير نظارة شمس أو كاب'**
  String get selfieHint;

  /// No description provided for @licenseHint.
  ///
  /// In ar, this message translates to:
  /// **'صورة الرخصة سارية'**
  String get licenseHint;

  /// No description provided for @plateHint.
  ///
  /// In ar, this message translates to:
  /// **'رقم اللوحة لازم يبان واضح'**
  String get plateHint;

  /// No description provided for @bicycleHint.
  ///
  /// In ar, this message translates to:
  /// **'المركبة كلها باينة'**
  String get bicycleHint;

  /// No description provided for @signupIdTitle.
  ///
  /// In ar, this message translates to:
  /// **'صورة البطاقة'**
  String get signupIdTitle;

  /// No description provided for @signupSelfieTitle.
  ///
  /// In ar, this message translates to:
  /// **'صورة ليك'**
  String get signupSelfieTitle;

  /// No description provided for @signupVehicleTitle.
  ///
  /// In ar, this message translates to:
  /// **'بتوصّل بإيه؟'**
  String get signupVehicleTitle;

  /// No description provided for @vehicleDocuments.
  ///
  /// In ar, this message translates to:
  /// **'مستندات {vehicle}'**
  String vehicleDocuments(String vehicle);

  /// No description provided for @signupReviewTitle.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة وإرسال'**
  String get signupReviewTitle;

  /// No description provided for @signupLastStep.
  ///
  /// In ar, this message translates to:
  /// **'آخر خطوة'**
  String get signupLastStep;

  /// No description provided for @signupCorrection.
  ///
  /// In ar, this message translates to:
  /// **'تعديل البيانات'**
  String get signupCorrection;

  /// No description provided for @next.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get next;

  /// No description provided for @retakePhotosTitle.
  ///
  /// In ar, this message translates to:
  /// **'محتاجين منك تصوّر تاني'**
  String get retakePhotosTitle;

  /// No description provided for @plateRequired.
  ///
  /// In ar, this message translates to:
  /// **'اكتب رقم اللوحة'**
  String get plateRequired;

  /// No description provided for @plateInvalid.
  ///
  /// In ar, this message translates to:
  /// **'اكتب رقم اللوحة زي ما هو، مثلاً أ ب ج 1234'**
  String get plateInvalid;

  /// No description provided for @requiredDocuments.
  ///
  /// In ar, this message translates to:
  /// **'المطلوب: {documents}'**
  String requiredDocuments(String documents);

  /// No description provided for @continueToReview.
  ///
  /// In ar, this message translates to:
  /// **'كمّل للمراجعة'**
  String get continueToReview;

  /// No description provided for @plateExample.
  ///
  /// In ar, this message translates to:
  /// **'مثلاً أ ب ج 1234'**
  String get plateExample;

  /// No description provided for @platePhotoTitle.
  ///
  /// In ar, this message translates to:
  /// **'رقم اللوحة هو أهم حاجة في الصورة'**
  String get platePhotoTitle;

  /// No description provided for @platePhotoMessage.
  ///
  /// In ar, this message translates to:
  /// **'لو الرقم مش مقروء، المراجعة هترجعلك'**
  String get platePhotoMessage;

  /// No description provided for @onFootMessage.
  ///
  /// In ar, this message translates to:
  /// **'البطاقة وصورتك كفاية للتفعيل'**
  String get onFootMessage;

  /// No description provided for @uploadedSoFar.
  ///
  /// In ar, this message translates to:
  /// **'اللي اترفع'**
  String get uploadedSoFar;

  /// No description provided for @photoMissing.
  ///
  /// In ar, this message translates to:
  /// **'{photo} · ناقصة'**
  String photoMissing(String photo);

  /// No description provided for @onFootChangeTitle.
  ///
  /// In ar, this message translates to:
  /// **'تقدر تغيّر نوع المركبة'**
  String get onFootChangeTitle;

  /// No description provided for @onFootChangeMessage.
  ///
  /// In ar, this message translates to:
  /// **'ارجع واختار نوع تاني في أي وقت قبل ما تبعت طلبك'**
  String get onFootChangeMessage;

  /// No description provided for @vehicleRequired.
  ///
  /// In ar, this message translates to:
  /// **'اختار بتوصّل بإيه الأول'**
  String get vehicleRequired;

  /// No description provided for @waitForPhoto.
  ///
  /// In ar, this message translates to:
  /// **'استنى لحد ما الصورة تترفع'**
  String get waitForPhoto;

  /// No description provided for @chooseVehicle.
  ///
  /// In ar, this message translates to:
  /// **'اختار نوع التوصيل'**
  String get chooseVehicle;

  /// No description provided for @chooseVehicleSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'المستندات اللي هنطلبها بتتغير حسب اختيارك'**
  String get chooseVehicleSubtitle;

  /// No description provided for @vehicleChangeTitle.
  ///
  /// In ar, this message translates to:
  /// **'ممكن تغيّر نوع التوصيل قبل ما تبعت'**
  String get vehicleChangeTitle;

  /// No description provided for @vehicleChangeMessage.
  ///
  /// In ar, this message translates to:
  /// **'بس لازم ترفع مستندات النوع الجديد'**
  String get vehicleChangeMessage;

  /// No description provided for @locationForCustomerTitle.
  ///
  /// In ar, this message translates to:
  /// **'خلّي العميل يشوف مكانك'**
  String get locationForCustomerTitle;

  /// No description provided for @locationForCustomerMessage.
  ///
  /// In ar, this message translates to:
  /// **'العميل بيتابعك على الخريطة لحد ما الطلب يوصل، وبنوقف نبعتله مكانك أول ما الطلب يخلص. والإدارة بتشوف مكانك طول ما أنت أونلاين. كل ده والتطبيق مفتوح بس.'**
  String get locationForCustomerMessage;

  /// No description provided for @locationForOrdersTitle.
  ///
  /// In ar, this message translates to:
  /// **'شوف الأقرب ليك الأول'**
  String get locationForOrdersTitle;

  /// No description provided for @locationForOrdersMessage.
  ///
  /// In ar, this message translates to:
  /// **'محتاجين مكانك علشان نرتّب لك الطلبات من الأقرب للأبعد. والإدارة بتشوفه طول ما أنت أونلاين والتطبيق مفتوح.'**
  String get locationForOrdersMessage;

  /// No description provided for @openAppSettings.
  ///
  /// In ar, this message translates to:
  /// **'افتح إعدادات التطبيق'**
  String get openAppSettings;

  /// No description provided for @turnOnLocation.
  ///
  /// In ar, this message translates to:
  /// **'شغّل الموقع في الموبايل'**
  String get turnOnLocation;

  /// No description provided for @allowLocation.
  ///
  /// In ar, this message translates to:
  /// **'اسمح بالموقع'**
  String get allowLocation;

  /// No description provided for @frozenTitle.
  ///
  /// In ar, this message translates to:
  /// **'الحركات المتجمّدة'**
  String get frozenTitle;

  /// No description provided for @frozenEmpty.
  ///
  /// In ar, this message translates to:
  /// **'مفيش حركات متجمّدة'**
  String get frozenEmpty;

  /// No description provided for @settlementTitle.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل التسوية'**
  String get settlementTitle;

  /// No description provided for @settledEntries.
  ///
  /// In ar, this message translates to:
  /// **'الحركات اللي اتحاسبت'**
  String get settledEntries;

  /// No description provided for @settlementEmpty.
  ///
  /// In ar, this message translates to:
  /// **'مفيش حركات في التسوية دي'**
  String get settlementEmpty;

  /// No description provided for @thisWeek.
  ///
  /// In ar, this message translates to:
  /// **'الأسبوع ده'**
  String get thisWeek;

  /// No description provided for @thisMonth.
  ///
  /// In ar, this message translates to:
  /// **'الشهر ده'**
  String get thisMonth;

  /// No description provided for @all.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get all;

  /// No description provided for @statement.
  ///
  /// In ar, this message translates to:
  /// **'كشف الحساب'**
  String get statement;

  /// No description provided for @statementEmpty.
  ///
  /// In ar, this message translates to:
  /// **'مفيش حركات في المدة دي'**
  String get statementEmpty;

  /// No description provided for @walletAllTime.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي كل شغلك'**
  String get walletAllTime;

  /// No description provided for @earned.
  ///
  /// In ar, this message translates to:
  /// **'مستحقاتك'**
  String get earned;

  /// No description provided for @commission.
  ///
  /// In ar, this message translates to:
  /// **'العمولة'**
  String get commission;

  /// No description provided for @cashCollected.
  ///
  /// In ar, this message translates to:
  /// **'كاش حصّلته'**
  String get cashCollected;

  /// No description provided for @earnedNote.
  ///
  /// In ar, this message translates to:
  /// **'مستحقاتك فيها تمن الحاجات اللي دفعته للمحلات.'**
  String get earnedNote;

  /// No description provided for @walletAllTimeNote.
  ///
  /// In ar, this message translates to:
  /// **'دي أرقام من أول ما اشتغلت، ورصيدك بيتغيّر كمان بالتسويات.'**
  String get walletAllTimeNote;

  /// No description provided for @newestEntries.
  ///
  /// In ar, this message translates to:
  /// **'آخر الحركات'**
  String get newestEntries;

  /// No description provided for @walletEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'مفيش حركات لسه'**
  String get walletEmptyTitle;

  /// No description provided for @walletEmptyMessage.
  ///
  /// In ar, this message translates to:
  /// **'أول ما تخلّص طلب أو خدمة هيظهر حسابها هنا.'**
  String get walletEmptyMessage;

  /// No description provided for @balanceOwedTitle.
  ///
  /// In ar, this message translates to:
  /// **'عليك للشركة'**
  String get balanceOwedTitle;

  /// No description provided for @balanceOwedMessage.
  ///
  /// In ar, this message translates to:
  /// **'دي فلوس للشركة معاك، لسه ما اتسوّتش.'**
  String get balanceOwedMessage;

  /// No description provided for @balanceDueTitle.
  ///
  /// In ar, this message translates to:
  /// **'ليك عند الشركة'**
  String get balanceDueTitle;

  /// No description provided for @balanceDueMessage.
  ///
  /// In ar, this message translates to:
  /// **'دي فلوس الشركة لسه هتدهالك.'**
  String get balanceDueMessage;

  /// No description provided for @balanceZeroTitle.
  ///
  /// In ar, this message translates to:
  /// **'حسابك خالص'**
  String get balanceZeroTitle;

  /// No description provided for @balanceZeroMessage.
  ///
  /// In ar, this message translates to:
  /// **'مفيش فلوس عليك ولا ليك.'**
  String get balanceZeroMessage;

  /// No description provided for @frozenCardTitle.
  ///
  /// In ar, this message translates to:
  /// **'في حركات متجمّدة'**
  String get frozenCardTitle;

  /// No description provided for @frozenCardNote.
  ///
  /// In ar, this message translates to:
  /// **'مش هتدخل في التسوية لحد ما الشركة تراجعها.'**
  String get frozenCardNote;

  /// No description provided for @frozenCardAction.
  ///
  /// In ar, this message translates to:
  /// **'شوفها وشوف السبب'**
  String get frozenCardAction;

  /// No description provided for @weekSettlement.
  ///
  /// In ar, this message translates to:
  /// **'تسوية أسبوع'**
  String get weekSettlement;

  /// No description provided for @balanceCorrection.
  ///
  /// In ar, this message translates to:
  /// **'تصحيح في الرصيد'**
  String get balanceCorrection;

  /// No description provided for @frozen.
  ///
  /// In ar, this message translates to:
  /// **'متجمّد'**
  String get frozen;

  /// No description provided for @freezeReason.
  ///
  /// In ar, this message translates to:
  /// **'سبب التجميد: {reason}'**
  String freezeReason(String reason);

  /// No description provided for @reasonOf.
  ///
  /// In ar, this message translates to:
  /// **'السبب: {reason}'**
  String reasonOf(String reason);

  /// No description provided for @correctionAdded.
  ///
  /// In ar, this message translates to:
  /// **'لصالحك: اتضاف لرصيدك {amount}'**
  String correctionAdded(String amount);

  /// No description provided for @correctionTaken.
  ///
  /// In ar, this message translates to:
  /// **'عليك: اتخصم من رصيدك {amount}'**
  String correctionTaken(String amount);

  /// No description provided for @correctionReason.
  ///
  /// In ar, this message translates to:
  /// **'سبب التصحيح: {reason}'**
  String correctionReason(String reason);

  /// No description provided for @dateRange.
  ///
  /// In ar, this message translates to:
  /// **'من {start} لـ {end}'**
  String dateRange(String start, String end);

  /// No description provided for @settlementYouPaid.
  ///
  /// In ar, this message translates to:
  /// **'إنت دفعت للشركة {amount}'**
  String settlementYouPaid(String amount);

  /// No description provided for @settlementCompanyPaid.
  ///
  /// In ar, this message translates to:
  /// **'الشركة دفعتلك {amount}'**
  String settlementCompanyPaid(String amount);

  /// No description provided for @settlementNothingOwed.
  ///
  /// In ar, this message translates to:
  /// **'مكانش في فلوس مستحقة على حد'**
  String get settlementNothingOwed;

  /// No description provided for @paymentReference.
  ///
  /// In ar, this message translates to:
  /// **'رقم العملية'**
  String get paymentReference;

  /// No description provided for @seeSettlementEntries.
  ///
  /// In ar, this message translates to:
  /// **'شوف حركات التسوية'**
  String get seeSettlementEntries;

  /// No description provided for @errorWalletDebt.
  ///
  /// In ar, this message translates to:
  /// **'عليك {amount} للشركة. سدّدهم من المحفظة علشان تستقبل طلبات جديدة'**
  String errorWalletDebt(String amount);

  /// No description provided for @errorWalletDebtUnknown.
  ///
  /// In ar, this message translates to:
  /// **'عليك فلوس للشركة. سدّدها من المحفظة علشان تستقبل طلبات جديدة'**
  String get errorWalletDebtUnknown;

  /// No description provided for @errorAccountBusy.
  ///
  /// In ar, this message translates to:
  /// **'لسه عندك شغل مفتوح، خلّصه الأول وجرّب تاني'**
  String get errorAccountBusy;

  /// No description provided for @debtStopsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الطلبات الجديدة واقفة عندك'**
  String get debtStopsTitle;

  /// No description provided for @debtStopsMessage.
  ///
  /// In ar, this message translates to:
  /// **'عليك {amount} للشركة. سدّدهم علشان تستقبل طلبات جديدة تاني. الطلبات اللي معاك كمّلها عادي.'**
  String debtStopsMessage(String amount);

  /// No description provided for @payDebt.
  ///
  /// In ar, this message translates to:
  /// **'سدّد المديونية'**
  String get payDebt;

  /// No description provided for @debtNotice.
  ///
  /// In ar, this message translates to:
  /// **'عليك {amount} للشركة. لو المبلغ وصل {limit}، الطلبات الجديدة هتقف لحد ما تسدّد.'**
  String debtNotice(String amount, String limit);

  /// No description provided for @debtNoticeNoLimit.
  ///
  /// In ar, this message translates to:
  /// **'عليك {amount} للشركة، سدّدهم علشان الطلبات الجديدة ما تقفش.'**
  String debtNoticeNoLimit(String amount);

  /// No description provided for @bonus.
  ///
  /// In ar, this message translates to:
  /// **'مكافأة'**
  String get bonus;

  /// No description provided for @walletDeposit.
  ///
  /// In ar, this message translates to:
  /// **'شحن المحفظة'**
  String get walletDeposit;

  /// No description provided for @depositNoteOf.
  ///
  /// In ar, this message translates to:
  /// **'الملاحظة: {note}'**
  String depositNoteOf(String note);

  /// No description provided for @depositPayTo.
  ///
  /// In ar, this message translates to:
  /// **'ادفع على'**
  String get depositPayTo;

  /// No description provided for @depositHowTitle.
  ///
  /// In ar, this message translates to:
  /// **'المسؤول بيراجع الطلب الأول'**
  String get depositHowTitle;

  /// No description provided for @depositHowMessage.
  ///
  /// In ar, this message translates to:
  /// **'بعد الموافقة، المبلغ بيسدّد اللي عليك الأول، والباقي بيفضل رصيد ليك للعمولات الجاية.'**
  String get depositHowMessage;

  /// No description provided for @depositAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ اللي دفعته بالجنيه'**
  String get depositAmount;

  /// No description provided for @depositAmountHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلاً: 100'**
  String get depositAmountHint;

  /// No description provided for @depositAmountInvalid.
  ///
  /// In ar, this message translates to:
  /// **'اكتب مبلغ صحيح أكبر من صفر'**
  String get depositAmountInvalid;

  /// No description provided for @depositAmountTooBig.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ ده أكبر من المسموح'**
  String get depositAmountTooBig;

  /// No description provided for @depositNote.
  ///
  /// In ar, this message translates to:
  /// **'دفعت إزاي؟'**
  String get depositNote;

  /// No description provided for @depositNoteHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلاً: تحويل من رقم محفظتي'**
  String get depositNoteHint;

  /// No description provided for @depositNoteMissing.
  ///
  /// In ar, this message translates to:
  /// **'اكتب دفعت إزاي'**
  String get depositNoteMissing;

  /// No description provided for @depositPhoto.
  ///
  /// In ar, this message translates to:
  /// **'صورة إثبات الدفع'**
  String get depositPhoto;

  /// No description provided for @depositPhotoHint.
  ///
  /// In ar, this message translates to:
  /// **'صورة التحويل أو الإيصال، والمبلغ والتاريخ ظاهرين'**
  String get depositPhotoHint;

  /// No description provided for @depositPhotoFirst.
  ///
  /// In ar, this message translates to:
  /// **'ضيف صورة إثبات الدفع الأول'**
  String get depositPhotoFirst;

  /// No description provided for @depositFromCamera.
  ///
  /// In ar, this message translates to:
  /// **'صوّر بالكاميرا'**
  String get depositFromCamera;

  /// No description provided for @depositFromGallery.
  ///
  /// In ar, this message translates to:
  /// **'اختار من الصور'**
  String get depositFromGallery;

  /// No description provided for @depositSend.
  ///
  /// In ar, this message translates to:
  /// **'ابعت الطلب'**
  String get depositSend;

  /// No description provided for @depositSentToast.
  ///
  /// In ar, this message translates to:
  /// **'طلبك وصل، والمسؤول هيراجعه'**
  String get depositSentToast;

  /// No description provided for @depositRequests.
  ///
  /// In ar, this message translates to:
  /// **'طلبات الشحن'**
  String get depositRequests;

  /// No description provided for @depositRequestsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'مفيش طلبات شحن لسه'**
  String get depositRequestsEmpty;

  /// No description provided for @depositPending.
  ///
  /// In ar, this message translates to:
  /// **'بيتراجع'**
  String get depositPending;

  /// No description provided for @depositApproved.
  ///
  /// In ar, this message translates to:
  /// **'اتوافق عليه'**
  String get depositApproved;

  /// No description provided for @depositRejected.
  ///
  /// In ar, this message translates to:
  /// **'اترفض'**
  String get depositRejected;

  /// No description provided for @depositRejectedWhy.
  ///
  /// In ar, this message translates to:
  /// **'سبب الرفض: {reason}'**
  String depositRejectedWhy(String reason);

  /// No description provided for @errorSendDeposit.
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نبعت طلب الشحن، جرّب تاني'**
  String get errorSendDeposit;

  /// No description provided for @errorDepositPhotoUsed.
  ///
  /// In ar, this message translates to:
  /// **'الصورة دي مستخدمة في طلب شحن تاني. ضيف صورة إثبات الدفعة دي'**
  String get errorDepositPhotoUsed;

  /// No description provided for @errorDepositSavedBefore.
  ///
  /// In ar, this message translates to:
  /// **'ممكن تكون أول محاولة اتسجّلت ببيانات تانية. راجع طلبات الشحن تحت قبل ما تبعت تاني'**
  String get errorDepositSavedBefore;

  /// No description provided for @errorLoadDeposits.
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نحمّل طلبات الشحن دلوقتي'**
  String get errorLoadDeposits;

  /// No description provided for @earningsTitle.
  ///
  /// In ar, this message translates to:
  /// **'أرباحك'**
  String get earningsTitle;

  /// No description provided for @lastYear.
  ///
  /// In ar, this message translates to:
  /// **'آخر سنة'**
  String get lastYear;

  /// No description provided for @earningsNet.
  ///
  /// In ar, this message translates to:
  /// **'صافي ربحك'**
  String get earningsNet;

  /// No description provided for @earningsOrders.
  ///
  /// In ar, this message translates to:
  /// **'طلبات خلّصتها'**
  String get earningsOrders;

  /// No description provided for @earningsErrands.
  ///
  /// In ar, this message translates to:
  /// **'خدمات خلّصتها'**
  String get earningsErrands;

  /// No description provided for @earningsDeliveryFees.
  ///
  /// In ar, this message translates to:
  /// **'التوصيل'**
  String get earningsDeliveryFees;

  /// No description provided for @earningsErrandsTotal.
  ///
  /// In ar, this message translates to:
  /// **'الخدمات'**
  String get earningsErrandsTotal;

  /// No description provided for @earningsBonuses.
  ///
  /// In ar, this message translates to:
  /// **'المكافآت'**
  String get earningsBonuses;

  /// No description provided for @earningsCommission.
  ///
  /// In ar, this message translates to:
  /// **'عمولة التطبيق (بتتخصم)'**
  String get earningsCommission;

  /// No description provided for @earningsNote.
  ///
  /// In ar, this message translates to:
  /// **'من غير تمن الحاجات اللي دفعته للمحلات.'**
  String get earningsNote;

  /// No description provided for @earningsJobs.
  ///
  /// In ar, this message translates to:
  /// **'الشغل اللي خلّصته'**
  String get earningsJobs;

  /// No description provided for @earningsJobsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'مفيش شغل خلص في المدة دي'**
  String get earningsJobsEmpty;

  /// No description provided for @missingConfigTitle.
  ///
  /// In ar, this message translates to:
  /// **'النسخة دي ناقصها إعدادات Firebase'**
  String get missingConfigTitle;

  /// No description provided for @missingConfigMessage.
  ///
  /// In ar, this message translates to:
  /// **'مش هينفع تسجّل دخولك منها. نزّل نسخة تانية أو كلّم اللي بعتهالك.'**
  String get missingConfigMessage;

  /// No description provided for @priceInPounds.
  ///
  /// In ar, this message translates to:
  /// **'{amount} ج.م'**
  String priceInPounds(String amount);

  /// No description provided for @timeMorning.
  ///
  /// In ar, this message translates to:
  /// **'{time} ص'**
  String timeMorning(String time);

  /// No description provided for @timeEvening.
  ///
  /// In ar, this message translates to:
  /// **'{time} م'**
  String timeEvening(String time);

  /// No description provided for @dayAndTime.
  ///
  /// In ar, this message translates to:
  /// **'{day} {time}'**
  String dayAndTime(String day, String time);

  /// No description provided for @uploadingPhoto.
  ///
  /// In ar, this message translates to:
  /// **'بنرفع الصورة... {percent}'**
  String uploadingPhoto(String percent);

  /// No description provided for @frozenOwed.
  ///
  /// In ar, this message translates to:
  /// **'من رصيدك {amount} عليك متجمّدين.'**
  String frozenOwed(String amount);

  /// No description provided for @frozenDue.
  ///
  /// In ar, this message translates to:
  /// **'من رصيدك {amount} ليك متجمّدين.'**
  String frozenDue(String amount);

  /// No description provided for @signupSideFront.
  ///
  /// In ar, this message translates to:
  /// **'الوش'**
  String get signupSideFront;

  /// No description provided for @signupSideBack.
  ///
  /// In ar, this message translates to:
  /// **'الضهر'**
  String get signupSideBack;

  /// No description provided for @signupStep.
  ///
  /// In ar, this message translates to:
  /// **'خطوة {number} من {count}'**
  String signupStep(int number, int count);

  /// No description provided for @signupStepOfSide.
  ///
  /// In ar, this message translates to:
  /// **'خطوة {number} من {count} · {side}'**
  String signupStepOfSide(int number, int count, String side);

  /// No description provided for @filterOrders.
  ///
  /// In ar, this message translates to:
  /// **'الطلبات'**
  String get filterOrders;

  /// No description provided for @online.
  ///
  /// In ar, this message translates to:
  /// **'أونلاين'**
  String get online;

  /// No description provided for @offline.
  ///
  /// In ar, this message translates to:
  /// **'أوفلاين'**
  String get offline;

  /// No description provided for @onlineHint.
  ///
  /// In ar, this message translates to:
  /// **'بتستقبل الطلبات والخدمات الجديدة، والإدارة بتشوف مكانك طول ما أنت أونلاين والتطبيق مفتوح'**
  String get onlineHint;

  /// No description provided for @offlineHint.
  ///
  /// In ar, this message translates to:
  /// **'مش هيجيلك طلبات جديدة، وطلباتك الشغالة مكملة عادي'**
  String get offlineHint;

  /// No description provided for @offlineTitle.
  ///
  /// In ar, this message translates to:
  /// **'أنت أوفلاين دلوقتي'**
  String get offlineTitle;

  /// No description provided for @offlineMessage.
  ///
  /// In ar, this message translates to:
  /// **'ارجع أونلاين عشان تشوف الطلبات والخدمات الجديدة'**
  String get offlineMessage;

  /// No description provided for @goOnline.
  ///
  /// In ar, this message translates to:
  /// **'ارجع أونلاين'**
  String get goOnline;

  /// No description provided for @newOrderTitle.
  ///
  /// In ar, this message translates to:
  /// **'طلب جديد متاح'**
  String get newOrderTitle;

  /// No description provided for @errorSaveChoice.
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نحفظ اختيارك، جرّب تاني'**
  String get errorSaveChoice;

  /// No description provided for @language.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get language;

  /// No description provided for @languageArabic.
  ///
  /// In ar, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @languageEnglish.
  ///
  /// In ar, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @support.
  ///
  /// In ar, this message translates to:
  /// **'الدعم'**
  String get support;

  /// No description provided for @talkToSupport.
  ///
  /// In ar, this message translates to:
  /// **'كلّم الدعم'**
  String get talkToSupport;

  /// No description provided for @supportContacts.
  ///
  /// In ar, this message translates to:
  /// **'بيانات التواصل'**
  String get supportContacts;

  /// No description provided for @gebhaTeam.
  ///
  /// In ar, this message translates to:
  /// **'فريق جبها'**
  String get gebhaTeam;

  /// No description provided for @supportEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'أهلًا بيك! نقدر نساعدك في إيه؟'**
  String get supportEmptyTitle;

  /// No description provided for @supportEmptyMessage.
  ///
  /// In ar, this message translates to:
  /// **'اكتب سؤالك أو مشكلتك، وفريق جبها هيرد عليك هنا.'**
  String get supportEmptyMessage;

  /// No description provided for @supportClosedNote.
  ///
  /// In ar, this message translates to:
  /// **'المحادثة دي خلصت، فبقت للقراءة بس'**
  String get supportClosedNote;

  /// No description provided for @newSupportChat.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ محادثة جديدة'**
  String get newSupportChat;

  /// No description provided for @supportHint.
  ///
  /// In ar, this message translates to:
  /// **'لو في مشكلة كلّمنا. بيانات التواصل في موقعنا، اضغط على أي سطر علشان تنسخه.'**
  String get supportHint;

  /// No description provided for @supportPhone.
  ///
  /// In ar, this message translates to:
  /// **'رقم الدعم'**
  String get supportPhone;

  /// No description provided for @supportEmail.
  ///
  /// In ar, this message translates to:
  /// **'إيميل الدعم'**
  String get supportEmail;

  /// No description provided for @supportWebsite.
  ///
  /// In ar, this message translates to:
  /// **'موقع جبها'**
  String get supportWebsite;

  /// No description provided for @copied.
  ///
  /// In ar, this message translates to:
  /// **'اتنسخ'**
  String get copied;

  /// No description provided for @nextToPlace.
  ///
  /// In ar, this message translates to:
  /// **'جنب {place}'**
  String nextToPlace(String place);

  /// No description provided for @routeTitle.
  ///
  /// In ar, this message translates to:
  /// **'خط سيرك'**
  String get routeTitle;

  /// No description provided for @refreshRoute.
  ///
  /// In ar, this message translates to:
  /// **'رتّب المحلات من مكاني دلوقتي'**
  String get refreshRoute;

  /// No description provided for @routeRefreshed.
  ///
  /// In ar, this message translates to:
  /// **'رتبنالك أقصر طريق من مكانك دلوقتي'**
  String get routeRefreshed;

  /// No description provided for @routeRefreshedNoPlace.
  ///
  /// In ar, this message translates to:
  /// **'مش عارفين مكانك دلوقتي، فرتبنا المحلات لحد العميل بس'**
  String get routeRefreshedNoPlace;

  /// No description provided for @routeLineNote.
  ///
  /// In ar, this message translates to:
  /// **'الخط بيوضح الترتيب بس، مش الشوارع'**
  String get routeLineNote;

  /// No description provided for @routeTotal.
  ///
  /// In ar, this message translates to:
  /// **'الطريق كله حوالي {distance}'**
  String routeTotal(String distance);

  /// No description provided for @stopFromYou.
  ///
  /// In ar, this message translates to:
  /// **'حوالي {distance} من مكانك'**
  String stopFromYou(String distance);

  /// No description provided for @stopFromLast.
  ///
  /// In ar, this message translates to:
  /// **'حوالي {distance} من اللي قبله'**
  String stopFromLast(String distance);

  /// No description provided for @shopOrdinal.
  ///
  /// In ar, this message translates to:
  /// **'{number, select, 1{أول محل} 2{تاني محل} 3{تالت محل} 4{رابع محل} 5{خامس محل} 6{سادس محل} 7{سابع محل} other{محل رقم {number}}}'**
  String shopOrdinal(String number);

  /// No description provided for @customerHome.
  ///
  /// In ar, this message translates to:
  /// **'بيت العميل'**
  String get customerHome;

  /// No description provided for @nextStop.
  ///
  /// In ar, this message translates to:
  /// **'المحطة الجاية'**
  String get nextStop;

  /// No description provided for @stopVisited.
  ///
  /// In ar, this message translates to:
  /// **'خلصته'**
  String get stopVisited;

  /// No description provided for @markStop.
  ///
  /// In ar, this message translates to:
  /// **'خلصت المحل ده'**
  String get markStop;

  /// No description provided for @unmarkStop.
  ///
  /// In ar, this message translates to:
  /// **'لسه مخلصتوش'**
  String get unmarkStop;

  /// No description provided for @stopWithoutPlace.
  ///
  /// In ar, this message translates to:
  /// **'مكانه مش متحدد على الخريطة، امشي بالعنوان'**
  String get stopWithoutPlace;

  /// No description provided for @directions.
  ///
  /// In ar, this message translates to:
  /// **'اتجاهات'**
  String get directions;

  /// No description provided for @openWholeRoute.
  ///
  /// In ar, this message translates to:
  /// **'افتح المسار كله'**
  String get openWholeRoute;

  /// No description provided for @openNextStop.
  ///
  /// In ar, this message translates to:
  /// **'افتح طريق المحطة الجاية'**
  String get openNextStop;

  /// No description provided for @zoomIn.
  ///
  /// In ar, this message translates to:
  /// **'قرّب الخريطة'**
  String get zoomIn;

  /// No description provided for @zoomOut.
  ///
  /// In ar, this message translates to:
  /// **'بعّد الخريطة'**
  String get zoomOut;

  /// No description provided for @showWholeRoute.
  ///
  /// In ar, this message translates to:
  /// **'اعرض المسار كله'**
  String get showWholeRoute;

  /// No description provided for @yourPlace.
  ///
  /// In ar, this message translates to:
  /// **'مكانك'**
  String get yourPlace;

  /// No description provided for @shopCount.
  ///
  /// In ar, this message translates to:
  /// **'عدد المحلات'**
  String get shopCount;

  /// No description provided for @shopsDistance.
  ///
  /// In ar, this message translates to:
  /// **'المشوار على المحلات'**
  String get shopsDistance;

  /// No description provided for @addProfilePhoto.
  ///
  /// In ar, this message translates to:
  /// **'ضيف صورتك'**
  String get addProfilePhoto;

  /// No description provided for @changeProfilePhoto.
  ///
  /// In ar, this message translates to:
  /// **'غيّر صورتك'**
  String get changeProfilePhoto;

  /// No description provided for @removeProfilePhoto.
  ///
  /// In ar, this message translates to:
  /// **'شيل الصورة'**
  String get removeProfilePhoto;

  /// No description provided for @profilePhotoCamera.
  ///
  /// In ar, this message translates to:
  /// **'صوّر بالكاميرا'**
  String get profilePhotoCamera;

  /// No description provided for @profilePhotoGallery.
  ///
  /// In ar, this message translates to:
  /// **'اختار من الصور'**
  String get profilePhotoGallery;

  /// No description provided for @editProfile.
  ///
  /// In ar, this message translates to:
  /// **'تعديل بياناتي'**
  String get editProfile;

  /// No description provided for @reviewedDetailsNote.
  ///
  /// In ar, this message translates to:
  /// **'الاسم والرقم اتراجعوا مع مستنداتك. لو فيهم غلط كلّم الدعم.'**
  String get reviewedDetailsNote;

  /// No description provided for @yourPhoto.
  ///
  /// In ar, this message translates to:
  /// **'صورتك'**
  String get yourPhoto;

  /// No description provided for @savingPhoto.
  ///
  /// In ar, this message translates to:
  /// **'بنحفظ صورتك'**
  String get savingPhoto;

  /// No description provided for @errorSavePhoto.
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نحفظ صورتك، جرّب تاني'**
  String get errorSavePhoto;

  /// No description provided for @errorRemovePhoto.
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نشيل صورتك، جرّب تاني'**
  String get errorRemovePhoto;

  /// No description provided for @errorOpenGallery.
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نفتح الصور، اتأكد إنك سمحت للتطبيق بيها'**
  String get errorOpenGallery;

  /// No description provided for @fleetSessionEnded.
  ///
  /// In ar, this message translates to:
  /// **'دخولك على الموبايل ده انتهى. لو ورديتك لسه شغالة، اطلب كود جديد من الإدارة'**
  String get fleetSessionEnded;

  /// No description provided for @fleetDrivers.
  ///
  /// In ar, this message translates to:
  /// **'مناديب جبها'**
  String get fleetDrivers;

  /// No description provided for @shiftCode.
  ///
  /// In ar, this message translates to:
  /// **'كود الوردية'**
  String get shiftCode;

  /// No description provided for @shiftCodeHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب الكود اللي خدته من الإدارة عشان تبدأ ورديتك'**
  String get shiftCodeHint;

  /// No description provided for @shiftCodeEnter.
  ///
  /// In ar, this message translates to:
  /// **'ادخل الوردية'**
  String get shiftCodeEnter;

  /// No description provided for @shiftCodeOnceTitle.
  ///
  /// In ar, this message translates to:
  /// **'الكود بيشتغل مرة واحدة'**
  String get shiftCodeOnceTitle;

  /// No description provided for @shiftCodeOnceMessage.
  ///
  /// In ar, this message translates to:
  /// **'ومدته قصيرة. لو انتهى أو مش شغال، اطلب كود جديد من الإدارة'**
  String get shiftCodeOnceMessage;

  /// No description provided for @errorShiftCode.
  ///
  /// In ar, this message translates to:
  /// **'الكود مش شغال، راجعه أو اطلب كود جديد من الإدارة'**
  String get errorShiftCode;

  /// No description provided for @errorShiftCodeTriesLeft.
  ///
  /// In ar, this message translates to:
  /// **'{left, plural, =0{الكود مش شغال، والمحاولات خلصت. اطلب كود جديد من الإدارة} =1{الكود مش شغال، راجعه. فاضل لك محاولة واحدة} =2{الكود مش شغال، راجعه. فاضل لك محاولتين} few{الكود مش شغال، راجعه. فاضل لك {left} محاولات} other{الكود مش شغال، راجعه. فاضل لك {left} محاولة}}'**
  String errorShiftCodeTriesLeft(int left);

  /// No description provided for @errorShiftCodeLocked.
  ///
  /// In ar, this message translates to:
  /// **'كتبت أكواد غلط كتير، استنى شوية وجرّب تاني'**
  String get errorShiftCodeLocked;

  /// No description provided for @errorShiftCodeLockedUntil.
  ///
  /// In ar, this message translates to:
  /// **'كتبت أكواد غلط كتير، جرّب تاني الساعة {time}'**
  String errorShiftCodeLockedUntil(String time);

  /// No description provided for @errorFleetOff.
  ///
  /// In ar, this message translates to:
  /// **'خدمة مناديب جبها مقفولة دلوقتي، كلّم الإدارة'**
  String get errorFleetOff;

  /// No description provided for @errorOpenOrder.
  ///
  /// In ar, this message translates to:
  /// **'معاك طلب لسه مفتوح، خلّصه الأول وبعدين سلّم المركبة'**
  String get errorOpenOrder;

  /// No description provided for @errorShiftChanged.
  ///
  /// In ar, this message translates to:
  /// **'حالة الوردية اتغيّرت، راجع آخر حالة'**
  String get errorShiftChanged;

  /// No description provided for @errorShiftPhotoMissing.
  ///
  /// In ar, this message translates to:
  /// **'فيه صورة ناقصة، صوّرها وابعت تاني'**
  String get errorShiftPhotoMissing;

  /// No description provided for @errorPhotosUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'رفع الصور مش متاح دلوقتي، كلّم الإدارة'**
  String get errorPhotosUnavailable;

  /// No description provided for @errorOdometerLow.
  ///
  /// In ar, this message translates to:
  /// **'قراءة العداد أقل من آخر قراءة ({km})، راجعها'**
  String errorOdometerLow(String km);

  /// No description provided for @errorOdometerJump.
  ///
  /// In ar, this message translates to:
  /// **'قراءة العداد بعيدة عن آخر قراءة ({km})، راجعها وأكدها'**
  String errorOdometerJump(String km);

  /// No description provided for @errorOdometerWrong.
  ///
  /// In ar, this message translates to:
  /// **'راجع قراءة العداد'**
  String get errorOdometerWrong;

  /// No description provided for @myShift.
  ///
  /// In ar, this message translates to:
  /// **'ورديتي'**
  String get myShift;

  /// No description provided for @shiftSettings.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get shiftSettings;

  /// No description provided for @shiftAwaitingPickup.
  ///
  /// In ar, this message translates to:
  /// **'مستنيين تستلم المركبة'**
  String get shiftAwaitingPickup;

  /// No description provided for @shiftActive.
  ///
  /// In ar, this message translates to:
  /// **'ورديتك شغالة'**
  String get shiftActive;

  /// No description provided for @shiftReturning.
  ///
  /// In ar, this message translates to:
  /// **'بتسلّم المركبة'**
  String get shiftReturning;

  /// No description provided for @shiftSettling.
  ///
  /// In ar, this message translates to:
  /// **'ورديتك بتتراجع'**
  String get shiftSettling;

  /// No description provided for @shiftClosed.
  ///
  /// In ar, this message translates to:
  /// **'الإدارة قفلت ورديتك. لورديتك الجاية هتاخد كود جديد'**
  String get shiftClosed;

  /// No description provided for @shiftCancelled.
  ///
  /// In ar, this message translates to:
  /// **'الوردية دي اتلغت. كلّم الإدارة لو محتاج كود جديد'**
  String get shiftCancelled;

  /// No description provided for @shiftNextPickup.
  ///
  /// In ar, this message translates to:
  /// **'الخطوة الجاية: تصوّر العداد والبنزين والمركبة من كل ناحية، وتأكد الاستلام'**
  String get shiftNextPickup;

  /// No description provided for @shiftNextWork.
  ///
  /// In ar, this message translates to:
  /// **'لما تخلّص شغلك، افتح الإعدادات واضغط «تسليم المركبة»'**
  String get shiftNextWork;

  /// No description provided for @shiftNextReturn.
  ///
  /// In ar, this message translates to:
  /// **'الخطوة الجاية: تركن المركبة، وتصوّرها هي والعداد والبنزين، وتأكد التسليم'**
  String get shiftNextReturn;

  /// No description provided for @shiftNextReview.
  ///
  /// In ar, this message translates to:
  /// **'سلّمت المركبة، والإدارة بتراجعها. هتخرج لوحدك لما الوردية تتقفل'**
  String get shiftNextReview;

  /// No description provided for @shiftStepPickup.
  ///
  /// In ar, this message translates to:
  /// **'استلام المركبة'**
  String get shiftStepPickup;

  /// No description provided for @shiftStepWork.
  ///
  /// In ar, this message translates to:
  /// **'الشغل'**
  String get shiftStepWork;

  /// No description provided for @shiftStepReturn.
  ///
  /// In ar, this message translates to:
  /// **'تسليم المركبة'**
  String get shiftStepReturn;

  /// No description provided for @shiftStepReview.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة الإدارة'**
  String get shiftStepReview;

  /// No description provided for @shiftStepDone.
  ///
  /// In ar, this message translates to:
  /// **'خلص'**
  String get shiftStepDone;

  /// No description provided for @shiftStepNow.
  ///
  /// In ar, this message translates to:
  /// **'دلوقتي'**
  String get shiftStepNow;

  /// No description provided for @shiftStepLater.
  ///
  /// In ar, this message translates to:
  /// **'بعدين'**
  String get shiftStepLater;

  /// No description provided for @shiftVehicle.
  ///
  /// In ar, this message translates to:
  /// **'المركبة'**
  String get shiftVehicle;

  /// No description provided for @shiftVehicleType.
  ///
  /// In ar, this message translates to:
  /// **'النوع'**
  String get shiftVehicleType;

  /// No description provided for @shiftVehicleModel.
  ///
  /// In ar, this message translates to:
  /// **'الموديل'**
  String get shiftVehicleModel;

  /// No description provided for @shiftLastKm.
  ///
  /// In ar, this message translates to:
  /// **'آخر قراءة للعداد'**
  String get shiftLastKm;

  /// No description provided for @shiftStartKm.
  ///
  /// In ar, this message translates to:
  /// **'العداد عند الاستلام'**
  String get shiftStartKm;

  /// No description provided for @shiftDriver.
  ///
  /// In ar, this message translates to:
  /// **'بياناتك'**
  String get shiftDriver;

  /// No description provided for @shiftDriverName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get shiftDriverName;

  /// No description provided for @shiftLicenseUntil.
  ///
  /// In ar, this message translates to:
  /// **'رخصتك سارية لحد'**
  String get shiftLicenseUntil;

  /// No description provided for @shiftStartedAt.
  ///
  /// In ar, this message translates to:
  /// **'بدأت الوردية'**
  String get shiftStartedAt;

  /// No description provided for @returnVehicle.
  ///
  /// In ar, this message translates to:
  /// **'تسليم المركبة'**
  String get returnVehicle;

  /// No description provided for @returnHint.
  ///
  /// In ar, this message translates to:
  /// **'لما تخلّص طلباتك كلها، ابدأ التسليم من هنا'**
  String get returnHint;

  /// No description provided for @returnBeforePickup.
  ///
  /// In ar, this message translates to:
  /// **'هتقدر تسلّم المركبة بعد ما تأكد استلامها'**
  String get returnBeforePickup;

  /// No description provided for @returnStartedHint.
  ///
  /// In ar, this message translates to:
  /// **'بدأت التسليم. لو هتكمّل شغل، ارجع للوردية'**
  String get returnStartedHint;

  /// No description provided for @returnCancel.
  ///
  /// In ar, this message translates to:
  /// **'ارجع للوردية'**
  String get returnCancel;

  /// No description provided for @shiftNoSignOut.
  ///
  /// In ar, this message translates to:
  /// **'هتفضل داخل لحد ما الإدارة تقفل الوردية'**
  String get shiftNoSignOut;

  /// No description provided for @errorSaveShiftWork.
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نحفظ الصور على الموبايل، اتأكد إن فيه مساحة وجرّب تاني'**
  String get errorSaveShiftWork;

  /// No description provided for @errorShiftWorkWaiting.
  ///
  /// In ar, this message translates to:
  /// **'فيه صور لسه بتتبعت، استنى لما توصل'**
  String get errorShiftWorkWaiting;

  /// No description provided for @shiftWorkWaitingTitle.
  ///
  /// In ar, this message translates to:
  /// **'صورك محفوظة على الموبايل'**
  String get shiftWorkWaitingTitle;

  /// No description provided for @shiftWorkWaitingMessage.
  ///
  /// In ar, this message translates to:
  /// **'هنفضل نبعتها لوحدنا لحد ما توصل. متمسحش التطبيق'**
  String get shiftWorkWaitingMessage;

  /// No description provided for @shiftWorkRefusedTitle.
  ///
  /// In ar, this message translates to:
  /// **'اللي بعته محتاج يتراجع'**
  String get shiftWorkRefusedTitle;

  /// No description provided for @vehiclePhotosPickup.
  ///
  /// In ar, this message translates to:
  /// **'صوّر المركبة واستلمها'**
  String get vehiclePhotosPickup;

  /// No description provided for @vehiclePhotosReturn.
  ///
  /// In ar, this message translates to:
  /// **'صوّر المركبة وسلّمها'**
  String get vehiclePhotosReturn;

  /// No description provided for @vehicleConfirmPickup.
  ///
  /// In ar, this message translates to:
  /// **'أكد الاستلام'**
  String get vehicleConfirmPickup;

  /// No description provided for @vehicleConfirmReturn.
  ///
  /// In ar, this message translates to:
  /// **'أكد التسليم'**
  String get vehicleConfirmReturn;

  /// No description provided for @vehicleFormStep.
  ///
  /// In ar, this message translates to:
  /// **'خطوة {number} من {count}: {page}'**
  String vehicleFormStep(int number, int count, String page);

  /// No description provided for @vehicleOdometer.
  ///
  /// In ar, this message translates to:
  /// **'العداد'**
  String get vehicleOdometer;

  /// No description provided for @vehicleFuel.
  ///
  /// In ar, this message translates to:
  /// **'البنزين'**
  String get vehicleFuel;

  /// No description provided for @vehicleSides.
  ///
  /// In ar, this message translates to:
  /// **'المركبة من كل ناحية'**
  String get vehicleSides;

  /// No description provided for @vehicleReview.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة'**
  String get vehicleReview;

  /// No description provided for @vehicleReviewHint.
  ///
  /// In ar, this message translates to:
  /// **'راجع الصور والأرقام. لو فيه حاجة غلط، دوس عليها وعدّلها'**
  String get vehicleReviewHint;

  /// No description provided for @vehiclePhotoOdometer.
  ///
  /// In ar, this message translates to:
  /// **'صورة العداد'**
  String get vehiclePhotoOdometer;

  /// No description provided for @vehiclePhotoOdometerHint.
  ///
  /// In ar, this message translates to:
  /// **'قرّب لحد ما الأرقام تبان كلها'**
  String get vehiclePhotoOdometerHint;

  /// No description provided for @vehiclePhotoFuel.
  ///
  /// In ar, this message translates to:
  /// **'صورة مؤشر البنزين'**
  String get vehiclePhotoFuel;

  /// No description provided for @vehiclePhotoFuelHint.
  ///
  /// In ar, this message translates to:
  /// **'شغّل الكونتاكت عشان المؤشر يبان'**
  String get vehiclePhotoFuelHint;

  /// No description provided for @vehiclePhotoFront.
  ///
  /// In ar, this message translates to:
  /// **'صورة المركبة من قدام'**
  String get vehiclePhotoFront;

  /// No description provided for @vehiclePhotoBack.
  ///
  /// In ar, this message translates to:
  /// **'صورة المركبة من ورا'**
  String get vehiclePhotoBack;

  /// No description provided for @vehiclePhotoLeft.
  ///
  /// In ar, this message translates to:
  /// **'صورة الناحية الشمال'**
  String get vehiclePhotoLeft;

  /// No description provided for @vehiclePhotoRight.
  ///
  /// In ar, this message translates to:
  /// **'صورة الناحية اليمين'**
  String get vehiclePhotoRight;

  /// No description provided for @vehiclePhotoSideHint.
  ///
  /// In ar, this message translates to:
  /// **'خلّي الناحية كلها تبان في الصورة'**
  String get vehiclePhotoSideHint;

  /// No description provided for @vehiclePhotoPlace.
  ///
  /// In ar, this message translates to:
  /// **'صورة المركبة في مكانها'**
  String get vehiclePhotoPlace;

  /// No description provided for @vehiclePhotoPlaceHint.
  ///
  /// In ar, this message translates to:
  /// **'اركن المركبة، وبيّن المكان حواليها'**
  String get vehiclePhotoPlaceHint;

  /// No description provided for @vehicleOdometerReading.
  ///
  /// In ar, this message translates to:
  /// **'قراءة العداد بالكيلومتر'**
  String get vehicleOdometerReading;

  /// No description provided for @vehicleOdometerHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب الرقم زي ما هو على العداد'**
  String get vehicleOdometerHint;

  /// No description provided for @vehicleOdometerNeeded.
  ///
  /// In ar, this message translates to:
  /// **'اكتب قراءة العداد الأول'**
  String get vehicleOdometerNeeded;

  /// No description provided for @vehicleLastReading.
  ///
  /// In ar, this message translates to:
  /// **'آخر قراءة: {km}'**
  String vehicleLastReading(String km);

  /// No description provided for @vehicleReadingIsRight.
  ///
  /// In ar, this message translates to:
  /// **'القراءة صح، ابعت'**
  String get vehicleReadingIsRight;

  /// No description provided for @vehicleFuelQuestion.
  ///
  /// In ar, this message translates to:
  /// **'البنزين قد إيه؟'**
  String get vehicleFuelQuestion;

  /// No description provided for @vehicleFuelNeeded.
  ///
  /// In ar, this message translates to:
  /// **'اختار مستوى البنزين الأول'**
  String get vehicleFuelNeeded;

  /// No description provided for @fuelEmpty.
  ///
  /// In ar, this message translates to:
  /// **'فاضي'**
  String get fuelEmpty;

  /// No description provided for @fuelQuarter.
  ///
  /// In ar, this message translates to:
  /// **'ربع'**
  String get fuelQuarter;

  /// No description provided for @fuelHalf.
  ///
  /// In ar, this message translates to:
  /// **'نص'**
  String get fuelHalf;

  /// No description provided for @fuelThreeQuarters.
  ///
  /// In ar, this message translates to:
  /// **'3 ترباع'**
  String get fuelThreeQuarters;

  /// No description provided for @fuelFull.
  ///
  /// In ar, this message translates to:
  /// **'مليان'**
  String get fuelFull;

  /// No description provided for @vehicleFormSaved.
  ///
  /// In ar, this message translates to:
  /// **'اتحفظت على الموبايل، وبنبعتها دلوقتي'**
  String get vehicleFormSaved;

  /// No description provided for @locationForPhotosTitle.
  ///
  /// In ar, this message translates to:
  /// **'بيّن الصور اتاخدت فين'**
  String get locationForPhotosTitle;

  /// No description provided for @locationForPhotosMessage.
  ///
  /// In ar, this message translates to:
  /// **'لو سمحت بالموقع، مكانك هيتسجل مع كل صورة تاخدها هنا. وتقدر تصوّر من غيره'**
  String get locationForPhotosMessage;

  /// No description provided for @returnContinue.
  ///
  /// In ar, this message translates to:
  /// **'كمّل التسليم'**
  String get returnContinue;

  /// No description provided for @shiftWorkProgress.
  ///
  /// In ar, this message translates to:
  /// **'اتبعت {sent} من {total} صور'**
  String shiftWorkProgress(int sent, int total);

  /// No description provided for @shiftWorkSendNow.
  ///
  /// In ar, this message translates to:
  /// **'ابعت دلوقتي'**
  String get shiftWorkSendNow;

  /// No description provided for @shiftWorkCorrect.
  ///
  /// In ar, this message translates to:
  /// **'راجعها وابعت تاني'**
  String get shiftWorkCorrect;

  /// No description provided for @vehiclePlace.
  ///
  /// In ar, this message translates to:
  /// **'مكان المركبة'**
  String get vehiclePlace;

  /// No description provided for @addShopBill.
  ///
  /// In ar, this message translates to:
  /// **'إضافة حساب'**
  String get addShopBill;

  /// No description provided for @payShop.
  ///
  /// In ar, this message translates to:
  /// **'ادفع للمحل'**
  String get payShop;

  /// No description provided for @costNotKnown.
  ///
  /// In ar, this message translates to:
  /// **'مش معروف'**
  String get costNotKnown;

  /// No description provided for @enterBillOf.
  ///
  /// In ar, this message translates to:
  /// **'صوّر فاتورة {shop}'**
  String enterBillOf(String shop);

  /// No description provided for @billPartialTitle.
  ///
  /// In ar, this message translates to:
  /// **'لسه فيه محل من غير فاتورة'**
  String get billPartialTitle;

  /// No description provided for @billPartialMessage.
  ///
  /// In ar, this message translates to:
  /// **'صوّر فاتورة كل محل تمنه مش معروف واكتب سعرها، علشان الإجمالي يطلع للعميل وتقدر تتحرك.'**
  String get billPartialMessage;

  /// No description provided for @billPartialToast.
  ///
  /// In ar, this message translates to:
  /// **'الفاتورة اتحفظت، فاضل باقي المحلات'**
  String get billPartialToast;

  /// No description provided for @errorShiftMoney.
  ///
  /// In ar, this message translates to:
  /// **'مش قادرين نجيب حساب الوردية، جرّب تاني'**
  String get errorShiftMoney;

  /// No description provided for @errorRefuseOrder.
  ///
  /// In ar, this message translates to:
  /// **'مش قادرين نرجّع الطلب، جرّب تاني'**
  String get errorRefuseOrder;

  /// No description provided for @errorExpensePending.
  ///
  /// In ar, this message translates to:
  /// **'في مصروف لسه الإدارة ماراجعتهوش'**
  String get errorExpensePending;

  /// No description provided for @errorDepositPending.
  ///
  /// In ar, this message translates to:
  /// **'في كاش سلّمته ولسه ماتأكدش'**
  String get errorDepositPending;

  /// No description provided for @errorAmountChanged.
  ///
  /// In ar, this message translates to:
  /// **'الأرقام اتغيرت، راجعها وأكد تاني'**
  String get errorAmountChanged;

  /// No description provided for @fleetOrders.
  ///
  /// In ar, this message translates to:
  /// **'طلبات الوردية'**
  String get fleetOrders;

  /// No description provided for @fleetNoOpenOrder.
  ///
  /// In ar, this message translates to:
  /// **'مفيش طلب معاك دلوقتي. الطلب هييجي لوحده.'**
  String get fleetNoOpenOrder;

  /// No description provided for @fleetDeliveredCount.
  ///
  /// In ar, this message translates to:
  /// **'سلّمت في الوردية دي: {count}'**
  String fleetDeliveredCount(int count);

  /// No description provided for @refuseOrder.
  ///
  /// In ar, this message translates to:
  /// **'ارفض الطلب'**
  String get refuseOrder;

  /// No description provided for @refuseOrderReason.
  ///
  /// In ar, this message translates to:
  /// **'سبب الرفض'**
  String get refuseOrderReason;

  /// No description provided for @refuseOrderReasonHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلًا: المركبة فيها مشكلة'**
  String get refuseOrderReasonHint;

  /// No description provided for @orderRefusedToast.
  ///
  /// In ar, this message translates to:
  /// **'رجّعنا الطلب للإدارة'**
  String get orderRefusedToast;

  /// No description provided for @writeReason.
  ///
  /// In ar, this message translates to:
  /// **'اكتب السبب'**
  String get writeReason;

  /// No description provided for @fleetCodeLockedMessage.
  ///
  /// In ar, this message translates to:
  /// **'المحاولات خلصت. كلّم الإدارة وهما هيراجعوا الطلب ويأكّدوا التسليم. ماتمشيش من غير ما تتفق معاهم.'**
  String get fleetCodeLockedMessage;

  /// No description provided for @moneyTitle.
  ///
  /// In ar, this message translates to:
  /// **'الكاش والمصاريف'**
  String get moneyTitle;

  /// No description provided for @moneyCard.
  ///
  /// In ar, this message translates to:
  /// **'حساب الوردية'**
  String get moneyCard;

  /// No description provided for @moneyExpectedCash.
  ///
  /// In ar, this message translates to:
  /// **'الكاش اللي المفروض معاك'**
  String get moneyExpectedCash;

  /// No description provided for @moneyCashLimit.
  ///
  /// In ar, this message translates to:
  /// **'أقصى كاش معاك'**
  String get moneyCashLimit;

  /// No description provided for @cashNearTitle.
  ///
  /// In ar, this message translates to:
  /// **'قربت من حد الكاش'**
  String get cashNearTitle;

  /// No description provided for @cashNearMessage.
  ///
  /// In ar, this message translates to:
  /// **'سلّم كاش للإدارة قبل ما توصل للحد.'**
  String get cashNearMessage;

  /// No description provided for @cashFullTitle.
  ///
  /// In ar, this message translates to:
  /// **'وصلت حد الكاش'**
  String get cashFullTitle;

  /// No description provided for @cashFullMessage.
  ///
  /// In ar, this message translates to:
  /// **'مش هييجيلك طلبات كاش لحد ما تسلّم كاش والإدارة تأكده.'**
  String get cashFullMessage;

  /// No description provided for @moneyOpeningFloat.
  ///
  /// In ar, this message translates to:
  /// **'العهدة أول الوردية'**
  String get moneyOpeningFloat;

  /// No description provided for @moneyFares.
  ///
  /// In ar, this message translates to:
  /// **'أجرة التوصيل'**
  String get moneyFares;

  /// No description provided for @moneyWalletFares.
  ///
  /// In ar, this message translates to:
  /// **'أجرة مدفوعة من المحفظة'**
  String get moneyWalletFares;

  /// No description provided for @moneyFees.
  ///
  /// In ar, this message translates to:
  /// **'رسوم'**
  String get moneyFees;

  /// No description provided for @moneyDiscounts.
  ///
  /// In ar, this message translates to:
  /// **'خصومات للعملاء'**
  String get moneyDiscounts;

  /// No description provided for @moneyGoodsCollected.
  ///
  /// In ar, this message translates to:
  /// **'تمن مشتريات حصّلته'**
  String get moneyGoodsCollected;

  /// No description provided for @moneyGoodsPaid.
  ///
  /// In ar, this message translates to:
  /// **'تمن مشتريات دفعته'**
  String get moneyGoodsPaid;

  /// No description provided for @moneyFuel.
  ///
  /// In ar, this message translates to:
  /// **'بنزين معتمد'**
  String get moneyFuel;

  /// No description provided for @moneyOtherExpenses.
  ///
  /// In ar, this message translates to:
  /// **'مصاريف تانية معتمدة'**
  String get moneyOtherExpenses;

  /// No description provided for @moneyDeposited.
  ///
  /// In ar, this message translates to:
  /// **'كاش سلّمته'**
  String get moneyDeposited;

  /// No description provided for @moneyShare.
  ///
  /// In ar, this message translates to:
  /// **'نسبتك'**
  String get moneyShare;

  /// No description provided for @moneyYouPay.
  ///
  /// In ar, this message translates to:
  /// **'هتسلّم للإدارة'**
  String get moneyYouPay;

  /// No description provided for @moneyYouGet.
  ///
  /// In ar, this message translates to:
  /// **'ليك عند الإدارة'**
  String get moneyYouGet;

  /// No description provided for @moneyPending.
  ///
  /// In ar, this message translates to:
  /// **'مستني مراجعة الإدارة: {expenses} مصاريف، {deposits} تسليم كاش'**
  String moneyPending(int expenses, int deposits);

  /// No description provided for @confirmAccounts.
  ///
  /// In ar, this message translates to:
  /// **'أأكد الأرقام دي'**
  String get confirmAccounts;

  /// No description provided for @confirmedAccounts.
  ///
  /// In ar, this message translates to:
  /// **'أكدت الحساب. الإدارة هتقفل الوردية.'**
  String get confirmedAccounts;

  /// No description provided for @addExpense.
  ///
  /// In ar, this message translates to:
  /// **'سجّل مصروف'**
  String get addExpense;

  /// No description provided for @askApproval.
  ///
  /// In ar, this message translates to:
  /// **'اطلب موافقة على مصروف'**
  String get askApproval;

  /// No description provided for @handCash.
  ///
  /// In ar, this message translates to:
  /// **'سلّم كاش'**
  String get handCash;

  /// No description provided for @expensesSection.
  ///
  /// In ar, this message translates to:
  /// **'المصاريف'**
  String get expensesSection;

  /// No description provided for @approvalsSection.
  ///
  /// In ar, this message translates to:
  /// **'طلبات الموافقة'**
  String get approvalsSection;

  /// No description provided for @depositsSection.
  ///
  /// In ar, this message translates to:
  /// **'الكاش المسلّم'**
  String get depositsSection;

  /// No description provided for @nothingYet.
  ///
  /// In ar, this message translates to:
  /// **'مفيش حاجة لسه'**
  String get nothingYet;

  /// No description provided for @recordPending.
  ///
  /// In ar, this message translates to:
  /// **'مستني المراجعة'**
  String get recordPending;

  /// No description provided for @recordApproved.
  ///
  /// In ar, this message translates to:
  /// **'اتقبل'**
  String get recordApproved;

  /// No description provided for @recordRejected.
  ///
  /// In ar, this message translates to:
  /// **'اترفض'**
  String get recordRejected;

  /// No description provided for @recordCancelled.
  ///
  /// In ar, this message translates to:
  /// **'اتلغى'**
  String get recordCancelled;

  /// No description provided for @recordUsed.
  ///
  /// In ar, this message translates to:
  /// **'اتصرف'**
  String get recordUsed;

  /// No description provided for @cashDeposit.
  ///
  /// In ar, this message translates to:
  /// **'تسليم كاش'**
  String get cashDeposit;

  /// No description provided for @expenseFuel.
  ///
  /// In ar, this message translates to:
  /// **'بنزين'**
  String get expenseFuel;

  /// No description provided for @expenseMaintenance.
  ///
  /// In ar, this message translates to:
  /// **'صيانة'**
  String get expenseMaintenance;

  /// No description provided for @expenseTyres.
  ///
  /// In ar, this message translates to:
  /// **'كاوتش'**
  String get expenseTyres;

  /// No description provided for @expenseWash.
  ///
  /// In ar, this message translates to:
  /// **'غسيل'**
  String get expenseWash;

  /// No description provided for @expenseOther.
  ///
  /// In ar, this message translates to:
  /// **'مصروف تاني'**
  String get expenseOther;

  /// No description provided for @expenseType.
  ///
  /// In ar, this message translates to:
  /// **'نوع المصروف'**
  String get expenseType;

  /// No description provided for @amountInPounds.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ بالجنيه'**
  String get amountInPounds;

  /// No description provided for @amountHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلًا 150'**
  String get amountHint;

  /// No description provided for @writeAmount.
  ///
  /// In ar, this message translates to:
  /// **'اكتب مبلغ صح'**
  String get writeAmount;

  /// No description provided for @litres.
  ///
  /// In ar, this message translates to:
  /// **'عدد اللترات'**
  String get litres;

  /// No description provided for @litresHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلًا 5.5'**
  String get litresHint;

  /// No description provided for @writeLitres.
  ///
  /// In ar, this message translates to:
  /// **'اكتب عدد اللترات'**
  String get writeLitres;

  /// No description provided for @expenseNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة'**
  String get expenseNote;

  /// No description provided for @expenseNoteHint.
  ///
  /// In ar, this message translates to:
  /// **'اختياري'**
  String get expenseNoteHint;

  /// No description provided for @photoBefore.
  ///
  /// In ar, this message translates to:
  /// **'العداد قبل التموين'**
  String get photoBefore;

  /// No description provided for @photoPump.
  ///
  /// In ar, this message translates to:
  /// **'عداد الماكينة'**
  String get photoPump;

  /// No description provided for @photoAfter.
  ///
  /// In ar, this message translates to:
  /// **'العداد بعد التموين'**
  String get photoAfter;

  /// No description provided for @photoReceipt.
  ///
  /// In ar, this message translates to:
  /// **'الإيصال'**
  String get photoReceipt;

  /// No description provided for @photoExpenseHint.
  ///
  /// In ar, this message translates to:
  /// **'صوّرها بالكاميرا وتكون واضحة'**
  String get photoExpenseHint;

  /// No description provided for @noBeforeReason.
  ///
  /// In ar, this message translates to:
  /// **'ماصورتش قبل التموين ليه؟'**
  String get noBeforeReason;

  /// No description provided for @noBeforeReasonHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتبه لو مفيش صورة قبل التموين'**
  String get noBeforeReasonHint;

  /// No description provided for @expensePhotosMissing.
  ///
  /// In ar, this message translates to:
  /// **'صوّر كل الصور المطلوبة'**
  String get expensePhotosMissing;

  /// No description provided for @sendExpense.
  ///
  /// In ar, this message translates to:
  /// **'ابعت المصروف'**
  String get sendExpense;

  /// No description provided for @expenseSaved.
  ///
  /// In ar, this message translates to:
  /// **'حفظنا المصروف، وهيتبعت للإدارة'**
  String get expenseSaved;

  /// No description provided for @expenseApprovalUsed.
  ///
  /// In ar, this message translates to:
  /// **'هيتسجل على موافقة الإدارة'**
  String get expenseApprovalUsed;

  /// No description provided for @approvalNote.
  ///
  /// In ar, this message translates to:
  /// **'هتصرف في إيه؟'**
  String get approvalNote;

  /// No description provided for @approvalNoteHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلًا: تغيير كاوتش ورا'**
  String get approvalNoteHint;

  /// No description provided for @sendRequest.
  ///
  /// In ar, this message translates to:
  /// **'ابعت الطلب'**
  String get sendRequest;

  /// No description provided for @requestSaved.
  ///
  /// In ar, this message translates to:
  /// **'حفظنا الطلب، وهيتبعت للإدارة'**
  String get requestSaved;

  /// No description provided for @depositHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب المبلغ اللي هتسلّمه للإدارة'**
  String get depositHint;

  /// No description provided for @taskWaiting.
  ///
  /// In ar, this message translates to:
  /// **'مستني يتبعت'**
  String get taskWaiting;

  /// No description provided for @taskRefused.
  ///
  /// In ar, this message translates to:
  /// **'الإدارة ماستلمتهوش'**
  String get taskRefused;

  /// No description provided for @taskRemove.
  ///
  /// In ar, this message translates to:
  /// **'امسحه'**
  String get taskRemove;

  /// No description provided for @taskConfirmReading.
  ///
  /// In ar, this message translates to:
  /// **'القراءة صح، ابعتها'**
  String get taskConfirmReading;

  /// No description provided for @taskApprovalNeeded.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ محتاج موافقة قبل ما تدفعه. اطلب موافقة وبعدين سجّله تاني.'**
  String get taskApprovalNeeded;

  /// No description provided for @taskApprovalAbove.
  ///
  /// In ar, this message translates to:
  /// **'أي مصروف فوق {amount} محتاج موافقة قبلها. اطلب موافقة وسجّله تاني.'**
  String taskApprovalAbove(String amount);

  /// No description provided for @taskPhotoMissing.
  ///
  /// In ar, this message translates to:
  /// **'صورة ناقصة، سجّله تاني'**
  String get taskPhotoMissing;

  /// No description provided for @taskShiftChanged.
  ///
  /// In ar, this message translates to:
  /// **'الوردية اتغيرت قبل ما يوصل'**
  String get taskShiftChanged;

  /// No description provided for @taskInvalid.
  ///
  /// In ar, this message translates to:
  /// **'البيانات مش مقبولة، سجّله تاني'**
  String get taskInvalid;

  /// No description provided for @emergency.
  ///
  /// In ar, this message translates to:
  /// **'طوارئ'**
  String get emergency;

  /// No description provided for @emergencyReport.
  ///
  /// In ar, this message translates to:
  /// **'بلّغ عن طوارئ'**
  String get emergencyReport;

  /// No description provided for @emergencyIntro.
  ///
  /// In ar, this message translates to:
  /// **'هنبعت مكانك للإدارة على طول، ومش هييجيلك طلبات جديدة.'**
  String get emergencyIntro;

  /// No description provided for @emergencyAccident.
  ///
  /// In ar, this message translates to:
  /// **'حادثة'**
  String get emergencyAccident;

  /// No description provided for @emergencyBreakdown.
  ///
  /// In ar, this message translates to:
  /// **'عطل'**
  String get emergencyBreakdown;

  /// No description provided for @emergencyTheft.
  ///
  /// In ar, this message translates to:
  /// **'سرقة'**
  String get emergencyTheft;

  /// No description provided for @emergencyNote.
  ///
  /// In ar, this message translates to:
  /// **'إيه اللي حصل؟'**
  String get emergencyNote;

  /// No description provided for @emergencySend.
  ///
  /// In ar, this message translates to:
  /// **'ابعت البلاغ'**
  String get emergencySend;

  /// No description provided for @emergencySaved.
  ///
  /// In ar, this message translates to:
  /// **'حفظنا البلاغ، وهيتبعت حالًا'**
  String get emergencySaved;

  /// No description provided for @emergencyOpenTitle.
  ///
  /// In ar, this message translates to:
  /// **'بلاغك وصل للإدارة'**
  String get emergencyOpenTitle;

  /// No description provided for @emergencyOpenMessage.
  ///
  /// In ar, this message translates to:
  /// **'مش هييجيلك طلبات جديدة لحد ما الإدارة تقفل البلاغ.'**
  String get emergencyOpenMessage;

  /// No description provided for @emergencyWaitingTitle.
  ///
  /// In ar, this message translates to:
  /// **'البلاغ لسه ماوصلش'**
  String get emergencyWaitingTitle;

  /// No description provided for @emergencyWaitingMessage.
  ///
  /// In ar, this message translates to:
  /// **'هنبعته أول ما النت يرجع. لو الأمر عاجل، اتصل بالإدارة.'**
  String get emergencyWaitingMessage;

  /// No description provided for @statementsTitle.
  ///
  /// In ar, this message translates to:
  /// **'كشف حسابك'**
  String get statementsTitle;

  /// No description provided for @monthStatements.
  ///
  /// In ar, this message translates to:
  /// **'الكشف الشهري'**
  String get monthStatements;

  /// No description provided for @closedShifts.
  ///
  /// In ar, this message translates to:
  /// **'الورديات المقفولة'**
  String get closedShifts;

  /// No description provided for @monthSalary.
  ///
  /// In ar, this message translates to:
  /// **'المرتب'**
  String get monthSalary;

  /// No description provided for @monthBonus.
  ///
  /// In ar, this message translates to:
  /// **'المكافأة'**
  String get monthBonus;

  /// No description provided for @monthCarried.
  ///
  /// In ar, this message translates to:
  /// **'فرق مرحّل'**
  String get monthCarried;

  /// No description provided for @monthTotal.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي'**
  String get monthTotal;

  /// No description provided for @monthSharesPaid.
  ///
  /// In ar, this message translates to:
  /// **'نِسب خدتها في الورديات'**
  String get monthSharesPaid;

  /// No description provided for @monthShiftCount.
  ///
  /// In ar, this message translates to:
  /// **'عدد الورديات'**
  String get monthShiftCount;

  /// No description provided for @monthPaid.
  ///
  /// In ar, this message translates to:
  /// **'اتدفع'**
  String get monthPaid;

  /// No description provided for @monthDraft.
  ///
  /// In ar, this message translates to:
  /// **'لسه بيتراجع'**
  String get monthDraft;

  /// No description provided for @correction.
  ///
  /// In ar, this message translates to:
  /// **'تصحيح'**
  String get correction;

  /// No description provided for @sharePaid.
  ///
  /// In ar, this message translates to:
  /// **'النسبة اللي خدتها'**
  String get sharePaid;

  /// No description provided for @cashReceived.
  ///
  /// In ar, this message translates to:
  /// **'الكاش اللي سلّمته'**
  String get cashReceived;

  /// No description provided for @errorScores.
  ///
  /// In ar, this message translates to:
  /// **'مش قادرين نجيب تقييمك، جرّب تاني'**
  String get errorScores;

  /// No description provided for @scoresTitle.
  ///
  /// In ar, this message translates to:
  /// **'تقييمك ومكافأتك'**
  String get scoresTitle;

  /// No description provided for @scoreTotal.
  ///
  /// In ar, this message translates to:
  /// **'التقييم'**
  String get scoreTotal;

  /// No description provided for @scorePunctuality.
  ///
  /// In ar, this message translates to:
  /// **'الالتزام بالمواعيد'**
  String get scorePunctuality;

  /// No description provided for @scoreRating.
  ///
  /// In ar, this message translates to:
  /// **'تقييم العملاء'**
  String get scoreRating;

  /// No description provided for @scoreSpeed.
  ///
  /// In ar, this message translates to:
  /// **'سرعة التوصيل'**
  String get scoreSpeed;

  /// No description provided for @scoreAcceptance.
  ///
  /// In ar, this message translates to:
  /// **'قبول الطلبات'**
  String get scoreAcceptance;

  /// No description provided for @scoreOrders.
  ///
  /// In ar, this message translates to:
  /// **'طلبات سلّمتها'**
  String get scoreOrders;

  /// No description provided for @scoreNotMeasured.
  ///
  /// In ar, this message translates to:
  /// **'مش محسوب'**
  String get scoreNotMeasured;

  /// No description provided for @scoreBonusPending.
  ///
  /// In ar, this message translates to:
  /// **'لسه بتتراجع'**
  String get scoreBonusPending;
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
      <String>['ar', 'en'].contains(locale.languageCode);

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
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
