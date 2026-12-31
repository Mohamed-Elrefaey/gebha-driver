import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/app_card.dart';
import 'package:gebha_driver/core/widgets/app_icon.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/core/widgets/empty_state.dart';
import 'package:gebha_driver/features/account/domain/entities/driver_profile.dart';
import 'package:gebha_driver/features/account/presentation/view_model/account_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// Whether the driver takes new orders now. True until the account is loaded, as
/// on the server.
bool watchIsOnline(BuildContext context) =>
    context.select((AccountCubit cubit) => _isOnline(cubit.state));

bool readIsOnline(BuildContext context) =>
    _isOnline(context.read<AccountCubit>().state);

bool _isOnline(BaseState<DriverProfile>? state) => switch (state) {
  SuccessState(:final data) => data.wantsNewOrders,
  _ => true,
};

Future<void> _setOnline(BuildContext context, {required bool isOnline}) async {
  final result = await context.read<AccountCubit>().setNewOrders(
    isOn: isOnline,
  );
  if (result case AppError(:final messageError) when context.mounted) {
    AppToast.show(context, messageError, tone: BannerTone.danger);
  }
}

/// Goes online or offline. An offline driver sees no new orders and gets no push
/// of them. The orders they already have go on.
class OnlineSwitch extends StatelessWidget {
  const OnlineSwitch({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<AccountCubit, BaseState<DriverProfile>?>(
        builder: (context, state) {
          final isLoaded = state is SuccessState<DriverProfile>;
          final isOnline = watchIsOnline(context);
          final colors = context.colors;
          return AppCard(
            onTap: null,
            child: Row(
              spacing: AppSpacing.md,
              children: [
                Icon(
                  Icons.circle,
                  size: AppSizes.statusIcon,
                  color: isOnline ? colors.primary : colors.inkTertiary,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isOnline ? context.l10n.online : context.l10n.offline,
                        style: context.text.bodyBold,
                      ),
                      Text(
                        isOnline
                            ? context.l10n.onlineHint
                            : context.l10n.offlineHint,
                        style: context.text.caption,
                      ),
                    ],
                  ),
                ),
                Semantics(
                  label: context.l10n.online,
                  child: Switch(
                    value: isOnline,
                    onChanged: isLoaded
                        ? (value) => _setOnline(context, isOnline: value)
                        : null,
                  ),
                ),
              ],
            ),
          );
        },
      );
}

/// In the place of the new orders or errands.
class OfflineNotice extends StatelessWidget {
  const OfflineNotice({super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.md,
    children: [
      EmptyState(
        icon: AppIcons.box,
        title: context.l10n.offlineTitle,
        message: context.l10n.offlineMessage,
      ),
      CustomButton(
        title: context.l10n.goOnline,
        onTap: () => _setOnline(context, isOnline: true),
      ),
    ],
  );
}
