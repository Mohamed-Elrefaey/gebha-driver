import 'package:gebha_driver/features/wallet/presentation/view/widget/wallet_skeletons.dart';
import 'package:material_ui/material_ui.dart';

/// Reads the next page when the list is scrolled near its end.
class NextPage extends StatefulWidget {
  const NextPage({super.key, required this.load});

  final VoidCallback load;

  @override
  State<NextPage> createState() => _NextPageState();
}

class _NextPageState extends State<NextPage> {
  @override
  void initState() {
    super.initState();
    // The list builds this only near the screen.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.load();
    });
  }

  @override
  Widget build(BuildContext context) => const StatementSkeleton(count: 1);
}
