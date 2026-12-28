import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/account/domain/entities/driver_profile.dart';

abstract interface class AccountRepo {
  Stream<ResultApi<DriverProfile>> watchProfile();
}
