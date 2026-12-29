import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/features/signup/domain/entities/signup_view.dart';
import 'package:gebha_driver/features/signup/presentation/view/widget/signup_labels.dart';
import 'package:material_ui/material_ui.dart';

class SignupProgress extends StatelessWidget {
  const SignupProgress({super.key, required this.view});

  static const double barHeight = 4;

  final SignupView view;

  @override
  Widget build(BuildContext context) {
    final (number, count) = view.progress;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Text(view.progressLabel(context.l10n), style: context.text.caption),
          // The text above says the same.
          ExcludeSemantics(
            child: LinearProgressIndicator(
              value: count == 0 ? 1 : (number / count).clamp(0, 1),
              minHeight: barHeight,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              color: context.colors.primary,
              backgroundColor: context.colors.line,
            ),
          ),
        ],
      ),
    );
  }
}
