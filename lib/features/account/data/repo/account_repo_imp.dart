import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:gebha_driver/core/networking/api_guard.dart';
import 'package:gebha_driver/core/networking/firestore_stream.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/account/domain/entities/driver_profile.dart';
import 'package:gebha_driver/features/account/domain/repo/account_data_source_interface.dart';
import 'package:gebha_driver/features/account/domain/repo/account_repo_interface.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: AccountRepo)
class AccountRepoImpl implements AccountRepo {
  const AccountRepoImpl(this._dataSource);

  final AccountDataSource _dataSource;

  @override
  Stream<ResultApi<DriverProfile>> watchProfile() => _dataSource
      .watchProfile()
      .toResults('watchProfile')
      .map(
        (result) => switch (result) {
          Success(data: final profile?) => Success(profile),
          Success() => AppError(texts.errorSignInToSeeAccount),
          AppError(:final messageError, :final type) => AppError(
            messageError,
            type: type,
          ),
        },
      );

  @override
  Future<ResultApi<void>> setNewOrders({required bool isOn}) async {
    final result = await guardApi(
      'setNewOrders',
      () => _dataSource.setNewOrders(isOn: isOn),
      fallback: texts.errorSaveChoice,
      timeout: serverTimeout,
    );
    return switch (result) {
      // Offline: Firestore has kept the change and sends it by itself later.
      AppError(type: AppErrorType.timeout) => const Success(null),
      _ => result,
    };
  }

  @override
  Future<ResultApi<String?>> takePhoto({required bool fromGallery}) async {
    final result = await guardApi(
      'takeProfilePhoto',
      () => _dataSource.takePhoto(fromGallery: fromGallery),
    );
    return result is AppError<String?>
        ? AppError(fromGallery ? texts.errorOpenGallery : texts.errorOpenCamera)
        : result;
  }

  @override
  Future<ResultApi<void>> setPhoto(String filePath) => guardApi(
    'setPhoto',
    () => _dataSource.setPhoto(filePath),
    fallback: texts.errorSavePhoto,
  );

  @override
  Future<ResultApi<void>> removePhoto() => guardApi(
    'removePhoto',
    _dataSource.removePhoto,
    fallback: texts.errorRemovePhoto,
  );
}
