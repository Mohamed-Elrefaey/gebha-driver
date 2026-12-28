import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:injectable/injectable.dart';

import 'package:gebha_driver/features/errands/domain/entities/server_clock.dart';
import 'package:gebha_driver/features/errands/domain/use_case/read_server_clock_use_case.dart';

/// The state is null until [load] is called.
@injectable
class ServerClockCubit extends Cubit<BaseState<ServerClock>?> {
  ServerClockCubit(this._readClock) : super(null);

  final ReadServerClockUseCase _readClock;

  /// Asks again when it is called later, and keeps the old clock until then.
  Future<void> load() async {
    if (state is LoadingState) return;
    final old = state;
    if (old is! SuccessState<ServerClock>) emit(const LoadingState());
    final result = await _readClock();
    if (isClosed) return;
    switch (result) {
      case Success(:final data):
        emit(SuccessState(data));
      case AppError(:final messageError):
        if (old is! SuccessState<ServerClock>) emit(ErrorState(messageError));
    }
  }
}
