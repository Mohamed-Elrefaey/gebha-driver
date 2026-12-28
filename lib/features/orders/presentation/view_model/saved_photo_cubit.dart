import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/features/orders/domain/use_case/get_order_photo_use_case.dart';
import 'package:injectable/injectable.dart';

/// One photo of an order, from Storage. The state is null until [load] is called.
@injectable
class SavedPhotoCubit extends Cubit<BaseState<Uint8List>?> {
  SavedPhotoCubit(this._getPhoto) : super(null);

  final GetOrderPhotoUseCase _getPhoto;

  Future<void> load(String path) async {
    if (state is LoadingState) return;
    emit(const LoadingState());
    final result = await _getPhoto(path);
    if (isClosed) return;
    emit(switch (result) {
      Success(:final data) => SuccessState(data),
      AppError(:final messageError) => ErrorState(messageError),
    });
  }
}
