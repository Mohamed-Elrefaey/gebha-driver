import 'package:flutter_bloc/flutter_bloc.dart';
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
import 'package:gebha_driver/core/widgets/text_form_field_widget.dart';
import 'package:gebha_driver/features/auth/presentation/view_model/complete_profile_cubit.dart';
import 'package:gebha_driver/features/auth/presentation/view/widget/six_digit_field.dart';
import 'package:material_ui/material_ui.dart';

/// Shown once, after a new user confirms their phone number.
class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  late final _phoneController = TextEditingController(
    text: EgyptianPhone.toDisplay(
      context.read<CompleteProfileCubit>().phoneNumber ?? '',
    ),
  );
  final _passwordController = TextEditingController();
  bool _acceptedTerms = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<CompleteProfileCubit>().submit(
      name: _nameController.text,
      password: _passwordController.text,
    );
  }

  /// The box is only ticked by accepting on the terms screen itself.
  Future<void> _toggleTerms() async {
    if (_acceptedTerms) return setState(() => _acceptedTerms = false);
    final accepted = await Navigator.pushNamed(context, AppRoutes.terms);
    if (mounted && accepted == true) setState(() => _acceptedTerms = true);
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
    return BlocListener<CompleteProfileCubit, BaseState<void>?>(
      listener: _onStateChanged,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const ScreenHeader(title: 'إنشاء حساب'),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.sm,
                    AppSpacing.xl,
                    AppSpacing.lg,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.xl,
                      children: [
                        Text(
                          'دقيقة واحدة وحسابك يبقى جاهز',
                          style: context.text.body.copyWith(
                            color: context.colors.inkSecondary,
                          ),
                        ),
                        TextFormFieldWidget(
                          controller: _nameController,
                          title: 'الاسم',
                          hintText: 'اسمك زي ما تحب نناديك بيه',
                          keyboardType: TextInputType.name,
                          myValidator: (name) =>
                              name == null || name.trim().isEmpty
                              ? 'اكتب اسمك'
                              : null,
                        ),
                        TextFormFieldWidget(
                          controller: _phoneController,
                          title: 'رقم الموبايل',
                          hintText: '',
                          keyboardType: TextInputType.phone,
                          enabled: false,
                          myValidator: (_) => null,
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: AppSpacing.tight,
                          children: [
                            Text(
                              'اعمل باسورد من ${SixDigitField.length} أرقام',
                              style: context.text.captionBold,
                            ),
                            // Left visible, so a typo can't lock the user out.
                            SixDigitField(controller: _passwordController),
                            Text(
                              'هتدخل بيه المرة الجاية بدل الكود',
                              style: context.text.caption,
                            ),
                          ],
                        ),
                        CheckboxListTile(
                          value: _acceptedTerms,
                          onChanged: (_) => _toggleTerms(),
                          controlAffinity: ListTileControlAffinity.leading,
                          contentPadding: EdgeInsets.zero,
                          horizontalTitleGap: 0,
                          title: Text(
                            'أوافق على الشروط وسياسة الخصوصية',
                            style: context.text.caption,
                          ),
                        ),
                        ValueListenableBuilder(
                          valueListenable: _passwordController,
                          builder: (context, password, _) => CustomButton(
                            title: 'إنشاء الحساب',
                            onTap:
                                _acceptedTerms &&
                                    password.text.length == SixDigitField.length
                                ? _submit
                                : null,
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
