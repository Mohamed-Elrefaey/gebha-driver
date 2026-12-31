import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/utils/request_id.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_photo.dart';
import 'package:gebha_driver/features/wallet/domain/entities/wallet_request.dart';
import 'package:gebha_driver/features/wallet/domain/use_case/request_deposit_use_case.dart';
import 'package:gebha_driver/features/wallet/domain/use_case/take_deposit_photo_use_case.dart';
import 'package:gebha_driver/features/wallet/domain/use_case/take_lost_deposit_photo_use_case.dart';
import 'package:gebha_driver/features/wallet/domain/use_case/upload_deposit_photo_use_case.dart';
import 'package:injectable/injectable.dart';

/// The proof of a payment on its way to the managers. The state is null while
/// there is no photo, and an error is why there is still none.
@injectable
class DepositCubit extends Cubit<BaseState<OrderPhoto>?> {
  DepositCubit(
    this._takePhoto,
    this._takeLostPhoto,
    this._uploadPhoto,
    this._requestDeposit,
  ) : super(null);

  final TakeDepositPhotoUseCase _takePhoto;
  final TakeLostDepositPhotoUseCase _takeLostPhoto;
  final UploadDepositPhotoUseCase _uploadPhoto;
  final RequestDepositUseCase _requestDeposit;

  /// Kept until the request is saved. The answer to a try may be lost, and then
  /// the server knows the next one by it, whatever the driver changed.
  String _requestId = newRequestId();
  bool _isTaking = false;

  OrderPhoto? get _photo => switch (state) {
    SuccessState(:final data) => data,
    _ => null,
  };

  bool get _isBusy => _isTaking || (_photo?.isSending ?? false);

  Future<void> restoreLost() => _take(_takeLostPhoto.call);

  /// Takes a photo, or another one in place of the last.
  Future<void> take({required bool fromGallery}) =>
      _take(() => _takePhoto(fromGallery: fromGallery));

  Future<void> _take(Future<ResultApi<String?>> Function() take) async {
    if (_isBusy) return;
    _isTaking = true;
    final result = await take();
    _isTaking = false;
    if (isClosed) return;
    switch (result) {
      case Success(data: final file?):
        emit(SuccessState(OrderPhoto(file: file)));
      // The driver went back, so the last photo stays.
      case Success():
        break;
      case AppError(:final messageError):
        emit(switch (_photo) {
          final photo? => SuccessState(
            OrderPhoto(
              file: photo.file,
              uploaded: photo.uploaded,
              error: messageError,
            ),
          ),
          null => ErrorState(messageError),
        });
    }
  }

  /// Uploads the photo if it is not there yet, then sends the request. A retry
  /// goes on from where the last try stopped.
  Future<void> send({required int amount, required String note}) async {
    final photo = _photo;
    if (photo == null || photo.isSent || _isBusy) return;
    final file = photo.file;
    final path = photo.uploaded ?? await _upload(file);
    if (path == null || isClosed) return;
    emit(SuccessState(OrderPhoto(file: file, uploaded: path, isSending: true)));
    final result = await _requestDeposit(
      DepositForm(id: _requestId, amount: amount, note: note, photo: path),
    );
    if (isClosed) return;
    switch (result) {
      case Success(data: DepositAnswer.saved):
        _requestId = newRequestId();
        emit(
          SuccessState(OrderPhoto(file: file, uploaded: path, isSent: true)),
        );
      case Success(data: DepositAnswer.photoRefused):
        emit(ErrorState(texts.errorDepositPhotoUsed));
      case Success(data: DepositAnswer.savedBefore):
        // What the driver sends after reading this is another payment.
        _requestId = newRequestId();
        emit(ErrorState(texts.errorDepositSavedBefore));
      case AppError(:final messageError):
        emit(
          SuccessState(
            OrderPhoto(file: file, uploaded: path, error: messageError),
          ),
        );
    }
  }

  /// Empties the form for another payment.
  void startAgain() {
    if (!_isBusy) emit(null);
  }

  Future<String?> _upload(String file) async {
    emit(SuccessState(OrderPhoto(file: file, progress: 0, isSending: true)));
    var isDone = false;
    final result = await _uploadPhoto(
      file,
      onProgress: (progress) {
        if (isClosed || isDone) return;
        emit(
          SuccessState(
            OrderPhoto(file: file, progress: progress, isSending: true),
          ),
        );
      },
    );
    isDone = true;
    if (isClosed) return null;
    switch (result) {
      case Success(:final data):
        return data;
      case AppError(:final messageError):
        emit(SuccessState(OrderPhoto(file: file, error: messageError)));
        return null;
    }
  }
}
