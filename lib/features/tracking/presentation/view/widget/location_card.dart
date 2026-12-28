import 'package:flutter_bloc/flutter_bloc.dart';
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
  const LocationCard({super.key, required this.hasOpenOrder});

  /// A customer is waiting to see the driver on the map.
  final bool hasOpenOrder;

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
          if (hasOpenOrder)
            const AppBanner(
              title: 'خلّي العميل يشوف مكانك',
              message:
                  'العميل بيتابعك على الخريطة لحد ما الطلب يوصل. بنبعت مكانك '
                  'والتطبيق مفتوح بس، وبنوقف أول ما الطلب يخلص.',
              tone: BannerTone.warning,
            )
          else
            const AppBanner(
              title: 'شوف الأقرب ليك الأول',
              message: 'محتاجين مكانك علشان نرتّب لك الطلبات من الأقرب للأبعد.',
            ),
          CustomButton(
            title: switch (access) {
              LocationAccess.deniedForever => 'افتح إعدادات التطبيق',
              LocationAccess.turnedOff => 'شغّل الموقع في الموبايل',
              _ => 'اسمح بالموقع',
            },
            kind: ButtonKind.secondary,
            onTap: context.read<LocationCubit>().allow,
          ),
        ],
      ),
    );
  }
}
