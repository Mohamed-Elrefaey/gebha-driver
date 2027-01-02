import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/utils/geo_position.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_task.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/open_expense_draft_use_case.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/save_expense_draft_use_case.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/take_expense_photo_use_case.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/take_lost_expense_photo_use_case.dart';
import 'package:gebha_driver/features/tracking/domain/entities/driver_location.dart';
import 'package:gebha_driver/features/tracking/domain/use_case/check_location_access_use_case.dart';
import 'package:gebha_driver/features/tracking/domain/use_case/get_position_use_case.dart';
import 'package:injectable/injectable.dart';

/// The expense that the driver fills in, saved on the phone as it changes. The
/// state is null until [load] is called.
@injectable
class ExpenseFormCubit extends Cubit<BaseState<ExpenseDraft>?> {
  ExpenseFormCubit(
    this._open,
    this._save,
    this._takePhoto,
    this._takeLostPhoto,
    this._checkAccess,
    this._getPosition,
  ) : super(null);

  final OpenExpenseDraftUseCase _open;
  final SaveExpenseDraftUseCase _save;
  final TakeExpensePhotoUseCase _takePhoto;
  final TakeLostExpensePhotoUseCase _takeLostPhoto;
  final CheckLocationAccessUseCase _checkAccess;
  final GetPositionUseCase _getPosition;

  bool _isCameraOpen = false;

  ExpenseDraft? get _draft => switch (state) {
    SuccessState(:final data) => data,
    _ => null,
  };

  Future<void> load() async {
    emit(const LoadingState());
    final result = await _open();
    if (isClosed) return;
    switch (result) {
      case AppError(:final messageError):
        emit(ErrorState(messageError));
      case Success(:final data):
        emit(SuccessState(data));
        // Android may have closed the app while the camera was open.
        if (await _takeLostPhoto() case Success(data: final photo?)) {
          await _add(photo);
        }
    }
  }

  Future<void> edit(ExpenseDraft Function(ExpenseDraft draft) change) async {
    final draft = _draft;
    if (draft == null) return;
    final next = change(draft);
    emit(SuccessState(next));
    await _save(next);
  }

  /// The photos of another type mean nothing here.
  Future<void> choose(ExpenseType type) => edit(
    (draft) => draft.copyWith(
      type: type,
      photos: [
        for (final photo in draft.photos)
          if (type.photos.contains(photo.kind)) photo,
      ],
    ),
  );

  /// Returns the message of a camera that did not open, or null.
  Future<String?> take(ExpensePhotoKind kind) async {
    if (_draft == null || _isCameraOpen) return null;
    _isCameraOpen = true;
    // The phone may need a while for it, and the camera is open anyway.
    final place = _place();
    final result = await _takePhoto(kind);
    _isCameraOpen = false;
    if (isClosed) return null;
    switch (result) {
      case AppError(:final messageError):
        return messageError;
      case Success(data: null):
        return null;
      case Success(data: final photo?):
        await _add(photo);
        final location = await place;
        if (isClosed || location == null) return null;
        // The driver may have taken it again meanwhile.
        if (_draft?.photoOf(kind)?.id == photo.id) {
          await _add(photo.copyWith(location: location));
        }
        return null;
    }
  }

  /// In place of the one of the same kind.
  Future<void> _add(TaskPhoto photo) => edit(
    (draft) => draft.copyWith(
      photos: [
        for (final other in draft.photos)
          if (other.kind != photo.kind) other,
        photo,
      ],
    ),
  );

  Future<GeoPosition?> _place() async {
    if (await _checkAccess() != LocationAccess.granted) return null;
    return switch (await _getPosition()) {
      Success(:final data) => data.place,
      AppError() => null,
    };
  }
}
