import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/errands/domain/entities/live_page.dart';
import 'package:gebha_driver/features/errands/presentation/view_model/live_pages_cubit.dart';
import 'package:gebha_driver/features/wallet/domain/entities/ledger_entry.dart';
import 'package:gebha_driver/features/wallet/domain/use_case/watch_settled_use_case.dart';
import 'package:injectable/injectable.dart';

/// What one settlement paid, page by page.
@injectable
class SettlementCubit extends LivePagesCubit<LedgerEntry> {
  SettlementCubit(this._watchSettled);

  final WatchSettledUseCase _watchSettled;

  late String _settlementId;

  void open(String settlementId) {
    _settlementId = settlementId;
    load();
  }

  @override
  Stream<ResultApi<LivePage<LedgerEntry>>> watchPage(DateTime? after) =>
      _watchSettled(_settlementId, after: after);

  @override
  Object idOf(LedgerEntry item) => item.id;
}
