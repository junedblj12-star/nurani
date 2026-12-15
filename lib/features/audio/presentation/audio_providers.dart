import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nurani/features/audio/data/audio_download_service.dart';
import 'package:nurani/features/audio/data/audio_source.dart';
import 'package:nurani/features/audio/data/murottal_audio_engine.dart';
import 'package:nurani/features/audio/domain/audio_models.dart';
import 'package:nurani/features/settings/presentation/preferences_providers.dart';

final audioSourceProvider = Provider<AudioSource>(
  (ref) => QuranFoundationBackendAudioSource(),
);

final audioDownloadServiceProvider = Provider<AudioDownloadService>(
  (ref) => AudioDownloadService(
    audioSource: ref.watch(audioSourceProvider),
  ),
);

final murottalAudioEngineProvider = Provider<MurottalAudioEngine>((ref) {
  final engine = JustAudioMurottalEngine();
  ref.onDispose(engine.dispose);
  return engine;
});

final audioPreferencesControllerProvider =
    NotifierProvider<AudioPreferencesController, AudioPreferences>(
  AudioPreferencesController.new,
);

class AudioPreferencesController extends Notifier<AudioPreferences> {
  @override
  AudioPreferences build() {
    final repo = ref.watch(preferencesRepositoryProvider);
    return repo?.loadAudioPreferences() ?? const AudioPreferences();
  }

  Future<void> setQariId(int qariId) async {
    final next = state.copyWith(qariId: qariId);
    state = next;
    await ref.read(preferencesRepositoryProvider)?.saveAudioPreferences(next);
  }

  Future<void> setWifiOnlyDownload(bool wifiOnly) async {
    final next = state.copyWith(wifiOnlyDownload: wifiOnly);
    state = next;
    await ref.read(preferencesRepositoryProvider)?.saveAudioPreferences(next);
  }
}

class _DownloadRevisionNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state = state + 1;
}

final downloadedSurahsRevisionProvider =
    NotifierProvider<_DownloadRevisionNotifier, int>(
  _DownloadRevisionNotifier.new,
);

final downloadedSurahsProvider = FutureProvider<List<DownloadedSurahInfo>>(
  (ref) async {
    ref.watch(downloadedSurahsRevisionProvider);
    final service = ref.watch(audioDownloadServiceProvider);
    return service.listDownloadedSurahs();
  },
);

final audioDownloadControllerProvider = NotifierProvider<
    AudioDownloadController, Map<String, SurahDownloadProgress>>(
  AudioDownloadController.new,
);

class AudioDownloadController
    extends Notifier<Map<String, SurahDownloadProgress>> {
  final Map<String, CancelToken> _cancelTokens = {};

  static String keyFor(int qariId, int surahId) => '${qariId}_$surahId';

  @override
  Map<String, SurahDownloadProgress> build() {
    ref.onDispose(() {
      for (final token in _cancelTokens.values) {
        if (!token.isCancelled) token.cancel();
      }
      _cancelTokens.clear();
    });
    return const {};
  }

  Future<AudioPlaybackErrorCode?> downloadSurah({
    required int qariId,
    required int surahId,
  }) async {
    final key = keyFor(qariId, surahId);
    if (_cancelTokens.containsKey(key)) return null;

    final token = CancelToken();
    _cancelTokens[key] = token;
    final prefs = ref.read(audioPreferencesControllerProvider);
    final service = ref.read(audioDownloadServiceProvider);

    try {
      await service.downloadSurah(
        qariId: qariId,
        surahId: surahId,
        wifiOnly: prefs.wifiOnlyDownload,
        cancelToken: token,
        onProgress: (progress) {
          state = {...state, key: progress};
        },
      );
      ref.read(downloadedSurahsRevisionProvider.notifier).bump();
      return null;
    } on AudioSourceException catch (e) {
      return e.code;
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) {
        return null;
      }
      return AudioPlaybackErrorCode.playbackFailed;
    } catch (_) {
      return AudioPlaybackErrorCode.playbackFailed;
    } finally {
      _cancelTokens.remove(key);
      final updated = Map<String, SurahDownloadProgress>.from(state)
        ..remove(key);
      state = updated;
    }
  }

  void cancelDownload({required int qariId, required int surahId}) {
    final key = keyFor(qariId, surahId);
    final token = _cancelTokens.remove(key);
    if (token != null && !token.isCancelled) {
      token.cancel('Dibatalkan pengguna');
    }
    final updated = Map<String, SurahDownloadProgress>.from(state)..remove(key);
    state = updated;
  }

  Future<void> deleteSurah({required int qariId, required int surahId}) async {
    await ref
        .read(audioDownloadServiceProvider)
        .deleteDownloadedSurah(qariId: qariId, surahId: surahId);
    ref.read(downloadedSurahsRevisionProvider.notifier).bump();
  }

  Future<void> deleteAll() async {
    await ref.read(audioDownloadServiceProvider).deleteAllDownloads();
    ref.read(downloadedSurahsRevisionProvider.notifier).bump();
  }
}

