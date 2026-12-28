import 'package:gebha_driver/features/tracking/domain/entities/driver_position.dart';

abstract interface class TrackingDataSource {
  Future<void> save(String orderId, DriverPosition position);
}
