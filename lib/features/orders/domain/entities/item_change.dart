/// The names are stored in Firestore.
enum ItemChangeStatus { pending, approved, refused }

/// What the driver proposed in place of an item.
class ItemChange {
  const ItemChange({
    required this.id,
    required this.oldName,
    required this.name,
    required this.quantity,
    required this.status,
    this.price,
    this.note,
  });

  final String id;
  final String oldName;
  final String name;
  final int quantity;

  /// For the whole quantity, in piasters.
  final int? price;
  final String? note;
  final ItemChangeStatus status;
}

/// A change to send to the customer.
class ItemProposal {
  const ItemProposal({
    required this.requestId,
    required this.orderId,
    required this.itemId,
    required this.name,
    required this.quantity,
    this.price,
    this.note,
  });

  /// Made once for each form, so a retry is not a second proposal.
  final String requestId;
  final String orderId;
  final String itemId;
  final String name;
  final int quantity;
  final int? price;
  final String? note;
}
