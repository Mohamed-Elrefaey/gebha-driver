import 'package:gebha_driver/core/l10n/app_texts.dart';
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
          Success() => AppError(texts.errorOrderNotFound),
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
  Future<ResultApi<void>> accept(
    String orderId, {
    required DateTime? seenEditedAt,
  }) => guardCallable(
    'acceptOrder',
    () => _dataSource.accept(orderId, seenEditedAt: seenEditedAt),
    fallback: texts.errorAcceptOrder,
  );

  @override
  Future<ResultApi<void>> advance(String orderId, OrderStatus status) =>
      guardCallable(
        'advanceOrder',
        () => _dataSource.advance(orderId, status),
        fallback: texts.errorAdvanceOrder,
      );

  @override
  Future<ResultApi<BillStatus>> submitBill(
    String orderId,
    int itemsTotal,
    String photo, {
    int? shopIndex,
  }) => guardCallable(
    'submitBill',
    () => _dataSource.submitBill(
      orderId,
      itemsTotal,
      photo,
      shopIndex: shopIndex,
    ),
    fallback: texts.errorSubmitBill,
  );

  @override
  Future<ResultApi<void>> proposeItemChange(ItemProposal proposal) =>
      guardCallable(
        'proposeItemChange',
        () => _dataSource.proposeItemChange(proposal),
        fallback: texts.errorProposeChange,
      );

  @override
  Future<ResultApi<void>> withdrawItemChange(String orderId, String changeId) =>
      guardCallable(
        'withdrawItemChange',
        () => _dataSource.withdrawItemChange(orderId, changeId),
        fallback: texts.errorWithdrawChange,
      );

  @override
  Future<ResultApi<CodeCheck>> confirmDelivery(String orderId, String code) =>
      guardCallable(
        'confirmDelivery',
        () => _dataSource.confirmDelivery(orderId, code),
        fallback: texts.errorConfirmDelivery,
      );

  @override
  Future<ResultApi<void>> addDeliveryProof(String orderId, String photo) =>
      guardCallable(
        'addDeliveryProof',
        () => _dataSource.addDeliveryProof(orderId, photo),
        fallback: texts.errorAddProof,
      );

  @override
  Future<ResultApi<void>> reportLockedCode(String orderId) => guardCallable(
    'reportLockedCode',
    () => _dataSource.reportLockedCode(orderId),
    fallback: texts.errorTellSupport,
  );

  static String get _cameraError => texts.errorCameraNotOpened;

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
    fallback: texts.errorPhotoNotUploaded,
  );
}
