import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/get_waiting_shift_work_use_case.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/send_shift_work_use_case.dart';
import 'package:injectable/injectable.dart';

/// Sends the work that waits on the phone, and tries again until the server
/// answers. The state has that work, or null inside it when nothing waits.
@injectable
class ShiftWorkCubit extends Cubit<BaseState<ShiftWork?>?> {
  ShiftWorkCubit(this._getWaiting, this._send) : super(null);

  static const Duration retryEvery = Duration(seconds: 30);

  final GetWaitingShiftWorkUseCase _getWaiting;
  final SendShiftWorkUseCase _send;
  Timer? _retry;

  /// Call it when the screen opens, and after work is added or corrected.
  Future<void> send() async {
    _retry?.cancel();
    final waiting = await _getWaiting();
    if (isClosed) return;
    _emit(waiting);
    if (waiting case Success(data: null)) return;
    // The phone could not read it, or it is there and may be sent.
    final sent = await _send();
    if (isClosed) return;
    if (sent is Success<ShiftWork?>) return _emit(sent);
    _retry?.cancel();
    _retry = Timer(retryEvery, send);
  }

  void _emit(ResultApi<ShiftWork?> result) => emit(switch (result) {
    Success(:final data) => SuccessState(data),
    AppError(:final messageError) => ErrorState(messageError),
  });

  @override
  Future<void> close() {
    _retry?.cancel();
    return super.close();
  }
}
