import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/features/signup/domain/entities/driver_application.dart';
import 'package:gebha_driver/features/signup/domain/entities/signup_view.dart';
import 'package:gebha_driver/features/signup/presentation/view/widget/photo_card.dart';
import 'package:gebha_driver/features/signup/presentation/view/widget/signup_section.dart';
import 'package:gebha_driver/features/signup/presentation/view/widget/signup_step_layout.dart';
import 'package:gebha_driver/features/signup/presentation/view_model/signup_cubit.dart';
import 'package:gebha_driver/features/signup/presentation/view_model/signup_photos_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// One photo of the ID card or of the driver.
class PhotoStep extends StatelessWidget {
  const PhotoStep({super.key, required this.view, required this.document});

  final SignupView view;
  final DriverDocument document;

  void _next(BuildContext context) {
    final photos = context.read<SignupPhotosCubit>().photos;
    if (photoProblem(view, photos, document) case final problem?) {
      AppToast.show(context, problem, tone: BannerTone.warning);
      return;
    }
    context.read<SignupCubit>().next();
  }

  @override
  Widget build(BuildContext context) {
    final isSelfie = document == DriverDocument.selfie;
    final (title, subtitle) = switch (document) {
      DriverDocument.selfie => (
        'صوّر نفسك دلوقتي',
        'عشان نتأكد إن اللي بيسجّل هو صاحب البطاقة',
      ),
      DriverDocument.idBack => (
        'صوّر ضهر البطاقة',
        'نفس الشروط، من غير ما تغطي حاجة',
      ),
      _ => ('صوّر وش البطاقة', 'خليها واضحة ومفيش لمعة عليها'),
    };
    final rules = switch (document) {
      DriverDocument.selfie => SignupSection.lines(
        title: 'قواعد الصورة',
        lines: const [
          'وشك كله يبان، في مكان منوّر',
          'مفيش فلاتر ولا صور قديمة',
          'الصورة بتتراجع مع البطاقة',
        ],
      ),
      DriverDocument.idBack => SignupSection.lines(
        title: 'خد بالك',
        lines: const [
          'البطاقة لازم تكون سارية مش منتهية',
          'مش بنقبل صورة شاشة أو نسخة مصوّرة',
          'بياناتك بتتشفّر ومحدش بيشوفها غير المراجعة',
        ],
      ),
      _ => SignupSection.lines(
        title: 'إزاي تصوّرها صح',
        lines: const [
          'حطها على سطح مستوي وإضاءة كويسة',
          'ممنوع قص الأطراف أو تغطية رقم البطاقة',
          'لو مش واضحة، هنطلب منك تعيدها',
        ],
      ),
    };
    final card = PhotoCard(view: view, document: document);
    return SignupStepLayout(
      view: view,
      title: title,
      subtitle: subtitle,
      onNext: () => _next(context),
      // The rules of the selfie are read before the camera opens.
      children: isSelfie ? [rules, card] : [card, rules],
    );
  }
}
