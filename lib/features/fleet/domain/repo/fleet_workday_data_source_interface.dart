import 'package:gebha_driver/features/fleet/domain/entities/driver_score.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_money.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_records.dart';
import 'package:gebha_driver/features/orders/domain/entities/driver_order.dart';

/// What the server has of the shift of the driver.
abstract interface class FleetWorkdayDataSource {
  Stream<List<DriverOrder>> watchOrders();
  Stream<List<ShiftRecord>> watchExpenses();
  Stream<List<ShiftRecord>> watchApprovals();
  Stream<List<ShiftRecord>> watchDeposits();
  Stream<List<MonthStatement>> watchMonths();
  Stream<List<ShiftSettlementRecord>> watchSettlements();

  Future<ShiftMoney> getMoney();
  Future<List<DriverScore>> getScores();
  Future<void> confirmSettlement(ShiftMoney seen);
  Future<void> refuseOrder(
    String orderId,
    String reason, {
    required String requestId,
  });
}
