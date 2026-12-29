import 'dart:io';

import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/app_card.dart';
import 'package:gebha_driver/core/widgets/inline_error.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_photo.dart';
import 'package:material_ui/material_ui.dart';

/// The place of a photo: an invitation to take it, then its preview with what
/// is happening to it.
class PhotoBox extends StatelessWidget {
  const PhotoBox({
    super.key,
    required this.title,
    required this.hint,
    required this.onTake,
    this.photo,
    this.error,
    this.onRetry,
  });

  static const double _previewHeight = 180;

  final String title;
  final String hint;

  /// Null while another photo may not be taken.
  final VoidCallback? onTake;
  final OrderPhoto? photo;

  /// Why the camera failed when there is no photo.
  final String? error;

  /// Retries what failed for [photo]. Null when the screen's button does it.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final photo = this.photo;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        if (photo == null)
          AppCard(
            onTap: onTake,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
              child: Column(
                spacing: AppSpacing.sm,
                children: [
                  Icon(
                    Icons.photo_camera_outlined,
                    size: AppSizes.control,
                    color: context.colors.primary,
                  ),
                  Text(
                    title,
                    style: context.text.bodyBold.copyWith(
                      color: context.colors.primary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    hint,
                    style: context.text.caption,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          )
        else ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: Image.file(
              File(photo.file),
              height: _previewHeight,
              // Small enough for the preview, so memory is not wasted.
              cacheHeight: 540,
              fit: BoxFit.cover,
              semanticLabel: context.l10n.takenPhoto,
              errorBuilder: (context, _, _) => Container(
                height: _previewHeight,
                color: context.colors.muted,
                child: const Icon(Icons.image_outlined),
              ),
            ),
          ),
          if (photo.progress case final progress?) ...[
            LinearProgressIndicator(value: progress),
            Text(
              context.l10n.uploadingPhoto(ltr('${(progress * 100).round()}%')),
              style: context.text.caption,
            ),
          ],
          TextButton(
            style: TextButton.styleFrom(
              minimumSize: const Size.fromHeight(AppSizes.touchTarget),
            ),
            onPressed: photo.isSending ? null : onTake,
            child: Text(context.l10n.changePhoto),
          ),
        ],
        if (photo?.error ?? error case final message?)
          InlineError(message: message, onRetry: onRetry),
      ],
    );
  }
}
