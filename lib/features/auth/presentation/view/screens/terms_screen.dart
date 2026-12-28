import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/core/widgets/screen_header.dart';
import 'package:material_ui/material_ui.dart';

typedef _Clause = ({String title, String body});

/// Pops with true when the user accepts.
class TermsScreen extends StatefulWidget {
  const TermsScreen({super.key, this.readOnly = false});

  /// Hides the accept button, for a user who has accepted already.
  final bool readOnly;

  @override
  State<TermsScreen> createState() => _TermsScreenState();
}

class _TermsScreenState extends State<TermsScreen> {
  static const _Clause _userData = (
    title: 'بياناتك',
    body:
        'بنحفظ الاسم والموبايل والعناوين وتفاصيل الطلبات. '
        'تقدر تطلب حذف حسابك من الإعدادات.',
  );

  static const List<_Clause> _terms = [
    (
      title: 'السعر قبل التأكيد',
      body:
          'السعر النهائي بيظهر قبل ما تأكد، وبيتحسب بمسافة الطريق كله، '
          'بدون رسوم انتظار.',
    ),
    (
      title: 'الدفع',
      body:
          'كاش للسواق عند التسليم. خدمة «اقضي لي خدمة» بتتدفع كاش لما '
          'الخدمة تخلص.',
    ),
    (
      title: 'الإلغاء',
      body:
          'مجاني قبل قبول السواق. بعد القبول مجاني دقيقتين، وبعدها رسم '
          'بقيمة الحد الأدنى.',
    ),
    (
      title: 'كود التسليم',
      body: 'الكود بيظهر عندك أنت بس، وبتسلّمه للسواق بعد ما يوصّل الطلب.',
    ),
    _userData,
  ];

  bool _showPrivacy = false;

  @override
  Widget build(BuildContext context) {
    final clauses = _showPrivacy ? const [_userData] : _terms;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(title: 'الشروط والخصوصية'),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.sm,
                AppSpacing.xl,
                0,
              ),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.xs),
                decoration: BoxDecoration(
                  color: context.colors.muted,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                child: Row(
                  children: [
                    _Tab(
                      label: 'الشروط',
                      isSelected: !_showPrivacy,
                      onTap: () => setState(() => _showPrivacy = false),
                    ),
                    _Tab(
                      label: 'الخصوصية',
                      isSelected: _showPrivacy,
                      onTap: () => setState(() => _showPrivacy = true),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xl,
                  vertical: AppSpacing.md,
                ),
                itemCount: clauses.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.md),
                itemBuilder: (_, index) => _ClauseCard(clauses[index]),
              ),
            ),
            if (!widget.readOnly)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.sm,
                  AppSpacing.xl,
                  AppSpacing.lg,
                ),
                child: CustomButton(
                  title: 'موافق وكمّل',
                  onTap: () => Navigator.pop(context, true),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.md);
    return Expanded(
      child: Semantics(
        selected: isSelected,
        button: true,
        child: Material(
          color: isSelected ? context.colors.surface : Colors.transparent,
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(
                minHeight: AppSizes.touchTarget,
              ),
              alignment: Alignment.center,
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: isSelected ? context.text.bodyBold : context.text.body,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ClauseCard extends StatelessWidget {
  const _ClauseCard(this.clause);

  final _Clause clause;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.xs,
          children: [
            Text(clause.title, style: context.text.bodyBold),
            Text(clause.body, style: context.text.caption),
          ],
        ),
      ),
    );
  }
}
