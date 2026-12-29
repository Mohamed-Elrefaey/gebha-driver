import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/utils/app_dialogs.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/features/auth/presentation/view_model/sign_out_cubit.dart';
import 'package:material_ui/material_ui.dart';

class SignOutButton extends StatelessWidget {
  const SignOutButton({super.key});

  void _onStateChanged(BuildContext context, BaseState<void>? state) {
    switch (state) {
      case null:
        break;
      case LoadingState():
        AppToast.hide();
        AppDialogs.showLoadingDialog(context);
      case ErrorState(:final error):
        Navigator.pop(context);
        AppToast.show(context, error, tone: BannerTone.danger);
      case SuccessState():
        // `Session.ended` opens login, however the session ends.
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SignOutCubit, BaseState<void>?>(
      listener: _onStateChanged,
      child: CustomButton(
        title: context.l10n.signOut,
        kind: ButtonKind.danger,
        onTap: context.read<SignOutCubit>().signOut,
      ),
    );
  }
}
