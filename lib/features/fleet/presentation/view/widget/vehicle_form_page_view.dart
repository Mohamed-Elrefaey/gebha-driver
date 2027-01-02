import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';
import 'package:gebha_driver/features/fleet/domain/entities/vehicle_form.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/fuel_level_picker.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/odometer_field.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/vehicle_form_labels.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/vehicle_form_layout.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/vehicle_photo_box.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/vehicle_review.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/vehicle_form_cubit.dart';
import 'package:gebha_driver/features/tracking/presentation/view/widget/location_card.dart';
import 'package:material_ui/material_ui.dart';

/// One page of the form: its photos, and the reading or the level under them.
class VehicleFormPageView extends StatelessWidget {
  const VehicleFormPageView({super.key, required this.view});

  final VehicleFormView view;

  /// Of the vehicle before this stage, for the driver to compare with.
  int? _lastKm(BuildContext context) =>
      switch (context.watch<ShiftCubit>().state) {
        SuccessState(:final data) => switch (view.form.stage) {
          ShiftStage.pickup => data.lastOdometerKm,
          ShiftStage.handIn => data.startKm,
        },
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final VehicleFormView(:form, :page, :refused) = view;
    final refusal = refused == null ? null : refusalMessage(l10n, refused);
    return VehicleFormLayout(
      view: view,
      children: [
        if (refusal != null &&
            (page == VehicleFormPage.review || refused!.concerns(page)))
          AppBanner(
            tone: view.confirmsJump ? BannerTone.warning : BannerTone.danger,
            title: l10n.shiftWorkRefusedTitle,
            message: refusal,
          ),
        if (page == form.pages.first && refused == null)
          LocationCard(
            hasOpenOrder: false,
            reason: (
              l10n.locationForPhotosTitle,
              l10n.locationForPhotosMessage,
            ),
          ),
        if (page == VehicleFormPage.review)
          VehicleReview(form: form)
        else
          for (final kind in page.photos)
            VehiclePhotoBox(view: view, kind: kind),
        if (page == VehicleFormPage.odometer) ...[
          OdometerField(km: form.odometerKm),
          if (_lastKm(context) case final km?)
            Text(
              l10n.vehicleLastReading(formatOdometer(km)),
              style: context.text.caption,
            ),
        ],
        if (page == VehicleFormPage.fuel) ...[
          Text(l10n.vehicleFuelQuestion, style: context.text.captionBold),
          FuelLevelPicker(
            level: form.fuel,
            onChanged: context.read<VehicleFormCubit>().setFuel,
          ),
        ],
      ],
    );
  }
}
