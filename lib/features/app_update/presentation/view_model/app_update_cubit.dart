import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/features/app_update/domain/entities/app_update.dart';
import 'package:gebha_driver/features/app_update/domain/use_case/check_app_update_use_case.dart';
import 'package:gebha_driver/features/app_update/domain/use_case/download_app_update_use_case.dart';
import 'package:injectable/injectable.dart';

/// Lives as long as the app runs. Loading is the check itself, and an error is
/// a failed check or download, which no screen shows: the app works without
/// the update.
@injectable
class AppUpdateCubit extends Cubit<BaseState<AppUpdate>?> {
  AppUpdateCubit(this._check, this._download) : super(null);

  final CheckAppUpdateUseCase _check;
  final DownloadAppUpdateUseCase _download;

  /// How long the answer "up to date" is good for.
  static const Duration checkAgainAfter = Duration(minutes: 10);

  /// Tests set it to move the time.
  DateTime Function() now = DateTime.now;
  DateTime? _checkedAt;
  bool _isNoticeTaken = false;

  /// Checks, then downloads what it finds. Called at the start and each time
  /// the app comes back, so a failed update gets another try.
  Future<void> check() async {
    if (!_isCheckDue) return;
    emit(const LoadingState());
    _checkedAt = now();
    if (await _emitResult(_check()) == AppUpdate.downloading) {
      await _emitResult(_download());
    }
  }

  bool get _isCheckDue => switch (state) {
    null || ErrorState() => true,
    LoadingState() => false,
    SuccessState(:final data) =>
      data == AppUpdate.upToDate &&
          now().difference(_checkedAt!) >= checkAgainAfter,
  };

  Future<AppUpdate?> _emitResult(Future<ResultApi<AppUpdate>> result) async {
    final answer = await result;
    if (isClosed) return null;
    switch (answer) {
      case Success(:final data):
        emit(SuccessState(data));
        return data;
      case AppError(:final messageError):
        emit(ErrorState(messageError));
        return null;
    }
  }

  /// True once, when there is a ready update to tell the user about.
  bool takeNotice() {
    final isReady = switch (state) {
      SuccessState(data: AppUpdate.ready) => true,
      _ => false,
    };
    if (!isReady || _isNoticeTaken) return false;
    return _isNoticeTaken = true;
  }
}
