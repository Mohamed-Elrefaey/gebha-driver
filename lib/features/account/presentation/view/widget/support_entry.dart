import 'package:flutter/services.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/app_bottom_sheet.dart';
import 'package:gebha_driver/core/widgets/app_card.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the chat with the support.
class SupportChatEntry extends StatelessWidget {
  const SupportChatEntry({super.key});

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: () => Navigator.pushNamed(context, AppRoutes.supportChat),
    child: Row(
      children: [
        Expanded(
          child: Text(context.l10n.talkToSupport, style: context.text.bodyBold),
        ),
        Icon(Icons.support_agent, color: context.colors.primaryDark),
      ],
    ),
  );
}

/// Opens the other ways to reach the support.
class SupportEntry extends StatelessWidget {
  const SupportEntry({super.key});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: () => AppBottomSheet.show<void>(
        context,
        title: context.l10n.supportContacts,
        builder: (_) => const SupportContacts(),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              context.l10n.supportContacts,
              style: context.text.bodyBold,
            ),
          ),
          Icon(Icons.contact_phone_outlined, color: context.colors.primaryDark),
        ],
      ),
    );
  }
}

/// The support contacts, copied with a tap. The website lists them all. The phone
/// and email are given with `--dart-define` at build time, because this repo is
/// public, and each one is hidden without it.
class SupportContacts extends StatelessWidget {
  const SupportContacts({
    super.key,
    this.phone = const String.fromEnvironment('SUPPORT_PHONE'),
    this.email = const String.fromEnvironment('SUPPORT_EMAIL'),
  });

  static const website = 'https://gebha-14.web.app';

  final String phone;
  final String email;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        Text(l10n.supportHint, style: context.text.caption),
        if (phone.isNotEmpty) _Contact(label: l10n.supportPhone, value: phone),
        if (email.isNotEmpty) _Contact(label: l10n.supportEmail, value: email),
        _Contact(label: l10n.supportWebsite, value: website),
      ],
    );
  }
}

class _Contact extends StatelessWidget {
  const _Contact({required this.label, required this.value});

  final String label;
  final String value;

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) return;
    AppToast.show(context, context.l10n.copied, tone: BannerTone.success);
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: () => _copy(context),
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: context.text.caption),
                Text(
                  value,
                  textDirection: TextDirection.ltr,
                  style: context.text.bodyBold,
                ),
              ],
            ),
          ),
          Icon(Icons.copy, color: context.colors.primaryDark),
        ],
      ),
    );
  }
}
