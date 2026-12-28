import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:injectable/injectable.dart';

/// Asks the server what the account may open. The state is null until [check]
/// is called.
@injectable
class AccessCubit extends Cubit<BaseState<AccountAccess>?> {
  AccessCubit(this._session) : super(null);

  final Session _session;

  Future<void> check() async {
    if (state is LoadingState) return;

    emit(const LoadingState());
    final result = await _session.refresh();
    if (isClosed) return;

    emit(switch (result) {
      Success(:final data) => SuccessState(data),
      AppError(:final messageError) => ErrorState(messageError),
    });
  }
}