final audioPlayerControllerProvider =
    NotifierProvider<AudioPlayerController, AudioPlaybackState>(
  AudioPlayerController.new,
);

/// Pengendali utama pemutaran murottal per ayat (Q-08):
/// - Memutar file lokal otomatis bila surah sudah diunduh (jalan di mode pesawat)
/// - Stream online via manifest JSON ter-cache bila belum diunduh
/// - Lanjut otomatis antar ayat, mode ulang 1/3/5/7× & rentang ayat
/// - Jeda otomatis saat adzan, panggilan telepon, atau earphone dicabut.
class AudioPlayerController extends Notifier<AudioPlaybackState> {
  StreamSubscription<void>? _completedSub;
  StreamSubscription<void>? _interruptedSub;
  SurahAudioManifest? _activeManifest;

  @override
  AudioPlaybackState build() {
    final engine = ref.watch(murottalAudioEngineProvider);
    final prefs = ref.watch(audioPreferencesControllerProvider);

    _completedSub?.cancel();
    _completedSub = engine.onTrackCompleted.listen((_) {
      unawaited(_handleTrackCompleted());
    });

    _interruptedSub?.cancel();
    _interruptedSub = engine.onAudioInterrupted.listen((_) {
      if (state.status == AudioPlaybackStatus.playing) {
        state = state.copyWith(status: AudioPlaybackStatus.paused);
      }
    });

    ref.onDispose(() {
      _completedSub?.cancel();
      _interruptedSub?.cancel();
    });

    return AudioPlaybackState(qari: prefs.qari);
  }

  Future<void> playSurahAyah({
    required int surahId,
    required String surahName,
    required int ayahNumber,
    required int totalAyahs,
    int repeatIndex = 1,
  }) async {
    final prefs = ref.read(audioPreferencesControllerProvider);
    final qari = prefs.qari;
    final downloadService = ref.read(audioDownloadServiceProvider);
    final engine = ref.read(murottalAudioEngineProvider);

    state = state.copyWith(
      status: AudioPlaybackStatus.loading,
      surahId: surahId,
      surahName: surahName,
      currentAyah: ayahNumber,
      totalAyahs: totalAyahs,
      qari: qari,
      currentRepeatIndex: repeatIndex,
      clearError: true,
    );

    try {
      // 1. Cek file unduhan lokal terlebih dahulu (jalan penuh di mode pesawat!).
      final localFile = await downloadService.findExistingLocalAyahFile(
        qariId: qari.id,
        surahId: surahId,
        ayahNumber: ayahNumber,
      );
      if (localFile != null) {
        await engine.playFile(
          localFile.path,
          title: '$surahName : $ayahNumber',
          artist: qari.name,
        );
        state = state.copyWith(
          status: AudioPlaybackStatus.playing,
          isPlayingOfflineFile: true,
          sourceName: kDefaultAudioSourceName,
          clearError: true,
        );
        return;
      }

      // 2. Belum diunduh: cek koneksi & muat manifest JSON (lokal/backend).
      final conn = await downloadService.checkConnection();
      if (conn == NetworkConnectionKind.offline) {
        state = state.copyWith(
          status: AudioPlaybackStatus.error,
          isPlayingOfflineFile: false,
          errorCode: AudioPlaybackErrorCode.offlineNotDownloaded,
        );
        return;
      }

      final manifest = (_activeManifest != null &&
              _activeManifest!.qariId == qari.id &&
              _activeManifest!.surahId == surahId)
          ? _activeManifest!
          : await downloadService.getOrFetchManifest(
              qariId: qari.id,
              surahId: surahId,
            );
      _activeManifest = manifest;

      final entry = manifest.entryForAyah(ayahNumber);
      if (entry == null || entry.url.isEmpty) {
        state = state.copyWith(
          status: AudioPlaybackStatus.error,
          errorCode: AudioPlaybackErrorCode.playbackFailed,
        );
        return;
      }

      await engine.playUrl(
        entry.url,
        title: '$surahName : $ayahNumber',
        artist: manifest.qariName,
      );
      state = state.copyWith(
        status: AudioPlaybackStatus.playing,
        isPlayingOfflineFile: false,
        sourceName: manifest.sourceName,
        clearError: true,
      );
    } on AudioSourceException catch (e) {
      state = state.copyWith(
        status: AudioPlaybackStatus.error,
        isPlayingOfflineFile: false,
        errorCode: e.code,
      );
    } catch (_) {
      state = state.copyWith(
        status: AudioPlaybackStatus.error,
        isPlayingOfflineFile: false,
        errorCode: AudioPlaybackErrorCode.playbackFailed,
      );
    }
  }

