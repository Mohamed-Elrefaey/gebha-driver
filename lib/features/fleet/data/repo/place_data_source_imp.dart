import 'package:gebha_driver/core/networking/callable_client.dart';
import 'package:gebha_driver/core/utils/request_id.dart';
import 'package:gebha_driver/features/fleet/data/model/vehicle_point_dto.dart';
import 'package:gebha_driver/features/fleet/domain/entities/vehicle_point.dart';
import 'package:gebha_driver/features/fleet/domain/repo/place_data_source_interface.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: PlaceDataSource)
class FirebasePlaceDataSource implements PlaceDataSource {
  const FirebasePlaceDataSource(this._client);

  final CallableClient _client;

  @override
  Future<Duration> readClockDifference() async {
    final sent = DateTime.now();
    final watch = Stopwatch()..start();
    final answer = await _client.call(
      'serverTime',
      const {},
      requestId: 'serverTime',
    );
    if (answer['now'] case final num now) {
      // The server answered about halfway through the call.
      return DateTime.fromMillisecondsSinceEpoch(now.toInt())
          .difference(sent.add(watch.elapsed ~/ 2));
    }
    throw const FormatException('serverTime answered without the time');
  }

  @override
  Future<Duration> report(VehiclePoint point) async {
    final answer = await _client.call(
      'reportPlace',
      VehiclePointDto.toMap(point),
      requestId: newRequestId(),
    );
    if (answer['pointSeconds'] case final num seconds when seconds > 0) {
      return Duration(seconds: seconds.toInt());
    }
    throw const FormatException('reportPlace answered without pointSeconds');
  }

  @override
  Future<void> saveHour(String hour, List<VehiclePoint> points) =>
      _client.call('saveTrackHour', {
        'hour': hour,
        'points': [
          for (final point in points)
            VehiclePointDto.toMap(point)..remove('heading'),
        ],
      }, requestId: newRequestId());
}
