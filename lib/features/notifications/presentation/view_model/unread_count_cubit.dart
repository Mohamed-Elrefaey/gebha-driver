import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:injectable/injectable.dart';

import 'package:gebha_driver/features/notifications/domain/use_case/watch_unread_count_use_case.dart';

/// The state is null until [load] is called.
@injectable
class UnreadCountCubit extends Cubit<BaseState<int>?> {
  UnreadCountCubit(this._watchUnreadCount) : super(null);

  final WatchUnreadCountUseCase _watchUnreadCount;

  StreamSubscription<void>? _subscription;

  void load() {
    unawaited(_subscription?.cancel());
    _subscription = _watchUnreadCount().listen(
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
