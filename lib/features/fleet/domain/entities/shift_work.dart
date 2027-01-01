import 'package:gebha_driver/core/utils/geo_position.dart';

/// What the driver confirms with photos.
enum ShiftStage { pickup, handIn }

/// The names are the values that the server takes.
enum FuelLevel { empty, quarter, half, threeQuarters, full }

/// The names are the values that the server takes. [place] is only for handing in.
enum ShiftPhotoKind { odometer, fuel, front, back, left, right, place }

/// What the server needs to know that a photo was really uploaded.
class UploadProof {
  const UploadProof({
    required this.path,
    required this.version,
    required this.signature,
  });

  final String path;
  final int version;
  final String signature;
}

class ShiftPhoto {
  const ShiftPhoto({
    required this.id,
    required this.kind,
    required this.file,
    required this.takenAt,
    this.location,
    this.proof,
  });

  /// Made once, so uploading again never makes a second photo.
  final String id;
  final ShiftPhotoKind kind;

  /// Where the camera left it, and then its name in the app's own folder. The
  /// path of that folder can change with an update.
  final String file;
  final DateTime takenAt;
  final GeoPosition? location;

  /// Null until it is uploaded.
  final UploadProof? proof;

  ShiftPhoto copyWith({String? file, UploadProof? proof}) => ShiftPhoto(
    id: id,
    kind: kind,
    file: file ?? this.file,
    takenAt: takenAt,
    location: location,
    proof: proof ?? this.proof,
  );
}

/// Why the server will not take a [ShiftWork] as it is. Trying again does not
/// help: the driver must correct it.
enum WorkRefusal {
  odometerLow,

  /// Far from the last reading. Right only if the driver confirms it.
  odometerJump,
  photoMissing,

  /// The shift moved on without it.
  shiftChanged,
  invalid,
}

/// A pickup or a return of the vehicle, kept on the phone until the server has it.
class ShiftWork {
  const ShiftWork({
    required this.requestId,
    required this.shiftId,
    required this.stage,
    required this.odometerKm,
    required this.fuel,
    required this.takenAt,
    required this.photos,
    this.confirmedJump = false,
    this.refusal,
    this.lastKm,
  });

  /// The same with every try, so that the server does it once.
  final String requestId;

  /// It is never sent for another shift.
  final String shiftId;
  final ShiftStage stage;
  final int odometerKm;
  final FuelLevel fuel;
  final DateTime takenAt;
  final List<ShiftPhoto> photos;
  final bool confirmedJump;

  /// Null while it can still be sent.
  final WorkRefusal? refusal;

  /// The reading that the server compared with, when it refused this one.
  final int? lastKm;

  ShiftWork copyWith({List<ShiftPhoto>? photos}) => ShiftWork(
    requestId: requestId,
    shiftId: shiftId,
    stage: stage,
    odometerKm: odometerKm,
    fuel: fuel,
    takenAt: takenAt,
    photos: photos ?? this.photos,
    confirmedJump: confirmedJump,
    refusal: refusal,
    lastKm: lastKm,
  );

  ShiftWork refused(WorkRefusal refusal, {int? lastKm}) => ShiftWork(
    requestId: requestId,
    shiftId: shiftId,
    stage: stage,
    odometerKm: odometerKm,
    fuel: fuel,
    takenAt: takenAt,
    photos: photos,
    confirmedJump: confirmedJump,
    refusal: refusal,
    lastKm: lastKm,
  );

  /// After a refusal, with what the driver corrected. Other values need another
  /// [requestId]. The photos that were uploaded stay so.
  ShiftWork corrected({
    required String requestId,
    required int odometerKm,
    required bool confirmedJump,
  }) => ShiftWork(
    requestId: requestId,
    shiftId: shiftId,
    stage: stage,
    odometerKm: odometerKm,
    fuel: fuel,
    takenAt: takenAt,
    photos: photos,
    confirmedJump: confirmedJump,
  );
}
