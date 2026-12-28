import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/status_chip.dart';
import 'package:gebha_driver/features/errands/domain/entities/errand.dart';
import 'package:gebha_driver/features/errands/domain/entities/my_offer.dart';

/// Such as `مدينة بنها · النهاردة 6:00 م`.
String areaAndTime(Errand errand) => [
  errand.area,
  if (errand.createdAt case final time?) formatOrderTime(time),
].join(' · ');

/// Where an offer stands. [errand] is null when the driver cannot read it.
(String, ChipTone) offerState(MyOffer offer, Errand? errand) =>
    switch (offer.status) {
      OfferStatus.pending => ('مستني رد العميل', ChipTone.warning),
      OfferStatus.rejected => ('العميل اختار عرض تاني', ChipTone.danger),
      OfferStatus.withdrawn => ('سحبت عرضك', ChipTone.neutral),
      OfferStatus.expired => (
        errand?.closeReason == ErrandCloseReason.unpaid
            ? 'العميل ما دفعش في الوقت'
            : 'العرض انتهى',
        ChipTone.neutral,
      ),
      OfferStatus.accepted => switch (errand?.status) {
        ErrandStatus.awaitingPayment => ('مستني الدفع', ChipTone.brand),
        ErrandStatus.accepted => ('اختارك، تقدر تبدأ', ChipTone.success),
        ErrandStatus.paid => ('اتأكد، تقدر تبدأ', ChipTone.success),
        ErrandStatus.inProgress => ('الخدمة شغالة', ChipTone.success),
        ErrandStatus.finished => ('مستني تأكيد العميل', ChipTone.warning),
        ErrandStatus.completed => ('خلصت', ChipTone.success),
        ErrandStatus.cancelled ||
        ErrandStatus.expired => ('الطلب اتقفل', ChipTone.neutral),
        ErrandStatus.open || null => ('العميل قبل عرضك', ChipTone.brand),
      },
    };

String closedReason(Errand errand) => switch (errand.closeReason) {
  ErrandCloseReason.unpaid => 'العميل ما دفعش في الوقت، فالطلب اتقفل.',
  ErrandCloseReason.customer => 'العميل لغى الطلب.',
  ErrandCloseReason.admin => 'الإدارة لغت الطلب.',
  ErrandCloseReason.noAcceptance => 'وقت الطلب خلص من غير ما العميل يختار.',
  null => 'الطلب ده اتقفل.',
};
