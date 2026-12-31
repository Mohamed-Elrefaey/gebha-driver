import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/features/wallet/domain/entities/wallet.dart';
import 'package:gebha_driver/features/wallet/domain/entities/wallet_debt.dart';
import 'package:gebha_driver/features/wallet/domain/use_case/watch_wallet_settings_use_case.dart';
import 'package:gebha_driver/features/wallet/domain/use_case/watch_wallet_use_case.dart';
import 'package:injectable/injectable.dart';

/// What the driver owes, for the notices about it. The state is null until [load]
/// is called and the server answered.
@injectable
class DebtCubit extends Cubit<BaseState<WalletDebt>?> {
  DebtCubit(this._watchWallet, this._watchSettings) : super(null);

  final WatchWalletUseCase _watchWallet;
  final WatchWalletSettingsUseCase _watchSettings;

  final List<StreamSubscription<void>> _subscriptions = [];

  // Null until the stream sends its first value.
  ResultApi<Wallet>? _wallet;
  ResultApi<WalletSettings>? _settings;

  /// Starts listening, or starts again. The last debt stays meanwhile.
  void load() {
    _cancel();
    _wallet = null;
    _settings = null;
    _subscriptions.addAll([
      _watchWallet().listen((result) {
        _wallet = result;
        _show();
      }),
      _watchSettings().listen((result) {
        _settings = result;
        _show();
      }),
    ]);
  }

  void _show() {
    final BaseState<WalletDebt>? next = switch ((_wallet, _settings)) {
      (AppError(:final messageError), _) => ErrorState(messageError),
      (Success(data: final wallet), final settings?) => SuccessState(
        WalletDebt(wallet, switch (settings) {
          Success(:final data) => data,
          // The amount is still known without them.
          AppError() => null,
        }),
      ),
      _ => null,
    };
    if (next != null) emit(next);
  }

  void _cancel() {
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    _subscriptions.clear();
  }

  @override
  Future<void> close() {
    _cancel();
    return super.close();
  }
}
