import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/features/wallet/domain/entities/ledger_entry.dart';
import 'package:gebha_driver/features/wallet/domain/use_case/watch_frozen_use_case.dart';
import 'package:injectable/injectable.dart';

/// The frozen jobs. The state is null until [load] is called.
@injectable
class FrozenCubit extends Cubit<BaseState<List<LedgerEntry>>?> {
  FrozenCubit(this._watchFrozen) : super(null);

  final WatchFrozenUseCase _watchFrozen;

  StreamSubscription<void>? _subscription;

  /// Starts listening, or starts again on a retry.
  void load() {
    unawaited(_subscription?.cancel());
    emit(const LoadingState());
    _subscription = _watchFrozen().listen(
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
