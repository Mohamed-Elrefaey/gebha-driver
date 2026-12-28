import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/app_icon.dart';
import 'package:gebha_driver/core/widgets/empty_state.dart';
import 'package:gebha_driver/core/widgets/inline_error.dart';
import 'package:material_ui/material_ui.dart';

import 'package:gebha_driver/features/chat/domain/entities/chat_message.dart';
import 'package:gebha_driver/features/chat/domain/entities/chat_view.dart';
import 'package:gebha_driver/features/chat/domain/repo/chat_data_source_interface.dart';
import 'package:gebha_driver/features/chat/presentation/view/widget/chat_bubble.dart';

/// Opens at the newest message, which is at the bottom.
class ChatMessages extends StatelessWidget {
  const ChatMessages({super.key, required this.chat, required this.onRetry});

  final ChatView chat;
  final ValueChanged<UnsentMessage> onRetry;

  @override
  Widget build(BuildContext context) {
    final ChatView(:messages, :unsent, :isOpen) = chat;
    if (messages.isEmpty && unsent.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          child: EmptyState(
            icon: AppIcons.user,
            title: 'مفيش رسايل لسه',
            message: isOpen
                ? 'اكتب للعميل أي حاجة تخص الطلب. أرقام الموبايل بتتخفي '
                      'علشان خصوصيتكم.'
                : null,
          ),
        ),
      );
    }
    final bubbles = [
      if (messages.length >= maxChatMessages)
        Text(
          'دي آخر $maxChatMessages رسالة',
          style: context.text.micro,
          textAlign: TextAlign.center,
        ),
      for (final message in messages) _sent(context, message),
      for (final message in unsent) _unsent(context, message),
    ];
    return ListView.separated(
      reverse: true,
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: bubbles.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (_, index) => bubbles[bubbles.length - 1 - index],
    );
  }

  Widget _sent(BuildContext context, ChatMessage message) => ChatBubble(
    key: ValueKey(message.id),
    text: message.text,
    photo: message.photo,
    isMine: message.isMine,
    footer: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.xs,
      children: [
        Flexible(
          child: Text(
            formatOrderTime(message.sentAt),
            style: context.text.micro,
          ),
        ),
        if (message.isMine)
          Icon(
            message.isRead ? Icons.done_all : Icons.done,
            size: AppSizes.statusIcon,
            semanticLabel: message.isRead ? 'اتقرت' : 'اتبعتت',
            color: message.isRead
                ? context.colors.primary
                : context.colors.inkTertiary,
          ),
      ],
    ),
  );

  Widget _unsent(BuildContext context, UnsentMessage message) => ChatBubble(
    key: ValueKey(message.id),
    text: message.text,
    isMine: true,
    footer: switch (message.error) {
      null => Text('بتتبعت...', style: context.text.micro),
      // The button is below the error, because a bubble is narrow.
      final error => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InlineError(message: error),
          if (chat.isOpen)
            TextButton(
              style: TextButton.styleFrom(
                minimumSize: const Size.square(AppSizes.touchTarget),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              ),
              onPressed: () => onRetry(message),
              child: const Text('جرّب تاني'),
            ),
        ],
      ),
    },
  );
}
