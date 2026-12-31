import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gebha_driver/core/networking/confirmed_snapshots.dart';

void main() {
  const wait = Duration(milliseconds: 20);
  late StreamController<int?> source;
  late List<Object?> seen;
  late StreamSubscription<int?> subscription;

  // Null stands for what the phone only remembers as missing.
  setUp(() {
    source = StreamController();
    seen = [];
    subscription = source.stream
        .confirmedBy((value) => value == null, timeout: wait)
        .listen(seen.add, onError: seen.add);
  });
  tearDown(() => subscription.cancel());

  test('a missing answer from the phone waits for the server', () async {
    source.add(null);
    await pumpEventQueue();
    expect(seen, isEmpty);

    source.add(0);
    await Future<void>.delayed(wait * 3);
    expect(seen, [0]);
  });

  test('no answer from the server is an error, until it answers', () async {
    source.add(null);
    await Future<void>.delayed(wait * 3);
    expect(seen.single, isA<FirebaseException>());

    source.add(5);
    await pumpEventQueue();
    expect(seen.last, 5);
  });

  test('losing the connection keeps the last answer', () async {
    source
      ..add(0)
      ..add(null);
    await Future<void>.delayed(wait * 3);
    expect(seen, [0]);
  });
}
