import 'dart:developer';

import 'package:gebha_driver/features/orders/data/model/order_fields.dart';
import 'package:gebha_driver/features/orders/domain/entities/driver_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/item_change.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_status.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_type.dart';

/// Reads `orders/{id}` and its items.
abstract final class DriverOrderDto {
  /// Null for an order this app version cannot read.
  static DriverOrder? fromMap(String id, Map<String, dynamic> data) {
    final type = OrderType.values.asNameMap()[data['type']];
    final status = OrderStatus.values.asNameMap()[data['status']];
    final number = data['number'];
    if (type == null || status == null || number is! int) {
      log('Skipped unreadable order $id');
      return null;
    }
    return DriverOrder(
      id: id,
      number: number,
      type: type,
      status: status,
      title: OrderFields.text(data['title']),
      customerName: OrderFields.text(data['customerName']),
      description: OrderFields.text(data['description']),
      note: OrderFields.text(data['note']),
      pickupAddress: OrderFields.text(data['pickupAddress']),
      deliveryAddress: OrderFields.text(data['deliveryAddress']),
      shops: OrderFields.shops(data['shops']),
      storeName: OrderFields.text(data['storeName']),
      storeOrderNumber: OrderFields.text(data['storeOrderNumber']),
      recipientName: OrderFields.text(data['recipientName']),
      recipientPhone: OrderFields.text(data['recipientPhone']),
      budget: OrderFields.amount(data['budget']),
      itemsTotal: OrderFields.amount(data['itemsTotal']),
      isStorePaid: data['costMode'] == 'paid',
      deliveryFee: OrderFields.amount(data['deliveryFee']),
      serviceFee: OrderFields.amount(data['serviceFee']),
      outstandingFee: OrderFields.amount(data['outstandingFee']),
      discount: OrderFields.amount(data['discount']),
      total: OrderFields.amount(data['total']),
      billStatus: BillStatus.values.asNameMap()[data['billStatus']],
      billObjection: OrderFields.text(data['billObjection']),
      itemChange: _change(data['itemChange']),
      billPhoto: OrderFields.text(data['billPhoto']),
      pickupPhoto: OrderFields.text(data['pickupPhoto']),
    );
  }

  static ItemChange? _change(Object? value) {
    if (value case {
      'id': final String id,
      'oldName': final String oldName,
      'name': final String name,
      'quantity': final int quantity,
      'status': final String statusName,
    }) {
      final status = ItemChangeStatus.values.asNameMap()[statusName];
      if (status == null) return null;
      return ItemChange(
        id: id,
        oldName: oldName,
        name: name,
        quantity: quantity,
        price: OrderFields.amount(value['price']),
        note: OrderFields.text(value['note']),
        status: status,
      );
    }
    return null;
  }

  static OrderItem? itemFromMap(String id, Map<String, dynamic> data) =>
      switch (data) {
        {'name': final String name, 'quantity': final int quantity} =>
          OrderItem(
            id: id,
            name: name,
            quantity: quantity,
            price: OrderFields.amount(data['price']),
            place: OrderFields.text(data['place']),
            note: OrderFields.text(data['note']),
          ),
        _ => null,
      };
}
