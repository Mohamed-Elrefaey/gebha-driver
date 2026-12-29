import 'package:gebha_driver/core/l10n/app_texts.dart';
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
}
