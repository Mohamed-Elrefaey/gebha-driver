import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/watch_fleet_enabled_use_case.dart';
import 'package:injectable/injectable.dart';

/// Whether the login screen offers the door of Gebha's own drivers. The state is
/// null until [load] is called.
@injectable
class FleetEnabledCubit extends Cubit<BaseState<bool>?> {
  FleetEnabledCubit(this._watchEnabled) : super(null);

  final WatchFleetEnabledUseCase _watchEnabled;
  StreamSubscription<void>? _subscription;

  void load() {
    unawaited(_subscription?.cancel());
    emit(const LoadingState());
    _subscription = _watchEnabled().listen(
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
