enum OfferStatus { pending, accepted, rejected, withdrawn, expired }

/// The driver's own offer. There is one for each errand.
class MyOffer {
  const MyOffer({
    required this.errandId,
    required this.price,
    required this.status,
    this.note,
    this.createdAt,
    this.expiresAt,
  });

  final String errandId;

  /// In piasters.
  final int price;
  final OfferStatus status;
  final String? note;
  final DateTime? createdAt;
  final DateTime? expiresAt;
}

/// What `makeOffer` takes.
class OfferForm {
  const OfferForm({
    required this.errandId,
    required this.price,
    required this.revision,
    this.note,
  });

  final String errandId;
  final int price;

  /// The errand's revision that the driver read.
  final int revision;
  final String? note;
}
