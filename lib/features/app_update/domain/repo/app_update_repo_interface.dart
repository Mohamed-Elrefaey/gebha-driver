import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/app_update/domain/entities/app_update.dart';

abstract interface class AppUpdateRepo {
  Future<ResultApi<AppUpdate>> check();

  /// Ends when the update is ready for the next start.
  Future<ResultApi<AppUpdate>> download();
}
