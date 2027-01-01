/// The driver's conversation with the team, which is about no order.
class SupportChat {
  const SupportChat({
    required this.id,
    required this.requestId,
    required this.text,
    required this.isClosed,
    required this.createdAt,
  });

  final String id;

  /// Of the call that started it, which is the id of the first message too.
  final String requestId;

  /// The first message. The others are apart from it.
  final String text;

  /// The team ended it, so it can only be read.
  final bool isClosed;
  final DateTime createdAt;

  /// The one that is not closed, or else the newest.
  static SupportChat? currentOf(List<SupportChat> chats) {
    final newestFirst = [...chats]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return newestFirst.where((chat) => !chat.isClosed).firstOrNull ??
        newestFirst.firstOrNull;
  }
}
