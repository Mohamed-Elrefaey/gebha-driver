import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/features/errands/domain/entities/my_offer.dart';
import 'package:gebha_driver/features/errands/domain/use_case/make_offer_use_case.dart';
import 'package:gebha_driver/features/errands/domain/use_case/start_errand_use_case.dart';
import 'package:gebha_driver/features/errands/domain/use_case/withdraw_offer_use_case.dart';
import 'package:injectable/injectable.dart';

/// What the driver has just done.
enum ErrandAction { offered, withdrawn, started }

/// Runs one action on an errand at a time. The state is null until the first,
/// and ends with what was done.
@injectable
class ErrandActionCubit extends Cubit<BaseState<ErrandAction>?> {
  ErrandActionCubit(this._makeOffer, this._withdrawOffer, this._startErrand)
    : super(null);

  final MakeOfferUseCase _makeOffer;
  final WithdrawOfferUseCase _withdrawOffer;
  final StartErrandUseCase _startErrand;

  Future<void> offer(OfferForm form) =>
      _run(() => _makeOffer(form), ErrandAction.offered);

  Future<void> withdraw(String errandId) =>
      _run(() => _withdrawOffer(errandId), ErrandAction.withdrawn);

  Future<void> start(String errandId) =>
      _run(() => _startErrand(errandId), ErrandAction.started);

  Future<void> _run(
    Future<ResultApi<void>> Function() action,
    ErrandAction done,
  ) async {
    if (state is LoadingState) return;
    emit(const LoadingState());
    final result = await action();
    if (isClosed) return;
    emit(switch (result) {
      Success() => SuccessState(done),
      AppError(:final messageError) => ErrorState(messageError),
    });
  }
}
