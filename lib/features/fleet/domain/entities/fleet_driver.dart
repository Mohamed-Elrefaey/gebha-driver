/// What the management saved about the driver.
class FleetDriver {
  const FleetDriver({required this.phone, this.licenseExpiry});

  /// As it is saved, such as `00201001234567`.
  final String phone;
  final DateTime? licenseExpiry;
}
