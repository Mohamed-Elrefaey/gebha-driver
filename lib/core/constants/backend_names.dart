/// The names the server, the rules and the apps agree on. Changing a value here
/// breaks the data that is already stored.
library;

abstract final class FirestoreCollections {
  static const String registeredPhones = 'registered_phones';
  static const String closedDebts = 'closedDebts';
  static const String complaints = 'complaints';
  static const String users = 'users';
  static const String devices = 'devices';
  static const String drivers = 'drivers';
  static const String availableOrders = 'availableOrders';
  static const String orders = 'orders';
  static const String items = 'items';
  static const String messages = 'messages';
  static const String errands = 'errands';
  static const String offers = 'offers';
  static const String private = 'private';
  static const String notifications = 'notifications';
  static const String wallets = 'wallets';
  static const String ledger = 'ledger';
  static const String ledgerStates = 'ledgerStates';
  static const String walletRequests = 'walletRequests';
  static const String presence = 'presence';
  static const String shifts = 'shifts';
  static const String fleetDrivers = 'fleetDrivers';
  static const String fleetExpenses = 'fleetExpenses';
  static const String expenseApprovals = 'expenseApprovals';
  static const String cashDeposits = 'cashDeposits';
  static const String shiftSettlements = 'shiftSettlements';
  static const String payrollEntries = 'payrollEntries';
}

/// Paths and ids of documents that always have the same place.
abstract final class FirestorePaths {
  static const String trialSettings = 'appConfig/trial';
  static const String fleetConfig = 'appConfig/fleet';
  static const String walletSettings = 'settings/wallet';

  /// In `errands/{id}/private`.
  static const String contactDocument = 'contact';

  static String driverPosition(String orderId) =>
      'orders/$orderId/tracking/driver';
}

abstract final class FirestoreFields {
  static const String companyId = 'companyId';
  static const String shiftId = 'shiftId';

  /// The one company of `fleet.ts` in the gebha repo.
  static const String gebhaCompany = 'gebha';

  static const String address = 'address';
  static const String amount = 'amount';
  static const String app = 'app';
  static const String area = 'area';
  static const String balance = 'balance';
  static const String billObjection = 'billObjection';
  static const String billPhoto = 'billPhoto';
  static const String billStatus = 'billStatus';
  static const String body = 'body';
  static const String budget = 'budget';
  static const String cash = 'cash';
  static const String closeReason = 'closeReason';
  static const String cloudinaryCloud = 'cloudinaryCloud';
  static const String cloudinaryPreset = 'cloudinaryPreset';
  static const String commission = 'commission';
  static const String complaintId = 'complaintId';
  static const String costMode = 'costMode';
  static const String createdAt = 'createdAt';
  static const String customerName = 'customerName';
  static const String customerPhone = 'customerPhone';
  static const String debtLimit = 'debtLimit';
  static const String deliveryAddress = 'deliveryAddress';
  static const String deliveryFee = 'deliveryFee';
  static const String description = 'description';
  static const String discount = 'discount';
  static const String distanceMeters = 'distanceMeters';
  static const String documents = 'documents';
  static const String driverId = 'driverId';
  static const String earned = 'earned';
  static const String enabled = 'enabled';
  static const String errandId = 'errandId';
  static const String expiresAt = 'expiresAt';
  static const String serviceAt = 'serviceAt';
  static const String frozen = 'frozen';
  static const String frozenAt = 'frozenAt';
  static const String functionsUrl = 'functionsUrl';
  static const String heading = 'heading';
  static const String id = 'id';
  static const String itemChange = 'itemChange';
  static const String itemCount = 'itemCount';
  static const String itemsTotal = 'itemsTotal';
  static const String needsBill = 'needsBill';
  static const String kind = 'kind';
  static const String language = 'language';
  static const String notificationPreferences = 'notificationPreferences';
  static const String newOrders = 'newOrders';
  static const String location = 'location';
  static const String name = 'name';
  static const String note = 'note';
  static const String notificationId = 'notificationId';
  static const String number = 'number';
  static const String oldName = 'oldName';
  static const String orderId = 'orderId';
  static const String orderNumber = 'orderNumber';
  static const String editedAt = 'editedAt';
  static const String outstandingFee = 'outstandingFee';
  static const String path = 'path';
  static const String payTo = 'payTo';
  static const String payment = 'payment';
  static const String paymentDueAt = 'paymentDueAt';
  static const String paymentReference = 'paymentReference';
  static const String phone = 'phone';
  static const String photo = 'photo';
  static const String pickupAddress = 'pickupAddress';
  static const String pickupLocation = 'pickupLocation';
  static const String deliveryLocation = 'deliveryLocation';
  static const String pickupPhoto = 'pickupPhoto';
  static const String place = 'place';
  static const String plateNumber = 'plateNumber';
  static const String platform = 'platform';
  static const String price = 'price';
  static const String proofNote = 'proofNote';
  static const String quantity = 'quantity';
  static const String readAt = 'readAt';
  static const String reason = 'reason';
  static const String recipientName = 'recipientName';
  static const String recipientPhone = 'recipientPhone';
  static const String registeredAt = 'registeredAt';
  static const String rejection = 'rejection';
  static const String requestId = 'requestId';
  static const String reviewNote = 'reviewNote';
  static const String reviewedAt = 'reviewedAt';
  static const String revision = 'revision';
  static const String seenAt = 'seenAt';
  static const String senderId = 'senderId';
  static const String serviceFee = 'serviceFee';
  static const String settlementId = 'settlementId';
  static const String shops = 'shops';
  static const String status = 'status';
  static const String step = 'step';
  static const String storeName = 'storeName';
  static const String storeOrderNumber = 'storeOrderNumber';
  static const String submittedAt = 'submittedAt';
  static const String termsAcceptedAt = 'termsAcceptedAt';
  static const String text = 'text';
  static const String title = 'title';
  static const String total = 'total';
  static const String type = 'type';
  static const String updatedAt = 'updatedAt';
  static const String uploadedAt = 'uploadedAt';
  static const String userId = 'userId';
  static const String vehicle = 'vehicle';
  static const String walletId = 'walletId';
  static const String weekStart = 'weekStart';
}

/// Where the photos are kept. The rules check these paths.
abstract final class StoragePaths {
  static String profilePhoto(String userId, {required String name}) =>
      'users/$userId/photo/$name.jpg';

  static String driverDocument(
    String userId, {
    required String document,
    required String name,
  }) => 'drivers/$userId/$document/$name.jpg';

  static String orderPhoto(
    String orderId, {
    required String kind,
    required String name,
  }) => 'orders/$orderId/$kind/$name.jpg';

  static String errandProof(String errandId, {required String name}) =>
      'errands/$errandId/proof/$name.jpg';

  static String walletRequest(String userId, {required String name}) =>
      'walletRequests/$userId/$name.jpg';
}
