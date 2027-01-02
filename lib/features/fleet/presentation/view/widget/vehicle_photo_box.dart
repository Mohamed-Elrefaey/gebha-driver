import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';
import 'package:gebha_driver/features/fleet/domain/entities/vehicle_form.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/vehicle_form_labels.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/vehicle_form_cubit.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_photo.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/photo_box.dart';
import 'package:material_ui/material_ui.dart';

/// The photo of one [kind], which can be taken again until the form is sent.
class VehiclePhotoBox extends StatelessWidget {
  const VehiclePhotoBox({super.key, required this.view, required this.kind});

  final VehicleFormView view;
  final ShiftPhotoKind kind;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final photo = view.form.photoOf(kind);
    final error = switch (view.photoError) {
      (final failed, final message) when failed == kind => message,
      _ => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        // The empty box has the title inside.
        if (photo != null)
          Text(kind.label(l10n), style: context.text.captionBold),
        PhotoBox(
          title: kind.label(l10n),
          hint: kind.hint(l10n),
          photo: photo == null
              ? null
              : OrderPhoto(file: '${view.form.folder}/${photo.file}'),
          error: error,
          onTake: () => context.read<VehicleFormCubit>().take(kind),
        ),
      ],
    );
  }
}
