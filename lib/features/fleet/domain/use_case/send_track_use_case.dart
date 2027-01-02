import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/fleet/domain/repo/place_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class SendTrackUseCase {
  const SendTrackUseCase(this._repo);

  final PlaceRepo _repo;

  Future<ResultApi<void>> call({
    required bool isRecording,
    required bool withCurrent,
  }) => _repo.sendTrack(isRecording: isRecording, withCurrent: withCurrent);
}
