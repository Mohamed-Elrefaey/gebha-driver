import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gebha_driver/core/constants/backend_names.dart';
import 'package:gebha_driver/core/networking/callable_client.dart';
import 'package:gebha_driver/core/networking/confirmed_snapshots.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/core/utils/request_id.dart';
import 'package:gebha_driver/features/fleet/data/model/shift_dto.dart';
import 'package:gebha_driver/features/fleet/domain/entities/fleet_driver.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift.dart';
import 'package:gebha_driver/features/fleet/domain/repo/shift_data_source_interface.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: ShiftDataSource)
class FirebaseShiftDataSource implements ShiftDataSource {
  const FirebaseShiftDataSource(
    this._session,
    this._auth,
    this._firestore,
    this._client,
  );

  final Session _session;
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final CallableClient _client;

  @override
  Stream<Shift> watchShift() {
    final fleet = _session.fleet;
    if (fleet == null) return const Stream.empty();
    return _firestore
        .collection(FirestoreCollections.shifts)
        .doc(fleet.shiftId)
        .confirmedSnapshots()
        .map(
          (snapshot) => ShiftDto.fromMap(
            snapshot.id,
            snapshot.data(),
            sessionId: fleet.sessionId,
            isFromPhone: snapshot.metadata.isFromCache,
          ),
        );
  }

  @override
  Stream<FleetDriver> watchDriver() {
    final user = _auth.currentUser;
    if (user == null) return const Stream.empty();
    return _firestore
        .collection(FirestoreCollections.fleetDrivers)
        .doc(user.uid)
        .confirmedSnapshots()
        .map((snapshot) => FleetDriverDto.fromMap(snapshot.data()));
  }

  @override
  Stream<DateTime> get sessionEnds => _client.sessionEnds;

  @override
  Future<void> startReturn() => _call('startReturn');

  @override
  Future<void> cancelReturn() => _call('cancelReturn');

  Future<void> _call(String name) =>
      _client.call(name, const {}, requestId: newRequestId());
}
