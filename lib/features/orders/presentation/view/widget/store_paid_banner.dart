import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:material_ui/material_ui.dart';

/// For a pickup order whose store the customer already paid.
class StorePaidBanner extends StatelessWidget {
  const StorePaidBanner({super.key, this.hasOutstandingFee = false});

  /// The customer also owes a late cancellation fee of an earlier order.
  final bool hasOutstandingFee;

  @override
  Widget build(BuildContext context) => AppBanner(
    title: 'الحساب مدفوع، متدفعش حاجة للمحل',
    message: hasOutstandingFee
        ? 'هتحصّل من العميل رسوم التوصيل ورسم الإلغاء القديم بس.'
        : 'هتحصّل من العميل رسوم التوصيل بس.',
    tone: BannerTone.success,
  );
}
