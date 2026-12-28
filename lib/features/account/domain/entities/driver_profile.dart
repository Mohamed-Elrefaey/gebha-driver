class DriverProfile {
  const DriverProfile({required this.name, required this.phone});

  final String name;

  /// In E.164 format. Empty when Firebase has no number for the user.
  final String phone;
}
