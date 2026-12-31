import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/wallet/domain/entities/earnings.dart';
import 'package:gebha_driver/features/wallet/domain/entities/earnings_period.dart';
import 'package:gebha_driver/features/wallet/domain/repo/wallet_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class GetEarningsUseCase {
  const GetEarningsUseCase(this._repo);

  final WalletRepo _repo;

  Future<ResultApi<Earnings>> call(EarningsPeriod period, {DateTime? now}) {
    final days = period.days(now ?? DateTime.now());
    return _repo.getEarnings(from: days.from, to: days.to);
  }
}
