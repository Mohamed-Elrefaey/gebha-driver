import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/utils/egyptian_phone.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/text_form_field_widget.dart';
import 'package:gebha_driver/features/signup/domain/entities/signup_view.dart';
import 'package:gebha_driver/features/signup/presentation/view/widget/signup_section.dart';
import 'package:gebha_driver/features/signup/presentation/view/widget/signup_step_layout.dart';
import 'package:gebha_driver/features/signup/presentation/view_model/save_draft_cubit.dart';
import 'package:material_ui/material_ui.dart';

class DetailsStep extends StatefulWidget {
  const DetailsStep({super.key, required this.view});

  final SignupView view;

  @override
  State<DetailsStep> createState() => _DetailsStepState();
}

class _DetailsStepState extends State<DetailsStep> {
  static const int _maxLength = 100;

  /// The same letters as the server takes.
  static final RegExp _letters = RegExp(r"^[\p{L}\p{M}.' -]+$", unicode: true);

  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(
    text: widget.view.application.name ?? widget.view.application.accountName,
  );
  late final _phone = TextEditingController(
    text: EgyptianPhone.toDisplay(widget.view.application.phone),
  );

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  static String _clean(String? typed) =>
      (typed ?? '').trim().replaceAll(RegExp(r'\s+'), ' ');

  String? _validate(String? typed) {
    final name = _clean(typed);
    if (name.isEmpty) return context.l10n.idNameRequired;
    if (!name.contains(' ')) return context.l10n.idNameNotFull;
    if (!_letters.hasMatch(name)) return context.l10n.idNameLettersOnly;
    if (name.length > _maxLength) return context.l10n.idNameTooLong;
    return null;
  }

  void _next() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<SaveDraftCubit>().saveName(_clean(_name.text));
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: SignupStepLayout(
        view: widget.view,
        onNext: _next,
        children: [
          TextFormFieldWidget(
            controller: _name,
            title: context.l10n.idName,
            hintText: context.l10n.idNameHint,
            keyboardType: TextInputType.name,
            myValidator: _validate,
          ),
          TextFormFieldWidget(
            controller: _phone,
            title: context.l10n.phoneNumber,
            hintText: '',
            keyboardType: TextInputType.phone,
            enabled: false,
            myValidator: (_) => null,
          ),
          if (!widget.view.application.isRejected) ...[
            AppBanner(
              title: context.l10n.signupDocumentsTitle,
              message: context.l10n.signupDocumentsMessage,
            ),
            SignupSection.lines(
              title: context.l10n.signupNeedsTitle,
              lines: [
                context.l10n.signupNeedsId,
                context.l10n.signupNeedsSelfie,
                context.l10n.signupNeedsTime,
              ],
            ),
          ],
        ],
      ),
    );
  }
}
