import 'package:gebha_driver/core/networking/result_api.dart';

abstract interface class ShiftCodeRepo {
  /// Whether Gebha's own drivers may sign in, live.
  Stream<ResultApi<bool>> watchEnabled();

  Future<ResultApi<void>> signIn(String code);
}
