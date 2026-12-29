import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/app_dialogs.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/core/widgets/screen_header.dart';
import 'package:gebha_driver/features/auth/presentation/view_model/reset_password_cubit.dart';
import 'package:gebha_driver/core/widgets/six_digit_field.dart';
import 'package:material_ui/material_ui.dart';

/// Shown after a user who forgot their password confirms their number.
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<ResetPasswordCubit>().submit(_passwordController.text);
  }

  void _onStateChanged(BuildContext context, BaseState<void>? state) {
    final navigator = Navigator.of(context);
    switch (state) {
      case null:
        break;
      case LoadingState():
        AppToast.hide();
        AppDialogs.showLoadingDialog(context);
      case ErrorState(:final error):
        navigator.pop();
        AppToast.show(context, error, tone: BannerTone.danger);
      case SuccessState():
        navigator.pushNamedAndRemoveUntil(AppRoutes.opening, (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ResetPasswordCubit, BaseState<void>?>(
      listener: _onStateChanged,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              ScreenHeader(title: context.l10n.newPasswordTitle),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.sm,
                    AppSpacing.xl,
                    AppSpacing.lg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.xl,
                    children: [
                      Text(
                        context.l10n.newPasswordSubtitle(SixDigitField.length),
                        style: context.text.body.copyWith(
                          color: context.colors.inkSecondary,
                        ),
                      ),
                      // Left visible, so a typo can't lock the user out again.
                      SixDigitField(
                        controller: _passwordController,
                        autofocus: true,
                      ),
                      ValueListenableBuilder(
                        valueListenable: _passwordController,
                        builder: (context, password, _) => CustomButton(
                          title: context.l10n.saveAndSignIn,
                          onTap: password.text.length == SixDigitField.length
                              ? _submit
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
