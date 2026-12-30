import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../theme/app_dimens.dart';
import '../theme/app_palette.dart';
import '../theme/app_shadows.dart';

import 'app_banner.dart';

/// A short message at the top of the screen that goes away on its own.
abstract final class AppToast {
  static OverlayEntry? _shown;

  /// With [onTap] it stays longer, and a tap closes it first.
  static void show(
    BuildContext context,
    String message, {
    String? title,
    BannerTone tone = BannerTone.info,
    VoidCallback? onTap,
  }) {
    hide();
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _TopToast(
        title: title,
        message: message,
        tone: tone,
        onDone: () {
          if (_shown == entry) hide();
        },
        onTap: onTap,
      ),
    );
    _shown = entry;
    Overlay.of(context, rootOverlay: true).insert(entry);
  }

  static void hide() {
    _shown?.remove();
    _shown = null;
  }
}

class _TopToast extends StatefulWidget {
  const _TopToast({
    required this.title,
    required this.message,
    required this.tone,
    required this.onDone,
    required this.onTap,
  });

  final String? title;
  final String message;
  final BannerTone tone;
  final VoidCallback onDone;
  final VoidCallback? onTap;

  @override
  State<_TopToast> createState() => _TopToastState();
}

class _TopToastState extends State<_TopToast>
    with SingleTickerProviderStateMixin {
  late final _animation = AnimationController(
    vsync: this,
    duration: Durations.medium1,
  )..forward();
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(Duration(seconds: widget.onTap == null ? 4 : 8), _leave);
  }

  @override
  void dispose() {
    _timer.cancel();
    _animation.dispose();
    super.dispose();
  }

  void _tap() {
    widget.onDone();
    widget.onTap!();
  }

  Future<void> _leave() async {
    await _animation.reverse();
    if (mounted) widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: SlideTransition(
            position: _animation
                .drive(CurveTween(curve: Curves.easeOut))
                .drive(Tween(begin: const Offset(0, -1), end: Offset.zero)),
            child: FadeTransition(
              opacity: _animation,
              child: Dismissible(
                key: const ValueKey('toast'),
                direction: DismissDirection.up,
                onDismissed: (_) => widget.onDone(),
                child: Semantics(
                  liveRegion: true,
                  button: widget.onTap != null,
                  child: GestureDetector(
                    onTap: widget.onTap == null ? null : _tap,
                    child: Material(
                      type: MaterialType.transparency,
                      child: AppToastCard(
                        title: widget.title,
                        message: widget.message,
                        tone: widget.tone,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// How the toast looks. Use [AppToast.show] to show one.
class AppToastCard extends StatelessWidget {
  const AppToastCard({
    super.key,
    this.title,
    required this.message,
    this.tone = BannerTone.info,
  });

  /// With it, both texts are cut when they are long.
  final String? title;
  final String message;
  final BannerTone tone;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = tone.of(context.colors);
    return Container(
      constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.md),
        boxShadow: AppShadows.raised,
      ),
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          Icon(
            switch (tone) {
              BannerTone.info => Icons.info_outline,
              BannerTone.success => Icons.check_circle_outline,
              BannerTone.warning => Icons.warning_amber,
              BannerTone.danger => Icons.error_outline,
            },
            size: AppSizes.spinner,
            color: foreground,
          ),
          Expanded(
            child: title == null
                ? Text(message, style: context.text.captionBold)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    spacing: AppSpacing.xs,
                    children: [
                      Text(
                        title!,
                        style: context.text.captionBold,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        message,
                        style: context.text.caption,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
