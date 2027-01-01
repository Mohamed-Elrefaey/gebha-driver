import 'package:gebha_driver/features/fleet/domain/entities/driver_score.dart';

import 'dart:async';

import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:gebha_driver/core/networking/callable_client.dart';
import 'package:gebha_driver/core/networking/firestore_stream.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/fleet/data/repo/fleet_errors.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_money.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_records.dart';
import 'package:gebha_driver/features/fleet/domain/repo/fleet_workday_data_source_interface.dart';
import 'package:gebha_driver/features/fleet/domain/repo/fleet_workday_repo_interface.dart';
import 'package:gebha_driver/features/orders/domain/entities/driver_order.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: FleetWorkdayRepo)
class FleetWorkdayRepoImpl implements FleetWorkdayRepo {
  const FleetWorkdayRepoImpl(this._dataSource);

  final FleetWorkdayDataSource _dataSource;

  @override
  Stream<ResultApi<List<DriverOrder>>> watchOrders() =>
      _dataSource.watchOrders().toResults('watchFleetOrders');

  @override
  Stream<ResultApi<ShiftRecords>> watchRecords() => _joined(
    [
      _dataSource.watchExpenses(),
      _dataSource.watchApprovals(),
      _dataSource.watchDeposits(),
    ],
    (lists) => ShiftRecords(
      expenses: lists[0],
      approvals: lists[1],
      deposits: lists[2],
    ),
  ).toResults('watchShiftRecords');

  @override
  Stream<ResultApi<Statements>> watchStatements() =>
      _joined<List<Object>, Statements>(
        [_dataSource.watchMonths(), _dataSource.watchSettlements()],
        (lists) => Statements(
          months: lists[0].cast<MonthStatement>(),
          shifts: lists[1].cast<ShiftSettlementRecord>(),
        ),
      ).toResults('watchStatements');

  /// The newest of each of [streams], once all of them have sent something.
  static Stream<R> _joined<T, R>(
    List<Stream<T>> streams,
    R Function(List<T> latest) join,
  ) => Stream.multi((controller) {
    final latest = <int, T>{};
    final subscriptions = [
      for (final (index, stream) in streams.indexed)
        stream.listen((value) {
          latest[index] = value;
          if (latest.length < streams.length) return;
          controller.add(
            join([for (var i = 0; i < streams.length; i++) latest[i] as T]),
          );
        }, onError: controller.addError),
    ];
    controller.onCancel = () async {
      for (final subscription in subscriptions) {
        await subscription.cancel();
      }
    };
  });

  @override
  Future<ResultApi<ShiftMoney>> getMoney() => guardFleet(
    'getShiftMoney',
    _dataSource.getMoney,
    fallback: texts.errorShiftMoney,
  );

  @override
  Future<ResultApi<List<DriverScore>>> getScores() => guardFleet(
    'getMyScores',
    _dataSource.getScores,
    fallback: texts.errorScores,
  );

  @override
  Future<ResultApi<void>> confirmSettlement(ShiftMoney seen) => guardFleet(
    'confirmSettlement',
    () => _dataSource.confirmSettlement(seen),
  );

  /// With the reasons of an order, not of a shift.
  @override
  Future<ResultApi<void>> refuseOrder(
    String orderId,
    String reason, {
    required String requestId,
  }) => guardCallable(
    'refuseFleetOrder',
    () => _dataSource.refuseOrder(orderId, reason, requestId: requestId),
    fallback: texts.errorRefuseOrder,
  );
}
