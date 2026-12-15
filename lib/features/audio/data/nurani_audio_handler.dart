import 'package:audio_service/audio_service.dart';

/// Handler media background Android (`audio_service`) untuk menampilkan kontrol
/// Putar/Jeda/Berikutnya/Sebelumnya di notifikasi media dan layar kunci (Q-08).
class NuraniAudioHandler extends BaseAudioHandler {
  NuraniAudioHandler({
    required this.onPlayRequested,
    required this.onPauseRequested,
    required this.onStopRequested,
    required this.onSkipNextRequested,
    required this.onSkipPreviousRequested,
  });

  final Future<void> Function() onPlayRequested;
  final Future<void> Function() onPauseRequested;
  final Future<void> Function() onStopRequested;
  final Future<void> Function() onSkipNextRequested;
  final Future<void> Function() onSkipPreviousRequested;

  void updateNowPlaying({
    required String id,
    required String title,
    required String artist,
    required bool playing,
  }) {
    mediaItem.add(
      MediaItem(
        id: id,
        title: title,
        artist: artist,
        album: 'Nurani — Quran Foundation',
      ),
    );
    playbackState.add(
      playbackState.value.copyWith(
        controls: [
          MediaControl.skipToPrevious,
          playing ? MediaControl.pause : MediaControl.play,
          MediaControl.skipToNext,
          MediaControl.stop,
        ],
        systemActions: const {
          MediaAction.play,
          MediaAction.pause,
          MediaAction.stop,
          MediaAction.skipToNext,
          MediaAction.skipToPrevious,
        },
        androidCompactActionIndices: const [0, 1, 2],
        processingState: AudioProcessingState.ready,
        playing: playing,
      ),
    );
  }

  void markStopped() {
    playbackState.add(
      playbackState.value.copyWith(
        playing: false,
        processingState: AudioProcessingState.idle,
      ),
    );
  }

  @override
  Future<void> play() => onPlayRequested();

  @override
  Future<void> pause() => onPauseRequested();

  @override
  Future<void> stop() => onStopRequested();

  @override
  Future<void> skipToNext() => onSkipNextRequested();

  @override
  Future<void> skipToPrevious() => onSkipPreviousRequested();
}
