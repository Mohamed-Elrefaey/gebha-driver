import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/core/widgets/screen_header.dart';
import 'package:gebha_driver/core/widgets/tab_status.dart';
import 'package:material_ui/material_ui.dart';

import 'package:gebha_driver/features/chat/domain/entities/chat_view.dart';
import 'package:gebha_driver/features/chat/presentation/view/widget/chat_composer.dart';
import 'package:gebha_driver/features/chat/presentation/view/widget/chat_messages.dart';
import 'package:gebha_driver/features/chat/presentation/view/widget/chat_skeleton.dart';
import 'package:gebha_driver/features/chat/presentation/view_model/chat_cubit.dart';

/// The driver's chat with the customer of one order.
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.orderId});

  final String orderId;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _markRead);
    _load();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _load() => context.read<ChatCubit>().load(widget.orderId);

  /// Messages can still arrive while the app is in the background, where
  /// nobody reads them.
  void _markRead() {
    final app = WidgetsBinding.instance.lifecycleState;
    if (app == null || app == AppLifecycleState.resumed) {
      context.read<ChatCubit>().markRead();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ScreenHeader(title: context.l10n.chatTitle),
            Expanded(
              child: BlocConsumer<ChatCubit, BaseState<ChatView>?>(
                listener: (_, state) {
                  if (state is SuccessState<ChatView>) _markRead();
                },
                builder: (context, state) => switch (state) {
                  null || LoadingState() => const ChatSkeleton(),
                  ErrorState(:final error) => SingleChildScrollView(
                    child: TabError(message: error, onRetry: _load),
                  ),
                  SuccessState(:final data) => _chat(context, data),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chat(BuildContext context, ChatView chat) {
    final cubit = context.read<ChatCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _OrderBar(chat: chat),
        const Divider(),
        Expanded(
          child: ChatMessages(chat: chat, onRetry: cubit.retry),
        ),
        if (chat.isOpen)
          ChatComposer(onSend: cubit.send)
        else
          _ReadOnlyNote(context.l10n.chatReadOnly),
      ],
    );
  }
}

/// Which order the chat is about.
class _OrderBar extends StatelessWidget {
  const _OrderBar({required this.chat});

  final ChatView chat;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        0,
        AppSpacing.xl,
        AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (chat.customerName case final name?)
            Text(
              name,
              style: context.text.bodyBold,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          Text(
            context.l10n.orderNumbered(ltr('#${chat.orderNumber}')),
            style: context.text.caption,
          ),
        ],
      ),
    );
  }
}

class _ReadOnlyNote extends StatelessWidget {
  const _ReadOnlyNote(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    color: context.colors.muted,
    padding: const EdgeInsets.all(AppSpacing.lg),
    child: Text(text, style: context.text.caption, textAlign: TextAlign.center),
  );
}
