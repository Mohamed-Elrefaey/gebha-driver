import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/utils/geo_position.dart';
import 'package:gebha_driver/features/orders/domain/entities/available_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/code_check.dart';
import 'package:gebha_driver/features/orders/domain/entities/driver_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_photo.dart';
import 'package:gebha_driver/features/orders/domain/entities/item_change.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_status.dart';
import 'package:gebha_driver/features/orders/domain/repo/orders_repo_interface.dart';
import 'package:gebha_driver/features/orders/domain/repo/visited_stops_interface.dart';
import 'package:gebha_driver/features/orders/domain/use_case/get_visited_stops_use_case.dart';
import 'package:gebha_driver/features/orders/domain/use_case/save_visited_stops_use_case.dart';
import 'package:gebha_driver/features/orders/presentation/view/map/route_map.dart';
import 'package:gebha_driver/features/orders/presentation/view_model/route_cubit.dart';
import 'package:gebha_driver/features/orders/domain/use_case/accept_order_use_case.dart';
import 'package:gebha_driver/features/orders/domain/use_case/add_delivery_proof_use_case.dart';
import 'package:gebha_driver/features/orders/domain/use_case/advance_order_use_case.dart';
import 'package:gebha_driver/features/orders/domain/use_case/confirm_delivery_use_case.dart';
import 'package:gebha_driver/features/orders/domain/use_case/propose_item_change_use_case.dart';
import 'package:gebha_driver/features/orders/domain/use_case/report_locked_code_use_case.dart';
import 'package:gebha_driver/features/orders/domain/use_case/submit_bill_use_case.dart';
import 'package:gebha_driver/features/orders/domain/use_case/take_lost_photo_use_case.dart';
import 'package:gebha_driver/features/orders/domain/use_case/take_photo_use_case.dart';
import 'package:gebha_driver/features/orders/domain/use_case/upload_order_photo_use_case.dart';
import 'package:gebha_driver/features/orders/domain/use_case/watch_available_order_use_case.dart';
import 'package:gebha_driver/features/orders/domain/use_case/watch_available_orders_use_case.dart';
import 'package:gebha_driver/features/orders/domain/use_case/watch_my_orders_use_case.dart';
import 'package:gebha_driver/features/orders/domain/use_case/watch_order_items_use_case.dart';
import 'package:gebha_driver/features/orders/domain/use_case/watch_order_use_case.dart';
import 'package:gebha_driver/features/orders/domain/use_case/withdraw_item_change_use_case.dart';
import 'package:gebha_driver/features/orders/presentation/view_model/available_order_cubit.dart';
import 'package:gebha_driver/features/orders/presentation/view_model/order_action_cubit.dart';
import 'package:gebha_driver/features/orders/presentation/view_model/order_cubit.dart';
import 'package:gebha_driver/features/orders/presentation/view_model/order_photo_cubit.dart';
import 'package:gebha_driver/features/orders/presentation/view_model/orders_board_cubit.dart';
import 'package:gebha_driver/features/tracking/domain/entities/driver_location.dart';
import 'package:gebha_driver/features/tracking/domain/entities/driver_position.dart';
import 'package:gebha_driver/features/tracking/domain/repo/tracking_repo_interface.dart';
import 'package:gebha_driver/features/tracking/domain/use_case/check_location_access_use_case.dart';
import 'package:gebha_driver/features/tracking/domain/use_case/get_position_use_case.dart';
import 'package:gebha_driver/features/tracking/domain/use_case/request_location_access_use_case.dart';
import 'package:gebha_driver/features/tracking/domain/use_case/share_position_use_case.dart';
import 'package:gebha_driver/features/tracking/domain/use_case/watch_position_use_case.dart';
import 'package:gebha_driver/features/tracking/presentation/view_model/location_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// Holds the orders as the server does, and sends every change to who listens.
class FakeOrdersRepo implements OrdersRepo {
  final _changes = StreamController<void>.broadcast(sync: true);

  List<AvailableOrder> available = [];
  Map<String, DriverOrder> mine = {};
  List<OrderItem> items = const [];

  /// Fails the lists when not null.
  String? listError;

  /// Never answers while true.
  bool isSilent = false;

