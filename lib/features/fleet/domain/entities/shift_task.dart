import 'package:gebha_driver/core/utils/geo_position.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';

/// What a driver tells the server during a shift. It is kept on the phone until
/// the server has it.
enum TaskKind { expense, approval, deposit, emergency }

/// The names are the values that the server takes.
enum ExpenseType {
  fuel,
  maintenance,
  tyres,
  wash,
  other;

  List<ExpensePhotoKind> get photos => this == fuel
      ? const [
          ExpensePhotoKind.before,
          ExpensePhotoKind.pump,
          ExpensePhotoKind.after,
        ]
      : const [ExpensePhotoKind.receipt];
}

/// The names are the values that the server takes.
enum ExpensePhotoKind { before, pump, after, receipt }

/// The names are the values that the server takes.
enum EmergencyKind { accident, breakdown, theft }

class TaskPhoto {
  const TaskPhoto({
    required this.id,
    required this.kind,
    required this.file,
    required this.takenAt,
    this.location,
    this.proof,
  });

  /// Made once, so uploading again never makes a second photo.
  final String id;
  final ExpensePhotoKind kind;

  /// Its name in the app's own folder.
  final String file;
  final DateTime takenAt;
  final GeoPosition? location;

  /// Null until it is uploaded.
  final UploadProof? proof;

  TaskPhoto copyWith({GeoPosition? location, UploadProof? proof}) => TaskPhoto(
    id: id,
    kind: kind,
    file: file,
    takenAt: takenAt,
    location: location ?? this.location,
    proof: proof ?? this.proof,
  );
}

/// Why the server will not take a [ShiftTask] as it is.
enum TaskRefusal {
  approvalNeeded,
  odometerLow,

  /// Far from the last reading. Right only if the driver confirms it.
  odometerJump,
  photoMissing,
  shiftChanged,
  invalid,
}

class ShiftTask {
  const ShiftTask({
    required this.kind,
    this.requestId = '',
    this.shiftId = '',
    this.amount,
    this.note,
    this.expenseType,
    this.litres,
    this.odometerKm,
    this.noBeforePhotoReason,
    this.approvalId,
    this.confirmedJump = false,
    this.emergency,
    this.location,
    this.photos = const [],
    this.refusal,
    this.refusalValue,
  });

  final TaskKind kind;

  /// The same with every try, so that the server does it once.
  final String requestId;

  /// It is never sent for another shift.
  final String shiftId;
  final int? amount;
  final String? note;
  final ExpenseType? expenseType;
  final double? litres;
  final int? odometerKm;
  final String? noBeforePhotoReason;
  final String? approvalId;
  final bool confirmedJump;
  final EmergencyKind? emergency;
  final GeoPosition? location;
  final List<TaskPhoto> photos;

  /// Null while it can still be sent.
  final TaskRefusal? refusal;

  /// The amount above which an approval is needed, or the reading that the
  /// server compared with.
  final int? refusalValue;

  ShiftTask copyWith({
    String? requestId,
    String? shiftId,
    bool? confirmedJump,
    List<TaskPhoto>? photos,
    TaskRefusal? refusal,
    int? refusalValue,
    bool isCorrected = false,
  }) => ShiftTask(
    kind: kind,
    requestId: requestId ?? this.requestId,
    shiftId: shiftId ?? this.shiftId,
    amount: amount,
    note: note,
    expenseType: expenseType,
    litres: litres,
    odometerKm: odometerKm,
    noBeforePhotoReason: noBeforePhotoReason,
    approvalId: approvalId,
    confirmedJump: confirmedJump ?? this.confirmedJump,
    emergency: emergency,
    location: location,
    photos: photos ?? this.photos,
    refusal: isCorrected ? null : refusal ?? this.refusal,
    refusalValue: isCorrected ? null : refusalValue ?? this.refusalValue,
  );
}

/// The work on the phone, and how far it got.
class TaskQueue {
  const TaskQueue({
    this.tasks = const [],
    this.problem,
    this.isSending = false,
  });

  /// The oldest first.
  final List<ShiftTask> tasks;

  /// Why the last try stopped, for example without a network.
  final String? problem;
  final bool isSending;

  bool has(TaskKind kind) => tasks.any((task) => task.kind == kind);
}

/// An expense that the driver is still filling in.
class ExpenseDraft {
  const ExpenseDraft({
    this.type = ExpenseType.fuel,
    this.amount = '',
    this.litres = '',
    this.odometer = '',
    this.note = '',
    this.noBeforePhotoReason = '',
    this.photos = const [],
    this.folder = '',
  });

  final ExpenseType type;

  /// As the driver typed them.
  final String amount;
  final String litres;
  final String odometer;
  final String note;
  final String noBeforePhotoReason;
  final List<TaskPhoto> photos;

  /// Where the photos are on the phone.
  final String folder;

  TaskPhoto? photoOf(ExpensePhotoKind kind) =>
      photos.where((photo) => photo.kind == kind).firstOrNull;

  ExpenseDraft copyWith({
    ExpenseType? type,
    String? amount,
    String? litres,
    String? odometer,
    String? note,
    String? noBeforePhotoReason,
    List<TaskPhoto>? photos,
    String? folder,
  }) => ExpenseDraft(
    type: type ?? this.type,
    amount: amount ?? this.amount,
    litres: litres ?? this.litres,
    odometer: odometer ?? this.odometer,
    note: note ?? this.note,
    noBeforePhotoReason: noBeforePhotoReason ?? this.noBeforePhotoReason,
    photos: photos ?? this.photos,
    folder: folder ?? this.folder,
  );
}
