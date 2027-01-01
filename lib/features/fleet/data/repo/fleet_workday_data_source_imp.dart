import 'package:gebha_driver/features/fleet/data/model/driver_score_dto.dart';
import 'package:gebha_driver/features/fleet/domain/entities/driver_score.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gebha_driver/core/constants/backend_names.dart';
import 'package:gebha_driver/core/networking/callable_client.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/core/utils/request_id.dart';
import 'package:gebha_driver/features/fleet/data/model/shift_record_dto.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_money.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_records.dart';
import 'package:gebha_driver/features/fleet/domain/repo/fleet_workday_data_source_interface.dart';
import 'package:gebha_driver/features/orders/data/model/driver_order_dto.dart';
import 'package:gebha_driver/features/orders/domain/entities/driver_order.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: FleetWorkdayDataSource)
class FirebaseFleetWorkdayDataSource implements FleetWorkdayDataSource {
  const FirebaseFleetWorkdayDataSource(
    this._session,
    this._auth,
    this._firestore,
    this._client,
  );

  /// The most that the rules allow in one query.
  static const int _pageSize = 50;

  final Session _session;
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final CallableClient _client;

  /// The rules and the indexes want the company, the driver and, for what is of
  /// one shift, its id.
  Stream<List<T>> _watch<T>(
    String collection,
    T? Function(String id, Map<String, dynamic> map) read, {
    bool ofShift = true,
    String newestBy = FirestoreFields.createdAt,
  }) {
    final uid = _auth.currentUser?.uid;
    final shiftId = _session.fleet?.shiftId;
    if (uid == null || shiftId == null) return const Stream.empty();
    var query = _firestore
        .collection(collection)
        .where(
          FirestoreFields.companyId,
          isEqualTo: FirestoreFields.gebhaCompany,
        )
        .where(FirestoreFields.driverId, isEqualTo: uid);
    if (ofShift) {
      query = query.where(FirestoreFields.shiftId, isEqualTo: shiftId);
    }
    return query
        .orderBy(newestBy, descending: true)
        .limit(_pageSize)
        .snapshots()
        .map(
          (snapshot) => [
            for (final document in snapshot.docs)
              ?read(document.id, document.data()),
          ],
        );
  }

  @override
  Stream<List<DriverOrder>> watchOrders() {
    final uid = _auth.currentUser?.uid;
    final shiftId = _session.fleet?.shiftId;
    if (uid == null || shiftId == null) return const Stream.empty();
    return _firestore
        .collection(FirestoreCollections.orders)
        .where(FirestoreFields.driverId, isEqualTo: uid)
        .where(FirestoreFields.shiftId, isEqualTo: shiftId)
        .orderBy(FirestoreFields.createdAt, descending: true)
        .limit(_pageSize)
        .snapshots()
        .map(
          (snapshot) => [
            for (final order in snapshot.docs)
              ?DriverOrderDto.fromMap(order.id, order.data()),
          ],
        );
  }

  @override
  Stream<List<ShiftRecord>> watchExpenses() =>
      _watch(FirestoreCollections.fleetExpenses, ShiftRecordDto.record);

  @override
  Stream<List<ShiftRecord>> watchApprovals() =>
      _watch(FirestoreCollections.expenseApprovals, ShiftRecordDto.record);

  @override
  Stream<List<ShiftRecord>> watchDeposits() =>
      _watch(FirestoreCollections.cashDeposits, ShiftRecordDto.record);

  @override
  Stream<List<MonthStatement>> watchMonths() => _watch(
    FirestoreCollections.payrollEntries,
    (_, map) => ShiftRecordDto.month(map),
    ofShift: false,
    newestBy: 'month',
  );

  @override
  Stream<List<ShiftSettlementRecord>> watchSettlements() => _watch(
    FirestoreCollections.shiftSettlements,
    (_, map) => ShiftRecordDto.settlement(map),
    ofShift: false,
  );

  @override
  Future<ShiftMoney> getMoney() async => ShiftRecordDto.money(
    await _client.call('getShiftMoney', const {}, requestId: newRequestId()),
  );

  @override
  Future<List<DriverScore>> getScores() async => DriverScoreDto.fromAnswer(
    await _client.call('getMyScores', const {}, requestId: newRequestId()),
  );

  @override
  Future<void> confirmSettlement(ShiftMoney seen) =>
      _client.call('confirmSettlement', {
        'expectedCash': seen.expectedCash,
        'driverShare': seen.driverShare,
        'settlement': seen.settlement,
      }, requestId: newRequestId());

  @override
  Future<void> refuseOrder(
    String orderId,
    String reason, {
    required String requestId,
  }) => _client.call('refuseFleetOrder', {
    FirestoreFields.requestId: requestId,
    'orderId': orderId,
    FirestoreFields.reason: reason,
  }, requestId: requestId);
}
