import 'package:gebha_driver/features/fleet/domain/entities/shift_task.dart';

/// The names are the values of `status` of an expense, an approval and a deposit.
enum RecordStatus { pending, approved, rejected, cancelled, used }

/// One thing that the server has of this shift.
class ShiftRecord {
  const ShiftRecord({
    required this.id,
    required this.amount,
    required this.status,
    this.type,
    this.reason,
    this.createdAt,
  });

  final String id;
  final int amount;
  final RecordStatus status;

  /// Null for a deposit, or a type that this version does not know.
  final ExpenseType? type;

  /// Why it was refused or cancelled.
  final String? reason;
  final DateTime? createdAt;
}

class ShiftRecords {
  const ShiftRecords({
    this.expenses = const [],
    this.approvals = const [],
    this.deposits = const [],
  });

  /// The newest first.
  final List<ShiftRecord> expenses;
  final List<ShiftRecord> approvals;
  final List<ShiftRecord> deposits;

  /// The smallest approval that covers [amount], and that nothing in [used]
  /// takes already.
  String? approvalFor(
    ExpenseType type,
    int amount, {
    Set<String> used = const {},
  }) {
    final fitting = [
      for (final approval in approvals)
        if (approval.status == RecordStatus.approved &&
            approval.type == type &&
            approval.amount >= amount &&
            !used.contains(approval.id))
          approval,
    ]..sort((a, b) => a.amount.compareTo(b.amount));
    return fitting.firstOrNull?.id;
  }
}

/// The monthly statement. Money is in piasters, as the server wrote it.
class MonthStatement {
  const MonthStatement({
    required this.month,
    required this.salary,
    required this.bonus,
    required this.carried,
    required this.total,
    required this.sharesPaid,
    required this.shiftCount,
    required this.isPaid,
    this.paymentReference,
  });

  /// `YYYY-MM`.
  final String month;
  final int salary;
  final int bonus;
  final int carried;
  final int total;
  final int sharesPaid;
  final int shiftCount;
  final bool isPaid;
  final String? paymentReference;
}

/// A closed shift, or a correction of one.
class ShiftSettlementRecord {
  const ShiftSettlementRecord({
    required this.day,
    required this.isCorrection,
    required this.sharePaid,
    required this.carried,
    this.received,
    this.reason,
  });

  /// `YYYY-MM-DD`.
  final String day;
  final bool isCorrection;
  final int sharePaid;

  /// Above zero it is for the driver.
  final int carried;

  /// What the driver handed over. Null for a correction.
  final int? received;
  final String? reason;
}

class Statements {
  const Statements({this.months = const [], this.shifts = const []});

  final List<MonthStatement> months;
  final List<ShiftSettlementRecord> shifts;
}
