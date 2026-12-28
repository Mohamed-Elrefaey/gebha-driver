import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gebha_driver/features/signup/domain/entities/driver_application.dart';

/// Reads `drivers/{uid}`.
abstract final class DriverApplicationDto {
  /// [data] is null when the driver has not saved anything yet.
  static DriverApplication fromMap(
    Map<String, dynamic>? data, {
    required String accountName,
    required String phone,
  }) => DriverApplication(
    accountName: accountName,
    phone: phone,
    status: _status(data?['status']),
    step: SignupStep.values.asNameMap()[data?['step']],
    name: _text(data?['name']),
    vehicle: DriverVehicle.values.asNameMap()[data?['vehicle']],
    plateNumber: _text(data?['plateNumber']),
    documents: {
      if (data?['documents'] case final Map<Object?, Object?> documents)
        for (final document in DriverDocument.values)
          if (documents[document.name]
              case {'path': final String path} &&
                  final Map<Object?, Object?> entry)
            document: UploadedDocument(
              path: path,
              uploadedAt: _time(entry['uploadedAt']),
            ),
    },
    reviewedAt: _time(data?['reviewedAt']),
    rejection: _rejection(data?['rejection']),
  );

  /// An unknown status was written by the server, so it is not a draft.
  static ApplicationStatus _status(Object? value) => value == null
      ? ApplicationStatus.draft
      : ApplicationStatus.values.asNameMap()[value] ??
            ApplicationStatus.pending;

  static ApplicationRejection? _rejection(Object? value) => switch (value) {
    {'reason': final String reason, 'documents': final List<Object?> kinds} =>
      ApplicationRejection(
        reason: reason,
        documents: {
          for (final kind in kinds) ?DriverDocument.values.asNameMap()[kind],
        },
      ),
    _ => null,
  };

  static String? _text(Object? value) =>
      value is String && value.isNotEmpty ? value : null;

  static DateTime? _time(Object? value) =>
      value is Timestamp ? value.toDate() : null;
}