  /// Fails the next actions when not null.
  String? actionError;
  final List<Object> actions = [];

  void change(void Function() edit) {
    edit();
    _changes.add(null);
  }

  Stream<ResultApi<T>> _watch<T>(T Function() read) async* {
    if (isSilent) await Completer<void>().future;
    if (listError case final error?) {
      yield AppError(error);
      return;
    }
    yield Success(read());
    yield* _changes.stream.map((_) => Success(read()));
  }

  @override
  Stream<ResultApi<List<AvailableOrder>>> watchAvailable() =>
      _watch(() => [...available]);

  @override
  Stream<ResultApi<AvailableOrder?>> watchAvailableOrder(String orderId) =>
      _watch(() => available.where((order) => order.id == orderId).firstOrNull);

  @override
  Stream<ResultApi<List<DriverOrder>>> watchMine() => _watch(
    () => [
      for (final order in mine.values)
        if (order.status.isOpen) order,
    ],
  );

  @override
  Stream<ResultApi<DriverOrder>> watchOrder(String orderId) =>
      _watch(() => mine[orderId]!);

  @override
  Stream<ResultApi<List<OrderItem>>> watchItems(String orderId) =>
      _watch(() => items);

  /// What the server does when an action succeeds.
  void Function(Object action)? onAction;

  Future<ResultApi<T>> _act<T>(Object action, T answer) async {
    actions.add(action);
    if (actionError case final error?) return AppError(error);
    onAction?.call(action);
    return Success(answer);
  }

  BillStatus billAnswer = BillStatus.open;

  @override
  Future<ResultApi<void>> accept(
    String orderId, {
    required DateTime? seenEditedAt,
  }) {
    this.seenEditedAt = seenEditedAt;
    return _act(('accept', orderId), null);
  }

  /// Of the last order that was accepted.
  DateTime? seenEditedAt;

  @override
  Future<ResultApi<void>> advance(String orderId, OrderStatus status) =>
      _act(('advance', orderId, status), null);

  /// The photo paths sent with the bills.
  final List<String> billPhotos = [];

  /// The shop of each bill, null for the whole order.
  final List<int?> billShops = [];

  @override
  Future<ResultApi<BillStatus>> submitBill(
    String orderId,
    int itemsTotal,
    String photo, {
    int? shopIndex,
  }) {
    billPhotos.add(photo);
    billShops.add(shopIndex);
    return _act(('bill', orderId, itemsTotal), billAnswer);
  }

  @override
  Future<ResultApi<void>> proposeItemChange(ItemProposal proposal) =>
      _act(proposal, null);

  @override
  Future<ResultApi<void>> withdrawItemChange(String orderId, String changeId) =>
      _act(('withdraw', orderId, changeId), null);

  CodeCheck codeAnswer = const CodeAccepted();

  @override
  Future<ResultApi<CodeCheck>> confirmDelivery(String orderId, String code) =>
      _act(('deliver', orderId, code), codeAnswer);

  @override
  Future<ResultApi<void>> addDeliveryProof(String orderId, String photo) =>
      _act(('proof', orderId, photo), null);

  @override
  Future<ResultApi<void>> reportLockedCode(String orderId) =>
      _act(('support', orderId), null);

  /// What the camera gives next, or null when the driver goes back.
  String? photo = 'photo.jpg';

  /// The photo Android kept while the app was closed.
  String? lostPhoto;

  /// Fails the next uploads when not null.
  String? uploadError;

  /// Keeps the uploads waiting when not null.
  Completer<void>? uploadGate;

  /// The local file and the Storage path of every upload that was tried.
  final List<(String, String)> uploads = [];

  @override
  Future<ResultApi<String?>> takePhoto() async => Success(photo);

  @override
  Future<ResultApi<String?>> takeLostPhoto() async {
    final lost = lostPhoto;
    lostPhoto = null;
    return Success(lost);
  }

  @override
  Future<ResultApi<String>> uploadPhoto(
    String orderId,
    OrderPhotoKind kind,
    String file, {
    void Function(double progress)? onProgress,
  }) async {
    final path = 'orders/$orderId/${kind.name}/${uploads.length}.jpg';
    uploads.add((file, path));
    onProgress?.call(0.5);
    await uploadGate?.future;
    if (uploadError case final error?) return AppError(error);
    return Success(path);
  }
}

