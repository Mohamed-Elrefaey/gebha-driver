import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gebha_driver/core/constants/backend_names.dart';
import 'package:gebha_driver/core/networking/callable_client.dart';
import 'package:gebha_driver/core/photos/photo_camera.dart';
import 'package:gebha_driver/core/photos/photo_uploader.dart';
import 'package:gebha_driver/core/utils/request_id.dart';
import 'package:gebha_driver/features/orders/data/model/available_order_dto.dart';
import 'package:gebha_driver/features/orders/data/model/driver_order_dto.dart';
import 'package:gebha_driver/features/orders/domain/entities/available_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/code_check.dart';
import 'package:gebha_driver/features/orders/domain/entities/driver_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/item_change.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_photo.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_status.dart';
import 'package:gebha_driver/features/orders/domain/repo/orders_data_source_interface.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: OrdersDataSource)
class FirebaseOrdersDataSource implements OrdersDataSource {
  const FirebaseOrdersDataSource(
    this._auth,
    this._firestore,
    this._functions,
    this._camera,
    this._uploader,
  );

  /// The most that the rules allow in one query.
  static const int _pageSize = 50;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final CallableClient _functions;
  final PhotoCamera _camera;
  final PhotoUploader _uploader;

  CollectionReference<Map<String, dynamic>> get _available =>
      _firestore.collection(FirestoreCollections.availableOrders);
  CollectionReference<Map<String, dynamic>> get _orders =>
      _firestore.collection(FirestoreCollections.orders);

  @override
  Stream<List<AvailableOrder>> watchAvailable() => _available
      .orderBy(FirestoreFields.createdAt)
      .limit(_pageSize)
      .snapshots()
      .map(
        (snapshot) => [
          for (final order in snapshot.docs)
            ?AvailableOrderDto.fromMap(order.id, order.data()),
        ],
      );

  @override
  Stream<AvailableOrder?> watchAvailableOrder(String orderId) =>
      _available.doc(orderId).snapshots().map((order) {
        final data = order.data();
        return data == null ? null : AvailableOrderDto.fromMap(order.id, data);
      });

  @override
  Stream<List<DriverOrder>> watchMine() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value(const []);
    return _orders
        .where(FirestoreFields.driverId, isEqualTo: uid)
        .where(
          FirestoreFields.status,
          whereIn: [
            for (final status in OrderStatus.values)
              if (status.isOpen) status.name,
          ],
        )
        .limit(_pageSize)
        .snapshots()
        .map(
          (snapshot) => [
            for (final order in snapshot.docs)
              ?DriverOrderDto.fromMap(order.id, order.data()),
          ],
        );
  }

  @override
  Stream<DriverOrder?> watchOrder(String orderId) =>
      _orders.doc(orderId).snapshots().map((order) {
        final data = order.data();
        return data == null ? null : DriverOrderDto.fromMap(order.id, data);
      });

  @override
  Stream<List<OrderItem>> watchItems(String orderId) => _orders
      .doc(orderId)
      .collection(FirestoreCollections.items)
      .snapshots()
      .map(
        (snapshot) => [
          for (final item in snapshot.docs)
            ?DriverOrderDto.itemFromMap(item.id, item.data()),
        ],
      );

  @override
  Future<void> accept(String orderId, {required DateTime? seenEditedAt}) =>
      _call('acceptOrder', orderId, {
        // Null says that it was never edited.
        'seenEditedAt': seenEditedAt?.millisecondsSinceEpoch,
      });

  @override
  Future<void> advance(String orderId, OrderStatus status) =>
      _call('advanceOrder', orderId, {'status': status.name});

  @override
  Future<BillStatus> submitBill(
    String orderId,
    int itemsTotal,
    String photo, {
    int? shopIndex,
  }) async {
    final answer = await _call('submitBill', orderId, {
      'itemsTotal': itemsTotal,
      'photo': photo,
      'shopIndex': ?shopIndex,
    });
    return BillStatus.values.byName(answer['billStatus'] as String);
  }

  @override
  Future<void> proposeItemChange(ItemProposal proposal) =>
      _call('proposeItemChange', proposal.orderId, {
        'requestId': proposal.requestId,
        'itemId': proposal.itemId,
        'name': proposal.name,
        'quantity': proposal.quantity,
        'price': ?proposal.price,
        'note': ?proposal.note,
      });

  @override
  Future<void> withdrawItemChange(String orderId, String changeId) => _call(
    'respondToItemChange',
    orderId,
    {'changeId': changeId, 'approves': false},
  );

  @override
  Future<CodeCheck> confirmDelivery(String orderId, String code) async {
    try {
      await _call('confirmDelivery', orderId, {'code': code});
      return const CodeAccepted();
    } catch (error) {
      final details = callableDetails(error);
      return switch (details?['reason']) {
        'code-locked' => const CodeRefused(0),
        'wrong-code' when details?['attemptsLeft'] is int => CodeRefused(
          details!['attemptsLeft'] as int,
        ),
        _ => throw error,
      };
    }
  }

  @override
  Future<void> addDeliveryProof(String orderId, String photo) =>
      _call('addDeliveryProof', orderId, {'photo': photo});

  @override
  Future<void> reportLockedCode(String orderId) async {
    try {
      await _call('createComplaint', orderId, {
        'requestId': newRequestId(),
        'category': 'other',
        'description':
            'كود التسليم اتقفل بعد محاولات كتير، ومش قادر أسلّم الطلب.',
      });
    } catch (error) {
      // The support already has it.
      if (callableDetails(error)?['reason'] != 'duplicate-complaint') rethrow;
    }
  }

  @override
  Future<String?> takePhoto() => _camera.take();

  @override
  Future<String?> takeLostPhoto() => _camera.takeLost();

  @override
  Future<String> uploadPhoto(
    String orderId,
    OrderPhotoKind kind,
    String file, {
    void Function(double progress)? onProgress,
  }) async {
    // A path is written only once, so every try gets its own.
    final path = StoragePaths.orderPhoto(
      orderId,
      kind: kind.name,
      name: newRequestId(),
    );
    await _uploader.upload(
      filePath: file,
      storagePath: path,
      onProgress: onProgress,
    );
    return path;
  }

  Future<Map<String, dynamic>> _call(
    String name,
    String orderId,
    Map<String, Object?> data,
  ) => _functions.call(name, {'orderId': orderId, ...data}, requestId: orderId);
}
