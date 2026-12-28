import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/errands/domain/entities/errand.dart';
import 'package:gebha_driver/features/errands/domain/entities/live_page.dart';
import 'package:gebha_driver/features/errands/domain/use_case/watch_open_errands_use_case.dart';
import 'package:gebha_driver/features/errands/presentation/view_model/live_pages_cubit.dart';
import 'package:injectable/injectable.dart';

/// The open errands of the errands tab.
@injectable
class ErrandsCubit extends LivePagesCubit<Errand> {
  ErrandsCubit(this._watchOpen);

  final WatchOpenErrandsUseCase _watchOpen;

  @override
  Stream<ResultApi<LivePage<Errand>>> watchPage(DateTime? after) =>
      _watchOpen(after: after);

  @override
  Object idOf(Errand item) => item.id;
}
