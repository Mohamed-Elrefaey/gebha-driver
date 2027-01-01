import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';
import 'package:gebha_driver/features/fleet/domain/entities/vehicle_form.dart';

extension ShiftStageLabels on ShiftStage {
  String title(AppLocalizations l10n) => switch (this) {
    ShiftStage.pickup => l10n.shiftStepPickup,
    ShiftStage.handIn => l10n.shiftStepReturn,
  };

  String start(AppLocalizations l10n) => switch (this) {
    ShiftStage.pickup => l10n.vehiclePhotosPickup,
    ShiftStage.handIn => l10n.vehiclePhotosReturn,
  };

  String confirm(AppLocalizations l10n) => switch (this) {
    ShiftStage.pickup => l10n.vehicleConfirmPickup,
    ShiftStage.handIn => l10n.vehicleConfirmReturn,
  };
}

extension ShiftPhotoKindLabels on ShiftPhotoKind {
  String label(AppLocalizations l10n) => switch (this) {
    ShiftPhotoKind.odometer => l10n.vehiclePhotoOdometer,
    ShiftPhotoKind.fuel => l10n.vehiclePhotoFuel,
    ShiftPhotoKind.front => l10n.vehiclePhotoFront,
    ShiftPhotoKind.back => l10n.vehiclePhotoBack,
    ShiftPhotoKind.left => l10n.vehiclePhotoLeft,
    ShiftPhotoKind.right => l10n.vehiclePhotoRight,
    ShiftPhotoKind.place => l10n.vehiclePhotoPlace,
  };

  String hint(AppLocalizations l10n) => switch (this) {
    ShiftPhotoKind.odometer => l10n.vehiclePhotoOdometerHint,
    ShiftPhotoKind.fuel => l10n.vehiclePhotoFuelHint,
    ShiftPhotoKind.place => l10n.vehiclePhotoPlaceHint,
    _ => l10n.vehiclePhotoSideHint,
  };
}

extension FuelLevelLabels on FuelLevel {
  String label(AppLocalizations l10n) => switch (this) {
    FuelLevel.empty => l10n.fuelEmpty,
    FuelLevel.quarter => l10n.fuelQuarter,
    FuelLevel.half => l10n.fuelHalf,
    FuelLevel.threeQuarters => l10n.fuelThreeQuarters,
    FuelLevel.full => l10n.fuelFull,
  };
}

extension VehicleFormPageLabels on VehicleFormPage {
  String title(AppLocalizations l10n) => switch (this) {
    VehicleFormPage.place => l10n.vehiclePlace,
    VehicleFormPage.odometer => l10n.vehicleOdometer,
    VehicleFormPage.fuel => l10n.vehicleFuel,
    VehicleFormPage.sides => l10n.vehicleSides,
    VehicleFormPage.review => l10n.vehicleReview,
  };
}

/// What [page] still needs, or null when it is done.
String? vehicleFormProblem(
  AppLocalizations l10n,
  VehicleForm form,
  VehicleFormPage page,
) {
  if (form.missingPhotoOf(page) case final kind?) {
    return l10n.photoNeededFirst(kind.label(l10n));
  }
  if (form.isDone(page)) return null;
  return page == VehicleFormPage.fuel
      ? l10n.vehicleFuelNeeded
      : l10n.vehicleOdometerNeeded;
}

/// Why the server did not take [work], or null when it did not refuse it.
String? refusalMessage(AppLocalizations l10n, ShiftWork work) {
  final km = work.lastKm;
  return switch (work.refusal) {
    null => null,
    WorkRefusal.odometerLow when km != null => l10n.errorOdometerLow(
      formatOdometer(km),
    ),
    WorkRefusal.odometerJump when km != null => l10n.errorOdometerJump(
      formatOdometer(km),
    ),
    WorkRefusal.odometerLow ||
    WorkRefusal.odometerJump => l10n.errorOdometerWrong,
    WorkRefusal.photoMissing => switch (work.missing) {
      final kind? => l10n.photoNeededFirst(kind.label(l10n)),
      null => l10n.errorShiftPhotoMissing,
    },
    WorkRefusal.shiftChanged => l10n.errorShiftChanged,
    WorkRefusal.invalid => l10n.errorInvalidInput,
  };
}
