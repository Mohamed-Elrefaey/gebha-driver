import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/app_card.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_sending.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/vehicle_form_labels.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_work_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// How far a pickup or a return on the phone got, or why the server did not take
/// it.
class ShiftWorkBanner extends StatelessWidget {
  const ShiftWorkBanner({super.key, required this.padding});

  /// Only around a banner that shows.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final stage = switch (context.watch<ShiftCubit>().state) {
      SuccessState(:final data) => data.status.stage,
      _ => null,
    };
    return BlocBuilder<ShiftWorkCubit, BaseState<ShiftSending>?>(
      builder: (context, state) => switch (state) {
        SuccessState(data: ShiftSending(work: final work?))
            when work.refusal != null =>
          // Nothing can be corrected once the shift moved on.
          work.stage == stage
              ? Padding(padding: padding, child: _Refused(work))
              : const SizedBox.shrink(),
        SuccessState(data: final sending) when sending.work != null => Padding(
          padding: padding,
          child: _Waiting(sending, work: sending.work!),
        ),
        _ => const SizedBox.shrink(),
      },
    );
  }
}

class _Refused extends StatelessWidget {
  const _Refused(this.work);

  final ShiftWork work;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      spacing: AppSpacing.sm,
      children: [
        AppBanner(
          tone: BannerTone.danger,
          title: l10n.shiftWorkRefusedTitle,
          message: refusalMessage(l10n, work)!,
        ),
        CustomButton(
          title: l10n.shiftWorkCorrect,
          onTap: () => Navigator.pushNamed(
            context,
            AppRoutes.vehicleForm,
            arguments: work.stage,
          ),
        ),
      ],
    );
  }
}

class _Waiting extends StatelessWidget {
  const _Waiting(this.sending, {required this.work});

  final ShiftSending sending;
  final ShiftWork work;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sent = work.sentPhotos;
    final total = work.photos.length;
    return AppCard(
      onTap: null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Text(l10n.shiftWorkWaitingTitle, style: context.text.bodyBold),
          Text(
            l10n.shiftWorkProgress(sent, total),
            style: context.text.captionBold,
          ),
          // The text above says the same.
          ExcludeSemantics(
            child: LinearProgressIndicator(
              value: total == 0 ? 1 : sent / total,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              color: context.colors.primary,
              backgroundColor: context.colors.line,
            ),
          ),
          if (sending.problem case final problem?)
            Semantics(
              liveRegion: true,
              child: Text(
                problem,
                style: context.text.caption.copyWith(
                  color: context.colors.warning,
                ),
              ),
            ),
          Text(l10n.shiftWorkWaitingMessage, style: context.text.caption),
          if (sending.problem != null)
            CustomButton(
              title: l10n.shiftWorkSendNow,
              kind: ButtonKind.secondary,
              isLoading: sending.isSending,
              onTap: context.read<ShiftWorkCubit>().send,
            ),
        ],
      ),
    );
  }
}
