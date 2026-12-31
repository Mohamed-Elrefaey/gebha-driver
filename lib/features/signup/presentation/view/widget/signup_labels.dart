import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/features/signup/domain/entities/driver_application.dart';
import 'package:gebha_driver/features/signup/domain/entities/signup_view.dart';
import 'package:material_ui/material_ui.dart';

extension VehicleLabels on DriverVehicle {
  String label(AppLocalizations l10n) => switch (this) {
    DriverVehicle.motorcycle => l10n.vehicleMotorcycle,
    DriverVehicle.electricMotorcycle => l10n.vehicleElectricMotorcycle,
    DriverVehicle.car => l10n.vehicleCar,
    DriverVehicle.bicycle => l10n.vehicleBicycle,
    DriverVehicle.scooter => l10n.vehicleScooter,
    DriverVehicle.onFoot => l10n.vehicleOnFoot,
  };

  /// With the article, after a noun.
  String definite(AppLocalizations l10n) => switch (this) {
    DriverVehicle.motorcycle ||
    DriverVehicle.electricMotorcycle => l10n.theMotorcycle,
    DriverVehicle.car => l10n.theCar,
    DriverVehicle.bicycle => l10n.theBicycle,
    DriverVehicle.scooter || DriverVehicle.onFoot => l10n.theDelivery,
  };

  String needs(AppLocalizations l10n) => switch (this) {
    DriverVehicle.motorcycle => l10n.motorcycleNeeds,
    DriverVehicle.electricMotorcycle => l10n.electricMotorcycleNeeds,
    DriverVehicle.car => l10n.carNeeds,
    DriverVehicle.bicycle => l10n.bicycleNeeds,
    DriverVehicle.scooter || DriverVehicle.onFoot => l10n.nothingMoreNeeded,
  };

  IconData get icon => switch (this) {
    DriverVehicle.motorcycle => Icons.two_wheeler,
    DriverVehicle.electricMotorcycle => Icons.electric_moped,
    DriverVehicle.car => Icons.directions_car_outlined,
    DriverVehicle.bicycle => Icons.pedal_bike,
    DriverVehicle.scooter => Icons.electric_scooter,
    DriverVehicle.onFoot => Icons.directions_walk,
  };
}

extension DocumentLabels on DriverDocument {
  String labelFor(AppLocalizations l10n, DriverVehicle? vehicle) =>
      switch (this) {
        DriverDocument.idFront => l10n.documentIdFront,
        DriverDocument.idBack => l10n.documentIdBack,
        DriverDocument.selfie => l10n.documentSelfie,
        DriverDocument.license => l10n.documentLicense,
        DriverDocument.vehiclePhoto => l10n.photoOfVehicle(
          (vehicle ?? .motorcycle).definite(l10n),
        ),
      };

  /// What must show in the photo.
  String hintFor(AppLocalizations l10n, DriverVehicle? vehicle) =>
      switch (this) {
        DriverDocument.idFront => l10n.idFrontHint,
        DriverDocument.idBack => l10n.idBackHint,
        DriverDocument.selfie => l10n.selfieHint,
        DriverDocument.license => l10n.licenseHint,
        DriverDocument.vehiclePhoto =>
          vehicle?.needsPlate ?? false ? l10n.plateHint : l10n.bicycleHint,
      };

  IconData get icon => switch (this) {
    DriverDocument.idFront || DriverDocument.idBack => Icons.badge_outlined,
    DriverDocument.selfie => Icons.person_outline,
    DriverDocument.license => Icons.credit_card,
    DriverDocument.vehiclePhoto => Icons.photo_camera_outlined,
  };
}

extension SignupViewLabels on SignupView {
  String title(AppLocalizations l10n) => switch (step) {
    SignupStep.details => l10n.signupTitle,
    SignupStep.idFront || SignupStep.idBack => l10n.signupIdTitle,
    SignupStep.selfie => l10n.signupSelfieTitle,
    SignupStep.vehicle => l10n.signupVehicleTitle,
    SignupStep.vehicleDocs => l10n.vehicleDocuments(
      (application.vehicle ?? .onFoot).definite(l10n),
    ),
    SignupStep.review => l10n.signupReviewTitle,
  };

  /// The number of the open step and how many there are, without the review.
  /// Both sides of the ID card are one step, unless they are being corrected.
  (int, int) get progress {
    if (application.isRejected) {
      final count = steps.length - 1;
      // A step that only the review opens comes after the photos.
      return (steps.contains(step) ? steps.indexOf(step) + 1 : count, count);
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

  String progressLabel(AppLocalizations l10n) {
    if (step == SignupStep.review) return l10n.signupLastStep;
    if (!steps.contains(step)) return l10n.signupCorrection;
    final (number, count) = progress;
    return switch (step) {
      SignupStep.idFront => l10n.signupStepOfSide(
        number,
        count,
        l10n.signupSideFront,
      ),
      SignupStep.idBack => l10n.signupStepOfSide(
        number,
        count,
        l10n.signupSideBack,
      ),
      _ => l10n.signupStep(number, count),
    };
  }
}
