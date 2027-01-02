import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/status_chip.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_records.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_task.dart';
import 'package:gebha_driver/l10n/app_localizations.dart';

extension ExpenseTypeLabels on ExpenseType {
  String label(AppLocalizations l10n) => switch (this) {
    ExpenseType.fuel => l10n.expenseFuel,
    ExpenseType.maintenance => l10n.expenseMaintenance,
    ExpenseType.tyres => l10n.expenseTyres,
    ExpenseType.wash => l10n.expenseWash,
    ExpenseType.other => l10n.expenseOther,
  };
}

extension ExpensePhotoLabels on ExpensePhotoKind {
  String label(AppLocalizations l10n) => switch (this) {
    ExpensePhotoKind.before => l10n.photoBefore,
    ExpensePhotoKind.pump => l10n.photoPump,
    ExpensePhotoKind.after => l10n.photoAfter,
    ExpensePhotoKind.receipt => l10n.photoReceipt,
  };
}

extension RecordStatusLabels on RecordStatus {
  String label(AppLocalizations l10n) => switch (this) {
    RecordStatus.pending => l10n.recordPending,
    RecordStatus.approved => l10n.recordApproved,
    RecordStatus.rejected => l10n.recordRejected,
    RecordStatus.cancelled => l10n.recordCancelled,
    RecordStatus.used => l10n.recordUsed,
  };

  ChipTone get tone => switch (this) {
    RecordStatus.pending => ChipTone.warning,
    RecordStatus.approved => ChipTone.success,
    RecordStatus.rejected => ChipTone.danger,
    RecordStatus.cancelled || RecordStatus.used => ChipTone.neutral,
  };
}

extension EmergencyKindLabels on EmergencyKind {
  String label(AppLocalizations l10n) => switch (this) {
    EmergencyKind.accident => l10n.emergencyAccident,
    EmergencyKind.breakdown => l10n.emergencyBreakdown,
    EmergencyKind.theft => l10n.emergencyTheft,
  };
}

extension ShiftTaskLabels on ShiftTask {
  String title(AppLocalizations l10n) {
    final what = switch (kind) {
      TaskKind.expense => expenseType!.label(l10n),
      TaskKind.approval => l10n.askApproval,
      TaskKind.deposit => l10n.cashDeposit,
      TaskKind.emergency => emergency!.label(l10n),
    };
    return switch (amount) {
      final amount? => '$what · ${formatPrice(amount)}',
      null => what,
    };
  }

  /// Why the server did not take it, or null while it can still be sent.
  String? refusalMessage(AppLocalizations l10n) => switch (refusal) {
    null => null,
    TaskRefusal.approvalNeeded => switch (refusalValue) {
      final above? => l10n.taskApprovalAbove(formatPrice(above)),
      null => l10n.taskApprovalNeeded,
    },
    TaskRefusal.odometerLow => switch (refusalValue) {
      final km? => l10n.errorOdometerLow(formatOdometer(km)),
      null => l10n.errorOdometerWrong,
    },
    TaskRefusal.odometerJump => switch (refusalValue) {
      final km? => l10n.errorOdometerJump(formatOdometer(km)),
      null => l10n.errorOdometerWrong,
    },
    TaskRefusal.photoMissing => l10n.taskPhotoMissing,
    TaskRefusal.shiftChanged => l10n.taskShiftChanged,
    TaskRefusal.invalid => l10n.taskInvalid,
  };
}
