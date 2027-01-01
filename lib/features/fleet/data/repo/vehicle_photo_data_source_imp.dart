import 'package:gebha_driver/core/photos/photo_camera.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';
import 'package:gebha_driver/features/fleet/domain/repo/vehicle_photo_data_source_interface.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

@LazySingleton(as: VehiclePhotoDataSource)
class DeviceVehiclePhotoDataSource implements VehiclePhotoDataSource {
  const DeviceVehiclePhotoDataSource(this._camera);

  /// Holds what the camera is open for. A lost photo does not say that itself.
  static const String _key = 'fleet_photo';

  final PhotoCamera _camera;

  @override
  Future<String?> take(
    String shiftId,
    ShiftStage stage,
    ShiftPhotoKind kind,
  ) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList(_key, [
      shiftId,
      stage.name,
      kind.name,
      '${DateTime.now().millisecondsSinceEpoch}',
    ]);
    try {
      return await _camera.take();
    } finally {
      await preferences.remove(_key);
    }
  }

  @override
  Future<(ShiftPhotoKind, String, DateTime)?> takeLost(
    String shiftId,
    ShiftStage stage,
  ) async {
    final preferences = await SharedPreferences.getInstance();
    final open = preferences.getStringList(_key);
    if (open == null) return null;
    await preferences.remove(_key);
    final filePath = await _camera.takeLost();
    if (filePath == null) return null;
    final [forShift, forStage, name, openedAt] = open;
    final kind = ShiftPhotoKind.values.asNameMap()[name];
    if (forShift != shiftId || forStage != stage.name || kind == null) {
      return null;
    }
    return (
      kind,
      filePath,
      DateTime.fromMillisecondsSinceEpoch(int.parse(openedAt)),
    );
  }
}
