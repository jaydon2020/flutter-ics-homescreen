import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';

import 'phone_data_limits.dart';

const _header = 'AGL-PHONE-CACHE:1:';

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

Future<bool> _isEncrypted(File file) async {
  final handle = await file.open();
  try {
    return ascii
        .decode(await handle.read(_header.length), allowInvalid: true)
        .startsWith('AGL-PHONE-CACHE:');
  } finally {
    await handle.close();
  }
}

class PhoneCacheUnavailable implements Exception {
  const PhoneCacheUnavailable();
  @override
  String toString() =>
      'Secure phone storage is unavailable. Unlock the system keyring to save phone data.';
}

/// The key lives in the user's Secret Service, never alongside cached phone data.
/// A single flight and a file lock prevent competing MAP/PBAP key creation.
class _PhoneCacheKey {
  static Future<List<int>>? _pending;
  static DateTime? _retryAfter;
  static Future<List<int>> get() {
    if (_pending == null ||
        (_retryAfter != null && DateTime.now().isAfter(_retryAfter!))) {
      _retryAfter = null;
      _pending = _load().catchError((Object error) {
        // Avoid reopening a locked keyring for every synchronization batch.
        _retryAfter = DateTime.now().add(const Duration(seconds: 30));
        throw const PhoneCacheUnavailable();
      });
    }
    return _pending!;
  }

  static const _attributes = [
    'application',
    'flutter-ics-homescreen',
    'purpose',
    'phone-cache-v1'
  ];

  static Future<String> _tool(List<String> arguments, {String? input}) async {
    final process = await Process.start('secret-tool', arguments);
    final output = process.stdout.transform(utf8.decoder).join();
    // Drain stderr without including service output (which can contain secrets) in logs.
    final errors = process.stderr.drain<void>();
    try {
      return await (() async {
        if (input != null) process.stdin.write(input);
        await process.stdin.close();
        final exit = await process.exitCode;
        final value = await output;
        await errors;
        if (exit != 0 &&
            !(arguments.first == 'lookup' && exit == 1 && value.isEmpty)) {
          throw const PhoneCacheUnavailable();
        }
        return value.trim();
      })()
          .timeout(const Duration(seconds: 10));
    } finally {
      process.kill();
    }
  }

  static Future<List<int>> _load() async {
    final directory = phoneDataDirectory();
    if (directory == null) throw const PhoneCacheUnavailable();
    await directory.create(recursive: true);
    await _protect('700', directory.path);
    final lockFile = File('${directory.path}/.phone-cache-key.lock');
    final lock = await lockFile.open(mode: FileMode.append);
    try {
      await _protect('600', lockFile.path);
      await lock.lock(FileLock.blockingExclusive);
      var encoded = await _tool(['lookup', ..._attributes]);
      if (encoded.isEmpty) {
        // A missing/locked key must never replace the key for existing ciphertext.
        await for (final entry
            in directory.list(recursive: true, followLinks: false)) {
          if (entry is! File || !entry.path.endsWith('.json')) continue;
          if (await _isEncrypted(entry)) throw const PhoneCacheUnavailable();
        }
        encoded = base64Encode(
            await (await AesGcm.with256bits().newSecretKey()).extractBytes());
        await _tool(
            ['store', '--label=AGL phone cache encryption key', ..._attributes],
            input: encoded);
        // Do not use a key the service did not persist successfully.
        if (await _tool(['lookup', ..._attributes]) != encoded) {
          throw const PhoneCacheUnavailable();
        }
      }
      final key = base64Decode(encoded);
      if (key.length != 32) throw const PhoneCacheUnavailable();
      return key;
    } finally {
      await lock.close();
    }
  }
}

Future<void> _rejectSymlink(String path) async {
  if (await FileSystemEntity.type(path, followLinks: false) ==
      FileSystemEntityType.link) {
    throw FileSystemException('Refusing symlink in phone cache', path);
  }
}

Future<void> _protect(String mode, String path) async {
  await _rejectSymlink(path);
  final result = await Process.run('chmod', [mode, path]);
  if (result.exitCode != 0) throw const PhoneCacheUnavailable();
}

Future<String> _encrypt((String, List<int>, String) input) async {
  final box = await AesGcm.with256bits().encrypt(utf8.encode(input.$1),
      secretKey: SecretKey(input.$2), aad: utf8.encode('$_header${input.$3}'));
  return '$_header${base64Encode(box.concatenation())}';
}

Future<String> _decrypt((String, List<int>, String) input) async {
  final bytes = base64Decode(input.$1.substring(_header.length));
  final box =
      SecretBox.fromConcatenation(bytes, nonceLength: 12, macLength: 16);
  final clear = await AesGcm.with256bits().decrypt(box,
      secretKey: SecretKey(input.$2), aad: utf8.encode('$_header${input.$3}'));
  return utf8.decode(clear);
}

/// Authenticated encryption, with the cache type/phone bound as associated data.
/// Inject a test key provider for hermetic tests; production uses Secret Service.
class EncryptedPhoneCache {
  const EncryptedPhoneCache({this.keyProvider = _PhoneCacheKey.get});
  final Future<List<int>> Function() keyProvider;

  Future<void> cleanInterrupted(File file) async {
    final temporary = File('${file.path}.tmp');
    await _rejectSymlink(temporary.path);
    if (await temporary.exists()) await temporary.delete();
  }

  Future<void> migrate(File file, int maximumBytes, String context) async {
    await cleanInterrupted(file);
    if (!await file.exists()) return;
    if (!await _isEncrypted(file)) {
      try {
        await read(file, maximumBytes, context);
      } catch (_) {
        if (await file.exists()) await file.delete();
        rethrow;
      }
    }
  }

  Future<String> read(File file, int maximumBytes, String context) async {
    await _rejectSymlink(file.parent.path);
    await _rejectSymlink(file.path);
    await cleanInterrupted(file);
    final source = await readBoundedText(
        file, ((maximumBytes + 30) * 4 ~/ 3) + _header.length + 4);
    if (source.startsWith(_header)) {
      final clear =
          await compute(_decrypt, (source, await keyProvider(), context));
      if (utf8.encode(clear).length > maximumBytes) {
        throw const FormatException('Phone cache exceeds its size limit');
      }
      return clear;
    }
    if (source.startsWith('AGL-PHONE-CACHE:')) {
      throw const FormatException('Unsupported encrypted cache version');
    }
    // Migrate before returning any legacy data. If secure migration is impossible,
    // remove the old plaintext cache; the phone can supply a new snapshot later.
    try {
      if (utf8.encode(source).length > maximumBytes) {
        throw const FormatException('Phone cache exceeds its size limit');
      }
      await write(file, source, context);
      return source;
    } catch (_) {
      if (await file.exists()) await file.delete();
      rethrow;
    }
  }

  Future<void> write(File file, String source, String context) async {
    await _rejectSymlink(file.parent.path);
    await _rejectSymlink(file.path);
    await cleanInterrupted(file);
    // Encrypt away from the UI isolate, and before creating a temporary file.
    final encrypted =
        await compute(_encrypt, (source, await keyProvider(), context));
    await file.parent.create(recursive: true);
    await _protect('700', file.parent.path);
    final temporary = File('${file.path}.tmp');
    try {
      await temporary.create();
      await _protect('600', temporary.path);
      await temporary.writeAsString(encrypted, flush: true);
      await _rejectSymlink(file.path);
      await temporary.rename(file.path);
    } finally {
      if (await FileSystemEntity.type(temporary.path, followLinks: false) ==
          FileSystemEntityType.file) {
        await temporary.delete();
      }
    }
  }
}
