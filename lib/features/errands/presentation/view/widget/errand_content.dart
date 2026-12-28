import 'package:flutter/services.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/app_card.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/core/widgets/inline_error.dart';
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
          const AppBanner(
            title: 'الطلب ده مبقاش متاح',
            message: 'العميل اختار حد تاني، أو الطلب اتقفل.',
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
              Text('بنجيب بيانات العميل…', style: context.text.caption),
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
        'مفتوح، مستني عروض',
        'العنوان ورقم العميل بيظهروا للسواق اللي العميل يختاره بس.',
        BannerTone.info,
      ),
      ErrandStatus.accepted => (
        'العميل قبل عرضك',
        'هتاخد $amount كاش من العميل لما الخدمة تخلص. ابدأ لما تكون جاهز.',
        BannerTone.success,
      ),
      ErrandStatus.inProgress when errand.isCash => (
        'الخدمة شغالة',
        'لما تخلص، صوّر إثبات التنفيذ وخد $amount كاش من العميل.',
        BannerTone.info,
      ),
      ErrandStatus.finished when errand.isCash => (
        'مستنيين تأكيد العميل',
        'بعت إن الخدمة خلصت. خد $amount كاش من العميل، وهو هيأكد من عنده.',
        BannerTone.warning,
      ),
      ErrandStatus.completed when errand.isCash => (
        'الخدمة خلصت',
        'العميل أكّد إن الخدمة خلصت ودفع $amount كاش.',
        BannerTone.success,
      ),
      ErrandStatus.awaitingPayment => (
        'العميل قبل عرضك، ومستنيين الدفع',
        'متبدأش دلوقتي: لسه مفيش فلوس محجوزة. الدفع جوه التطبيق لسه مش '
            'متاح، ولو الوقت خلص من غير دفع الطلب بيتقفل.',
        BannerTone.warning,
      ),
      ErrandStatus.paid => (
        'الدفع اتأكد',
        '$amount محجوزة لحد ما الخدمة تخلص. ابدأ لما تكون جاهز.',
        BannerTone.success,
      ),
      ErrandStatus.inProgress => (
        'الخدمة شغالة',
        'لما تخلص، صوّر إثبات التنفيذ. $amount محجوزة.',
        BannerTone.info,
      ),
      ErrandStatus.finished => (
        'مستنيين تأكيد العميل',
        'بعت إن الخدمة خلصت. $amount لسه محجوزة لحد ما العميل يأكد.',
        BannerTone.warning,
      ),
      ErrandStatus.completed => (
        'الخدمة خلصت',
        'العميل أكّد، ومبلغ الخدمة $amount. المحفظة وتحويل الفلوس لسه مش '
            'متاحين في التطبيق.',
        BannerTone.success,
      ),
      ErrandStatus.expired || ErrandStatus.cancelled => (
        'الطلب اتقفل',
        closedReason(errand),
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
          Text(errand.description, style: context.text.body),
          const Divider(),
          Text(
            errand.amount == null ? 'سعر العميل' : 'السعر المتفق عليه',
            style: context.text.caption,
          ),
          Text(
            formatPrice(errand.amount ?? errand.price),
            style: context.text.title,
          ),
          if (errand.status == ErrandStatus.open && errand.expiresAt != null)
            Text(
              'العروض مفتوحة لحد ${formatOrderTime(errand.expiresAt!)}',
              style: context.text.caption,
            ),
          if (errand.proofNote case final note?)
            Text('ملاحظتك للعميل: $note', style: context.text.caption),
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
    final (label, tone) = offerState(offer, errand);
    return AppCard(
      onTap: null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.tight,
        children: [
          Text('عرضك', style: context.text.captionBold),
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
    AppToast.show(context, 'نسخنا رقم العميل', tone: BannerTone.success);
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Text('العميل', style: context.text.captionBold),
          Text(contact.name, style: context.text.heading),
          Text(ltr(contact.localPhone), style: context.text.bodyBold),
          Text(contact.address, style: context.text.body),
          CustomButton(
            title: 'انسخ الرقم',
            kind: ButtonKind.secondary,
            onTap: () => _copyPhone(context),
          ),
        ],
      ),
    );
  }
}
