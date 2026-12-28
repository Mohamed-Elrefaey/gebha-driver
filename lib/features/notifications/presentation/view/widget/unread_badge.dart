import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:material_ui/material_ui.dart';

import 'package:gebha_driver/features/notifications/presentation/view_model/unread_count_cubit.dart';

/// Shows the number of unread notifications on top of [child].
class UnreadBadge extends StatelessWidget {
  const UnreadBadge({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UnreadCountCubit, BaseState<int>?>(
      builder: (context, state) {
        final count = switch (state) {
          SuccessState(:final data) => data,
          _ => 0,
        };
        return Badge(
          isLabelVisible: count > 0,
          backgroundColor: context.colors.danger,
          label: Text(count > 99 ? '\u2066+99\u2069' : '$count'),
          child: child,
        );
      },
    );
  }
}
