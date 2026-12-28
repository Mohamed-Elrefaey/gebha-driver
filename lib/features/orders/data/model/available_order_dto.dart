import 'dart:developer';

import 'package:gebha_driver/features/orders/data/model/order_fields.dart';
import 'package:gebha_driver/features/orders/domain/entities/available_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_type.dart';

/// Reads `availableOrders/{id}`.
abstract final class AvailableOrderDto {
  /// Null for an order this app version cannot read.
  static AvailableOrder? fromMap(String id, Map<String, dynamic> data) {
    final type = OrderType.values.asNameMap()[data['type']];
    final number = data['number'];
    if (type == null || number is! int) {
      log('Skipped unreadable available order $id');
      return null;
    }
    return AvailableOrder(
      id: id,
      number: number,
      type: type,
      pickup: OrderFields.position(data['pickupLocation']),
      title: OrderFields.text(data['title']),
      description: OrderFields.text(data['description']),
      pickupAddress: OrderFields.text(data['pickupAddress']),
      shops: OrderFields.shops(data['shops']),
      itemCount: OrderFields.amount(data['itemCount']),
      budget: OrderFields.amount(data['budget']),
      itemsTotal: OrderFields.amount(data['itemsTotal']),
      isStorePaid: data['costMode'] == 'paid',
      deliveryFee: OrderFields.amount(data['deliveryFee']),
      distanceMeters: OrderFields.amount(data['distanceMeters']),
      createdAt: OrderFields.time(data['createdAt']),
    );
  }
}
