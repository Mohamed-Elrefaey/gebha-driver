/// The statuses of an order that has a driver. The names are stored in
/// Firestore as its `status`.
enum OrderStatus {
  accepted,
  preparing,
  onTheWay,
  delivered,
  cancelled;

  bool get isOpen => this != delivered && this != cancelled;
}
