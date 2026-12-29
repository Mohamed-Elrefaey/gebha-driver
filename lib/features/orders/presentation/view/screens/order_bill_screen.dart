import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/egyptian_phone.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/core/widgets/screen_header.dart';
import 'package:gebha_driver/core/widgets/tab_status.dart';
import 'package:gebha_driver/core/widgets/text_form_field_widget.dart';
import 'package:gebha_driver/features/orders/domain/entities/driver_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_photo.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/order_action_listener.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/order_items_section.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/order_skeletons.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/photo_box.dart';
import 'package:gebha_driver/features/orders/presentation/view_model/order_action_cubit.dart';
import 'package:gebha_driver/features/orders/presentation/view_model/order_cubit.dart';
import 'package:gebha_driver/features/orders/presentation/view_model/order_photo_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// The driver enters what the shops were paid.
class OrderBillScreen extends StatefulWidget {
  const OrderBillScreen({super.key, required this.orderId});

  final String orderId;

  @override
  State<OrderBillScreen> createState() => _OrderBillScreenState();
}

class _OrderBillScreenState extends State<OrderBillScreen> {
  /// The largest amount the server accepts, in piasters.
  static const int _maxAmount = 100000000;

  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();

  void _load() => context.read<OrderCubit>().load(widget.orderId);

  @override
  void initState() {
    super.initState();
    _load();
    context.read<OrderPhotoCubit>().recover();
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  static int? _read(String? typed) {
    final amount = parsePrice(EgyptianPhone.toLatinDigits(typed ?? ''));
    return amount != null && amount > 0 && amount <= _maxAmount ? amount : null;
  }

  Future<void> _send(String? savedPhoto) async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final amount = _read(_amount.text)!;
    final photos = context.read<OrderPhotoCubit>();
    final actions = context.read<OrderActionCubit>();
    // A photo taken now takes the place of the one the order has.
    final photo = photos.state is SuccessState<OrderPhoto>
        ? await photos.upload(widget.orderId, OrderPhotoKind.bill)
        : savedPhoto;
    if (photo == null || !mounted) return;
    await actions.submitBill(widget.orderId, amount, photo);
  }

  @override
  Widget build(BuildContext context) {
    return OrderActionListener(
      onDone: (_) => Navigator.pop(context),
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              ScreenHeader(title: context.l10n.billTitle),
              Expanded(
                child: BlocBuilder<OrderCubit, BaseState<OrderView>?>(
                  builder: (context, state) => SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: switch (state) {
                      null || LoadingState() => const OrderSkeleton(),
                      ErrorState(:final error) => TabError(
                        message: error,
                        onRetry: _load,
                      ),
                      SuccessState(:final data) => _form(context, data),
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _form(BuildContext context, OrderView view) {
    final order = view.order;
    final budget = order.budget;
    final photos = context.watch<OrderPhotoCubit>();
    final (photo, cameraError) = switch (photos.state) {
      SuccessState(:final data) => (data, null),
      ErrorState(:final error) => (null, error),
      _ => (null, null),
    };
    final isSending =
        (photo?.isSending ?? false) ||
        context.watch<OrderActionCubit>().state is LoadingState;
    final hasPhoto = photo != null || order.billPhoto != null;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          if (order.billObjection case final objection?)
            AppBanner(
              title: context.l10n.billObjectedTitle,
              message: objection,
              tone: BannerTone.danger,
            ),
          OrderItemsSection(items: view.items),
          PhotoBox(
            title: order.billPhoto == null
                ? context.l10n.billPhotoTake
                : context.l10n.billPhotoTakeAnother,
            hint: order.billPhoto == null
                ? context.l10n.billPhotoHint
                : context.l10n.billPhotoReceived,
            photo: photo,
            error: cameraError,
            onTake: isSending || !order.canEditBill ? null : photos.take,
          ),
          TextFormFieldWidget(
            controller: _amount,
            label: context.l10n.billAmount,
            hintText: switch (order.itemsTotal) {
              final before? => context.l10n.billAmountBefore(
                typedPrice(before),
              ),
              null => context.l10n.billAmountHint,
            },
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            myValidator: (typed) =>
                _read(typed) == null ? context.l10n.billAmountInvalid : null,
          ),
          Text(context.l10n.billAmountNote, style: context.text.caption),
          if (budget != null)
            ListenableBuilder(
              listenable: _amount,
              builder: (context, _) => (_read(_amount.text) ?? 0) > budget
                  ? AppBanner(
                      title: context.l10n.overBudgetTitle,
                      message: context.l10n.overBudgetMessage(
                        formatPrice(budget),
                      ),
                      tone: BannerTone.warning,
                    )
                  : AppBanner(
                      title: context.l10n.customerBudget,
                      message: formatPrice(budget),
                    ),
            ),
          AppBanner(
            title: context.l10n.billAddedTitle,
            message: context.l10n.billAddedMessage,
            tone: BannerTone.warning,
          ),
          if (!hasPhoto)
            Text(context.l10n.billPhotoFirst, style: context.text.caption),
          CustomButton(
            title: context.l10n.confirmBill,
            isLoading: isSending,
            onTap: order.canEditBill && hasPhoto
                ? () => _send(order.billPhoto)
                : null,
          ),
        ],
      ),
    );
  }
}
