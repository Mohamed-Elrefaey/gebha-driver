import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/utils/request_id.dart';
import 'package:injectable/injectable.dart';

import 'package:gebha_driver/features/chat/domain/entities/chat_message.dart';
import 'package:gebha_driver/features/chat/domain/entities/chat_view.dart';
import 'package:gebha_driver/features/chat/domain/use_case/forget_unsent_messages_use_case.dart';
import 'package:gebha_driver/features/chat/domain/use_case/get_unsent_messages_use_case.dart';
import 'package:gebha_driver/features/chat/domain/use_case/mark_messages_read_use_case.dart';
import 'package:gebha_driver/features/chat/domain/use_case/send_message_use_case.dart';
import 'package:gebha_driver/features/chat/domain/use_case/watch_messages_use_case.dart';
import 'package:gebha_driver/features/orders/domain/entities/driver_order.dart';
import 'package:gebha_driver/features/orders/domain/use_case/watch_order_use_case.dart';

/// The state is null until [load] is called.
@injectable
class ChatCubit extends Cubit<BaseState<ChatView>?> {
  ChatCubit(
    this._watchOrder,
    this._watchMessages,
    this._sendMessage,
    this._getUnsent,
    this._forgetUnsent,
    this._markRead,
  ) : super(null);

  final WatchOrderUseCase _watchOrder;
  final WatchMessagesUseCase _watchMessages;
  final SendMessageUseCase _sendMessage;
  final GetUnsentMessagesUseCase _getUnsent;
  final ForgetUnsentMessagesUseCase _forgetUnsent;
  final MarkMessagesReadUseCase _markRead;

  final List<StreamSubscription<void>> _subscriptions = [];
  late String _orderId;

  // Null until the stream sends its first value.
  ResultApi<DriverOrder>? _order;
  ResultApi<List<ChatMessage>>? _messages;

  /// By id, in the order they were written.
  final Map<String, UnsentMessage> _unsent = {};

  /// Being marked as read, or already marked.
  final Set<String> _marked = {};

  /// Starts listening, or starts again on a retry.
  Future<void> load(String orderId) async {
    _cancel();
    _orderId = orderId;
    _order = null;
    _messages = null;
    emit(const LoadingState());
    _subscriptions.addAll([
      _watchOrder(orderId).listen((result) {
        _order = result;
        _show();
      }),
      _watchMessages(orderId).listen((result) {
        _messages = result;
        _show();
      }),
    ]);
    for (final message in await _getUnsent(orderId)) {
      _unsent.putIfAbsent(message.id, () => message);
    }
    if (!isClosed) _show();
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
    final result = await _sendMessage(_orderId, message);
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

  /// Tells the customer that everything on the screen was read.
  Future<void> markRead() async {
    if (_messages case Success(:final data)) {
      final ids = [
        for (final message in data)
          if (!message.isMine && !message.isRead && _marked.add(message.id))
            message.id,
      ];
      if (ids.isEmpty) return;
      if (await _markRead(_orderId, ids) is AppError) _marked.removeAll(ids);
    }
  }

  void _show() {
    _dropArrived();
    final BaseState<ChatView>? next = switch ((_order, _messages)) {
      (AppError(:final messageError), _) ||
      (_, AppError(:final messageError)) => ErrorState(messageError),
      (Success(data: final order), Success(data: final messages)) =>
        SuccessState(
          ChatView(
            orderNumber: order.number,
            customerName: order.customerName,
            isOpen: order.status.isOpen,
            messages: messages,
            unsent: [..._unsent.values],
          ),
        ),
      _ => null,
    };
    if (next != null) emit(next);
  }

  void _dropArrived() {
    if (_messages case Success(:final data)) {
      final arrived = {
        for (final message in data)
          if (_unsent.remove(message.id) != null) message.id,
      };
      if (arrived.isNotEmpty) unawaited(_forgetUnsent(_orderId, arrived));
    }
  }

  void _cancel() {
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    _subscriptions.clear();
  }

  @override
  Future<void> close() {
    _cancel();
    return super.close();
  }
}
