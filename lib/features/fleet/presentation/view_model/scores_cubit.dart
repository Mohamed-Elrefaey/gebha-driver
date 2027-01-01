import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/features/fleet/domain/entities/driver_score.dart';
import 'package:gebha_driver/features/fleet/domain/use_case/get_my_scores_use_case.dart';
import 'package:injectable/injectable.dart';

/// The driver's score and bonus of the last months. The state is null until
/// [load] is called.
@injectable
class ScoresCubit extends Cubit<BaseState<List<DriverScore>>?> {
  ScoresCubit(this._getScores) : super(null);

  final GetMyScoresUseCase _getScores;

  Future<void> load() async {
    emit(const LoadingState());
    final result = await _getScores();
    if (isClosed) return;
    emit(switch (result) {
      Success(:final data) => SuccessState(data),
      AppError(:final messageError) => ErrorState(messageError),
    });
  }
}
