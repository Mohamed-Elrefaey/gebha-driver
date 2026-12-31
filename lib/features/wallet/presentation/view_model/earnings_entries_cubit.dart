import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/utils/cairo_time.dart';
import 'package:gebha_driver/features/errands/domain/entities/live_page.dart';
import 'package:gebha_driver/features/errands/presentation/view_model/live_pages_cubit.dart';
import 'package:gebha_driver/features/wallet/domain/entities/earnings_period.dart';
import 'package:gebha_driver/features/wallet/domain/entities/ledger_entry.dart';
import 'package:gebha_driver/features/wallet/domain/use_case/watch_ledger_use_case.dart';
import 'package:injectable/injectable.dart';

/// The ledger of an earnings period, page by page. It also has entries that are
/// not jobs, and the screen leaves them out.
@injectable
class EarningsEntriesCubit extends LivePagesCubit<LedgerEntry> {
  EarningsEntriesCubit(this._watchLedger);

  final WatchLedgerUseCase _watchLedger;

  EarningsPeriod _period = EarningsPeriod.today;
  DateTime? _from;

  void show(EarningsPeriod period) {
    _period = period;
    load();
  }

  @override
  void load() {
    // Read again on every load, so a retry after midnight moves the day.
    _from = startOfCairoDay(_period.days(DateTime.now()).from);
    super.load();
  }

  @override
  Stream<ResultApi<LivePage<LedgerEntry>>> watchPage(DateTime? after) =>
      _watchLedger(from: _from, after: after);

  @override
  Object idOf(LedgerEntry item) => item.id;
}
