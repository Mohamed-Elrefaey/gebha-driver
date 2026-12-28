import 'package:gebha_driver/features/tracking/domain/entities/driver_location.dart';
import 'package:gebha_driver/features/tracking/domain/repo/tracking_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class RequestLocationAccessUseCase {
  const RequestLocationAccessUseCase(this._trackingRepo);

  final TrackingRepo _trackingRepo;

  Future<LocationAccess> call() => _trackingRepo.requestAccess();
}
