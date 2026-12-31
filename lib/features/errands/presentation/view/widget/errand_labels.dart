import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/l10n/place_texts.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/status_chip.dart';
import 'package:gebha_driver/features/errands/domain/entities/errand.dart';
import 'package:gebha_driver/features/errands/domain/entities/my_offer.dart';

/// Such as `مدينة بنها · النهاردة 6:00 م`.
String areaAndTime(Errand errand) => [
  PlaceTexts.show(errand.area),
  if (errand.createdAt case final time?) formatOrderTime(time),
].join(' · ');

/// Null for an older errand, which has no time.
String? serviceTime(Errand errand) => switch (errand.serviceAt) {
  final time? => texts.serviceTimeAt(formatOrderTime(time)),
  null => null,
};

/// Where an offer stands. [errand] is null when the driver cannot read it.
(String, ChipTone) offerState(
  AppLocalizations l10n,
  MyOffer offer,
  Errand? errand,
) => switch (offer.status) {
  OfferStatus.pending => (l10n.offerPending, ChipTone.warning),
  OfferStatus.rejected => (l10n.offerRejected, ChipTone.danger),
  OfferStatus.withdrawn => (l10n.offerWithdrawn, ChipTone.neutral),
  OfferStatus.expired => (
    errand?.closeReason == ErrandCloseReason.unpaid
        ? l10n.offerUnpaid
        : l10n.offerExpired,
    ChipTone.neutral,
  ),
  OfferStatus.accepted => switch (errand?.status) {
    ErrandStatus.awaitingPayment => (l10n.offerAwaitingPayment, ChipTone.brand),
    ErrandStatus.accepted => (l10n.offerChosen, ChipTone.success),
    ErrandStatus.paid => (l10n.offerPaid, ChipTone.success),
    ErrandStatus.inProgress => (l10n.errandInProgress, ChipTone.success),
    ErrandStatus.finished => (l10n.offerAwaitingConfirmation, ChipTone.warning),
    ErrandStatus.completed => (l10n.offerDone, ChipTone.success),
    ErrandStatus.cancelled ||
    ErrandStatus.expired => (l10n.requestClosed, ChipTone.neutral),
    ErrandStatus.open || null => (l10n.offerAccepted, ChipTone.brand),
  },
};

String closedReason(AppLocalizations l10n, Errand errand) =>
    switch (errand.closeReason) {
      ErrandCloseReason.unpaid => l10n.closedUnpaid,
      ErrandCloseReason.customer => l10n.closedByCustomer,
      ErrandCloseReason.admin => l10n.closedByAdmin,
      ErrandCloseReason.noAcceptance => l10n.closedNoAcceptance,
      null => l10n.closedOther,
    };
