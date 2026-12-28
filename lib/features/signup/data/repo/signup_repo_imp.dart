import 'package:gebha_driver/core/networking/api_guard.dart';
import 'package:gebha_driver/core/networking/callable_client.dart';
import 'package:gebha_driver/core/networking/firestore_stream.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/signup/domain/entities/driver_application.dart';
import 'package:gebha_driver/features/signup/domain/repo/signup_data_source_interface.dart';
import 'package:gebha_driver/features/signup/domain/repo/signup_photo_data_source_interface.dart';
import 'package:gebha_driver/features/signup/domain/repo/signup_repo_interface.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: SignupRepo)
class SignupRepoImpl implements SignupRepo {
  const SignupRepoImpl(this._dataSource, this._photos);

  final SignupDataSource _dataSource;
  final SignupPhotoDataSource _photos;

  @override
  Stream<ResultApi<DriverApplication>> watchApplication() =>
      _dataSource.watchApplication().toResults('watchApplication');

  @override
  Future<ResultApi<void>> saveStep(SignupStep step) =>
      _save('saveStep', () => _dataSource.saveStep(step));

  @override
  Future<ResultApi<void>> saveName(String name) =>
      _save('saveName', () => _dataSource.saveName(name));

  @override
  Future<ResultApi<void>> saveVehicle(DriverVehicle vehicle) =>
      _save('saveVehicle', () => _dataSource.saveVehicle(vehicle));

  @override
  Future<ResultApi<void>> savePlateNumber(String plateNumber) =>
      _save('savePlateNumber', () => _dataSource.savePlateNumber(plateNumber));

  Future<ResultApi<void>> _save(
    String operation,
    Future<void> Function() action,
  ) => guardApi(
    operation,
    action,
    fallback: 'مقدرناش نحفظ بياناتك، جرّب تاني',
    timeout: serverTimeout,
  );

  @override
  Future<ResultApi<String?>> takePhoto(DriverDocument document) => guardApi(
    'takePhoto',
    () => _photos.take(_dataSource.userId, document),
    fallback:
        'الكاميرا مفتحتش. اتأكد من إعدادات الموبايل إنك سامح للتطبيق بيها',
  );

  @override
  Future<ResultApi<(DriverDocument, String)?>> takeLostPhoto() =>
      guardApi('takeLostPhoto', () => _photos.takeLost(_dataSource.userId));

  @override
  Future<ResultApi<void>> uploadPhoto(
    DriverDocument document,
    String filePath, {
    required void Function(double progress) onProgress,
  }) => guardApi('uploadPhoto', () async {
    final path = await _photos.upload(
      _dataSource.userId,
      document,
      filePath,
      onProgress: onProgress,
    );
    await _dataSource.saveDocument(document, path).timeout(serverTimeout);
  }, fallback: 'الصورة متترفعتش، جرّب تاني');

  @override
  Future<ResultApi<Set<ApplicationItem>>> submit() =>
      guardCallable('submitDriverApplication', () async {
        try {
          await _dataSource.submit();
          return const {};
        } catch (error) {
          final missing = _missingIn(callableDetails(error));
          if (missing.isEmpty) rethrow;
          return missing;
        }
      }, fallback: 'مقدرناش نبعت طلبك، جرّب تاني');

  static Set<ApplicationItem> _missingIn(Map<String, dynamic>? details) =>
      switch (details) {
        {
          'reason': 'application-incomplete',
          'missing': final List<Object?> names,
        } =>
          {for (final name in names) ?ApplicationItem.values.asNameMap()[name]},
        _ => const {},
      };
}
