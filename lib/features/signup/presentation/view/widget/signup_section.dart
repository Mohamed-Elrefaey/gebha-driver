import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/widgets/app_card.dart';
import 'package:material_ui/material_ui.dart';

/// A titled card.
class SignupSection extends StatelessWidget {
  const SignupSection({super.key, required this.title, required this.children});

  /// A card of short lines, such as the rules of a photo.
  SignupSection.lines({
    super.key,
    required this.title,
    required List<String> lines,
  }) : children = [for (final line in lines) _Line(line)];

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: [
          Text(title, style: context.text.bodyBold),
          ...children,
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(text, style: context.text.caption);
}
