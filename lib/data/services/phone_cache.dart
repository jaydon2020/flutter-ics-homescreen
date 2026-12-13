import 'dart:convert';
import 'dart:io';

import 'phone_data_limits.dart';

Directory? phoneDataDirectory() {
  final home = Platform.environment['HOME'];
  final data = Platform.environment['XDG_DATA_HOME'];
  final root = data != null && data.isNotEmpty
      ? data
      : home != null && home.isNotEmpty
          ? '$home/.local/share'
          : null;
  return root == null ? null : Directory('$root/flutter-ics-homescreen');
}

Future<void> _rejectSymlink(String path) async {
  if (await FileSystemEntity.type(path, followLinks: false) ==
      FileSystemEntityType.link) {
    throw FileSystemException('Refusing symlink in phone cache', path);
  }
}

Future<void> removeInterruptedPhoneCache(File file) async {
  final temporary = File('${file.path}.tmp');
  await _rejectSymlink(temporary.path);
  if (await temporary.exists()) await temporary.delete();
}

/// The former encrypted format cannot be read without its removed key service.
/// Leave it untouched until a successful phone sync replaces it atomically.
Future<String?> readPhoneCache(File file, int maximumBytes) async {
  await _rejectSymlink(file.parent.path);
  await _rejectSymlink(file.path);
  await removeInterruptedPhoneCache(file);
  if (!await file.exists()) return null;
  await _protect('700', file.parent.path);
  await _protect('600', file.path);
  final handle = await file.open();
  try {
    final prefix = ascii.decode(await handle.read(16), allowInvalid: true);
    if (prefix.startsWith('AGL-PHONE-CACHE:')) return null;
  } finally {
    await handle.close();
  }
  return readBoundedText(file, maximumBytes);
}

Future<void> _protect(String mode, String path) async {
  await _rejectSymlink(path);
  final result = await Process.run('chmod', [mode, path]);
  if (result.exitCode != 0) {
    throw FileSystemException('Cannot protect phone cache', path);
  }
}

/// Private, atomic JSON snapshots. At-rest encryption is a platform policy.
Future<void> writePhoneCache(File file, String source) async {
  await _rejectSymlink(file.parent.path);
  await _rejectSymlink(file.path);
  await file.parent.create(recursive: true);
  await _protect('700', file.parent.path);
  await removeInterruptedPhoneCache(file);
  final temporary = File('${file.path}.tmp');
  try {
    await temporary.create();
    await _protect('600', temporary.path);
    await temporary.writeAsString(source, flush: true);
    await _rejectSymlink(file.path);
    await temporary.rename(file.path);
  } finally {
    if (await FileSystemEntity.type(temporary.path, followLinks: false) ==
        FileSystemEntityType.file) {
      await temporary.delete();
    }
  }
}
