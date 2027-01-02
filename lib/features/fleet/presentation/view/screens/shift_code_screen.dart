import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/app_dialogs.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/core/widgets/screen_header.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/shift_code_field.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_code_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// Where one of Gebha's own drivers writes the code of their shift.
class ShiftCodeScreen extends StatefulWidget {
  const ShiftCodeScreen({super.key});

  @override
  State<ShiftCodeScreen> createState() => _ShiftCodeScreenState();
}

class _ShiftCodeScreenState extends State<ShiftCodeScreen> {
  final _controller = TextEditingController();

  String get _code => ShiftCodeField.codeOf(_controller.text);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_code.length < ShiftCodeField.length) return;
    FocusScope.of(context).unfocus();
    context.read<ShiftCodeCubit>().submit(_code);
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
        navigator.pop();
        navigator.pushNamedAndRemoveUntil(AppRoutes.opening, (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<ShiftCodeCubit, BaseState<void>?>(
      listener: _onStateChanged,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              ScreenHeader(title: l10n.fleetDrivers),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.sm,
                    AppSpacing.xl,
                    AppSpacing.lg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.xl,
                    children: [
                      Text(
                        l10n.shiftCodeHint,
                        style: context.text.body.copyWith(
                          color: context.colors.inkSecondary,
                        ),
                      ),
                      ShiftCodeField(
                        controller: _controller,
                        onSubmitted: _submit,
                      ),
                      ListenableBuilder(
                        listenable: _controller,
                        builder: (context, _) => CustomButton(
                          title: l10n.shiftCodeEnter,
                          onTap: _code.length == ShiftCodeField.length
                              ? _submit
                              : null,
                        ),
                      ),
                      AppBanner(
                        title: l10n.shiftCodeOnceTitle,
                        message: l10n.shiftCodeOnceMessage,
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
