import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nurani/app/theme.dart';
import 'package:nurani/core/db/quran_database.dart';
import 'package:nurani/core/db/user_database.dart';
import 'package:nurani/core/notifications/notification_providers.dart';
import 'package:nurani/features/audio/data/audio_download_service.dart';
import 'package:nurani/features/audio/data/audio_source.dart';
import 'package:nurani/features/audio/data/murottal_audio_engine.dart';
import 'package:nurani/features/audio/domain/audio_models.dart';
import 'package:nurani/features/audio/presentation/audio_providers.dart';
import 'package:nurani/features/audio/presentation/manage_downloads_screen.dart';
import 'package:nurani/features/quran/data/quran_repository.dart';
import 'package:nurani/features/quran/data/user_quran_repository.dart';
import 'package:nurani/features/quran/presentation/quran_providers.dart';
import 'package:nurani/features/quran/presentation/surah_reader_screen.dart';
import 'package:nurani/features/settings/data/preferences_repository.dart';
import 'package:nurani/features/settings/presentation/about_providers.dart';
import 'package:nurani/features/settings/presentation/preferences_providers.dart';
import 'package:nurani/features/settings/presentation/settings_screen.dart';
import 'package:nurani/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAudioSource implements AudioSource {
  int fetchCalls = 0;

  @override
  String get sourceName => 'Quran Foundation';

  @override
  Future<SurahAudioManifest> fetchSurahManifest({
    required int qariId,
    required int surahId,
    CancelToken? cancelToken,
  }) async {
    fetchCalls++;
    final ayahCount = surahId == 1 ? 7 : (surahId == 67 ? 30 : 4);
    return SurahAudioManifest(
      qariId: qariId,
      qariName: qariById(qariId).name,
      surahId: surahId,
      sourceName: sourceName,
      ayahs: [
        for (var i = 1; i <= ayahCount; i++)
          AyahAudioEntry(
            ayahNumber: i,
            verseKey: '$surahId:$i',
            url:
                'https://verses.quran.foundation/qari_$qariId/${surahId.toString().padLeft(3, '0')}${i.toString().padLeft(3, '0')}.mp3',
          ),
      ],
    );
  }
}

class _FakeConnectivityChecker implements AudioConnectivityChecker {
  _FakeConnectivityChecker(this.kind);

  NetworkConnectionKind kind;

  @override
  Future<NetworkConnectionKind> checkConnection() async => kind;
}

