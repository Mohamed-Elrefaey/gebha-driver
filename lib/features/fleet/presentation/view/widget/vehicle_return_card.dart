import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/shift_card.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/vehicle_return_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// Starts handing the vehicle in, and takes that back. The server decides
/// whether it may, for example when an order is still open.
class VehicleReturnCard extends StatelessWidget {
  const VehicleReturnCard({super.key});

  void _onStateChanged(BuildContext context, BaseState<void>? state) {
    if (state case ErrorState(:final error)) {
      AppToast.show(context, error, tone: BannerTone.danger);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final status = switch (context.watch<ShiftCubit>().state) {
      SuccessState(:final data) => data.status,
      _ => null,
    };
    final cubit = context.read<VehicleReturnCubit>();
    return BlocConsumer<VehicleReturnCubit, BaseState<void>?>(
      listener: _onStateChanged,
      builder: (context, state) => ShiftCard(
        icon: Icons.assignment_return_outlined,
        title: l10n.returnVehicle,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            Text(switch (status) {
              ShiftStatus.awaitingPickup => l10n.returnBeforePickup,
              ShiftStatus.returning => l10n.returnStartedHint,
              ShiftStatus.settling => l10n.shiftNextReview,
              _ => l10n.returnHint,
            }, style: context.text.caption),
            if (status == ShiftStatus.returning)
              CustomButton(
                title: l10n.returnCancel,
                kind: ButtonKind.secondary,
                isLoading: state is LoadingState,
                onTap: cubit.cancel,
              )
            else
              CustomButton(
                title: l10n.returnVehicle,
                isLoading: state is LoadingState,
                onTap: status == ShiftStatus.active ? cubit.start : null,
              ),
          ],
        ),
      ),
    );
  }
}
