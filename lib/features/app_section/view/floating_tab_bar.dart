import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/theme/app_shadows.dart';
import 'package:gebha_driver/core/widgets/app_icon.dart';
import 'package:material_ui/material_ui.dart';

/// The tab bar in the style of Apple's guidelines (the owner's choice): a glass
/// capsule that floats above the content, which shows through it.
///
/// The highlight of the open tab can be dragged along the bar, and the tab it is
/// left on opens.
///
/// The scaffold needs `extendBody`, and each tab adds the bottom padding of its
/// [MediaQuery] so that its last item can scroll clear of the bar.
class FloatingTabBar extends StatefulWidget {
  const FloatingTabBar({
    super.key,
    required this.tabs,
    required this.current,
    required this.onSelect,
  });

  final List<({AppIcons icon, String label})> tabs;
  final int current;
  final ValueChanged<int> onSelect;

  @override
  State<FloatingTabBar> createState() => _FloatingTabBarState();
}

class _FloatingTabBarState extends State<FloatingTabBar> {
  static const double _height = 62;
  static const double _blur = 20;
  static const double _glassOpacity = 0.72;
  static const double _selectionOpacity = 0.08;
  static const double _heldOpacity = 0.16;
  static const BorderRadius _shape = BorderRadius.all(
    Radius.circular(AppRadius.pill),
  );

  /// Where the finger holds the highlight, in tabs from the first one. Null while
  /// nobody drags it.
  double? _held;

  /// The tab under the highlight.
  int get _shown => _held?.round() ?? widget.current;

  void _drag(Offset position, double width) {
    final tabs = widget.tabs.length;
    final fromStart = Directionality.of(context) == TextDirection.rtl
        ? width - position.dx
        : position.dx;
    final before = _shown;
    setState(() {
      _held = (fromStart / width * tabs - 0.5).clamp(0, tabs - 1).toDouble();
    });
    if (_shown != before) HapticFeedback.selectionClick();
  }

  void _drop() {
    final tab = _shown;
    setState(() => _held = null);
    if (tab != widget.current) widget.onSelect(tab);
  }

  @override
  Widget build(BuildContext context) {
    final tabs = widget.tabs;
    final colors = context.colors;
    final media = MediaQuery.of(context);
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.sm,
          AppSpacing.xl,
          0,
        ),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            borderRadius: _shape,
            boxShadow: AppShadows.floating,
          ),
          child: ClipRRect(
            borderRadius: _shape,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: _blur, sigmaY: _blur),
              child: Container(
                height: _height,
                padding: const EdgeInsets.all(AppSpacing.xs),
                decoration: BoxDecoration(
                  borderRadius: _shape,
                  color: media.highContrast
                      ? colors.surface
                      : colors.surface.withValues(alpha: _glassOpacity),
                  border: Border.all(color: colors.line),
                ),
                child: LayoutBuilder(
                  builder: (context, box) => GestureDetector(
                    excludeFromSemantics: true,
                    onHorizontalDragStart: (details) =>
                        _drag(details.localPosition, box.maxWidth),
                    onHorizontalDragUpdate: (details) =>
                        _drag(details.localPosition, box.maxWidth),
                    onHorizontalDragEnd: (_) => _drop(),
                    child: Stack(
                      children: [
                        AnimatedAlign(
                          duration: media.disableAnimations
                              ? Duration.zero
                              : _held == null
                              ? Durations.medium2
                              // Just enough to reach the finger smoothly.
                              : Durations.short2,
                          curve: Curves.easeOutCubic,
                          alignment: AlignmentDirectional(
                            2 * (_held ?? widget.current) / (tabs.length - 1) -
                                1,
                            0,
                          ),
                          child: FractionallySizedBox(
                            widthFactor: 1 / tabs.length,
                            heightFactor: 1,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: _shape,
                                color: colors.inkPrimary.withValues(
                                  alpha: _held == null
                                      ? _selectionOpacity
                                      : _heldOpacity,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Material(
                          type: MaterialType.transparency,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (final (index, tab) in tabs.indexed)
                                Expanded(child: _tab(context, index, tab)),
                            ],
                          ),
                        ),
                      ],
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

  Widget _tab(
    BuildContext context,
    int index,
    ({AppIcons icon, String label}) tab,
  ) {
    final isSelected = index == _shown;
    final colors = context.colors;
    final color = isSelected ? colors.primary : colors.inkSecondary;
    return Semantics(
      button: true,
      selected: isSelected,
      child: InkWell(
        borderRadius: _shape,
        onTap: () => widget.onSelect(index),
        // Large text shrinks to fit, since the capsule keeps its height.
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              children: [
                AppIcon(tab.icon, color: color),
                Text(
                  tab.label,
                  style: context.text.micro.copyWith(
                    color: color,
                    fontWeight: isSelected ? FontWeight.w700 : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
