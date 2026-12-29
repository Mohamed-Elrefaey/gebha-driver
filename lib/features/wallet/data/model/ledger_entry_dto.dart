import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gebha_driver/features/wallet/domain/entities/ledger_entry.dart';

/// Reads `ledger/{id}`, and the frozen jobs of `ledgerStates/{id}`.
abstract final class LedgerEntryDto {
  /// Null for an entry this app version cannot read.
  static LedgerEntry? fromMap(String id, Map<String, dynamic> data) {
    final type = LedgerType.values.asNameMap()[data['type']];
    if (type == LedgerType.settlement) return _settlement(id, data);
    if (type == LedgerType.correction) return _correction(id, data);
    final sourceId = switch (type) {
      LedgerType.order => data['orderId'],
      LedgerType.errand => data['errandId'],
      _ => null,
    };
    final number = data['orderNumber'];
    final title = data['title'];
    final hasName = switch (type) {
      LedgerType.order => number is int,
      LedgerType.errand => title is String,
      _ => false,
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
    return _skip(id);
  }

  /// A frozen job or correction: the fields of its entry, with the reason for
  /// freezing it.
  static LedgerEntry? frozenFromMap(String id, Map<String, dynamic> data) {
    final job = fromMap(id, data);
    if (job == null || job.type == LedgerType.settlement) return null;
    final reason = data['reason'];
    final frozenAt = data['frozenAt'];
    return LedgerEntry(
      id: job.id,
      type: job.type,
      sourceId: job.sourceId,
      amount: job.amount,
      earned: job.earned,
      commission: job.commission,
      cash: job.cash,
      createdAt: job.createdAt,
      orderNumber: job.orderNumber,
      title: job.title,
      // `job.reason` stays out: here `reason` is why it is frozen.
      // Kept without a reason: the driver should still know it is frozen.
      frozenReason: reason is String ? reason : '',
      frozenAt: frozenAt is Timestamp ? frozenAt.toDate() : null,
    );
  }

  static LedgerEntry? _correction(String id, Map<String, dynamic> data) {
    if (data case {
      'amount': final int amount,
      'createdAt': final Timestamp createdAt,
    }) {
      final reason = data['reason'];
      return LedgerEntry(
        id: id,
        type: LedgerType.correction,
        sourceId: id,
        amount: amount,
        createdAt: createdAt.toDate(),
        reason: reason is String && reason.isNotEmpty ? reason : null,
      );
    }
    return _skip(id);
  }

  static LedgerEntry? _settlement(String id, Map<String, dynamic> data) {
    if (data
        case {
          'settlementId': final String settlementId,
          'weekStart': final String weekStart,
          'amount': final int amount,
          'createdAt': final Timestamp createdAt,
        }
        when settlementId.isNotEmpty) {
      final week = RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(weekStart)
          ? DateTime.tryParse(weekStart)
          : null;
      final reference = data['paymentReference'];
      if (week != null) {
        return LedgerEntry(
          id: id,
          type: LedgerType.settlement,
          sourceId: settlementId,
          amount: amount,
          createdAt: createdAt.toDate(),
          weekStart: week,
          // A week with nothing to pay has none.
          paymentReference: reference is String && reference.isNotEmpty
              ? reference
              : null,
        );
      }
    }
    return _skip(id);
  }

  static LedgerEntry? _skip(String id) {
    log('Skipped unreadable ledger entry $id');
    return null;
  }
}
