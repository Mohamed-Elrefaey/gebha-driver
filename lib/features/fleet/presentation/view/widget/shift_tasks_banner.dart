import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/widgets/app_card.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_task.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/money_labels.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_tasks_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// What waits on the phone to be sent, and what the server did not take.
class ShiftTasksBanner extends StatelessWidget {
  const ShiftTasksBanner({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ShiftTasksCubit, BaseState<TaskQueue>?>(
        builder: (context, state) => switch (state) {
          SuccessState(data: final queue) when queue.tasks.isNotEmpty => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.sm,
            children: [for (final task in queue.tasks) _Task(task, queue)],
          ),
          _ => const SizedBox.shrink(),
        },
      );
}

class _Task extends StatelessWidget {
  const _Task(this.task, this.queue);

  final ShiftTask task;
  final TaskQueue queue;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<ShiftTasksCubit>();
    final refusal = task.refusalMessage(l10n);
    final problem = refusal == null ? queue.problem : null;
    return AppCard(
      onTap: null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Text(task.title(l10n), style: context.text.bodyBold),
          Text(
            refusal == null ? l10n.taskWaiting : l10n.taskRefused,
            style: context.text.captionBold.copyWith(
              color: refusal == null
                  ? context.colors.warning
                  : context.colors.danger,
            ),
          ),
          if (refusal ?? problem case final message?)
            Semantics(
              liveRegion: true,
              child: Text(message, style: context.text.caption),
            ),
          if (task.refusal == TaskRefusal.odometerJump)
            CustomButton(
              title: l10n.taskConfirmReading,
              onTap: () => cubit.confirmReading(task.requestId),
            ),
          if (refusal != null)
            CustomButton(
              title: l10n.taskRemove,
              kind: ButtonKind.secondary,
              onTap: () => cubit.remove(task.requestId),
            )
          else if (problem != null)
            CustomButton(
              title: l10n.shiftWorkSendNow,
              kind: ButtonKind.secondary,
              isLoading: queue.isSending,
              onTap: cubit.send,
            ),
        ],
      ),
    );
  }
}
