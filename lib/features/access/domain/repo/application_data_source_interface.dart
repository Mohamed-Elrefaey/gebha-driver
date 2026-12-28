import 'package:gebha_driver/features/access/domain/entities/driver_application.dart';

abstract interface class ApplicationDataSource {
  Stream<DriverApplication> watchApplication();
}
