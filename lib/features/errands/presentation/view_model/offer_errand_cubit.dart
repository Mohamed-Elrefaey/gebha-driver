import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/features/errands/domain/entities/errand.dart';
import 'package:gebha_driver/features/errands/domain/use_case/watch_errand_use_case.dart';
import 'package:injectable/injectable.dart';

/// The errand of one card in "عروضي", because an offer holds only its id.
/// The data is null when the driver may no longer read it.
@injectable
class OfferErrandCubit extends Cubit<BaseState<Errand?>?> {
  OfferErrandCubit(this._watchErrand) : super(null);

  final WatchErrandUseCase _watchErrand;

  StreamSubscription<void>? _subscription;

  void load(String errandId) {
    unawaited(_subscription?.cancel());
    emit(const LoadingState());
    _subscription = _watchErrand(errandId).listen((result) {
      emit(switch (result) {
        Success(:final data) => SuccessState(data),
        AppError(:final messageError) => ErrorState(messageError),
      });
    });
  }

  @override
  Future<void> close() {
    unawaited(_subscription?.cancel());
    return super.close();
  }
}
