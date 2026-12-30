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
    final documents = switch (data?[FirestoreFields.documents]) {
      final Map<dynamic, dynamic> documents => documents,
      _ => const <dynamic, dynamic>{},
    };
    final rejected = switch (rejection[FirestoreFields.documents]) {
      final List<dynamic> documents => _kinds(documents),
      _ => const <DocumentKind>{},
    };
    // Nobody has accepted a photo of another vehicle yet.
    bool isNew(DocumentKind kind) =>
        data?[FirestoreFields.status] == 'rejected' &&
        !rejected.contains(kind) &&
        switch ((documents[kind.name], data?[FirestoreFields.reviewedAt])) {
          (
            {FirestoreFields.uploadedAt: final Timestamp uploadedAt},
            final Timestamp reviewedAt,
          ) =>
            uploadedAt.compareTo(reviewedAt) > 0,
          _ => false,
        };
    final uploaded = _kinds(documents.keys);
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
      documents: {
        for (final kind in uploaded)
          if (!isNew(kind)) kind,
      },
      rejectionReason: switch (rejection[FirestoreFields.reason]) {
        final String reason when reason.isNotEmpty => reason,
        _ => null,
      },
      rejectedDocuments: rejected.intersection(uploaded),
    );
  }

  static Set<DocumentKind> _kinds(Iterable<dynamic> names) => {
    for (final kind in DocumentKind.values)
      if (names.contains(kind.name)) kind,
  };
}
