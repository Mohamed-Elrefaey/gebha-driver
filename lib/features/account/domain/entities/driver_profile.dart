class DriverProfile {
  const DriverProfile({
    required this.name,
    required this.phone,
    this.wantsNewOrders = true,
  });

  final String name;

  /// In E.164 format. Empty when Firebase has no number for the user.
  final String phone;

  /// Whether a new order sends the driver a push.
  final bool wantsNewOrders;
}
