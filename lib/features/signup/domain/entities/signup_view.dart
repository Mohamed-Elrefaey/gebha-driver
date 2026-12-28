import 'package:gebha_driver/features/signup/domain/entities/driver_application.dart';

/// The application with the step that is open.
class SignupView {
  const SignupView({
    required this.application,
    required this.step,
    this.reported = const {},
  });

  final DriverApplication application;
  final SignupStep step;

  /// What the server missed, with the value each had then. An item counts as
  /// missing until its value changes.
  final Map<ApplicationItem, String?> reported;

  /// All of them for a draft. After a rejection only those with a rejected
  /// photo, then the review.
  static List<SignupStep> stepsOf(DriverApplication application) => [
    for (final step in SignupStep.values)
      if (!application.isRejected ||
          step == SignupStep.review ||
          DriverDocument.values.any(
            (document) =>
                document.step == step && application.canEdit(document),
          ))
        step,
  ];

  List<SignupStep> get steps => stepsOf(application);

  Set<ApplicationItem> get missing {
    final needed = {
      if (!application.isRejected) ...{
        ApplicationItem.name,
        ApplicationItem.vehicle,
        if (application.vehicle?.needsPlate ?? false)
          ApplicationItem.plateNumber,
      },
      for (final document in application.neededDocuments)
        if (application.canEdit(document)) ApplicationItem.of(document),
    };
    return {
      for (final item in ApplicationItem.values)
        if (needed.contains(item) && !_has(item)) item,
    };
  }

  bool hasPhoto(DriverDocument document) =>
      application.hasPhoto(document) &&
      !_isReported(ApplicationItem.of(document));

  bool _has(ApplicationItem item) {
    if (_isReported(item)) return false;
    final document = DriverDocument.values.asNameMap()[item.name];
    return document == null
        ? application.valueOf(item) != null
        : application.hasPhoto(document);
  }

  bool _isReported(ApplicationItem item) =>
      reported.containsKey(item) && reported[item] == application.valueOf(item);
}
