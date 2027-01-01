import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/saved_photo.dart';
import 'package:material_ui/material_ui.dart';

class ChatBubble extends StatelessWidget {
  const ChatBubble({
    super.key,
    required this.text,
    required this.isMine,
    required this.footer,
    this.photo,
    this.otherSide,
  });

  final String text;
  final bool isMine;

  /// Who wrote a message that is not mine. The customer when null.
  final String? otherSide;

  /// Its path in Storage. Shown above the text, which may then be empty.
  final String? photo;

  /// The time, or what happens to a message that was not sent yet.
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Align(
      alignment: isMine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: FractionallySizedBox(
        widthFactor: 0.8,
        alignment: isMine
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: Align(
          alignment: isMine
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.card,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: isMine ? colors.primarySoft : colors.surface,
              border: Border.all(
                color: isMine ? colors.primarySoft : colors.line,
              ),
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.xxs,
              children: [
                Semantics(
                  label: isMine
                      ? context.l10n.you
                      : otherSide ?? context.l10n.customer,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.xs,
                    children: [
                      if (photo case final path?)
                        SavedPhoto(title: context.l10n.chatPhoto, path: path),
                      if (text.isNotEmpty) Text(text, style: context.text.body),
                    ],
                  ),
                ),
                footer,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
