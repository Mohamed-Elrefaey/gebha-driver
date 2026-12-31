import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/utils/geo_position.dart';
import 'package:gebha_driver/features/orders/domain/entities/driver_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_route.dart';
import 'package:gebha_driver/features/orders/domain/use_case/get_visited_stops_use_case.dart';
import 'package:gebha_driver/features/orders/domain/use_case/save_visited_stops_use_case.dart';
import 'package:injectable/injectable.dart';

/// The way of the driver through one order. It is planned when the order opens,
/// when the stops left change and on [refresh], and not as the driver moves, so
/// the list never changes under their finger. The state is null until then.
@injectable
class RouteCubit extends Cubit<BaseState<OrderRoute>?> {
  RouteCubit(this._getVisited, this._saveVisited) : super(null);

  final GetVisitedStopsUseCase _getVisited;
  final SaveVisitedStopsUseCase _saveVisited;

  DriverOrder? _order;
  GeoPosition? _from;
  Future<List<String>>? _reading;

  /// Null until they are read from the phone.
  List<String>? _visited;

  /// The stops of the last plan, and whether it knew where the driver was.
  List<(String, GeoPosition?, String?)>? _planned;
  bool _knewPlace = false;

  /// Call it with every new version of the order, and with the driver's place
  /// when it is known.
  Future<void> show(DriverOrder order, GeoPosition? from) async {
    _order = order;
    _from = from ?? _from;
    final saved = await (_reading ??= _getVisited(order.id));
    if (isClosed) return;
    _visited ??= saved;
    if (!_order!.status.isOpen) _forget();
    final next = planRoute(_order!, from: _from, visited: _visited!);
    final isSame =
        listEquals(_signatureOf(next), _planned) &&
        (_knewPlace || _from == null);
    if (!isSame) _emit(next);
  }

  /// Plans again from [from], or from the last known place.
  void refresh(GeoPosition? from) {
    _from = from ?? _from;
    if (_order case final order? when _visited != null) {
      _emit(planRoute(order, from: _from, visited: _visited!));
    }
  }

  /// Marks a shop as visited, or takes the mark back.
  void mark(RouteStop stop, {required bool isVisited, GeoPosition? from}) {
    final order = _order;
    final before = _visited;
    if (order == null || before == null) return;
    final visited = [
      for (final id in before)
        if (id != stop.id) id,
      if (isVisited) stop.id,
    ];
    _visited = visited;
    unawaited(_saveVisited(order.id, visited));
    refresh(from);
  }

  void _forget() {
    if (_visited!.isEmpty) return;
    _visited = const [];
    unawaited(_saveVisited(_order!.id, const []));
  }

  void _emit(OrderRoute route) {
    _planned = _signatureOf(route);
    _knewPlace = _from != null;
    emit(SuccessState(route));
  }

  /// In a fixed order, so that a better way alone does not count as a change.
  static List<(String, GeoPosition?, String?)> _signatureOf(OrderRoute route) =>
      [
        for (final stop in [...route.visited, ...route.left])
          (stop.id, stop.position, stop.orderNumber),
      ]..sort((a, b) => a.$1.compareTo(b.$1));
}
