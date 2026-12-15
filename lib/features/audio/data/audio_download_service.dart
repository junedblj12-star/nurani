import 'dart:convert';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:nurani/features/audio/data/audio_source.dart';
import 'package:nurani/features/audio/domain/audio_models.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

enum NetworkConnectionKind {
  offline,
  wifi,
  mobileOrOther,
}

abstract class AudioConnectivityChecker {
  Future<NetworkConnectionKind> checkConnection();
}

class PlatformAudioConnectivityChecker implements AudioConnectivityChecker {
  const PlatformAudioConnectivityChecker();

  @override
  Future<NetworkConnectionKind> checkConnection() async {
    try {
      final results = await Connectivity().checkConnectivity();
      if (results.contains(ConnectivityResult.wifi) ||
          results.contains(ConnectivityResult.ethernet)) {
        return NetworkConnectionKind.wifi;
      }
      if (results.isEmpty || results.contains(ConnectivityResult.none)) {
        return NetworkConnectionKind.offline;
      }
      return NetworkConnectionKind.mobileOrOther;
    } catch (_) {
      return NetworkConnectionKind.offline;
    }
  }
}

/// Mengelola cache manifest JSON lokal per surah (supaya backend tidak dipanggil
/// berulang) dan unduhan file MP3 per surah di direktori privat aplikasi
/// (`getApplicationSupportDirectory()/audio_downloads`), tidak bisa diekspor.
class AudioDownloadService {
  AudioDownloadService({
    required this.audioSource,
    AudioConnectivityChecker? connectivityChecker,
    Dio? dio,
    Future<Directory> Function()? baseDirectoryProvider,
  })  : _connectivityChecker =
            connectivityChecker ?? const PlatformAudioConnectivityChecker(),
        _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 60),
              ),
            ),
        _baseDirectoryProvider =
            baseDirectoryProvider ?? getApplicationSupportDirectory;

  final AudioSource audioSource;
  final AudioConnectivityChecker _connectivityChecker;
  final Dio _dio;
  final Future<Directory> Function() _baseDirectoryProvider;

  Future<Directory> _manifestsDir() async {
    final base = await _baseDirectoryProvider();
    return Directory(p.join(base.path, 'audio_manifests'));
  }

  Future<Directory> _downloadsRootDir() async {
    final base = await _baseDirectoryProvider();
    return Directory(p.join(base.path, 'audio_downloads'));
  }

  Future<File> _manifestFile(int qariId, int surahId) async {
    final dir = await _manifestsDir();
    return File(p.join(dir.path, 'qari_${qariId}_surah_$surahId.json'));
  }

  Future<Directory> _surahDir(int qariId, int surahId) async {
    final root = await _downloadsRootDir();
    return Directory(p.join(root.path, 'qari_$qariId', 'surah_$surahId'));
  }

  Future<File> localAyahFile({
    required int qariId,
    required int surahId,
    required int ayahNumber,
  }) async {
    final dir = await _surahDir(qariId, surahId);
    final padded = ayahNumber.toString().padLeft(3, '0');
    return File(p.join(dir.path, '$padded.mp3'));
  }

  /// Memuat manifest lokal jika sudah pernah di-cache; bila belum, ambil dari
  /// `AudioSource` (backend) lalu simpan ke manifest JSON lokal.
  Future<SurahAudioManifest> getOrFetchManifest({
    required int qariId,
    required int surahId,
    CancelToken? cancelToken,
  }) async {
    final file = await _manifestFile(qariId, surahId);
    if (await file.exists()) {
      try {
        final raw = await file.readAsString();
        return SurahAudioManifest.fromJson(
          jsonDecode(raw) as Map<String, dynamic>,
        );
      } catch (_) {
        // Manifest rusak: ambil ulang dari sumber.
      }
    }

    final connection = await _connectivityChecker.checkConnection();
    if (connection == NetworkConnectionKind.offline) {
      throw const AudioSourceException(
        AudioPlaybackErrorCode.offlineNotDownloaded,
        'Perangkat offline dan manifest surah belum tersedia.',
      );
    }

    final manifest = await audioSource.fetchSurahManifest(
      qariId: qariId,
      surahId: surahId,
      cancelToken: cancelToken,
    );
    await file.parent.create(recursive: true);
    await file.writeAsString(jsonEncode(manifest.toJson()));
    return manifest;
  }

  Future<File?> findExistingLocalAyahFile({
    required int qariId,
    required int surahId,
    required int ayahNumber,
  }) async {
    final file = await localAyahFile(
      qariId: qariId,
      surahId: surahId,
      ayahNumber: ayahNumber,
    );
    if (await file.exists() && await file.length() > 0) {
      return file;
    }
    return null;
  }

  Future<bool> isSurahDownloaded({
    required int qariId,
    required int surahId,
    required int expectedAyahCount,
  }) async {
    final dir = await _surahDir(qariId, surahId);
    if (!await dir.exists()) return false;
    var count = 0;
    await for (final entity in dir.list()) {
      if (entity is File && entity.path.endsWith('.mp3')) {
        if (await entity.length() > 0) count++;
      }
    }
    return count >= expectedAyahCount && expectedAyahCount > 0;
  }

  Future<NetworkConnectionKind> checkConnection() =>
      _connectivityChecker.checkConnection();

  /// Mengunduh seluruh ayat satu surah ke penyimpanan privat aplikasi dengan
  /// progres per ayat dan dukungan pembatalan (`CancelToken`).
  Future<void> downloadSurah({
    required int qariId,
    required int surahId,
    required bool wifiOnly,
    required void Function(SurahDownloadProgress progress) onProgress,
    CancelToken? cancelToken,
  }) async {
    final conn = await _connectivityChecker.checkConnection();
    if (conn == NetworkConnectionKind.offline) {
      throw const AudioSourceException(
        AudioPlaybackErrorCode.offlineNotDownloaded,
        'Tidak ada koneksi internet untuk mengunduh surah.',
      );
    }
    if (wifiOnly && conn != NetworkConnectionKind.wifi) {
      throw const AudioSourceException(
        AudioPlaybackErrorCode.wifiRequiredForDownload,
        'Opsi unduh hanya lewat Wi-Fi sedang aktif.',
      );
    }

    final manifest = await getOrFetchManifest(
      qariId: qariId,
      surahId: surahId,
      cancelToken: cancelToken,
    );

    final surahDir = await _surahDir(qariId, surahId);
    await surahDir.create(recursive: true);

    final total = manifest.ayahs.length;
    onProgress(
      SurahDownloadProgress(
        qariId: qariId,
        surahId: surahId,
        completedAyahs: 0,
        totalAyahs: total,
      ),
    );

    var completed = 0;
    for (final ayah in manifest.ayahs) {
      if (cancelToken?.isCancelled ?? false) {
        throw DioException.requestCancelled(
          requestOptions: RequestOptions(path: ayah.url),
          reason: 'Unduhan dibatalkan pengguna.',
        );
      }

      final target = await localAyahFile(
        qariId: qariId,
        surahId: surahId,
        ayahNumber: ayah.ayahNumber,
      );
      if (!await target.exists() || await target.length() == 0) {
        final tmpFile = File('${target.path}.part');
        try {
          await _dio.download(
            ayah.url,
            tmpFile.path,
            cancelToken: cancelToken,
          );
          if (await tmpFile.exists()) {
            await tmpFile.rename(target.path);
          }
        } catch (_) {
          if (await tmpFile.exists()) {
            await tmpFile.delete();
          }
          rethrow;
        }
      }
      completed++;
      onProgress(
        SurahDownloadProgress(
          qariId: qariId,
          surahId: surahId,
          completedAyahs: completed,
          totalAyahs: total,
        ),
      );
    }
  }

  /// Mendaftar semua surah terunduh beserta jumlah ayat dan total byte.
  Future<List<DownloadedSurahInfo>> listDownloadedSurahs() async {
    final root = await _downloadsRootDir();
    if (!await root.exists()) return const [];

    final items = <DownloadedSurahInfo>[];
    final qariRegex = RegExp(r'^qari_(\d+)$');
    final surahRegex = RegExp(r'^surah_(\d+)$');

    await for (final qariEntity in root.list()) {
      if (qariEntity is! Directory) continue;
      final qMatch = qariRegex.firstMatch(p.basename(qariEntity.path));
      if (qMatch == null) continue;
      final qariId = int.parse(qMatch.group(1)!);

      await for (final surahEntity in qariEntity.list()) {
        if (surahEntity is! Directory) continue;
        final sMatch = surahRegex.firstMatch(p.basename(surahEntity.path));
        if (sMatch == null) continue;
        final surahId = int.parse(sMatch.group(1)!);

        var count = 0;
        var totalBytes = 0;
        await for (final file in surahEntity.list()) {
          if (file is File && file.path.endsWith('.mp3')) {
            final len = await file.length();
            if (len > 0) {
              count++;
              totalBytes += len;
            }
          }
        }
        if (count > 0) {
          items.add(
            DownloadedSurahInfo(
              qariId: qariId,
              surahId: surahId,
              ayahCount: count,
              totalBytes: totalBytes,
            ),
          );
        }
      }
    }

    items.sort((a, b) {
      final qCmp = a.qariId.compareTo(b.qariId);
      if (qCmp != 0) return qCmp;
      return a.surahId.compareTo(b.surahId);
    });
    return items;
  }

  Future<void> deleteDownloadedSurah({
    required int qariId,
    required int surahId,
  }) async {
    final dir = await _surahDir(qariId, surahId);
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  }

  Future<void> deleteAllDownloads() async {
    final root = await _downloadsRootDir();
    if (await root.exists()) {
      await root.delete(recursive: true);
    }
  }
}
