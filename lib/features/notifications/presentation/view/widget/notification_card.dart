import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_text_styles.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/app_card.dart';
import 'package:gebha_driver/core/widgets/app_icon.dart';
import 'package:gebha_driver/core/widgets/icon_tile.dart';
import 'package:gebha_driver/core/widgets/skeleton.dart';
import 'package:gebha_driver/core/widgets/skeleton_line.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:material_ui/material_ui.dart';

import 'package:gebha_driver/features/notifications/domain/entities/app_notification.dart';
import 'package:gebha_driver/features/notifications/domain/entities/notification_target.dart';

const double _iconSize = AppSizes.iconTile;

class NotificationCard extends StatelessWidget {
  const NotificationCard({
    super.key,
    required this.notification,
    required this.onTap,
  });

  final AppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isRead = notification.isRead;
    return Semantics(
      value: isRead ? null : context.l10n.unread,
      child: AppCard(
        onTap: onTap,
        child: _CardLayout(
          icon: IconTile(
            icon: switch (notification.target.type) {
              NotificationType.order ||
              NotificationType.availableOrder => AppIcons.box,
              NotificationType.general => AppIcons.bell,
              NotificationType.chat => AppIcons.user,
              NotificationType.errand => AppIcons.tool,
              NotificationType.driverReview => AppIcons.user,
            },
            size: _iconSize,
            background: isRead
                ? context.colors.muted
                : context.colors.primarySoft,
            foreground: isRead
                ? context.colors.inkTertiary
                : context.colors.primary,
          ),
          lines: [
            Row(
              spacing: AppSpacing.sm,
              children: [
                Expanded(
                  child: Text(
                    notification.title,
                    style: isRead ? context.text.body : context.text.bodyBold,
                  ),
                ),
                if (!isRead)
                  CircleAvatar(
                    radius: AppSizes.dot / 2,
                    backgroundColor: context.colors.primary,
                  ),
              ],
            ),
            Text(notification.body, style: context.text.caption),
            Text(
              formatOrderTime(notification.createdAt),
              style: context.text.micro,
            ),
          ],
        ),
      ),
    );
  }
}

/// Laid out like [NotificationCard]. Put it inside a [Skeleton].
class NotificationCardSkeleton extends StatelessWidget {
  const NotificationCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppCard(
      onTap: null,
      child: _CardLayout(
        icon: SkeletonBox(
          width: _iconSize,
          height: _iconSize,
          radius: _iconSize / 3,
        ),
        lines: [
          SkeletonLine(style: AppTextStyles.bodyBold, width: 140),
          SkeletonLine(style: AppTextStyles.caption, width: 200),
          SkeletonLine(style: AppTextStyles.micro, width: 80),
        ],
      ),
    );
  }
}

class _CardLayout extends StatelessWidget {
  const _CardLayout({required this.icon, required this.lines});

  final Widget icon;
  final List<Widget> lines;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.md,
      children: [
        icon,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xxs,
            children: lines,
          ),
        ),
      ],
    );
  }
}
