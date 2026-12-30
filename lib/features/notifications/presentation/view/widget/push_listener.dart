import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:material_ui/material_ui.dart';

import 'package:gebha_driver/features/notifications/domain/entities/notification_target.dart';
import 'package:gebha_driver/features/notifications/domain/entities/push_message.dart';
import 'package:gebha_driver/features/notifications/presentation/notification_opener.dart';
import 'package:gebha_driver/features/notifications/presentation/view_model/push_cubit.dart';
import 'package:gebha_driver/features/notifications/presentation/view_model/received_push_cubit.dart';

/// Opens the screen of a tapped push message, and shows a message that arrives
/// while the app is open. It wraps the first screen of a signed-in account,
/// so the message that started the app is read only then.
class PushListener extends StatelessWidget {
  const PushListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<PushCubit, BaseState<NotificationTarget>?>(
          listener: (context, state) {
            if (state is SuccessState<NotificationTarget>) {
              serviceLocator<NotificationOpener>().open(state.data);
            }
          },
        ),
        BlocListener<ReceivedPushCubit, BaseState<PushMessage>?>(
          listener: (context, state) {
            if (state is SuccessState<PushMessage>) _show(context, state.data);
          },
        ),
      ],
      child: child,
    );
  }

  void _show(BuildContext context, PushMessage message) {
    // The chat on the screen shows the message itself.
    if (message.target.type == NotificationType.chat &&
        serviceLocator<NotificationOpener>().isShowing(message.target)) {
      return;
    }
    // The driver may not be looking. Android plays no sound here: Flutter has
    // none for it.
    unawaited(HapticFeedback.vibrate());
    final push = context.read<PushCubit>();
    AppToast.show(
      context,
      message.body,
      title: message.title,
      onTap: () => push.open(message.target),
    );
  }
}
