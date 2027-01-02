/// Which bill the driver enters.
class BillRequest {
  const BillRequest(this.orderId, {this.shopIndex});

  final String orderId;

  /// The shop of a pickup order from several. Null when the order has one bill.
  final int? shopIndex;
}
