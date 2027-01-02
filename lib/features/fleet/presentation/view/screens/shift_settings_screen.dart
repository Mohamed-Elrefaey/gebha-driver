import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/l10n/locale_cubit.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/theme/theme_mode_cubit.dart';
import 'package:gebha_driver/core/widgets/screen_header.dart';
import 'package:gebha_driver/features/account/presentation/view/widget/language_picker.dart';
import 'package:gebha_driver/features/account/presentation/view/widget/support_entry.dart';
import 'package:gebha_driver/features/account/presentation/view/widget/theme_mode_picker.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/vehicle_return_card.dart';
import 'package:material_ui/material_ui.dart';

/// The settings of one of Gebha's own drivers. There is no way to sign out: the
/// session ends with the shift.
class ShiftSettingsScreen extends StatelessWidget {
  const ShiftSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final themeMode = context.watch<ThemeModeCubit>();
    final locale = context.watch<LocaleCubit>();
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(title: l10n.shiftSettings),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.xl),
                children: [
                  const VehicleReturnCard(),
                  const SizedBox(height: AppSpacing.lg),
                  CustomButton(
                    title: l10n.statementsTitle,
                    kind: ButtonKind.secondary,
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoutes.shiftStatements),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  Text(l10n.appearance, style: context.text.heading),
                  const SizedBox(height: AppSpacing.sm),
                  ThemeModePicker(
                    mode: themeMode.state,
                    onChanged: themeMode.choose,
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  Text(l10n.language, style: context.text.heading),
                  const SizedBox(height: AppSpacing.sm),
                  LanguagePicker(
                    locale: locale.state,
                    onChanged: locale.choose,
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  const SupportEntry(),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    l10n.shiftNoSignOut,
                    textAlign: TextAlign.center,
                    style: context.text.caption,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
