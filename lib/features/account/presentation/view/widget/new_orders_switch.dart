import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/features/account/domain/entities/driver_profile.dart';
import 'package:gebha_driver/features/account/presentation/view_model/account_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// Turns off the push of every new order. The driver's own orders still send
/// theirs. Hidden until the account is loaded.
class NewOrdersSwitch extends StatelessWidget {
  const NewOrdersSwitch({super.key});

  Future<void> _save(BuildContext context, bool isOn) async {
    final result = await context.read<AccountCubit>().setNewOrders(isOn: isOn);
    if (result case AppError(:final messageError) when context.mounted) {
      AppToast.show(context, messageError, tone: BannerTone.danger);
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<AccountCubit, BaseState<DriverProfile>?>(
        builder: (context, state) => switch (state) {
          SuccessState(:final data) => Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xxl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l10n.notifications, style: context.text.heading),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    context.l10n.newOrdersPush,
                    style: context.text.body,
                  ),
                  subtitle: Text(
                    context.l10n.newOrdersPushHint,
                    style: context.text.caption,
                  ),
                  value: data.wantsNewOrders,
                  onChanged: (isOn) => _save(context, isOn),
                ),
              ],
            ),
          ),
          _ => const SizedBox.shrink(),
        },
      );
}
