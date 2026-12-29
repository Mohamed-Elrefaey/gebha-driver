import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/core/widgets/status_chip.dart';
import 'package:gebha_driver/features/access/domain/entities/driver_application.dart';
import 'package:gebha_driver/features/access/presentation/view/widget/document_list.dart';
import 'package:gebha_driver/features/access/presentation/view/widget/screen_intro.dart';
import 'package:gebha_driver/features/access/presentation/view/widget/status_card.dart';
import 'package:material_ui/material_ui.dart';

/// The team wants some documents again.
class RejectedApplication extends StatelessWidget {
  const RejectedApplication(this.application, {super.key});

  final DriverApplication application;

  @override
  Widget build(BuildContext context) {
    final rejected = application.rejectedDocuments;
    return Column(
      spacing: AppSpacing.lg,
      children: [
        ScreenIntro(
          title: context.l10n.applicationRejectedTitle,
          subtitle: context.l10n.applicationRejectedSubtitle,
        ),
        StatusCard(
          icon: Icons.error_outline,
          tone: ChipTone.danger,
          title: context.l10n.rejected,
          lines: [
            if (application.rejectionReason case final reason?)
              Text(
                reason,
                textAlign: TextAlign.center,
                style: context.text.body,
              ),
          ],
        ),
        DocumentList(
          documents: {
            for (final kind in DocumentKind.values)
              if (rejected.contains(kind))
                kind: StatusChip(
                  label: context.l10n.rejected,
                  tone: ChipTone.danger,
                )
              else if (application.documents.contains(kind))
                kind: StatusChip(
                  label: context.l10n.documentAccepted,
                  tone: ChipTone.success,
                ),
          },
        ),
        CustomButton(
          title: context.l10n.uploadAnotherPhoto,
          onTap: () => Navigator.pushNamed(context, AppRoutes.signup),
        ),
      ],
    );
  }
}
