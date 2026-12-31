import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/features/wallet/domain/entities/wallet_request.dart';
import 'package:gebha_driver/features/wallet/domain/use_case/watch_wallet_requests_use_case.dart';
import 'package:injectable/injectable.dart';

/// The payments the driver told about. The state is null until [load] is called.
@injectable
class WalletRequestsCubit extends Cubit<BaseState<List<WalletRequest>>?> {
  WalletRequestsCubit(this._watchRequests) : super(null);

  final WatchWalletRequestsUseCase _watchRequests;

  StreamSubscription<void>? _subscription;

  /// Starts listening, or starts again on a retry.
  void load() {
    unawaited(_subscription?.cancel());
    emit(const LoadingState());
    _subscription = _watchRequests().listen(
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
