import 'package:gebha_driver/features/signup/domain/entities/driver_application.dart';
import 'package:gebha_driver/features/signup/domain/entities/signup_view.dart';
import 'package:material_ui/material_ui.dart';

extension VehicleLabels on DriverVehicle {
  String get label => switch (this) {
    DriverVehicle.motorcycle => 'موتوسيكل',
    DriverVehicle.car => 'عربية',
    DriverVehicle.bicycle => 'عجلة',
    DriverVehicle.onFoot => 'سكوتر أو مشي',
  };

  /// With the article, after a noun.
  String get definite => switch (this) {
    DriverVehicle.motorcycle => 'الموتوسيكل',
    DriverVehicle.car => 'العربية',
    DriverVehicle.bicycle => 'العجلة',
    DriverVehicle.onFoot => 'التوصيل',
  };

  String get needs => switch (this) {
    DriverVehicle.motorcycle => 'رخصة + صورة الموتوسيكل ورقم اللوحة',
    DriverVehicle.car => 'رخصة + صورة العربية ورقم اللوحة',
    DriverVehicle.bicycle => 'صورة العجلة بس',
    DriverVehicle.onFoot => 'مفيش مستندات زيادة',
  };

  IconData get icon => switch (this) {
    DriverVehicle.motorcycle => Icons.two_wheeler,
    DriverVehicle.car => Icons.directions_car_outlined,
    DriverVehicle.bicycle => Icons.pedal_bike,
    DriverVehicle.onFoot => Icons.directions_walk,
  };
}

extension DocumentLabels on DriverDocument {
  String labelFor(DriverVehicle? vehicle) => switch (this) {
    DriverDocument.idFront => 'وش البطاقة',
    DriverDocument.idBack => 'ضهر البطاقة',
    DriverDocument.selfie => 'صورة شخصية',
    DriverDocument.license => 'الرخصة',
    DriverDocument.vehiclePhoto => 'صورة ${(vehicle ?? .motorcycle).definite}',
  };

  /// What must show in the photo.
  String hintFor(DriverVehicle? vehicle) => switch (this) {
    DriverDocument.idFront => 'الاسم والرقم لازم يبانوا',
    DriverDocument.idBack => 'الضهر لازم يبان كامل',
    DriverDocument.selfie => 'من غير نظارة شمس أو كاب',
    DriverDocument.license => 'صورة الرخصة سارية',
    DriverDocument.vehiclePhoto =>
      vehicle?.needsPlate ?? false
          ? 'رقم اللوحة لازم يبان واضح'
          : 'العجلة كلها باينة',
  };

  IconData get icon => switch (this) {
    DriverDocument.idFront || DriverDocument.idBack => Icons.badge_outlined,
    DriverDocument.selfie => Icons.person_outline,
    DriverDocument.license => Icons.credit_card,
    DriverDocument.vehiclePhoto => Icons.photo_camera_outlined,
  };
}

extension SignupViewLabels on SignupView {
  String get title => switch (step) {
    SignupStep.details => 'تسجيل السواق',
    SignupStep.idFront || SignupStep.idBack => 'صورة البطاقة',
    SignupStep.selfie => 'صورة ليك',
    SignupStep.vehicle => 'بتوصّل بإيه؟',
    SignupStep.vehicleDocs =>
      'مستندات ${(application.vehicle ?? .onFoot).definite}',
    SignupStep.review => 'مراجعة وإرسال',
  };

  /// The number of the open step and how many there are, without the review.
  /// Both sides of the ID card are one step, unless they are being corrected.
  (int, int) get progress {
    if (application.isRejected) {
      final count = steps.length - 1;
      return (steps.indexOf(step) + 1, count);
    }
    final number = switch (step) {
      SignupStep.details => 1,
      SignupStep.idFront || SignupStep.idBack => 2,
      SignupStep.selfie => 3,
      SignupStep.vehicle => 4,
      SignupStep.vehicleDocs => 5,
      SignupStep.review => 6,
    };
    return (number, 5);
  }

  String get progressLabel {
    if (step == SignupStep.review) return 'آخر خطوة';
    final (number, count) = progress;
    final part = switch (step) {
      SignupStep.idFront => ' · الوش',
      SignupStep.idBack => ' · الضهر',
      _ => '',
    };
    return 'خطوة $number من $count$part';
  }
}
