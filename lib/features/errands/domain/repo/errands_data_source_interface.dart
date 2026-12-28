import 'package:gebha_driver/features/errands/domain/entities/errand.dart';
import 'package:gebha_driver/features/errands/domain/entities/errand_contact.dart';
import 'package:gebha_driver/features/errands/domain/entities/live_page.dart';
import 'package:gebha_driver/features/errands/domain/entities/my_offer.dart';
import 'package:gebha_driver/features/errands/domain/entities/server_clock.dart';

abstract interface class ErrandsDataSource {
  /// The open errands, the newest first, starting after [after].
  Stream<LivePage<Errand>> watchOpen({DateTime? after});

  /// The driver's own offers on any errand, the newest first.
  Stream<LivePage<MyOffer>> watchMyOffers({DateTime? after});

  /// Null when there is none, or the driver may no longer read it.
  Stream<Errand?> watchErrand(String errandId);

  Stream<MyOffer?> watchMyOffer(String errandId);

  Stream<ErrandContact?> watchContact(String errandId);

  Future<void> makeOffer(OfferForm form);

  Future<void> withdrawOffer(String errandId);

  Future<void> start(String errandId);

  /// False when the server did not find the photo, so it must be sent again.
  Future<bool> finish(String errandId, {required String photo, String? note});

  /// The path of a new photo on the device, or null when the driver went back.
  Future<String?> takePhoto();

  /// The photo taken when Android closed the app during the camera.
  Future<String?> takeLostPhoto();

  /// The path in Storage of the uploaded proof.
  Future<String> uploadProof(
    String errandId,
    String filePath, {
    void Function(double progress)? onProgress,
  });

  Future<ServerClock> readClock();
}
