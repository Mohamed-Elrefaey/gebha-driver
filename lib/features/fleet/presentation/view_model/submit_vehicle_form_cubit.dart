import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/features/fleet/domain/entities/vehicle_form.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/add_shift_work_use_case.dart';
import 'package:injectable/injectable.dart';

/// Confirms the pickup or the return. It is done once it is in the queue, which
/// gets it to the server. The state is null until the driver confirms.
@injectable
class SubmitVehicleFormCubit extends Cubit<BaseState<void>?> {
  SubmitVehicleFormCubit(this._addWork) : super(null);

  final AddShiftWorkUseCase _addWork;

  Future<void> submit(VehicleFormView view) async {
    final form = view.form;
    final odometerKm = form.odometerKm;
    final fuel = form.fuel;
    if (state is LoadingState || odometerKm == null || fuel == null) return;

    emit(const LoadingState());
    final result = await _addWork(
      stage: form.stage,
      odometerKm: odometerKm,
      fuel: fuel,
      photos: form.photos,
      confirmedJump: view.confirmsJump,
    );
    if (isClosed) return;

    emit(switch (result) {
      Success() => const SuccessState<void>(null),
      AppError(:final messageError) => ErrorState(messageError),
    });
  }
}
