import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/features/orders/presentation/view_model/order_action_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// Tells the driver how each action ended.
class OrderActionListener extends StatelessWidget {
  const OrderActionListener({super.key, required this.child, this.onDone});

  final Widget child;
  final ValueChanged<OrderAction>? onDone;

  @override
  Widget build(BuildContext context) {
    return BlocListener<OrderActionCubit, BaseState<OrderAction>?>(
      listener: (context, state) {
        switch (state) {
          case null || LoadingState():
            break;
          case ErrorState(:final error):
            AppToast.show(context, error, tone: BannerTone.danger);
          // The code screen shows it under the field.
          case SuccessState(data: OrderAction.codeRefused):
            break;
          case SuccessState(:final data):
            final (message, tone) = _messageOf(data);
            AppToast.show(context, message, tone: tone);
            onDone?.call(data);
        }
      },
      child: child,
    );
  }

  static (String, BannerTone) _messageOf(OrderAction action) =>
      switch (action) {
        OrderAction.accepted => ('الطلب بقى معاك', BannerTone.success),
        OrderAction.advanced => ('حالة الطلب اتغيّرت', BannerTone.success),
        OrderAction.billSent => ('الحساب وصل للعميل', BannerTone.success),
        OrderAction.billOverBudget => (
          'الحساب زاد عن الميزانية، استنى موافقة العميل',
          BannerTone.warning,
        ),
        OrderAction.changeProposed => (
          'الاقتراح وصل للعميل، استنى ردّه',
          BannerTone.info,
        ),
        OrderAction.changeWithdrawn => ('سحبت الاقتراح', BannerTone.info),
        OrderAction.delivered => (
          'الطلب اتسلّم، تسلم إيدك',
          BannerTone.success,
        ),
        OrderAction.codeRefused => ('الكود مش صحيح', BannerTone.danger),
        OrderAction.supportTold => (
          'وصلت للدعم، وهيتواصلوا معاك',
          BannerTone.success,
        ),
      };
}
