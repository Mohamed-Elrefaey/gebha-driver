import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/errands/domain/entities/live_page.dart';
import 'package:gebha_driver/features/errands/domain/entities/my_offer.dart';
import 'package:gebha_driver/features/errands/domain/use_case/watch_my_offers_use_case.dart';
import 'package:gebha_driver/features/errands/presentation/view_model/live_pages_cubit.dart';
import 'package:injectable/injectable.dart';

@injectable
class MyOffersCubit extends LivePagesCubit<MyOffer> {
  MyOffersCubit(this._watchOffers);

  final WatchMyOffersUseCase _watchOffers;

  @override
  Stream<ResultApi<LivePage<MyOffer>>> watchPage(DateTime? after) =>
      _watchOffers(after: after);

  @override
  Object idOf(MyOffer item) => item.errandId;
}
