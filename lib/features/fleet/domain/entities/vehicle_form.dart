import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';

/// The pages of the form, each with its photos. [review] is always the last.
enum VehicleFormPage {
  place([ShiftPhotoKind.place]),
  odometer([ShiftPhotoKind.odometer]),
  fuel([ShiftPhotoKind.fuel]),
  sides([
    ShiftPhotoKind.front,
    ShiftPhotoKind.back,
    ShiftPhotoKind.left,
    ShiftPhotoKind.right,
  ]),
  review([]);

  const VehicleFormPage(this.photos);

  final List<ShiftPhotoKind> photos;

  static VehicleFormPage of(ShiftPhotoKind kind) =>
      values.firstWhere((page) => page.photos.contains(kind));
}

/// What the driver photographed and read so far. Kept on the phone from the first
/// photo, so closing the app loses nothing.
class VehicleForm {
  const VehicleForm({
    required this.shiftId,
    required this.stage,
    required this.folder,
    this.odometerKm,
    this.fuel,
    this.photos = const [],
  });

  final String shiftId;
  final ShiftStage stage;

  /// Where the photos are on the phone now.
  final String folder;
  final int? odometerKm;
  final FuelLevel? fuel;

  /// One of each kind at most.
  final List<ShiftPhoto> photos;

  /// A vehicle is parked before it is handed in.
  List<VehicleFormPage> get pages => switch (stage) {
    ShiftStage.pickup => const [
      VehicleFormPage.odometer,
      VehicleFormPage.fuel,
      VehicleFormPage.sides,
      VehicleFormPage.review,
    ],
    ShiftStage.handIn => const [
      VehicleFormPage.place,
      VehicleFormPage.sides,
      VehicleFormPage.odometer,
      VehicleFormPage.fuel,
      VehicleFormPage.review,
    ],
  };

  ShiftPhoto? photoOf(ShiftPhotoKind kind) {
    for (final photo in photos) {
      if (photo.kind == kind) return photo;
    }
    return null;
  }

  /// Null when nothing of [page] is missing.
  ShiftPhotoKind? missingPhotoOf(VehicleFormPage page) {
    for (final kind in page.photos) {
      if (photoOf(kind) == null) return kind;
    }
    return null;
  }

  bool isDone(VehicleFormPage page) =>
      missingPhotoOf(page) == null &&
      (page != VehicleFormPage.odometer || odometerKm != null) &&
      (page != VehicleFormPage.fuel || fuel != null);

  /// The first page that needs something, and the review when none does.
  VehicleFormPage get firstOpenPage =>
      pages.firstWhere((page) => !isDone(page), orElse: () => pages.last);

  VehicleForm withOdometer(int? km) => _copy(odometerKm: km);

  VehicleForm withFuel(FuelLevel fuel) =>
      _copy(odometerKm: odometerKm, fuel: fuel);

  /// In place of the one of the same kind.
  VehicleForm withPhoto(ShiftPhoto photo) => _copy(
    odometerKm: odometerKm,
    photos: [
      for (final other in photos)
        if (other.kind != photo.kind) other,
      photo,
    ],
  );

  VehicleForm _copy({
    required int? odometerKm,
    FuelLevel? fuel,
    List<ShiftPhoto>? photos,
  }) => VehicleForm(
    shiftId: shiftId,
    stage: stage,
    folder: folder,
    odometerKm: odometerKm,
    fuel: fuel ?? this.fuel,
    photos: photos ?? this.photos,
  );
}

extension RefusedPage on ShiftWork {
  /// Whether the server refused it for something on [page].
  bool concerns(VehicleFormPage page) => switch (refusal) {
    WorkRefusal.odometerLow ||
    WorkRefusal.odometerJump => page == VehicleFormPage.odometer,
    WorkRefusal.photoMissing => page.photos.contains(missing),
    WorkRefusal.shiftChanged || WorkRefusal.invalid || null => false,
  };
}

/// The form as the screen shows it.
class VehicleFormView {
  const VehicleFormView({
    required this.form,
    required this.page,
    this.refused,
    this.photoError,
  });

  final VehicleForm form;
  final VehicleFormPage page;

  /// What the server did not take, if the form is a correction of it.
  final ShiftWork? refused;

  /// Why a photo was not taken.
  final (ShiftPhotoKind, String)? photoError;

  /// The server asked about this very reading, and the driver says it is right.
  bool get confirmsJump =>
      refused?.refusal == WorkRefusal.odometerJump &&
      refused?.odometerKm == form.odometerKm;

  VehicleFormView copyWith({
    VehicleForm? form,
    VehicleFormPage? page,
    (ShiftPhotoKind, String)? photoError,
  }) => VehicleFormView(
    form: form ?? this.form,
    page: page ?? this.page,
    refused: refused,
    photoError: photoError,
  );
}
