import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/features/signup/domain/entities/driver_application.dart';
import 'package:gebha_driver/features/signup/domain/entities/signup_view.dart';
import 'package:gebha_driver/features/signup/presentation/view/widget/signup_labels.dart';
import 'package:gebha_driver/features/signup/presentation/view/widget/signup_step_layout.dart';
import 'package:gebha_driver/features/signup/presentation/view_model/save_draft_cubit.dart';
import 'package:gebha_driver/features/signup/presentation/view_model/signup_cubit.dart';
import 'package:gebha_driver/features/signup/presentation/view_model/signup_photos_cubit.dart';
import 'package:material_ui/material_ui.dart';

class VehicleStep extends StatefulWidget {
  const VehicleStep({super.key, required this.view});

  final SignupView view;

  @override
  State<VehicleStep> createState() => _VehicleStepState();
}

class _VehicleStepState extends State<VehicleStep> {
  late DriverVehicle? _chosen = widget.view.application.vehicle;

  void _next() {
    void warn(String message) =>
        AppToast.show(context, message, tone: BannerTone.warning);

    final chosen = _chosen;
    if (chosen == null) return warn(context.l10n.vehicleRequired);
    if (chosen == widget.view.application.vehicle) {
      return context.read<SignupCubit>().next();
    }
    final photos = context.read<SignupPhotosCubit>();
    final isUploading = photos.photos.entries.any(
      (photo) =>
          photo.key.step == SignupStep.vehicleDocs && photo.value.isUploading,
    );
    // It would come back after its vehicle was changed.
    if (isUploading) return warn(context.l10n.waitForPhoto);
    photos.forgetVehicle();
    context.read<SaveDraftCubit>().saveVehicle(chosen);
  }

  @override
  Widget build(BuildContext context) {
    return SignupStepLayout(
      view: widget.view,
      title: context.l10n.chooseVehicle,
      subtitle: context.l10n.chooseVehicleSubtitle,
      onNext: _next,
      children: [
        for (final vehicle in DriverVehicle.values)
          _VehicleCard(
            vehicle: vehicle,
            isChosen: vehicle == _chosen,
            onTap: () => setState(() => _chosen = vehicle),
          ),
        AppBanner(
          title: context.l10n.vehicleChangeTitle,
          message: context.l10n.vehicleChangeMessage,
          tone: BannerTone.warning,
        ),
      ],
    );
  }
}

class _VehicleCard extends StatelessWidget {
  const _VehicleCard({
    required this.vehicle,
    required this.isChosen,
    required this.onTap,
  });

  final DriverVehicle vehicle;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ink = isChosen ? colors.primary : null;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: isChosen,
      child: Material(
        color: isChosen ? colors.primarySoft : colors.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(
            color: isChosen ? colors.primary : colors.line,
            width: isChosen ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              spacing: AppSpacing.md,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        vehicle.label(context.l10n),
                        style: context.text.bodyBold.copyWith(color: ink),
                      ),
                      Text(
                        vehicle.needs(context.l10n),
                        style: context.text.caption,
                      ),
                    ],
                  ),
                ),
                CircleAvatar(
                  backgroundColor: isChosen ? colors.primary : colors.muted,
                  foregroundColor: isChosen
                      ? colors.onPrimary
                      : colors.inkSecondary,
                  child: Icon(isChosen ? Icons.check : vehicle.icon),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
