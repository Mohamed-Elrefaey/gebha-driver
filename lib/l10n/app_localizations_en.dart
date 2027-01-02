// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get errorNoInternet =>
      'No internet connection. Check it and try again';

  @override
  String get errorTimeout =>
      'The server took too long to answer. Check your internet and try again';

  @override
  String get errorUnauthorized =>
      'You\'re not allowed to do this. Sign in again';

  @override
  String get errorBadData => 'Something is wrong with the data. Try again';

  @override
  String get errorServer => 'Something went wrong on our side. Try again';

  @override
  String get errorServiceUnavailable =>
      'The service isn\'t available right now. Check your internet and try again in a bit';

  @override
  String get errorTooManyRequests =>
      'Too many requests in a row. Wait a bit and try again';

  @override
  String get errorOrderChanged =>
      'The customer has just changed this order. Check it and accept it again';

  @override
  String get errorOrderTaken =>
      'Another driver accepted this order first. Pick a different one';

  @override
  String get errorBillPending =>
      'Enter the bill first. If it needs approval, wait for the customer\'s answer';

  @override
  String get errorBillObjected =>
      'The customer objected to this bill. Change the amount or take a new photo of the receipt';

  @override
  String get errorPhotoMissing =>
      'You need a photo of the receipt before delivering. Take it from “Edit the bill”';

  @override
  String get errorApplicationIncomplete =>
      'Your application is incomplete. Add the missing details and photos, then send it again';

  @override
  String get errorChangePending =>
      'Wait for the customer\'s answer about the replacement, or withdraw the suggestion';

  @override
  String get errorChangeReplaced =>
      'This suggestion has changed. Check the latest one in the order';

  @override
  String get errorCodeLocked =>
      'The code is locked after too many tries. Contact support';

  @override
  String get errorErrandChanged =>
      'The customer edited the request. Read the new details and send your offer again';

  @override
  String get errorErrandLocked =>
      'This request can\'t be changed anymore. Check its latest status';

  @override
  String get errorOfferClosed => 'This offer is closed and no longer available';

  @override
  String get errorWrongStatus =>
      'The order\'s status has changed. Check the latest one';

  @override
  String get errorInvalidInput =>
      'Some details are wrong. Check them and try again';

  @override
  String get errorNotAllowed => 'You\'re not allowed to do this';

  @override
  String get errorWrongCodeLast =>
      'Wrong code, and no tries are left. Contact support';

  @override
  String errorWrongCodeTriesLeft(int left) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: 'Wrong code. $left tries left',
      one: 'Wrong code. 1 try left',
    );
    return '$_temp0';
  }

  @override
  String get errorWrongCode => 'Wrong code';

  @override
  String get errorLoadData => 'We couldn\'t load your data. Try again';

  @override
  String get pageNotReady => 'This page isn\'t ready yet';

  @override
  String get sessionExpired => 'Your session has ended. Sign in again';

  @override
  String get accountDisabled => 'This account is suspended';

  @override
  String get appUpdateReady =>
      'A new update is ready. It starts when you close the app and open it again';

  @override
  String get errorSignOut => 'We couldn\'t sign you out. Try again';

  @override
  String get loadingMessage => 'Loading...';

  @override
  String get phoneInvalid => 'This mobile number isn\'t valid';

  @override
  String get phoneRequired => 'Enter your mobile number';

  @override
  String get phoneWrongPrefix =>
      'The number must start with 010, 011, 012 or 015';

  @override
  String phoneTooLong(int length) {
    return 'A mobile number can\'t be longer than $length digits';
  }

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get yesterday => 'Yesterday';

  @override
  String distanceInMeters(String distance) {
    return '$distance m';
  }

  @override
  String distanceInKilometers(String distance) {
    return '$distance km';
  }

  @override
  String buttonLoading(String title) {
    return '$title, loading';
  }

  @override
  String get close => 'Close';

  @override
  String get tryAgain => 'Try again';

  @override
  String get back => 'Back';

  @override
  String get loading => 'Loading';

  @override
  String get somethingWentWrong => 'Something went wrong';

  @override
  String get applicationDraftTitle => 'Complete your details and documents';

  @override
  String get applicationDraftMessage =>
      'Once you send them, we\'ll review them and activate your captain account.';

  @override
  String get applicationDraftAction => 'Continue registration';

  @override
  String get documentIdFront => 'Front of ID';

  @override
  String get documentIdBack => 'Back of ID';

  @override
  String get documentSelfie => 'Selfie';

  @override
  String get documentLicense => 'License';

  @override
  String get documentVehiclePhoto => 'Vehicle photo';

  @override
  String get yourDocuments => 'Your documents';

  @override
  String get accountNotApprovedYet => 'Your account hasn\'t been approved yet';

  @override
  String get applicationPendingTitle => 'Your account is under review';

  @override
  String get applicationPendingSubtitle =>
      'We have your documents · We\'ll let you know when we\'re done';

  @override
  String get applicationPendingStatus => 'Under review';

  @override
  String get reviewUsuallyTakes => 'The review usually takes up to 24 hours';

  @override
  String applicationSentAt(String time) {
    return 'Sent $time';
  }

  @override
  String get documentUploaded => 'Uploaded';

  @override
  String get checkAgain => 'Check again';

  @override
  String get applicationRejectedTitle => 'Your documents need changes';

  @override
  String get applicationRejectedSubtitle =>
      'Your account won\'t be activated until you fix them';

  @override
  String get rejected => 'Rejected';

  @override
  String get documentAccepted => 'Accepted';

  @override
  String get correctApplication => 'Fix and send again';

  @override
  String get reviewStepReceived => 'We received your documents';

  @override
  String get reviewStepDone => 'Done';

  @override
  String get reviewStepTeam => 'Team review';

  @override
  String get reviewStepNow => 'In progress';

  @override
  String get reviewStepActivation => 'Account activation';

  @override
  String get reviewStepLater => 'After the review';

  @override
  String get accountStillActivating =>
      'Your account is approved but still being activated. Try again in a bit';

  @override
  String get errorSignInToSeeAccount => 'Sign in again to see your account';

  @override
  String get tabAccount => 'Account';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'Same as phone';

  @override
  String get tabAvailable => 'Available';

  @override
  String get tabErrands => 'Errands';

  @override
  String get tabWallet => 'Wallet';

  @override
  String get appName => 'Gebha Captain';

  @override
  String get notifications => 'Notifications';

  @override
  String get errorTryAgain => 'Something went wrong. Try again';

  @override
  String get errorSignIn => 'We couldn\'t sign you in. Try again';

  @override
  String get errorSendCode => 'We couldn\'t send the code. Try again';

  @override
  String get errorVerifyCode => 'We couldn\'t verify the code. Try again';

  @override
  String get errorSaveData => 'We couldn\'t save your details. Try again';

  @override
  String get errorChangePassword =>
      'We couldn\'t change the password. Try again';

  @override
  String get errorWrongSmsCode => 'Wrong code. Check it and try again';

  @override
  String get errorWrongPassword => 'Wrong password. Try again';

  @override
  String get errorCodeExpired => 'The code has expired. Ask for a new one';

  @override
  String get errorTooManyTries => 'Too many tries. Wait a bit and try again';

  @override
  String get errorRecentLoginNeeded =>
      'Too much time has passed. Go back and ask for a new code';

  @override
  String get errorFeeOwed =>
      'A deleted account with this number still owes an amount. Contact support to settle it, then you can create a new account';

  @override
  String get createAccountTitle => 'Create an account';

  @override
  String get createAccountSubtitle => 'One minute and your account is ready';

  @override
  String get name => 'Name';

  @override
  String get nameHint => 'What should we call you?';

  @override
  String get nameRequired => 'Enter your name';

  @override
  String get phoneNumber => 'Mobile number';

  @override
  String choosePassword(int digits) {
    return 'Choose a password of $digits digits';
  }

  @override
  String get choosePasswordHint =>
      'You\'ll use it to sign in next time instead of the code';

  @override
  String get agreeToTerms => 'I agree to the Terms and Privacy Policy';

  @override
  String get createAccount => 'Create account';

  @override
  String get signedOutTitle => 'You\'ve been signed out';

  @override
  String get welcome => 'Welcome';

  @override
  String get loginSubtitle =>
      'Enter your mobile number to sign in or create an account';

  @override
  String get continueAction => 'Continue';

  @override
  String get continueMeansAgreement =>
      'By continuing, you agree to the Terms and Privacy Policy';

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String enterPasswordOf(String phone) {
    return 'Enter the password for $phone';
  }

  @override
  String get signIn => 'Sign in';

  @override
  String get forgotPassword => 'Forgot your password?';

  @override
  String get changeNumber => 'Change number';

  @override
  String get newPasswordTitle => 'New password';

  @override
  String newPasswordSubtitle(int digits) {
    return 'Enter a new password of $digits digits. You\'ll use it to sign in next time';
  }

  @override
  String get saveAndSignIn => 'Save and sign in';

  @override
  String get termsDataTitle => 'Your data';

  @override
  String get termsDataBody =>
      'We keep your name, mobile number, addresses and order details. You can ask to delete your account from the settings.';

  @override
  String get termsPriceTitle => 'Price before you confirm';

  @override
  String get termsPriceBody =>
      'You see the final price before you confirm. It\'s based on the full road distance, with no waiting fees.';

  @override
  String get termsPaymentTitle => 'Payment';

  @override
  String get termsPaymentBody =>
      'Cash to the driver on delivery. An errand is paid for in cash once it\'s done.';

  @override
  String get termsCancellationTitle => 'Cancellation';

  @override
  String get termsCancellationBody =>
      'Free before a driver accepts. After that it\'s free for two minutes, then there\'s a fee equal to the minimum price.';

  @override
  String get termsCodeTitle => 'Delivery code';

  @override
  String get termsCodeBody =>
      'Only you can see the code. Give it to the driver after they deliver the order.';

  @override
  String get termsAndPrivacy => 'Terms and privacy';

  @override
  String get terms => 'Terms';

  @override
  String get privacy => 'Privacy';

  @override
  String get agreeAndContinue => 'Agree and continue';

  @override
  String get newCodeSent => 'We sent you a new code';

  @override
  String get verifyPhoneTitle => 'Verify your number';

  @override
  String codeSentTo(int digits, String phone) {
    return 'We sent a $digits-digit code to $phone';
  }

  @override
  String resendCodeAfter(String time) {
    return 'You can ask for a new code in $time';
  }

  @override
  String get resendCode => 'Send a new code';

  @override
  String get confirm => 'Confirm';

  @override
  String get codeValidityTitle => 'The code is valid for 5 minutes';

  @override
  String get codeValidityMessage =>
      'You only have 5 tries. After that you\'ll need to ask for a new code';

  @override
  String get signOut => 'Sign out';

  @override
  String get errorSendMessage => 'The message wasn\'t sent. Try again';

  @override
  String get messageNotSent => 'This message wasn\'t sent';

  @override
  String get chatTitle => 'Order chat';

  @override
  String get chatReadOnly =>
      'The order is finished, so this chat is now read-only';

  @override
  String orderNumbered(String number) {
    return 'Order $number';
  }

  @override
  String get you => 'You';

  @override
  String get customer => 'Customer';

  @override
  String get chatPhoto => 'Photo from the chat';

  @override
  String get chatCodeQuestion => 'Did you get the code?';

  @override
  String get chatPrivacyNote =>
      'Don\'t share the customer\'s number with anyone';

  @override
  String get chatHint => 'Write a message';

  @override
  String get send => 'Send';

  @override
  String get chatEmptyTitle => 'No messages yet';

  @override
  String get chatEmptyMessage =>
      'Write to the customer about anything in the order. Phone numbers are hidden to protect you both.';

  @override
  String chatNewestOnly(int count) {
    return 'These are the last $count messages';
  }

  @override
  String get messageRead => 'Read';

  @override
  String get messageSent => 'Sent';

  @override
  String get messageSending => 'Sending...';

  @override
  String get errorMakeOffer => 'We couldn\'t send the offer. Try again';

  @override
  String get errorWithdrawOffer => 'We couldn\'t withdraw the offer. Try again';

  @override
  String get errorStartErrand => 'We couldn\'t start the errand. Try again';

  @override
  String get errorFinishErrand => 'We couldn\'t finish the errand. Try again';

  @override
  String get errorOpenCamera =>
      'We couldn\'t open the camera. Make sure you allowed the app to use it';

  @override
  String get errorUploadPhoto => 'We couldn\'t upload the photo. Try again';

  @override
  String get errorReadClock => 'We couldn\'t find out how much time is left';

  @override
  String get errandFinishedToast =>
      'We told the customer that the errand is done';

  @override
  String get errandProofTitle => 'Proof of completion';

  @override
  String get errandProofIntro =>
      'Take a clear photo that shows you did the errand.';

  @override
  String get errandProofTake => 'Take a proof photo';

  @override
  String get replacePhoto => 'Replace the photo';

  @override
  String get noteToCustomer => 'Note to the customer (optional)';

  @override
  String get errandProofNoteHint => 'E.g. I left the papers with security';

  @override
  String uploadingPhotoPercent(int percent) {
    return 'Uploading the photo $percent%';
  }

  @override
  String get errandProofSend => 'Upload the proof and finish';

  @override
  String get errandProofPhoto => 'Proof of completion photo';

  @override
  String get photoPreviewFailed => 'We couldn\'t show the photo';

  @override
  String get withdrawOfferQuestion => 'Withdraw your offer?';

  @override
  String get withdrawOfferConfirm => 'Yes, withdraw it';

  @override
  String get offerSentToast => 'The customer got your offer';

  @override
  String get offerWithdrawn => 'You withdrew your offer';

  @override
  String get errandStartedToast => 'You started the errand';

  @override
  String get errandDetailsTitle => 'Errand details';

  @override
  String get changeOffer => 'Change your offer';

  @override
  String get withdrawOffer => 'Withdraw your offer';

  @override
  String acceptForPrice(String price) {
    return 'Accept for $price';
  }

  @override
  String get sendAnotherOffer => 'Send a different offer';

  @override
  String get startErrand => 'Start the errand';

  @override
  String get finishErrand => 'The errand is done';

  @override
  String get errandsTitle => 'Errands for customers';

  @override
  String get myOffers => 'My offers';

  @override
  String get errandsEmptyTitle => 'No errand requests right now';

  @override
  String get errandsEmptyMessage =>
      'When a customer asks for an errand, it will show up here.';

  @override
  String get myOffersEmptyTitle => 'You haven\'t sent any offers yet';

  @override
  String get myOffersEmptyMessage =>
      'The offers you send will show up here with their status.';

  @override
  String get requestUnavailableTitle => 'This request is no longer available';

  @override
  String get errandGoneMessage =>
      'The customer chose someone else, or the request was closed.';

  @override
  String get loadingCustomer => 'Getting the customer\'s details…';

  @override
  String get errandOpenTitle => 'Open, waiting for offers';

  @override
  String get errandOpenMessage =>
      'Only the driver the customer chooses can see the address and phone number.';

  @override
  String get offerAccepted => 'The customer accepted your offer';

  @override
  String errandAcceptedMessage(String amount) {
    return 'You\'ll get $amount in cash from the customer when the errand is done. Start when you\'re ready.';
  }

  @override
  String get errandInProgress => 'Errand in progress';

  @override
  String errandInProgressCashMessage(String amount) {
    return 'When it\'s done, take a proof photo and collect $amount in cash from the customer.';
  }

  @override
  String get errandFinishedTitle => 'Waiting for the customer to confirm';

  @override
  String errandFinishedCashMessage(String amount) {
    return 'You said the errand is done. Collect $amount in cash from the customer, and they\'ll confirm on their side.';
  }

  @override
  String get errandCompletedTitle => 'The errand is complete';

  @override
  String errandCompletedCashMessage(String amount) {
    return 'The customer confirmed that the errand is done and paid $amount in cash.';
  }

  @override
  String get errandAwaitingPaymentTitle =>
      'The customer accepted your offer. Waiting for the payment';

  @override
  String get errandAwaitingPaymentMessage =>
      'Don\'t start yet: no money is on hold. Paying in the app isn\'t available yet, and if the time runs out without a payment, the request closes.';

  @override
  String get errandPaidTitle => 'Payment confirmed';

  @override
  String errandPaidMessage(String amount) {
    return '$amount is on hold until the errand is done. Start when you\'re ready.';
  }

  @override
  String errandInProgressHeldMessage(String amount) {
    return 'When it\'s done, take a proof photo. $amount is on hold.';
  }

  @override
  String errandFinishedHeldMessage(String amount) {
    return 'You said the errand is done. $amount stays on hold until the customer confirms.';
  }

  @override
  String errandCompletedHeldMessage(String amount) {
    return 'The customer confirmed, and the errand\'s amount is $amount. The wallet and money transfers aren\'t available in the app yet.';
  }

  @override
  String get requestClosed => 'The request was closed';

  @override
  String get customerPrice => 'Customer\'s price';

  @override
  String get agreedPrice => 'Agreed price';

  @override
  String offersOpenUntil(String time) {
    return 'Offers are open until $time';
  }

  @override
  String yourNoteToCustomer(String note) {
    return 'Your note to the customer: $note';
  }

  @override
  String get yourOffer => 'Your offer';

  @override
  String get customerPhoneCopied => 'Customer\'s number copied';

  @override
  String get callCustomer => 'Call the customer';

  @override
  String get callRecipient => 'Call the recipient';

  @override
  String get directionsToPickup => 'Directions to the pickup';

  @override
  String get directionsToCustomer => 'Directions to the customer';

  @override
  String get directionsToRecipient => 'Directions to the recipient';

  @override
  String get dialerFailed =>
      'We couldn\'t open the dialer. Dial the number yourself';

  @override
  String get mapsFailed => 'We couldn\'t open the map. Try again';

  @override
  String serviceTimeAt(String time) {
    return 'When: $time';
  }

  @override
  String get copyNumber => 'Copy number';

  @override
  String get offerPending => 'Waiting for the customer\'s answer';

  @override
  String get offerRejected => 'The customer chose another offer';

  @override
  String get offerUnpaid => 'The customer didn\'t pay in time';

  @override
  String get offerExpired => 'The offer expired';

  @override
  String get offerAwaitingPayment => 'Waiting for payment';

  @override
  String get offerChosen => 'You were chosen, you can start';

  @override
  String get offerPaid => 'Confirmed, you can start';

  @override
  String get offerAwaitingConfirmation => 'Waiting for the customer to confirm';

  @override
  String get offerDone => 'Done';

  @override
  String get closedUnpaid =>
      'The customer didn\'t pay in time, so the request was closed.';

  @override
  String get closedByCustomer => 'The customer cancelled the request.';

  @override
  String get closedByAdmin => 'Our team cancelled the request.';

  @override
  String get closedNoAcceptance =>
      'The request\'s time ran out before the customer chose anyone.';

  @override
  String get closedOther => 'This request was closed.';

  @override
  String get requestUnavailable => 'Request no longer available';

  @override
  String yourOfferPrice(String price) {
    return 'Your offer: $price';
  }

  @override
  String get offerHowItWorks =>
      'The customer sees your offer with the others. If they accept it, you can start right away, and they\'ll pay you in cash when the errand is done.';

  @override
  String get confirmOffer => 'Confirm the offer';

  @override
  String get sameAsCustomerPrice => 'Same as the customer\'s price';

  @override
  String get sendOffer => 'Send the offer';

  @override
  String customerPriceOf(String price) {
    return 'Customer\'s price: $price';
  }

  @override
  String get yourOfferInPounds => 'Your offer (EGP)';

  @override
  String get offerPriceHint => 'E.g. 150';

  @override
  String get offerPriceInvalid => 'Enter a price above zero';

  @override
  String get offerNoteHint => 'E.g. I need more time';

  @override
  String get customerDecides => 'The customer decides';

  @override
  String get showMore => 'Show more';

  @override
  String paymentTimeLeft(String time) {
    return 'The customer has $time left to pay';
  }

  @override
  String get paymentTimeOver =>
      'The time to pay is over and the request is closing';

  @override
  String get errorProofNotReceived =>
      'The photo didn\'t arrive. Press again to upload it';

  @override
  String get errorMarkRead => 'We couldn\'t mark it as read. Try again';

  @override
  String get errorSetUpNotifications =>
      'We couldn\'t set up notifications. Try again';

  @override
  String get markAllRead => 'Mark all as read';

  @override
  String get earlier => 'Earlier';

  @override
  String get notificationsEmptyTitle => 'No notifications yet';

  @override
  String get notificationsEmptyMessage =>
      'Anything new in your work will show up here';

  @override
  String get unread => 'Unread';

  @override
  String get pushEnableLater =>
      'You can turn on notifications anytime from your phone\'s settings';

  @override
  String get pushOffTitle => 'Notifications are off';

  @override
  String get pushOffMessage =>
      'Turn them on to get customers\' messages and errand news right away';

  @override
  String get pushEnable => 'Turn on notifications';

  @override
  String get errorLoadPhoto => 'We couldn\'t load the photo. Try again';

  @override
  String get errorOrderNotFound => 'We can\'t find this order';

  @override
  String get errorAcceptOrder => 'We couldn\'t accept the order. Try again';

  @override
  String get errorAdvanceOrder =>
      'We couldn\'t change the order\'s status. Try again';

  @override
  String get errorSubmitBill => 'We couldn\'t send the bill. Try again';

  @override
  String get errorProposeChange =>
      'We couldn\'t send the suggestion. Try again';

  @override
  String get errorWithdrawChange =>
      'We couldn\'t withdraw the suggestion. Try again';

  @override
  String get errorConfirmDelivery =>
      'We couldn\'t confirm the delivery. Try again';

  @override
  String get errorAddProof =>
      'We couldn\'t add the photo to the order. Try again';

  @override
  String get errorTellSupport => 'We couldn\'t reach support. Try again';

  @override
  String get errorCameraNotOpened =>
      'The camera didn\'t open. Make sure you allowed the app to use it';

  @override
  String get errorPhotoNotUploaded => 'The photo wasn\'t uploaded. Try again';

  @override
  String get availableOrderTitle => 'Available order';

  @override
  String get orderGoneMessage =>
      'Another driver accepted it, or the customer cancelled it.';

  @override
  String get acceptOrder => 'Accept the order';

  @override
  String get buyFrom => 'You\'ll buy from';

  @override
  String get itemCount => 'Number of items';

  @override
  String get customerBudget => 'Customer\'s budget';

  @override
  String get pickUpFrom => 'You\'ll pick up from';

  @override
  String get storeOrderPrice => 'Order price';

  @override
  String get unknown => 'Unknown';

  @override
  String get youWillDeliver => 'You\'ll deliver';

  @override
  String get trip => 'Trip';

  @override
  String get distance => 'Distance';

  @override
  String get delivery => 'Delivery';

  @override
  String get customerHiddenUntilAccepted =>
      'You\'ll see the customer\'s name and full address after you accept the order.';

  @override
  String get deliverOrderTitle => 'Deliver the order';

  @override
  String get deliverOrderIntro =>
      'Hand over the order and collect the money first, then ask the person receiving it for the delivery code. The code is 6 digits.';

  @override
  String get codeLockedTitle => 'The code is locked';

  @override
  String get codeLockedMessage =>
      'No tries are left. Press “Tell support” and they\'ll check the order and confirm the delivery. Don\'t leave before you agree with them.';

  @override
  String get tellSupport => 'Tell support';

  @override
  String get confirmDelivery => 'Confirm the delivery';

  @override
  String get deliveryProofTake => 'Take a delivery photo (optional)';

  @override
  String get deliveryProofHint => 'A clear photo of the handover';

  @override
  String get deliveryProofAdded => 'The photo was added to the order';

  @override
  String get uploadPhoto => 'Upload the photo';

  @override
  String get billTitle => 'Order receipt';

  @override
  String get billObjectedTitle => 'The customer objected to the bill';

  @override
  String get billPhotoTake => 'Take a photo of the receipt';

  @override
  String get billPhotoTakeAnother => 'Take another photo of the receipt';

  @override
  String get billPhotoHint =>
      'Keep the receipt clear, with all the numbers showing';

  @override
  String get billPhotoReceived =>
      'We have the receipt photo. If only the amount is wrong, fix it and send.';

  @override
  String get billAmount => 'Amount you paid (EGP)';

  @override
  String billAmountBefore(String amount) {
    return 'You entered $amount before';
  }

  @override
  String get billAmountHint => 'E.g. 185.50';

  @override
  String get billAmountInvalid => 'Enter a valid amount, like 185.50';

  @override
  String get billAmountNote =>
      'Enter the amount on the receipt itself, without the delivery price.';

  @override
  String get overBudgetTitle => 'More than the customer\'s budget';

  @override
  String overBudgetMessage(String budget) {
    return 'Their budget is $budget. The order will wait until they approve.';
  }

  @override
  String get billAddedTitle =>
      'The amount is added to the delivery price and shown to the customer';

  @override
  String get billAddedMessage =>
      'If the amount is wrong, the customer can object from the order screen.';

  @override
  String get billPhotoFirst => 'Take a photo of the receipt first';

  @override
  String get confirmBill => 'Confirm the receipt';

  @override
  String get orderDetailsTitle => 'Order details';

  @override
  String get customerChat => 'Chat with the customer';

  @override
  String get withdrawSuggestion => 'Withdraw the suggestion';

  @override
  String get enterBill => 'Enter the bill';

  @override
  String get editBill => 'Edit the bill';

  @override
  String get deliverWithCode => 'Deliver with the customer\'s code';

  @override
  String get workingOn => 'Working on';

  @override
  String get ordersEmptyTitle => 'No orders right now';

  @override
  String get ordersEmptyMessage => 'New orders will show up here on their own.';

  @override
  String get distanceFromYou => 'Distance from you';

  @override
  String aboutDistance(String distance) {
    return 'About $distance';
  }

  @override
  String deliverToAddress(String address) {
    return 'Deliver to: $address';
  }

  @override
  String replacementFor(String item) {
    return 'Replacement for $item';
  }

  @override
  String get itemChangeIntro =>
      'The item won\'t change until the customer agrees.';

  @override
  String get item => 'Item';

  @override
  String get replacementNameHint => 'Name of the replacement';

  @override
  String get itemNameRequired => 'Enter the item\'s name';

  @override
  String get quantity => 'Quantity';

  @override
  String quantityInvalid(int max) {
    return 'Enter a quantity from 1 to $max';
  }

  @override
  String get totalPriceInPounds => 'Total price in EGP (optional)';

  @override
  String get itemPriceHint => 'E.g. 25';

  @override
  String get itemPriceInvalid => 'Enter a valid price, or leave it empty';

  @override
  String get itemNoteHint => 'E.g. The kind you asked for is out of stock';

  @override
  String get sendToCustomer => 'Send to the customer';

  @override
  String get orderAcceptedToast => 'The order is yours';

  @override
  String get orderAdvancedToast => 'The order\'s status changed';

  @override
  String get billReceived => 'The customer got the bill';

  @override
  String get billOverBudgetToast =>
      'The bill is over the budget. Wait for the customer\'s approval';

  @override
  String get changeProposedToast =>
      'The customer got your suggestion. Wait for their answer';

  @override
  String get changeWithdrawnToast => 'You withdrew the suggestion';

  @override
  String get orderDeliveredToast => 'Order delivered. Well done!';

  @override
  String get supportToldToast =>
      'Support got your message and will contact you';

  @override
  String get shopsInOrder => 'Shops, in order';

  @override
  String get shop => 'Shop';

  @override
  String get storeOrderNumber => 'Their order number';

  @override
  String get photoFromCustomer => 'Photo from the customer';

  @override
  String get customerPhoto => 'Customer\'s photo';

  @override
  String get pickUpAt => 'Pick up from';

  @override
  String get parcel => 'Item to deliver';

  @override
  String get details => 'Details';

  @override
  String get customerNote => 'Customer\'s note';

  @override
  String get orderCancelledTitle => 'The order was cancelled';

  @override
  String get orderCancelledMessage =>
      'Don\'t continue with it. If you have the items, contact support.';

  @override
  String get orderDeliveredTitle => 'The order was delivered';

  @override
  String get orderDeliveredMessage =>
      'You finished this order and can accept another one.';

  @override
  String itemSwap(String newName, String oldName) {
    return '“$newName” instead of “$oldName”';
  }

  @override
  String get changePendingTitle => 'Waiting for the customer\'s answer';

  @override
  String changePendingMessage(String swap) {
    return 'You suggested $swap. Don\'t buy the replacement before they agree.';
  }

  @override
  String get changeApprovedTitle => 'The customer agreed to the replacement';

  @override
  String changeApprovedMessage(String swap) {
    return 'Get $swap.';
  }

  @override
  String get changeRefusedTitle => 'The suggestion wasn\'t accepted';

  @override
  String changeRefusedMessage(String swap) {
    return 'Don\'t get $swap.';
  }

  @override
  String get billOpenMessage =>
      'You can continue. If they object, we\'ll tell you here.';

  @override
  String get billOverBudgetTitle => 'The bill is over the budget';

  @override
  String get billOverBudgetMessage =>
      'The order is on hold until the customer approves.';

  @override
  String get billApprovedTitle => 'The customer approved the bill';

  @override
  String get billApprovedMessage => 'This bill is final.';

  @override
  String get billObjectedMessage =>
      'Edit the bill, or wait until they approve it.';

  @override
  String get deliverTo => 'Deliver to';

  @override
  String get money => 'Money';

  @override
  String get itemsPrice => 'Price of the items';

  @override
  String get serviceFee => 'Service fee';

  @override
  String get outstandingFee => 'Old cancellation fee (for the company)';

  @override
  String get outstandingFeeNote =>
      'Collect it from the customer with the bill. It belongs to the company, not to you.';

  @override
  String get customerDiscount => 'Customer\'s discount';

  @override
  String get customerDiscountNote =>
      'The company pays for the discount, not you, and it\'s added to your wallet.';

  @override
  String get collectFromCustomer => 'Collect from the customer';

  @override
  String get totalNotSet => 'The total isn\'t set yet';

  @override
  String get items => 'Items';

  @override
  String get suggestReplacement => 'Suggest swap';

  @override
  String get orderTypeBuy => 'Shopping';

  @override
  String get orderTypePickup => 'Order pickup';

  @override
  String get orderTypeSend => 'Delivery of an item';

  @override
  String get orderTypeErrand => 'Errand';

  @override
  String get startBuying => 'Start shopping';

  @override
  String get startPickup => 'On my way to pick up the order';

  @override
  String get startSend => 'On my way to pick up the item';

  @override
  String get startTask => 'Start the task';

  @override
  String get leaveAfterBuying => 'Bought everything, going to the customer';

  @override
  String get leaveAfterPickup => 'Got the order, going to the customer';

  @override
  String get leaveAfterSend => 'Got the item, going to the recipient';

  @override
  String get goingToCustomer => 'Going to the customer';

  @override
  String get statusAccepted => 'Accepted';

  @override
  String get statusPreparing => 'Preparing';

  @override
  String get statusOnTheWay => 'On the way';

  @override
  String get statusDelivered => 'Delivered';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get takenPhoto => 'The photo you took';

  @override
  String get changePhoto => 'Replace photo';

  @override
  String enlargePhoto(String title) {
    return 'Enlarge: $title';
  }

  @override
  String get storePaidTitle => 'Already paid. Don\'t pay the shop anything';

  @override
  String get storePaidWithFeeMessage =>
      'Only collect the delivery price and the old cancellation fee from the customer.';

  @override
  String get storePaidMessage =>
      'Only collect the delivery price from the customer.';

  @override
  String get errorCameraPermission =>
      'The camera didn\'t open. Check in your phone\'s settings that the app is allowed to use it';

  @override
  String get errorPhotoUploadFailed => 'The photo wasn\'t uploaded. Try again';

  @override
  String get errorSubmitApplication =>
      'We couldn\'t send your application. Try again';

  @override
  String get signupIncomplete =>
      'Some things are missing. Add them and send again';

  @override
  String get signupTitle => 'Driver registration';

  @override
  String get idNameRequired => 'Enter your name as it is on your ID';

  @override
  String get idNameNotFull => 'Enter your full name, as on your ID';

  @override
  String get idNameLettersOnly => 'Use letters only in the name';

  @override
  String get idNameTooLong => 'The name is too long';

  @override
  String get idName => 'Name as on your ID';

  @override
  String get idNameHint => 'Your full name';

  @override
  String get signupDocumentsTitle =>
      'Next, we\'ll ask for photos of your documents';

  @override
  String get signupDocumentsMessage =>
      'The front and back of your ID, and a photo of you. Our team reviews all of it before activation.';

  @override
  String get signupNeedsTitle => 'What you\'ll need for the next steps';

  @override
  String get signupNeedsId => 'The front and back of your ID';

  @override
  String get signupNeedsSelfie =>
      'A selfie, and the documents for how you deliver';

  @override
  String get signupNeedsTime => 'All from your phone, in 5 minutes';

  @override
  String get photoAccepted => 'Accepted, no need to take it again';

  @override
  String get photoTakenHidden =>
      'Taken. We don\'t show it again, for your privacy';

  @override
  String get photoTaken => 'Taken';

  @override
  String get takePhotoAgain => 'Take it again';

  @override
  String get openCamera => 'Open the camera';

  @override
  String photoStillUploading(String photo) {
    return 'Wait for the upload to finish: $photo';
  }

  @override
  String photoNotUploaded(String photo) {
    return 'Not uploaded, try again: $photo';
  }

  @override
  String photoNeededFirst(String photo) {
    return 'Needed first: $photo';
  }

  @override
  String get selfieTitle => 'Take a photo of yourself now';

  @override
  String get selfieSubtitle =>
      'So we know that the person registering is the owner of the ID';

  @override
  String get idBackTitle => 'Take a photo of the back of your ID';

  @override
  String get idBackSubtitle => 'Same rules, without covering anything';

  @override
  String get idFrontTitle => 'Take a photo of the front of your ID';

  @override
  String get idFrontSubtitle => 'Keep it clear, with no glare';

  @override
  String get selfieRulesTitle => 'Photo rules';

  @override
  String get selfieRuleFace => 'Your whole face shows, in a bright place';

  @override
  String get selfieRuleFilters => 'No filters or old photos';

  @override
  String get selfieRuleReview => 'We compare the photo with your ID';

  @override
  String get idBackRulesTitle => 'Keep in mind';

  @override
  String get idBackRuleValid => 'The ID must be valid, not expired';

  @override
  String get idBackRuleOriginal =>
      'We don\'t accept screenshots or photocopies';

  @override
  String get idBackRulePrivacy =>
      'Your data is encrypted, and only the reviewers see it';

  @override
  String get idFrontRulesTitle => 'How to take a good photo';

  @override
  String get idFrontRuleSurface => 'Put it on a flat surface in good light';

  @override
  String get idFrontRuleEdges => 'Don\'t crop the edges or cover the ID number';

  @override
  String get idFrontRuleRetake =>
      'If it isn\'t clear, we\'ll ask you to take it again';

  @override
  String get reviewMissingFirst => 'Add the missing things first';

  @override
  String get reviewReadyTitle => 'Everything is ready';

  @override
  String get reviewMissingTitle => 'Some things are still missing';

  @override
  String get reviewReadySubtitle =>
      'Check your details before you send them to our team';

  @override
  String get reviewCorrectSubtitle =>
      'If your name, delivery type or plate number is wrong, tap it to fix it before you send';

  @override
  String get reviewMissingSubtitle => 'Tap each missing item to complete it';

  @override
  String get sendForActivation => 'Send for activation';

  @override
  String get mobile => 'Mobile';

  @override
  String get deliveryMethod => 'Delivery method';

  @override
  String get plateNumber => 'Plate number';

  @override
  String get documents => 'Documents';

  @override
  String get photoAcceptedShort => 'Accepted';

  @override
  String get afterSendingTitle => 'After you send it';

  @override
  String get afterSendingReview =>
      'Our team reviews your details and documents';

  @override
  String get afterSendingTime => 'The review takes up to 24 hours';

  @override
  String get afterSendingNotice => 'You\'ll get a notification with the result';

  @override
  String get afterSendingMissing =>
      'If a document is missing, we\'ll ask you to upload it again';

  @override
  String get noOrdersYetTitle => 'You won\'t get orders before activation';

  @override
  String get noOrdersYetMessage =>
      'As soon as our team approves, orders will show up for you';

  @override
  String get missing => 'Missing';

  @override
  String get vehicleMotorcycle => 'Petrol motorcycle';

  @override
  String get vehicleElectricMotorcycle => 'Electric motorcycle';

  @override
  String get vehicleScooter => 'Scooter';

  @override
  String get vehicleCar => 'Car';

  @override
  String get vehicleBicycle => 'Bicycle';

  @override
  String get vehicleOnFoot => 'On foot';

  @override
  String get theMotorcycle => 'motorcycle';

  @override
  String get theCar => 'car';

  @override
  String get theBicycle => 'bicycle';

  @override
  String get theDelivery => 'delivery';

  @override
  String get motorcycleNeeds =>
      'License + photo of the motorcycle and its plate number';

  @override
  String get carNeeds => 'License + photo of the car and its plate number';

  @override
  String get electricMotorcycleNeeds =>
      'Only a photo of the motorcycle, no license';

  @override
  String get bicycleNeeds => 'Only a photo of the bicycle';

  @override
  String get nothingMoreNeeded => 'No more documents needed';

  @override
  String photoOfVehicle(String vehicle) {
    return 'Photo of your $vehicle';
  }

  @override
  String get idFrontHint => 'The name and number must show';

  @override
  String get idBackHint => 'The whole back must show';

  @override
  String get selfieHint => 'No sunglasses or cap';

  @override
  String get licenseHint => 'A photo of a valid license';

  @override
  String get plateHint => 'The plate number must be clear';

  @override
  String get bicycleHint => 'The whole vehicle shows';

  @override
  String get signupIdTitle => 'ID photo';

  @override
  String get signupSelfieTitle => 'Your photo';

  @override
  String get signupVehicleTitle => 'How do you deliver?';

  @override
  String vehicleDocuments(String vehicle) {
    return 'Your $vehicle documents';
  }

  @override
  String get signupReviewTitle => 'Review and send';

  @override
  String get signupLastStep => 'Last step';

  @override
  String get signupCorrection => 'Edit your details';

  @override
  String get next => 'Next';

  @override
  String get retakePhotosTitle => 'We need you to take these photos again';

  @override
  String get plateRequired => 'Enter the plate number';

  @override
  String get plateInvalid =>
      'Enter the plate number exactly as it is, e.g. أ ب ج 1234';

  @override
  String requiredDocuments(String documents) {
    return 'Required: $documents';
  }

  @override
  String get continueToReview => 'Continue to the review';

  @override
  String get plateExample => 'E.g. أ ب ج 1234';

  @override
  String get platePhotoTitle =>
      'The plate number is the most important part of the photo';

  @override
  String get platePhotoMessage =>
      'If it can\'t be read, the review will send it back to you';

  @override
  String get onFootMessage => 'Your ID and photo are enough for activation';

  @override
  String get uploadedSoFar => 'What you uploaded';

  @override
  String photoMissing(String photo) {
    return '$photo · Missing';
  }

  @override
  String get onFootChangeTitle => 'You can change the vehicle';

  @override
  String get onFootChangeMessage =>
      'Go back and choose another type anytime before you send your application';

  @override
  String get vehicleRequired => 'Choose how you deliver first';

  @override
  String get waitForPhoto => 'Wait for the photo to finish uploading';

  @override
  String get chooseVehicle => 'Choose how you deliver';

  @override
  String get chooseVehicleSubtitle =>
      'The documents we ask for depend on your choice';

  @override
  String get vehicleChangeTitle =>
      'You can change how you deliver before you send';

  @override
  String get vehicleChangeMessage =>
      'But you must upload the documents of the new type';

  @override
  String get locationForCustomerTitle => 'Let the customer see where you are';

  @override
  String get locationForCustomerMessage =>
      'The customer follows you on the map until the order arrives, and stops seeing you as soon as it is finished. The management sees where you are while you are online. Both are only while the app is open.';

  @override
  String get locationForOrdersTitle => 'See the nearest orders first';

  @override
  String get locationForOrdersMessage =>
      'We need your location to sort the orders from nearest to farthest. The management also sees it while you are online and the app is open.';

  @override
  String get openAppSettings => 'Open the app\'s settings';

  @override
  String get turnOnLocation => 'Turn on location on your phone';

  @override
  String get allowLocation => 'Allow location';

  @override
  String get frozenTitle => 'Frozen transactions';

  @override
  String get frozenEmpty => 'No frozen transactions';

  @override
  String get settlementTitle => 'Settlement details';

  @override
  String get settledEntries => 'Settled transactions';

  @override
  String get settlementEmpty => 'No transactions in this settlement';

  @override
  String get thisWeek => 'This week';

  @override
  String get thisMonth => 'This month';

  @override
  String get all => 'All';

  @override
  String get statement => 'Statement';

  @override
  String get statementEmpty => 'No transactions in this period';

  @override
  String get walletAllTime => 'All your work in total';

  @override
  String get earned => 'Your earnings';

  @override
  String get commission => 'Commission';

  @override
  String get cashCollected => 'Cash you collected';

  @override
  String get earnedNote =>
      'Your earnings include the price of the items you paid shops for.';

  @override
  String get walletAllTimeNote =>
      'These numbers are since you started. Settlements also change your balance.';

  @override
  String get newestEntries => 'Latest transactions';

  @override
  String get walletEmptyTitle => 'No transactions yet';

  @override
  String get walletEmptyMessage =>
      'When you finish an order or an errand, its amounts will show up here.';

  @override
  String get balanceOwedTitle => 'You owe the company';

  @override
  String get balanceOwedMessage =>
      'This is the company\'s money that you still have. It hasn\'t been settled yet.';

  @override
  String get balanceDueTitle => 'The company owes you';

  @override
  String get balanceDueMessage => 'This is money the company will pay you.';

  @override
  String get balanceZeroTitle => 'You\'re all settled';

  @override
  String get balanceZeroMessage =>
      'You don\'t owe anything, and nothing is owed to you.';

  @override
  String get frozenCardTitle => 'You have frozen transactions';

  @override
  String get frozenCardNote =>
      'They won\'t be settled until the company reviews them.';

  @override
  String get frozenCardAction => 'See them and the reason';

  @override
  String get weekSettlement => 'Weekly settlement';

  @override
  String get balanceCorrection => 'Balance correction';

  @override
  String get frozen => 'Frozen';

  @override
  String freezeReason(String reason) {
    return 'Reason for freezing: $reason';
  }

  @override
  String reasonOf(String reason) {
    return 'Reason: $reason';
  }

  @override
  String correctionAdded(String amount) {
    return 'In your favor: $amount was added to your balance';
  }

  @override
  String correctionTaken(String amount) {
    return 'Against you: $amount was taken from your balance';
  }

  @override
  String correctionReason(String reason) {
    return 'Reason for the correction: $reason';
  }

  @override
  String dateRange(String start, String end) {
    return 'From $start to $end';
  }

  @override
  String settlementYouPaid(String amount) {
    return 'You paid the company $amount';
  }

  @override
  String settlementCompanyPaid(String amount) {
    return 'The company paid you $amount';
  }

  @override
  String get settlementNothingOwed => 'Nobody owed anything';

  @override
  String get paymentReference => 'Transaction number';

  @override
  String get seeSettlementEntries => 'See the settlement\'s transactions';

  @override
  String errorWalletDebt(String amount) {
    return 'You owe the company $amount. Pay it from the wallet to get new orders';
  }

  @override
  String get errorWalletDebtUnknown =>
      'You owe the company money. Pay it from the wallet to get new orders';

  @override
  String get errorAccountBusy =>
      'You still have open work. Finish it first, then try again';

  @override
  String get debtStopsTitle => 'New orders are paused for you';

  @override
  String debtStopsMessage(String amount) {
    return 'You owe the company $amount. Pay it to get new orders again. The orders you have go on as usual.';
  }

  @override
  String get payDebt => 'Pay what you owe';

  @override
  String debtNotice(String amount, String limit) {
    return 'You owe the company $amount. If it reaches $limit, new orders pause until you pay.';
  }

  @override
  String debtNoticeNoLimit(String amount) {
    return 'You owe the company $amount. Pay it so new orders do not pause.';
  }

  @override
  String get bonus => 'Bonus';

  @override
  String get walletDeposit => 'Wallet top-up';

  @override
  String depositNoteOf(String note) {
    return 'Note: $note';
  }

  @override
  String get depositPayTo => 'Pay to';

  @override
  String get depositHowTitle => 'A manager reviews it first';

  @override
  String get depositHowMessage =>
      'Once approved, the money pays what you owe first. The rest stays as your balance for the coming commissions.';

  @override
  String get depositAmount => 'The amount you paid, in pounds';

  @override
  String get depositAmountHint => 'For example: 100';

  @override
  String get depositAmountInvalid => 'Enter a valid amount above zero';

  @override
  String get depositAmountTooBig => 'This amount is more than allowed';

  @override
  String get depositNote => 'How did you pay?';

  @override
  String get depositNoteHint => 'For example: a transfer from my wallet number';

  @override
  String get depositNoteMissing => 'Write how you paid';

  @override
  String get depositPhoto => 'Proof of payment';

  @override
  String get depositPhotoHint =>
      'The transfer or the receipt, with the amount and date showing';

  @override
  String get depositPhotoFirst => 'Add the proof of payment first';

  @override
  String get depositFromCamera => 'Take a photo';

  @override
  String get depositFromGallery => 'Choose from your photos';

  @override
  String get depositSend => 'Send the request';

  @override
  String get depositSentToast =>
      'We got your request. A manager will review it';

  @override
  String get depositRequests => 'Your top-up requests';

  @override
  String get depositRequestsEmpty => 'No top-up requests yet';

  @override
  String get depositPending => 'In review';

  @override
  String get depositApproved => 'Approved';

  @override
  String get depositRejected => 'Rejected';

  @override
  String depositRejectedWhy(String reason) {
    return 'Why it was rejected: $reason';
  }

  @override
  String get errorSendDeposit => 'We could not send the request. Try again';

  @override
  String get errorDepositPhotoUsed =>
      'This photo is already used in another request. Add the proof of this payment';

  @override
  String get errorDepositSavedBefore =>
      'Your first try may have been saved with other details. Check the requests below before you send again';

  @override
  String get errorLoadDeposits => 'We could not load your requests right now';

  @override
  String get earningsTitle => 'Your profit';

  @override
  String get lastYear => 'Last year';

  @override
  String get earningsNet => 'Your net profit';

  @override
  String get earningsOrders => 'Orders you finished';

  @override
  String get earningsErrands => 'Errands you finished';

  @override
  String get earningsDeliveryFees => 'Delivery fees';

  @override
  String get earningsErrandsTotal => 'Errands';

  @override
  String get earningsBonuses => 'Bonuses';

  @override
  String get earningsCommission => 'The app\'s commission (taken off)';

  @override
  String get earningsNote => 'Without what you paid the shops.';

  @override
  String get earningsJobs => 'The work you finished';

  @override
  String get earningsJobsEmpty => 'No finished work in this period';

  @override
  String get missingConfigTitle =>
      'This version is missing its Firebase settings';

  @override
  String get missingConfigMessage =>
      'You can\'t sign in from it. Get another version or ask the person who sent it to you.';

  @override
  String priceInPounds(String amount) {
    return '$amount EGP';
  }

  @override
  String timeMorning(String time) {
    return '$time AM';
  }

  @override
  String timeEvening(String time) {
    return '$time PM';
  }

  @override
  String dayAndTime(String day, String time) {
    return '$day $time';
  }

  @override
  String uploadingPhoto(String percent) {
    return 'Uploading the photo... $percent';
  }

  @override
  String frozenOwed(String amount) {
    return '$amount that you owe is frozen.';
  }

  @override
  String frozenDue(String amount) {
    return '$amount that you are owed is frozen.';
  }

  @override
  String get signupSideFront => 'Front';

  @override
  String get signupSideBack => 'Back';

  @override
  String signupStep(int number, int count) {
    return 'Step $number of $count';
  }

  @override
  String signupStepOfSide(int number, int count, String side) {
    return 'Step $number of $count · $side';
  }

  @override
  String get filterOrders => 'Orders';

  @override
  String get online => 'Online';

  @override
  String get offline => 'Offline';

  @override
  String get onlineHint =>
      'You get new orders and errands, and the management sees where you are while you are online and the app is open';

  @override
  String get offlineHint =>
      'You get no new orders. The ones you have go on as usual';

  @override
  String get offlineTitle => 'You\'re offline';

  @override
  String get offlineMessage => 'Go online to see new orders and errands';

  @override
  String get goOnline => 'Go online';

  @override
  String get newOrderTitle => 'New order available';

  @override
  String get errorSaveChoice => 'We couldn\'t save your choice. Try again';

  @override
  String get language => 'Language';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get support => 'Support';

  @override
  String get talkToSupport => 'Chat with support';

  @override
  String get supportContacts => 'Contact details';

  @override
  String get gebhaTeam => 'Gebha team';

  @override
  String get supportEmptyTitle => 'Hello! How can we help?';

  @override
  String get supportEmptyMessage =>
      'Write your question or problem, and the Gebha team will answer you here.';

  @override
  String get supportClosedNote => 'This chat has ended, so it is read-only now';

  @override
  String get newSupportChat => 'Start a new chat';

  @override
  String get supportHint =>
      'Contact us if there\'s a problem. Our contacts are on the website. Tap a line to copy it.';

  @override
  String get supportPhone => 'Support phone';

  @override
  String get supportEmail => 'Support email';

  @override
  String get supportWebsite => 'Gebha website';

  @override
  String get copied => 'Copied';

  @override
  String nextToPlace(String place) {
    return 'next to $place';
  }

  @override
  String get routeTitle => 'Your route';

  @override
  String get refreshRoute => 'Sort the stops from where I am now';

  @override
  String get routeRefreshed => 'Sorted by the shortest way from where you are';

  @override
  String get routeRefreshedNoPlace =>
      'We do not know where you are, so this is only from the shops to the customer';

  @override
  String get routeLineNote => 'The line shows only the order, not the streets';

  @override
  String routeTotal(String distance) {
    return 'About $distance in all';
  }

  @override
  String stopFromYou(String distance) {
    return 'About $distance from you';
  }

  @override
  String stopFromLast(String distance) {
    return 'About $distance from the one before';
  }

  @override
  String shopOrdinal(String number) {
    String _temp0 = intl.Intl.selectLogic(number, {
      '1': 'First shop',
      '2': 'Second shop',
      '3': 'Third shop',
      '4': 'Fourth shop',
      '5': 'Fifth shop',
      '6': 'Sixth shop',
      '7': 'Seventh shop',
      'other': 'Shop $number',
    });
    return '$_temp0';
  }

  @override
  String get customerHome => 'The customer';

  @override
  String get nextStop => 'Next stop';

  @override
  String get stopVisited => 'Done';

  @override
  String get markStop => 'Done with this shop';

  @override
  String get unmarkStop => 'Not done yet';

  @override
  String get stopWithoutPlace =>
      'It has no place on the map, so follow the address';

  @override
  String get directions => 'Directions';

  @override
  String get openWholeRoute => 'Open the whole route';

  @override
  String get openNextStop => 'Open the way to the next stop';

  @override
  String get zoomIn => 'Zoom in';

  @override
  String get zoomOut => 'Zoom out';

  @override
  String get showWholeRoute => 'Show the whole route';

  @override
  String get yourPlace => 'Your place';

  @override
  String get shopCount => 'Shops';

  @override
  String get shopsDistance => 'Way through the shops';

  @override
  String get addProfilePhoto => 'Add your photo';

  @override
  String get changeProfilePhoto => 'Change your photo';

  @override
  String get removeProfilePhoto => 'Remove photo';

  @override
  String get profilePhotoCamera => 'Take a photo';

  @override
  String get profilePhotoGallery => 'Choose from your photos';

  @override
  String get editProfile => 'Edit my details';

  @override
  String get reviewedDetailsNote =>
      'Your name and number were reviewed with your documents. If they are wrong, contact support.';

  @override
  String get yourPhoto => 'Your photo';

  @override
  String get savingPhoto => 'Saving your photo';

  @override
  String get errorSavePhoto => 'We couldn\'t save your photo. Try again';

  @override
  String get errorRemovePhoto => 'We couldn\'t remove your photo. Try again';

  @override
  String get errorOpenGallery =>
      'We couldn\'t open your photos. Check that the app is allowed to use them';

  @override
  String get fleetSessionEnded =>
      'You are no longer signed in on this phone. If your shift is still open, ask the management for a new code';

  @override
  String get fleetDrivers => 'Gebha\'s drivers';

  @override
  String get shiftCode => 'Shift code';

  @override
  String get shiftCodeHint =>
      'Type the code the management gave you to start your shift';

  @override
  String get shiftCodeEnter => 'Start the shift';

  @override
  String get shiftCodeOnceTitle => 'The code works once';

  @override
  String get shiftCodeOnceMessage =>
      'And only for a short time. If it ended or does not work, ask the management for a new one';

  @override
  String get errorShiftCode =>
      'The code does not work. Check it, or ask the management for a new one';

  @override
  String errorShiftCodeTriesLeft(int left) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: 'The code does not work. Check it, you have $left tries left',
      one: 'The code does not work. Check it, you have one try left',
      zero: 'The code does not work, and you have no tries left. Ask the management for a new one',
    );
    return '$_temp0';
  }

  @override
  String get errorShiftCodeLocked =>
      'Too many wrong codes. Wait a little and try again';

  @override
  String errorShiftCodeLockedUntil(String time) {
    return 'Too many wrong codes. Try again at $time';
  }

  @override
  String get errorFleetOff =>
      'The service for Gebha\'s drivers is off now. Call the management';

  @override
  String get errorOpenOrder =>
      'You still have an open order. Finish it, then hand in the vehicle';

  @override
  String get errorShiftChanged =>
      'The shift has changed. Check where it is now';

  @override
  String get errorShiftPhotoMissing =>
      'A photo is missing. Take it and send again';

  @override
  String get errorPhotosUnavailable =>
      'Photos cannot be uploaded now. Call the management';

  @override
  String errorOdometerLow(String km) {
    return 'The odometer reading is below the last one ($km). Check it';
  }

  @override
  String errorOdometerJump(String km) {
    return 'The odometer reading is far from the last one ($km). Check it and confirm';
  }

  @override
  String get errorOdometerWrong => 'Check the odometer reading';

  @override
  String get myShift => 'My shift';

  @override
  String get shiftSettings => 'Settings';

  @override
  String get shiftAwaitingPickup => 'Waiting for you to take the vehicle';

  @override
  String get shiftActive => 'Your shift is on';

  @override
  String get shiftReturning => 'Handing the vehicle in';

  @override
  String get shiftSettling => 'Your shift is being reviewed';

  @override
  String get shiftClosed =>
      'The management closed your shift. You get a new code for the next one';

  @override
  String get shiftCancelled =>
      'This shift was cancelled. Call the management if you need a new code';

  @override
  String get shiftNextPickup =>
      'Next: photograph the odometer, the fuel and every side of the vehicle, then confirm that you took it';

  @override
  String get shiftNextWork =>
      'When you finish, open the settings and tap “Hand in the vehicle”';

  @override
  String get shiftNextReturn =>
      'Next: park the vehicle, photograph it with the odometer and the fuel, then confirm that you handed it in';

  @override
  String get shiftNextReview =>
      'You handed the vehicle in, and the management is checking it. You will be signed out when the shift is closed';

  @override
  String get shiftStepPickup => 'Take the vehicle';

  @override
  String get shiftStepWork => 'Work';

  @override
  String get shiftStepReturn => 'Hand the vehicle in';

  @override
  String get shiftStepReview => 'Review by the management';

  @override
  String get shiftStepDone => 'Done';

  @override
  String get shiftStepNow => 'Now';

  @override
  String get shiftStepLater => 'Later';

  @override
  String get shiftVehicle => 'The vehicle';

  @override
  String get shiftVehicleType => 'Type';

  @override
  String get shiftVehicleModel => 'Model';

  @override
  String get shiftLastKm => 'Last odometer reading';

  @override
  String get shiftStartKm => 'Odometer when you took it';

  @override
  String get shiftDriver => 'Your details';

  @override
  String get shiftDriverName => 'Name';

  @override
  String get shiftLicenseUntil => 'Your license is valid until';

  @override
  String get shiftStartedAt => 'The shift started';

  @override
  String get returnVehicle => 'Hand in the vehicle';

  @override
  String get returnHint => 'When all your orders are finished, start from here';

  @override
  String get returnBeforePickup =>
      'You can hand the vehicle in after you confirm that you took it';

  @override
  String get returnStartedHint =>
      'You started handing it in. If you will go on working, go back to the shift';

  @override
  String get returnCancel => 'Back to the shift';

  @override
  String get shiftNoSignOut =>
      'You stay signed in until the management closes the shift';

  @override
  String get errorSaveShiftWork =>
      'We couldn\'t save the photos on the phone. Check that it has space and try again';

  @override
  String get errorShiftWorkWaiting =>
      'Photos are still being sent. Wait until they arrive';

  @override
  String get shiftWorkWaitingTitle => 'Your photos are saved on the phone';

  @override
  String get shiftWorkWaitingMessage =>
      'We keep sending them until they arrive. Do not delete the app';

  @override
  String get shiftWorkRefusedTitle => 'What you sent needs a check';

  @override
  String get vehiclePhotosPickup => 'Photograph the vehicle and take it';

  @override
  String get vehiclePhotosReturn => 'Photograph the vehicle and hand it in';

  @override
  String get vehicleConfirmPickup => 'Confirm the pickup';

  @override
  String get vehicleConfirmReturn => 'Confirm the return';

  @override
  String vehicleFormStep(int number, int count, String page) {
    return 'Step $number of $count: $page';
  }

  @override
  String get vehicleOdometer => 'Odometer';

  @override
  String get vehicleFuel => 'Fuel';

  @override
  String get vehicleSides => 'Every side of the vehicle';

  @override
  String get vehicleReview => 'Review';

  @override
  String get vehicleReviewHint =>
      'Check the photos and numbers. Tap anything that is wrong to change it';

  @override
  String get vehiclePhotoOdometer => 'Photo of the odometer';

  @override
  String get vehiclePhotoOdometerHint => 'Get close enough to read every digit';

  @override
  String get vehiclePhotoFuel => 'Photo of the fuel gauge';

  @override
  String get vehiclePhotoFuelHint => 'Turn the key on so the gauge shows';

  @override
  String get vehiclePhotoFront => 'Photo of the front';

  @override
  String get vehiclePhotoBack => 'Photo of the back';

  @override
  String get vehiclePhotoLeft => 'Photo of the left side';

  @override
  String get vehiclePhotoRight => 'Photo of the right side';

  @override
  String get vehiclePhotoSideHint => 'Keep the whole side in the photo';

  @override
  String get vehiclePhotoPlace => 'Photo of the vehicle where it is parked';

  @override
  String get vehiclePhotoPlaceHint =>
      'Park the vehicle, and show the place around it';

  @override
  String get vehicleOdometerReading => 'Odometer reading in kilometres';

  @override
  String get vehicleOdometerHint => 'Type the number as it shows';

  @override
  String get vehicleOdometerNeeded => 'Type the odometer reading first';

  @override
  String vehicleLastReading(String km) {
    return 'Last reading: $km';
  }

  @override
  String get vehicleReadingIsRight => 'It is right, send it';

  @override
  String get vehicleFuelQuestion => 'How much fuel is there?';

  @override
  String get vehicleFuelNeeded => 'Choose the fuel level first';

  @override
  String get fuelEmpty => 'Empty';

  @override
  String get fuelQuarter => '1/4';

  @override
  String get fuelHalf => '1/2';

  @override
  String get fuelThreeQuarters => '3/4';

  @override
  String get fuelFull => 'Full';

  @override
  String get vehicleFormSaved => 'Saved on the phone, and being sent now';

  @override
  String get locationForPhotosTitle => 'Show where the photos were taken';

  @override
  String get locationForPhotosMessage =>
      'If you allow it, your location is saved with each photo you take here. You can take them without it';

  @override
  String get returnContinue => 'Go on with the return';

  @override
  String shiftWorkProgress(int sent, int total) {
    return '$sent of $total photos sent';
  }

  @override
  String get shiftWorkSendNow => 'Send now';

  @override
  String get shiftWorkCorrect => 'Check it and send again';

  @override
  String get vehiclePlace => 'Where it is parked';

  @override
  String get addShopBill => 'Add a bill';

  @override
  String get payShop => 'Pay the shop';

  @override
  String get costNotKnown => 'Not known';

  @override
  String enterBillOf(String shop) {
    return 'Photograph the receipt of $shop';
  }

  @override
  String get billPartialTitle => 'A shop still has no receipt';

  @override
  String get billPartialMessage =>
      'Photograph the receipt of every shop whose price isn\'t known and enter its price, so that the customer sees the total and you can leave.';

  @override
  String get billPartialToast =>
      'The receipt is saved. The other shops are left';

  @override
  String get errorShiftMoney => 'We couldn\'t get the shift\'s sums, try again';

  @override
  String get errorRefuseOrder => 'We couldn\'t give the order back, try again';

  @override
  String get errorExpensePending => 'An expense is still waiting for review';

  @override
  String get errorDepositPending =>
      'Cash you handed in is still waiting for review';

  @override
  String get errorAmountChanged =>
      'The numbers changed, check them and confirm again';

  @override
  String get fleetOrders => 'Orders of this shift';

  @override
  String get fleetNoOpenOrder =>
      'No order with you now. It will come by itself.';

  @override
  String fleetDeliveredCount(int count) {
    return 'Delivered in this shift: $count';
  }

  @override
  String get refuseOrder => 'Refuse the order';

  @override
  String get refuseOrderReason => 'Why you refuse it';

  @override
  String get refuseOrderReasonHint => 'For example: the vehicle has a problem';

  @override
  String get orderRefusedToast => 'The order was given back';

  @override
  String get writeReason => 'Write the reason';

  @override
  String get fleetCodeLockedMessage =>
      'No tries left. Call the management, who will check the order and confirm the delivery. Don\'t leave before you agree with them.';

  @override
  String get moneyTitle => 'Cash and expenses';

  @override
  String get moneyCard => 'Shift account';

  @override
  String get moneyExpectedCash => 'Cash you should be holding';

  @override
  String get moneyCashLimit => 'Most cash you may hold';

  @override
  String get cashNearTitle => 'Near the cash limit';

  @override
  String get cashNearMessage => 'Hand cash in before you reach the limit.';

  @override
  String get cashFullTitle => 'Cash limit reached';

  @override
  String get cashFullMessage =>
      'No cash orders come until you hand cash in and it is confirmed.';

  @override
  String get moneyOpeningFloat => 'Opening cash';

  @override
  String get moneyFares => 'Delivery fares';

  @override
  String get moneyWalletFares => 'Fares paid from wallets';

  @override
  String get moneyFees => 'Fees';

  @override
  String get moneyDiscounts => 'Customer discounts';

  @override
  String get moneyGoodsCollected => 'Goods collected';

  @override
  String get moneyGoodsPaid => 'Goods you paid';

  @override
  String get moneyFuel => 'Approved fuel';

  @override
  String get moneyOtherExpenses => 'Other approved expenses';

  @override
  String get moneyDeposited => 'Cash handed in';

  @override
  String get moneyShare => 'Your share';

  @override
  String get moneyYouPay => 'You hand over';

  @override
  String get moneyYouGet => 'The company pays you';

  @override
  String moneyPending(int expenses, int deposits) {
    return 'Waiting for review: $expenses expenses, $deposits cash hand-ins';
  }

  @override
  String get confirmAccounts => 'Confirm these numbers';

  @override
  String get confirmedAccounts =>
      'You confirmed. The management will close the shift.';

  @override
  String get addExpense => 'Add an expense';

  @override
  String get askApproval => 'Ask for approval of an expense';

  @override
  String get handCash => 'Hand cash in';

  @override
  String get expensesSection => 'Expenses';

  @override
  String get approvalsSection => 'Approval requests';

  @override
  String get depositsSection => 'Cash handed in';

  @override
  String get nothingYet => 'Nothing yet';

  @override
  String get recordPending => 'Waiting for review';

  @override
  String get recordApproved => 'Approved';

  @override
  String get recordRejected => 'Rejected';

  @override
  String get recordCancelled => 'Cancelled';

  @override
  String get recordUsed => 'Used';

  @override
  String get cashDeposit => 'Cash hand-in';

  @override
  String get expenseFuel => 'Fuel';

  @override
  String get expenseMaintenance => 'Maintenance';

  @override
  String get expenseTyres => 'Tyres';

  @override
  String get expenseWash => 'Wash';

  @override
  String get expenseOther => 'Other';

  @override
  String get expenseType => 'Kind of expense';

  @override
  String get amountInPounds => 'Amount in pounds';

  @override
  String get amountHint => 'For example 150';

  @override
  String get writeAmount => 'Write a valid amount';

  @override
  String get litres => 'Litres';

  @override
  String get litresHint => 'For example 5.5';

  @override
  String get writeLitres => 'Write the litres';

  @override
  String get expenseNote => 'Note';

  @override
  String get expenseNoteHint => 'Optional';

  @override
  String get photoBefore => 'The gauge before filling';

  @override
  String get photoPump => 'The pump\'s meter';

  @override
  String get photoAfter => 'The gauge after filling';

  @override
  String get photoReceipt => 'The receipt';

  @override
  String get photoExpenseHint => 'Take it with the camera, clearly';

  @override
  String get noBeforeReason => 'Why is there no photo from before?';

  @override
  String get noBeforeReasonHint => 'Write it if there is no photo from before';

  @override
  String get expensePhotosMissing => 'Take all the photos that are needed';

  @override
  String get sendExpense => 'Send the expense';

  @override
  String get expenseSaved => 'The expense is saved and will be sent';

  @override
  String get expenseApprovalUsed => 'It uses an approval of the management';

  @override
  String get approvalNote => 'What is it for?';

  @override
  String get approvalNoteHint => 'For example: a new back tyre';

  @override
  String get sendRequest => 'Send the request';

  @override
  String get requestSaved => 'The request is saved and will be sent';

  @override
  String get depositHint => 'Write what you hand to the management';

  @override
  String get taskWaiting => 'Waiting to be sent';

  @override
  String get taskRefused => 'Not received';

  @override
  String get taskRemove => 'Remove it';

  @override
  String get taskConfirmReading => 'The reading is right, send it';

  @override
  String get taskApprovalNeeded =>
      'This amount needs an approval first. Ask for one, then add it again.';

  @override
  String taskApprovalAbove(String amount) {
    return 'An expense above $amount needs an approval first. Ask for one and add it again.';
  }

  @override
  String get taskPhotoMissing => 'A photo is missing, add it again';

  @override
  String get taskShiftChanged => 'The shift moved on before it arrived';

  @override
  String get taskInvalid => 'The server did not accept it, add it again';

  @override
  String get emergency => 'Emergency';

  @override
  String get emergencyReport => 'Report an emergency';

  @override
  String get emergencyIntro =>
      'Your place goes to the management at once, and no new order comes.';

  @override
  String get emergencyAccident => 'Accident';

  @override
  String get emergencyBreakdown => 'Breakdown';

  @override
  String get emergencyTheft => 'Theft';

  @override
  String get emergencyNote => 'What happened?';

  @override
  String get emergencySend => 'Send the report';

  @override
  String get emergencySaved => 'The report is saved and is being sent';

  @override
  String get emergencyOpenTitle => 'The management has your report';

  @override
  String get emergencyOpenMessage =>
      'No new order comes until the management closes it.';

  @override
  String get emergencyWaitingTitle => 'The report has not arrived yet';

  @override
  String get emergencyWaitingMessage =>
      'It is sent when the network is back. If it is urgent, call the management.';

  @override
  String get statementsTitle => 'Your statements';

  @override
  String get monthStatements => 'Monthly statements';

  @override
  String get closedShifts => 'Closed shifts';

  @override
  String get monthSalary => 'Salary';

  @override
  String get monthBonus => 'Bonus';

  @override
  String get monthCarried => 'Carried difference';

  @override
  String get monthTotal => 'Total';

  @override
  String get monthSharesPaid => 'Shares you already got';

  @override
  String get monthShiftCount => 'Shifts';

  @override
  String get monthPaid => 'Paid';

  @override
  String get monthDraft => 'Being checked';

  @override
  String get correction => 'Correction';

  @override
  String get sharePaid => 'Share you got';

  @override
  String get cashReceived => 'Cash you handed over';

  @override
  String get errorScores => 'We couldn\'t get your score, try again';

  @override
  String get scoresTitle => 'Your score and bonus';

  @override
  String get scoreTotal => 'Score';

  @override
  String get scorePunctuality => 'On time';

  @override
  String get scoreRating => 'Customer rating';

  @override
  String get scoreSpeed => 'Delivery speed';

  @override
  String get scoreAcceptance => 'Orders accepted';

  @override
  String get scoreOrders => 'Orders delivered';

  @override
  String get scoreNotMeasured => 'Not measured';

  @override
  String get scoreBonusPending => 'Being checked';
}
