import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_photo.dart';
import 'package:gebha_driver/features/orders/domain/use_case/add_delivery_proof_use_case.dart';
import 'package:gebha_driver/features/orders/domain/use_case/take_lost_photo_use_case.dart';
import 'package:gebha_driver/features/orders/domain/use_case/take_photo_use_case.dart';
import 'package:gebha_driver/features/orders/domain/use_case/upload_order_photo_use_case.dart';
import 'package:injectable/injectable.dart';

/// The photo of one screen: the bill, or the proof of delivery. The state is
/// null while there is no photo, and an error means the camera failed.
@injectable
class OrderPhotoCubit extends Cubit<BaseState<OrderPhoto>?> {
  OrderPhotoCubit(
    this._takePhoto,
    this._takeLostPhoto,
    this._uploadPhoto,
    this._addProof,
  ) : super(null);

  final TakePhotoUseCase _takePhoto;
  final TakeLostPhotoUseCase _takeLostPhoto;
  final UploadOrderPhotoUseCase _uploadPhoto;
  final AddDeliveryProofUseCase _addProof;

  bool _isTaking = false;

  OrderPhoto? get _photo => switch (state) {
    SuccessState(:final data) => data,
    _ => null,
  };

  bool get _isBusy => _isTaking || (_photo?.isSending ?? false);

  /// The photo Android took while it had closed the app.
  Future<void> recover() => _take(_takeLostPhoto.call);

  /// Takes a photo, or another one in place of the last.
  Future<void> take() => _take(_takePhoto.call);

  Future<void> _take(Future<ResultApi<String?>> Function() camera) async {
    if (_isBusy) return;
    _isTaking = true;
    final result = await camera();
    _isTaking = false;
    if (isClosed) return;
    switch (result) {
      case Success(data: final file?):
        emit(SuccessState(OrderPhoto(file: file)));
      // The user went back, so the last photo stays.
      case Success():
        break;
      case AppError(:final messageError):
        // A photo that was taken before stays too.
        emit(switch (_photo) {
          final photo? => SuccessState(
            OrderPhoto(
              file: photo.file,
              uploaded: photo.uploaded,
              isSent: photo.isSent,
              error: messageError,
            ),
          ),
          null => ErrorState(messageError),
        });
    }
  }

  /// The photo's path in Storage, or null when it is not there. A photo that
  /// was uploaded is not uploaded again.
  Future<String?> upload(String orderId, OrderPhotoKind kind) async {
    final photo = _photo;
    if (photo == null || _isBusy) return null;
    if (photo.uploaded case final path?) return path;
    final path = await _upload(orderId, kind, photo.file);
    if (path != null) _emit(OrderPhoto(file: photo.file, uploaded: path));
    return path;
  }

  /// Uploads the proof and attaches it to the order. A retry goes on from
  /// where it stopped.
  Future<void> sendProof(String orderId) async {
    final photo = _photo;
    if (photo == null || photo.isSent || _isBusy) return;
    final path =
        photo.uploaded ??
        await _upload(orderId, OrderPhotoKind.proof, photo.file);
    if (path == null || isClosed) return;
    _emit(OrderPhoto(file: photo.file, uploaded: path, isSending: true));
    final result = await _addProof(orderId, path);
    _emit(
      OrderPhoto(
        file: photo.file,
        uploaded: path,
        isSent: result is Success,
        error: result is AppError<void> ? result.messageError : null,
      ),
    );
  }

  Future<String?> _upload(
    String orderId,
    OrderPhotoKind kind,
    String file,
  ) async {
    _emit(OrderPhoto(file: file, progress: 0, isSending: true));
    var isDone = false;
    final result = await _uploadPhoto(
      orderId,
      kind,
      file,
      onProgress: (progress) {
        if (!isDone) {
          _emit(OrderPhoto(file: file, progress: progress, isSending: true));
        }
      },
    );
    isDone = true;
    switch (result) {
      case Success(:final data):
        return data;
      case AppError(:final messageError):
        _emit(OrderPhoto(file: file, error: messageError));
        return null;
    }
  }

  void _emit(OrderPhoto photo) {
    if (!isClosed) emit(SuccessState(photo));
  }
}
