import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:injectable/injectable.dart';

import 'package:gebha_driver/features/notifications/domain/entities/app_notification.dart';
import 'package:gebha_driver/features/notifications/domain/entities/push_message.dart';
import 'package:gebha_driver/features/notifications/domain/use_case/watch_notifications_use_case.dart';
import 'package:gebha_driver/features/notifications/domain/use_case/watch_received_push_use_case.dart';

/// Its state is the last alert that arrived while the app is open, and null until
/// one arrives.
///
/// An alert comes as a push message, and from the inbox for a phone that gets no
/// push, such as an iPhone with an unsigned copy of the app. The same one shows
/// once.
@injectable
class ReceivedPushCubit extends Cubit<BaseState<PushMessage>?> {
  ReceivedPushCubit(this._watchReceived, this._watchInbox) : super(null);

  final WatchReceivedPushUseCase _watchReceived;
  final WatchNotificationsUseCase _watchInbox;

  /// How far apart the push and the inbox entry of one alert can be.
  static const Duration _sameAlert = Duration(seconds: 30);

  /// An older entry is no news, for instance when the app opens.
  static const Duration _fresh = Duration(minutes: 10);

  final List<StreamSubscription<void>> _subscriptions = [];
  final Map<String, DateTime> _shown = {};

  /// When each entry that was seen in the inbox was written.
  final Map<String, DateTime> _seen = {};

  void start() {
    _cancel();
    _subscriptions.addAll([
      _watchReceived().listen(add),
      _watchInbox().listen((result) {
        if (result case Success(:final data)) _readInbox(data);
      }),
    ]);
  }

  /// The newest first. One alert is enough for many entries at once.
  void _readInbox(List<AppNotification> entries) {
    AppNotification? newest;
    for (final entry in entries) {
      final seenAt = _seen[entry.id];
      if (seenAt != null && !entry.createdAt.isAfter(seenAt)) continue;
      _seen[entry.id] = entry.createdAt;
      if (!entry.isRead) newest ??= entry;
    }
    if (newest == null) return;
    if (DateTime.now().difference(newest.createdAt).abs() > _fresh) return;
    add(
      PushMessage(
        title: newest.title,
        body: newest.body,
        target: newest.target,
      ),
    );
  }

  /// Shows [message], unless it was just shown.
  void add(PushMessage message) {
    if (isClosed) return;
    final now = DateTime.now();
    _shown.removeWhere((_, at) => now.difference(at) > _sameAlert);
    final target = message.target;
    final key = switch (target.notificationId) {
      // A chat has one entry for all its messages.
      final id? => '$id ${message.body}',
      null =>
        '${target.type.name} ${target.orderId} ${target.errandId} '
            '${target.supportChatId}',
    };
    if (_shown.containsKey(key)) return;
    _shown[key] = now;
    emit(SuccessState(message));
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
