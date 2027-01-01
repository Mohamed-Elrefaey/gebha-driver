/// The parts of a score, named as the server names them.
enum ScorePart { punctuality, rating, speed, acceptance }

/// A month of the driver, as the server scored it.
class DriverScore {
  const DriverScore({
    required this.month,
    required this.orders,
    required this.parts,
    this.score,
    this.bonus,
  });

  /// `YYYY-MM`.
  final String month;
  final int orders;

  /// Each part in percent, or null for one that had nothing to measure.
  final Map<ScorePart, int?> parts;

  /// Out of 100. Null when there was too little to score.
  final int? score;

  /// In piasters. Null until the management approves it.
  final int? bonus;
}
