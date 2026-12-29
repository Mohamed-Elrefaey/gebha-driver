import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/theme/app_text_styles.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/inline_error.dart';
import 'package:gebha_driver/core/widgets/skeleton.dart';
import 'package:gebha_driver/core/widgets/skeleton_line.dart';
import 'package:gebha_driver/features/errands/domain/entities/server_clock.dart';
import 'package:gebha_driver/features/errands/presentation/view_model/server_clock_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// The time the customer has left to pay, on the server's clock and not the
/// phone's.
class PaymentCountdown extends StatefulWidget {
  const PaymentCountdown({super.key, required this.dueAt});

  final DateTime dueAt;

  @override
  State<PaymentCountdown> createState() => _PaymentCountdownState();
}

class _PaymentCountdownState extends State<PaymentCountdown> {
  late final Timer _ticker;
  late final AppLifecycleListener _lifecycle;

  void _loadClock() => context.read<ServerClockCubit>().load();

  @override
  void initState() {
    super.initState();
    _loadClock();
    _ticker = Timer.periodic(
      const Duration(seconds: 1),
      (_) => setState(() {}),
    );
    // The clock can stop while the phone sleeps.
    _lifecycle = AppLifecycleListener(onResume: _loadClock);
  }

  @override
  void dispose() {
    _ticker.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  static String _format(Duration left) {
    final minutes = left.inMinutes.toString().padLeft(2, '0');
    final seconds = (left.inSeconds % 60).toString().padLeft(2, '0');
    return ltr('$minutes:$seconds');
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ServerClockCubit, BaseState<ServerClock>?>(
        builder: (context, state) => switch (state) {
          null || LoadingState() => const Skeleton(
            child: SkeletonLine(style: AppTextStyles.bodyBold, width: 180),
          ),
          ErrorState(:final error) => InlineError(
            message: error,
            onRetry: _loadClock,
          ),
          SuccessState(:final data) => _timeLeft(
            context,
            widget.dueAt.difference(data.now()),
          ),
        },
      );

  Widget _timeLeft(BuildContext context, Duration left) => Text(
    left > Duration.zero
        ? context.l10n.paymentTimeLeft(_format(left))
        : context.l10n.paymentTimeOver,
    style: context.text.bodyBold.copyWith(color: context.colors.warning),
  );
}
