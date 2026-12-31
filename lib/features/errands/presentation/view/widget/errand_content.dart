import 'package:flutter/services.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/l10n/place_texts.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/app_card.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/core/widgets/inline_error.dart';
import 'package:gebha_driver/core/widgets/phone_app_buttons.dart';
import 'package:gebha_driver/core/widgets/status_chip.dart';
import 'package:gebha_driver/features/errands/domain/entities/errand.dart';
import 'package:gebha_driver/features/errands/domain/entities/errand_contact.dart';
import 'package:gebha_driver/features/errands/domain/entities/my_offer.dart';
import 'package:gebha_driver/features/errands/presentation/view/widget/errand_labels.dart';
import 'package:gebha_driver/features/errands/presentation/view/widget/payment_countdown.dart';
import 'package:gebha_driver/features/errands/presentation/view_model/errand_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// What the details screen shows in each status.
class ErrandContent extends StatelessWidget {
  const ErrandContent({
    super.key,
    required this.view,
    required this.onRetryContact,
  });

  final ErrandView view;
  final VoidCallback onRetryContact;

  @override
  Widget build(BuildContext context) {
    final errand = view.errand;
    final offer = view.offer;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.card,
      children: [
        if (errand == null) ...[
          AppBanner(
            title: context.l10n.requestUnavailableTitle,
            message: context.l10n.errandGoneMessage,
            tone: BannerTone.warning,
          ),
          if (offer != null) _OfferSummary(offer: offer, errand: null),
        ] else ...[
          _StatusBanner(errand: errand),
          if (errand.status.showsContact)
            if (view.contact case final contact?)
              _ContactCard(contact: contact)
            else if (view.contactError case final error?)
              InlineError(message: error, onRetry: onRetryContact)
            else
              Text(context.l10n.loadingCustomer, style: context.text.caption),
          _RequestCard(errand: errand),
          if (errand.status == ErrandStatus.open && offer != null)
            _OfferSummary(offer: offer, errand: errand),
        ],
      ],
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.errand});

  final Errand errand;

  @override
  Widget build(BuildContext context) {
    final amount = formatPrice(errand.amount ?? errand.price);
    final (title, message, tone) = switch (errand.status) {
      ErrandStatus.open => (
        context.l10n.errandOpenTitle,
        context.l10n.errandOpenMessage,
        BannerTone.info,
      ),
      ErrandStatus.accepted => (
        context.l10n.offerAccepted,
        context.l10n.errandAcceptedMessage(amount),
        BannerTone.success,
      ),
      ErrandStatus.inProgress when errand.isCash => (
        context.l10n.errandInProgress,
        context.l10n.errandInProgressCashMessage(amount),
        BannerTone.info,
      ),
      ErrandStatus.finished when errand.isCash => (
        context.l10n.errandFinishedTitle,
        context.l10n.errandFinishedCashMessage(amount),
        BannerTone.warning,
      ),
      ErrandStatus.completed when errand.isCash => (
        context.l10n.errandCompletedTitle,
        context.l10n.errandCompletedCashMessage(amount),
        BannerTone.success,
      ),
      ErrandStatus.awaitingPayment => (
        context.l10n.errandAwaitingPaymentTitle,
        context.l10n.errandAwaitingPaymentMessage,
        BannerTone.warning,
      ),
      ErrandStatus.paid => (
        context.l10n.errandPaidTitle,
        context.l10n.errandPaidMessage(amount),
        BannerTone.success,
      ),
      ErrandStatus.inProgress => (
        context.l10n.errandInProgress,
        context.l10n.errandInProgressHeldMessage(amount),
        BannerTone.info,
      ),
      ErrandStatus.finished => (
        context.l10n.errandFinishedTitle,
        context.l10n.errandFinishedHeldMessage(amount),
        BannerTone.warning,
      ),
      ErrandStatus.completed => (
        context.l10n.errandCompletedTitle,
        context.l10n.errandCompletedHeldMessage(amount),
        BannerTone.success,
      ),
      ErrandStatus.expired || ErrandStatus.cancelled => (
        context.l10n.requestClosed,
        closedReason(context.l10n, errand),
        BannerTone.danger,
      ),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        AppBanner(title: title, message: message, tone: tone),
        if (errand.status == ErrandStatus.awaitingPayment &&
            errand.paymentDueAt != null)
          PaymentCountdown(dueAt: errand.paymentDueAt!),
      ],
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.errand});

  final Errand errand;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Text(errand.title, style: context.text.heading),
          Text(areaAndTime(errand), style: context.text.caption),
          if (serviceTime(errand) case final time?)
            Text(time, style: context.text.bodyBold),
          Text(errand.description, style: context.text.body),
          const Divider(),
          Text(
            errand.amount == null
                ? context.l10n.customerPrice
                : context.l10n.agreedPrice,
            style: context.text.caption,
          ),
          Text(
            formatPrice(errand.amount ?? errand.price),
            style: context.text.title,
          ),
          if (errand.status == ErrandStatus.open && errand.expiresAt != null)
            Text(
              context.l10n.offersOpenUntil(formatOrderTime(errand.expiresAt!)),
              style: context.text.caption,
            ),
          if (errand.proofNote case final note?)
            Text(
              context.l10n.yourNoteToCustomer(note),
              style: context.text.caption,
            ),
        ],
      ),
    );
  }
}

class _OfferSummary extends StatelessWidget {
  const _OfferSummary({required this.offer, required this.errand});

  final MyOffer offer;
  final Errand? errand;

  @override
  Widget build(BuildContext context) {
    final (label, tone) = offerState(context.l10n, offer, errand);
    return AppCard(
      onTap: null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.tight,
        children: [
          Text(context.l10n.yourOffer, style: context.text.captionBold),
          Text(formatPrice(offer.price), style: context.text.heading),
          if (offer.note case final note?)
            Text(note, style: context.text.caption),
          StatusChip(label: label, tone: tone),
        ],
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({required this.contact});

  final ErrandContact contact;

  Future<void> _copyPhone(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: contact.localPhone));
    if (!context.mounted) return;
    AppToast.show(
      context,
      context.l10n.customerPhoneCopied,
      tone: BannerTone.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Text(context.l10n.customer, style: context.text.captionBold),
          Text(contact.name, style: context.text.heading),
          Text(ltr(contact.localPhone), style: context.text.bodyBold),
          Text(PlaceTexts.show(contact.address), style: context.text.body),
          if (contact.position case final place?)
            DirectionsButton(
              title: context.l10n.directionsToCustomer,
              place: place,
            ),
          CallButton(title: context.l10n.callCustomer, phone: contact.phone),
          CustomButton(
            title: context.l10n.copyNumber,
            kind: ButtonKind.secondary,
            onTap: () => _copyPhone(context),
          ),
        ],
      ),
    );
  }
}
