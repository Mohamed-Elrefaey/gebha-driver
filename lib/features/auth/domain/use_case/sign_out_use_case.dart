import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:injectable/injectable.dart';

@injectable
class SignOutUseCase {
  const SignOutUseCase(this._session);

  final Session _session;

  Future<ResultApi<void>> call() => _session.signOut();
}
