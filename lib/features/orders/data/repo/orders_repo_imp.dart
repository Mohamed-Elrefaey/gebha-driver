import 'package:gebha_driver/core/networking/api_guard.dart';
import 'package:gebha_driver/core/networking/callable_client.dart';
import 'package:gebha_driver/core/networking/firestore_stream.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/orders/domain/entities/available_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/code_check.dart';
import 'package:gebha_driver/features/orders/domain/entities/driver_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/item_change.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_photo.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_status.dart';
import 'package:gebha_driver/features/orders/domain/repo/orders_data_source_interface.dart';
import 'package:gebha_driver/features/orders/domain/repo/orders_repo_interface.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: OrdersRepo)
class OrdersRepoImpl implements OrdersRepo {
  const OrdersRepoImpl(this._dataSource);

  final OrdersDataSource _dataSource;

  @override
  Stream<ResultApi<List<AvailableOrder>>> watchAvailable() =>
      _dataSource.watchAvailable().toResults('watchAvailable');

  @override
  Stream<ResultApi<AvailableOrder?>> watchAvailableOrder(String orderId) =>
      _dataSource.watchAvailableOrder(orderId).toResults('watchAvailableOrder');

  @override
  Stream<ResultApi<List<DriverOrder>>> watchMine() =>
      _dataSource.watchMine().toResults('watchMine');

  @override
  Stream<ResultApi<DriverOrder>> watchOrder(String orderId) => _dataSource
      .watchOrder(orderId)
      .toResults('watchOrder')
      .map(
        (result) => switch (result) {
          Success(data: final order?) => Success(order),
          Success() => const AppError('مش لاقيين الطلب ده'),
          AppError(:final messageError, :final type) => AppError(
            messageError,
            type: type,
          ),
        },
      );

  @override
  Stream<ResultApi<List<OrderItem>>> watchItems(String orderId) =>
      _dataSource.watchItems(orderId).toResults('watchItems');

  @override
  Future<ResultApi<void>> accept(String orderId) => guardCallable(
    'acceptOrder',
    () => _dataSource.accept(orderId),
    fallback: 'مقدرناش نقبل الطلب، جرّب تاني',
  );

  @override
  Future<ResultApi<void>> advance(String orderId, OrderStatus status) =>
      guardCallable(
        'advanceOrder',
        () => _dataSource.advance(orderId, status),
        fallback: 'مقدرناش نغيّر حالة الطلب، جرّب تاني',
      );

  @override
  Future<ResultApi<BillStatus>> submitBill(
    String orderId,
    int itemsTotal,
    String photo,
  ) => guardCallable(
    'submitBill',
    () => _dataSource.submitBill(orderId, itemsTotal, photo),
    fallback: 'مقدرناش نبعت الحساب، جرّب تاني',
  );

  @override
  Future<ResultApi<void>> proposeItemChange(ItemProposal proposal) =>
      guardCallable(
        'proposeItemChange',
        () => _dataSource.proposeItemChange(proposal),
        fallback: 'مقدرناش نبعت الاقتراح، جرّب تاني',
      );

  @override
  Future<ResultApi<void>> withdrawItemChange(String orderId, String changeId) =>
      guardCallable(
        'withdrawItemChange',
        () => _dataSource.withdrawItemChange(orderId, changeId),
        fallback: 'مقدرناش نسحب الاقتراح، جرّب تاني',
      );

  @override
  Future<ResultApi<CodeCheck>> confirmDelivery(String orderId, String code) =>
      guardCallable(
        'confirmDelivery',
        () => _dataSource.confirmDelivery(orderId, code),
        fallback: 'مقدرناش نأكّد التسليم، جرّب تاني',
      );

  @override
  Future<ResultApi<void>> addDeliveryProof(String orderId, String photo) =>
      guardCallable(
        'addDeliveryProof',
        () => _dataSource.addDeliveryProof(orderId, photo),
        fallback: 'مقدرناش نضيف الصورة للطلب، جرّب تاني',
      );

  @override
  Future<ResultApi<void>> reportLockedCode(String orderId) => guardCallable(
    'reportLockedCode',
    () => _dataSource.reportLockedCode(orderId),
    fallback: 'مقدرناش نبلّغ الدعم، جرّب تاني',
  );

  static const String _cameraError =
      'الكاميرا مافتحتش، اتأكد إنك سامح للتطبيق يستخدمها';

  @override
  Future<ResultApi<String?>> takePhoto() =>
      guardApi('takePhoto', _dataSource.takePhoto, fallback: _cameraError);

  @override
  Future<ResultApi<String?>> takeLostPhoto() => guardApi(
    'takeLostPhoto',
    _dataSource.takeLostPhoto,
    fallback: _cameraError,
  );

  @override
  Future<ResultApi<String>> uploadPhoto(
    String orderId,
    OrderPhotoKind kind,
    String file, {
    void Function(double progress)? onProgress,
  }) => guardApi(
    'uploadPhoto',
    () => _dataSource.uploadPhoto(orderId, kind, file, onProgress: onProgress),
    fallback: 'الصورة مااترفعتش، جرّب تاني',
  );
}
