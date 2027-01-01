import 'package:gebha_driver/core/constants/backend_names.dart';
import 'package:gebha_driver/core/utils/geo_position.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_task.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';

/// How a task is kept on the phone, and what the server gets.
abstract final class ShiftTaskDto {
  static String function(TaskKind kind) => switch (kind) {
    TaskKind.expense => 'addShiftExpense',
    TaskKind.approval => 'requestExpenseApproval',
    TaskKind.deposit => 'requestCashDeposit',
    TaskKind.emergency => 'reportEmergency',
  };

  static Map<String, Object?> toServer(ShiftTask task) => {
    FirestoreFields.requestId: task.requestId,
    FirestoreFields.amount: ?task.amount,
    if (task.note case final note? when note.isNotEmpty)
      FirestoreFields.note: note,
    ...switch (task.kind) {
      TaskKind.deposit => const {},
      TaskKind.approval => {FirestoreFields.type: task.expenseType!.name},
      TaskKind.emergency => {
        FirestoreFields.kind: task.emergency!.name,
        if (task.location case final place?)
          FirestoreFields.location: _place(place),
      },
      TaskKind.expense => {
        FirestoreFields.type: task.expenseType!.name,
        'litres': ?task.litres,
        'odometerKm': ?task.odometerKm,
        'noBeforePhotoReason': ?task.noBeforePhotoReason,
        'approvalId': ?task.approvalId,
        if (task.confirmedJump) 'confirmedJump': true,
        'photos': [
          for (final photo in task.photos)
            {..._photo(photo), ..._proof(photo.proof!)},
        ],
      },
    },
  };

  static Map<String, Object?> _place(GeoPosition place) => {
    'latitude': place.latitude,
    'longitude': place.longitude,
  };

  static Map<String, Object?> _photo(TaskPhoto photo) => {
    'photoId': photo.id,
    FirestoreFields.kind: photo.kind.name,
    'takenAt': photo.takenAt.millisecondsSinceEpoch,
    if (photo.location case final place?)
      FirestoreFields.location: _place(place),
  };

  static Map<String, Object?> _proof(UploadProof proof) => {
    FirestoreFields.path: proof.path,
    'version': proof.version,
    'signature': proof.signature,
  };

  static List<Map<String, Object?>> _photosToPhone(List<TaskPhoto> photos) => [
    for (final photo in photos)
      {
        ..._photo(photo),
        'file': photo.file,
        if (photo.proof case final proof?) 'proof': _proof(proof),
      },
  ];

  static Map<String, Object?> toPhone(ShiftTask task) => {
    FirestoreFields.requestId: task.requestId,
    'shiftId': task.shiftId,
    'task': task.kind.name,
    'amount': task.amount,
    'note': task.note,
    'expenseType': task.expenseType?.name,
    'litres': task.litres,
    'odometerKm': task.odometerKm,
    'noBeforePhotoReason': task.noBeforePhotoReason,
    'approvalId': task.approvalId,
    'confirmedJump': task.confirmedJump,
    'emergency': task.emergency?.name,
    'location': switch (task.location) {
      final place? => _place(place),
      null => null,
    },
    'photos': _photosToPhone(task.photos),
    'refusal': task.refusal?.name,
    'refusalValue': task.refusalValue,
  };

  static ShiftTask fromPhone(Map<String, dynamic> map) => ShiftTask(
    requestId: map[FirestoreFields.requestId] as String,
    shiftId: map['shiftId'] as String,
    kind: TaskKind.values.byName(map['task'] as String),
    amount: map['amount'] as int?,
    note: map['note'] as String?,
    expenseType: ExpenseType.values.asNameMap()[map['expenseType']],
    litres: (map['litres'] as num?)?.toDouble(),
    odometerKm: map['odometerKm'] as int?,
    noBeforePhotoReason: map['noBeforePhotoReason'] as String?,
    approvalId: map['approvalId'] as String?,
    confirmedJump: map['confirmedJump'] as bool,
    emergency: EmergencyKind.values.asNameMap()[map['emergency']],
    location: _placeFrom(map['location']),
    photos: _photosFromPhone(map['photos']),
    refusal: TaskRefusal.values.asNameMap()[map['refusal']],
    refusalValue: map['refusalValue'] as int?,
  );

  static GeoPosition? _placeFrom(Object? place) => switch (place) {
    {'latitude': final num latitude, 'longitude': final num longitude} =>
      GeoPosition(latitude.toDouble(), longitude.toDouble()),
    _ => null,
  };

  static List<TaskPhoto> _photosFromPhone(Object? photos) => [
    for (final photo in (photos! as List).cast<Map<String, dynamic>>())
      TaskPhoto(
        id: photo['photoId'] as String,
        kind: ExpensePhotoKind.values.byName(
          photo[FirestoreFields.kind] as String,
        ),
        file: photo['file'] as String,
        takenAt: DateTime.fromMillisecondsSinceEpoch(photo['takenAt'] as int),
        location: _placeFrom(photo[FirestoreFields.location]),
        proof: switch (photo['proof']) {
          {
            FirestoreFields.path: final String path,
            'version': final int version,
            'signature': final String signature,
          } =>
            UploadProof(path: path, version: version, signature: signature),
          _ => null,
        },
      ),
  ];

  static Map<String, Object?> draftToPhone(ExpenseDraft draft) => {
    'type': draft.type.name,
    'amount': draft.amount,
    'litres': draft.litres,
    'odometer': draft.odometer,
    'note': draft.note,
    'reason': draft.noBeforePhotoReason,
    'photos': _photosToPhone(draft.photos),
  };

  static ExpenseDraft draftFromPhone(
    Map<String, dynamic> map, {
    required String folder,
  }) => ExpenseDraft(
    type: ExpenseType.values.byName(map['type'] as String),
    amount: map['amount'] as String,
    litres: map['litres'] as String,
    odometer: map['odometer'] as String,
    note: map['note'] as String,
    noBeforePhotoReason: map['reason'] as String,
    photos: _photosFromPhone(map['photos']),
    folder: folder,
  );
}
