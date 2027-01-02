import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/egyptian_phone.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/core/widgets/screen_header.dart';
import 'package:gebha_driver/core/widgets/skeleton.dart';
import 'package:gebha_driver/core/widgets/tab_status.dart';
import 'package:gebha_driver/core/widgets/text_form_field_widget.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_records.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_task.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/money_labels.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/shift_sheets.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/add_shift_task_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/expense_form_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_records_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_tasks_cubit.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_photo.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/photo_box.dart';
import 'package:material_ui/material_ui.dart';

/// What the driver paid for the vehicle, with its photos from the camera.
class ExpenseFormScreen extends StatelessWidget {
  const ExpenseFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<AddShiftTaskCubit, BaseState<void>?>(
      listener: (context, state) {
        switch (state) {
          case null || LoadingState():
            break;
          case ErrorState(:final error):
            AppToast.show(context, error, tone: BannerTone.danger);
          case SuccessState():
            AppToast.show(context, l10n.expenseSaved, tone: BannerTone.success);
            Navigator.maybePop(context);
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              ScreenHeader(title: l10n.addExpense),
              Expanded(
                child: BlocBuilder<ExpenseFormCubit, BaseState<ExpenseDraft>?>(
                  builder: (context, state) => switch (state) {
                    null || LoadingState() => const Padding(
                      padding: EdgeInsets.all(AppSpacing.xl),
                      child: Skeleton(
                        child: SkeletonBox(height: AppSizes.control),
                      ),
                    ),
                    ErrorState(:final error) => TabError(
                      message: error,
                      onRetry: context.read<ExpenseFormCubit>().load,
                    ),
                    SuccessState(:final data) => _Form(data),
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Form extends StatefulWidget {
  const _Form(this.draft);

  final ExpenseDraft draft;

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  static const int _maxDigits = 7;

  final _form = GlobalKey<FormState>();
  late final _amount = _field(
    widget.draft.amount,
    (draft, text) => draft.copyWith(amount: text),
  );
  late final _litres = _field(
    widget.draft.litres,
    (draft, text) => draft.copyWith(litres: text),
  );
  late final _odometer = _field(
    widget.draft.odometer,
    (draft, text) => draft.copyWith(odometer: text),
  );
  late final _note = _field(
    widget.draft.note,
    (draft, text) => draft.copyWith(note: text),
  );
  late final _reason = _field(
    widget.draft.noBeforePhotoReason,
    (draft, text) => draft.copyWith(noBeforePhotoReason: text),
  );

  /// Saved as it is typed, so that closing the app loses nothing.
  TextEditingController _field(
    String text,
    ExpenseDraft Function(ExpenseDraft draft, String text) change,
  ) {
    final controller = TextEditingController(text: text);
    final cubit = context.read<ExpenseFormCubit>();
    var last = text;
    controller.addListener(() {
      if (controller.text == last) return;
      last = controller.text;
      cubit.edit((draft) => change(draft, controller.text));
    });
    return controller;
  }

  @override
  void dispose() {
    for (final controller in [_amount, _litres, _odometer, _note, _reason]) {
      controller.dispose();
    }
    super.dispose();
  }

  /// The tasks on the phone that already take an approval.
  Set<String> get _usedApprovals {
    final state = context.read<ShiftTasksCubit>().state;
    return {
      if (state is SuccessState<TaskQueue>)
        for (final task in state.data.tasks) ?task.approvalId,
    };
  }

  String? get _approvalId {
    final state = context.read<ShiftRecordsCubit>().state;
    final amount = parsePrice(_amount.text);
    if (state is! SuccessState<ShiftRecords> || amount == null) return null;
    return state.data.approvalFor(
      widget.draft.type,
      amount,
      used: _usedApprovals,
    );
  }

  static int? _reading(String text) =>
      int.tryParse(EgyptianPhone.toLatinDigits(text));

  Future<void> _take(ExpensePhotoKind kind) async {
    final error = await context.read<ExpenseFormCubit>().take(kind);
    if (error != null && mounted) {
      AppToast.show(context, error, tone: BannerTone.danger);
    }
  }

  void _send() {
    final draft = widget.draft;
    final isFuel = draft.type == ExpenseType.fuel;
    final hasBefore = draft.photoOf(ExpensePhotoKind.before) != null;
    final isValid = _form.currentState!.validate();
    final isMissing = draft.type.photos.any(
      (kind) =>
          draft.photoOf(kind) == null &&
          !(kind == ExpensePhotoKind.before && _reason.text.trim().isNotEmpty),
    );
    if (isMissing) {
      AppToast.show(
        context,
        context.l10n.expensePhotosMissing,
        tone: BannerTone.danger,
      );
    }
    if (!isValid || isMissing) return;
    context.read<AddShiftTaskCubit>().add(
      ShiftTask(
        kind: TaskKind.expense,
        expenseType: draft.type,
        amount: parsePrice(_amount.text),
        note: _note.text.trim(),
        litres: isFuel ? parsePrice(_litres.text)! / 100 : null,
        odometerKm: isFuel ? _reading(_odometer.text) : null,
        noBeforePhotoReason: isFuel && !hasBefore ? _reason.text.trim() : null,
        approvalId: _approvalId,
        photos: [for (final kind in draft.type.photos) ?draft.photoOf(kind)],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draft = widget.draft;
    final isFuel = draft.type == ExpenseType.fuel;
    // Read again when an approval or a task changes.
    context.watch<ShiftRecordsCubit>();
    context.watch<ShiftTasksCubit>();
    return Form(
      key: _form,
      // Not a lazy list, so that every field is validated.
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.lg,
          children: [
            Text(l10n.expenseType, style: context.text.captionBold),
            ExpenseTypePicker(
              type: draft.type,
              onChanged: context.read<ExpenseFormCubit>().choose,
            ),
            AmountField(controller: _amount),
            if (_approvalId != null)
              Text(l10n.expenseApprovalUsed, style: context.text.caption),
            if (isFuel) ...[
              TextFormFieldWidget(
                controller: _litres,
                title: l10n.litres,
                hintText: l10n.litresHint,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
                ],
                myValidator: (value) => (parsePrice(value ?? '') ?? 0) > 0
                    ? null
                    : l10n.writeLitres,
              ),
              TextFormFieldWidget(
                controller: _odometer,
                title: l10n.vehicleOdometerReading,
                hintText: l10n.vehicleOdometerHint,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(
                    RegExp('[0-9\u0660-\u0669]'),
                  ),
                  LengthLimitingTextInputFormatter(_maxDigits),
                ],
                myValidator: (value) => _reading(value ?? '') == null
                    ? l10n.vehicleOdometerHint
                    : null,
              ),
            ],
            for (final kind in draft.type.photos)
              PhotoBox(
                key: ValueKey(kind),
                title: kind.label(l10n),
                hint: l10n.photoExpenseHint,
                photo: switch (draft.photoOf(kind)) {
                  final photo? => OrderPhoto(
                    file: '${draft.folder}/${photo.file}',
                  ),
                  null => null,
                },
                onTake: () => _take(kind),
              ),
            if (isFuel && draft.photoOf(ExpensePhotoKind.before) == null)
              TextFormFieldWidget(
                controller: _reason,
                title: l10n.noBeforeReason,
                hintText: l10n.noBeforeReasonHint,
                maxLines: 2,
                myValidator: (_) => null,
              ),
            TextFormFieldWidget(
              controller: _note,
              title: l10n.expenseNote,
              hintText: l10n.expenseNoteHint,
              maxLines: 2,
              myValidator: (_) => null,
            ),
            CustomButton(
              title: l10n.sendExpense,
              isLoading:
                  context.watch<AddShiftTaskCubit>().state is LoadingState,
              onTap: _send,
            ),
          ],
        ),
      ),
    );
  }
}
