import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/app_card.dart';
import 'package:gebha_driver/features/fleet/domain/entities/vehicle_form.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/vehicle_form_labels.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/vehicle_form_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// Everything that will be sent, a card for each page. Tapping one opens it.
class VehicleReview extends StatelessWidget {
  const VehicleReview({super.key, required this.form});

  final VehicleForm form;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        Text(l10n.vehicleReviewHint, style: context.text.caption),
        for (final page in form.pages)
          if (page != VehicleFormPage.review) _Page(form: form, page: page),
      ],
    );
  }
}

class _Page extends StatelessWidget {
  const _Page({required this.form, required this.page});

  static const double _thumbnail = 56;

  final VehicleForm form;
  final VehicleFormPage page;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final value = switch (page) {
      VehicleFormPage.odometer => switch (form.odometerKm) {
        final km? => formatOdometer(km),
        null => null,
      },
      VehicleFormPage.fuel => form.fuel?.label(l10n),
      _ => null,
    };
    return AppCard(
      onTap: () => context.read<VehicleFormCubit>().openPage(page),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Row(
            spacing: AppSpacing.sm,
            children: [
              Expanded(
                child: Text(page.title(l10n), style: context.text.bodyBold),
              ),
              if (value != null) Text(value, style: context.text.bodyBold),
              Icon(
                Icons.edit_outlined,
                size: AppSizes.statusIcon,
                color: context.colors.inkTertiary,
              ),
            ],
          ),
          if (vehicleFormProblem(l10n, form, page) case final problem?)
            Text(
              problem,
              style: context.text.caption.copyWith(
                color: context.colors.danger,
              ),
            ),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final kind in page.photos)
                if (form.photoOf(kind) case final photo?)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    child: Image.file(
                      File('${form.folder}/${photo.file}'),
                      width: _thumbnail,
                      height: _thumbnail,
                      cacheHeight:
                          (_thumbnail * MediaQuery.devicePixelRatioOf(context))
                              .round(),
                      fit: BoxFit.cover,
                      semanticLabel: kind.label(l10n),
                      errorBuilder: (context, _, _) => Container(
                        width: _thumbnail,
                        height: _thumbnail,
                        color: context.colors.muted,
                        child: const Icon(Icons.image_outlined),
                      ),
                    ),
                  ),
            ],
          ),
        ],
      ),
    );
  }
}
