import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gebha_driver/features/errands/domain/entities/errand.dart';
import 'package:gebha_driver/features/errands/domain/entities/errand_contact.dart';
import 'package:gebha_driver/features/errands/domain/entities/my_offer.dart';

/// `errands/{id}`, its contact and its offers, as in `docs/schema.md` of the gebha repo.
abstract final class ErrandDto {
  /// Null for an errand this app version cannot read.
  static Errand? fromMap(String id, Map<String, dynamic> data) {
    if (data case {
      'title': final String title,
      'description': final String description,
      'area': final String area,
      'price': final int price,
      'status': final String statusName,
      'revision': final int revision,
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
          isCash: data['payment'] == 'cash',
          createdAt: _time(data['createdAt']),
          expiresAt: _time(data['expiresAt']),
          amount: switch (data['amount']) {
            final int amount => amount,
            _ => null,
          },
          paymentDueAt: _time(data['paymentDueAt']),
          proofNote: _text(data['proofNote']),
          closeReason: ErrandCloseReason.values
              .asNameMap()[data['closeReason']],
        );
      }
    }
    log('Skipped unreadable errand $id');
    return null;
  }

  /// Null for an offer this app version cannot read.
  static MyOffer? offerFromMap(Map<String, dynamic> data) {
    if (data case {
      'errandId': final String errandId,
      'price': final int price,
      'status': final String statusName,
    }) {
      final status = OfferStatus.values.asNameMap()[statusName];
      if (status != null) {
        return MyOffer(
          errandId: errandId,
          price: price,
          status: status,
          note: _text(data['note']),
          createdAt: _time(data['createdAt']),
          expiresAt: _time(data['expiresAt']),
        );
      }
    }
    log('Skipped an unreadable offer');
    return null;
  }

  static ErrandContact? contactFromMap(Map<String, dynamic> data) =>
      switch (data) {
        {
          'name': final String name,
          'phone': final String phone,
          'address': final String address,
        } =>
          ErrandContact(name: name, phone: phone, address: address),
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
