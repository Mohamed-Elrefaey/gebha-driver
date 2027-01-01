import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/utils/geo_position.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';
import 'package:gebha_driver/features/fleet/domain/entities/vehicle_form.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/get_waiting_shift_work_use_case.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/open_vehicle_form_use_case.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/save_vehicle_form_use_case.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/take_lost_vehicle_photo_use_case.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/take_vehicle_photo_use_case.dart';
import 'package:gebha_driver/features/tracking/domain/entities/driver_location.dart';
import 'package:gebha_driver/features/tracking/domain/use_case/check_location_access_use_case.dart';
import 'package:gebha_driver/features/tracking/domain/use_case/get_position_use_case.dart';
import 'package:injectable/injectable.dart';

/// The form of a pickup or a return. Every change is saved on the phone at once.
/// The state is null until [load] is called.
@injectable
class VehicleFormCubit extends Cubit<BaseState<VehicleFormView>?> {
  VehicleFormCubit(
    this._openForm,
    this._getWaiting,
    this._saveForm,
    this._takePhoto,
    this._takeLostPhoto,
    this._checkLocation,
    this._getPosition,
  ) : super(null);

  final OpenVehicleFormUseCase _openForm;
  final GetWaitingShiftWorkUseCase _getWaiting;
  final SaveVehicleFormUseCase _saveForm;
  final TakeVehiclePhotoUseCase _takePhoto;
  final TakeLostVehiclePhotoUseCase _takeLostPhoto;
  final CheckLocationAccessUseCase _checkLocation;
  final GetPositionUseCase _getPosition;

  bool _isCameraOpen = false;

  /// One at a time, so the last change is what stays.
  Future<ResultApi<void>> _saving = Future.value(const Success(null));

  VehicleFormView? get _view => switch (state) {
    SuccessState(:final data) => data,
    _ => null,
  };

  /// Opens on the page that needs the driver.
  Future<void> load(ShiftStage stage) async {
    emit(const LoadingState());
    final opened = await _openForm(stage);
    final waiting = await _getWaiting();
    if (isClosed) return;
    final work = switch (waiting) {
      Success(data: final work?) when work.stage == stage => work,
      _ => null,
    };
    switch (opened) {
      case AppError(:final messageError):
        emit(ErrorState(messageError));
      case Success() when work != null && work.refusal == null:
        emit(ErrorState(texts.errorShiftWorkWaiting));
      case Success(data: final form):
        emit(
          SuccessState(
            VehicleFormView(
              form: form,
              page: _pageOf(work) ?? form.firstOpenPage,
              refused: work,
            ),
          ),
        );
        await _recover(stage);
    }
  }

  static VehicleFormPage? _pageOf(ShiftWork? refused) =>
      switch (refused?.refusal) {
        WorkRefusal.odometerLow ||
        WorkRefusal.odometerJump => VehicleFormPage.odometer,
        WorkRefusal.photoMissing => switch (refused?.missing) {
          final kind? => VehicleFormPage.of(kind),
          null => null,
        },
        WorkRefusal.shiftChanged || WorkRefusal.invalid || null => null,
      };

  /// Goes on with the photo that was taken when Android closed the app.
  Future<void> _recover(ShiftStage stage) async {
    final lost = await _takeLostPhoto(stage);
    if (isClosed) return;
    if (lost case Success(data: final photo?)) {
      // Its place is not known any more.
      await _add(photo);
      if (isClosed) return;
      openPage(VehicleFormPage.of(photo.kind));
    }
  }

  /// Opens the camera for a new photo, or for one in place of another.
  Future<void> take(ShiftPhotoKind kind) async {
    final view = _view;
    if (view == null || _isCameraOpen) return;
    _isCameraOpen = true;
    // The phone may need a while for it, and the camera is open anyway.
    final place = _place();
    final result = await _takePhoto(view.form.stage, kind);
    _isCameraOpen = false;
    if (isClosed) return;
    switch (result) {
      case Success(data: null):
        break;
      case AppError(:final messageError):
        emit(SuccessState(_view!.copyWith(photoError: (kind, messageError))));
      case Success(data: final photo?):
        if (!await _add(photo)) return;
        final location = await place;
        // The driver may have taken it again meanwhile.
        if (isClosed ||
            location == null ||
            _view!.form.photoOf(kind)?.id != photo.id) {
          return;
        }
        await _change(
          _view!.form.withPhoto(photo.copyWith(location: location)),
        );
    }
  }

  /// Null when the driver did not allow it. Never asks.
  Future<GeoPosition?> _place() async {
    if (await _checkLocation() != LocationAccess.granted) return null;
    return switch (await _getPosition()) {
      Success(:final data) => data.place,
      AppError() => null,
    };
  }

  /// False when the phone could not keep it, and the driver was told.
  Future<bool> _add(ShiftPhoto photo) async {
    final saved = await _change(_view!.form.withPhoto(photo));
    if (isClosed) return false;
    if (saved case AppError(:final messageError)) {
      emit(
        SuccessState(_view!.copyWith(photoError: (photo.kind, messageError))),
      );
      return false;
    }
    return true;
  }

  void setOdometer(int? km) {
    if (_view case final view?) _change(view.form.withOdometer(km));
  }

  void setFuel(FuelLevel fuel) {
    if (_view case final view?) _change(view.form.withFuel(fuel));
  }

  Future<ResultApi<void>> _change(VehicleForm form) {
    emit(SuccessState(_view!.copyWith(form: form)));
    return _saving = _saving.then((_) => _saveForm(form));
  }

  /// Call it when nothing of the open page is missing. A corrected form goes
  /// straight to the review.
  void next() {
    final view = _view;
    if (view == null) return;
    final VehicleFormView(:form, :page) = view;
    final isComplete = form.firstOpenPage == VehicleFormPage.review;
    openPage(
      isComplete || page == form.pages.last
          ? form.pages.last
          : form.pages[form.pages.indexOf(page) + 1],
    );
  }

  void back() {
    final view = _view;
    if (view == null || view.page == view.form.pages.first) return;
    openPage(view.form.pages[view.form.pages.indexOf(view.page) - 1]);
  }

  void openPage(VehicleFormPage page) {
    if (_view case final view?) emit(SuccessState(view.copyWith(page: page)));
  }
}
