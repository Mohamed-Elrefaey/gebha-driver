import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/features/fleet/domain/entities/vehicle_form.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/vehicle_form_labels.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/submit_vehicle_form_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/vehicle_form_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// What every page of the form has: a scrolling body, and the buttons under it.
class VehicleFormLayout extends StatelessWidget {
  const VehicleFormLayout({
    super.key,
    required this.view,
    required this.children,
  });

  final VehicleFormView view;
  final List<Widget> children;

  /// The reading that the server asked about can be confirmed where it is, when
  /// it is all that is left.
  bool get _sends =>
      view.page == VehicleFormPage.review ||
      view.confirmsJump && view.form.firstOpenPage == VehicleFormPage.review;

  void _next(BuildContext context) {
    final page = _sends ? view.form.firstOpenPage : view.page;
    if (vehicleFormProblem(context.l10n, view.form, page) case final problem?) {
      AppToast.show(context, problem, tone: BannerTone.warning);
      context.read<VehicleFormCubit>().openPage(page);
      return;
    }
    FocusScope.of(context).unfocus();
    if (_sends) {
      context.read<SubmitVehicleFormCubit>().submit(view);
    } else {
      context.read<VehicleFormCubit>().next();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isBusy =
        context.watch<SubmitVehicleFormCubit>().state is LoadingState;
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.lg,
              children: children,
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: context.colors.surface,
            border: Border(top: BorderSide(color: context.colors.line)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.md,
            ),
            child: Row(
              spacing: AppSpacing.md,
              children: [
                Expanded(
                  flex: 2,
                  child: CustomButton(
                    title: switch (_sends) {
                      false => l10n.next,
                      true when view.confirmsJump => l10n.vehicleReadingIsRight,
                      true => view.form.stage.confirm(l10n),
                    },
                    isLoading: isBusy,
                    onTap: () => _next(context),
                  ),
                ),
                if (view.page != view.form.pages.first)
                  Expanded(
                    child: CustomButton(
                      title: l10n.back,
                      kind: ButtonKind.secondary,
                      onTap: isBusy
                          ? null
                          : context.read<VehicleFormCubit>().back,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
