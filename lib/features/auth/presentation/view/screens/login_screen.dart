import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/app_dialogs.dart';
import 'package:gebha_driver/core/utils/egyptian_phone.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/app_logo.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/core/widgets/text_form_field_widget.dart';
import 'package:gebha_driver/features/auth/domain/entities/phone_verification.dart';
import 'package:gebha_driver/features/auth/presentation/view_model/login_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/fleet_login_button.dart';
import 'package:material_ui/material_ui.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.notice});

  /// Why the last session ended, when the user did not end it.
  final String? notice;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<LoginCubit>().submitPhone(_phoneController.text);
  }

  void _onStateChanged(BuildContext context, BaseState<LoginStep>? state) {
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
      case SuccessState(:final data):
        navigator.pop();
        switch (data) {
          case PasswordRequired():
            navigator.pushNamed(AppRoutes.password, arguments: data);
          case CodeSent():
            navigator.pushNamed(AppRoutes.verifyPhone, arguments: data);
          case SignedIn():
            navigator.pushNamedAndRemoveUntil(AppRoutes.opening, (_) => false);
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LoginCubit, BaseState<LoginStep>?>(
      listener: _onStateChanged,
      child: Scaffold(
        body: SafeArea(
          // Scrolls when the keyboard is open; the Spacer still fills the rest.
          child: CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xxl,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        const SizedBox(height: AppSpacing.screenTop),
                        const AppLogo(),
                        const SizedBox(height: AppSpacing.md),
                        Text(context.l10n.appName, style: context.text.title),
                        const SizedBox(height: AppSpacing.section),
                        if (widget.notice case final notice?) ...[
                          AppBanner(
                            tone: BannerTone.warning,
                            title: context.l10n.signedOutTitle,
                            message: notice,
                          ),
                          const SizedBox(height: AppSpacing.xl),
                        ],
                        SizedBox(
                          width: double.infinity,
                          child: Text(
                            context.l10n.welcome,
                            style: context.text.bodyBold,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        SizedBox(
                          width: double.infinity,
                          child: Text(
                            context.l10n.loginSubtitle,
                            style: context.text.caption,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        TextFormFieldWidget(
                          controller: _phoneController,
                          myValidator: EgyptianPhone.validate,
                          keyboardType: TextInputType.phone,
                          inputFormatters: [EgyptianPhone.inputFormatter],
                          hintText: '01XXXXXXXXX',
                          title: context.l10n.phoneNumber,
                        ),
                        const SizedBox(height: AppSpacing.section),
                        CustomButton(
                          title: context.l10n.continueAction,
                          onTap: _submit,
                        ),
                        const Spacer(),
                        const FleetLoginButton(),
                        TextButton(
                          onPressed: () =>
                              Navigator.pushNamed(context, AppRoutes.terms),
                          child: Text(
                            context.l10n.continueMeansAgreement,
                            textAlign: TextAlign.center,
                            style: context.text.micro,
                          ),
                        ),
                      ],
                    ),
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
