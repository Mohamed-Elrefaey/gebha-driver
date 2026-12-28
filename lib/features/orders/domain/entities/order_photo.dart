/// The names are the folders of an order's photos in Storage.
enum OrderPhotoKind { bill, proof }

/// A photo taken for an order, and how far it got.
class OrderPhoto {
  const OrderPhoto({
    required this.file,
    this.uploaded,
    this.progress,
    this.isSending = false,
    this.isSent = false,
    this.error,
  });

  /// On the device.
  final String file;

  /// Its path in Storage, once it is there.
  final String? uploaded;

  /// From 0 to 1 while it is uploading, and null otherwise.
  final double? progress;

  /// While it is uploading, or being attached to the order.
  final bool isSending;

  /// The order has it.
  final bool isSent;
  final String? error;
}
