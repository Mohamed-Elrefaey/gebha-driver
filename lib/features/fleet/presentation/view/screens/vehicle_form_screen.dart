import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/core/widgets/screen_header.dart';
import 'package:gebha_driver/core/widgets/skeleton.dart';
import 'package:gebha_driver/core/widgets/tab_status.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';
import 'package:gebha_driver/features/fleet/domain/entities/vehicle_form.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/vehicle_form_labels.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/vehicle_form_page_view.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/submit_vehicle_form_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/vehicle_form_cubit.dart';
import 'package:gebha_driver/features/tracking/presentation/view_model/location_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// Where the driver photographs the vehicle, page by page, to take it or to hand
/// it in.
class VehicleFormScreen extends StatefulWidget {
  const VehicleFormScreen({super.key, required this.stage});

  final ShiftStage stage;

  @override
  State<VehicleFormScreen> createState() => _VehicleFormScreenState();
}

class _VehicleFormScreenState extends State<VehicleFormScreen> {
  @override
  void initState() {
    super.initState();
    context.read<LocationCubit>().load();
  }

  void _onSubmitted(BuildContext context, BaseState<void>? state) {
    switch (state) {
      case null || LoadingState():
        AppToast.hide();
      case ErrorState(:final error):
        AppToast.show(context, error, tone: BannerTone.danger);
      case SuccessState():
        AppToast.show(
          context,
          context.l10n.vehicleFormSaved,
          tone: BannerTone.success,
        );
        _leave();
    }
  }

  /// Something else moved the shift on, for example the management.
  void _onShift(BuildContext context, BaseState<Shift>? state) {
    if (state case SuccessState(:final data)
        when data.status.stage != widget.stage) {
      _leave();
    }
  }

  /// Back to the shift, also from the settings.
  void _leave() {
    if (!(ModalRoute.of(context)?.isActive ?? false)) return;
    Navigator.popUntil(
      context,
      (route) => route.isFirst || route.settings.name == AppRoutes.shift,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<VehicleFormCubit>();
    return MultiBlocListener(
      listeners: [
        BlocListener<SubmitVehicleFormCubit, BaseState<void>?>(
          listener: _onSubmitted,
        ),
        BlocListener<ShiftCubit, BaseState<Shift>?>(listener: _onShift),
      ],
      child: BlocBuilder<VehicleFormCubit, BaseState<VehicleFormView>?>(
        builder: (context, state) {
          final view = switch (state) {
            SuccessState(:final data) => data,
            _ => null,
          };
          return PopScope(
            canPop: view == null || view.page == view.form.pages.first,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) cubit.back();
            },
            child: Scaffold(
              body: SafeArea(
                child: Column(
                  children: [
                    ScreenHeader(title: widget.stage.title(l10n)),
                    if (view != null) _Progress(view),
                    Expanded(
                      child: switch (state) {
                        ErrorState(:final error) => SingleChildScrollView(
                          child: TabError(
                            message: error,
                            onRetry: () => cubit.load(widget.stage),
                          ),
                        ),
                        // The key gives every page its own fields and scroll
                        // position.
                        _ when view != null => VehicleFormPageView(
                          key: ValueKey(view.page),
                          view: view,
                        ),
                        _ => const _FormSkeleton(),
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
}

class _Progress extends StatelessWidget {
  const _Progress(this.view);

  final VehicleFormView view;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pages = view.form.pages;
    final number = pages.indexOf(view.page) + 1;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Text(
            l10n.vehicleFormStep(number, pages.length, view.page.title(l10n)),
            style: context.text.captionBold,
          ),
          // The text above says the same.
          ExcludeSemantics(
            child: LinearProgressIndicator(
              value: number / pages.length,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              color: context.colors.primary,
              backgroundColor: context.colors.line,
            ),
          ),
        ],
      ),
    );
  }
}

class _FormSkeleton extends StatelessWidget {
  const _FormSkeleton();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(AppSpacing.xl),
    child: Skeleton(
      child: Column(
        spacing: AppSpacing.lg,
        children: [
          SkeletonBox(height: 180),
          SkeletonBox(height: AppSizes.control),
        ],
      ),
    ),
  );
}
