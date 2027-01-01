import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/shift_sheets.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/refuse_order_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// Gives an order back to the management, before it is being prepared.
class RefuseOrderButton extends StatelessWidget {
  const RefuseOrderButton({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => serviceLocator<RefuseOrderCubit>(),
    child: BlocConsumer<RefuseOrderCubit, BaseState<void>?>(
      listener: (context, state) {
        switch (state) {
          case null || LoadingState():
            break;
          case ErrorState(:final error):
            AppToast.show(context, error, tone: BannerTone.danger);
          case SuccessState():
            AppToast.show(context, context.l10n.orderRefusedToast);
            Navigator.maybePop(context);
        }
      },
      builder: (context, state) => CustomButton(
        title: context.l10n.refuseOrder,
        kind: ButtonKind.ghost,
        isLoading: state is LoadingState,
        onTap: () async {
          final reason = await askForRefusalReason(context);
          if (reason == null || !context.mounted) return;
          await context.read<RefuseOrderCubit>().refuse(orderId, reason);
        },
      ),
    ),
  );
}
