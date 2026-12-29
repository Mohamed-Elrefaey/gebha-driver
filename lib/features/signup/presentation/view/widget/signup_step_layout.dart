import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/features/signup/domain/entities/signup_view.dart';
import 'package:gebha_driver/features/signup/presentation/view_model/save_draft_cubit.dart';
import 'package:gebha_driver/features/signup/presentation/view_model/signup_cubit.dart';
import 'package:gebha_driver/features/signup/presentation/view_model/submit_application_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// What every step has: a scrolling body, and the buttons under it.
class SignupStepLayout extends StatelessWidget {
  const SignupStepLayout({
    super.key,
    required this.view,
    required this.onNext,
    required this.children,
    this.title,
    this.subtitle,
    this.nextTitle,
    this.hasBack = true,
  });

  final SignupView view;
  final VoidCallback onNext;
  final List<Widget> children;
  final String? title;
  final String? subtitle;

  /// "Next" when it is null.
  final String? nextTitle;

  /// Never shown on the first step.
  final bool hasBack;

  @override
  Widget build(BuildContext context) {
    final rejection = view.application.rejection;
    final isBusy =
        context.watch<SaveDraftCubit>().state is LoadingState ||
        context.watch<SubmitApplicationCubit>().state is LoadingState;
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.lg,
              children: [
                if (view.application.isRejected && rejection != null)
                  AppBanner(
                    title: context.l10n.retakePhotosTitle,
                    message: rejection.reason,
                    tone: BannerTone.danger,
                  ),
                if (title case final title?)
                  Column(
                    spacing: AppSpacing.xs,
                    children: [
                      Text(
                        title,
                        style: context.text.heading,
                        textAlign: TextAlign.center,
                      ),
                      if (subtitle case final subtitle?)
                        Text(
                          subtitle,
                          style: context.text.caption,
                          textAlign: TextAlign.center,
                        ),
                    ],
                  ),
                ...children,
              ],
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: context.colors.surface,
            border: Border(top: BorderSide(color: context.colors.line)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.md,
            ),
            child: Row(
              spacing: AppSpacing.md,
              children: [
                Expanded(
                  flex: 2,
                  child: CustomButton(
                    title: nextTitle ?? context.l10n.next,
                    isLoading: isBusy,
                    onTap: onNext,
                  ),
                ),
                if (hasBack && view.step != view.steps.first)
                  Expanded(
                    child: CustomButton(
                      title: context.l10n.back,
                      kind: ButtonKind.secondary,
                      onTap: isBusy ? null : context.read<SignupCubit>().back,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
