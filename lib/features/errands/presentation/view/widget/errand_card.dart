import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/app_card.dart';
import 'package:gebha_driver/features/errands/domain/entities/errand.dart';
import 'package:gebha_driver/features/errands/presentation/view/widget/errand_labels.dart';
import 'package:material_ui/material_ui.dart';

/// An open errand in the list.
class ErrandCard extends StatelessWidget {
  const ErrandCard({super.key, required this.errand, required this.onTap});

  final Errand errand;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.tight,
        children: [
          Text(errand.title, style: context.text.bodyBold),
          Text(areaAndTime(errand), style: context.text.caption),
          if (serviceTime(errand) case final time?)
            Text(time, style: context.text.bodyBold),
          Text(formatPrice(errand.price), style: context.text.title),
          Text(
            errand.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.text.caption,
          ),
        ],
      ),
    );
  }
}
