import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';

/// How far the work on the phone got.
class ShiftSending {
  const ShiftSending({this.work, this.problem, this.isSending = false});

  /// Null when nothing waits.
  final ShiftWork? work;

  /// Why the last try stopped, for example without a network.
  final String? problem;
  final bool isSending;
}