class _FakeMp3HttpAdapter implements HttpClientAdapter {
  int downloadCalls = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    downloadCalls++;
    return ResponseBody.fromBytes(
      Uint8List.fromList([0x49, 0x44, 0x33, 0x03, 0x00, 0x00, 0x00, 0x00]),
      200,
      headers: {
        Headers.contentTypeHeader: ['audio/mpeg'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _FakeMurottalAudioEngine implements MurottalAudioEngine {
  final _completed = StreamController<void>.broadcast();
  final _interrupted = StreamController<void>.broadcast();
  final List<String> playedUrls = [];
  final List<String> playedFiles = [];
  int pauseCount = 0;
  int stopCount = 0;

  void emitTrackCompleted() => _completed.add(null);
  void emitInterrupted() => _interrupted.add(null);

  @override
  Stream<void> get onTrackCompleted => _completed.stream;

  @override
  Stream<void> get onAudioInterrupted => _interrupted.stream;

  @override
  Future<void> playUrl(
    String url, {
    required String title,
    required String artist,
  }) async {
    playedUrls.add(url);
  }

  @override
  Future<void> playFile(
    String filePath, {
    required String title,
    required String artist,
  }) async {
    playedFiles.add(filePath);
  }

  @override
  Future<void> pause() async {
    pauseCount++;
  }

  @override
  Future<void> resume() async {}

  @override
  Future<void> stop() async {
    stopCount++;
  }

  @override
  Future<void> dispose() async {
    await _completed.close();
    await _interrupted.close();
  }
}

class _InMemoryAudioDownloadService extends AudioDownloadService {
  _InMemoryAudioDownloadService({
    required super.audioSource,
    required super.connectivityChecker,
  });

  final Map<String, SurahAudioManifest> _cache = {};

  @override
  Future<File?> findExistingLocalAyahFile({
    required int qariId,
    required int surahId,
    required int ayahNumber,
  }) async =>
      null;

  @override
  Future<SurahAudioManifest> getOrFetchManifest({
    required int qariId,
    required int surahId,
    CancelToken? cancelToken,
  }) async {
    final key = '${qariId}_$surahId';
    return _cache[key] ??= await audioSource.fetchSurahManifest(
      qariId: qariId,
      surahId: surahId,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<List<DownloadedSurahInfo>> listDownloadedSurahs() async => const [];
}

Widget _wrapApp(Widget home, {required List<dynamic> overrides}) {
  return ProviderScope(
    overrides: overrides.cast(),
    child: MaterialApp(
      locale: const Locale('id'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      theme: NuraniTheme.light(),
      home: home,
    ),
  );
}

void main() {
  late QuranDatabase quranDb;
  late QuranRepository quranRepo;
  late UserDatabase userDb;
  late UserQuranRepository userRepo;

  setUpAll(() {
    quranDb = QuranDatabase.openFile(File('assets/data/quran.db'));
    quranRepo = QuranRepository(quranDb);
  });

  tearDownAll(() async {
    await quranDb.close();
  });

  setUp(() {
    userDb = UserDatabase(NativeDatabase.memory());
    userRepo = UserQuranRepository(userDb);
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() async {
    await userDb.close();
  });

  group('M9 Domain — Mode ulang hafalan & qari bawaan', () {
    test('qari bawaan adalah Mishary Rashid Alafasy dengan minimal 3 qari pilihan', () {
      expect(kSupportedQaris.length, greaterThanOrEqualTo(3));
      expect(qariById(kDefaultQariId).name, 'Mishary Rashid Alafasy');
      expect(const AudioPreferences().wifiOnlyDownload, isTrue);
    });

    test('mode ulang 1 ayat (1, 3, 5, 7 kali) dan ulang rentang ayat', () {
      const repeat3 = AudioRepeatConfig(ayahRepeatCount: 3);
      final s1 = computeNextPlaybackStep(
        currentAyah: 2,
        totalAyahs: 7,
        currentRepeatIndex: 1,
        repeatConfig: repeat3,
      );
      expect(s1.nextAyah, 2);
      expect(s1.nextRepeatIndex, 2);

      final s3 = computeNextPlaybackStep(
        currentAyah: 2,
        totalAyahs: 7,
        currentRepeatIndex: 3,
        repeatConfig: repeat3,
      );
      expect(s3.nextAyah, 3);
      expect(s3.nextRepeatIndex, 1);

      const rangeLoop = AudioRepeatConfig(
        ayahRepeatCount: 1,
        rangeStartAyah: 2,
        rangeEndAyah: 4,
      );
      final loopBack = computeNextPlaybackStep(
        currentAyah: 4,
        totalAyahs: 7,
        currentRepeatIndex: 1,
        repeatConfig: rangeLoop,
      );
      expect(loopBack.shouldStop, isFalse);
      expect(loopBack.nextAyah, 2);

      final endOfSurah = computeNextPlaybackStep(
        currentAyah: 7,
        totalAyahs: 7,
        currentRepeatIndex: 1,
        repeatConfig: const AudioRepeatConfig(),
      );
      expect(endOfSurah.shouldStop, isTrue);
    });
  });

  group('M9 Data & Controller — Al-Fatihah sampai akhir, Al-Mulk mode pesawat, & jeda adzan', () {
    test('putar Al-Fatihah 1..7 sampai akhir, cache manifest JSON lokal, dan jeda saat notifikasi adzan', () async {
      final tempDir = await Directory.systemTemp.createTemp('nurani_m9_fatihah_');
      addTearDown(() async {
        if (tempDir.existsSync()) await tempDir.delete(recursive: true);
      });

      final source = _FakeAudioSource();
      final conn = _FakeConnectivityChecker(NetworkConnectionKind.wifi);
      final downloadService = AudioDownloadService(
        audioSource: source,
        connectivityChecker: conn,
        baseDirectoryProvider: () async => tempDir,
      );
      final engine = _FakeMurottalAudioEngine();
      final prefs = await SharedPreferences.getInstance();

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          audioSourceProvider.overrideWithValue(source),
          audioDownloadServiceProvider.overrideWithValue(downloadService),
          murottalAudioEngineProvider.overrideWithValue(engine),
        ],
      );
      addTearDown(container.dispose);

      final ctrl = container.read(audioPlayerControllerProvider.notifier);
      await ctrl.playSurahAyah(
        surahId: 1,
        surahName: 'Al-Faatiha',
        ayahNumber: 1,
        totalAyahs: 7,
      );

      expect(container.read(audioPlayerControllerProvider).status, AudioPlaybackStatus.playing);
      expect(container.read(audioPlayerControllerProvider).currentAyah, 1);
      expect(
        container.read(audioPlayerControllerProvider).attributionLabel,
        'Qari: Mishary Rashid Alafasy · Sumber: Quran Foundation',
      );

      // Simulasi notifikasi adzan -> murottal wajib langsung jeda!
      await container
          .read(prayerNotificationCoordinatorProvider.notifier)
          .onAdzanNotificationTriggered();
      expect(container.read(audioPlayerControllerProvider).status, AudioPlaybackStatus.paused);
      expect(engine.pauseCount, 1);

      // Lanjutkan lalu selesaikan ayat 1 sampai 7 secara berurutan
      await ctrl.togglePlayPause();
      expect(container.read(audioPlayerControllerProvider).status, AudioPlaybackStatus.playing);

      for (var ayah = 1; ayah <= 7; ayah++) {
        expect(container.read(audioPlayerControllerProvider).currentAyah, ayah);
        engine.emitTrackCompleted();
        for (var tick = 0; tick < 50; tick++) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
          final cur = container.read(audioPlayerControllerProvider);
          if (ayah == 7 && cur.status == AudioPlaybackStatus.idle) break;
          if (ayah < 7 && cur.currentAyah == ayah + 1 && cur.isPlaying) break;
        }
      }

      // Selesai sampai akhir Al-Fatihah -> berhenti bersih & manifest hanya diambil sekali
      expect(container.read(audioPlayerControllerProvider).status, AudioPlaybackStatus.idle);
      expect(engine.playedUrls.length, 7);
      expect(source.fetchCalls, 1);
    });

    test('unduh Al-Mulk (67:1..30) lalu putar penuh dalam mode pesawat (offline), serta tolak mobile saat Wi-Fi-only aktif', () async {
      final tempDir = await Directory.systemTemp.createTemp('nurani_m9_mulk_');
      addTearDown(() async {
        if (tempDir.existsSync()) await tempDir.delete(recursive: true);
      });

      final source = _FakeAudioSource();
      final conn = _FakeConnectivityChecker(NetworkConnectionKind.mobileOrOther);
      final dio = Dio()..httpClientAdapter = _FakeMp3HttpAdapter();
      final downloadService = AudioDownloadService(
        audioSource: source,
        connectivityChecker: conn,
        dio: dio,
        baseDirectoryProvider: () async => tempDir,
      );
      final engine = _FakeMurottalAudioEngine();
      final prefs = await SharedPreferences.getInstance();

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          audioSourceProvider.overrideWithValue(source),
          audioDownloadServiceProvider.overrideWithValue(downloadService),
          murottalAudioEngineProvider.overrideWithValue(engine),
        ],
      );
      addTearDown(container.dispose);

      // Wi-Fi only nyala bawaan -> unduh lewat seluler ditolak rapi
      final wifiErr = await container
          .read(audioDownloadControllerProvider.notifier)
          .downloadSurah(qariId: kDefaultQariId, surahId: 67);
      expect(wifiErr, AudioPlaybackErrorCode.wifiRequiredForDownload);

      // Pindah ke Wi-Fi -> unduh seluruh 30 ayat Al-Mulk ke penyimpanan privat
      conn.kind = NetworkConnectionKind.wifi;
      final okErr = await container
          .read(audioDownloadControllerProvider.notifier)
          .downloadSurah(qariId: kDefaultQariId, surahId: 67);
      expect(okErr, isNull);
      expect(
        await downloadService.isSurahDownloaded(
          qariId: kDefaultQariId,
          surahId: 67,
          expectedAyahCount: 30,
        ),
        isTrue,
      );

      // Aktifkan mode pesawat (offline total) -> Al-Mulk diputar dari file lokal!
      conn.kind = NetworkConnectionKind.offline;
      final playerCtrl = container.read(audioPlayerControllerProvider.notifier);
      await playerCtrl.playSurahAyah(
        surahId: 67,
        surahName: 'Al-Mulk',
        ayahNumber: 1,
        totalAyahs: 30,
      );
      final state = container.read(audioPlayerControllerProvider);
      expect(state.status, AudioPlaybackStatus.playing);
      expect(state.isPlayingOfflineFile, isTrue);
      expect(engine.playedFiles.length, 1);
      expect(engine.playedUrls, isEmpty);

      // Surah yang BELUM diunduh saat mode pesawat -> tampilkan error ramah, tidak crash
      await playerCtrl.playSurahAyah(
        surahId: 112,
        surahName: 'Al-Ikhlaas',
        ayahNumber: 1,
        totalAyahs: 4,
      );
      expect(
        container.read(audioPlayerControllerProvider).errorCode,
        AudioPlaybackErrorCode.offlineNotDownloaded,
      );
    });
  });

  group('M9 Widget & Keamanan — SurahReader, Kelola Unduhan, Tentang, & Zero Secret', () {
    testWidgets('SurahReaderScreen menampilkan bilah pemutar & atribusi Quran Foundation + nama qari', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final prefsRepo = PreferencesRepository(prefs);

      final source = _FakeAudioSource();
      final conn = _FakeConnectivityChecker(NetworkConnectionKind.wifi);
      final downloadService = _InMemoryAudioDownloadService(
        audioSource: source,
        connectivityChecker: conn,
      );
      final engine = _FakeMurottalAudioEngine();

      await tester.pumpWidget(
        _wrapApp(
          const SurahReaderScreen(surahId: 1),
          overrides: [
            preferencesRepositoryProvider.overrideWithValue(prefsRepo),
            quranRepositoryProvider.overrideWith((ref) async => quranRepo),
            userQuranRepositoryProvider.overrideWith((ref) async => userRepo),
            audioSourceProvider.overrideWithValue(source),
            audioDownloadServiceProvider.overrideWithValue(downloadService),
            murottalAudioEngineProvider.overrideWithValue(engine),
          ],
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Putar murottal surah'));
      await tester.pumpAndSettle();

      expect(
        find.text('Qari: Mishary Rashid Alafasy · Sumber: Quran Foundation'),
        findsOneWidget,
      );
      expect(find.text('Al-Faatiha · Ayat 1/7'), findsOneWidget);

      // Buka lembar Mode Ulang Hafalan dan pilih 3×
      await tester.tap(find.byTooltip('Atur ulangan hafalan'));
      await tester.pumpAndSettle();
      expect(find.text('Mode Ulang Hafalan'), findsOneWidget);
      await tester.tap(find.text('3×'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Terapkan'));
      await tester.pumpAndSettle();
      expect(find.text('3×'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    });

    testWidgets('ManageDownloadsScreen & SettingsScreen Tentang menampilkan pilihan qari, Wi-Fi only, & atribusi Quran Foundation', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final prefsRepo = PreferencesRepository(prefs);

      await tester.pumpWidget(
        _wrapApp(
          const ManageDownloadsScreen(),
          overrides: [
            preferencesRepositoryProvider.overrideWithValue(prefsRepo),
            quranRepositoryProvider.overrideWith((ref) async => quranRepo),
            downloadedSurahsProvider.overrideWith(
              (ref) async => const [
                DownloadedSurahInfo(
                  qariId: 7,
                  surahId: 67,
                  ayahCount: 30,
                  totalBytes: 2450000,
                ),
              ],
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Mishary Rashid Alafasy'), findsWidgets);
      expect(find.text('Abdul Basit Abdus Samad'), findsOneWidget);
      expect(find.text('Unduh hanya lewat Wi-Fi'), findsOneWidget);
      final listScroll = find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.textContaining('Al-Mulk'),
        200,
        scrollable: listScroll,
      );
      expect(find.textContaining('Al-Mulk'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);

      // Cek atribusi di SettingsScreen P-04 Tentang
      await tester.pumpWidget(
        _wrapApp(
          const SettingsScreen(),
          overrides: [
            preferencesRepositoryProvider.overrideWithValue(prefsRepo),
            quranRepositoryProvider.overrideWith((ref) async => quranRepo),
            userQuranRepositoryProvider.overrideWith((ref) async => userRepo),
            appVersionLabelProvider.overrideWith((ref) async => '1.0.0 (1)'),
          ],
        ),
      );
      await tester.pumpAndSettle();

      final settingsScroll = find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.textContaining('Audio murottal: Quran Foundation'),
        220,
        scrollable: settingsScroll,
      );
      expect(
        find.textContaining(
          'Audio murottal: Quran Foundation (quran.com) · Qari: Mishary Rashid Alafasy',
        ),
        findsOneWidget,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    });

    test('Keamanan: QF_CLIENT_SECRET tidak pernah ada di kode Flutter lib/ maupun android/', () {
      for (final dirName in ['lib', 'android']) {
        final dir = Directory(dirName);
        for (final entity in dir.listSync(recursive: true)) {
          if (entity is! File) continue;
          if (!entity.path.endsWith('.dart') &&
              !entity.path.endsWith('.kt') &&
              !entity.path.endsWith('.xml') &&
              !entity.path.endsWith('.kts')) {
            continue;
          }
          final content = entity.readAsStringSync();
          expect(
            content,
            isNot(contains('QF_CLIENT_SECRET')),
            reason: 'Secret Quran Foundation dilarang keras ada di ${entity.path}',
          );
        }
      }
    });
  });
}
