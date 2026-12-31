import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/features/account/domain/use_case/remove_profile_photo_use_case.dart';
import 'package:gebha_driver/features/account/domain/use_case/set_profile_photo_use_case.dart';
import 'package:gebha_driver/features/account/domain/use_case/take_profile_photo_use_case.dart';
import 'package:injectable/injectable.dart';

/// Changes the driver's photo. The new one arrives with the profile's stream.
/// The state is null until the first change.
@injectable
class ProfilePhotoCubit extends Cubit<BaseState<void>?> {
  ProfilePhotoCubit(this._takePhoto, this._setPhoto, this._removePhoto)
    : super(null);

  final TakeProfilePhotoUseCase _takePhoto;
  final SetProfilePhotoUseCase _setPhoto;
  final RemoveProfilePhotoUseCase _removePhoto;

  Future<void> change({required bool fromGallery}) async {
    if (state is LoadingState) return;
    final photo = await _takePhoto(fromGallery: fromGallery);
    if (isClosed) return;
    switch (photo) {
      case Success(data: final file?):
        await _run(() => _setPhoto(file));
      // The driver went back.
      case Success():
        break;
      case AppError(:final messageError):
        emit(ErrorState(messageError));
    }
  }

  Future<void> remove() => _run(_removePhoto.call);

  Future<void> _run(Future<ResultApi<void>> Function() action) async {
    if (state is LoadingState) return;
    emit(const LoadingState());
    final result = await action();
    if (isClosed) return;
    emit(switch (result) {
      Success() => const SuccessState(null),
      AppError(:final messageError) => ErrorState(messageError),
    });
  }
}
