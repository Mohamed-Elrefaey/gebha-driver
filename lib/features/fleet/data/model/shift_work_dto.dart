import 'package:gebha_driver/core/constants/backend_names.dart';
import 'package:gebha_driver/core/utils/geo_position.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';
import 'package:gebha_driver/features/fleet/domain/entities/vehicle_form.dart';

/// How work is kept on the phone, and what the server gets.
abstract final class ShiftWorkDto {
  static Map<String, Object?> toServer(ShiftWork work) => {
    FirestoreFields.requestId: work.requestId,
    'odometerKm': work.odometerKm,
    'fuel': work.fuel.name,
    'takenAt': work.takenAt.millisecondsSinceEpoch,
    if (work.confirmedJump) 'confirmedJump': true,
    'photos': [
      for (final photo in work.photos)
        {..._photo(photo), ..._proof(photo.proof!)},
    ],
  };

  static Map<String, Object?> _photo(ShiftPhoto photo) => {
    'photoId': photo.id,
    FirestoreFields.kind: photo.kind.name,
    'takenAt': photo.takenAt.millisecondsSinceEpoch,
    if (photo.location case final place?)
      FirestoreFields.location: {
        'latitude': place.latitude,
        'longitude': place.longitude,
      },
  };

  static Map<String, Object?> _proof(UploadProof proof) => {
    FirestoreFields.path: proof.path,
    'version': proof.version,
    'signature': proof.signature,
  };

  static Map<String, Object?> toPhone(ShiftWork work) => {
    FirestoreFields.requestId: work.requestId,
    'shiftId': work.shiftId,
    'stage': work.stage.name,
    'odometerKm': work.odometerKm,
    'fuel': work.fuel.name,
    'takenAt': work.takenAt.millisecondsSinceEpoch,
    'confirmedJump': work.confirmedJump,
    'refusal': work.refusal?.name,
    'lastKm': work.lastKm,
    'missing': work.missing?.name,
    'photos': _photosToPhone(work.photos),
  };

  static List<Map<String, Object?>> _photosToPhone(List<ShiftPhoto> photos) => [
    for (final photo in photos)
      {
        ..._photo(photo),
        'file': photo.file,
        if (photo.proof case final proof?) 'proof': _proof(proof),
      },
  ];

  static Map<String, Object?> formToPhone(VehicleForm form) => {
    'odometerKm': form.odometerKm,
    'fuel': form.fuel?.name,
    'photos': _photosToPhone(form.photos),
  };

  static VehicleForm formFromPhone(
    Map<String, dynamic> map, {
    required String shiftId,
    required ShiftStage stage,
    required String folder,
  }) => VehicleForm(
    shiftId: shiftId,
    stage: stage,
    folder: folder,
    odometerKm: map['odometerKm'] as int?,
    fuel: FuelLevel.values.asNameMap()[map['fuel']],
    photos: _photosFromPhone(map['photos']),
  );

  static List<ShiftPhoto> _photosFromPhone(Object? photos) => [
    for (final photo in photos! as List)
      _photoFromPhone(photo as Map<String, dynamic>),
  ];

  static ShiftWork fromPhone(Map<String, dynamic> map) => ShiftWork(
    requestId: map[FirestoreFields.requestId] as String,
    shiftId: map['shiftId'] as String,
    stage: ShiftStage.values.byName(map['stage'] as String),
    odometerKm: map['odometerKm'] as int,
    fuel: FuelLevel.values.byName(map['fuel'] as String),
    takenAt: _time(map['takenAt']),
    confirmedJump: map['confirmedJump'] as bool,
    refusal: switch (map['refusal']) {
      final String name => WorkRefusal.values.byName(name),
      _ => null,
    },
    lastKm: map['lastKm'] as int?,
    missing: kindOf(map['missing']),
    photos: _photosFromPhone(map['photos']),
  );

  /// Null for a name that is missing or not known.
  static ShiftPhotoKind? kindOf(Object? name) =>
      ShiftPhotoKind.values.asNameMap()[name];

  static ShiftPhoto _photoFromPhone(Map<String, dynamic> map) => ShiftPhoto(
    id: map['photoId'] as String,
    kind: ShiftPhotoKind.values.byName(map[FirestoreFields.kind] as String),
    file: map['file'] as String,
    takenAt: _time(map['takenAt']),
    location: switch (map[FirestoreFields.location]) {
      {'latitude': final num latitude, 'longitude': final num longitude} =>
        GeoPosition(latitude.toDouble(), longitude.toDouble()),
      _ => null,
    },
    proof: switch (map['proof']) {
      {
        FirestoreFields.path: final String path,
        'version': final int version,
        'signature': final String signature,
      } =>
        UploadProof(path: path, version: version, signature: signature),
      _ => null,
    },
  );

  static DateTime _time(Object? milliseconds) =>
      DateTime.fromMillisecondsSinceEpoch(milliseconds! as int);
}
