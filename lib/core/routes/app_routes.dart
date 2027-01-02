import 'package:gebha_driver/core/session/session.dart';

abstract final class AppRoutes {
  static const String splash = '/splash';

  /// The splash without its wait, for after sign-in. It reads the account's
  /// role and opens the right screen.
  static const String opening = '/opening';
  static const String login = '/login';
  static const String password = '/password';
  static const String verifyPhone = '/verify-phone';
  static const String verifyReset = '/verify-reset';
  static const String resetPassword = '/reset-password';
  static const String completeProfile = '/complete-profile';
  static const String terms = '/terms';
  static const String waitingApproval = '/waiting-approval';

  /// The driver's application, or the correction of a rejected one.
  static const String signup = '/signup';
  static const String home = '/home';
  static const String editProfile = '/edit-profile';
  static const String notifications = '/notifications';

  /// Opened with an `AvailableOrder` from the list, or with the order's id from
  /// a notification. The next three open with the order's id.
  static const String availableOrder = '/available-order';
  static const String order = '/order';
  static const String orderBill = '/order-bill';
  static const String confirmDelivery = '/confirm-delivery';

  /// Opened with the order's id.
  static const String chat = '/chat';

  /// The chat with the team, which is about no order.
  static const String supportChat = '/support-chat';

  /// Opened with the errand's id, also from a notification.
  static const String errand = '/errand';
  static const String errandProof = '/errand-proof';
  static const String myOffers = '/my-offers';

  /// The wallet's statement.
  static const String statement = '/statement';

  /// What the driver earned in a period.
  static const String earnings = '/earnings';

  /// Telling about a payment. Opened with the amount to write in the form, in
  /// piasters, or with nothing.
  static const String deposit = '/deposit';

  /// The frozen jobs of the wallet.
  static const String frozen = '/frozen';

  /// Signing in with the code of a shift, for Gebha's own drivers.
  static const String shiftCode = '/shift-code';

  /// The first screen of Gebha's own drivers, and its settings.
  static const String shift = '/shift';
  static const String shiftSettings = '/shift-settings';

  /// The photos of a pickup or a return. Opened with its stage.
  static const String vehicleForm = '/vehicle-form';

  /// The sums of the shift, its expenses and its confirmation.
  static const String shiftMoney = '/shift-money';
  static const String shiftExpense = '/shift-expense';

  /// The monthly statements of one of Gebha's own drivers.
  static const String shiftStatements = '/shift-statements';

  /// Opened with the settlement's entry in the statement.
  static const String settlement = '/settlement';

  /// The first screen of an account.
  static String startOf(AccountAccess access) => switch (access) {
    AccountAccess.signedOut => login,
    AccountAccess.newUser => completeProfile,
    AccountAccess.unknown => opening,
    AccountAccess.notDriver => waitingApproval,
    AccountAccess.driver => home,
    AccountAccess.fleetDriver => shift,
  };
}
