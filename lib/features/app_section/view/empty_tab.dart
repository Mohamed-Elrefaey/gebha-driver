import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/widgets/app_icon.dart';
import 'package:gebha_driver/core/widgets/empty_state.dart';
import 'package:material_ui/material_ui.dart';

/// Stands in for a tab whose feature is not built yet.
class EmptyTab extends StatelessWidget {
  const EmptyTab({
    super.key,
    required this.title,
    required this.icon,
    required this.emptyTitle,
    required this.message,
  });

  final String title;
  final AppIcons icon;
  final String emptyTitle;
  final String message;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.xl)
            .add(EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom)),
        children: [
          Text(title, style: context.text.title),
          const SizedBox(height: AppSpacing.section),
          EmptyState(icon: icon, title: emptyTitle, message: message),
        ],
      ),
    );
  }
}
