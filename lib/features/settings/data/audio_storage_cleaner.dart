import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Menghapus direktori unduhan audio murottal lokal (P-03 Data, dipakai penuh di M9).
class AudioStorageCleaner {
  AudioStorageCleaner({
    Future<Directory> Function()? directoryProvider,
  }) : _directoryProvider = directoryProvider ?? getApplicationSupportDirectory;

  final Future<Directory> Function() _directoryProvider;

  Future<int> clearDownloadedAudio() async {
    try {
      final baseDir = await _directoryProvider();
      final audioDir = Directory(p.join(baseDir.path, 'audio_downloads'));
      if (!await audioDir.exists()) return 0;
      var deletedFiles = 0;
      await for (final entity in audioDir.list(recursive: true)) {
        if (entity is File) deletedFiles++;
      }
      await audioDir.delete(recursive: true);
      return deletedFiles;
    } catch (_) {
      return 0;
    }
  }
}
