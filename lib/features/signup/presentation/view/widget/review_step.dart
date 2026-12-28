import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/egyptian_phone.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/features/signup/domain/entities/driver_application.dart';
import 'package:gebha_driver/features/signup/domain/entities/signup_view.dart';
import 'package:gebha_driver/features/signup/presentation/view/widget/photo_card.dart';
import 'package:gebha_driver/features/signup/presentation/view/widget/signup_labels.dart';
import 'package:gebha_driver/features/signup/presentation/view/widget/signup_section.dart';
import 'package:gebha_driver/features/signup/presentation/view/widget/signup_step_layout.dart';
import 'package:gebha_driver/features/signup/presentation/view_model/signup_cubit.dart';
import 'package:gebha_driver/features/signup/presentation/view_model/signup_photos_cubit.dart';
import 'package:gebha_driver/features/signup/presentation/view_model/submit_application_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// Everything that will be sent. What is missing opens its step.
class ReviewStep extends StatelessWidget {
  const ReviewStep({super.key, required this.view});

  final SignupView view;

  /// Photos that are still on their way, or that failed.
  String? _photoProblem(BuildContext context) {
    final photos = context.read<SignupPhotosCubit>().photos;
    for (final document in view.application.neededDocuments) {
      if (!view.application.canEdit(document)) continue;
      if (photoProblem(view, photos, document) case final problem?) {
        return problem;
      }
    }
    return null;
  }

  void _send(BuildContext context) {
    final problem = view.missing.isEmpty
        ? _photoProblem(context)
        : 'كمّل الحاجات الناقصة الأول';
    if (problem != null) {
      AppToast.show(context, problem, tone: BannerTone.warning);
      return;
    }
    context.read<SubmitApplicationCubit>().submit();
  }

  @override
  Widget build(BuildContext context) {
    final application = view.application;
    final vehicle = application.vehicle;
    final missing = view.missing;
    final isRejected = application.isRejected;

    Widget detail(ApplicationItem item, String label, String? value) => _Row(
      label: label,
      value: value,
      isMissing: missing.contains(item),
      onTap: isRejected
          ? null
          : () => context.read<SignupCubit>().openFromReview(item.step),
    );

    return SignupStepLayout(
      view: view,
      title: missing.isEmpty ? 'كل حاجة جاهزة' : 'لسه فيه حاجات ناقصة',
      subtitle: missing.isEmpty
          ? 'بص على بياناتك قبل ما تبعتها للإدارة'
          : 'دوس على كل حاجة ناقصة عشان تكمّلها',
      nextTitle: 'ابعت للتفعيل',
      hasBack: false,
      onNext: () => _send(context),
      children: [
        SignupSection(
          title: 'بياناتك',
          children: [
            detail(ApplicationItem.name, 'الاسم', application.name),
            _Row(
              label: 'الموبايل',
              value: EgyptianPhone.toDisplay(application.phone),
            ),
            detail(ApplicationItem.vehicle, 'نوع التوصيل', vehicle?.label),
            if (vehicle?.needsPlate ?? false)
              detail(
                ApplicationItem.plateNumber,
                'رقم اللوحة',
                application.plateNumber,
              ),
          ],
        ),
        SignupSection(
          title: 'المستندات',
          children: [
            for (final document in application.neededDocuments)
              _Row(
                label: document.labelFor(vehicle),
                value: application.canEdit(document) ? 'اتصورت' : 'مقبولة',
                isMissing: missing.contains(ApplicationItem.of(document)),
                isDocument: true,
                onTap: application.canEdit(document)
                    ? () => context.read<SignupCubit>().openFromReview(
                        document.step,
                      )
                    : null,
              ),
          ],
        ),
        SignupSection.lines(
          title: 'بعد الإرسال',
          lines: const [
            'الإدارة بتراجع بياناتك ومستنداتك',
            'المراجعة بتاخد لحد 24 ساعة',
            'هيجيلك إشعار على الموبايل بالنتيجة',
            'لو في مستند ناقص، هنقولك ترفعه تاني',
          ],
        ),
        const AppBanner(
          title: 'مش هتستلم طلبات قبل التفعيل',
          message: 'أول ما الإدارة توافق، الطلبات هتظهر لك على طول',
        ),
      ],
    );
  }
}

/// It can be tapped when [onTap] is not null.
class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.value,
    this.isMissing = false,
    this.isDocument = false,
    this.onTap,
  });

  final String label;
  final String? value;
  final bool isMissing;
  final bool isDocument;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
        child: Row(
          spacing: AppSpacing.sm,
          children: [
            if (isDocument || isMissing)
              Icon(
                isMissing ? Icons.error_outline : Icons.check,
                size: AppSizes.statusIcon,
                color: isMissing ? colors.danger : colors.primary,
              ),
            Expanded(child: Text(label, style: context.text.caption)),
            Expanded(
              child: Text(
                isMissing ? 'ناقص' : value ?? '',
                textAlign: TextAlign.end,
                style: context.text.captionBold.copyWith(
                  color: isMissing ? colors.danger : null,
                ),
              ),
            ),
            if (onTap != null)
              Icon(
                Icons.chevron_right,
                size: AppSizes.statusIcon,
                color: colors.inkTertiary,
              ),
          ],
        ),
      ),
    );
  }
}
