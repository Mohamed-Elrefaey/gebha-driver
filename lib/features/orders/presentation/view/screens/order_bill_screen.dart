import 'package:flutter_bloc/flutter_bloc.dart';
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
import 'package:gebha_driver/features/orders/presentation/view/widget/order_action_listener.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/order_items_section.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/order_skeletons.dart';
import 'package:gebha_driver/features/orders/presentation/view_model/order_action_cubit.dart';
import 'package:gebha_driver/features/orders/presentation/view_model/order_cubit.dart';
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

  void _send() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<OrderActionCubit>().submitBill(
      widget.orderId,
      _read(_amount.text)!,
    );
  }

  @override
  Widget build(BuildContext context) {
    return OrderActionListener(
      onDone: (_) => Navigator.pop(context),
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const ScreenHeader(title: 'حساب الحاجات'),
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
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          if (order.billObjection case final objection?)
            AppBanner(
              title: 'العميل اعترض على الحساب',
              message: objection,
              tone: BannerTone.danger,
            ),
          OrderItemsSection(items: view.items),
          TextFormFieldWidget(
            controller: _amount,
            label: 'دفعت كام في المحلات؟ (بالجنيه)',
            hintText: switch (order.itemsTotal) {
              final before? => 'كتبت قبل كده ${typedPrice(before)}',
              null => 'مثلاً 185.50',
            },
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            myValidator: (typed) =>
                _read(typed) == null ? 'اكتب المبلغ صح، زي 185.50' : null,
          ),
          Text(
            'من غير التوصيل، والعميل هيشوف المبلغ ده بالظبط.',
            style: context.text.caption,
          ),
          if (budget != null)
            ListenableBuilder(
              listenable: _amount,
              builder: (context, _) => (_read(_amount.text) ?? 0) > budget
                  ? AppBanner(
                      title: 'أكتر من ميزانية العميل',
                      message:
                          'ميزانيته ${formatPrice(budget)}. الطلب هيقف لحد ما '
                          'يوافق.',
                      tone: BannerTone.warning,
                    )
                  : AppBanner(
                      title: 'ميزانية العميل',
                      message: formatPrice(budget),
                    ),
            ),
          CustomButton(
            title: 'ابعت الحساب للعميل',
            isLoading: context.watch<OrderActionCubit>().state is LoadingState,
            onTap: order.canEditBill ? _send : null,
          ),
        ],
      ),
    );
  }
}
