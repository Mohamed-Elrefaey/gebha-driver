import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:gebha_driver/features/chat/domain/entities/chat_message.dart';
import 'package:gebha_driver/features/chat/domain/repo/chat_outbox_interface.dart';

@LazySingleton(as: ChatOutbox)
class DeviceChatOutbox implements ChatOutbox {
  const DeviceChatOutbox(this._auth);

  final FirebaseAuth _auth;

  /// With the user's id, so the next user of the device never sees them.
  String _key(String orderId) =>
      'chat_outbox_${_auth.currentUser?.uid}_$orderId';

  @override
  Future<List<UnsentMessage>> read(String orderId) async =>
      _read(await SharedPreferences.getInstance(), _key(orderId));

  static List<UnsentMessage> _read(SharedPreferences storage, String key) => [
    for (final saved in storage.getStringList(key) ?? const <String>[])
      if (jsonDecode(saved) case {
        'id': final String id,
        'text': final String text,
      })
        UnsentMessage(id: id, text: text),
  ];

  @override
  Future<void> add(String orderId, UnsentMessage message) async {
    final storage = await SharedPreferences.getInstance();
    final key = _key(orderId);
    final messages = _read(storage, key);
    if (messages.any((saved) => saved.id == message.id)) return;
    await _write(storage, key, [...messages, message]);
  }

  @override
  Future<void> remove(String orderId, Set<String> ids) async {
    final storage = await SharedPreferences.getInstance();
    final key = _key(orderId);
    await _write(storage, key, [
      for (final message in _read(storage, key))
        if (!ids.contains(message.id)) message,
    ]);
  }

  static Future<void> _write(
    SharedPreferences storage,
    String key,
    List<UnsentMessage> messages,
  ) => messages.isEmpty
      ? storage.remove(key)
      : storage.setStringList(key, [
          for (final message in messages)
            jsonEncode({'id': message.id, 'text': message.text}),
        ]);
}
