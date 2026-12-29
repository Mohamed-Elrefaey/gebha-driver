import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gebha_driver/core/constants/backend_names.dart';
import 'package:gebha_driver/features/tracking/data/model/position_dto.dart';
import 'package:gebha_driver/features/tracking/domain/entities/driver_position.dart';
import 'package:gebha_driver/features/tracking/domain/repo/tracking_data_source_interface.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: TrackingDataSource)
class FirestoreTrackingDataSource implements TrackingDataSource {
  const FirestoreTrackingDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  /// In a transaction, which fails without internet. A plain write would wait
  /// on the phone, and old positions would all be sent later.
  @override
  Future<void> save(String orderId, DriverPosition position) =>
      _firestore.runTransaction((transaction) async {
        transaction.set(
          _firestore.doc(FirestorePaths.driverPosition(orderId)),
          PositionDto.toMap(position),
        );
      });
}
