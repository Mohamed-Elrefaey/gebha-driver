import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/core/widgets/screen_header.dart';
import 'package:gebha_driver/core/widgets/tab_status.dart';
import 'package:gebha_driver/features/chat/domain/entities/chat_view.dart';
import 'package:gebha_driver/features/chat/presentation/view/widget/chat_composer.dart';
import 'package:gebha_driver/features/chat/presentation/view/widget/chat_messages.dart';
import 'package:gebha_driver/features/chat/presentation/view/widget/chat_skeleton.dart';
import 'package:gebha_driver/features/chat/presentation/view/widget/read_only_note.dart';
import 'package:gebha_driver/features/support/presentation/view_model/support_chat_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// The driver's chat with the team, about anything.
class SupportChatScreen extends StatefulWidget {
  const SupportChatScreen({super.key});

  @override
  State<SupportChatScreen> createState() => _SupportChatScreenState();
}

class _SupportChatScreenState extends State<SupportChatScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _markRead);
    context.read<SupportChatCubit>().load();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  /// Not while the app is in the background, where nobody reads.
  void _markRead() {
    final app = WidgetsBinding.instance.lifecycleState;
    if (app == null || app == AppLifecycleState.resumed) {
      context.read<SupportChatCubit>().markRead();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ScreenHeader(title: context.l10n.support),
          Expanded(
            child: BlocConsumer<SupportChatCubit, BaseState<ChatView>?>(
              listener: (_, state) {
                if (state is SuccessState<ChatView>) _markRead();
              },
              builder: (context, state) => switch (state) {
                null || LoadingState() => const ChatSkeleton(),
                ErrorState(:final error) => SingleChildScrollView(
                  child: TabError(
                    message: error,
                    onRetry: context.read<SupportChatCubit>().load,
                  ),
                ),
                SuccessState(:final data) => _chat(context, data),
              },
            ),
          ),
        ],
      ),
    ),
  );

  Widget _chat(BuildContext context, ChatView chat) {
    final cubit = context.read<SupportChatCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ChatMessages(
            chat: chat,
            otherSide: context.l10n.gebhaTeam,
            emptyTitle: context.l10n.supportEmptyTitle,
            emptyMessage: context.l10n.supportEmptyMessage,
            onRetry: cubit.retry,
          ),
        ),
        if (chat.isOpen)
          ChatComposer(onSend: cubit.send, isForCustomer: false)
        else ...[
          ReadOnlyNote(context.l10n.supportClosedNote),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: CustomButton(
              title: context.l10n.newSupportChat,
              onTap: cubit.startNew,
            ),
          ),
        ],
      ],
    );
  }
}
