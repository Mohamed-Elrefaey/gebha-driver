import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/features/signup/domain/entities/driver_application.dart';
import 'package:gebha_driver/features/signup/domain/entities/signup_view.dart';
import 'package:gebha_driver/features/signup/presentation/view/widget/photo_card.dart';
import 'package:gebha_driver/features/signup/presentation/view/widget/signup_section.dart';
import 'package:gebha_driver/features/signup/presentation/view/widget/signup_step_layout.dart';
import 'package:gebha_driver/features/signup/presentation/view_model/signup_cubit.dart';
import 'package:gebha_driver/features/signup/presentation/view_model/signup_photos_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// One photo of the ID card or of the driver.
class PhotoStep extends StatelessWidget {
  const PhotoStep({super.key, required this.view, required this.document});

  final SignupView view;
  final DriverDocument document;

  void _next(BuildContext context) {
    final photos = context.read<SignupPhotosCubit>().photos;
    if (photoProblem(context.l10n, view, photos, document)
        case final problem?) {
      AppToast.show(context, problem, tone: BannerTone.warning);
      return;
    }
    context.read<SignupCubit>().next();
  }

  @override
  Widget build(BuildContext context) {
    final isSelfie = document == DriverDocument.selfie;
    final (title, subtitle) = switch (document) {
      DriverDocument.selfie => (
        context.l10n.selfieTitle,
        context.l10n.selfieSubtitle,
      ),
      DriverDocument.idBack => (
        context.l10n.idBackTitle,
        context.l10n.idBackSubtitle,
      ),
      _ => (context.l10n.idFrontTitle, context.l10n.idFrontSubtitle),
    };
    final rules = switch (document) {
      DriverDocument.selfie => SignupSection.lines(
        title: context.l10n.selfieRulesTitle,
        lines: [
          context.l10n.selfieRuleFace,
          context.l10n.selfieRuleFilters,
          context.l10n.selfieRuleReview,
        ],
      ),
      DriverDocument.idBack => SignupSection.lines(
        title: context.l10n.idBackRulesTitle,
        lines: [
          context.l10n.idBackRuleValid,
          context.l10n.idBackRuleOriginal,
          context.l10n.idBackRulePrivacy,
        ],
      ),
      _ => SignupSection.lines(
        title: context.l10n.idFrontRulesTitle,
        lines: [
          context.l10n.idFrontRuleSurface,
          context.l10n.idFrontRuleEdges,
          context.l10n.idFrontRuleRetake,
        ],
      ),
    };
    final card = PhotoCard(view: view, document: document);
    return SignupStepLayout(
      view: view,
      title: title,
      subtitle: subtitle,
      onNext: () => _next(context),
      // The rules of the selfie are read before the camera opens.
      children: isSelfie ? [rules, card] : [card, rules],
    );
  }
}
