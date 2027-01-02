import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/l10n/locale_cubit.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/theme/theme_mode_cubit.dart';
import 'package:gebha_driver/core/utils/egyptian_phone.dart';
import 'package:gebha_driver/core/widgets/app_card.dart';
import 'package:gebha_driver/core/widgets/tab_status.dart';
import 'package:gebha_driver/features/account/domain/entities/driver_profile.dart';
import 'package:gebha_driver/features/account/presentation/view/widget/language_picker.dart';
import 'package:gebha_driver/features/account/presentation/view/widget/online_switch.dart';
import 'package:gebha_driver/features/account/presentation/view/widget/profile_photo.dart';
import 'package:gebha_driver/features/account/presentation/view/widget/profile_skeleton.dart';
import 'package:gebha_driver/features/account/presentation/view/widget/support_entry.dart';
import 'package:gebha_driver/features/account/presentation/view/widget/theme_mode_picker.dart';
import 'package:gebha_driver/features/account/presentation/view_model/account_cubit.dart';
import 'package:gebha_driver/features/auth/presentation/view/widget/sign_out_button.dart';
import 'package:material_ui/material_ui.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<ThemeModeCubit>();
    final locale = context.watch<LocaleCubit>();
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.xl)
            .add(EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom)),
        children: [
          Text(context.l10n.tabAccount, style: context.text.title),
          const SizedBox(height: AppSpacing.lg),
          BlocBuilder<AccountCubit, BaseState<DriverProfile>?>(
            builder: (context, state) => switch (state) {
              null || LoadingState() => const ProfileSkeleton(),
              ErrorState(:final error) => TabError(
                message: error,
                onRetry: context.read<AccountCubit>().load,
              ),
              SuccessState(:final data) => _Profile(data),
            },
          ),
          const Padding(
            padding: EdgeInsets.only(top: AppSpacing.xxl),
            child: OnlineSwitch(),
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text(context.l10n.appearance, style: context.text.heading),
          const SizedBox(height: AppSpacing.sm),
          ThemeModePicker(mode: themeMode.state, onChanged: themeMode.choose),
          const SizedBox(height: AppSpacing.xxl),
          Text(context.l10n.language, style: context.text.heading),
          const SizedBox(height: AppSpacing.sm),
          LanguagePicker(locale: locale.state, onChanged: locale.choose),
          const SizedBox(height: AppSpacing.xxl),
          const SupportChatEntry(),
          const SizedBox(height: AppSpacing.sm),
          const SupportEntry(),
          const SizedBox(height: AppSpacing.lg),
          const SignOutButton(),
        ],
      ),
    );
  }
}

class _Profile extends StatelessWidget {
  const _Profile(this.profile);

  final DriverProfile profile;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ProfilePhoto(path: profile.photo, name: profile.name),
        const SizedBox(height: AppSpacing.sm),
        Text(
          profile.name,
          textAlign: TextAlign.center,
          style: context.text.heading,
        ),
        if (profile.phone.isNotEmpty)
          Text(
            EgyptianPhone.toDisplay(profile.phone),
            style: context.text.caption,
          ),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          onTap: () => Navigator.pushNamed(context, AppRoutes.editProfile),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.editProfile,
                  style: context.text.bodyBold,
                ),
              ),
              Icon(Icons.edit_outlined, color: context.colors.primaryDark),
            ],
          ),
        ),
      ],
    );
  }
}
