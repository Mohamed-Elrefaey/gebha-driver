import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:gebha_driver/core/networking/api_guard.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/app_update/domain/entities/app_update.dart';
import 'package:gebha_driver/features/app_update/domain/repo/app_update_data_source_interface.dart';
import 'package:gebha_driver/features/app_update/domain/repo/app_update_repo_interface.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: AppUpdateRepo)
class AppUpdateRepoImpl implements AppUpdateRepo {
  const AppUpdateRepoImpl(this._dataSource);

  final AppUpdateDataSource _dataSource;

  /// How often, and how many times, to look for an update that Shorebird is
  /// downloading by itself.
  static const Duration _pollEvery = Duration(seconds: 5);
  static const int _polls = 24;

  @override
  Future<ResultApi<AppUpdate>> check() =>
      _run('checkAppUpdate', _dataSource.check);

  @override
  Future<ResultApi<AppUpdate>> download() =>
      _run('downloadAppUpdate', () async {
        await _dataSource.download();
        for (var poll = 0; poll < _polls; poll++) {
          final numbers = await _dataSource.numbers();
          if (numbers.next != numbers.current) return AppUpdate.ready;
          await Future<void>.delayed(_pollEvery);
        }
        throw TimeoutException('The update did not arrive');
      });

  Future<ResultApi<AppUpdate>> _run(
    String operation,
    Future<AppUpdate> Function() action,
  ) => guardApi(operation, () async {
    try {
      final update = await action();
      final (:current, :next) = await _dataSource.numbers();
      _log('$operation: ${update.name}, runs patch $current, next is $next');
      return update;
    } catch (error) {
      _log('$operation failed: $error');
      rethrow;
    }
  });

  /// Not `log`, which writes nothing in a release build, the only kind that
  /// gets updates.
  void _log(String message) => debugPrint('[app_update] $message');
}
