import 'package:gebha_driver/features/fleet/domain/entities/driver_score.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_money.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_records.dart';
import 'package:gebha_driver/features/orders/domain/entities/driver_order.dart';

abstract interface class FleetWorkdayRepo {
  /// The orders that this shift has or had, the newest first.
  Stream<ResultApi<List<DriverOrder>>> watchOrders();
  Stream<ResultApi<ShiftRecords>> watchRecords();
  Stream<ResultApi<Statements>> watchStatements();

  /// Added up by the server now.
  Future<ResultApi<ShiftMoney>> getMoney();

  /// The last months, the newest first.
  Future<ResultApi<List<DriverScore>>> getScores();

  /// The driver agrees to the numbers in [seen], and to no others.
  Future<ResultApi<void>> confirmSettlement(ShiftMoney seen);

  /// Gives an order back before it is being prepared.
  Future<ResultApi<void>> refuseOrder(
    String orderId,
    String reason, {
    required String requestId,
  });
}
