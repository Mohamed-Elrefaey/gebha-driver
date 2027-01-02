import 'package:gebha_driver/core/photos/photo_camera.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_task.dart';
import 'package:gebha_driver/features/fleet/domain/repo/expense_camera_interface.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

@LazySingleton(as: ExpenseCamera)
class DeviceExpenseCamera implements ExpenseCamera {
  const DeviceExpenseCamera(this._camera);

  /// Holds what the camera is open for. A lost photo does not say that itself.
  static const String _key = 'fleet_expense_photo';

  final PhotoCamera _camera;

  @override
  Future<String?> take(String shiftId, ExpensePhotoKind kind) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList(_key, [
      shiftId,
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
  Future<(ExpensePhotoKind, String, DateTime)?> takeLost(String shiftId) async {
    final preferences = await SharedPreferences.getInstance();
    final open = preferences.getStringList(_key);
    if (open == null) return null;
    await preferences.remove(_key);
    final filePath = await _camera.takeLost();
    if (filePath == null) return null;
    final [forShift, name, openedAt] = open;
    final kind = ExpensePhotoKind.values.asNameMap()[name];
    if (forShift != shiftId || kind == null) return null;
    return (
      kind,
      filePath,
      DateTime.fromMillisecondsSinceEpoch(int.parse(openedAt)),
    );
  }
}
