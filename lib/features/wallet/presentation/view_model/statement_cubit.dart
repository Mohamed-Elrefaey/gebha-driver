import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/errands/domain/entities/live_page.dart';
import 'package:gebha_driver/features/errands/presentation/view_model/live_pages_cubit.dart';
import 'package:gebha_driver/features/wallet/domain/entities/ledger_entry.dart';
import 'package:gebha_driver/features/wallet/domain/entities/statement_period.dart';
import 'package:gebha_driver/features/wallet/domain/use_case/watch_ledger_use_case.dart';
import 'package:injectable/injectable.dart';

/// The entries of one period, page by page.
@injectable
class StatementCubit extends LivePagesCubit<LedgerEntry> {
  StatementCubit(this._watchLedger);

  final WatchLedgerUseCase _watchLedger;

  StatementPeriod _period = StatementPeriod.all;
  DateTime? _from;

  StatementPeriod get period => _period;

  void show(StatementPeriod period) {
    _period = period;
    load();
  }

  @override
  void load() {
    // Read again on every load, so a retry after midnight moves the day.
    _from = _period.startAt(DateTime.now());
    super.load();
  }

  @override
  Stream<ResultApi<LivePage<LedgerEntry>>> watchPage(DateTime? after) =>
      _watchLedger(from: _from, after: after);

  @override
  Object idOf(LedgerEntry item) => item.id;
}
