import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/core/widgets/screen_header.dart';
import 'package:gebha_driver/core/widgets/six_digit_field.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/order_action_listener.dart';
import 'package:gebha_driver/features/orders/presentation/view_model/order_action_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// The customer, or whoever receives a package, says the code.
class ConfirmDeliveryScreen extends StatefulWidget {
  const ConfirmDeliveryScreen({super.key, required this.orderId});

  final String orderId;

  @override
  State<ConfirmDeliveryScreen> createState() => _ConfirmDeliveryScreenState();
}

class _ConfirmDeliveryScreenState extends State<ConfirmDeliveryScreen> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _confirm() => context.read<OrderActionCubit>().confirmDelivery(
    widget.orderId,
    _code.text,
  );

  @override
  Widget build(BuildContext context) {
    final state = context.watch<OrderActionCubit>().state;
    final isLoading = state is LoadingState;
    return OrderActionListener(
      onDone: (_) => Navigator.pop(context),
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const ScreenHeader(title: 'تسليم الطلب'),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.xl,
                    children: [
                      Text(
                        'سلّم الطلب وحصّل الفلوس الأول، وبعدها اطلب كود التسليم '
                        'من اللي بيستلم. الكود 6 أرقام.',
                        style: context.text.body,
                      ),
                      SixDigitField(
                        controller: _code,
                        autofocus: true,
                        enabled: !isLoading,
                      ),
                      ListenableBuilder(
                        listenable: _code,
                        builder: (context, _) => CustomButton(
                          title: 'أكّد التسليم',
                          isLoading: isLoading,
                          onTap: _code.text.length == SixDigitField.length
                              ? _confirm
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
