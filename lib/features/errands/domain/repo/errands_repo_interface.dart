import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/errands/domain/entities/errand.dart';
import 'package:gebha_driver/features/errands/domain/entities/errand_contact.dart';
import 'package:gebha_driver/features/errands/domain/entities/live_page.dart';
import 'package:gebha_driver/features/errands/domain/entities/my_offer.dart';
import 'package:gebha_driver/features/errands/domain/entities/server_clock.dart';

abstract interface class ErrandsRepo {
  Stream<ResultApi<LivePage<Errand>>> watchOpen({DateTime? after});

  Stream<ResultApi<LivePage<MyOffer>>> watchMyOffers({DateTime? after});

  Stream<ResultApi<Errand?>> watchErrand(String errandId);

  Stream<ResultApi<MyOffer?>> watchMyOffer(String errandId);

  Stream<ResultApi<ErrandContact?>> watchContact(String errandId);

  Future<ResultApi<void>> makeOffer(OfferForm form);

  Future<ResultApi<void>> withdrawOffer(String errandId);

  Future<ResultApi<void>> start(String errandId);

  Future<ResultApi<bool>> finish(
    String errandId, {
    required String photo,
    String? note,
  });

  Future<ResultApi<String?>> takePhoto();

  Future<ResultApi<String?>> takeLostPhoto();

  Future<ResultApi<String>> uploadProof(
    String errandId,
    String filePath, {
    void Function(double progress)? onProgress,
  });

  Future<ResultApi<ServerClock>> readClock();
}
