import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/features/tracking/domain/entities/driver_location.dart';
import 'package:gebha_driver/features/tracking/presentation/view_model/location_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// Explains why the location is needed and asks for it. Takes no space once the
/// driver has allowed it.
class LocationCard extends StatelessWidget {
  const LocationCard({super.key, required this.hasOpenOrder, this.reason});

  /// A customer is waiting to see the driver on the map.
  final bool hasOpenOrder;

  /// The title and message in place of the ones about orders.
  final (String, String)? reason;

  @override
  Widget build(BuildContext context) {
    final access = switch (context.watch<LocationCubit>().state) {
      SuccessState(:final data) => data.access,
      _ => LocationAccess.granted,
    };
    if (access == LocationAccess.granted) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        spacing: AppSpacing.sm,
        children: [
          if (reason case (final title, final message))
            AppBanner(title: title, message: message)
          else if (hasOpenOrder)
            AppBanner(
              title: context.l10n.locationForCustomerTitle,
              message: context.l10n.locationForCustomerMessage,
              tone: BannerTone.warning,
            )
          else
            AppBanner(
              title: context.l10n.locationForOrdersTitle,
              message: context.l10n.locationForOrdersMessage,
            ),
          CustomButton(
            title: switch (access) {
              LocationAccess.deniedForever => context.l10n.openAppSettings,
              LocationAccess.turnedOff => context.l10n.turnOnLocation,
              _ => context.l10n.allowLocation,
            },
            kind: ButtonKind.secondary,
            onTap: context.read<LocationCubit>().allow,
          ),
        ],
      ),
    );
  }
}
