import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_text_styles.dart';
import 'package:gebha_driver/core/widgets/app_icon.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/core/widgets/screen_header.dart';
import 'package:gebha_driver/core/widgets/skeleton.dart';
import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/widgets/skeleton_line.dart';
import 'package:gebha_driver/core/widgets/tab_status.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:material_ui/material_ui.dart';

import 'package:gebha_driver/features/notifications/domain/entities/app_notification.dart';
import 'package:gebha_driver/features/notifications/domain/entities/notification_target.dart';
import 'package:gebha_driver/features/notifications/presentation/notification_opener.dart';
import 'package:gebha_driver/features/notifications/presentation/view/widget/notification_card.dart';
import 'package:gebha_driver/features/notifications/presentation/view/widget/push_permission_banner.dart';
import 'package:gebha_driver/features/notifications/presentation/view_model/notifications_cubit.dart';
import 'package:gebha_driver/features/notifications/presentation/view_model/unread_count_cubit.dart';

/// There is no money filter, because no notification is about money yet.
enum _Filter {
  all,
  orders;

  String label(AppLocalizations l10n) => switch (this) {
    all => l10n.all,
    orders => l10n.filterOrders,
  };

  bool matches(AppNotification notification) =>
      this == all ||
      switch (notification.target.type) {
        NotificationType.order ||
        NotificationType.availableOrder ||
        NotificationType.chat ||
        NotificationType.errand => true,
        NotificationType.general || NotificationType.driverReview => false,
      };
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _isMarkingAll = false;
  _Filter _filter = _Filter.all;

  Future<void> _markAllRead() async {
    setState(() => _isMarkingAll = true);
    final error = await context.read<NotificationsCubit>().markAllRead();
    if (!mounted) return;
    setState(() => _isMarkingAll = false);
    if (error != null) {
      AppToast.show(context, error, tone: BannerTone.danger);
    }
  }

  void _open(AppNotification notification) {
    context.read<NotificationsCubit>().markRead(notification);
    serviceLocator<NotificationOpener>().open(notification.target);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<NotificationsCubit>();
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(title: context.l10n.notifications),
            Expanded(
              child:
                  BlocBuilder<
                    NotificationsCubit,
                    BaseState<List<AppNotification>>?
                  >(
                    builder: (context, state) => ListView(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      children: [
                        const PushPermissionBanner(),
                        ...switch (state) {
                          null || LoadingState() => const [_LoadingGroup()],
                          ErrorState(:final error) => [
                            TabError(message: error, onRetry: cubit.load),
                          ],
                          SuccessState(:final data) when data.isEmpty => const [
                            _Empty(),
                          ],
                          SuccessState(:final data) => _content(data),
                        },
                      ],
                    ),
                  ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _content(List<AppNotification> notifications) {
    final shown = notifications.where(_filter.matches).toList();
    final groups = <String, List<AppNotification>>{};
    for (final notification in shown) {
      groups
          .putIfAbsent(_dayLabel(notification.createdAt), () => [])
          .add(notification);
    }
    return [
      Wrap(
        spacing: AppSpacing.sm,
        children: [
          for (final filter in _Filter.values)
            ChoiceChip(
              label: Text(filter.label(context.l10n)),
              selected: filter == _filter,
              showCheckmark: false,
              onSelected: (_) => setState(() => _filter = filter),
            ),
        ],
      ),
      // The count also has the ones that are too old for this list.
      BlocBuilder<UnreadCountCubit, BaseState<int>?>(
        builder: (context, count) =>
            notifications.any((notification) => !notification.isRead) ||
                (count is SuccessState<int> && count.data > 0)
            ? Align(
                alignment: AlignmentDirectional.centerEnd,
                child: CustomButton(
                  title: context.l10n.markAllRead,
                  kind: ButtonKind.ghost,
                  width: null,
                  onTap: _isMarkingAll ? null : _markAllRead,
                ),
              )
            : const SizedBox(height: AppSpacing.md),
      ),
      if (shown.isEmpty) const _Empty(),
      for (final MapEntry(key: label, value: group) in groups.entries) ...[
        Text(label, style: context.text.heading),
        for (final notification in group)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: NotificationCard(
              notification: notification,
              onTap: () => _open(notification),
            ),
          ),
        const SizedBox(height: AppSpacing.lg),
      ],
    ];
  }

  String _dayLabel(DateTime time) {
    final now = DateTime.now();
    final days = DateTime.utc(
      now.year,
      now.month,
      now.day,
    ).difference(DateTime.utc(time.year, time.month, time.day)).inDays;
    return switch (days) {
      <= 0 => context.l10n.today,
      1 => context.l10n.yesterday,
      _ => context.l10n.earlier,
    };
  }
}

class _LoadingGroup extends StatelessWidget {
  const _LoadingGroup();

  @override
  Widget build(BuildContext context) {
    return Skeleton(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SkeletonLine(style: AppTextStyles.heading, width: 72),
          for (var i = 0; i < 5; i++)
            const Padding(
              padding: EdgeInsets.only(top: AppSpacing.sm),
              child: NotificationCardSkeleton(),
            ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
      child: Column(
        spacing: AppSpacing.md,
        children: [
          CircleAvatar(
            radius: AppSizes.emptyIcon / 2,
            backgroundColor: context.colors.muted,
            child: AppIcon(AppIcons.bell, color: context.colors.inkTertiary),
          ),
          Text(
            context.l10n.notificationsEmptyTitle,
            style: context.text.heading,
          ),
          Text(
            context.l10n.notificationsEmptyMessage,
            textAlign: TextAlign.center,
            style: context.text.caption,
          ),
        ],
      ),
    );
  }
}
