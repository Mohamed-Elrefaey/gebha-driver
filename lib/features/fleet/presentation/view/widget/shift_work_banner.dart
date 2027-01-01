import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_work_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// Says that a pickup or a return is still on the phone, or why the server did
/// not take it.
class ShiftWorkBanner extends StatelessWidget {
  const ShiftWorkBanner({super.key, required this.padding});

  /// Only around a banner that shows.
  final EdgeInsetsGeometry padding;

  static String _refusal(AppLocalizations l10n, WorkRefusal refusal, int? km) =>
      switch (refusal) {
        WorkRefusal.odometerLow when km != null => l10n.errorOdometerLow(
          formatOdometer(km),
        ),
        WorkRefusal.odometerJump when km != null => l10n.errorOdometerJump(
          formatOdometer(km),
        ),
        WorkRefusal.odometerLow ||
        WorkRefusal.odometerJump => l10n.errorOdometerWrong,
        WorkRefusal.photoMissing => l10n.errorShiftPhotoMissing,
        WorkRefusal.shiftChanged => l10n.errorShiftChanged,
        WorkRefusal.invalid => l10n.errorInvalidInput,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<ShiftWorkCubit, BaseState<ShiftWork?>?>(
      builder: (context, state) => switch (state) {
        SuccessState(data: final work?) => Padding(
          padding: padding,
          child: switch (work.refusal) {
            null => AppBanner(
              title: l10n.shiftWorkWaitingTitle,
              message: l10n.shiftWorkWaitingMessage,
            ),
            final refusal => AppBanner(
              tone: BannerTone.danger,
              title: l10n.shiftWorkRefusedTitle,
              message: _refusal(l10n, refusal, work.lastKm),
            ),
          },
        ),
        _ => const SizedBox.shrink(),
      },
    );
  }
}
