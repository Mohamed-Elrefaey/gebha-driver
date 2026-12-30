import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:injectable/injectable.dart';

import 'package:gebha_driver/features/notifications/domain/entities/push_message.dart';
import 'package:gebha_driver/features/notifications/domain/use_case/watch_received_push_use_case.dart';

/// Its state is the last push message that arrived while the app is open, and
/// null until one arrives.
@injectable
class ReceivedPushCubit extends Cubit<BaseState<PushMessage>?> {
  ReceivedPushCubit(this._watchReceived) : super(null);

  final WatchReceivedPushUseCase _watchReceived;

  StreamSubscription<void>? _subscription;

  void start() {
    unawaited(_subscription?.cancel());
    _subscription = _watchReceived().listen(
      (message) => emit(SuccessState(message)),
    );
  }

  @override
  Future<void> close() {
    unawaited(_subscription?.cancel());
    return super.close();
  }
}
