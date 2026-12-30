import 'package:gebha_driver/features/app_update/domain/entities/app_update.dart';
import 'package:gebha_driver/features/app_update/domain/repo/app_update_data_source_interface.dart';
import 'package:injectable/injectable.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';

/// The only file that knows Shorebird. In a build that Shorebird did not make,
/// such as a debug one, every call returns at once and does nothing.
@LazySingleton(as: AppUpdateDataSource)
class AppUpdateDataSourceImpl implements AppUpdateDataSource {
  AppUpdateDataSourceImpl() : _createUpdater = ShorebirdUpdater.new;

  AppUpdateDataSourceImpl.withUpdater(ShorebirdUpdater updater)
    : _createUpdater = (() => updater);

  final ShorebirdUpdater Function() _createUpdater;

  /// Made at the first check, because making one reads from the disk.
  late final ShorebirdUpdater _updater = _createUpdater();

  @override
  Future<AppUpdate> check() async => switch (await _updater.checkForUpdate()) {
    UpdateStatus.unavailable => AppUpdate.unavailable,
    UpdateStatus.upToDate => AppUpdate.upToDate,
    UpdateStatus.outdated => AppUpdate.downloading,
    UpdateStatus.restartRequired => AppUpdate.ready,
  };

  @override
  Future<void> download() => _updater.update();

  @override
  Future<UpdateNumbers> numbers() async {
    final (current, next) = await (
      _updater.readCurrentPatch(),
      _updater.readNextPatch(),
    ).wait;
    return (current: current?.number, next: next?.number);
  }
}
