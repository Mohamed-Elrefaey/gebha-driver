import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/theme/app_text_styles.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/app_card.dart';
import 'package:gebha_driver/core/widgets/inline_error.dart';
import 'package:gebha_driver/core/widgets/skeleton.dart';
import 'package:gebha_driver/core/widgets/skeleton_line.dart';
import 'package:gebha_driver/core/widgets/status_chip.dart';
import 'package:gebha_driver/features/errands/domain/entities/errand.dart';
import 'package:gebha_driver/features/errands/domain/entities/my_offer.dart';
import 'package:gebha_driver/features/errands/presentation/view/widget/errand_labels.dart';
import 'package:gebha_driver/features/errands/presentation/view/widget/payment_countdown.dart';
import 'package:gebha_driver/features/errands/presentation/view_model/offer_errand_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// One offer in "عروضي", with its errand read live.
class OfferCard extends StatelessWidget {
  OfferCard({required this.offer, required this.onTap})
    : super(key: ValueKey(offer.errandId));

  final MyOffer offer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => serviceLocator<OfferErrandCubit>()..load(offer.errandId),
      child: AppCard(
        onTap: onTap,
        child: BlocBuilder<OfferErrandCubit, BaseState<Errand?>?>(
          builder: (context, state) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.tight,
            children: _content(context, state),
          ),
        ),
      ),
    );
  }

  List<Widget> _content(BuildContext context, BaseState<Errand?>? state) {
    final errand = switch (state) {
      SuccessState(:final data) => data,
      _ => null,
    };
    final (label, tone) = offerState(context.l10n, offer, errand);
    return [
      switch (state) {
        null || LoadingState() => const Skeleton(
          child: SkeletonLine(style: AppTextStyles.bodyBold, width: 180),
        ),
        ErrorState(:final error) => InlineError(
          message: error,
          onRetry: () => context.read<OfferErrandCubit>().load(offer.errandId),
        ),
        SuccessState() => Text(
          errand?.title ?? context.l10n.requestUnavailable,
          style: context.text.bodyBold,
        ),
      },
      if (errand != null)
        Text(areaAndTime(errand), style: context.text.caption),
      if (errand != null)
        if (serviceTime(errand) case final time?)
          Text(time, style: context.text.bodyBold),
      Text(
        context.l10n.yourOfferPrice(formatPrice(offer.price)),
        style: context.text.heading,
      ),
      StatusChip(label: label, tone: tone),
      if (offer.status == OfferStatus.accepted &&
          errand?.status == ErrandStatus.awaitingPayment &&
          errand?.paymentDueAt != null)
        PaymentCountdown(dueAt: errand!.paymentDueAt!),
    ];
  }
}
