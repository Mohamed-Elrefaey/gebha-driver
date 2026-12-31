class DriverProfile {
  const DriverProfile({
    required this.name,
    required this.phone,
    this.wantsNewOrders = true,
    this.photo,
  });

  final String name;

  /// In E.164 format. Empty when Firebase has no number for the user.
  final String phone;

  /// Whether a new order sends the driver a push.
  final bool wantsNewOrders;

  /// The path of their photo in Storage.
  final String? photo;
}
