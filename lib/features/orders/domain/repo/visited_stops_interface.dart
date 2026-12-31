/// The stops of an order that the driver marked as visited. Only on this phone:
/// the server knows nothing about single shops.
abstract interface class VisitedStops {
  /// The ids, in the order they were marked.
  Future<List<String>> read(String orderId);

  /// An empty list forgets the order.
  Future<void> save(String orderId, List<String> stopIds);
}