class FakeTrackingRepo implements TrackingRepo {
  LocationAccess phoneAccess = LocationAccess.granted;

  /// What the driver chooses when asked.
  LocationAccess answer = LocationAccess.granted;
  int requests = 0;
  ResultApi<DriverPosition> position = Success(at(0, 30.46, 31.18));
  StreamController<ResultApi<DriverPosition>>? positions;
  ResultApi<void> shareResult = const Success(null);
  final List<(Set<String>, DriverPosition)> shared = [];

  bool get isWatching => positions?.hasListener ?? false;

  static DriverPosition at(int seconds, double latitude, double longitude) =>
      DriverPosition(
        place: GeoPosition(latitude, longitude),
        at: DateTime(2026).add(Duration(seconds: seconds)),
      );

  @override
  Future<LocationAccess> access() async => phoneAccess;

  @override
  Future<LocationAccess> requestAccess() async {
    requests++;
    return phoneAccess = answer;
  }

  @override
  Future<ResultApi<DriverPosition>> currentPosition() async => position;

  @override
  Stream<ResultApi<DriverPosition>> watchPosition() =>
      (positions = StreamController(sync: true)).stream;

  @override
  Future<ResultApi<void>> share(
    Set<String> orderIds,
    DriverPosition position,
  ) async {
    shared.add((orderIds, position));
    return shareResult;
  }
}

LocationCubit locationCubitOf(TrackingRepo repo) => LocationCubit(
  CheckLocationAccessUseCase(repo),
  RequestLocationAccessUseCase(repo),
  GetPositionUseCase(repo),
  WatchPositionUseCase(repo),
  SharePositionUseCase(repo),
);

class FakeVisitedStops implements VisitedStops {
  final Map<String, List<String>> saved = {};

  @override
  Future<List<String>> read(String orderId) async => saved[orderId] ?? const [];

  @override
  Future<void> save(String orderId, List<String> stopIds) async =>
      saved[orderId] = stopIds;
}

/// Records what the map would draw.
class FakeRouteMap implements RouteMap {
  @override
  bool isAvailable = true;

  List<RouteMarker> stops = const [];
  ValueListenable<GeoPosition?>? driver;

  @override
  Widget build({
    required List<RouteMarker> stops,
    required ValueListenable<GeoPosition?> driver,
  }) {
    this
      ..stops = stops
      ..driver = driver;
    return const Placeholder();
  }
}

void registerOrders(
  OrdersRepo orders,
  TrackingRepo tracking,
  VisitedStops visitedStops,
  RouteMap map,
) {
  serviceLocator
    ..registerSingleton<RouteMap>(map)
    ..registerFactory(
      () => RouteCubit(
        GetVisitedStopsUseCase(visitedStops),
        SaveVisitedStopsUseCase(visitedStops),
      ),
    )
    ..registerFactory(
      () => OrdersBoardCubit(
        WatchAvailableOrdersUseCase(orders),
        WatchMyOrdersUseCase(orders),
      ),
    )
    ..registerFactory(
      () => AvailableOrderCubit(WatchAvailableOrderUseCase(orders)),
    )
    ..registerFactory(
      () =>
          OrderCubit(WatchOrderUseCase(orders), WatchOrderItemsUseCase(orders)),
    )
    ..registerFactory(
      () => OrderActionCubit(
        AcceptOrderUseCase(orders),
        AdvanceOrderUseCase(orders),
        SubmitBillUseCase(orders),
        ProposeItemChangeUseCase(orders),
        WithdrawItemChangeUseCase(orders),
        ConfirmDeliveryUseCase(orders),
        ReportLockedCodeUseCase(orders),
      ),
    )
    ..registerFactory(
      () => OrderPhotoCubit(
        TakePhotoUseCase(orders),
        TakeLostPhotoUseCase(orders),
        UploadOrderPhotoUseCase(orders),
        AddDeliveryProofUseCase(orders),
      ),
    )
    ..registerLazySingleton(
      () => locationCubitOf(tracking),
      dispose: (cubit) => cubit.close(),
    );
}
