enum WalletRequestStatus { pending, approved, rejected }

/// Says that the driver paid. A manager approves it before the balance changes.
class WalletRequest {
  const WalletRequest({
    required this.id,
    required this.amount,
    required this.status,
    required this.createdAt,
    this.note,
    this.reviewNote,
  });

  final String id;

  /// In piasters.
  final int amount;
  final WalletRequestStatus status;
  final DateTime createdAt;
  final String? note;

  /// Why it was rejected, or what the manager wrote with the approval.
  final String? reviewNote;
}

/// A new request. [id] stays the same on a retry, so it is saved once.
class DepositForm {
  const DepositForm({
    required this.id,
    required this.amount,
    required this.note,
    required this.photo,
  });

  final String id;
  final int amount;
  final String note;

  /// The path of the uploaded proof.
  final String photo;
}

enum DepositAnswer {
  saved,

  /// Another request has the photo, so this payment needs its own.
  photoRefused,

  /// An earlier try was saved with another amount or note.
  savedBefore,
}
