import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/core/widgets/screen_header.dart';
import 'package:gebha_driver/core/widgets/six_digit_field.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_photo.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/order_action_listener.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/photo_box.dart';
import 'package:gebha_driver/features/orders/presentation/view_model/order_action_cubit.dart';
import 'package:gebha_driver/features/orders/presentation/view_model/order_photo_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// The customer, or whoever receives a package, says the code.
class ConfirmDeliveryScreen extends StatefulWidget {
  const ConfirmDeliveryScreen({super.key, required this.orderId});

  final String orderId;

  @override
  State<ConfirmDeliveryScreen> createState() => _ConfirmDeliveryScreenState();
}

class _ConfirmDeliveryScreenState extends State<ConfirmDeliveryScreen> {
  final _code = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Not sent by itself: it may have been taken for another screen.
    context.read<OrderPhotoCubit>().recover();
  }

  Future<void> _takeProof() async {
    final photos = context.read<OrderPhotoCubit>();
    await photos.take();
    if (mounted) await photos.sendProof(widget.orderId);
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _confirm() => context.read<OrderActionCubit>().confirmDelivery(
    widget.orderId,
    _code.text,
  );

  @override
  Widget build(BuildContext context) {
    final actions = context.watch<OrderActionCubit>();
    final isLoading = actions.state is LoadingState;
    final attemptsLeft = actions.attemptsLeft;
    final isLocked = attemptsLeft == 0;
    final photos = context.watch<OrderPhotoCubit>();
    final (photo, cameraError) = switch (photos.state) {
      SuccessState(:final data) => (data, null),
      ErrorState(:final error) => (null, error),
      _ => (null, null),
    };
    final isUploading = photo?.isSending ?? false;
    return OrderActionListener(
      onDone: (action) {
        switch (action) {
          case OrderAction.delivered:
            Navigator.pop(context);
          case _:
            break;
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const ScreenHeader(title: 'تسليم الطلب'),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.xl,
                    children: [
                      Text(
                        'سلّم الطلب وحصّل الفلوس الأول، وبعدها اطلب كود التسليم '
                        'من اللي بيستلم. الكود 6 أرقام.',
                        style: context.text.body,
                      ),
                      _proof(context, photo, cameraError),
                      SixDigitField(
                        controller: _code,
                        autofocus: true,
                        enabled: !isLoading && !isLocked,
                        errorText: switch (attemptsLeft) {
                          null || 0 => null,
                          final left => 'الكود مش صحيح، فاضل لك $left محاولات',
                        },
                      ),
                      if (isLocked) ...[
                        const AppBanner(
                          title: 'الكود اتقفل',
                          message:
                              'المحاولات خلصت. دوس «بلّغ الدعم» وهما هيراجعوا '
                              'الطلب ويأكّدوا التسليم. ماتمشيش من غير ما تتفق '
                              'معاهم.',
                          tone: BannerTone.danger,
                        ),
                        CustomButton(
                          title: 'بلّغ الدعم',
                          isLoading: isLoading,
                          onTap: switch (actions.state) {
                            SuccessState(data: OrderAction.supportTold) => null,
                            _ => () => actions.reportLockedCode(widget.orderId),
                          },
                        ),
                      ] else
                        ListenableBuilder(
                          listenable: _code,
                          builder: (context, _) => CustomButton(
                            title: 'أكّد التسليم',
                            isLoading: isLoading,
                            onTap:
                                _code.text.length == SixDigitField.length &&
                                    !isUploading
                                ? _confirm
                                : null,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _proof(BuildContext context, OrderPhoto? photo, String? cameraError) {
    final photos = context.read<OrderPhotoCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        PhotoBox(
          title: 'صوّر إثبات التسليم (اختياري)',
          hint: 'صورة واضحة للحاجة وهي بتتسلّم',
          photo: photo,
          error: cameraError,
          onTake: _takeProof,
          onRetry: photo?.error == null
              ? null
              : () => photos.sendProof(widget.orderId),
        ),
        if (photo != null && photo.isSent)
          Text('صورة الإثبات اتضافت للطلب', style: context.text.caption)
        else if (photo != null && !photo.isSending && photo.error == null)
          CustomButton(
            title: 'ارفع الصورة',
            kind: ButtonKind.secondary,
            onTap: () => photos.sendProof(widget.orderId),
          ),
      ],
    );
  }
}
