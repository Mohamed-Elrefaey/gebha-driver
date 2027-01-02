import 'dart:developer';

import 'package:gebha_driver/core/constants/backend_names.dart';
import 'package:gebha_driver/features/orders/data/model/order_fields.dart';
import 'package:gebha_driver/features/orders/domain/entities/driver_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/item_change.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_status.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_type.dart';

/// Reads `orders/{id}` and its items.
abstract final class DriverOrderDto {
  /// Null for an order this app version cannot read.
  static DriverOrder? fromMap(String id, Map<String, dynamic> data) {
    final type = OrderType.values.asNameMap()[data[FirestoreFields.type]];
    final status = OrderStatus.values.asNameMap()[data[FirestoreFields.status]];
    final number = data[FirestoreFields.number];
    if (type == null || status == null || number is! int) {
      log('Skipped unreadable order $id');
      return null;
    }
    return DriverOrder(
      id: id,
      number: number,
      type: type,
      status: status,
      title: OrderFields.text(data[FirestoreFields.title]),
      customerName: OrderFields.text(data[FirestoreFields.customerName]),
      customerPhone: OrderFields.text(data[FirestoreFields.customerPhone]),
      description: OrderFields.text(data[FirestoreFields.description]),
      note: OrderFields.text(data[FirestoreFields.note]),
      pickupAddress: OrderFields.text(data[FirestoreFields.pickupAddress]),
      deliveryAddress: OrderFields.text(data[FirestoreFields.deliveryAddress]),
      pickup: OrderFields.position(data[FirestoreFields.pickupLocation]),
      delivery: OrderFields.position(data[FirestoreFields.deliveryLocation]),
      shops: OrderFields.shops(data[FirestoreFields.shops]),
      storeName: OrderFields.text(data[FirestoreFields.storeName]),
      storeOrderNumber: OrderFields.text(
        data[FirestoreFields.storeOrderNumber],
      ),
      recipientName: OrderFields.text(data[FirestoreFields.recipientName]),
      recipientPhone: OrderFields.text(data[FirestoreFields.recipientPhone]),
      budget: OrderFields.amount(data[FirestoreFields.budget]),
      itemsTotal: OrderFields.amount(data[FirestoreFields.itemsTotal]),
      isStorePaid: data[FirestoreFields.costMode] == 'paid',
      needsBill: data[FirestoreFields.needsBill] == true,
      deliveryFee: OrderFields.amount(data[FirestoreFields.deliveryFee]),
      serviceFee: OrderFields.amount(data[FirestoreFields.serviceFee]),
      outstandingFee: OrderFields.amount(data[FirestoreFields.outstandingFee]),
      discount: OrderFields.amount(data[FirestoreFields.discount]),
      total: OrderFields.amount(data[FirestoreFields.total]),
      billStatus: BillStatus.values
          .asNameMap()[data[FirestoreFields.billStatus]],
      billObjection: OrderFields.text(data[FirestoreFields.billObjection]),
      itemChange: _change(data[FirestoreFields.itemChange]),
      billPhoto: OrderFields.text(data[FirestoreFields.billPhoto]),
      pickupPhoto: OrderFields.text(data[FirestoreFields.pickupPhoto]),
    );
  }

  static ItemChange? _change(Object? value) {
    if (value case {
      FirestoreFields.id: final String id,
      FirestoreFields.oldName: final String oldName,
      FirestoreFields.name: final String name,
      FirestoreFields.quantity: final int quantity,
      FirestoreFields.status: final String statusName,
    }) {
      final status = ItemChangeStatus.values.asNameMap()[statusName];
      if (status == null) return null;
      return ItemChange(
        id: id,
        oldName: oldName,
        name: name,
        quantity: quantity,
        price: OrderFields.amount(value[FirestoreFields.price]),
        note: OrderFields.text(value[FirestoreFields.note]),
        status: status,
      );
    }
    return null;
  }

  static OrderItem? itemFromMap(String id, Map<String, dynamic> data) =>
      switch (data) {
        {
          FirestoreFields.name: final String name,
          FirestoreFields.quantity: final int quantity,
        } =>
          OrderItem(
            id: id,
            name: name,
            quantity: quantity,
            price: OrderFields.amount(data[FirestoreFields.price]),
            place: OrderFields.text(data[FirestoreFields.place]),
            note: OrderFields.text(data[FirestoreFields.note]),
          ),
        _ => null,
      };
}
