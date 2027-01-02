import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:gebha_driver/features/fleet/data/model/vehicle_point_dto.dart';
import 'package:gebha_driver/features/fleet/domain/entities/vehicle_point.dart';
import 'package:gebha_driver/features/fleet/domain/repo/place_store_interface.dart';
import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';

/// `places` in the folder of the shift, so that it goes with the session. A line
/// for each point: writing one every few seconds rewrites nothing, and closing
/// the app in the middle spoils only that line.
@LazySingleton(as: PlaceStore)
class DevicePlaceStore implements PlaceStore {
  const DevicePlaceStore();

  static const String _serverFile = 'server.json';
  static const String _suffix = '.points';

  @protected
  Future<Directory> home() => getApplicationSupportDirectory();

  Future<Directory> _folderOf(String shiftId) async =>
      Directory('${(await home()).path}/fleet_outbox/$shiftId/places');

  Future<File> _file(String shiftId, String name) async =>
      File('${(await _folderOf(shiftId)).path}/$name');

  @override
  Future<void> append(String shiftId, String hour, VehiclePoint point) async {
    final file = await _file(shiftId, '$hour$_suffix');
    await file.parent.create(recursive: true);
    await file.writeAsString(
      '\n${jsonEncode(VehiclePointDto.toMap(point))}',
      mode: FileMode.append,
      flush: true,
    );
  }

  @override
  Future<List<String>> hours(String shiftId) async {
    final folder = await _folderOf(shiftId);
    if (!await folder.exists()) return const [];
    final names = [
      await for (final file in folder.list()) file.uri.pathSegments.last,
    ];
    return [
      for (final name in names)
        if (name.endsWith(_suffix))
          name.substring(0, name.length - _suffix.length),
    ]..sort();
  }

  @override
  Future<List<VehiclePoint>> read(String shiftId, String hour) async {
    final file = await _file(shiftId, '$hour$_suffix');
    if (!await file.exists()) return const [];
    final points = <VehiclePoint>[];
    for (final line in await file.readAsLines()) {
      if (line.isEmpty) continue;
      try {
        points.add(
          VehiclePointDto.fromMap(jsonDecode(line) as Map<String, dynamic>),
        );
      } catch (error, stackTrace) {
        log('A point is broken', error: error, stackTrace: stackTrace);
      }
    }
    return points;
  }

  @override
  Future<void> delete(String shiftId, String hour) async {
    final file = await _file(shiftId, '$hour$_suffix');
    if (await file.exists()) await file.delete();
  }

  @override
  Future<({Duration? difference, Duration? interval})> readServer(
    String shiftId,
  ) async {
    final file = await _file(shiftId, _serverFile);
    var map = const <String, dynamic>{};
    if (await file.exists()) {
      try {
        map = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      } on FormatException catch (error, stackTrace) {
        log('$_serverFile is broken', error: error, stackTrace: stackTrace);
      }
    }
    return (
      difference: _duration(map['difference']),
      interval: _duration(map['interval']),
    );
  }

  static Duration? _duration(Object? ms) =>
      ms is int ? Duration(milliseconds: ms) : null;

  @override
  Future<void> saveServer(
    String shiftId, {
    Duration? difference,
    Duration? interval,
  }) async {
    final before = await readServer(shiftId);
    final file = await _file(shiftId, _serverFile);
    await file.parent.create(recursive: true);
    await file.writeAsString(
      jsonEncode({
        'difference': (difference ?? before.difference)?.inMilliseconds,
        'interval': (interval ?? before.interval)?.inMilliseconds,
      }),
      flush: true,
    );
  }
}
