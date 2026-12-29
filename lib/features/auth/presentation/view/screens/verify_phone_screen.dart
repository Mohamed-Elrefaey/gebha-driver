import 'dart:async';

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
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/core/widgets/screen_header.dart';
import 'package:gebha_driver/features/auth/domain/entities/phone_verification.dart';
import 'package:gebha_driver/features/auth/presentation/view_model/verify_phone_cubit.dart';
import 'package:gebha_driver/core/widgets/six_digit_field.dart';
import 'package:material_ui/material_ui.dart';

class VerifyPhoneScreen extends StatefulWidget {
  const VerifyPhoneScreen({
    super.key,
    required this.codeSent,
    this.isPasswordReset = false,
  });

  final CodeSent codeSent;

  /// Whether a right code leads to choosing a new password.
  final bool isPasswordReset;

  @override
  State<VerifyPhoneScreen> createState() => _VerifyPhoneScreenState();
}

class _VerifyPhoneScreenState extends State<VerifyPhoneScreen> {
  static const int _resendSeconds = 45;

  final _codeController = TextEditingController();

  /// Replaced after a resend, because the old verification id stops working.
  late CodeSent _codeSent = widget.codeSent;
  late Timer _timer;
  int _secondsLeft = _resendSeconds;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer.cancel();
    _codeController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _secondsLeft = _resendSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _secondsLeft--);
      if (_secondsLeft == 0) timer.cancel();
    });
  }

  void _verify() {
    FocusScope.of(context).unfocus();
    context.read<VerifyPhoneCubit>().verifyCode(
      _codeSent,
      _codeController.text,
    );
  }

  void _resend() => context.read<VerifyPhoneCubit>().resendCode(_codeSent);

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
        AppToast.show(context, error, tone: BannerTone.danger);
      case SuccessState(:final data):
        navigator.pop();
        switch (data) {
          case CodeSent():
            _codeController.clear();
            _timer.cancel();
            setState(() {
              _codeSent = data;
              _startTimer();
            });
            AppToast.show(context, context.l10n.newCodeSent);
          case SignedIn(isNewUser: false) when widget.isPasswordReset:
            // The password screen stays below, to ask for another code.
            navigator.pushReplacementNamed(AppRoutes.resetPassword);
          case SignedIn():
            navigator.pushNamedAndRemoveUntil(AppRoutes.opening, (_) => false);
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final phone = EgyptianPhone.toDisplay(_codeSent.phoneNumber);
    return BlocListener<VerifyPhoneCubit, BaseState<PhoneVerification>?>(
      listener: _onStateChanged,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              ScreenHeader(title: context.l10n.verifyPhoneTitle),
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.xl,
                          AppSpacing.sm,
                          AppSpacing.xl,
                          AppSpacing.lg,
                        ),
                        child: Column(
                          spacing: AppSpacing.xl,
                          children: [
                            SizedBox(
                              width: double.infinity,
                              child: Text(
                                context.l10n.codeSentTo(
                                  SixDigitField.length,
                                  phone,
                                ),
                                style: context.text.body.copyWith(
                                  color: context.colors.inkSecondary,
                                ),
                              ),
                            ),
                            SixDigitField(
                              controller: _codeController,
                              autofocus: true,
                              autofillHints: const [AutofillHints.oneTimeCode],
                              onCompleted: _verify,
                            ),
                            if (_secondsLeft > 0)
                              Text(
                                context.l10n.resendCodeAfter(
                                  '00:${_secondsLeft.toString().padLeft(2, '0')}',
                                ),
                                style: context.text.caption.copyWith(
                                  color: context.colors.inkTertiary,
                                ),
                              )
                            else
                              CustomButton(
                                title: context.l10n.resendCode,
                                kind: ButtonKind.ghost,
                                width: null,
                                onTap: _resend,
                              ),
                            ValueListenableBuilder(
                              valueListenable: _codeController,
                              builder: (context, code, _) => CustomButton(
                                title: context.l10n.confirm,
                                onTap: code.text.length == SixDigitField.length
                                    ? _verify
                                    : null,
                              ),
                            ),
                            if (!widget.isPasswordReset)
                              CustomButton(
                                title: context.l10n.changeNumber,
                                kind: ButtonKind.ghost,
                                onTap: () => Navigator.pop(context),
                              ),
                            const Spacer(),
                            AppBanner(
                              tone: BannerTone.warning,
                              title: context.l10n.codeValidityTitle,
                              message: context.l10n.codeValidityMessage,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
