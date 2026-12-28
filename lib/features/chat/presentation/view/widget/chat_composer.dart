import 'package:flutter/services.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:material_ui/material_ui.dart';

const int _maxLength = 500;
const String _codeQuestion = 'وصلك الكود؟';

class ChatComposer extends StatefulWidget {
  const ChatComposer({super.key, required this.onSend});

  final ValueChanged<String> onSend;

  @override
  State<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends State<ChatComposer> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _send() {
    widget.onSend(_text.text.trim());
    _text.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ActionChip(
              label: const Text(_codeQuestion),
              onPressed: () => widget.onSend(_codeQuestion),
            ),
          ),
          _field(context),
          Text(
            'ممنوع تشارك رقم العميل مع حد',
            style: context.text.micro,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _field(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    spacing: AppSpacing.sm,
    children: [
      Expanded(
        child: TextField(
          controller: _text,
          style: context.text.body,
          minLines: 1,
          maxLines: 4,
          keyboardType: TextInputType.multiline,
          inputFormatters: [LengthLimitingTextInputFormatter(_maxLength)],
          decoration: const InputDecoration(hintText: 'اكتب رسالتك'),
        ),
      ),
      ValueListenableBuilder(
        valueListenable: _text,
        builder: (context, value, _) => IconButton.filled(
          tooltip: 'ابعت',
          style: IconButton.styleFrom(
            backgroundColor: context.colors.primary,
            foregroundColor: context.colors.onPrimary,
            disabledBackgroundColor: context.colors.muted,
            disabledForegroundColor: context.colors.inkTertiary,
            minimumSize: const Size.square(AppSizes.control),
          ),
          onPressed: value.text.trim().isEmpty ? null : _send,
          // Mirrored in RTL.
          icon: const Icon(Icons.send),
        ),
      ),
    ],
  );
}
