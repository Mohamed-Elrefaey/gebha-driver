import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/features/app_update/domain/entities/app_update.dart';
import 'package:gebha_driver/features/app_update/presentation/view_model/app_update_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// Tells the user once that an update is ready. It wraps home, so the message
/// does not come up during the splash or sign-in.
class AppUpdateNotice extends StatefulWidget {
  const AppUpdateNotice({super.key, required this.child});

  final Widget child;

  @override
  State<AppUpdateNotice> createState() => _AppUpdateNoticeState();
}

class _AppUpdateNoticeState extends State<AppUpdateNotice> {
  /// Tests of one screen leave the cubit out, and then nothing shows.
  late final AppUpdateCubit? _cubit;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _cubit = context.read<AppUpdateCubit?>();
    _lifecycle = AppLifecycleListener(onResume: _show);
    // The update may have been ready before home opened.
    WidgetsBinding.instance.addPostFrameCallback((_) => _show());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _show() {
    // The message leaves on its own, so it waits until the user can see it.
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    final isVisible =
        lifecycle == null || lifecycle == AppLifecycleState.resumed;
    if (!mounted || !isVisible) return;
    if (_cubit?.takeNotice() ?? false) {
      AppToast.show(context, context.l10n.appUpdateReady);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = _cubit;
    if (cubit == null) return widget.child;
    return BlocListener<AppUpdateCubit, BaseState<AppUpdate>?>(
      bloc: cubit,
      listener: (_, _) => _show(),
      child: widget.child,
    );
  }
}
