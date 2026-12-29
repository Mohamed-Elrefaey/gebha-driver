import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/features/errands/domain/use_case/finish_errand_use_case.dart';
import 'package:gebha_driver/features/errands/domain/use_case/take_lost_photo_use_case.dart';
import 'package:gebha_driver/features/errands/domain/use_case/take_proof_photo_use_case.dart';
import 'package:gebha_driver/features/errands/domain/use_case/upload_proof_use_case.dart';
import 'package:injectable/injectable.dart';

/// The proof photo on its way to the server.
class ProofDraft {
  const ProofDraft({
    required this.photo,
    this.uploaded,
    this.progress,
    this.isFinishing = false,
    this.isDone = false,
    this.error,
  });

  /// The path on the device.
  final String photo;

  /// The path in Storage, once it is there.
  final String? uploaded;

  /// From 0 to 1 while uploading.
  final double? progress;
  final bool isFinishing;
  final bool isDone;

  /// Why the last try failed. The photo stays.
  final String? error;

  bool get isBusy => progress != null || isFinishing || isDone;
}

/// The state is null until there is a photo, and an [ErrorState] when the
/// camera fails before the first one.
@injectable
class ProofCubit extends Cubit<BaseState<ProofDraft>?> {
  ProofCubit(
    this._takePhoto,
    this._takeLostPhoto,
    this._uploadProof,
    this._finishErrand,
  ) : super(null);

  final TakeProofPhotoUseCase _takePhoto;
  final TakeLostPhotoUseCase _takeLostPhoto;
  final UploadProofUseCase _uploadProof;
  final FinishErrandUseCase _finishErrand;

  ProofDraft? get _draft => switch (state) {
    SuccessState(:final data) => data,
    _ => null,
  };

  Future<void> restoreLost() => _take(_takeLostPhoto.call);

  /// Takes the first photo, or another one in its place.
  Future<void> takePhoto() => _take(_takePhoto.call);

  Future<void> _take(Future<ResultApi<String?>> Function() take) async {
    if (_draft?.isBusy ?? false) return;
    final result = await take();
    if (isClosed || (_draft?.isBusy ?? false)) return;
    switch (result) {
      case Success(data: final photo?):
        emit(SuccessState(ProofDraft(photo: photo)));
      // The driver went back, so the old photo stays.
      case Success():
        break;
      case AppError(:final messageError):
        final old = _draft;
        emit(
          old == null
              ? ErrorState(messageError)
              : SuccessState(
                  ProofDraft(
                    photo: old.photo,
                    uploaded: old.uploaded,
                    error: messageError,
                  ),
                ),
        );
    }
  }

  /// Uploads the photo if it is not there yet, then finishes the errand. A
  /// retry carries on from where the last try stopped.
  Future<void> send(String errandId, {String? note}) async {
    final draft = _draft;
    if (draft == null || draft.isBusy) return;
    final photo = draft.photo;
    var uploaded = draft.uploaded;
    if (uploaded == null) {
      emit(SuccessState(ProofDraft(photo: photo, progress: 0)));
      final result = await _uploadProof(
        errandId,
        photo,
        onProgress: (progress) {
          if (isClosed || _draft?.progress == null) return;
          emit(SuccessState(ProofDraft(photo: photo, progress: progress)));
        },
      );
      if (isClosed) return;
      switch (result) {
        case Success(:final data):
          uploaded = data;
        case AppError(:final messageError):
          emit(SuccessState(ProofDraft(photo: photo, error: messageError)));
          return;
      }
    }
    emit(
      SuccessState(
        ProofDraft(photo: photo, uploaded: uploaded, isFinishing: true),
      ),
    );
    final result = await _finishErrand(errandId, photo: uploaded, note: note);
    if (isClosed) return;
    emit(
      SuccessState(switch (result) {
        Success(data: true) => ProofDraft(
          photo: photo,
          uploaded: uploaded,
          isDone: true,
        ),
        Success() => ProofDraft(
          photo: photo,
          error: texts.errorProofNotReceived,
        ),
        AppError(:final messageError) => ProofDraft(
          photo: photo,
          uploaded: uploaded,
          error: messageError,
        ),
      }),
    );
  }
}
