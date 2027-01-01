import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:gebha_driver/features/fleet/data/model/shift_work_dto.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';
import 'package:gebha_driver/features/fleet/domain/repo/shift_outbox_interface.dart';
import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';

/// One folder for each shift, with its photos and a file that describes the work.
@LazySingleton(as: ShiftOutbox)
class DeviceShiftOutbox implements ShiftOutbox {
  const DeviceShiftOutbox();

  static const String _workFile = 'work.json';

  /// The app's own folder. Other apps do not see it, and the phone does not empty
  /// it when space is short.
  @protected
  Future<Directory> home() => getApplicationSupportDirectory();

  Future<Directory> _root() async =>
      Directory('${(await home()).path}/fleet_outbox');

  Future<Directory> _folderOf(String shiftId) async =>
      Directory('${(await _root()).path}/$shiftId');

  @override
  Future<ShiftWork?> read(String shiftId) async {
    final file = File('${(await _folderOf(shiftId)).path}/$_workFile');
    if (!await file.exists()) return null;
    try {
      final saved = jsonDecode(await file.readAsString());
      return ShiftWorkDto.fromPhone(saved as Map<String, dynamic>);
    } catch (error, stackTrace) {
      if (error is FileSystemException) rethrow;
      // It can never be sent, and must not stop the driver from doing it again.
      log('The saved work is broken', error: error, stackTrace: stackTrace);
      return null;
    }
  }

  @override
  Future<ShiftWork> add(ShiftWork work) async {
    final folder = await _folderOf(work.shiftId);
    await folder.create(recursive: true);
    final photos = <ShiftPhoto>[];
    for (final photo in work.photos) {
      final name = '${photo.id}.jpg';
      await File(photo.file).copy('${folder.path}/$name');
      photos.add(photo.copyWith(file: name));
    }
    final kept = work.copyWith(photos: photos);
    await _write(folder, kept);
    // What refused work left behind. The work is safe already.
    final names = {_workFile, for (final photo in photos) photo.file};
    await for (final file in folder.list()) {
      if (!names.contains(file.uri.pathSegments.last)) await file.delete();
    }
    return kept;
  }

  @override
  Future<bool> update(ShiftWork work, {String? replaces}) async {
    final saved = await read(work.shiftId);
    if (saved?.requestId != (replaces ?? work.requestId)) return false;
    try {
      await _write(await _folderOf(work.shiftId), work);
      return true;
    } on PathNotFoundException {
      // The session ended in between, and took the folder away.
      return false;
    }
  }

  /// Closing the app in the middle leaves the old file or the new one, never half
  /// of it.
  static Future<void> _write(Directory folder, ShiftWork work) async {
    final file = File('${folder.path}/$_workFile.new');
    await file.writeAsString(
      jsonEncode(ShiftWorkDto.toPhone(work)),
      flush: true,
    );
    await file.rename('${folder.path}/$_workFile');
  }

  @override
  Future<String?> pathOf(ShiftWork work, ShiftPhoto photo) async {
    final file = File('${(await _folderOf(work.shiftId)).path}/${photo.file}');
    return await file.exists() ? file.path : null;
  }

  @override
  Future<void> remove(ShiftWork work) async {
    if ((await read(work.shiftId))?.requestId != work.requestId) return;
    await (await _folderOf(work.shiftId)).delete(recursive: true);
  }

  @override
  Future<void> clear({String? except}) async {
    final root = await _root();
    if (!await root.exists()) return;
    if (except == null) {
      await root.delete(recursive: true);
      return;
    }
    await for (final folder in root.list()) {
      // A folder's address ends with a slash on some systems.
      final name = folder.uri.pathSegments.lastWhere((part) => part.isNotEmpty);
      if (name != except) await folder.delete(recursive: true);
    }
  }
}
