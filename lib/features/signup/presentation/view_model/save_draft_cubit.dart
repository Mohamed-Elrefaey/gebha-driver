import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/features/signup/domain/entities/driver_application.dart';
import 'package:gebha_driver/features/signup/domain/use_case/save_name_use_case.dart';
import 'package:gebha_driver/features/signup/domain/use_case/save_plate_number_use_case.dart';
import 'package:gebha_driver/features/signup/domain/use_case/save_vehicle_use_case.dart';
import 'package:injectable/injectable.dart';

/// Saves what a step asks for. The state is null until the first time.
@injectable
class SaveDraftCubit extends Cubit<BaseState<void>?> {
  SaveDraftCubit(this._saveName, this._saveVehicle, this._savePlateNumber)
    : super(null);

  final SaveNameUseCase _saveName;
  final SaveVehicleUseCase _saveVehicle;
  final SavePlateNumberUseCase _savePlateNumber;

  Future<void> saveName(String name) => _run(() => _saveName(name));

  Future<void> saveVehicle(DriverVehicle vehicle) =>
      _run(() => _saveVehicle(vehicle));

  Future<void> savePlateNumber(String plateNumber) =>
      _run(() => _savePlateNumber(plateNumber));

  Future<void> _run(Future<ResultApi<void>> Function() action) async {
    if (state is LoadingState) return;
    emit(const LoadingState());
    final result = await action();
    if (isClosed) return;
    emit(switch (result) {
      Success() => const SuccessState<void>(null),
      AppError(:final messageError) => ErrorState(messageError),
    });
  }
}
