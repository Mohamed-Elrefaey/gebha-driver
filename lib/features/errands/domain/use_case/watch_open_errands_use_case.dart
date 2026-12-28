import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/errands/domain/entities/errand.dart';
import 'package:gebha_driver/features/errands/domain/entities/live_page.dart';
import 'package:gebha_driver/features/errands/domain/repo/errands_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class WatchOpenErrandsUseCase {
  const WatchOpenErrandsUseCase(this._repo);

  final ErrandsRepo _repo;

  Stream<ResultApi<LivePage<Errand>>> call({DateTime? after}) =>
      _repo.watchOpen(after: after);
}
