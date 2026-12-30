import 'package:injectable/injectable.dart';

import 'package:gebha_driver/features/notifications/domain/entities/push_message.dart';
import 'package:gebha_driver/features/notifications/domain/repo/push_repo_interface.dart';

@injectable
class WatchReceivedPushUseCase {
  const WatchReceivedPushUseCase(this._repo);

  final PushRepo _repo;

  Stream<PushMessage> call() => _repo.watchReceived();
}
