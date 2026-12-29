import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/widgets/app_icon.dart';
import 'package:gebha_driver/features/account/presentation/view/screens/account_screen.dart';
import 'package:gebha_driver/features/app_section/view/floating_tab_bar.dart';
import 'package:gebha_driver/features/app_section/view_model/app_section_cubit.dart';
import 'package:gebha_driver/features/notifications/presentation/view/widget/unread_badge.dart';
import 'package:gebha_driver/features/errands/presentation/view/screens/errands_screen.dart';
import 'package:gebha_driver/features/orders/presentation/view/screens/orders_board_screen.dart';
import 'package:gebha_driver/features/wallet/presentation/view/screens/wallet_screen.dart';
import 'package:material_ui/material_ui.dart';

extension on AppTab {
  String label(AppLocalizations l10n) => switch (this) {
    AppTab.available => l10n.tabAvailable,
    AppTab.errands => l10n.tabErrands,
    AppTab.wallet => l10n.tabWallet,
    AppTab.account => l10n.tabAccount,
  };

  AppIcons get icon => switch (this) {
    AppTab.available => AppIcons.box,
    AppTab.errands => AppIcons.tool,
    AppTab.wallet => AppIcons.receipt,
    AppTab.account => AppIcons.user,
  };
}

/// The driver's app: four tabs that keep their state while hidden.
class AppSectionScreen extends StatefulWidget {
  const AppSectionScreen({super.key});

  @override
  State<AppSectionScreen> createState() => _AppSectionScreenState();
}

class _AppSectionScreenState extends State<AppSectionScreen> {
  /// A tab is built, and starts reading its data, the first time it opens.
  final Set<AppTab> _opened = {};

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AppSectionCubit>();
    return BlocBuilder<AppSectionCubit, AppTab>(
      builder: (context, current) {
        _opened.add(current);
        // Back returns to the first tab before it leaves the app.
        return PopScope(
          canPop: current == AppTab.available,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) cubit.open(AppTab.available);
          },
          child: Scaffold(
            extendBody: true,
            body: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  const _TopBar(),
                  Expanded(
                    child: IndexedStack(
                      index: current.index,
                      children: [
                        for (final tab in AppTab.values)
                          if (_opened.contains(tab))
                            _screen(tab)
                          else
                            const SizedBox(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: FloatingTabBar(
              tabs: [
                for (final tab in AppTab.values)
                  (icon: tab.icon, label: tab.label(context.l10n)),
              ],
              current: current.index,
              onSelect: (index) => cubit.open(AppTab.values[index]),
            ),
          ),
        );
      },
    );
  }

  Widget _screen(AppTab tab) => switch (tab) {
    AppTab.available => const OrdersBoardScreen(),
    AppTab.errands => const ErrandsScreen(),
    AppTab.wallet => const WalletScreen(),
    AppTab.account => const AccountScreen(),
  };
}

/// Stays above every tab, so the bell is always at hand.
class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.xl,
        AppSpacing.xs,
        AppSpacing.xl,
        0,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(context.l10n.appName, style: context.text.captionBold),
          ),
          SizedBox.square(
            dimension: AppSizes.touchTarget,
            child: IconButton(
              tooltip: context.l10n.notifications,
              padding: EdgeInsets.zero,
              style: IconButton.styleFrom(
                backgroundColor: context.colors.surface,
                side: BorderSide(color: context.colors.line),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.notifications),
              icon: UnreadBadge(
                child: AppIcon(AppIcons.bell, color: context.colors.inkPrimary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
