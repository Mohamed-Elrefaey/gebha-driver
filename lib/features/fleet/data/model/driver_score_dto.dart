import 'package:gebha_driver/features/fleet/domain/entities/driver_score.dart';

/// Reads the answer of `getMyScores`, see `docs/fleet_api_c.md` of the gebha
/// repo.
abstract final class DriverScoreDto {
  static List<DriverScore> fromAnswer(Map<String, dynamic> answer) => [
    for (final score in answer['scores'] as List) _score(score as Map),
  ];

  static DriverScore _score(Map<Object?, Object?> map) {
    final details = map['details'];
    return DriverScore(
      month: map['month']! as String,
      orders: (map['orders'] as num?)?.toInt() ?? 0,
      score: (map['score'] as num?)?.round(),
      bonus: (map['bonus'] as num?)?.toInt(),
      parts: {
        for (final part in ScorePart.values)
          part: switch (details) {
            final Map<Object?, Object?> details => switch (details[part.name]) {
              {'percent': final num percent} => percent.round(),
              _ => null,
            },
            _ => null,
          },
      },
    );
  }
}
