import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/widgets/app_icon.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/core/widgets/empty_state.dart';
import 'package:gebha_driver/features/account/presentation/view/widget/online_switch.dart';
import 'package:gebha_driver/features/errands/domain/entities/errand.dart';
import 'package:gebha_driver/features/errands/presentation/view/widget/errand_card.dart';
import 'package:gebha_driver/features/errands/presentation/view/widget/paged_list.dart';
import 'package:gebha_driver/features/errands/presentation/view_model/errands_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// The errands tab: the open requests, and the way to the driver's offers.
class ErrandsScreen extends StatefulWidget {
  const ErrandsScreen({super.key});

  @override
  State<ErrandsScreen> createState() => _ErrandsScreenState();
}

class _ErrandsScreenState extends State<ErrandsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ErrandsCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    final header = [
      Text(context.l10n.errandsTitle, style: context.text.title),
      CustomButton(
        title: context.l10n.myOffers,
        kind: ButtonKind.secondary,
        onTap: () => Navigator.pushNamed(context, AppRoutes.myOffers),
      ),
    ];
    if (!watchIsOnline(context)) {
      return SafeArea(
        bottom: false,
        child: ListView.separated(
          padding: const EdgeInsets.all(
            AppSpacing.xl,
          ).add(EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom)),
          itemCount: header.length + 1,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.card),
          itemBuilder: (_, index) =>
              index < header.length ? header[index] : const OfflineNotice(),
        ),
      );
    }
    return SafeArea(
      bottom: false,
      child: PagedList<ErrandsCubit, Errand>(
        header: header,
        empty: EmptyState(
          icon: AppIcons.tool,
          title: context.l10n.errandsEmptyTitle,
          message: context.l10n.errandsEmptyMessage,
        ),
        itemBuilder: (context, errand) => ErrandCard(
          errand: errand,
          onTap: () => Navigator.pushNamed(
            context,
            AppRoutes.errand,
            arguments: errand.id,
          ),
        ),
      ),
    );
  }
}
