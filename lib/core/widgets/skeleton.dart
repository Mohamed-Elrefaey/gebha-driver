import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/app_dimens.dart';
import '../theme/app_palette.dart';

/// Gives the [SkeletonBox]es below it one shared shimmer. Lay them out like the
/// screen that is loading, so nothing moves when the data arrives.
class Skeleton extends StatefulWidget {
  const Skeleton({super.key, required this.child});

  final Widget child;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.reset();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.loading,
      child: ExcludeSemantics(
        child: IgnorePointer(
          child: _Shimmer(animation: _controller, child: widget.child),
        ),
      ),
    );
  }
}

class _Shimmer extends InheritedWidget {
  const _Shimmer({required this.animation, required super.child});

  final Animation<double> animation;

  @override
  bool updateShouldNotify(_Shimmer old) => animation != old.animation;
}

/// A grey placeholder for one text line, icon or button. Without a [width] it
/// fills the space it is given.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.radius = AppRadius.sm,
  });

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final animation =
        context.dependOnInheritedWidgetOfExactType<_Shimmer>()?.animation ??
        kAlwaysDismissedAnimation;
    final colors = context.colors;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        // Moves in the reading direction.
        final x = isRtl ? 2 - 4 * animation.value : 4 * animation.value - 2;
        return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            gradient: LinearGradient(
              begin: Alignment(x - 1, 0),
              end: Alignment(x + 1, 0),
              colors: [colors.line, colors.muted, colors.line],
            ),
          ),
        );
      },
    );
  }
}
