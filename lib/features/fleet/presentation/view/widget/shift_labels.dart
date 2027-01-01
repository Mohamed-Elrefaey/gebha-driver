import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/widgets/status_chip.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift.dart';
import 'package:material_ui/material_ui.dart';

extension ShiftStatusLabels on ShiftStatus {
  String title(AppLocalizations l10n) => switch (this) {
    ShiftStatus.awaitingPickup => l10n.shiftAwaitingPickup,
    ShiftStatus.active => l10n.shiftActive,
    ShiftStatus.returning => l10n.shiftReturning,
    ShiftStatus.settling => l10n.shiftSettling,
    ShiftStatus.closed => l10n.shiftClosed,
    ShiftStatus.cancelled => l10n.shiftCancelled,
  };

  /// What comes next. Null for a shift that ended, which closes the screen.
  String? next(AppLocalizations l10n) => switch (this) {
    ShiftStatus.awaitingPickup => l10n.shiftNextPickup,
    ShiftStatus.active => l10n.shiftNextWork,
    ShiftStatus.returning => l10n.shiftNextReturn,
    ShiftStatus.settling => l10n.shiftNextReview,
    ShiftStatus.closed || ShiftStatus.cancelled => null,
  };

  IconData get icon => switch (this) {
    ShiftStatus.awaitingPickup => Icons.key_outlined,
    ShiftStatus.active => Icons.play_circle_outline,
    ShiftStatus.returning => Icons.assignment_return_outlined,
    ShiftStatus.settling => Icons.schedule,
    ShiftStatus.closed => Icons.check_circle_outline,
    ShiftStatus.cancelled => Icons.cancel_outlined,
  };

  ChipTone get tone => switch (this) {
    ShiftStatus.awaitingPickup || ShiftStatus.settling => ChipTone.warning,
    ShiftStatus.active || ShiftStatus.closed => ChipTone.success,
    ShiftStatus.returning => ChipTone.brand,
    ShiftStatus.cancelled => ChipTone.danger,
  };

  /// The vehicle is photographed now.
  bool get needsPhotos =>
      this == ShiftStatus.awaitingPickup || this == ShiftStatus.returning;
}
