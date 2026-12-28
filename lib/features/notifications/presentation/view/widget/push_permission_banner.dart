import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:material_ui/material_ui.dart';

import 'package:gebha_driver/features/notifications/presentation/view_model/push_permission_cubit.dart';

/// Offers to turn on push messages, and disappears once they are allowed or
/// the driver refused.
class PushPermissionBanner extends StatefulWidget {
  const PushPermissionBanner({super.key});

  @override
  State<PushPermissionBanner> createState() => _PushPermissionBannerState();
}

class _PushPermissionBannerState extends State<PushPermissionBanner> {
  bool _wasAsked = false;

  Future<void> _ask() async {
    final cubit = context.read<PushPermissionCubit>();
    await cubit.request();
    if (!mounted) return;
    setState(() => _wasAsked = true);
    if (cubit.state case SuccessState(data: true)) return;
    AppToast.show(
      context,
      'تقدر تفعّل الإشعارات في أي وقت من إعدادات الموبايل',
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PushPermissionCubit, BaseState<bool>?>(
      builder: (context, state) {
        final isRefused = state is SuccessState<bool> && !state.data;
        if (!isRefused || _wasAsked) return const SizedBox();
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: Column(
            spacing: AppSpacing.sm,
            children: [
              const AppBanner(
                title: 'الإشعارات مقفولة',
                message:
                    'فعّلها عشان توصلك رسايل العملاء وأخبار الإيرند أول بأول',
              ),
              CustomButton(
                title: 'فعّل الإشعارات',
                kind: ButtonKind.secondary,
                onTap: _ask,
              ),
            ],
          ),
        );
      },
    );
  }
}
