import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart' as ja;

/// Antarmuka mesin pemutar audio agar pemutaran per ayat, mode hafalan,
/// mode pesawat (file lokal), dan jeda otomatis saat adzan/interupsi dapat
/// diuji secara deterministik tanpa hardware audio.
abstract class MurottalAudioEngine {
  Stream<void> get onTrackCompleted;
  Stream<void> get onAudioInterrupted;

  Future<void> playUrl(
    String url, {
    required String title,
    required String artist,
  });

  Future<void> playFile(
    String filePath, {
    required String title,
    required String artist,
  });

  Future<void> pause();
  Future<void> resume();
  Future<void> stop();
  Future<void> dispose();
}

/// Implementasi nyata berbasis `just_audio` + `audio_session`:
/// - Menangani audio focus Android (jeda otomatis saat panggilan telepon atau
///   notifikasi adzan memutar suara).
/// - Menangani `becomingNoisy` (jeda otomatis saat earphone dicabut).
class JustAudioMurottalEngine implements MurottalAudioEngine {
  JustAudioMurottalEngine() : _player = ja.AudioPlayer() {
    _stateSub = _player.playerStateStream.listen((state) {
      if (state.processingState == ja.ProcessingState.completed) {
        _completedController.add(null);
      }
    });
    unawaited(_configureSession());
  }

  final ja.AudioPlayer _player;
  final StreamController<void> _completedController =
      StreamController<void>.broadcast();
  final StreamController<void> _interruptedController =
      StreamController<void>.broadcast();
  StreamSubscription<ja.PlayerState>? _stateSub;
  StreamSubscription<void>? _noisySub;
  StreamSubscription<AudioInterruptionEvent>? _interruptionSub;

  Future<void> _configureSession() async {
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.speech());
      _noisySub = session.becomingNoisyEventStream.listen((_) {
        unawaited(_player.pause());
        _interruptedController.add(null);
      });
      _interruptionSub = session.interruptionEventStream.listen((event) {
        if (event.begin) {
          unawaited(_player.pause());
          _interruptedController.add(null);
        }
      });
    } catch (_) {
      // Aman diabaikan di lingkungan pengujian tanpa platform channel audio.
    }
  }

  @override
  Stream<void> get onTrackCompleted => _completedController.stream;

  @override
  Stream<void> get onAudioInterrupted => _interruptedController.stream;

  @override
  Future<void> playUrl(
    String url, {
    required String title,
    required String artist,
  }) async {
    await _player.setUrl(url);
    await _player.play();
  }

  @override
  Future<void> playFile(
    String filePath, {
    required String title,
    required String artist,
  }) async {
    await _player.setFilePath(filePath);
    await _player.play();
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> resume() => _player.play();

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> dispose() async {
    await _stateSub?.cancel();
    await _noisySub?.cancel();
    await _interruptionSub?.cancel();
    await _player.dispose();
    await _completedController.close();
    await _interruptedController.close();
  }
}
