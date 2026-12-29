import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/routes/app_navigation.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/core/widgets/status_chip.dart';
import 'package:gebha_driver/features/access/domain/entities/driver_application.dart';
import 'package:gebha_driver/features/access/presentation/view/widget/document_list.dart';
import 'package:gebha_driver/features/access/presentation/view/widget/review_steps.dart';
import 'package:gebha_driver/features/access/presentation/view/widget/screen_intro.dart';
import 'package:gebha_driver/features/access/presentation/view/widget/status_card.dart';
import 'package:gebha_driver/features/access/presentation/view_model/access_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// The application is with the team.
class PendingApplication extends StatelessWidget {
  const PendingApplication(this.application, {super.key});

  final DriverApplication application;

  void _onAccessChanged(BuildContext context, BaseState<AccountAccess>? state) {
    AppToast.hide();
    switch (state) {
      case null || LoadingState():
        break;
      case ErrorState(:final error):
        AppToast.show(context, error, tone: BannerTone.danger);
      case SuccessState(data: AccountAccess.notDriver):
        AppToast.show(context, context.l10n.accountNotApprovedYet);
      case SuccessState(:final data):
        serviceLocator<AppNavigation>().openStartOf(data);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: AppSpacing.lg,
      children: [
        ScreenIntro(
          title: context.l10n.applicationPendingTitle,
          subtitle: context.l10n.applicationPendingSubtitle,
        ),
        StatusCard(
          icon: Icons.schedule,
          tone: ChipTone.warning,
          title: context.l10n.applicationPendingStatus,
          lines: [
            Text(
              context.l10n.reviewUsuallyTakes,
              textAlign: TextAlign.center,
              style: context.text.caption,
            ),
            if (application.submittedAt case final time?)
              Text(
                context.l10n.applicationSentAt(formatOrderTime(time)),
                textAlign: TextAlign.center,
                style: context.text.caption,
              ),
          ],
        ),
        const ReviewSteps(),
        if (application.documents.isNotEmpty)
          DocumentList(
            documents: {
              for (final kind in application.documents)
                kind: StatusChip(
                  label: context.l10n.documentUploaded,
                  tone: ChipTone.brand,
                ),
            },
          ),
        BlocConsumer<AccessCubit, BaseState<AccountAccess>?>(
          listener: _onAccessChanged,
          builder: (context, state) => CustomButton(
            title: context.l10n.checkAgain,
            kind: ButtonKind.secondary,
            isLoading: state is LoadingState,
            onTap: context.read<AccessCubit>().check,
          ),
        ),
      ],
    );
  }
}
