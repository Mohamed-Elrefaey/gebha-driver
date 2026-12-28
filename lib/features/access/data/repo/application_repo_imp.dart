import 'package:gebha_driver/core/networking/firestore_stream.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/access/domain/entities/driver_application.dart';
import 'package:gebha_driver/features/access/domain/repo/application_data_source_interface.dart';
import 'package:gebha_driver/features/access/domain/repo/application_repo_interface.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: ApplicationRepo)
class ApplicationRepoImpl implements ApplicationRepo {
  const ApplicationRepoImpl(this._dataSource);

  final ApplicationDataSource _dataSource;

  @override
  Stream<ResultApi<DriverApplication>> watchApplication() =>
      _dataSource.watchApplication().toResults('watchApplication');
}
