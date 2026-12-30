import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/features/signup/domain/entities/driver_application.dart';
import 'package:gebha_driver/features/signup/domain/entities/signup_view.dart';
import 'package:gebha_driver/features/signup/domain/use_case/save_step_use_case.dart';
import 'package:gebha_driver/features/signup/domain/use_case/watch_application_use_case.dart';
import 'package:injectable/injectable.dart';

/// The live application and the open step. The state is null until [load] is
/// called.
@injectable
class SignupCubit extends Cubit<BaseState<SignupView>?> {
  SignupCubit(this._watchApplication, this._saveStep) : super(null);

  final WatchApplicationUseCase _watchApplication;
  final SaveStepUseCase _saveStep;

  StreamSubscription<void>? _subscription;
  DriverApplication? _application;
  SignupStep? _step;
  Map<ApplicationItem, String?> _reported = const {};

  /// A step that was opened from the review goes back to it.
  bool _isFromReview = false;

  /// Starts listening, or starts again on a retry.
  void load() {
    unawaited(_subscription?.cancel());
    emit(const LoadingState());
    _subscription = _watchApplication().listen((result) {
      switch (result) {
        case Success(:final data):
          _application = data;
          _show();
        case AppError(:final messageError):
          emit(ErrorState(messageError));
      }
    });
  }

  void _show() {
    final application = _application;
    if (application == null) return;
    var step = _step;
    if (step == null ||
        !_isFromReview && !SignupView.stepsOf(application).contains(step)) {
      step = _firstStepOf(application);
    }
    // Its documents depend on the vehicle.
    if (step == SignupStep.vehicleDocs && application.vehicle == null) {
      step = SignupStep.vehicle;
    }
    _step = step;
    emit(
      SuccessState(
        SignupView(application: application, step: step, reported: _reported),
      ),
    );
  }

  /// Where the driver stopped, or the first photo to correct.
  static SignupStep _firstStepOf(DriverApplication application) {
    if (!application.isRejected) return application.step ?? SignupStep.details;
    final view = SignupView(application: application, step: SignupStep.review);
    return view.missing.firstOrNull?.step ?? SignupStep.review;
  }

  void next() => _move(1);

  void back() => _move(-1);

  void _move(int by) {
    if (state case SuccessState(:final data)) {
      if (_isFromReview) return _open(SignupStep.review);
      final index = data.steps.indexOf(data.step) + by;
      if (index >= 0 && index < data.steps.length) _open(data.steps[index]);
    }
  }

  void openFromReview(SignupStep step) => _open(step, isFromReview: true);

  /// Shows what the server says is missing, until each is changed.
  void report(Set<ApplicationItem> missing) {
    _reported = {for (final item in missing) item: _application?.valueOf(item)};
    _show();
  }

  void _open(SignupStep step, {bool isFromReview = false}) {
    _isFromReview = isFromReview;
    _step = step;
    _show();
    // Only brings the driver back here later, so a failure is not shown.
    unawaited(_saveStep(step));
  }

  @override
  Future<void> close() {
    unawaited(_subscription?.cancel());
    return super.close();
  }
}
