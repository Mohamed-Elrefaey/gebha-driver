import 'package:flutter/services.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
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

/// Confirms an offer at the posted price. Null when the driver goes back.
///
/// The offer keeps the revision that was on the screen when the sheet opened.
Future<OfferForm?> confirmPostedPrice(BuildContext context, Errand errand) =>
    AppBottomSheet.show<OfferForm>(
      context,
      title: context.l10n.confirmOffer,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Text(errand.title, style: context.text.bodyBold),
          Text(formatPrice(errand.price), style: context.text.title),
          AppBanner(
            title: context.l10n.sameAsCustomerPrice,
            message: context.l10n.offerHowItWorks,
          ),
          CustomButton(
            title: context.l10n.sendOffer,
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
  title: old == null ? context.l10n.sendAnotherOffer : context.l10n.changeOffer,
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
            context.l10n.customerPriceOf(formatPrice(widget.errand.price)),
            style: context.text.caption,
          ),
          TextFormFieldWidget(
            controller: _price,
            title: context.l10n.yourOfferInPounds,
            hintText: context.l10n.offerPriceHint,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
            ],
            myValidator: (value) => (parsePrice(value ?? '') ?? 0) > 0
                ? null
                : context.l10n.offerPriceInvalid,
          ),
          TextFormFieldWidget(
            controller: _note,
            title: context.l10n.noteToCustomer,
            hintText: context.l10n.offerNoteHint,
            maxLines: 3,
            inputFormatters: [LengthLimitingTextInputFormatter(500)],
            myValidator: (_) => null,
          ),
          AppBanner(
            title: context.l10n.customerDecides,
            message: context.l10n.offerHowItWorks,
            tone: BannerTone.warning,
          ),
          CustomButton(title: context.l10n.sendOffer, onTap: _send),
        ],
      ),
    );
  }
}
