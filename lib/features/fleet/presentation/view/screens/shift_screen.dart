import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/egyptian_phone.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/core/widgets/inline_error.dart';
import 'package:gebha_driver/core/widgets/skeleton.dart';
import 'package:gebha_driver/core/widgets/tab_status.dart';
import 'package:gebha_driver/features/access/presentation/view/widget/status_card.dart';
import 'package:gebha_driver/features/fleet/domain/entities/fleet_driver.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/shift_card.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/shift_labels.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/shift_skeleton.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/shift_steps.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/shift_work_banner.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/shift_workday.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/vehicle_form_labels.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/fleet_driver_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_work_cubit.dart';
import 'package:gebha_driver/features/signup/presentation/view/widget/signup_labels.dart';
import 'package:material_ui/material_ui.dart';

/// The first screen of one of Gebha's own drivers: where their shift is, and what
/// comes next. It stays open under the others, so it always follows the shift.
class ShiftScreen extends StatelessWidget {
  const ShiftScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          const _TopBar(),
          const ShiftWorkBanner(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.md,
              AppSpacing.xl,
              0,
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: BlocBuilder<ShiftCubit, BaseState<Shift>?>(
                builder: (context, state) => switch (state) {
                  null || LoadingState() => const ShiftSkeleton(),
                  ErrorState(:final error) => TabError(
                    message: error,
                    onRetry: context.read<ShiftCubit>().load,
                  ),
                  SuccessState(:final data) => _Shift(data),
                },
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(
      AppSpacing.xl,
      AppSpacing.xs,
      AppSpacing.xl,
      0,
    ),
    child: Row(
      children: [
        Expanded(child: Text(context.l10n.myShift, style: context.text.title)),
        SizedBox.square(
          dimension: AppSizes.touchTarget,
          child: IconButton(
            tooltip: context.l10n.shiftSettings,
            padding: EdgeInsets.zero,
            style: IconButton.styleFrom(
              backgroundColor: context.colors.surface,
              side: BorderSide(color: context.colors.line),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.shiftSettings),
            icon: Icon(
              Icons.settings_outlined,
              color: context.colors.inkPrimary,
            ),
          ),
        ),
      ],
    ),
  );
}

class _Shift extends StatelessWidget {
  const _Shift(this.shift);

  final Shift shift;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final status = shift.status;
    final workStage = switch (context.watch<ShiftWorkCubit>().state) {
      SuccessState(:final data) => data.work?.stage,
      _ => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        StatusCard(
          icon: status.icon,
          tone: status.tone,
          title: status.title(l10n),
          lines: [
            if (status.next(l10n) case final next?)
              Text(
                next,
                textAlign: TextAlign.center,
                style: context.text.caption,
              ),
          ],
        ),
        // The banner has the work that was sent, and the button to correct it.
        if (status.stage case final stage? when stage != workStage)
          _PhotosButton(stage),
        if (status != ShiftStatus.awaitingPickup) ShiftWorkday(shift: shift),
        ShiftSteps(status: status),
        _Vehicle(shift),
        _Driver(shift),
      ],
    );
  }
}

/// Starts the photos, or goes on with them.
class _PhotosButton extends StatelessWidget {
  const _PhotosButton(this.stage);

  final ShiftStage stage;

  @override
  Widget build(BuildContext context) {
    return CustomButton(
      title: stage.start(context.l10n),
      onTap: () =>
          Navigator.pushNamed(context, AppRoutes.vehicleForm, arguments: stage),
    );
  }
}

class _Vehicle extends StatelessWidget {
  const _Vehicle(this.shift);

  final Shift shift;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final vehicle = shift.vehicle;
    return ShiftCard(
      icon: vehicle.type?.icon ?? Icons.two_wheeler,
      title: l10n.shiftVehicle,
      details: [
        if (vehicle.type case final type?)
          (l10n.shiftVehicleType, type.label(l10n)),
        if (vehicle.model.isNotEmpty) (l10n.shiftVehicleModel, vehicle.model),
        if (vehicle.plateNumber case final plate?) (l10n.plateNumber, plate),
        if (shift.startKm case final km?)
          (l10n.shiftStartKm, formatOdometer(km))
        else if (shift.lastOdometerKm case final km?)
          (l10n.shiftLastKm, formatOdometer(km)),
      ],
    );
  }
}

class _Driver extends StatelessWidget {
  const _Driver(this.shift);

  final Shift shift;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<FleetDriverCubit, BaseState<FleetDriver>?>(
      builder: (context, state) => ShiftCard(
        icon: Icons.badge_outlined,
        title: l10n.shiftDriver,
        details: [
          (l10n.shiftDriverName, shift.driverName),
          if (state case SuccessState(:final data)) ...[
            if (data.phone.isNotEmpty)
              (l10n.phoneNumber, EgyptianPhone.toDisplay(data.phone)),
            if (data.licenseExpiry case final day?)
              (l10n.shiftLicenseUntil, formatDay(day)),
          ],
          if (shift.startedAt case final time?)
            (l10n.shiftStartedAt, formatOrderTime(time)),
        ],
        child: switch (state) {
          null || LoadingState() => const Skeleton(
            child: SkeletonBox(height: AppSpacing.lg),
          ),
          ErrorState(:final error) => InlineError(
            message: error,
            onRetry: context.read<FleetDriverCubit>().load,
          ),
          SuccessState() => null,
        },
      ),
    );
  }
}
