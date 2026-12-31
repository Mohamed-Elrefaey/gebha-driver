/// The names are the values of `vehicle` in `drivers/{uid}`.
enum DriverVehicle {
  motorcycle([DriverDocument.license, DriverDocument.vehiclePhoto]),
  electricMotorcycle([DriverDocument.vehiclePhoto]),
  car([DriverDocument.license, DriverDocument.vehiclePhoto]),
  bicycle([DriverDocument.vehiclePhoto]),
  scooter([]),
  onFoot([]);

  const DriverVehicle(this.documents);

  /// What is needed besides [DriverDocument.personal].
  final List<DriverDocument> documents;

  bool get needsPlate => this == motorcycle || this == car;
}

/// The names are the keys of `documents` and the folders in Storage.
enum DriverDocument {
  idFront(SignupStep.idFront),
  idBack(SignupStep.idBack),
  selfie(SignupStep.selfie),
  license(SignupStep.vehicleDocs),
  vehiclePhoto(SignupStep.vehicleDocs);

  const DriverDocument(this.step);

  static const List<DriverDocument> personal = [idFront, idBack, selfie];

  /// Where it is photographed.
  final SignupStep step;
}

/// The names are the values of `step`, in the order of the screens.
enum SignupStep {
  details,
  idFront,
  idBack,
  selfie,
  vehicle,
  vehicleDocs,
  review,
}

/// Everything an application can miss. The names are those that
/// `submitDriverApplication` answers with.
enum ApplicationItem {
  name(SignupStep.details),
  idFront(SignupStep.idFront),
  idBack(SignupStep.idBack),
  selfie(SignupStep.selfie),
  vehicle(SignupStep.vehicle),
  plateNumber(SignupStep.vehicleDocs),
  license(SignupStep.vehicleDocs),
  vehiclePhoto(SignupStep.vehicleDocs);

  const ApplicationItem(this.step);

  factory ApplicationItem.of(DriverDocument document) =>
      values.byName(document.name);

  final SignupStep step;
}

enum ApplicationStatus { draft, pending, approved, rejected }

class UploadedDocument {
  const UploadedDocument({required this.path, this.uploadedAt});

  final String path;

  /// Null until the server has saved it.
  final DateTime? uploadedAt;
}

class ApplicationRejection {
  const ApplicationRejection({required this.reason, required this.documents});

  /// The admin's words.
  final String reason;

  /// To be photographed again. The others stay accepted, unless the vehicle they
  /// belong to is changed.
  final Set<DriverDocument> documents;
}

class DriverApplication {
  const DriverApplication({
    required this.accountName,
    required this.phone,
    this.status = ApplicationStatus.draft,
    this.step,
    this.name,
    this.vehicle,
    this.plateNumber,
    this.documents = const {},
    this.reviewedAt,
    this.rejection,
  });

  /// Suggested until the driver saves the [name] on their ID card.
  final String accountName;

  /// In E.164 format.
  final String phone;
  final ApplicationStatus status;

  /// Where the driver stopped.
  final SignupStep? step;
  final String? name;
  final DriverVehicle? vehicle;
  final String? plateNumber;
  final Map<DriverDocument, UploadedDocument> documents;
  final DateTime? reviewedAt;
  final ApplicationRejection? rejection;

  bool get isRejected => status == ApplicationStatus.rejected;

  /// Sent, so there is nothing to fill in.
  bool get isSent =>
      status == ApplicationStatus.pending ||
      status == ApplicationStatus.approved;

  List<DriverDocument> get neededDocuments => [
    ...DriverDocument.personal,
    ...?vehicle?.documents,
  ];

  /// Whether the driver may photograph [document] now.
  bool canEdit(DriverDocument document) => switch (status) {
    ApplicationStatus.draft => true,
    ApplicationStatus.rejected =>
      (rejection?.documents.contains(document) ?? false) ||
          _isOfNewVehicle(document),
    ApplicationStatus.pending || ApplicationStatus.approved => false,
  };

  /// Whether the vehicle was changed after the rejection, which drops its photos.
  /// The rules let only such photos be written.
  bool _isOfNewVehicle(DriverDocument document) {
    if (document.step != SignupStep.vehicleDocs) return false;
    final uploaded = documents[document];
    return uploaded == null || _isAfterReview(uploaded);
  }

  /// False also for a rejected photo that was not replaced yet.
  bool hasPhoto(DriverDocument document) {
    final uploaded = documents[document];
    if (uploaded == null) return false;
    return !isRejected || !canEdit(document) || _isAfterReview(uploaded);
  }

  bool _isAfterReview(UploadedDocument uploaded) {
    final uploadedAt = uploaded.uploadedAt;
    if (uploadedAt == null) return true;
    final reviewedAt = this.reviewedAt;
    return reviewedAt != null && uploadedAt.isAfter(reviewedAt);
  }

  /// What is saved for [item], to tell whether it has changed.
  String? valueOf(ApplicationItem item) => switch (item) {
    ApplicationItem.name => name,
    ApplicationItem.vehicle => vehicle?.name,
    ApplicationItem.plateNumber => plateNumber,
    ApplicationItem.idFront ||
    ApplicationItem.idBack ||
    ApplicationItem.selfie ||
    ApplicationItem.license ||
    ApplicationItem.vehiclePhoto =>
      documents[DriverDocument.values.byName(item.name)]?.path,
  };
}
