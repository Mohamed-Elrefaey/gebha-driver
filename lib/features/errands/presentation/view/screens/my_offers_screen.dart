import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/widgets/app_icon.dart';
import 'package:gebha_driver/core/widgets/empty_state.dart';
import 'package:gebha_driver/core/widgets/screen_header.dart';
import 'package:gebha_driver/features/errands/domain/entities/my_offer.dart';
import 'package:gebha_driver/features/errands/presentation/view/widget/offer_card.dart';
import 'package:gebha_driver/features/errands/presentation/view/widget/paged_list.dart';
import 'package:gebha_driver/features/errands/presentation/view_model/my_offers_cubit.dart';
import 'package:material_ui/material_ui.dart';

class MyOffersScreen extends StatefulWidget {
  const MyOffersScreen({super.key});

  @override
  State<MyOffersScreen> createState() => _MyOffersScreenState();
}

class _MyOffersScreenState extends State<MyOffersScreen> {
  @override
  void initState() {
    super.initState();
    context.read<MyOffersCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(title: context.l10n.myOffers),
            Expanded(
              child: PagedList<MyOffersCubit, MyOffer>(
                header: const [],
                empty: EmptyState(
                  icon: AppIcons.tool,
                  title: context.l10n.myOffersEmptyTitle,
                  message: context.l10n.myOffersEmptyMessage,
                ),
                itemBuilder: (context, offer) => OfferCard(
                  offer: offer,
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.errand,
                    arguments: offer.errandId,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
