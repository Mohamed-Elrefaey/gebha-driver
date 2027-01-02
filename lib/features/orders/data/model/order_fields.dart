import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gebha_driver/core/constants/backend_names.dart';
import 'package:gebha_driver/core/utils/geo_position.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_shop.dart';

/// Reads fields that may be missing or of another type.
abstract final class OrderFields {
  static String? text(Object? value) =>
      value is String && value.isNotEmpty ? value : null;

  static int? amount(Object? value) => value is int ? value : null;

  static DateTime? time(Object? value) =>
      value is Timestamp ? value.toDate() : null;

  static GeoPosition? position(Object? value) =>
      value is GeoPoint ? GeoPosition(value.latitude, value.longitude) : null;

  static List<OrderShop> shops(Object? value) => [
    if (value is List)
      for (final shop in value)
        if (shop
            case {
                  FirestoreFields.name: final String name,
                  FirestoreFields.address: final String address,
                } &&
                final Map<Object?, Object?> fields)
          OrderShop(
            name: name,
            address: address,
            position: position(fields[FirestoreFields.location]),
            orderNumber: text(fields[FirestoreFields.storeOrderNumber]),
            cost: ShopCost.values.asNameMap()[fields[FirestoreFields.costMode]],
            itemsTotal: amount(fields[FirestoreFields.itemsTotal]),
            description: text(fields[FirestoreFields.description]),
            photo: text(fields[FirestoreFields.photo]),
            billPhoto: text(fields[FirestoreFields.billPhoto]),
          ),
  ];
}
