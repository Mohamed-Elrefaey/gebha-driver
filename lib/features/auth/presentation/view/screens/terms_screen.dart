import 'package:gebha_driver/core/l10n/l10n.dart';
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
  static List<_Clause> _privacyOf(AppLocalizations l10n) => [
    (title: l10n.termsDataTitle, body: l10n.termsDataBody),
  ];

  static List<_Clause> _termsOf(AppLocalizations l10n) => [
    (title: l10n.termsPriceTitle, body: l10n.termsPriceBody),
    (title: l10n.termsPaymentTitle, body: l10n.termsPaymentBody),
    (title: l10n.termsCancellationTitle, body: l10n.termsCancellationBody),
    (title: l10n.termsCodeTitle, body: l10n.termsCodeBody),
    ..._privacyOf(l10n),
  ];

  bool _showPrivacy = false;

  @override
  Widget build(BuildContext context) {
    final clauses = _showPrivacy
        ? _privacyOf(context.l10n)
        : _termsOf(context.l10n);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(title: context.l10n.termsAndPrivacy),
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
                      label: context.l10n.terms,
                      isSelected: !_showPrivacy,
                      onTap: () => setState(() => _showPrivacy = false),
                    ),
                    _Tab(
                      label: context.l10n.privacy,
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
                  title: context.l10n.agreeAndContinue,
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
