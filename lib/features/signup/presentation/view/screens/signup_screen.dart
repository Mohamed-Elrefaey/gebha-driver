import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/core/widgets/screen_header.dart';
import 'package:gebha_driver/core/widgets/tab_status.dart';
import 'package:gebha_driver/features/signup/domain/entities/driver_application.dart';
import 'package:gebha_driver/features/signup/domain/entities/signup_view.dart';
import 'package:gebha_driver/features/signup/presentation/view/widget/details_step.dart';
import 'package:gebha_driver/features/signup/presentation/view/widget/photo_step.dart';
import 'package:gebha_driver/features/signup/presentation/view/widget/review_step.dart';
import 'package:gebha_driver/features/signup/presentation/view/widget/signup_labels.dart';
import 'package:gebha_driver/features/signup/presentation/view/widget/signup_progress.dart';
import 'package:gebha_driver/features/signup/presentation/view/widget/signup_skeleton.dart';
import 'package:gebha_driver/features/signup/presentation/view/widget/vehicle_docs_step.dart';
import 'package:gebha_driver/features/signup/presentation/view/widget/vehicle_step.dart';
import 'package:gebha_driver/features/signup/presentation/view_model/save_draft_cubit.dart';
import 'package:gebha_driver/features/signup/presentation/view_model/signup_cubit.dart';
import 'package:gebha_driver/features/signup/presentation/view_model/signup_photos_cubit.dart';
import 'package:gebha_driver/features/signup/presentation/view_model/submit_application_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// The application of a driver, or the correction of a rejected one.
class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  bool _hasLoaded = false;

  void _onApplication(BuildContext context, BaseState<SignupView>? state) {
    if (state case SuccessState(:final data)) {
      if (data.application.isSent) return _leave();
      if (_hasLoaded) return;
      _hasLoaded = true;
      context.read<SignupPhotosCubit>().recover(data.application);
    }
  }

  void _onSaved(BuildContext context, BaseState<void>? state) {
    switch (state) {
      case null || LoadingState():
        AppToast.hide();
      case ErrorState(:final error):
        AppToast.show(context, error, tone: BannerTone.danger);
      case SuccessState():
        context.read<SignupCubit>().next();
    }
  }

  void _onSubmitted(
    BuildContext context,
    BaseState<Set<ApplicationItem>>? state,
  ) {
    switch (state) {
      case null || LoadingState():
        AppToast.hide();
      case ErrorState(:final error):
        AppToast.show(context, error, tone: BannerTone.danger);
      case SuccessState(:final data) when data.isEmpty:
        _leave();
      case SuccessState(:final data):
        context.read<SignupCubit>().report(data);
        AppToast.show(
          context,
          context.l10n.signupIncomplete,
          tone: BannerTone.danger,
        );
    }
  }

  /// Back to the waiting screen, which is under this one. The answer of the
  /// server, the live application and the waiting screen can all ask for it.
  void _leave() {
    if (!(ModalRoute.of(context)?.isActive ?? false)) return;
    Navigator.popUntil(
      context,
      (route) =>
          route.isFirst || route.settings.name == AppRoutes.waitingApproval,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<SignupCubit, BaseState<SignupView>?>(
          listener: _onApplication,
        ),
        BlocListener<SaveDraftCubit, BaseState<void>?>(listener: _onSaved),
        BlocListener<SubmitApplicationCubit, BaseState<Set<ApplicationItem>>?>(
          listener: _onSubmitted,
        ),
      ],
      child: BlocBuilder<SignupCubit, BaseState<SignupView>?>(
        builder: (context, state) {
          final view = switch (state) {
            SuccessState(:final data) when !data.application.isSent => data,
            _ => null,
          };
          return PopScope(
            canPop: view == null || view.step == view.steps.first,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) context.read<SignupCubit>().back();
            },
            child: Scaffold(
              body: SafeArea(
                child: Column(
                  children: [
                    ScreenHeader(
                      title:
                          view?.title(context.l10n) ?? context.l10n.signupTitle,
                    ),
                    if (view != null) SignupProgress(view: view),
                    Expanded(
                      child: switch (state) {
                        ErrorState(:final error) => SingleChildScrollView(
                          child: TabError(
                            message: error,
                            onRetry: context.read<SignupCubit>().load,
                          ),
                        ),
                        _ when view != null => _step(view),
                        _ => const SignupSkeleton(),
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// The key gives every step its own fields and scroll position.
  static Widget _step(SignupView view) {
    final key = ValueKey(view.step);
    PhotoStep photo(DriverDocument document) =>
        PhotoStep(key: key, view: view, document: document);
    return switch (view.step) {
      SignupStep.details => DetailsStep(key: key, view: view),
      SignupStep.idFront => photo(DriverDocument.idFront),
      SignupStep.idBack => photo(DriverDocument.idBack),
      SignupStep.selfie => photo(DriverDocument.selfie),
      SignupStep.vehicle => VehicleStep(key: key, view: view),
      SignupStep.vehicleDocs => VehicleDocsStep(
        key: key,
        view: view,
        vehicle: view.application.vehicle ?? DriverVehicle.onFoot,
      ),
      SignupStep.review => ReviewStep(key: key, view: view),
    };
  }
}
