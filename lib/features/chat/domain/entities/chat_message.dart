/// A message the server has.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.text,
    required this.isMine,
    required this.isRead,
    required this.sentAt,
    this.photo,
  });

  final String id;

  /// Empty when there is only a [photo].
  final String text;
  final bool isMine;

  /// By the side that did not send it.
  final bool isRead;
  final DateTime sentAt;

  /// Its path in Storage.
  final String? photo;
}

/// A message that is still on this device only.
class UnsentMessage {
  const UnsentMessage({required this.id, required this.text, this.error});

  /// Also the id it will have on the server, so a retry never makes a second
  /// message.
  final String id;
  final String text;

  /// Why it was not sent. Null while it is being sent.
  final String? error;
}
