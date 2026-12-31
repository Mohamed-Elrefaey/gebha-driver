import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/core/utils/geo_position.dart';
import 'package:gebha_driver/features/account/domain/entities/driver_profile.dart';
import 'package:gebha_driver/features/account/domain/repo/account_repo_interface.dart';
import 'package:gebha_driver/features/account/domain/use_case/watch_profile_use_case.dart';
import 'package:gebha_driver/features/tracking/data/model/presence_dto.dart';
import 'package:gebha_driver/features/tracking/domain/entities/driver_location.dart';
import 'package:gebha_driver/features/tracking/domain/entities/driver_position.dart';
import 'package:gebha_driver/features/tracking/domain/repo/presence_data_source_interface.dart';
import 'package:gebha_driver/features/tracking/domain/use_case/check_location_access_use_case.dart';
import 'package:gebha_driver/features/tracking/domain/use_case/get_position_use_case.dart';
import 'package:gebha_driver/features/tracking/presentation/presence_reporter.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_orders.dart';
import 'fakes.dart';

const place = GeoPosition(30.46, 31.18);

class _Presence implements PresenceDataSource {
  final _users = StreamController<String?>(sync: true);

  /// The place of each write, and `left` for a delete.
  final List<Object?> log = [];

  void signIn(String? userId) => _users.add(userId);

  @override
  Stream<String?> get users => _users.stream;

  @override
  Future<void> tell(String userId, GeoPosition? place) async => log.add(place);

  @override
  Future<void> leave(String userId) async => log.add('left');
}

class _Account implements AccountRepo {
  final _profiles = StreamController<ResultApi<DriverProfile>>.broadcast(
    sync: true,
  );

  void setOnline(bool isOnline) => _profiles.add(
    Success(DriverProfile(name: '', phone: '', wantsNewOrders: isOnline)),
  );

  @override
  Stream<ResultApi<DriverProfile>> watchProfile() => _profiles.stream;

  @override
  Future<ResultApi<void>> setNewOrders({required bool isOn}) async =>
      const Success(null);

  @override
  Future<ResultApi<String?>> takePhoto({required bool fromGallery}) async =>
      const Success(null);

  @override
  Future<ResultApi<void>> setPhoto(String filePath) async =>
      const Success(null);

  @override
  Future<ResultApi<void>> removePhoto() async => const Success(null);
}

/// Answers when the test says.
class _SlowTracking extends FakeTrackingRepo {
  final gate = Completer<void>();

  @override
  Future<ResultApi<DriverPosition>> currentPosition() async {
    await gate.future;
    return position;
  }
}

void main() {
  late _Presence presence;
  late _Account account;
  late FakeSession session;

  setUp(() {
    presence = _Presence();
    account = _Account();
    session = FakeSession()..access = AccountAccess.driver;
  });

  Future<void> start(WidgetTester tester, FakeTrackingRepo tracking) async {
    final reporter = PresenceReporter(
      presence,
      session,
      WatchProfileUseCase(account),
      CheckLocationAccessUseCase(tracking),
      GetPositionUseCase(tracking),
    )..start();
    addTearDown(reporter.dispose);
    presence.signIn('driver');
    await tester.pump();
  }

  void go(WidgetTester tester, List<AppLifecycleState> states) =>
      states.forEach(tester.binding.handleAppLifecycleStateChanged);
  void pause(WidgetTester tester) => go(tester, [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ]);
  void resume(WidgetTester tester) => go(tester, [
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]);

  testWidgets('it tells on opening, every two minutes and on resuming', (
    tester,
  ) async {
    await start(tester, FakeTrackingRepo());
    expect(presence.log, [null]);
    await tester.pump(PresenceReporter.every);
    expect(presence.log, [null, null]);

    pause(tester);
    await tester.pump();
    expect(presence.log, [null, null, 'left']);
    await tester.pump(PresenceReporter.every * 3);
    expect(presence.log, hasLength(3));

    resume(tester);
    await tester.pump();
    expect(presence.log.last, isNull);
    presence.signIn(null);
    await tester.pump(PresenceReporter.every * 3);
    expect(presence.log, hasLength(4));
  });

  testWidgets('the place is there only while the driver is online', (
    tester,
  ) async {
    await start(tester, FakeTrackingRepo());
    account.setOnline(true);
    await tester.pump();
    expect(presence.log.last, place);
    account.setOnline(false);
    await tester.pump();
    expect(presence.log.last, isNull);
  });

  testWidgets('without the permission there is no place and no question', (
    tester,
  ) async {
    final tracking = FakeTrackingRepo()..phoneAccess = LocationAccess.denied;
    await start(tester, tracking);
    account.setOnline(true);
    await tester.pump();
    expect(presence.log, [null, null]);
    expect(tracking.requests, 0);
  });

  testWidgets('someone who is not a driver is never located', (tester) async {
    session.access = AccountAccess.notDriver;
    await start(tester, FakeTrackingRepo());
    account.setOnline(true);
    await tester.pump();
    expect(presence.log, [null, null]);
  });

  testWidgets('it waits for the role', (tester) async {
    session.access = AccountAccess.unknown;
    await start(tester, FakeTrackingRepo());
    account.setOnline(true);
    await tester.pump();
    expect(presence.log, isEmpty);
    session.access = AccountAccess.driver;
    await tester.pump(const Duration(seconds: 10));
    expect(presence.log, [place]);
  });

  testWidgets('a place that comes after leaving is not written', (
    tester,
  ) async {
    final tracking = _SlowTracking();
    await start(tester, tracking);
    account.setOnline(true);
    await tester.pump();
    pause(tester);
    tracking.gate.complete();
    await tester.pump();
    expect(presence.log, [null, 'left']);
    resume(tester);
    await tester.pump();
    expect(presence.log.last, place);
  });

  test('the document has only the fields that the rules accept', () {
    expect(PresenceDto.toMap('u', null).keys, {'userId', 'app', 'seenAt'});
    final data = PresenceDto.toMap('u', place);
    expect(data['app'], 'driver');
    expect(data['location'], const GeoPoint(30.46, 31.18));
  });
}
