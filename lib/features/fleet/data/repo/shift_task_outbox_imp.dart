import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:gebha_driver/features/fleet/data/model/shift_task_dto.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_task.dart';
import 'package:gebha_driver/features/fleet/domain/repo/shift_task_outbox_interface.dart';
import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';

/// In the folder of the shift of `DeviceShiftOutbox`: one file for each task,
/// one for the expense being filled in, and the photos beside them.
@LazySingleton(as: ShiftTaskOutbox)
class DeviceShiftTaskOutbox implements ShiftTaskOutbox {
  DeviceShiftTaskOutbox();

  static const String _draftFile = 'expense_draft.json';
  static const String _taskPrefix = 'task_';

  /// One write after another, so that files keep the order of the tasks.
  int _last = 0;

  /// The app's own folder, as `DeviceShiftOutbox` has it.
  @protected
  Future<Directory> home() => getApplicationSupportDirectory();

  Future<Directory> _folderOf(String shiftId) async =>
      Directory('${(await home()).path}/fleet_outbox/$shiftId');

  /// Null when the file is broken, which must not stop the others.
  static Future<Map<String, dynamic>?> _read(File file) async {
    try {
      return jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    } catch (error, stackTrace) {
      if (error is FileSystemException) rethrow;
      log('a task file is broken', error: error, stackTrace: stackTrace);
      return null;
    }
  }

  static Future<void> _write(File file, Map<String, Object?> map) async {
    final next = File('${file.path}.new');
    await next.writeAsString(jsonEncode(map), flush: true);
    await next.rename(file.path);
  }

  /// The files of the tasks, named by when they were added.
  Future<List<File>> _files(String shiftId) async {
    final folder = await _folderOf(shiftId);
    if (!await folder.exists()) return [];
    final files = [
      await for (final entry in folder.list())
        if (entry is File &&
            entry.uri.pathSegments.last.startsWith(_taskPrefix) &&
            entry.path.endsWith('.json'))
          entry,
    ];
    return files..sort(
      (a, b) => a.uri.pathSegments.last.compareTo(b.uri.pathSegments.last),
    );
  }

  Future<File?> _fileOf(ShiftTask task) async {
    for (final file in await _files(task.shiftId)) {
      if (file.path.endsWith('_${task.requestId}.json')) return file;
    }
    return null;
  }

  @override
  Future<List<ShiftTask>> readAll(String shiftId) async => [
    for (final file in await _files(shiftId))
      if (await _read(file) case final map?) ShiftTaskDto.fromPhone(map),
  ];

  @override
  Future<void> add(ShiftTask task) async {
    final folder = await _folderOf(task.shiftId);
    await folder.create(recursive: true);
    final now = DateTime.now().microsecondsSinceEpoch;
    _last = now > _last ? now : _last + 1;
    await _write(
      File('${folder.path}/$_taskPrefix${_last}_${task.requestId}.json'),
      ShiftTaskDto.toPhone(task),
    );
  }

  @override
  Future<bool> update(ShiftTask task) async {
    final file = await _fileOf(task);
    if (file == null) return false;
    try {
      await _write(file, ShiftTaskDto.toPhone(task));
      return true;
    } on PathNotFoundException {
      // The session ended in between, and took the folder away.
      return false;
    }
  }

  @override
  Future<void> remove(ShiftTask task) async {
    final file = await _fileOf(task);
    if (file == null) return;
    await file.delete();
    final folder = await _folderOf(task.shiftId);
    for (final photo in task.photos) {
      final saved = File('${folder.path}/${photo.file}');
      if (await saved.exists()) await saved.delete();
    }
  }

  @override
  Future<ExpenseDraft> readDraft(String shiftId) async {
    final folder = await _folderOf(shiftId);
    final file = File('${folder.path}/$_draftFile');
    final empty = ExpenseDraft(folder: folder.path);
    if (!await file.exists()) return empty;
    final map = await _read(file);
    if (map == null) return empty;
    final draft = ShiftTaskDto.draftFromPhone(map, folder: folder.path);
    return draft.copyWith(
      photos: [
        for (final photo in draft.photos)
          if (await File('${folder.path}/${photo.file}').exists()) photo,
      ],
    );
  }

  @override
  Future<void> saveDraft(String shiftId, ExpenseDraft draft) async {
    final folder = await _folderOf(shiftId);
    await folder.create(recursive: true);
    await _write(
      File('${folder.path}/$_draftFile'),
      ShiftTaskDto.draftToPhone(draft),
    );
  }

  @override
  Future<void> clearDraft(String shiftId) async {
    final file = File('${(await _folderOf(shiftId)).path}/$_draftFile');
    if (await file.exists()) await file.delete();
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
  Future<String?> pathOf(String shiftId, TaskPhoto photo) async {
    final file = File('${(await _folderOf(shiftId)).path}/${photo.file}');
    return await file.exists() ? file.path : null;
  }
}