  Future<void> _handleTrackCompleted() async {
    if (state.status != AudioPlaybackStatus.playing) return;
    final surahId = state.surahId;
    final surahName = state.surahName;
    final currentAyah = state.currentAyah;
    final totalAyahs = state.totalAyahs;
    if (surahId == null ||
        surahName == null ||
        currentAyah == null ||
        totalAyahs == null) {
      return;
    }

    final step = computeNextPlaybackStep(
      currentAyah: currentAyah,
      totalAyahs: totalAyahs,
      currentRepeatIndex: state.currentRepeatIndex,
      repeatConfig: state.repeatConfig,
    );
    if (step.shouldStop || step.nextAyah == null) {
      await stop();
      return;
    }

    await playSurahAyah(
      surahId: surahId,
      surahName: surahName,
      ayahNumber: step.nextAyah!,
      totalAyahs: totalAyahs,
      repeatIndex: step.nextRepeatIndex,
    );
  }

  Future<void> togglePlayPause() async {
    final engine = ref.read(murottalAudioEngineProvider);
    if (state.status == AudioPlaybackStatus.playing) {
      await engine.pause();
      state = state.copyWith(status: AudioPlaybackStatus.paused);
    } else if (state.status == AudioPlaybackStatus.paused) {
      await engine.resume();
      state = state.copyWith(status: AudioPlaybackStatus.playing);
    } else if (state.surahId != null &&
        state.surahName != null &&
        state.currentAyah != null &&
        state.totalAyahs != null) {
      await playSurahAyah(
        surahId: state.surahId!,
        surahName: state.surahName!,
        ayahNumber: state.currentAyah!,
        totalAyahs: state.totalAyahs!,
      );
    }
  }

  /// Dipanggil saat notifikasi adzan aktif atau audio focus terinterupsi.
  Future<void> pauseForAdzan() async {
    if (state.status != AudioPlaybackStatus.playing) return;
    await ref.read(murottalAudioEngineProvider).pause();
    state = state.copyWith(status: AudioPlaybackStatus.paused);
  }

  Future<void> playNextAyah() async {
    final surahId = state.surahId;
    final surahName = state.surahName;
    final currentAyah = state.currentAyah;
    final totalAyahs = state.totalAyahs;
    if (surahId == null ||
        surahName == null ||
        currentAyah == null ||
        totalAyahs == null) {
      return;
    }
    if (currentAyah >= totalAyahs) return;
    await playSurahAyah(
      surahId: surahId,
      surahName: surahName,
      ayahNumber: currentAyah + 1,
      totalAyahs: totalAyahs,
    );
  }

  Future<void> playPreviousAyah() async {
    final surahId = state.surahId;
    final surahName = state.surahName;
    final currentAyah = state.currentAyah;
    final totalAyahs = state.totalAyahs;
    if (surahId == null ||
        surahName == null ||
        currentAyah == null ||
        totalAyahs == null) {
      return;
    }
    if (currentAyah <= 1) return;
    await playSurahAyah(
      surahId: surahId,
      surahName: surahName,
      ayahNumber: currentAyah - 1,
      totalAyahs: totalAyahs,
    );
  }

  Future<void> stop() async {
    await ref.read(murottalAudioEngineProvider).stop();
    final prefs = ref.read(audioPreferencesControllerProvider);
    state = AudioPlaybackState(
      qari: prefs.qari,
      repeatConfig: state.repeatConfig,
    );
  }

  void setAyahRepeatCount(int count) {
    state = state.copyWith(
      repeatConfig: state.repeatConfig.copyWith(ayahRepeatCount: count),
    );
  }

  void setRepeatRange(int? startAyah, int? endAyah) {
    if (startAyah == null || endAyah == null) {
      state = state.copyWith(
        repeatConfig: state.repeatConfig.copyWith(clearRange: true),
      );
      return;
    }
    state = state.copyWith(
      repeatConfig: state.repeatConfig.copyWith(
        rangeStartAyah: startAyah,
        rangeEndAyah: endAyah,
      ),
    );
  }
}
