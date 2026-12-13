import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

const maxPhonebookBytes = 16 * 1024 * 1024;
const maxContactCacheBytes = 64 * 1024 * 1024;
const maxRecentCalls = 5000;
const maxContactPhotoBytes = 128 * 1024;
const maxMessagesPerFolder = 100;
const maxMessageSyncTime = Duration(seconds: 30);
const maxMessageBytes = 1024 * 1024;
const maxMessageBodyBytes = 8 * 1024 * 1024;
const maxMessageCacheBytes = 16 * 1024 * 1024;
const maxCachedMessages = 1000;

Future<String> readBoundedText(File file, int maxBytes) async {
  if (await file.length() > maxBytes) {
    throw FileSystemException(
        'File exceeds the supported size limit', file.path);
  }
  final bytes = BytesBuilder(copy: false);
  await for (final chunk in file.openRead()) {
    if (bytes.length + chunk.length > maxBytes) {
      throw FileSystemException(
          'File exceeds the supported size limit', file.path);
    }
    bytes.add(chunk);
  }
  return utf8.decode(bytes.takeBytes(), allowMalformed: true);
}
