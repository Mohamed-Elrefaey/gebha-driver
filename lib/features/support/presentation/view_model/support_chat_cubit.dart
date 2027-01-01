import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/utils/request_id.dart';
import 'package:gebha_driver/features/chat/domain/entities/chat_message.dart';
import 'package:gebha_driver/features/chat/domain/entities/chat_view.dart';
import 'package:gebha_driver/features/support/domain/entities/support_chat.dart';
import 'package:gebha_driver/features/support/domain/use_case/forget_unsent_support_use_case.dart';
import 'package:gebha_driver/features/support/domain/use_case/get_unsent_support_use_case.dart';
import 'package:gebha_driver/features/support/domain/use_case/mark_support_read_use_case.dart';
import 'package:gebha_driver/features/support/domain/use_case/send_support_message_use_case.dart';
import 'package:gebha_driver/features/support/domain/use_case/watch_support_chat_use_case.dart';
import 'package:gebha_driver/features/support/domain/use_case/watch_support_messages_use_case.dart';
import 'package:injectable/injectable.dart';

/// The chat with the team, empty before the first message. The state is null until
/// [load] is called.
@injectable
class SupportChatCubit extends Cubit<BaseState<ChatView>?> {
  SupportChatCubit(
    this._watchChat,
    this._watchMessages,
    this._sendMessage,
    this._getUnsent,
    this._forgetUnsent,
    this._markRead,
  ) : super(null);

  final WatchSupportChatUseCase _watchChat;
  final WatchSupportMessagesUseCase _watchMessages;
  final SendSupportMessageUseCase _sendMessage;
  final GetUnsentSupportUseCase _getUnsent;
  final ForgetUnsentSupportUseCase _forgetUnsent;
  final MarkSupportReadUseCase _markRead;

  StreamSubscription<void>? _chatChanges;
  StreamSubscription<void>? _messageChanges;

  // Null until the stream sends its first value.
  ResultApi<SupportChat?>? _chat;
  ResultApi<List<ChatMessage>>? _messages;

  /// The chat whose messages are watched. Null in a new one.
  String? _id;

  /// The closed chat that the driver left for a new one.
  String? _leftId;

  /// By id, in the order they were written.
  final Map<String, UnsentMessage> _unsent = {};

  /// How many answers of the team the inbox entries were marked for.
  int? _marked;

  /// Starts listening, or starts again on a retry.
  Future<void> load() async {
    _cancel();
    _id = null;
    _chat = null;
    _messages = null;
    emit(const LoadingState());
    _chatChanges = _watchChat().listen((result) {
      _chat = switch (result) {
        Success(:final data?) when data.isClosed && data.id == _leftId =>
          const Success(null),
        _ => result,
      };
      if (_chat case Success(:final data)) _follow(data?.id);
      _show();
    });
    for (final message in await _getUnsent()) {
      _unsent.putIfAbsent(message.id, () => message);
    }
    if (!isClosed) _show();
  }

  /// Leaves a closed chat. The next message starts another one.
  void startNew() {
    _leftId = _id;
    _chat = const Success(null);
    _follow(null);
    _show();
  }

  /// Watches the messages of [id], unless it does already.
  void _follow(String? id) {
    if (id == _id && (id != null || _messages != null)) return;
    unawaited(_messageChanges?.cancel());
    _messageChanges = null;
    _id = id;
    _marked = null;
    if (id == null) {
      _messages = const Success([]);
      return;
    }
    _messages = null;
    _messageChanges = _watchMessages(id).listen((result) {
      _messages = result;
      _show();
    });
  }

  Future<void> send(String text) =>
      _send(UnsentMessage(id: newRequestId(), text: text));

  /// Does nothing while the message is being sent.
  Future<void> retry(UnsentMessage message) async {
    if (_unsent[message.id]?.error == null) return;
    await _send(UnsentMessage(id: message.id, text: message.text));
  }

  Future<void> _send(UnsentMessage message) async {
    _unsent[message.id] = message;
    _show();
    final result = await _sendMessage(message);
    // After a success it stays until the live messages have it.
    if (isClosed || result is! AppError<void>) return;
    // It can reach the server even though the answer was lost.
    if (!_unsent.containsKey(message.id)) return;
    _unsent[message.id] = UnsentMessage(
      id: message.id,
      text: message.text,
      error: result.messageError,
    );
    _show();
  }

  /// The driver sees the answers, so the inbox has no news about them.
  Future<void> markRead() async {
    final id = _id;
    if (id == null) return;
    if (_messages case Success(:final data)) {
      final answers = data.where((message) => !message.isMine).length;
      if (answers == _marked) return;
      _marked = answers;
      if (await _markRead(id) is AppError && id == _id) _marked = null;
    }
  }

  void _show() {
    final BaseState<ChatView>? next = switch ((_chat, _messages)) {
      (AppError(:final messageError), _) ||
      (_, AppError(:final messageError)) => ErrorState(messageError),
      (Success(data: final chat), Success(data: final messages)) =>
        SuccessState(_viewOf(chat, messages)),
      _ => null,
    };
    if (next != null) emit(next);
  }

  ChatView _viewOf(SupportChat? chat, List<ChatMessage> later) {
    final messages = [
      if (chat != null)
        ChatMessage(
          id: chat.requestId,
          text: chat.text,
          isMine: true,
          isRead: later.any((message) => !message.isMine),
          sentAt: chat.createdAt,
        ),
      ...later,
    ];
    final arrived = {
      for (final message in messages)
        if (_unsent.remove(message.id) != null) message.id,
    };
    if (arrived.isNotEmpty) unawaited(_forgetUnsent(arrived));
    return ChatView(
      orderNumber: null,
      customerName: null,
      isOpen: !(chat?.isClosed ?? false),
      messages: messages,
      unsent: [..._unsent.values],
    );
  }

  void _cancel() {
    unawaited(_chatChanges?.cancel());
    unawaited(_messageChanges?.cancel());
    _chatChanges = null;
    _messageChanges = null;
  }

  @override
  Future<void> close() {
    _cancel();
    return super.close();
  }
}
