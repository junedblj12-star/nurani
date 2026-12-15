import 'package:dio/dio.dart';
import 'package:nurani/features/audio/domain/audio_models.dart';

class AudioSourceException implements Exception {
  const AudioSourceException(this.code, [this.message = '']);

  final AudioPlaybackErrorCode code;
  final String message;

  @override
  String toString() => 'AudioSourceException($code: $message)';
}

/// Kontrak abstrak sumber daftar audio murottal (PRD Q-08).
/// Memudahkan penggantian sumber tanpa mengubah lapisan UI.
abstract class AudioSource {
  String get sourceName;

  Future<SurahAudioManifest> fetchSurahManifest({
    required int qariId,
    required int surahId,
    CancelToken? cancelToken,
  });
}

/// Sumber audio utama memakai backend Cloudflare Worker Nurani yang memegang
/// kredensial OAuth2 Quran Foundation secara aman di server.
class QuranFoundationBackendAudioSource implements AudioSource {
  QuranFoundationBackendAudioSource({
    String? backendBaseUrl,
    Dio? dio,
  })  : _backendBaseUrl = (backendBaseUrl ?? kDefaultAudioBackendUrl)
            .trim()
            .replaceAll(RegExp(r'/+$'), ''),
        _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 12),
                receiveTimeout: const Duration(seconds: 20),
              ),
            );

  final String _backendBaseUrl;
  final Dio _dio;

  @override
  String get sourceName => kDefaultAudioSourceName;

  @override
  Future<SurahAudioManifest> fetchSurahManifest({
    required int qariId,
    required int surahId,
    CancelToken? cancelToken,
  }) async {
    if (_backendBaseUrl.isEmpty) {
      throw const AudioSourceException(
        AudioPlaybackErrorCode.backendNotConfigured,
        'NURANI_AUDIO_BACKEND_URL belum dikonfigurasi.',
      );
    }

    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '$_backendBaseUrl/recitations/$qariId/surah/$surahId',
        cancelToken: cancelToken,
      );
      final data = response.data;
      if (data == null) {
        throw const AudioSourceException(
          AudioPlaybackErrorCode.playbackFailed,
          'Respons manifest audio kosong.',
        );
      }
      return SurahAudioManifest.fromJson(data);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.unknown) {
        throw AudioSourceException(
          AudioPlaybackErrorCode.offlineNotDownloaded,
          e.message ?? 'Tidak ada koneksi internet.',
        );
      }
      throw AudioSourceException(
        AudioPlaybackErrorCode.playbackFailed,
        e.message ?? 'Gagal mengambil manifest audio.',
      );
    }
  }
}
