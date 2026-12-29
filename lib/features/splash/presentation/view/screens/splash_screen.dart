import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/widgets/app_logo.dart';
import 'package:gebha_driver/core/widgets/tab_status.dart';
import 'package:gebha_driver/features/access/presentation/view_model/access_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the first screen of the account once its access is known.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.duration});

  /// The least time it stays open.
  final Duration duration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.duration, _open);
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _open() {
    if (_timer.isActive) return;
    if (context.read<AccessCubit>().state case SuccessState(:final data)) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.startOf(data),
        (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              children: [
                const AppLogo(),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  context.l10n.appName,
                  style: context.text.display.copyWith(fontSize: 40),
                ),
                BlocConsumer<AccessCubit, BaseState<AccountAccess>?>(
                  listener: (_, _) => _open(),
                  builder: (context, state) => switch (state) {
                    ErrorState(:final error) => TabError(
                      message: error,
                      onRetry: context.read<AccessCubit>().check,
                    ),
                    _ => const SizedBox.shrink(),
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
