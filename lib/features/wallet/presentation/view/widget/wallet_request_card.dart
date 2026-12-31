import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/app_card.dart';
import 'package:gebha_driver/core/widgets/status_chip.dart';
import 'package:gebha_driver/features/wallet/domain/entities/wallet_request.dart';
import 'package:material_ui/material_ui.dart';

/// One payment the driver told about, and what the managers said.
class WalletRequestCard extends StatelessWidget {
  const WalletRequestCard({super.key, required this.request});

  final WalletRequest request;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (label, tone) = switch (request.status) {
      WalletRequestStatus.pending => (l10n.depositPending, ChipTone.warning),
      WalletRequestStatus.approved => (l10n.depositApproved, ChipTone.success),
      WalletRequestStatus.rejected => (l10n.depositRejected, ChipTone.danger),
    };
    return AppCard(
      onTap: null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.tight,
        children: [
          Text(formatPrice(request.amount), style: context.text.heading),
          Text(formatOrderTime(request.createdAt), style: context.text.caption),
          StatusChip(label: label, tone: tone),
          if (request.note case final note?)
            Text(note, style: context.text.body),
          if (request.reviewNote case final reason?
              when request.status == WalletRequestStatus.rejected)
            Text(
              l10n.depositRejectedWhy(reason),
              style: context.text.bodyBold.copyWith(
                color: context.colors.danger,
              ),
            ),
        ],
      ),
    );
  }
}
