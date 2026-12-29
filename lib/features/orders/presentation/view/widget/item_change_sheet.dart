import 'package:flutter/services.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/egyptian_phone.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/utils/request_id.dart';
import 'package:gebha_driver/core/widgets/app_bottom_sheet.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/core/widgets/text_form_field_widget.dart';
import 'package:gebha_driver/features/orders/domain/entities/driver_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/item_change.dart';
import 'package:material_ui/material_ui.dart';

/// Asks what to offer in place of [item]. Null when the driver changes their
/// mind.
Future<ItemProposal?> askForItemChange(
  BuildContext context, {
  required String orderId,
  required OrderItem item,
}) => AppBottomSheet.show<ItemProposal>(
  context,
  title: context.l10n.replacementFor(item.name),
  builder: (_) => _ItemChangeForm(orderId: orderId, item: item),
);

class _ItemChangeForm extends StatefulWidget {
  const _ItemChangeForm({required this.orderId, required this.item});

  final String orderId;
  final OrderItem item;

  @override
  State<_ItemChangeForm> createState() => _ItemChangeFormState();
}

class _ItemChangeFormState extends State<_ItemChangeForm> {
  // The longest that the server accepts.
  static const int _maxName = 80;
  static const int _maxNote = 500;
  static const int _maxQuantity = 99;

  final _formKey = GlobalKey<FormState>();
  final _requestId = newRequestId();
  late final _name = TextEditingController(text: widget.item.name);
  late final _quantity = TextEditingController(text: '${widget.item.quantity}');
  final _price = TextEditingController();
  final _note = TextEditingController();

  @override
  void dispose() {
    for (final field in [_name, _quantity, _price, _note]) {
      field.dispose();
    }
    super.dispose();
  }

  static String _digits(String? value) =>
      EgyptianPhone.toLatinDigits(value ?? '').trim();

  static int? _readQuantity(String? value) {
    final quantity = int.tryParse(_digits(value));
    return quantity != null && quantity >= 1 && quantity <= _maxQuantity
        ? quantity
        : null;
  }

  void _send() {
    if (!_formKey.currentState!.validate()) return;
    final note = _note.text.trim();
    Navigator.pop(
      context,
      ItemProposal(
        requestId: _requestId,
        orderId: widget.orderId,
        itemId: widget.item.id,
        name: _name.text.trim(),
        quantity: _readQuantity(_quantity.text)!,
        price: parsePrice(_digits(_price.text)),
        note: note.isEmpty ? null : note,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _formKey,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        Text(context.l10n.itemChangeIntro, style: context.text.caption),
        TextFormFieldWidget(
          controller: _name,
          label: context.l10n.item,
          hintText: context.l10n.replacementNameHint,
          inputFormatters: [LengthLimitingTextInputFormatter(_maxName)],
          myValidator: (value) => (value?.trim() ?? '').isEmpty
              ? context.l10n.itemNameRequired
              : null,
        ),
        TextFormFieldWidget(
          controller: _quantity,
          label: context.l10n.quantity,
          hintText: '1',
          keyboardType: TextInputType.number,
          myValidator: (value) => _readQuantity(value) == null
              ? context.l10n.quantityInvalid(_maxQuantity)
              : null,
        ),
        TextFormFieldWidget(
          controller: _price,
          label: context.l10n.totalPriceInPounds,
          hintText: context.l10n.itemPriceHint,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          myValidator: (value) {
            final typed = _digits(value);
            return typed.isEmpty || (parsePrice(typed) ?? 0) > 0
                ? null
                : context.l10n.itemPriceInvalid;
          },
        ),
        TextFormFieldWidget(
          controller: _note,
          label: context.l10n.noteToCustomer,
          hintText: context.l10n.itemNoteHint,
          inputFormatters: [LengthLimitingTextInputFormatter(_maxNote)],
          myValidator: (_) => null,
        ),
        CustomButton(title: context.l10n.sendToCustomer, onTap: _send),
      ],
    ),
  );
}
