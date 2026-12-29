import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:material_ui/material_ui.dart';

/// For a pickup order whose store the customer already paid.
class StorePaidBanner extends StatelessWidget {
  const StorePaidBanner({super.key, this.hasOutstandingFee = false});

  /// The customer also owes a late cancellation fee of an earlier order.
  final bool hasOutstandingFee;

  @override
  Widget build(BuildContext context) => AppBanner(
    title: context.l10n.storePaidTitle,
    message: hasOutstandingFee
        ? context.l10n.storePaidWithFeeMessage
        : context.l10n.storePaidMessage,
    tone: BannerTone.success,
  );
}
