/// The names are those saved in `drivers/{uid}`.
enum DocumentKind { idFront, idBack, selfie, license, vehiclePhoto }

enum ApplicationStatus {
  /// Not sent yet, or not even started.
  draft,
  pending,
  approved,
  rejected,
}

/// What the driver sent to be accepted, and the admin's answer.
class DriverApplication {
  const DriverApplication({
    required this.status,
    this.submittedAt,
    this.documents = const {},
    this.rejectionReason,
    this.rejectedDocuments = const {},
  });

  final ApplicationStatus status;
  final DateTime? submittedAt;

  /// The uploaded ones. After a rejection only those that were reviewed.
  final Set<DocumentKind> documents;

  /// In the admin's own words.
  final String? rejectionReason;

  /// The ones to photograph again, without those of a vehicle that was changed.
  final Set<DocumentKind> rejectedDocuments;
}
