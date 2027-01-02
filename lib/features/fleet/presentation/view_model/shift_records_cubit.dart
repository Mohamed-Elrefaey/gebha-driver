import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/watch_shift_records_use_case.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_records.dart';
import 'package:injectable/injectable.dart';

/// The expenses, approvals and deposits of this shift. The state is null until [load] is called.
@injectable
class ShiftRecordsCubit extends Cubit<BaseState<ShiftRecords>?> {
  ShiftRecordsCubit(this._watch) : super(null);

  final WatchShiftRecordsUseCase _watch;
  StreamSubscription<void>? _subscription;

  void load() {
    unawaited(_subscription?.cancel());
    emit(const LoadingState());
    _subscription = _watch().listen((result) {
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
