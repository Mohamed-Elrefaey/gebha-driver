import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/fleet/domain/entities/vehicle_form.dart';
import 'package:gebha_driver/features/fleet/domain/repo/vehicle_form_repo_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class SaveVehicleFormUseCase {
  const SaveVehicleFormUseCase(this._repo);

  final VehicleFormRepo _repo;

  Future<ResultApi<void>> call(VehicleForm form) => _repo.save(form);
}
