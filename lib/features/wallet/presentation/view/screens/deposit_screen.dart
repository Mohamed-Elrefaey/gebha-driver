import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/app_bottom_sheet.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/core/widgets/inline_error.dart';
import 'package:gebha_driver/core/widgets/screen_header.dart';
import 'package:gebha_driver/core/widgets/text_form_field_widget.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_photo.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/order_section.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/photo_box.dart';
import 'package:gebha_driver/features/wallet/domain/entities/wallet_debt.dart';
import 'package:gebha_driver/features/wallet/domain/entities/wallet_request.dart';
import 'package:gebha_driver/features/wallet/presentation/view/widget/wallet_request_card.dart';
import 'package:gebha_driver/features/wallet/presentation/view/widget/wallet_skeletons.dart';
import 'package:gebha_driver/features/wallet/presentation/view_model/debt_cubit.dart';
import 'package:gebha_driver/features/wallet/presentation/view_model/deposit_cubit.dart';
import 'package:gebha_driver/features/wallet/presentation/view_model/wallet_requests_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// Tells the managers that the driver paid, and lists what was told before.
class DepositScreen extends StatefulWidget {
  const DepositScreen({super.key, this.amount});

  /// What to pay, already written in the form. In piasters.
  final int? amount;

  @override
  State<DepositScreen> createState() => _DepositScreenState();
}

class _DepositScreenState extends State<DepositScreen> {
  /// The server takes no more, nor a longer note.
  static const int _maxAmount = 100000000;
  static const int _maxNote = 500;

  final _formKey = GlobalKey<FormState>();
  late final _amount = TextEditingController(
    text: switch (widget.amount) {
      final amount? when amount > 0 => typedPrice(amount),
      _ => '',
    },
  );
  final _note = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<DepositCubit>().restoreLost();
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _choosePhoto() async {
    final cubit = context.read<DepositCubit>();
    final fromGallery = await AppBottomSheet.show<bool>(
      context,
      title: context.l10n.depositPhoto,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.md,
        children: [
          CustomButton(
            title: context.l10n.depositFromGallery,
            onTap: () => Navigator.pop(context, true),
          ),
          CustomButton(
            title: context.l10n.depositFromCamera,
            kind: ButtonKind.secondary,
            onTap: () => Navigator.pop(context, false),
          ),
        ],
      ),
    );
    if (fromGallery != null) await cubit.take(fromGallery: fromGallery);
  }

  void _send() {
    if (!_formKey.currentState!.validate()) return;
    final cubit = context.read<DepositCubit>();
    if (cubit.state is! SuccessState<OrderPhoto>) {
      AppToast.show(
        context,
        context.l10n.depositPhotoFirst,
        tone: BannerTone.danger,
      );
      return;
    }
    FocusScope.of(context).unfocus();
    cubit.send(amount: parsePrice(_amount.text)!, note: _note.text.trim());
  }

  void _onChange(BuildContext context, BaseState<OrderPhoto>? state) {
    if (state case SuccessState(data: OrderPhoto(isSent: true))) {
      AppToast.show(
        context,
        context.l10n.depositSentToast,
        tone: BannerTone.success,
      );
      _amount.clear();
      _note.clear();
      context.read<DepositCubit>().startAgain();
    }
  }

  String? _checkAmount(String? value) => switch (parsePrice(value ?? '')) {
    null || 0 => context.l10n.depositAmountInvalid,
    > _maxAmount => context.l10n.depositAmountTooBig,
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DepositCubit, BaseState<OrderPhoto>?>(
      listener: _onChange,
      builder: (context, state) {
        final photo = switch (state) {
          SuccessState(:final data) => data,
          _ => null,
        };
        final isBusy = photo?.isSending ?? false;
        // Leaving now would drop the step after the upload.
        return PopScope(
          canPop: !isBusy,
          child: Scaffold(
            body: SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ScreenHeader(title: context.l10n.walletDeposit),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(AppSpacing.xl).add(
                        EdgeInsets.only(
                          bottom: MediaQuery.paddingOf(context).bottom,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: AppSpacing.card,
                        children: [
                          const _PayTo(),
                          AppBanner(
                            title: context.l10n.depositHowTitle,
                            message: context.l10n.depositHowMessage,
                          ),
                          _form(context, state, photo, isBusy: isBusy),
                          CustomButton(
                            title: photo?.error == null
                                ? context.l10n.depositSend
                                : context.l10n.tryAgain,
                            isLoading: isBusy,
                            onTap: _send,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          const _Requests(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _form(
    BuildContext context,
    BaseState<OrderPhoto>? state,
    OrderPhoto? photo, {
    required bool isBusy,
  }) => Form(
    key: _formKey,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.card,
      children: [
        TextFormFieldWidget(
          controller: _amount,
          title: context.l10n.depositAmount,
          hintText: context.l10n.depositAmountHint,
          enabled: !isBusy,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
            LengthLimitingTextInputFormatter(12),
          ],
          myValidator: _checkAmount,
        ),
        TextFormFieldWidget(
          controller: _note,
          title: context.l10n.depositNote,
          hintText: context.l10n.depositNoteHint,
          maxLines: 3,
          enabled: !isBusy,
          inputFormatters: [LengthLimitingTextInputFormatter(_maxNote)],
          myValidator: (value) => (value ?? '').trim().isEmpty
              ? context.l10n.depositNoteMissing
              : null,
        ),
        PhotoBox(
          title: context.l10n.depositPhoto,
          hint: context.l10n.depositPhotoHint,
          onTake: isBusy ? null : _choosePhoto,
          photo: photo,
          error: switch (state) {
            ErrorState(:final error) => error,
            _ => null,
          },
        ),
      ],
    ),
  );
}

/// Where to pay, when the managers wrote it.
class _PayTo extends StatelessWidget {
  const _PayTo();

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<DebtCubit, BaseState<WalletDebt>?>(
        builder: (context, state) => switch (state) {
          SuccessState(data: WalletDebt(:final payTo?)) => OrderSection(
            title: context.l10n.depositPayTo,
            children: [SelectableText(payTo, style: context.text.body)],
          ),
          _ => const SizedBox.shrink(),
        },
      );
}

class _Requests extends StatelessWidget {
  const _Requests();

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<WalletRequestsCubit, BaseState<List<WalletRequest>>?>(
        builder: (context, state) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.card,
          children: [
            Text(context.l10n.depositRequests, style: context.text.heading),
            ...switch (state) {
              null || LoadingState() => [const StatementSkeleton(count: 1)],
              ErrorState(:final error) => [
                InlineError(
                  message: error,
                  onRetry: context.read<WalletRequestsCubit>().load,
                ),
              ],
              SuccessState(data: []) => [
                Text(
                  context.l10n.depositRequestsEmpty,
                  style: context.text.caption,
                ),
              ],
              SuccessState(:final data) => [
                for (final request in data)
                  WalletRequestCard(
                    key: ValueKey(request.id),
                    request: request,
                  ),
              ],
            },
          ],
        ),
      );
}
