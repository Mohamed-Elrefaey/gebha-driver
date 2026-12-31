import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gebha_driver/core/constants/backend_names.dart';
import 'package:gebha_driver/core/networking/callable_client.dart';
import 'package:gebha_driver/features/wallet/domain/entities/wallet_request.dart';

/// Reads `walletRequests/{id}`, and writes a new one for the server.
abstract final class WalletRequestDto {
  /// Null for a request this app version cannot read.
  static WalletRequest? fromMap(String id, Map<String, dynamic> data) {
    final status = WalletRequestStatus.values
        .asNameMap()[data[FirestoreFields.status]];
    if (data
        case {
          FirestoreFields.amount: final int amount,
          FirestoreFields.createdAt: final Timestamp createdAt,
        }
        when status != null) {
      return WalletRequest(
        id: id,
        amount: amount,
        status: status,
        createdAt: createdAt.toDate(),
        note: _text(data[FirestoreFields.note]),
        reviewNote: _text(data[FirestoreFields.reviewNote]),
      );
    }
    log('Skipped unreadable wallet request $id');
    return null;
  }

  static Map<String, Object?> toMap(DepositForm form) => {
    'requestId': form.id,
    'amount': form.amount,
    'note': form.note,
    'photo': form.photo,
  };

  /// The refusals that the form handles itself. Null for every other error.
  static DepositAnswer? refusalOf(Object error) => switch (callableDetails(
    error,
  )) {
    {'reason': 'photo-missing'} ||
    {'reason': 'invalid-input', 'field': 'photo'} => DepositAnswer.photoRefused,
    {'reason': 'invalid-input', 'field': 'requestId'} =>
      DepositAnswer.savedBefore,
    _ => null,
  };

  static String? _text(Object? value) =>
      value is String && value.isNotEmpty ? value : null;
}
