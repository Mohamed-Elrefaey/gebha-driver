import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/theme/app_palette.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/app_bottom_sheet.dart';
import 'package:gebha_driver/core/widgets/app_icon.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/core/widgets/skeleton.dart';
import 'package:gebha_driver/features/account/presentation/view_model/profile_photo_cubit.dart';
import 'package:gebha_driver/features/orders/presentation/view_model/saved_photo_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// The driver's photo, or the first letter of their name.
class ProfilePhoto extends StatelessWidget {
  const ProfilePhoto({
    super.key,
    required this.path,
    required this.name,
    this.isSaving = false,
  });

  /// In Storage. Null when they have none.
  final String? path;
  final String name;
  final bool isSaving;

  @override
  Widget build(BuildContext context) {
    final initial = _Initial(name);
    return SizedBox.square(
      dimension: AppSizes.profilePhoto,
      child: ClipOval(
        child: Stack(
          fit: StackFit.expand,
          children: [
            switch (path) {
              final path? => _SavedPhoto(
                key: ValueKey(path),
                path: path,
                fallback: initial,
              ),
              null => initial,
            },
            if (isSaving) const _Saving(),
          ],
        ),
      ),
    );
  }
}

/// The photo, with the buttons that change it and take it away.
class ProfilePhotoEditor extends StatelessWidget {
  const ProfilePhotoEditor({super.key, required this.path, required this.name});

  final String? path;
  final String name;

  Future<void> _change(BuildContext context) async {
    final cubit = context.read<ProfilePhotoCubit>();
    final fromGallery = await AppBottomSheet.show<bool>(
      context,
      title: context.l10n.yourPhoto,
      builder: (context) => Column(
        spacing: AppSpacing.md,
        children: [
          CustomButton(
            title: context.l10n.profilePhotoCamera,
            onTap: () => Navigator.pop(context, false),
          ),
          CustomButton(
            title: context.l10n.profilePhotoGallery,
            kind: ButtonKind.secondary,
            onTap: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );
    if (fromGallery == null || cubit.isClosed) return;
    await cubit.change(fromGallery: fromGallery);
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<ProfilePhotoCubit, BaseState<void>?>(
        listener: (context, state) {
          if (state case ErrorState(:final error)) {
            AppToast.show(context, error, tone: BannerTone.danger);
          }
        },
        builder: (context, state) {
          final isSaving = state is LoadingState;
          return Column(
            children: [
              ProfilePhoto(path: path, name: name, isSaving: isSaving),
              Wrap(
                alignment: WrapAlignment.center,
                children: [
                  CustomButton(
                    title: path == null
                        ? context.l10n.addProfilePhoto
                        : context.l10n.changeProfilePhoto,
                    kind: ButtonKind.ghost,
                    width: null,
                    onTap: isSaving ? null : () => _change(context),
                  ),
                  if (path != null)
                    CustomButton(
                      title: context.l10n.removeProfilePhoto,
                      kind: ButtonKind.ghost,
                      width: null,
                      onTap: isSaving
                          ? null
                          : context.read<ProfilePhotoCubit>().remove,
                    ),
                ],
              ),
            ],
          );
        },
      );
}

class _Saving extends StatelessWidget {
  const _Saving();

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.colors.surface.withValues(alpha: 0.7),
    child: Center(
      child: CircularProgressIndicator(
        semanticsLabel: context.l10n.savingPhoto,
      ),
    ),
  );
}

class _Initial extends StatelessWidget {
  const _Initial(this.name);

  final String name;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.primaryDark;
    final initial = name.trim().characters.firstOrNull;
    return ColoredBox(
      color: context.colors.primarySoft,
      child: Center(
        child: initial == null
            ? AppIcon(AppIcons.user, color: color)
            // The name is written below.
            : ExcludeSemantics(
                child: Text(
                  initial.toUpperCase(),
                  textScaler: TextScaler.noScaling,
                  style: context.text.title.copyWith(color: color),
                ),
              ),
      ),
    );
  }
}

class _SavedPhoto extends StatelessWidget {
  const _SavedPhoto({super.key, required this.path, required this.fallback});

  final String path;

  /// The rest of the account works without the photo.
  final Widget fallback;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => serviceLocator<SavedPhotoCubit>()..load(path),
    child: BlocBuilder<SavedPhotoCubit, BaseState<Uint8List>?>(
      builder: (context, state) => switch (state) {
        null || LoadingState() => const Skeleton(
          child: SkeletonBox(height: AppSizes.profilePhoto),
        ),
        ErrorState() => fallback,
        SuccessState(:final data) => Image.memory(
          data,
          semanticLabel: context.l10n.yourPhoto,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => fallback,
        ),
      },
    ),
  );
}
