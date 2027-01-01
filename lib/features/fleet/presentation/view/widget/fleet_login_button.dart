import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/fleet_enabled_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// The door of Gebha's own drivers. It takes no place while it is closed.
class FleetLoginButton extends StatelessWidget {
  const FleetLoginButton({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<FleetEnabledCubit, BaseState<bool>?>(
        builder: (context, state) => switch (state) {
          SuccessState(data: true) => CustomButton(
            title: context.l10n.fleetDrivers,
            kind: ButtonKind.secondary,
            onTap: () => Navigator.pushNamed(context, AppRoutes.shiftCode),
          ),
          _ => const SizedBox.shrink(),
        },
      );
}
