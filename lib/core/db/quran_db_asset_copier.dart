import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

const String kQuranDbAssetPath = 'assets/data/quran.db';
const String kQuranDbChecksumAssetPath = 'assets/data/quran.db.sha256';
const String kQuranDbFileName = 'quran.db';
const String kQuranDbChecksumFileName = 'quran.db.sha256';

/// Menyalin database `quran.db` bawaan dari aset aplikasi ke penyimpanan lokal
/// saat install pertama (atau saat checksum aset berubah karena pembaruan app).
class QuranDbAssetCopier {
  QuranDbAssetCopier({
    AssetBundle? assetBundle,
    Future<Directory> Function()? directoryProvider,
  })  : _assetBundle = assetBundle ?? rootBundle,
        _directoryProvider = directoryProvider ?? getApplicationSupportDirectory;

  final AssetBundle _assetBundle;
  final Future<Directory> Function() _directoryProvider;

  /// Memastikan `quran.db` sudah tersalin di direktori penyimpanan aplikasi.
  ///
  /// Mengembalikan [QuranDbCopyResult] yang menyertakan [File] database tujuan
  /// dan penanda apakah proses penyalinan baru saja dilakukan.
  Future<QuranDbCopyResult> ensureCopied({bool force = false}) async {
    final baseDir = await _directoryProvider();
    final dbDir = Directory(p.join(baseDir.path, 'databases'));
    if (!await dbDir.exists()) {
      await dbDir.create(recursive: true);
    }

    final dbFile = File(p.join(dbDir.path, kQuranDbFileName));
    final markerFile = File(p.join(dbDir.path, kQuranDbChecksumFileName));
    final expectedSha256 =
        (await _assetBundle.loadString(kQuranDbChecksumAssetPath)).trim();

    if (!force && await dbFile.exists() && await markerFile.exists()) {
      final installedSha256 = (await markerFile.readAsString()).trim();
      if (installedSha256 == expectedSha256 && await dbFile.length() > 0) {
        return QuranDbCopyResult(
          file: dbFile,
          copied: false,
          sha256: expectedSha256,
        );
      }
    }

    final byteData = await _assetBundle.load(kQuranDbAssetPath);
    final bytes = byteData.buffer.asUint8List(
      byteData.offsetInBytes,
      byteData.lengthInBytes,
    );

    final tempFile = File('${dbFile.path}.tmp');
    await tempFile.writeAsBytes(bytes, flush: true);
    if (await dbFile.exists()) {
      await dbFile.delete();
    }
    await tempFile.rename(dbFile.path);
    await markerFile.writeAsString('$expectedSha256\n', flush: true);

    return QuranDbCopyResult(
      file: dbFile,
      copied: true,
      sha256: expectedSha256,
    );
  }
}

class QuranDbCopyResult {
  const QuranDbCopyResult({
    required this.file,
    required this.copied,
    required this.sha256,
  });

  final File file;
  final bool copied;
  final String sha256;
}
