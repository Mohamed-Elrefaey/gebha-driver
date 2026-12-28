import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:material_ui/material_ui.dart';

class TabError extends StatelessWidget {
  const TabError({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        spacing: AppSpacing.md,
        children: [
          AppBanner(
            title: 'حصلت مشكلة',
            message: message,
            tone: BannerTone.danger,
          ),
          CustomButton(
            title: 'جرّب تاني',
            kind: ButtonKind.secondary,
            onTap: onRetry,
          ),
        ],
      ),
    );
  }
}
