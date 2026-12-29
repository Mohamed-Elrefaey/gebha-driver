import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/egyptian_phone.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/core/widgets/text_form_field_widget.dart';
import 'package:gebha_driver/features/signup/domain/entities/driver_application.dart';
import 'package:gebha_driver/features/signup/domain/entities/signup_view.dart';
import 'package:gebha_driver/features/signup/presentation/view/widget/photo_card.dart';
import 'package:gebha_driver/features/signup/presentation/view/widget/signup_labels.dart';
import 'package:gebha_driver/features/signup/presentation/view/widget/signup_section.dart';
import 'package:gebha_driver/features/signup/presentation/view/widget/signup_step_layout.dart';
import 'package:gebha_driver/features/signup/presentation/view_model/save_draft_cubit.dart';
import 'package:gebha_driver/features/signup/presentation/view_model/signup_cubit.dart';
import 'package:gebha_driver/features/signup/presentation/view_model/signup_photos_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// The documents of the chosen vehicle, and its plate number.
class VehicleDocsStep extends StatefulWidget {
  const VehicleDocsStep({super.key, required this.view, required this.vehicle});

  final SignupView view;
  final DriverVehicle vehicle;

  @override
  State<VehicleDocsStep> createState() => _VehicleDocsStepState();
}

class _VehicleDocsStepState extends State<VehicleDocsStep> {
  /// Letters and at least one digit, as the server checks it.
  static final RegExp _platePattern = RegExp(
    r'^(?=.*\d)[\p{L}\p{M}\d -]{2,20}$',
    unicode: true,
  );

  final _formKey = GlobalKey<FormState>();
  late final _plate = TextEditingController(
    text: widget.view.application.plateNumber,
  );

  /// It cannot be changed after a rejection.
  bool get _asksForPlate =>
      widget.vehicle.needsPlate && !widget.view.application.isRejected;

  @override
  void dispose() {
    _plate.dispose();
    super.dispose();
  }

  static String _clean(String? typed) =>
      EgyptianPhone.toLatinDigits(typed ?? '')
          .trim()
          .replaceAll(RegExp(r'\s+'), ' ');

  String? _validate(String? typed) {
    final plate = _clean(typed);
    if (plate.isEmpty) return context.l10n.plateRequired;
    if (!_platePattern.hasMatch(plate)) {
      return context.l10n.plateInvalid;
    }
    return null;
  }

  void _next() {
    final isPlateValid = _formKey.currentState!.validate();
    final view = widget.view;
    final photos = context.read<SignupPhotosCubit>().photos;
    for (final document in widget.vehicle.documents) {
      if (photoProblem(context.l10n, view, photos, document)
          case final problem?) {
        AppToast.show(context, problem, tone: BannerTone.warning);
        return;
      }
    }
    if (!isPlateValid) return;
    FocusScope.of(context).unfocus();
    final plate = _clean(_plate.text);
    if (_asksForPlate && plate != view.application.plateNumber) {
      context.read<SaveDraftCubit>().savePlateNumber(plate);
    } else {
      context.read<SignupCubit>().next();
    }
  }

  @override
  Widget build(BuildContext context) {
    final view = widget.view;
    final documents = widget.vehicle.documents;
    if (documents.isEmpty) return _NothingMore(view: view);
    return Form(
      key: _formKey,
      child: SignupStepLayout(
        view: view,
        title: widget.vehicle.label(context.l10n),
        subtitle: context.l10n.requiredDocuments(
          widget.vehicle.needs(context.l10n),
        ),
        nextTitle: context.l10n.continueToReview,
        onNext: _next,
        children: [
          for (final document in documents)
            PhotoCard(view: view, document: document),
          if (_asksForPlate) ...[
            TextFormFieldWidget(
              controller: _plate,
              title: context.l10n.plateNumber,
              hintText: context.l10n.plateExample,
              myValidator: _validate,
            ),
            AppBanner(
              title: context.l10n.platePhotoTitle,
              message: context.l10n.platePhotoMessage,
              tone: BannerTone.warning,
            ),
          ],
        ],
      ),
    );
  }
}

/// For a driver whose ID card and photo are enough.
class _NothingMore extends StatelessWidget {
  const _NothingMore({required this.view});

  final SignupView view;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SignupStepLayout(
      view: view,
      nextTitle: context.l10n.continueToReview,
      onNext: context.read<SignupCubit>().next,
      children: [
        Center(
          child: Container(
            width: AppSizes.emptyIcon,
            height: AppSizes.emptyIcon,
            decoration: BoxDecoration(
              color: colors.primarySoft,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.check,
              size: AppSizes.headerButton,
              color: colors.primary,
            ),
          ),
        ),
        Text(
          context.l10n.nothingMoreNeeded,
          style: context.text.heading,
          textAlign: TextAlign.center,
        ),
        Text(
          context.l10n.onFootMessage,
          style: context.text.caption,
          textAlign: TextAlign.center,
        ),
        SignupSection(
          title: context.l10n.uploadedSoFar,
          children: [
            for (final document in DriverDocument.personal)
              Row(
                spacing: AppSpacing.sm,
                children: [
                  Icon(
                    view.hasPhoto(document) ? Icons.check : Icons.error_outline,
                    size: AppSizes.statusIcon,
                    color: view.hasPhoto(document)
                        ? colors.primary
                        : colors.danger,
                  ),
                  Expanded(
                    child: Text(
                      view.hasPhoto(document)
                          ? document.labelFor(context.l10n, null)
                          : context.l10n.photoMissing(
                              document.labelFor(context.l10n, null),
                            ),
                      style: context.text.caption,
                    ),
                  ),
                ],
              ),
          ],
        ),
        AppBanner(
          title: context.l10n.onFootChangeTitle,
          message: context.l10n.onFootChangeMessage,
        ),
      ],
    );
  }
}
