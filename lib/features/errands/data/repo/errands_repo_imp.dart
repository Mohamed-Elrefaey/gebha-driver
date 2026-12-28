import 'package:gebha_driver/core/networking/api_guard.dart';
import 'package:gebha_driver/core/networking/callable_client.dart';
import 'package:gebha_driver/core/networking/firestore_stream.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/errands/domain/entities/errand.dart';
import 'package:gebha_driver/features/errands/domain/entities/errand_contact.dart';
import 'package:gebha_driver/features/errands/domain/entities/live_page.dart';
import 'package:gebha_driver/features/errands/domain/entities/my_offer.dart';
import 'package:gebha_driver/features/errands/domain/entities/server_clock.dart';
import 'package:gebha_driver/features/errands/domain/repo/errands_data_source_interface.dart';
import 'package:gebha_driver/features/errands/domain/repo/errands_repo_interface.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: ErrandsRepo)
class ErrandsRepoImpl implements ErrandsRepo {
  const ErrandsRepoImpl(this._dataSource);

  final ErrandsDataSource _dataSource;

  @override
  Stream<ResultApi<LivePage<Errand>>> watchOpen({DateTime? after}) =>
      _dataSource.watchOpen(after: after).toResults('watchOpenErrands');

  @override
  Stream<ResultApi<LivePage<MyOffer>>> watchMyOffers({DateTime? after}) =>
      _dataSource.watchMyOffers(after: after).toResults('watchMyOffers');

  @override
  Stream<ResultApi<Errand?>> watchErrand(String errandId) =>
      _dataSource.watchErrand(errandId).toResults('watchErrand');

  @override
  Stream<ResultApi<MyOffer?>> watchMyOffer(String errandId) =>
      _dataSource.watchMyOffer(errandId).toResults('watchMyOffer');

  @override
  Stream<ResultApi<ErrandContact?>> watchContact(String errandId) =>
      _dataSource.watchContact(errandId).toResults('watchErrandContact');

  @override
  Future<ResultApi<void>> makeOffer(OfferForm form) => guardCallable(
    'makeOffer',
    () => _dataSource.makeOffer(form),
    fallback: 'مقدرناش نبعت العرض، جرّب تاني',
  );

  @override
  Future<ResultApi<void>> withdrawOffer(String errandId) => guardCallable(
    'withdrawOffer',
    () => _dataSource.withdrawOffer(errandId),
    fallback: 'مقدرناش نسحب العرض، جرّب تاني',
  );

  @override
  Future<ResultApi<void>> start(String errandId) => guardCallable(
    'startErrand',
    () => _dataSource.start(errandId),
    fallback: 'مقدرناش نبدأ الخدمة، جرّب تاني',
  );

  @override
  Future<ResultApi<bool>> finish(
    String errandId, {
    required String photo,
    String? note,
  }) => guardCallable(
    'finishErrand',
    () => _dataSource.finish(errandId, photo: photo, note: note),
    fallback: 'مقدرناش ننهي الخدمة، جرّب تاني',
  );

  static const String _cameraError =
      'مقدرناش نفتح الكاميرا، اتأكد إنك سمحت للتطبيق يستخدمها';

  @override
  Future<ResultApi<String?>> takePhoto() async =>
      _camera('takePhoto', _dataSource.takePhoto);

  @override
  Future<ResultApi<String?>> takeLostPhoto() =>
      _camera('takeLostPhoto', _dataSource.takeLostPhoto);

  /// The camera's errors are not network errors, so they get their own words.
  Future<ResultApi<String?>> _camera(
    String operation,
    Future<String?> Function() action,
  ) async {
    final result = await guardApi(operation, action);
    return result is AppError<String?> ? const AppError(_cameraError) : result;
  }

  @override
  Future<ResultApi<String>> uploadProof(
    String errandId,
    String filePath, {
    void Function(double progress)? onProgress,
  }) => guardApi(
    'uploadErrandProof',
    () => _dataSource.uploadProof(errandId, filePath, onProgress: onProgress),
    fallback: 'مقدرناش نرفع الصورة، جرّب تاني',
  );

  @override
  Future<ResultApi<ServerClock>> readClock() => guardCallable(
    'readServerClock',
    _dataSource.readClock,
    fallback: 'مقدرناش نعرف الوقت الفاضل',
  );
}
