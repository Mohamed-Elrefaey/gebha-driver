import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/widgets/app_icon.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/core/widgets/empty_state.dart';
import 'package:gebha_driver/features/access/presentation/view_model/access_cubit.dart';
import 'package:gebha_driver/features/auth/presentation/view/widget/sign_out_button.dart';
import 'package:material_ui/material_ui.dart';

/// For an account that is not a driver's.
class WaitingApprovalScreen extends StatelessWidget {
  const WaitingApprovalScreen({super.key});

  void _onAccessChanged(BuildContext context, BaseState<AccountAccess>? state) {
    AppToast.hide();
    switch (state) {
      case null || LoadingState():
        break;
      case ErrorState(:final error):
        AppToast.show(context, error, tone: BannerTone.danger);
      case SuccessState(data: AccountAccess.notDriver):
        AppToast.show(context, 'الحساب لسه متوافقش عليه');
      case SuccessState(:final data):
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.startOf(data),
          (_) => false,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              spacing: AppSpacing.md,
              children: [
                const EmptyState(
                  icon: AppIcons.user,
                  title: 'حسابك لسه متوافقش عليه ككابتن',
                  message:
                      'أول ما يتوافق عليه، دوس «اتأكد تاني» وهتدخل على طول.',
                ),
                BlocConsumer<AccessCubit, BaseState<AccountAccess>?>(
                  listener: _onAccessChanged,
                  builder: (context, state) => CustomButton(
                    title: 'اتأكد تاني',
                    isLoading: state is LoadingState,
                    onTap: context.read<AccessCubit>().check,
                  ),
                ),
                const SignOutButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
