import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/widgets/app_icon.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/core/widgets/empty_state.dart';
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
    return SafeArea(
      bottom: false,
      child: PagedList<ErrandsCubit, Errand>(
        header: [
          Text('اقضي لي خدمة', style: context.text.title),
          CustomButton(
            title: 'عروضي',
            kind: ButtonKind.secondary,
            onTap: () => Navigator.pushNamed(context, AppRoutes.myOffers),
          ),
        ],
        empty: const EmptyState(
          icon: AppIcons.tool,
          title: 'مفيش طلبات خدمة دلوقتي',
          message: 'أول ما عميل يطلب خدمة هتظهر هنا.',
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
