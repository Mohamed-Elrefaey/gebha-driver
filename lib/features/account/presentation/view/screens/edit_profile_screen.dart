import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/utils/egyptian_phone.dart';
import 'package:gebha_driver/core/widgets/screen_header.dart';
import 'package:gebha_driver/core/widgets/tab_status.dart';
import 'package:gebha_driver/core/widgets/text_form_field_widget.dart';
import 'package:gebha_driver/features/account/domain/entities/driver_profile.dart';
import 'package:gebha_driver/features/account/presentation/view/widget/profile_photo.dart';
import 'package:gebha_driver/features/account/presentation/view/widget/profile_skeleton.dart';
import 'package:gebha_driver/features/account/presentation/view_model/account_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// The driver changes their photo here. The name and the number were reviewed
/// with their documents, so they only show.
class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          ScreenHeader(title: context.l10n.editProfile),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: BlocBuilder<AccountCubit, BaseState<DriverProfile>?>(
                builder: (context, state) => switch (state) {
                  null || LoadingState() => const Center(
                    child: ProfileSkeleton(),
                  ),
                  ErrorState(:final error) => TabError(
                    message: error,
                    onRetry: context.read<AccountCubit>().load,
                  ),
                  SuccessState(:final data) => _Form(data),
                },
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Form extends StatefulWidget {
  const _Form(this.profile);

  final DriverProfile profile;

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  late final _name = TextEditingController(text: widget.profile.name);
  late final _phone = TextEditingController(
    text: EgyptianPhone.toDisplay(widget.profile.phone),
  );

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    spacing: AppSpacing.xl,
    children: [
      ProfilePhotoEditor(
        path: widget.profile.photo,
        name: widget.profile.name,
      ),
      TextFormFieldWidget(
        controller: _name,
        title: context.l10n.name,
        hintText: '',
        enabled: false,
        myValidator: (_) => null,
      ),
      if (widget.profile.phone.isNotEmpty)
        TextFormFieldWidget(
          controller: _phone,
          title: context.l10n.phoneNumber,
          hintText: '',
          keyboardType: TextInputType.phone,
          enabled: false,
          myValidator: (_) => null,
        ),
      Text(context.l10n.reviewedDetailsNote, style: context.text.caption),
    ],
  );
}
