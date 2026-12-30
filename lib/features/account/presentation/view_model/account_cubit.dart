import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/features/account/domain/entities/driver_profile.dart';
import 'package:gebha_driver/features/account/domain/use_case/set_new_orders_use_case.dart';
import 'package:gebha_driver/features/account/domain/use_case/watch_profile_use_case.dart';
import 'package:injectable/injectable.dart';

/// The state is null until [load] is called.
@injectable
class AccountCubit extends Cubit<BaseState<DriverProfile>?> {
  AccountCubit(this._watchProfile, this._setNewOrders) : super(null);

  final WatchProfileUseCase _watchProfile;
  final SetNewOrdersUseCase _setNewOrders;

  StreamSubscription<void>? _subscription;

  /// Starts listening, or starts again on a retry.
  void load() {
    unawaited(_subscription?.cancel());
    emit(const LoadingState());
    _subscription = _watchProfile().listen(
      (result) => emit(switch (result) {
        Success(:final data) => SuccessState(data),
        AppError(:final messageError) => ErrorState(messageError),
      }),
    );
  }

  /// The profile that [load] listens to shows the change.
  Future<ResultApi<void>> setNewOrders({required bool isOn}) =>
      _setNewOrders(isOn: isOn);

  @override
  Future<void> close() {
    unawaited(_subscription?.cancel());
    return super.close();
  }
}
