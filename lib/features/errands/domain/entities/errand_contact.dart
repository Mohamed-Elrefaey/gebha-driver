import 'package:gebha_driver/core/utils/geo_position.dart';

/// `errands/{id}/private/contact`, readable only after the payment.
class ErrandContact {
  const ErrandContact({
    required this.name,
    required this.phone,
    required this.address,
    this.position,
  });

  final String name;

  /// Stored as `00201XXXXXXXXX`.
  final String phone;
  final String address;
  final GeoPosition? position;

  /// As people dial it in Egypt, such as `01001234567`.
  String get localPhone =>
      phone.startsWith('0020') ? '0${phone.substring(4)}' : phone;
}
