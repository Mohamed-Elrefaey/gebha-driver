/// Names as the server writes them in `errands/{id}.status`.
enum ErrandStatus {
  open,
  awaitingPayment,
  paid,
  inProgress,
  finished,
  completed,
  expired,
  cancelled;

  /// The payment is held and the errand is not closed, so the chosen driver
  /// may see the customer's contact.
  bool get showsContact => switch (this) {
    paid || inProgress || finished => true,
    _ => false,
  };
}

enum ErrandCloseReason { noAcceptance, unpaid, customer, admin }

/// What every driver may see. It never holds the address or the phone.
class Errand {
  const Errand({
    required this.id,
    required this.title,
    required this.description,
    required this.area,
    required this.price,
    required this.status,
    required this.revision,
    this.createdAt,
    this.expiresAt,
    this.amount,
    this.paymentDueAt,
    this.proofNote,
    this.closeReason,
  });

  final String id;
  final String title;
  final String description;
  final String area;

  /// The price the customer posted, in piasters.
  final int price;
  final ErrandStatus status;

  /// Grows with each edit, so an offer is for what the driver read.
  final int revision;
  final DateTime? createdAt;

  /// The last moment for offers.
  final DateTime? expiresAt;

  /// The accepted price, once an offer is accepted.
  final int? amount;
  final DateTime? paymentDueAt;
  final String? proofNote;
  final ErrandCloseReason? closeReason;
}
