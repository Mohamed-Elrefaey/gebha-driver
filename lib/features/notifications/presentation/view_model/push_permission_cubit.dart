import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:injectable/injectable.dart';

import 'package:gebha_driver/features/notifications/domain/use_case/is_push_allowed_use_case.dart';
import 'package:gebha_driver/features/notifications/domain/use_case/request_push_permission_use_case.dart';

/// Whether push messages are allowed. The state is null until [load] is called.
@injectable
class PushPermissionCubit extends Cubit<BaseState<bool>?> {
  PushPermissionCubit(this._isAllowed, this._request) : super(null);

  final IsPushAllowedUseCase _isAllowed;
  final RequestPushPermissionUseCase _request;

  Future<void> load() => _show(_isAllowed());

  Future<void> request() => _show(_request());

  Future<void> _show(Future<ResultApi<bool>> answer) async {
    final result = await answer;
    if (isClosed) return;
    emit(switch (result) {
      Success(:final data) => SuccessState(data),
      AppError(:final messageError) => ErrorState(messageError),
    });
  }
}
