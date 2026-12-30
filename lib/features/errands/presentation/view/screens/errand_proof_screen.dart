import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/core/widgets/inline_error.dart';
import 'package:gebha_driver/core/widgets/screen_header.dart';
import 'package:gebha_driver/core/widgets/text_form_field_widget.dart';
import 'package:gebha_driver/features/errands/presentation/view_model/proof_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// Finishing an errand: a photo that proves it, and an optional note.
class ErrandProofScreen extends StatefulWidget {
  const ErrandProofScreen({super.key, required this.errandId});

  final String errandId;

  @override
  State<ErrandProofScreen> createState() => _ErrandProofScreenState();
}

class _ErrandProofScreenState extends State<ErrandProofScreen> {
  final _note = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<ProofCubit>().restoreLost();
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _send() {
    final note = _note.text.trim();
    context.read<ProofCubit>().send(
      widget.errandId,
      note: note.isEmpty ? null : note,
    );
  }

  void _onChange(BuildContext context, BaseState<ProofDraft>? state) {
    if (state case SuccessState(data: ProofDraft(isDone: true))) {
      AppToast.show(
        context,
        context.l10n.errandFinishedToast,
        tone: BannerTone.success,
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProofCubit>();
    return BlocConsumer<ProofCubit, BaseState<ProofDraft>?>(
      listener: _onChange,
      builder: (context, state) {
        final draft = switch (state) {
          SuccessState(:final data) => data,
          _ => null,
        };
        final isBusy = draft?.isBusy ?? false;
        // Leaving now would drop the step after the upload.
        return PopScope(
          canPop: !isBusy,
          child: Scaffold(
            body: SafeArea(
              child: Column(
                children: [
                  ScreenHeader(title: context.l10n.errandProofTitle),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: AppSpacing.card,
                        children: [
                          Text(
                            context.l10n.errandProofIntro,
                            style: context.text.body,
                          ),
                          if (draft == null)
                            CustomButton(
                              title: context.l10n.errandProofTake,
                              kind: ButtonKind.secondary,
                              onTap: cubit.takePhoto,
                            )
                          else ...[
                            _Preview(path: draft.photo),
                            CustomButton(
                              title: context.l10n.replacePhoto,
                              kind: ButtonKind.secondary,
                              onTap: isBusy ? null : cubit.takePhoto,
                            ),
                          ],
                          if (state case ErrorState(:final error))
                            InlineError(message: error),
                          TextFormFieldWidget(
                            controller: _note,
                            title: context.l10n.noteToCustomer,
                            hintText: context.l10n.errandProofNoteHint,
                            maxLines: 3,
                            enabled: !isBusy,
                            inputFormatters: [
                              LengthLimitingTextInputFormatter(500),
                            ],
                            myValidator: (_) => null,
                          ),
                          if (draft?.progress case final progress?) ...[
                            LinearProgressIndicator(value: progress),
                            Text(
                              context.l10n.uploadingPhotoPercent(
                                (progress * 100).round(),
                              ),
                              style: context.text.caption,
                            ),
                          ],
                          if (draft?.error case final error?)
                            InlineError(message: error),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: CustomButton(
                      title: draft?.error == null
                          ? context.l10n.errandProofSend
                          : context.l10n.tryAgain,
                      isLoading: isBusy,
                      onTap: draft == null ? null : _send,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Image.file(
        File(path),
        height: 220,
        // Small enough for the preview, so memory is not wasted.
        cacheHeight: 540,
        fit: BoxFit.cover,
        semanticLabel: context.l10n.errandProofPhoto,
        errorBuilder: (context, _, _) => Container(
          height: 220,
          alignment: Alignment.center,
          color: context.colors.muted,
          child: Text(
            context.l10n.photoPreviewFailed,
            style: context.text.caption,
          ),
        ),
      ),
    );
  }
}
