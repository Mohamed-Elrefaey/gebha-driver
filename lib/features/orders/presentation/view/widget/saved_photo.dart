import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/widgets/full_screen_photo.dart';
import 'package:gebha_driver/core/widgets/inline_error.dart';
import 'package:gebha_driver/core/widgets/skeleton.dart';
import 'package:gebha_driver/features/orders/presentation/view_model/saved_photo_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// The same while loading, so what is around it does not jump.
const double _height = 180;

/// A photo from Storage, which opens full screen.
class SavedPhoto extends StatefulWidget {
  const SavedPhoto({super.key, required this.title, required this.path});

  final String title;

  /// In Storage.
  final String path;

  @override
  State<SavedPhoto> createState() => _SavedPhotoState();
}

class _SavedPhotoState extends State<SavedPhoto>
    with AutomaticKeepAliveClientMixin {
  // Scrolling back must not download it again.
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return BlocProvider(
      // Another path is another photo.
      key: ValueKey(widget.path),
      create: (_) => serviceLocator<SavedPhotoCubit>()..load(widget.path),
      child: BlocBuilder<SavedPhotoCubit, BaseState<Uint8List>?>(
        builder: (context, state) => switch (state) {
          null || LoadingState() => const Skeleton(
            child: SkeletonBox(height: _height, radius: AppRadius.md),
          ),
          ErrorState(:final error) => InlineError(
            message: error,
            onRetry: () => context.read<SavedPhotoCubit>().load(widget.path),
          ),
          SuccessState(:final data) => _photo(context, MemoryImage(data)),
        },
      ),
    );
  }

  Widget _photo(BuildContext context, ImageProvider image) => Semantics(
    // Not a part of the text around it.
    container: true,
    button: true,
    label: context.l10n.enlargePhoto(widget.title),
    child: GestureDetector(
      onTap: () =>
          FullScreenPhoto.show(context, title: widget.title, image: image),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: ColoredBox(
          color: context.colors.muted,
          child: Image(
            // Small enough for the preview, so memory is not wasted.
            image: ResizeImage(image, height: 540),
            height: _height,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const SizedBox(
              height: _height,
              child: Icon(Icons.broken_image_outlined),
            ),
          ),
        ),
      ),
    ),
  );
}
