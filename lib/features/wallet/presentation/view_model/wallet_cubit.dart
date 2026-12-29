import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/features/errands/domain/entities/live_page.dart';
import 'package:gebha_driver/features/wallet/domain/entities/ledger_entry.dart';
import 'package:gebha_driver/features/wallet/domain/entities/wallet.dart';
import 'package:gebha_driver/features/wallet/domain/use_case/watch_frozen_use_case.dart';
import 'package:gebha_driver/features/wallet/domain/use_case/watch_ledger_use_case.dart';
import 'package:gebha_driver/features/wallet/domain/use_case/watch_wallet_use_case.dart';
import 'package:injectable/injectable.dart';

/// The wallet tab: the account and its newest entries.
class WalletView {
  const WalletView({
    required this.wallet,
    required this.newest,
    this.frozen = const [],
  });

  final Wallet wallet;
  final List<LedgerEntry> newest;
  final List<LedgerEntry> frozen;
}

/// The state is null until [load] is called.
@injectable
class WalletCubit extends Cubit<BaseState<WalletView>?> {
  WalletCubit(this._watchWallet, this._watchLedger, this._watchFrozen)
    : super(null);

  final WatchWalletUseCase _watchWallet;
  final WatchLedgerUseCase _watchLedger;
  final WatchFrozenUseCase _watchFrozen;

  static const int _newestCount = 5;

  final List<StreamSubscription<void>> _subscriptions = [];
  Completer<void>? _refreshing;

  // Null until the stream sends its first value.
  ResultApi<Wallet>? _wallet;
  ResultApi<LivePage<LedgerEntry>>? _ledger;
  ResultApi<List<LedgerEntry>>? _frozen;

  /// Starts listening, or starts again on a retry.
  void load() {
    emit(const LoadingState());
    _listen();
  }

  /// Listens again and keeps the wallet on the screen meanwhile. Ends when the
  /// new one is here.
  Future<void> refresh() {
    final refreshing = Completer<void>();
    _finishRefresh();
    _refreshing = refreshing;
    _listen();
    return refreshing.future;
  }

  void _listen() {
    _cancel();
    _wallet = null;
    _ledger = null;
    _frozen = null;
    _subscriptions.addAll([
      _watchWallet().listen((result) {
        _wallet = result;
        _show();
      }),
      _watchLedger().listen((result) {
        _ledger = result;
        _show();
      }),
      _watchFrozen().listen((result) {
        _frozen = result;
        _show();
      }),
    ]);
  }

  void _show() {
    final BaseState<WalletView>? next = switch ((_wallet, _ledger, _frozen)) {
      (AppError(:final messageError), _, _) ||
      (_, AppError(:final messageError), _) ||
      (_, _, AppError(:final messageError)) => ErrorState(messageError),
      (
        Success(data: final wallet),
        Success(data: final page),
        Success(data: final frozen),
      ) =>
        SuccessState(
          WalletView(
            wallet: wallet,
            newest: page.items.take(_newestCount).toList(),
            frozen: frozen,
          ),
        ),
      _ => null,
    };
    if (next == null) return;
    emit(next);
    _finishRefresh();
  }

  void _finishRefresh() {
    _refreshing?.complete();
    _refreshing = null;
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
    _finishRefresh();
    return super.close();
  }
}
