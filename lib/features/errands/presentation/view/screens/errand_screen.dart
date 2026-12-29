import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/app_bottom_sheet.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/core/widgets/screen_header.dart';
import 'package:gebha_driver/core/widgets/tab_status.dart';
import 'package:gebha_driver/features/errands/domain/entities/errand.dart';
import 'package:gebha_driver/features/errands/domain/entities/my_offer.dart';
import 'package:gebha_driver/features/errands/presentation/view/widget/errand_content.dart';
import 'package:gebha_driver/features/errands/presentation/view/widget/errand_skeletons.dart';
import 'package:gebha_driver/features/errands/presentation/view/widget/offer_sheet.dart';
import 'package:gebha_driver/features/errands/presentation/view_model/errand_action_cubit.dart';
import 'package:gebha_driver/features/errands/presentation/view_model/errand_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// One errand, in whatever status a list or a notification finds it.
class ErrandScreen extends StatefulWidget {
  const ErrandScreen({super.key, required this.errandId});

  final String errandId;

  @override
  State<ErrandScreen> createState() => _ErrandScreenState();
}

class _ErrandScreenState extends State<ErrandScreen> {
  void _load() => context.read<ErrandCubit>().load(widget.errandId);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _offer(Future<OfferForm?> asked) async {
    final form = await asked;
    if (form == null || !mounted) return;
    await context.read<ErrandActionCubit>().offer(form);
  }

  Future<void> _withdraw() async {
    final sure = await AppBottomSheet.show<bool>(
      context,
      title: context.l10n.withdrawOfferQuestion,
      builder: (context) => CustomButton(
        title: context.l10n.withdrawOfferConfirm,
        kind: ButtonKind.danger,
        onTap: () => Navigator.pop(context, true),
      ),
    );
    if (sure != true || !mounted) return;
    await context.read<ErrandActionCubit>().withdraw(widget.errandId);
  }

  void _showResult(BuildContext context, BaseState<ErrandAction>? state) {
    switch (state) {
      case null || LoadingState():
        break;
      case ErrorState(:final error):
        AppToast.show(context, error, tone: BannerTone.danger);
      case SuccessState(:final data):
        AppToast.show(context, switch (data) {
          ErrandAction.offered => context.l10n.offerSentToast,
          ErrandAction.withdrawn => context.l10n.offerWithdrawn,
          ErrandAction.started => context.l10n.errandStartedToast,
        }, tone: BannerTone.success);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ErrandActionCubit, BaseState<ErrandAction>?>(
      listener: _showResult,
      child: Scaffold(
        body: SafeArea(
          child: BlocBuilder<ErrandCubit, BaseState<ErrandView>?>(
            builder: (context, state) => Column(
              children: [
                ScreenHeader(title: context.l10n.errandDetailsTitle),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: switch (state) {
                      null || LoadingState() => const ErrandSkeleton(),
                      ErrorState(:final error) => TabError(
                        message: error,
                        onRetry: _load,
                      ),
                      SuccessState(:final data) => ErrandContent(
                        view: data,
                        onRetryContact: _load,
                      ),
                    },
                  ),
                ),
                if (state case SuccessState(:final data))
                  _buttons(context, data),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buttons(BuildContext context, ErrandView view) {
    final errand = view.errand;
    if (errand == null) return const SizedBox.shrink();
    final isLoading = context.watch<ErrandActionCubit>().state is LoadingState;
    final offer = view.offer;
    final buttons = switch (errand.status) {
      ErrandStatus.open when offer?.status == OfferStatus.pending => [
        CustomButton(
          title: context.l10n.changeOffer,
          isLoading: isLoading,
          onTap: () => _offer(askForOffer(context, errand, old: offer)),
        ),
        CustomButton(
          title: context.l10n.withdrawOffer,
          kind: ButtonKind.danger,
          onTap: isLoading ? null : _withdraw,
        ),
      ],
      ErrandStatus.open => [
        CustomButton(
          title: context.l10n.acceptForPrice(formatPrice(errand.price)),
          isLoading: isLoading,
          onTap: () => _offer(confirmPostedPrice(context, errand)),
        ),
        CustomButton(
          title: context.l10n.sendAnotherOffer,
          kind: ButtonKind.secondary,
          onTap: isLoading ? null : () => _offer(askForOffer(context, errand)),
        ),
      ],
      ErrandStatus.accepted || ErrandStatus.paid => [
        CustomButton(
          title: context.l10n.startErrand,
          isLoading: isLoading,
          onTap: () => context.read<ErrandActionCubit>().start(widget.errandId),
        ),
      ],
      ErrandStatus.inProgress => [
        CustomButton(
          title: context.l10n.finishErrand,
          onTap: () => Navigator.pushNamed(
            context,
            AppRoutes.errandProof,
            arguments: widget.errandId,
          ),
        ),
      ],
      _ => const <Widget>[],
    };
    if (buttons.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.sm,
        children: buttons,
      ),
    );
  }
}
