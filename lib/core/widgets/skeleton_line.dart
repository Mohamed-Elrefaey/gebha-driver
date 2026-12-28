import 'package:gebha_driver/core/widgets/skeleton.dart';
import 'package:material_ui/material_ui.dart';

/// Stands in for one line of text and takes the same height as that line.
class SkeletonLine extends StatelessWidget {
  const SkeletonLine({super.key, required this.style, required this.width});

  final TextStyle style;
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: style.fontSize! * style.height!,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: 1,
        child: SkeletonBox(width: width, height: style.fontSize!),
      ),
    );
  }
}
