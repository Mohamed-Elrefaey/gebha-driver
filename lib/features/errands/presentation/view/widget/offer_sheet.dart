import 'package:flutter/services.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/app_bottom_sheet.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/core/widgets/text_form_field_widget.dart';
import 'package:gebha_driver/features/errands/domain/entities/errand.dart';
import 'package:gebha_driver/features/errands/domain/entities/my_offer.dart';
import 'package:material_ui/material_ui.dart';

const String _howItWorks =
    'العميل بيشوف عرضك مع باقي العروض. لو قبله لازم يدفع في التطبيق، '
    'والفلوس بتتحجز لحد ما الخدمة تخلص.';

/// Confirms an offer at the posted price. Null when the driver goes back.
///
/// The offer keeps the revision that was on the screen when the sheet opened.
Future<OfferForm?> confirmPostedPrice(BuildContext context, Errand errand) =>
    AppBottomSheet.show<OfferForm>(
      context,
      title: 'تأكيد العرض',
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Text(errand.title, style: context.text.bodyBold),
          Text(formatPrice(errand.price), style: context.text.title),
          const AppBanner(title: 'بنفس سعر العميل', message: _howItWorks),
          CustomButton(
            title: 'ابعت العرض',
            onTap: () => Navigator.pop(
              context,
              OfferForm(
                errandId: errand.id,
                price: errand.price,
                revision: errand.revision,
              ),
            ),
          ),
        ],
      ),
    );

/// Asks for another price, or changes [old]. Null when the driver goes back.
Future<OfferForm?> askForOffer(
  BuildContext context,
  Errand errand, {
  MyOffer? old,
}) => AppBottomSheet.show<OfferForm>(
  context,
  title: old == null ? 'ابعت عرض تاني' : 'غيّر عرضك',
  builder: (_) => _OfferForm(errand: errand, old: old),
);

class _OfferForm extends StatefulWidget {
  const _OfferForm({required this.errand, this.old});

  final Errand errand;
  final MyOffer? old;

  @override
  State<_OfferForm> createState() => _OfferFormState();
}

class _OfferFormState extends State<_OfferForm> {
  final _formKey = GlobalKey<FormState>();
  late final _price = TextEditingController(
    text: widget.old == null ? '' : typedPrice(widget.old!.price),
  );
  late final _note = TextEditingController(text: widget.old?.note ?? '');

  @override
  void dispose() {
    _price.dispose();
    _note.dispose();
    super.dispose();
  }

  void _send() {
    if (!_formKey.currentState!.validate()) return;
    final note = _note.text.trim();
    Navigator.pop(
      context,
      OfferForm(
        errandId: widget.errand.id,
        price: parsePrice(_price.text)!,
        revision: widget.errand.revision,
        note: note.isEmpty ? null : note,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Text(
            'سعر العميل ${formatPrice(widget.errand.price)}',
            style: context.text.caption,
          ),
          TextFormFieldWidget(
            controller: _price,
            title: 'عرضك (ج.م)',
            hintText: 'مثلاً 150',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
            ],
            myValidator: (value) => (parsePrice(value ?? '') ?? 0) > 0
                ? null
                : 'اكتب سعر أكبر من صفر',
          ),
          TextFormFieldWidget(
            controller: _note,
            title: 'ملاحظة للعميل (اختياري)',
            hintText: 'مثلاً: محتاج وقت أطول',
            maxLines: 3,
            inputFormatters: [LengthLimitingTextInputFormatter(500)],
            myValidator: (_) => null,
          ),
          const AppBanner(
            title: 'العميل هو اللي بيختار',
            message: _howItWorks,
            tone: BannerTone.warning,
          ),
          CustomButton(title: 'ابعت العرض', onTap: _send),
        ],
      ),
    );
  }
}
