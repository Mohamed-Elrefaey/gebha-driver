import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/features/fleet/domain/entities/fleet_driver.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/watch_fleet_driver_use_case.dart';
import 'package:injectable/injectable.dart';

/// The state is null until [load] is called.
@injectable
class FleetDriverCubit extends Cubit<BaseState<FleetDriver>?> {
  FleetDriverCubit(this._watchDriver) : super(null);

  final WatchFleetDriverUseCase _watchDriver;
  StreamSubscription<void>? _subscription;

  void load() {
    unawaited(_subscription?.cancel());
    emit(const LoadingState());
    _subscription = _watchDriver().listen(
      (result) => emit(switch (result) {
        Success(:final data) => SuccessState(data),
        AppError(:final messageError) => ErrorState(messageError),
      }),
    );
  }

  @override
  Future<void> close() {
    unawaited(_subscription?.cancel());
    return super.close();
  }
}
