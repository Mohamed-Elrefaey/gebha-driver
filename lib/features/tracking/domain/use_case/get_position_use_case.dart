import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/tracking/domain/entities/driver_position.dart';
import 'package:gebha_driver/features/tracking/domain/repo/tracking_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class GetPositionUseCase {
  const GetPositionUseCase(this._trackingRepo);

  final TrackingRepo _trackingRepo;

  Future<ResultApi<DriverPosition>> call() => _trackingRepo.currentPosition();
}
