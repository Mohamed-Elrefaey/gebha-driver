import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:gebha_driver/features/fleet/data/model/shift_work_dto.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';
import 'package:gebha_driver/features/fleet/domain/entities/vehicle_form.dart';
import 'package:gebha_driver/features/fleet/domain/repo/shift_outbox_interface.dart';
import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';

/// One folder for each shift, with its photos, a file for the form of each stage
/// and one for the work.
@LazySingleton(as: ShiftOutbox)
class DeviceShiftOutbox implements ShiftOutbox {
  const DeviceShiftOutbox();

  static const String _workFile = 'work.json';
  static String _formFile(ShiftStage stage) => '${stage.name}.json';

  /// The app's own folder. Other apps do not see it, and the phone does not empty
  /// it when space is short.
  @protected
  Future<Directory> home() => getApplicationSupportDirectory();

  Future<Directory> _root() async =>
      Directory('${(await home()).path}/fleet_outbox');

  Future<Directory> _folderOf(String shiftId) async =>
      Directory('${(await _root()).path}/$shiftId');

  /// Null when there is no such file, or when it is broken. That must not stop the
  /// driver from doing it again.
  static Future<T?> _read<T>(
    Directory folder,
    String name,
    T Function(Map<String, dynamic> map) fromPhone,
  ) async {
    final file = File('${folder.path}/$name');
    if (!await file.exists()) return null;
    try {
      final saved = jsonDecode(await file.readAsString());
      return fromPhone(saved as Map<String, dynamic>);
    } catch (error, stackTrace) {
      if (error is FileSystemException) rethrow;
      log('$name is broken', error: error, stackTrace: stackTrace);
      return null;
    }
  }

  @override
  Future<VehicleForm> readForm(String shiftId, ShiftStage stage) async {
    final folder = await _folderOf(shiftId);
    final saved = await _readForm(shiftId, stage);
    return VehicleForm(
      shiftId: shiftId,
      stage: stage,
      folder: folder.path,
      odometerKm: saved?.odometerKm,
      fuel: saved?.fuel,
      photos: [
        for (final photo in saved?.photos ?? const <ShiftPhoto>[])
          if (await File('${folder.path}/${photo.file}').exists()) photo,
      ],
    );
  }

  Future<VehicleForm?> _readForm(String shiftId, ShiftStage stage) async {
    final folder = await _folderOf(shiftId);
    return _read(
      folder,
      _formFile(stage),
      (map) => ShiftWorkDto.formFromPhone(
        map,
        shiftId: shiftId,
        stage: stage,
        folder: folder.path,
      ),
    );
  }

  @override
  Future<void> saveForm(VehicleForm form) async {
    final folder = await _folderOf(form.shiftId);
    await folder.create(recursive: true);
    final before = await _readForm(form.shiftId, form.stage);
    await _write(folder, _formFile(form.stage), ShiftWorkDto.formToPhone(form));
    final kept = {for (final photo in form.photos) photo.file};
    await _delete(folder, [
      for (final photo in before?.photos ?? const <ShiftPhoto>[])
        if (!kept.contains(photo.file)) photo.file,
    ]);
  }

  @override
  Future<void> removeForm(String shiftId, ShiftStage stage) async {
    final folder = await _folderOf(shiftId);
    if (!await folder.exists()) return;
    final form = await _readForm(shiftId, stage);
    final work = await read(shiftId);
    await _delete(folder, [
      if (work?.stage == stage) ...[
        _workFile,
        for (final photo in work!.photos) photo.file,
      ],
      _formFile(stage),
      for (final photo in form?.photos ?? const <ShiftPhoto>[]) photo.file,
    ]);
    if (await folder.list().isEmpty) await folder.delete();
  }

  static Future<void> _delete(Directory folder, Iterable<String> names) async {
    for (final name in names.toSet()) {
      final file = File('${folder.path}/$name');
      if (await file.exists()) await file.delete();
    }
  }

  @override
  Future<String> keepPhoto(
    String shiftId, {
    required String id,
    required String filePath,
  }) async {
    final folder = await _folderOf(shiftId);
    await folder.create(recursive: true);
    final name = '$id.jpg';
    await File(filePath).copy('${folder.path}/$name');
    return name;
  }

  @override
  Future<ShiftWork?> read(String shiftId) async =>
      _read(await _folderOf(shiftId), _workFile, ShiftWorkDto.fromPhone);

  @override
  Future<void> add(ShiftWork work) async {
    final folder = await _folderOf(work.shiftId);
    await folder.create(recursive: true);
    await _write(folder, _workFile, ShiftWorkDto.toPhone(work));
  }

  @override
  Future<bool> update(ShiftWork work) async {
    final saved = await read(work.shiftId);
    if (saved?.requestId != work.requestId) return false;
    try {
      await _write(
        await _folderOf(work.shiftId),
        _workFile,
        ShiftWorkDto.toPhone(work),
      );
      return true;
    } on PathNotFoundException {
      // The session ended in between, and took the folder away.
      return false;
    }
  }

  /// Closing the app in the middle leaves the old file or the new one, never half
  /// of it.
  static Future<void> _write(
    Directory folder,
    String name,
    Map<String, Object?> map,
  ) async {
    final file = File('${folder.path}/$name.new');
    await file.writeAsString(jsonEncode(map), flush: true);
    await file.rename('${folder.path}/$name');
  }

  @override
  Future<String?> pathOf(ShiftWork work, ShiftPhoto photo) async {
    final file = File('${(await _folderOf(work.shiftId)).path}/${photo.file}');
    return await file.exists() ? file.path : null;
  }

  @override
  Future<void> remove(ShiftWork work) async {
    if ((await read(work.shiftId))?.requestId != work.requestId) return;
    await removeForm(work.shiftId, work.stage);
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
