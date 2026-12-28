/// One query of a live list, the newest first.
class LivePage<T> {
  const LivePage({required this.items, this.lastAt, this.isFull = false});

  final List<T> items;

  /// Where the next page starts.
  final DateTime? lastAt;

  /// Whether there may be more after it.
  final bool isFull;
}
