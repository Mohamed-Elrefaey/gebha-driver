import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gebha_driver/core/constants/backend_names.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_money.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_records.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_task.dart';

/// Reads the money documents of `docs/fleet_api_b.md` of the gebha repo.
abstract final class ShiftRecordDto {
  static int _int(Object? value) => value is num ? value.toInt() : 0;

  /// Null for a status that this version does not know.
  static ShiftRecord? record(String id, Map<String, dynamic> map) {
    final status = RecordStatus.values.asNameMap()[map[FirestoreFields.status]];
    if (status == null) return null;
    final reason =
        map['rejectReason'] ??
        map['cancelReason'] ??
        map[FirestoreFields.reason];
    return ShiftRecord(
      id: id,
      amount: _int(map[FirestoreFields.amount]),
      status: status,
      type: ExpenseType.values.asNameMap()[map[FirestoreFields.type]],
      reason: reason is String ? reason : null,
      createdAt: switch (map[FirestoreFields.createdAt]) {
        final Timestamp time => time.toDate(),
        _ => null,
      },
    );
  }

  static MonthStatement month(Map<String, dynamic> map) => MonthStatement(
    month: map['month'] as String? ?? '',
    salary: _int(map['salary']),
    bonus: _int(map['bonus']),
    carried: _int(map['carried']),
    total: _int(map['total']),
    sharesPaid: _int(map['sharesPaid']),
    shiftCount: _int(map['shiftCount']),
    isPaid: map[FirestoreFields.status] == 'paid',
    paymentReference: map['paymentReference'] as String?,
  );

  static ShiftSettlementRecord settlement(Map<String, dynamic> map) =>
      ShiftSettlementRecord(
        day: map['day'] as String? ?? '',
        isCorrection: map[FirestoreFields.type] == 'correction',
        sharePaid: _int(map['sharePaid']),
        carried: _int(map['carried']),
        received: (map['received'] as num?)?.toInt(),
        reason: map[FirestoreFields.reason] as String?,
      );

  /// The answer of `getShiftMoney`. A sum that is missing is a broken answer,
  /// never a zero.
  static ShiftMoney money(Map<String, dynamic> answer) {
    final sums = Map<String, dynamic>.from(answer['sums'] as Map);
    final result = Map<String, dynamic>.from(answer['result'] as Map);
    int sum(String name) => (sums[name] as num).toInt();
    int of(String name) => (result[name] as num).toInt();
    return ShiftMoney(
      openingFloat: sum('openingFloat'),
      cashFares: sum('cashFares'),
      walletFares: sum('walletFares'),
      cashFees: sum('cashFees'),
      cashDiscounts: sum('cashDiscounts'),
      goodsCollected: sum('goodsCollected'),
      goodsPaid: sum('goodsPaid'),
      fuel: sum('driverFuel'),
      otherExpenses: sum('driverOtherExpenses'),
      deposited: sum('deposited'),
      expectedCash: of('expectedCash'),
      driverShare: of('driverShare'),
      settlement: of('settlement'),
      cashLimit: (answer['cashLimit'] as num?)?.toInt(),
      cashState:
          CashState.values.asNameMap()[answer['cashState']] ?? CashState.ok,
      pendingExpenses: _int(answer['pendingExpenses']),
      pendingDeposits: _int(answer['pendingDeposits']),
      isConfirmed: answer['isConfirmed'] == true,
    );
  }
}
