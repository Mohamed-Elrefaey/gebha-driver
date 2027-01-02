import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gebha_driver/core/session/fleet_session.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/core/utils/cairo_time.dart';
import 'package:gebha_driver/core/utils/geo_position.dart';
import 'package:gebha_driver/features/fleet/data/repo/place_repo_imp.dart';
import 'package:gebha_driver/features/fleet/data/repo/place_store_imp.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift.dart';
import 'package:gebha_driver/features/fleet/domain/entities/vehicle_point.dart';
import 'package:gebha_driver/features/fleet/domain/repo/place_data_source_interface.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/record_place_use_case.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/report_place_use_case.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/send_track_use_case.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/sync_places_use_case.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_places_cubit.dart';
import 'package:gebha_driver/features/tracking/domain/entities/driver_position.dart';
import 'package:gebha_driver/features/tracking/domain/use_case/get_position_use_case.dart';

import 'fake_fleet.dart';
import 'fake_orders.dart';

class _Server implements PlaceDataSource {
  bool isOffline = false;
  final Map<String, List<VehiclePoint>> saved = {};
  final List<String> calls = [];

  @override
  Future<Duration> readClockDifference() async {
    if (isOffline) throw const SocketException('offline');
    return Duration.zero;
  }

  @override
  Future<Duration> report(VehiclePoint point) async {
    if (isOffline) throw const SocketException('offline');
    return const Duration(seconds: 15);
  }

  @override
  Future<void> saveHour(String hour, List<VehiclePoint> points) async {
    if (isOffline) throw const SocketException('offline');
    calls.add(hour);
    saved[hour] = points;
  }
}

class _Store extends DevicePlaceStore {
  const _Store(this.folder);

  final Directory folder;

  @override
  Future<Directory> home() async => folder;
}

/// Only the shift of the session is read.
class _Session implements Session {
  @override
  FleetSession? get fleet =>
      const FleetSession(shiftId: 'shift', sessionId: 'session');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final _position = DriverPosition(
  place: const GeoPosition(30.46, 31.18),
  at: DateTime(2027),
);

void main() {
  test('the hour is the one of Cairo, in winter and in summer', () {
    expect(cairoHour(DateTime.utc(2027, 1, 1, 22, 5)), '2027-01-02T00');
    expect(cairoHour(DateTime.utc(2027, 7, 1, 9)), '2027-07-01T12');
  });

  group('the track on the phone', () {
    late Directory folder;
    late _Server server;
    late _Store store;

    setUp(() async {
      folder = await Directory.systemTemp.createTemp('places');
      addTearDown(() => folder.delete(recursive: true));
      server = _Server();
      store = _Store(folder);
    });

    PlaceRepoImpl repo() => PlaceRepoImpl(_Session(), store, server);

    const old = '2020-01-01T10';

    test('waits for a network, and goes once with all its points', () async {
      final places = repo();
      await places.sync();
      await store.append(
        'shift',
        old,
        const VehiclePoint(at: 1, latitude: 30, longitude: 31),
      );
      await store.append(
        'shift',
        old,
        const VehiclePoint(at: 2, latitude: 30, longitude: 31),
      );

      server.isOffline = true;
      await places.sendTrack(isRecording: true, withCurrent: false);
      expect(await store.hours('shift'), [old]);

      // The app was closed meanwhile.
      server.isOffline = false;
      await repo().sendTrack(isRecording: true, withCurrent: false);
      await repo().sendTrack(isRecording: true, withCurrent: false);
      expect(server.calls, [old]);
      expect(server.saved[old]!.map((point) => point.at), [1, 2]);
      expect(await store.hours('shift'), isEmpty);
    });

    test('the hour going on stays while points still join it', () async {
      final places = repo();
      await places.sync();
      await places.record(_position);

      await places.sendTrack(isRecording: true, withCurrent: false);
      expect(server.calls, isEmpty);

      await places.sendTrack(isRecording: true, withCurrent: true);
      await places.record(_position);
      await places.sendTrack(isRecording: false, withCurrent: true);
      expect(server.saved.values.last, hasLength(2));
      expect(await store.hours('shift'), isEmpty);
    });

    test('nothing is recorded before the clock of the server is known, and '
        'a later start without a network uses the saved one', () async {
      server.isOffline = true;
      await repo().sync();
      await repo().record(_position);
      expect(await store.hours('shift'), isEmpty);

      server.isOffline = false;
      await repo().sync();
      server.isOffline = true;
      await repo().sync();
      await repo().record(_position);
      expect(await store.hours('shift'), hasLength(1));
    });
  });

  testWidgets('it records as often as the server says, only while the vehicle '
      'is with the driver and the app is open', (tester) async {
    final places = FakePlaceRepo();
    final cubit = ShiftPlacesCubit(
      SyncPlacesUseCase(places),
      GetPositionUseCase(FakeTrackingRepo()),
      RecordPlaceUseCase(places),
      ReportPlaceUseCase(places),
      SendTrackUseCase(places),
    );
    addTearDown(cubit.close);
    int recorded() => places.log.where((call) => call == 'record').length;

    cubit.follow(ShiftStatus.awaitingPickup);
    await tester.pump(ShiftPlacesCubit.retryEvery);
    expect(places.log, isEmpty);

    cubit.follow(ShiftStatus.active);
    await tester.pump();
    expect(recorded(), 1);
    await tester.pump(places.interval);
    expect(recorded(), 2);

    cubit.setOpen(false);
    await tester.pump(places.interval * 3);
    expect(recorded(), 2);
    cubit.setOpen(true);
    await tester.pump();
    expect(recorded(), 3);

    places.log.clear();
    cubit.follow(ShiftStatus.returning);
    await tester.pump();
    expect(places.log, contains('send true true'));

    places.log.clear();
    cubit.follow(ShiftStatus.settling);
    await tester.pump();
    expect(places.log, ['send false true']);
  });
}
