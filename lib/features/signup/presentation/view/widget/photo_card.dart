import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/widgets/app_card.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/core/widgets/inline_error.dart';
import 'package:gebha_driver/features/signup/domain/entities/driver_application.dart';
import 'package:gebha_driver/features/signup/domain/entities/photo_upload.dart';
import 'package:gebha_driver/features/signup/domain/entities/signup_view.dart';
import 'package:gebha_driver/features/signup/presentation/view/widget/signup_labels.dart';
import 'package:gebha_driver/features/signup/presentation/view_model/signup_photos_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// Takes one photo and shows how its upload goes.
class PhotoCard extends StatelessWidget {
  const PhotoCard({super.key, required this.view, required this.document});

  final SignupView view;
  final DriverDocument document;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<SignupPhotosCubit>();
    final photo = cubit.photos[document];
    final vehicle = view.application.vehicle;
    final label = document.labelFor(context.l10n, vehicle);
    final isAccepted = !view.application.canEdit(document);
    final isDone =
        view.hasPhoto(document) &&
        !(photo?.isUploading ?? false) &&
        photo?.error == null;
    void take() => cubit.take(document);

    return AppCard(
      onTap: null,
      color: isDone ? context.colors.primarySoft : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          if (photo?.filePath case final filePath?)
            _Preview(filePath: filePath, label: label)
          else
            Center(
              child: _Badge(icon: document.icon, isDone: isDone),
            ),
          Text(
            label,
            style: context.text.bodyBold,
            textAlign: TextAlign.center,
          ),
          Text(
            switch (isDone) {
              _ when isAccepted => context.l10n.photoAccepted,
              // Nobody but the reviewers can read an uploaded document.
              true when photo?.filePath == null =>
                context.l10n.photoTakenHidden,
              true => context.l10n.photoTaken,
              false => document.hintFor(context.l10n, vehicle),
            },
            style: context.text.caption,
            textAlign: TextAlign.center,
          ),
          if (photo?.progress case final progress?)
            _UploadProgress(progress: progress)
          else ...[
            if (photo?.error case final error?)
              InlineError(
                message: error,
                onRetry: photo?.filePath == null
                    ? null
                    : () => cubit.retry(document),
              ),
            if (!isAccepted)
              CustomButton(
                title: isDone || photo?.filePath != null
                    ? context.l10n.takePhotoAgain
                    : context.l10n.openCamera,
                kind: isDone ? ButtonKind.secondary : ButtonKind.primary,
                onTap: take,
              ),
          ],
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.isDone});

  final IconData icon;
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: AppSizes.emptyIcon,
      height: AppSizes.emptyIcon,
      decoration: BoxDecoration(
        color: isDone ? colors.surface : colors.muted,
        shape: BoxShape.circle,
      ),
      child: Icon(
        isDone ? Icons.check : icon,
        color: isDone ? colors.primary : colors.inkSecondary,
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview({required this.filePath, required this.label});

  static const double _height = 180;

  final String filePath;
  final String label;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: ColoredBox(
        color: context.colors.muted,
        child: Image.file(
          File(filePath),
          height: _height,
          fit: BoxFit.contain,
          // The photo itself is far larger than the card.
          cacheHeight: (_height * MediaQuery.devicePixelRatioOf(context))
              .round(),
          semanticLabel: label,
          errorBuilder: (context, _, _) => SizedBox(
            height: _height,
            child: Icon(
              Icons.image_not_supported_outlined,
              color: context.colors.inkTertiary,
            ),
          ),
        ),
      ),
    );
  }
}

class _UploadProgress extends StatelessWidget {
  const _UploadProgress({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: AppSpacing.tight,
      children: [
        Text(
          context.l10n.uploadingPhotoPercent((progress * 100).round()),
          style: context.text.captionBold,
        ),
        ExcludeSemantics(
          child: LinearProgressIndicator(
            value: progress,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            color: context.colors.primary,
            backgroundColor: context.colors.line,
          ),
        ),
      ],
    );
  }
}

/// Why the driver cannot go on with the photo of [document], or null.
String? photoProblem(
  AppLocalizations l10n,
  SignupView view,
  Map<DriverDocument, PhotoUpload> photos,
  DriverDocument document,
) {
  final photo = photos[document];
  final label = document.labelFor(l10n, view.application.vehicle);
  if (photo?.isUploading ?? false) return l10n.photoStillUploading(label);
  // The one before it, if any, is not the one the driver chose.
  if (photo?.filePath != null && photo?.error != null) {
    return l10n.photoNotUploaded(label);
  }
  return view.hasPhoto(document) ? null : l10n.photoNeededFirst(label);
}
