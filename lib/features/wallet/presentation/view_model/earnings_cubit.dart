import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/features/wallet/domain/entities/earnings.dart';
import 'package:gebha_driver/features/wallet/domain/entities/earnings_period.dart';
import 'package:gebha_driver/features/wallet/domain/use_case/get_earnings_use_case.dart';
import 'package:injectable/injectable.dart';

/// What was earned in one period. The state is null until [load] is called.
@injectable
class EarningsCubit extends Cubit<BaseState<Earnings>?> {
  EarningsCubit(this._getEarnings) : super(null);

  final GetEarningsUseCase _getEarnings;

  EarningsPeriod _period = EarningsPeriod.today;
  int _asked = 0;

  EarningsPeriod get period => _period;

  Future<void> show(EarningsPeriod period) {
    _period = period;
    return load();
  }

  Future<void> load() async {
    final asked = ++_asked;
    emit(const LoadingState());
    final result = await _getEarnings(_period);
    // Another period was chosen meanwhile.
    if (isClosed || asked != _asked) return;
    emit(switch (result) {
      Success(:final data) => SuccessState(data),
      AppError(:final messageError) => ErrorState(messageError),
    });
  }
}
