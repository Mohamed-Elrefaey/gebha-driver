import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../theme/app_dimens.dart';
import '../theme/app_palette.dart';
import '../theme/app_shadows.dart';

import 'app_banner.dart';

/// A short message at the top of the screen that goes away on its own.
abstract final class AppToast {
  static OverlayEntry? _shown;

  static void show(
    BuildContext context,
    String message, {
    BannerTone tone = BannerTone.info,
  }) {
    hide();
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _TopToast(
        message: message,
        tone: tone,
        onDone: () {
          if (_shown == entry) hide();
        },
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
    required this.message,
    required this.tone,
    required this.onDone,
  });

  final String message;
  final BannerTone tone;
  final VoidCallback onDone;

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
    _timer = Timer(const Duration(seconds: 4), _leave);
  }

  @override
  void dispose() {
    _timer.cancel();
    _animation.dispose();
    super.dispose();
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
                  child: Material(
                    type: MaterialType.transparency,
                    child: AppToastCard(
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
    );
  }
}

/// How the toast looks. Use [AppToast.show] to show one.
class AppToastCard extends StatelessWidget {
  const AppToastCard({
    super.key,
    required this.message,
    this.tone = BannerTone.info,
  });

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
          Expanded(child: Text(message, style: context.text.captionBold)),
        ],
      ),
    );
  }
}
