import 'package:flutter/services.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/app_bottom_sheet.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/core/widgets/text_form_field_widget.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_task.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/money_labels.dart';
import 'package:material_ui/material_ui.dart';

/// The amount that the driver hands to the management, as a task.
Future<ShiftTask?> askForDeposit(BuildContext context) =>
    AppBottomSheet.show<ShiftTask>(
      context,
      title: context.l10n.handCash,
      builder: (_) => const _DepositForm(),
    );

Future<ShiftTask?> askForApproval(BuildContext context) =>
    AppBottomSheet.show<ShiftTask>(
      context,
      title: context.l10n.askApproval,
      builder: (_) => const _ApprovalForm(),
    );

/// Without the place, which the screen adds.
Future<(EmergencyKind, String)?> askForEmergency(BuildContext context) =>
    AppBottomSheet.show<(EmergencyKind, String)>(
      context,
      title: context.l10n.emergencyReport,
      builder: (_) => const _EmergencyForm(),
    );

Future<String?> askForRefusalReason(BuildContext context) =>
    AppBottomSheet.show<String>(
      context,
      title: context.l10n.refuseOrder,
      builder: (_) => const _RefusalForm(),
    );

/// A field of money in pounds.
class AmountField extends StatelessWidget {
  const AmountField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) => TextFormFieldWidget(
    controller: controller,
    title: context.l10n.amountInPounds,
    hintText: context.l10n.amountHint,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))],
    myValidator: (value) =>
        (parsePrice(value ?? '') ?? 0) > 0 ? null : context.l10n.writeAmount,
  );
}

class _DepositForm extends StatefulWidget {
  const _DepositForm();

  @override
  State<_DepositForm> createState() => _DepositFormState();
}

class _DepositFormState extends State<_DepositForm> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        Text(context.l10n.depositHint, style: context.text.caption),
        AmountField(controller: _amount),
        CustomButton(
          title: context.l10n.sendRequest,
          onTap: () {
            if (!_form.currentState!.validate()) return;
            Navigator.pop(
              context,
              ShiftTask(
                kind: TaskKind.deposit,
                amount: parsePrice(_amount.text),
              ),
            );
          },
        ),
      ],
    ),
  );
}

class _ApprovalForm extends StatefulWidget {
  const _ApprovalForm();

  @override
  State<_ApprovalForm> createState() => _ApprovalFormState();
}

class _ApprovalFormState extends State<_ApprovalForm> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  ExpenseType _type = ExpenseType.maintenance;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          ExpenseTypePicker(
            type: _type,
            onChanged: (type) => setState(() => _type = type),
          ),
          AmountField(controller: _amount),
          TextFormFieldWidget(
            controller: _note,
            title: l10n.approvalNote,
            hintText: l10n.approvalNoteHint,
            maxLines: 3,
            myValidator: (value) =>
                (value ?? '').trim().isEmpty ? l10n.writeReason : null,
          ),
          CustomButton(
            title: l10n.sendRequest,
            onTap: () {
              if (!_form.currentState!.validate()) return;
              Navigator.pop(
                context,
                ShiftTask(
                  kind: TaskKind.approval,
                  expenseType: _type,
                  amount: parsePrice(_amount.text),
                  note: _note.text.trim(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class ExpenseTypePicker extends StatelessWidget {
  const ExpenseTypePicker({
    super.key,
    required this.type,
    required this.onChanged,
  });

  final ExpenseType type;
  final ValueChanged<ExpenseType> onChanged;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.sm,
    runSpacing: AppSpacing.sm,
    children: [
      for (final one in ExpenseType.values)
        ChoiceChip(
          label: Text(one.label(context.l10n)),
          selected: one == type,
          onSelected: (_) => onChanged(one),
        ),
    ],
  );
}

class _EmergencyForm extends StatefulWidget {
  const _EmergencyForm();

  @override
  State<_EmergencyForm> createState() => _EmergencyFormState();
}

class _EmergencyFormState extends State<_EmergencyForm> {
  final _note = TextEditingController();
  EmergencyKind _kind = EmergencyKind.breakdown;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        Text(l10n.emergencyIntro, style: context.text.caption),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final kind in EmergencyKind.values)
              ChoiceChip(
                label: Text(kind.label(l10n)),
                selected: kind == _kind,
                onSelected: (_) => setState(() => _kind = kind),
              ),
          ],
        ),
        TextFormFieldWidget(
          controller: _note,
          title: l10n.emergencyNote,
          hintText: l10n.expenseNoteHint,
          maxLines: 3,
          myValidator: (_) => null,
        ),
        CustomButton(
          title: l10n.emergencySend,
          kind: ButtonKind.danger,
          onTap: () => Navigator.pop(context, (_kind, _note.text.trim())),
        ),
      ],
    );
  }
}

class _RefusalForm extends StatefulWidget {
  const _RefusalForm();

  @override
  State<_RefusalForm> createState() => _RefusalFormState();
}

class _RefusalFormState extends State<_RefusalForm> {
  final _form = GlobalKey<FormState>();
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          TextFormFieldWidget(
            controller: _reason,
            title: l10n.refuseOrderReason,
            hintText: l10n.refuseOrderReasonHint,
            maxLines: 3,
            myValidator: (value) =>
                (value ?? '').trim().isEmpty ? l10n.writeReason : null,
          ),
          CustomButton(
            title: l10n.refuseOrder,
            kind: ButtonKind.danger,
            onTap: () {
              if (!_form.currentState!.validate()) return;
              Navigator.pop(context, _reason.text.trim());
            },
          ),
        ],
      ),
    );
  }
}
