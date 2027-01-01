import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:gebha_driver/core/networking/firestore_stream.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/utils/request_id.dart';
import 'package:gebha_driver/features/fleet/data/repo/fleet_errors.dart';
import 'package:gebha_driver/features/fleet/domain/repo/shift_code_data_source_interface.dart';
import 'package:gebha_driver/features/fleet/domain/repo/shift_code_repo_interface.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: ShiftCodeRepo)
class ShiftCodeRepoImpl implements ShiftCodeRepo {
  ShiftCodeRepoImpl(this._dataSource);

  final ShiftCodeDataSource _dataSource;

  /// The code that is being tried, with its request. The server may have used the
  /// code while its answer was lost, and only the same request gets it again. It
  /// stays when the screen is closed, and is never saved.
  ({String code, String requestId})? _attempt;

  @override
  Stream<ResultApi<bool>> watchEnabled() =>
      _dataSource.watchEnabled().toResults('watchFleetEnabled');

  @override
  Future<ResultApi<void>> signIn(String code) =>
      guardFleet('redeemShiftCode', () async {
        var attempt = _attempt;
        if (attempt == null || attempt.code != code) {
          attempt = _attempt = (code: code, requestId: newRequestId());
        }
        final token = await _dataSource.redeem(
          code,
          requestId: attempt.requestId,
        );
        await _dataSource.signIn(token);
        _attempt = null;
      }, fallback: texts.errorSignIn);
}
