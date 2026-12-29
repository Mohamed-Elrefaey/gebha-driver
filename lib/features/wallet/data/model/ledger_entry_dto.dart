import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gebha_driver/features/wallet/domain/entities/ledger_entry.dart';

/// Reads `ledger/{id}`.
abstract final class LedgerEntryDto {
  /// Null for an entry this app version cannot read.
  static LedgerEntry? fromMap(String id, Map<String, dynamic> data) {
    final type = LedgerType.values.asNameMap()[data['type']];
    final sourceId = switch (type) {
      LedgerType.order => data['orderId'],
      LedgerType.errand => data['errandId'],
      null => null,
    };
    final number = data['orderNumber'];
    final title = data['title'];
    final hasName = switch (type) {
      LedgerType.order => number is int,
      LedgerType.errand => title is String,
      null => false,
    };
    if (hasName && sourceId is String && sourceId.isNotEmpty) {
      if (data case {
        'amount': final int amount,
        'earned': final int earned,
        'commission': final int commission,
        'cash': final int cash,
        'createdAt': final Timestamp createdAt,
      }) {
        return LedgerEntry(
          id: id,
          type: type!,
          sourceId: sourceId,
          amount: amount,
          earned: earned,
          commission: commission,
          cash: cash,
          createdAt: createdAt.toDate(),
          orderNumber: number is int ? number : null,
          title: title is String ? title : null,
        );
      }
    }
    log('Skipped unreadable ledger entry $id');
    return null;
  }
}
