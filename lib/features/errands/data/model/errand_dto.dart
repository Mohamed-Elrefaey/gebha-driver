import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gebha_driver/core/constants/backend_names.dart';
import 'package:gebha_driver/core/utils/geo_position.dart';
import 'package:gebha_driver/features/errands/domain/entities/errand.dart';
import 'package:gebha_driver/features/errands/domain/entities/errand_contact.dart';
import 'package:gebha_driver/features/errands/domain/entities/my_offer.dart';

/// `errands/{id}`, its contact and its offers, as in `docs/schema.md` of the gebha repo.
abstract final class ErrandDto {
  /// Null for an errand this app version cannot read.
  static Errand? fromMap(String id, Map<String, dynamic> data) {
    if (data case {
      FirestoreFields.title: final String title,
      FirestoreFields.description: final String description,
      FirestoreFields.area: final String area,
      FirestoreFields.price: final int price,
      FirestoreFields.status: final String statusName,
      FirestoreFields.revision: final int revision,
    }) {
      final status = ErrandStatus.values.asNameMap()[statusName];
      if (status != null) {
        return Errand(
          id: id,
          title: title,
          description: description,
          area: area,
          price: price,
          status: status,
          revision: revision,
          isCash: data[FirestoreFields.payment] == 'cash',
          createdAt: _time(data[FirestoreFields.createdAt]),
          serviceAt: _time(data[FirestoreFields.serviceAt]),
          expiresAt: _time(data[FirestoreFields.expiresAt]),
          amount: switch (data[FirestoreFields.amount]) {
            final int amount => amount,
            _ => null,
          },
          paymentDueAt: _time(data[FirestoreFields.paymentDueAt]),
          proofNote: _text(data[FirestoreFields.proofNote]),
          closeReason: ErrandCloseReason.values
              .asNameMap()[data[FirestoreFields.closeReason]],
        );
      }
    }
    log('Skipped unreadable errand $id');
    return null;
  }

  /// Null for an offer this app version cannot read.
  static MyOffer? offerFromMap(Map<String, dynamic> data) {
    if (data case {
      FirestoreFields.errandId: final String errandId,
      FirestoreFields.price: final int price,
      FirestoreFields.status: final String statusName,
    }) {
      final status = OfferStatus.values.asNameMap()[statusName];
      if (status != null) {
        return MyOffer(
          errandId: errandId,
          price: price,
          status: status,
          note: _text(data[FirestoreFields.note]),
          createdAt: _time(data[FirestoreFields.createdAt]),
          expiresAt: _time(data[FirestoreFields.expiresAt]),
        );
      }
    }
    log('Skipped an unreadable offer');
    return null;
  }

  static ErrandContact? contactFromMap(Map<String, dynamic> data) =>
      switch (data) {
        {
          FirestoreFields.name: final String name,
          FirestoreFields.phone: final String phone,
          FirestoreFields.address: final String address,
        } =>
          ErrandContact(
            name: name,
            phone: phone,
            address: address,
            position: switch (data[FirestoreFields.location]) {
              final GeoPoint point => GeoPosition(
                point.latitude,
                point.longitude,
              ),
              _ => null,
            },
          ),
        _ => null,
      };

  static Map<String, Object?> offerToMap(OfferForm form) => {
    'errandId': form.errandId,
    'price': form.price,
    'revision': form.revision,
    'note': ?form.note,
  };

  static DateTime? _time(Object? value) =>
      value is Timestamp ? value.toDate() : null;

  static String? _text(Object? value) =>
      value is String && value.isNotEmpty ? value : null;
}
