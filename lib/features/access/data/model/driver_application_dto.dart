import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gebha_driver/core/constants/backend_names.dart';
import 'package:gebha_driver/features/access/domain/entities/driver_application.dart';

/// Reads `drivers/{uid}`.
abstract final class DriverApplicationDto {
  /// [data] is null when nothing was saved yet.
  static DriverApplication fromMap(Map<String, dynamic>? data) {
    final rejection = switch (data?[FirestoreFields.rejection]) {
      final Map<dynamic, dynamic> rejection => rejection,
      _ => const <dynamic, dynamic>{},
    };
    return DriverApplication(
      status: switch (data?[FirestoreFields.status]) {
        null => ApplicationStatus.draft,
        'pending' => ApplicationStatus.pending,
        'approved' => ApplicationStatus.approved,
        'rejected' => ApplicationStatus.rejected,
        final other => throw FormatException('Application status $other'),
      },
      submittedAt: switch (data?[FirestoreFields.submittedAt]) {
        final Timestamp time => time.toDate(),
        _ => null,
      },
      documents: switch (data?[FirestoreFields.documents]) {
        final Map<dynamic, dynamic> documents => _kinds(documents.keys),
        _ => const {},
      },
      rejectionReason: switch (rejection[FirestoreFields.reason]) {
        final String reason when reason.isNotEmpty => reason,
        _ => null,
      },
      rejectedDocuments: switch (rejection[FirestoreFields.documents]) {
        final List<dynamic> documents => _kinds(documents),
        _ => const {},
      },
    );
  }

  static Set<DocumentKind> _kinds(Iterable<dynamic> names) => {
    for (final kind in DocumentKind.values)
      if (names.contains(kind.name)) kind,
  };
}
