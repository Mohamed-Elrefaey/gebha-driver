import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:material_ui/material_ui.dart';

/// For a pickup order whose store the customer already paid.
class StorePaidBanner extends StatelessWidget {
  const StorePaidBanner({super.key});

  @override
  Widget build(BuildContext context) => const AppBanner(
    title: 'الحساب مدفوع، متدفعش حاجة للمحل',
    message: 'هتحصّل من العميل رسوم التوصيل بس.',
    tone: BannerTone.success,
  );
}
