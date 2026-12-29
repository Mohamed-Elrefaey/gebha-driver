import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/routes/app_navigation.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/widgets/app_icon.dart';
import 'package:gebha_driver/core/widgets/empty_state.dart';
import 'package:gebha_driver/core/widgets/tab_status.dart';
import 'package:gebha_driver/features/access/domain/entities/driver_application.dart';
import 'package:gebha_driver/features/access/presentation/view/widget/application_skeleton.dart';
import 'package:gebha_driver/features/access/presentation/view/widget/pending_application.dart';
import 'package:gebha_driver/features/access/presentation/view/widget/rejected_application.dart';
import 'package:gebha_driver/features/access/presentation/view_model/application_cubit.dart';
import 'package:gebha_driver/features/auth/presentation/view/widget/sign_out_button.dart';
import 'package:gebha_driver/features/notifications/presentation/view_model/push_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// The first screen of an account that is not a driver's. It follows the
/// application live and stays open under the signup screen.
class WaitingApprovalScreen extends StatelessWidget {
  const WaitingApprovalScreen({super.key});

  static ApplicationStatus? _statusOf(BaseState<DriverApplication>? state) =>
      switch (state) {
        SuccessState(:final data) => data.status,
        _ => null,
      };

  void _onStatusChanged(
    BuildContext context,
    BaseState<DriverApplication>? state,
  ) {
    final route = ModalRoute.of(context);
    // Already on its way out.
    if (route == null || !route.isActive) return;
    switch (_statusOf(state)) {
      case null:
        break;
      case ApplicationStatus.draft:
        if (route.isCurrent) Navigator.pushNamed(context, AppRoutes.signup);
      case ApplicationStatus.pending:
        // Closes the signup screen it was sent from.
        if (!route.isCurrent) {
          Navigator.popUntil(context, (other) => other == route);
        }
        // Now there is an answer to wait for.
        context.read<PushCubit>().askPermission();
      case ApplicationStatus.rejected:
        context.read<PushCubit>().askPermission();
      case ApplicationStatus.approved:
        serviceLocator<AppNavigation>().openStartOf(AccountAccess.driver);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocConsumer<ApplicationCubit, BaseState<DriverApplication>?>(
          listenWhen: (before, after) => _statusOf(before) != _statusOf(after),
          listener: _onStatusChanged,
          builder: (context, state) => SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              spacing: AppSpacing.lg,
              children: [
                switch (state) {
                  null || LoadingState() => const ApplicationSkeleton(),
                  ErrorState(:final error) => TabError(
                    message: error,
                    onRetry: context.read<ApplicationCubit>().load,
                  ),
                  SuccessState(:final data) => switch (data.status) {
                    ApplicationStatus.draft => EmptyState(
                      icon: AppIcons.user,
                      title: context.l10n.applicationDraftTitle,
                      message: context.l10n.applicationDraftMessage,
                      actionTitle: context.l10n.applicationDraftAction,
                      onAction: () =>
                          Navigator.pushNamed(context, AppRoutes.signup),
                    ),
                    ApplicationStatus.pending => PendingApplication(data),
                    ApplicationStatus.rejected => RejectedApplication(data),
                    // Home is opening.
                    ApplicationStatus.approved => const ApplicationSkeleton(),
                  },
                },
                if (state is ErrorState || state is SuccessState)
                  const SignOutButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
