import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/app_dimens.dart';
import '../theme/app_palette.dart';

/// One photo on the whole screen, which can be zoomed.
class FullScreenPhoto extends StatelessWidget {
  const FullScreenPhoto({super.key, required this.title, required this.image});

  final String title;
  final ImageProvider image;

  static Future<void> show(
    BuildContext context, {
    required String title,
    required ImageProvider image,
  }) => showDialog<void>(
    context: context,
    builder: (_) => FullScreenPhoto(title: title, image: image),
  );

  @override
  Widget build(BuildContext context) => Dialog.fullscreen(
    backgroundColor: context.colors.canvas,
    child: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: AppSpacing.xl,
              end: AppSpacing.sm,
            ),
            child: Row(
              children: [
                Expanded(child: Text(title, style: context.text.heading)),
                IconButton(
                  tooltip: context.l10n.close,
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          Expanded(
            child: InteractiveViewer(
              maxScale: 5,
              child: Center(
                child: Image(
                  image: image,
                  semanticLabel: title,
                  errorBuilder: (_, _, _) =>
                      const Icon(Icons.broken_image_outlined),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
