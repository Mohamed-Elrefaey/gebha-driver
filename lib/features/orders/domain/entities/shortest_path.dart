import 'package:gebha_driver/core/utils/geo_position.dart';

/// Up to this many stops, every order of them is tried.
const int _mostTried = 7;

/// The order in which to visit [stops], as their indexes, so that the whole way
/// from [from] through all of them to [to] is the shortest in straight lines.
/// Without [from] or [to] the way starts or ends at any stop.
///
/// It is exact up to seven stops. Above that it is a good order, not always the
/// best one.
List<int> shortestPath(
  List<GeoPosition> stops, {
  GeoPosition? from,
  GeoPosition? to,
}) {
  final map = _Distances(stops, from, to);
  return stops.length <= _mostTried ? _tryAll(map) : _improve(map);
}

/// In metres, in straight lines.
double pathLength(List<GeoPosition> path) {
  var length = 0.0;
  for (var i = 1; i < path.length; i++) {
    length += path[i - 1].metersTo(path[i]);
  }
  return length;
}

class _Distances {
  _Distances(List<GeoPosition> stops, GeoPosition? from, GeoPosition? to)
    : between = [
        for (final a in stops) [for (final b in stops) a.metersTo(b)],
      ],
      fromStart = [for (final stop in stops) from?.metersTo(stop) ?? 0],
      toEnd = [for (final stop in stops) to?.metersTo(stop) ?? 0];

  final List<List<double>> between;
  final List<double> fromStart;
  final List<double> toEnd;

  int get count => fromStart.length;

  double lengthOf(List<int> path) {
    if (path.isEmpty) return 0;
    var length = fromStart[path.first] + toEnd[path.last];
    for (var i = 1; i < path.length; i++) {
      length += between[path[i - 1]][path[i]];
    }
    return length;
  }
}

List<int> _tryAll(_Distances map) {
  var best = <int>[];
  var shortest = double.infinity;
  final path = <int>[];

  void visit(double length) {
    if (length >= shortest) return;
    if (path.length == map.count) {
      final whole = map.lengthOf(path);
      if (whole < shortest) {
        shortest = whole;
        best = [...path];
      }
      return;
    }
    for (var next = 0; next < map.count; next++) {
      if (path.contains(next)) continue;
      final step = path.isEmpty
          ? map.fromStart[next]
          : map.between[path.last][next];
      path.add(next);
      visit(length + step);
      path.removeLast();
    }
  }

  visit(0);
  return best;
}

/// The nearest stop each time, started from every stop, then every part that is
/// shorter the other way around is turned.
List<int> _improve(_Distances map) {
  var best = <int>[];
  var shortest = double.infinity;
  for (var first = 0; first < map.count; first++) {
    final path = _turnParts(map, _nearestEachTime(map, first));
    final length = map.lengthOf(path);
    if (length < shortest) {
      shortest = length;
      best = path;
    }
  }
  return best;
}

List<int> _nearestEachTime(_Distances map, int first) {
  final path = [first];
  final left = {for (var i = 0; i < map.count; i++) i}..remove(first);
  while (left.isNotEmpty) {
    final near = map.between[path.last];
    final next = left.reduce((a, b) => near[b] < near[a] ? b : a);
    left.remove(next);
    path.add(next);
  }
  return path;
}

List<int> _turnParts(_Distances map, List<int> start) {
  // Less is only rounding, and could go on forever.
  const leastGain = 0.01;
  var path = start;
  var length = map.lengthOf(path);
  var isBetter = true;
  while (isBetter) {
    isBetter = false;
    for (var i = 0; i < path.length - 1; i++) {
      for (var j = i + 1; j < path.length; j++) {
        final turned = [
          ...path.take(i),
          ...path.sublist(i, j + 1).reversed,
          ...path.skip(j + 1),
        ];
        final next = map.lengthOf(turned);
        if (next < length - leastGain) {
          path = turned;
          length = next;
          isBetter = true;
        }
      }
    }
  }
  return path;
}
