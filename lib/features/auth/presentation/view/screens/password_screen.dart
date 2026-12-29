import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/app_dialogs.dart';
import 'package:gebha_driver/core/utils/egyptian_phone.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/core/widgets/screen_header.dart';
import 'package:gebha_driver/features/auth/domain/entities/phone_verification.dart';
import 'package:gebha_driver/features/auth/presentation/view_model/password_cubit.dart';
import 'package:gebha_driver/core/widgets/six_digit_field.dart';
import 'package:material_ui/material_ui.dart';

/// Signs in a user whose number already has an account.
class PasswordScreen extends StatefulWidget {
  const PasswordScreen({super.key, required this.phoneNumber});

  final String phoneNumber;

  @override
  State<PasswordScreen> createState() => _PasswordScreenState();
}

class _PasswordScreenState extends State<PasswordScreen> {
  final _passwordController = TextEditingController();

  /// Android can confirm the number without a code, which signs the user in
  /// just as the password does.
  bool _isResetting = false;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    _isResetting = false;
    context.read<PasswordCubit>().signIn(
      phoneNumber: widget.phoneNumber,
      password: _passwordController.text,
    );
  }

  void _forgotPassword() {
    FocusScope.of(context).unfocus();
    _isResetting = true;
    context.read<PasswordCubit>().forgotPassword(widget.phoneNumber);
  }

  void _onStateChanged(
    BuildContext context,
    BaseState<PhoneVerification>? state,
  ) {
    final navigator = Navigator.of(context);
    switch (state) {
      case null:
        break;
      case LoadingState():
        AppToast.hide();
        AppDialogs.showLoadingDialog(context);
      case ErrorState(:final error):
        navigator.pop();
        _passwordController.clear();
        AppToast.show(context, error, tone: BannerTone.danger);
      case SuccessState(:final data):
        navigator.pop();
        _passwordController.clear();
        switch (data) {
          case CodeSent():
            navigator.pushNamed(AppRoutes.verifyReset, arguments: data);
          case SignedIn(isNewUser: false) when _isResetting:
            navigator.pushNamed(AppRoutes.resetPassword);
          case SignedIn():
            navigator.pushNamedAndRemoveUntil(AppRoutes.opening, (_) => false);
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final phone = EgyptianPhone.toDisplay(widget.phoneNumber);
    return BlocListener<PasswordCubit, BaseState<PhoneVerification>?>(
      listener: _onStateChanged,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              ScreenHeader(title: context.l10n.welcomeBack),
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
                        context.l10n.enterPasswordOf(phone),
                        style: context.text.body.copyWith(
                          color: context.colors.inkSecondary,
                        ),
                      ),
                      SixDigitField(
                        controller: _passwordController,
                        autofocus: true,
                        obscureText: true,
                        onCompleted: _submit,
                      ),
                      ValueListenableBuilder(
                        valueListenable: _passwordController,
                        builder: (context, password, _) => CustomButton(
                          title: context.l10n.signIn,
                          onTap: password.text.length == SixDigitField.length
                              ? _submit
                              : null,
                        ),
                      ),
                      CustomButton(
                        title: context.l10n.forgotPassword,
                        kind: ButtonKind.ghost,
                        onTap: _forgotPassword,
                      ),
                      CustomButton(
                        title: context.l10n.changeNumber,
                        kind: ButtonKind.ghost,
                        onTap: () => Navigator.pop(context),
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
