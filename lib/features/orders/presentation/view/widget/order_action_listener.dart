import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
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
            final (message, tone) = _messageOf(context.l10n, data);
            AppToast.show(context, message, tone: tone);
            onDone?.call(data);
        }
      },
      child: child,
    );
  }

  static (String, BannerTone) _messageOf(
    AppLocalizations l10n,
    OrderAction action,
  ) => switch (action) {
    OrderAction.accepted => (l10n.orderAcceptedToast, BannerTone.success),
    OrderAction.advanced => (l10n.orderAdvancedToast, BannerTone.success),
    OrderAction.billSent => (l10n.billReceived, BannerTone.success),
    OrderAction.billPartial => (l10n.billPartialToast, BannerTone.success),
    OrderAction.billOverBudget => (
      l10n.billOverBudgetToast,
      BannerTone.warning,
    ),
    OrderAction.changeProposed => (l10n.changeProposedToast, BannerTone.info),
    OrderAction.changeWithdrawn => (l10n.changeWithdrawnToast, BannerTone.info),
    OrderAction.delivered => (l10n.orderDeliveredToast, BannerTone.success),
    OrderAction.codeRefused => (l10n.errorWrongCode, BannerTone.danger),
    OrderAction.supportTold => (l10n.supportToldToast, BannerTone.success),
  };
}
