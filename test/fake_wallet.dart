import 'dart:async';

import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/errands/domain/entities/live_page.dart';
import 'package:gebha_driver/features/wallet/domain/entities/ledger_entry.dart';
import 'package:gebha_driver/features/wallet/domain/entities/wallet.dart';
import 'package:gebha_driver/features/wallet/domain/repo/wallet_repo_interface.dart';
import 'package:gebha_driver/features/wallet/domain/use_case/watch_frozen_use_case.dart';
import 'package:gebha_driver/features/wallet/domain/use_case/watch_ledger_use_case.dart';
import 'package:gebha_driver/features/wallet/domain/use_case/watch_settled_use_case.dart';
import 'package:gebha_driver/features/wallet/domain/use_case/watch_wallet_use_case.dart';
import 'package:gebha_driver/features/wallet/presentation/view_model/frozen_cubit.dart';
import 'package:gebha_driver/features/wallet/presentation/view_model/settlement_cubit.dart';
import 'package:gebha_driver/features/wallet/presentation/view_model/statement_cubit.dart';
import 'package:gebha_driver/features/wallet/presentation/view_model/wallet_cubit.dart';

LedgerEntry orderEntry(String id, {int number = 1, DateTime? at}) =>
    LedgerEntry(
      id: id,
      type: LedgerType.order,
      sourceId: 'order-$id',
      orderNumber: number,
      amount: -17500,
      earned: 2500,
      commission: 0,
      cash: 20000,
      createdAt: at ?? DateTime.now(),
    );

LedgerEntry errandEntry(String id, {String title = 'مشوار', DateTime? at}) =>
    LedgerEntry(
      id: id,
      type: LedgerType.errand,
      sourceId: 'errand-$id',
      title: title,
      amount: -1000,
      earned: 9000,
      commission: 1000,
      cash: 9000,
      createdAt: at ?? DateTime.now(),
    );

LedgerEntry settlementEntry(
  String id, {
  int amount = 5000,
  String? reference = 'IP-123456',
  DateTime? at,
}) => LedgerEntry(
  id: id,
  type: LedgerType.settlement,
  sourceId: id,
  amount: amount,
  weekStart: DateTime(2026, 12, 19),
  paymentReference: reference,
  createdAt: at ?? DateTime.now(),
);

LedgerEntry correctionEntry(
  String id, {
  int amount = 5000,
  String? reason = 'غلطة في طلب',
  String? frozenReason,
  DateTime? at,
}) => LedgerEntry(
  id: id,
  type: LedgerType.correction,
  sourceId: id,
  amount: amount,
  reason: reason,
  frozenReason: frozenReason,
  createdAt: at ?? DateTime.now(),
);

LedgerEntry frozenEntry(String id, {String reason = 'العميل اشتكى'}) =>
    LedgerEntry(
      id: id,
      type: LedgerType.order,
      sourceId: 'order-$id',
      orderNumber: 9,
      amount: 0,
      createdAt: DateTime.now(),
      frozenReason: reason,
    );

/// Holds the wallet as the server does. [entries] are the newest first.
class FakeWalletRepo implements WalletRepo {
  /// Null keeps the wallet loading.
  ResultApi<Wallet>? wallet = const Success(Wallet());
  List<LedgerEntry> entries = [];
  String? ledgerError;
  List<LedgerEntry> frozen = [];
  String? frozenError;

  /// Fails only the pages after the first.
  String? moreError;

  int pageSize = 20;

  /// What each settlement paid, by its id, the oldest first.
  final Map<String, List<LedgerEntry>> settled = {};
  String? settledError;

  /// The start of the period of every query.
  final List<DateTime?> asked = [];

  @override
  Stream<ResultApi<Wallet>> watchWallet() => switch (wallet) {
    final result? => Stream.value(result),
    null => StreamController<ResultApi<Wallet>>().stream,
  };

  @override
  Stream<ResultApi<List<LedgerEntry>>> watchFrozen() =>
      Stream.value(switch (frozenError) {
        final error? => AppError(error),
        null => Success([...frozen]),
      });

  @override
  Stream<ResultApi<LivePage<LedgerEntry>>> watchLedger({
    DateTime? from,
    DateTime? after,
  }) {
    asked.add(from);
    final error = ledgerError ?? (after == null ? null : moreError);
    if (error != null) return Stream.value(AppError(error));
    final page = entries
        .where((e) => from == null || !e.createdAt.isBefore(from))
        .where((e) => after == null || e.createdAt.isBefore(after))
        .take(pageSize)
        .toList();
    return Stream.value(
      Success(
        LivePage(
          items: page,
          lastAt: page.lastOrNull?.createdAt,
          isFull: page.length == pageSize,
        ),
      ),
    );
  }

  @override
  Stream<ResultApi<LivePage<LedgerEntry>>> watchSettled(
    String settlementId, {
    DateTime? after,
  }) {
    if (settledError case final error?) return Stream.value(AppError(error));
    final page = (settled[settlementId] ?? const [])
        .where((e) => after == null || e.createdAt.isAfter(after))
        .take(pageSize)
        .toList();
    return Stream.value(
      Success(
        LivePage(
          items: page,
          lastAt: page.lastOrNull?.createdAt,
          isFull: page.length == pageSize,
        ),
      ),
    );
  }
}

void registerWallet(FakeWalletRepo wallet) {
  serviceLocator
    ..registerFactory(
      () => WalletCubit(
        WatchWalletUseCase(wallet),
        WatchLedgerUseCase(wallet),
        WatchFrozenUseCase(wallet),
      ),
    )
    ..registerFactory(() => FrozenCubit(WatchFrozenUseCase(wallet)))
    ..registerFactory(() => SettlementCubit(WatchSettledUseCase(wallet)))
    ..registerFactory(() => StatementCubit(WatchLedgerUseCase(wallet)));
}
