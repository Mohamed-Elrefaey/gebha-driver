import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/l10n/locale_cubit.dart';
import 'package:material_ui/material_ui.dart';

import 'package:gebha_driver/features/notifications/domain/entities/notification_target.dart';
import 'package:gebha_driver/features/notifications/presentation/notification_opener.dart';
import 'package:gebha_driver/features/notifications/presentation/view_model/push_cubit.dart';

/// Opens the screen of a tapped push message. It wraps the first screen of a
/// signed-in account, so the message that started the app is read only then.
class PushListener extends StatelessWidget {
  const PushListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<PushCubit, BaseState<NotificationTarget>?>(
      listener: (context, state) {
        if (state is SuccessState<NotificationTarget>) {
          serviceLocator<NotificationOpener>().open(state.data);
        }
      },
      child: BlocListener<LocaleCubit, Locale>(
        listener: (context, _) => context.read<PushCubit>().languageChanged(),
        child: child,
      ),
    );
  }
}
