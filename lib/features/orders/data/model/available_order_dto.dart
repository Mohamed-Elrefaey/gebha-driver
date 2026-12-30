import 'dart:developer';

import 'package:gebha_driver/core/constants/backend_names.dart';
import 'package:gebha_driver/features/orders/data/model/order_fields.dart';
import 'package:gebha_driver/features/orders/domain/entities/available_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_type.dart';

/// Reads `availableOrders/{id}`.
abstract final class AvailableOrderDto {
  /// Null for an order this app version cannot read.
  static AvailableOrder? fromMap(String id, Map<String, dynamic> data) {
    final type = OrderType.values.asNameMap()[data[FirestoreFields.type]];
    final number = data[FirestoreFields.number];
    if (type == null || number is! int) {
      log('Skipped unreadable available order $id');
      return null;
    }
    return AvailableOrder(
      id: id,
      number: number,
      type: type,
      pickup: OrderFields.position(data[FirestoreFields.pickupLocation]),
      title: OrderFields.text(data[FirestoreFields.title]),
      description: OrderFields.text(data[FirestoreFields.description]),
      pickupAddress: OrderFields.text(data[FirestoreFields.pickupAddress]),
      shops: OrderFields.shops(data[FirestoreFields.shops]),
      itemCount: OrderFields.amount(data[FirestoreFields.itemCount]),
      budget: OrderFields.amount(data[FirestoreFields.budget]),
      itemsTotal: OrderFields.amount(data[FirestoreFields.itemsTotal]),
      isStorePaid: data[FirestoreFields.costMode] == 'paid',
      deliveryFee: OrderFields.amount(data[FirestoreFields.deliveryFee]),
      outstandingFee: OrderFields.amount(data[FirestoreFields.outstandingFee]),
      distanceMeters: OrderFields.amount(data[FirestoreFields.distanceMeters]),
      createdAt: OrderFields.time(data[FirestoreFields.createdAt]),
      editedAt: OrderFields.time(data[FirestoreFields.editedAt]),
    );
  }
}
