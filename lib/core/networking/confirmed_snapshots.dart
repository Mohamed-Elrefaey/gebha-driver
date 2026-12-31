import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

/// How long the server has to answer before the phone counts as offline.
const Duration serverAnswerTimeout = Duration(seconds: 10);

/// Hides what the phone only remembers as missing until the server confirms it.
///
/// Firestore first answers from the phone, and there "missing" may only mean
/// "not loaded yet". Listen with `includeMetadataChanges: true`: without it, the
/// server's confirmation of the same answer never arrives.
extension ConfirmedStream<T> on Stream<T> {
  Stream<T> confirmedBy(
    bool Function(T value) isUnconfirmed, {
    Duration timeout = serverAnswerTimeout,
  }) {
    Timer? timer;
    var hasAnswer = false;
    late final StreamSubscription<T> subscription;
    late final StreamController<T> controller;
    controller = StreamController(
      onListen: () => subscription = listen(
        (value) {
          if (isUnconfirmed(value)) {
            if (hasAnswer) return;
            timer ??= Timer(
              timeout,
              () => controller.addError(
                FirebaseException(
                  plugin: 'cloud_firestore',
                  code: 'unavailable',
                ),
              ),
            );
            return;
          }
          hasAnswer = true;
          timer?.cancel();
          controller.add(value);
        },
        onError: (Object error, StackTrace stackTrace) {
          timer?.cancel();
          controller.addError(error, stackTrace);
        },
        onDone: () {
          timer?.cancel();
          controller.close();
        },
      ),
      onCancel: () {
        timer?.cancel();
        return subscription.cancel();
      },
    );
    return controller.stream;
  }
}

extension ConfirmedDocument on DocumentReference<Map<String, dynamic>> {
  /// The document live. A missing one comes only when the server says so.
  Stream<DocumentSnapshot<Map<String, dynamic>>> confirmedSnapshots() =>
      snapshots(includeMetadataChanges: true)
          .confirmedBy((doc) => !doc.exists && doc.metadata.isFromCache);
}

extension ConfirmedQuery on Query<Map<String, dynamic>> {
  /// The documents live. An empty list comes only when the server says so.
  Stream<QuerySnapshot<Map<String, dynamic>>> confirmedSnapshots() => snapshots(
    includeMetadataChanges: true,
  ).confirmedBy((list) => list.docs.isEmpty && list.metadata.isFromCache);
}
