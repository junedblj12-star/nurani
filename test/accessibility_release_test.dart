import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nurani/app/app.dart';
import 'package:nurani/app/router.dart';
import 'package:nurani/app/theme.dart';
import 'package:nurani/app/widgets/launch_motion_overlay.dart';
import 'package:nurani/core/db/database_providers.dart';
import 'package:nurani/core/db/quran_database.dart';
import 'package:nurani/core/db/user_database.dart';
import 'package:nurani/features/doa/domain/doa_models.dart';
import 'package:nurani/features/doa/presentation/doa_providers.dart';
import 'package:nurani/features/doa/presentation/doa_screen.dart';
import 'package:nurani/features/home/presentation/home_screen.dart';
import 'package:nurani/features/onboarding/presentation/onboarding_screen.dart';
import 'package:nurani/features/qibla/data/compass_source.dart';
import 'package:nurani/features/qibla/presentation/qibla_providers.dart';
import 'package:nurani/features/qibla/presentation/qibla_screen.dart';
import 'package:nurani/features/quran/data/quran_repository.dart';
import 'package:nurani/features/quran/data/user_quran_repository.dart';
import 'package:nurani/features/quran/presentation/quran_providers.dart';
import 'package:nurani/features/settings/data/preferences_repository.dart';
import 'package:nurani/features/settings/presentation/about_providers.dart';
import 'package:nurani/features/settings/presentation/preferences_providers.dart';
import 'package:nurani/features/settings/presentation/privacy_policy_screen.dart';
import 'package:nurani/features/settings/presentation/settings_screen.dart';
import 'package:nurani/features/tahlil/domain/tahlil_models.dart';
import 'package:nurani/features/tahlil/presentation/tahlil_providers.dart';
import 'package:nurani/features/tahlil/presentation/tahlil_screen.dart';
import 'package:nurani/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _wrapAccessibleApp(
  Widget home, {
  required List<dynamic> overrides,
  double textScale = 1.0,
}) {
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
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
          ),
          child: child!,
        );
      },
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

  group('M8 Onboarding 3 layar singkat & halaman Kebijakan Privasi', () {
    testWidgets('pertama buka tampilkan 3 layar onboarding, bisa dilewati, lalu langsung ke Beranda di buka berikutnya', (tester) async {
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            enableFirstRunOnboardingProvider.overrideWithValue(true),
            quranDatabaseProvider.overrideWith((ref) async => quranDb),
            userDatabaseProvider.overrideWith((ref) async => userDb),
          ],
          child: const NuraniApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Layar 1: Selamat datang
      expect(find.text('Selamat datang di Nurani'), findsOneWidget);
      expect(find.text('Langkah 1 dari 3'), findsOneWidget);
      expect(find.text('Lewati'), findsOneWidget);

      // Lanjut ke Layar 2: Lokasi
      await tester.tap(find.text('Lanjut'));
      await tester.pumpAndSettle();
      expect(find.text('Jadwal sholat akurat di kota Anda'), findsOneWidget);
      expect(find.text('Langkah 2 dari 3'), findsOneWidget);

      // Lanjut ke Layar 3: Notifikasi
      await tester.tap(find.text('Lanjut'));
      await tester.pumpAndSettle();
      expect(find.text('Pengingat sholat & adzan'), findsOneWidget);
      expect(find.text('Mulai pakai Nurani'), findsOneWidget);

      // Selesaikan onboarding -> masuk Beranda & flag tersimpan
      await tester.tap(find.text('Mulai pakai Nurani'));
      await tester.pumpAndSettle();
      expect(find.text('Sholat berikutnya'), findsOneWidget);
      expect(PreferencesRepository(prefs).loadOnboardingCompleted(), isTrue);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);

      // Buka ulang aplikasi -> langsung ke Beranda, tidak mengulang onboarding
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            enableFirstRunOnboardingProvider.overrideWithValue(true),
            quranDatabaseProvider.overrideWith((ref) async => quranDb),
            userDatabaseProvider.overrideWith((ref) async => userDb),
          ],
          child: const NuraniApp(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Sholat berikutnya'), findsOneWidget);
      expect(find.text('Selamat datang di Nurani'), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    });

    testWidgets('tombol Lewati di layar pertama langsung menyelesaikan onboarding', (tester) async {
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            enableFirstRunOnboardingProvider.overrideWithValue(true),
            quranDatabaseProvider.overrideWith((ref) async => quranDb),
            userDatabaseProvider.overrideWith((ref) async => userDb),
          ],
          child: const NuraniApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Lewati'));
      await tester.pumpAndSettle();
      expect(find.text('Sholat berikutnya'), findsOneWidget);
      expect(PreferencesRepository(prefs).loadOnboardingCompleted(), isTrue);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    });

    testWidgets('halaman Kebijakan Privasi dapat dibuka dari Pengaturan', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      await PreferencesRepository(prefs).saveOnboardingCompleted(true);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            quranDatabaseProvider.overrideWith((ref) async => quranDb),
            userDatabaseProvider.overrideWith((ref) async => userDb),
            appVersionLabelProvider.overrideWith((ref) async => '1.0.0 (1)'),
          ],
          child: const NuraniApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Buka Pengaturan'));
      await tester.pumpAndSettle();

      final listScroll = find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.text('Kebijakan privasi'),
        220,
        scrollable: listScroll,
      );
      await tester.ensureVisible(find.text('Kebijakan privasi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kebijakan privasi'));
      await tester.pumpAndSettle();

      expect(find.text('Kebijakan Privasi'), findsOneWidget);
      expect(find.text('Tanpa akun, tanpa iklan, tanpa pelacak'), findsOneWidget);
      expect(find.text('Penggunaan lokasi'), findsOneWidget);
      final privacyScroll = find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.text('Izin Android yang digunakan'),
        200,
        scrollable: privacyScroll,
      );
      expect(find.text('Izin Android yang digunakan'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    });

    testWidgets('animasi pembuka LaunchMotionOverlay berjalan halus lalu terlepas otomatis', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      await PreferencesRepository(prefs).saveOnboardingCompleted(true);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            enableLaunchMotionProvider.overrideWithValue(true),
            quranDatabaseProvider.overrideWith((ref) async => quranDb),
            userDatabaseProvider.overrideWith((ref) async => userDb),
          ],
          child: const NuraniApp(),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(LaunchMotionOverlay), findsOneWidget);
      expect(find.text('Nurani'), findsOneWidget);
      expect(find.text('Al-Quran · Sholat · Tahlil · Doa'), findsOneWidget);

      // Setelah animasi selesai (~1,45 dtk), overlay otomatis terlepas
      await tester.pumpAndSettle();
      expect(find.byType(LaunchMotionOverlay), findsNothing);
      expect(find.text('Sholat berikutnya'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    });

    testWidgets('LaunchMotionOverlay langsung selesai saat MediaQuery.disableAnimations aktif', (tester) async {
      var completed = false;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('id'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          theme: NuraniTheme.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: LaunchMotionOverlay(
            onCompleted: () => completed = true,
          ),
        ),
      );
      await tester.pump();
      expect(completed, isTrue);
    });
  });

  group('M8 Audit Aksesibilitas (TalkBack & skala huruf sistem 1,5x)', () {
    testWidgets('layar utama lolos pedoman label & target sentuh TalkBack serta aman pada textScale 1.5x', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final prefsRepo = PreferencesRepository(prefs);
      final rawCategories = (jsonDecode(
        File('assets/data/doa.json').readAsStringSync(),
      ) as Map<String, dynamic>)['categories'] as List<dynamic>;
      final categories = rawCategories
          .map((e) => DoaCategory.fromJson(e as Map<String, dynamic>))
          .toList(growable: false);

      final screens = <String, Widget>{
        'OnboardingScreen': const OnboardingScreen(),
        'HomeScreen': const HomeScreen(),
        'QiblaScreen': const QiblaScreen(),
        'TahlilScreen': const TahlilScreen(),
        'DoaScreen': const DoaScreen(),
        'SettingsScreen': const SettingsScreen(),
        'PrivacyPolicyScreen': const PrivacyPolicyScreen(),
      };

      for (final entry in screens.entries) {
        final semanticsHandle = tester.ensureSemantics();
        await tester.pumpWidget(
          _wrapAccessibleApp(
            entry.value,
            textScale: 1.5,
            overrides: [
              preferencesRepositoryProvider.overrideWithValue(prefsRepo),
              quranRepositoryProvider.overrideWith((ref) async => quranRepo),
              userQuranRepositoryProvider.overrideWith((ref) async => userRepo),
              appVersionLabelProvider.overrideWith((ref) async => '1.0.0 (1)'),
              compassSensorStreamProvider.overrideWith(
                (ref) => Stream.value(
                  CompassSensorReading.available(
                    headingDegrees: 295.0,
                    accuracyDegrees: 8.0,
                  ),
                ),
              ),
              tahlilDatasetProvider.overrideWith(
                (ref) async => const TahlilDataset(
                  status: 'DATA BELUM DIISI',
                  sections: [],
                ),
              ),
              doaDatasetProvider.overrideWith(
                (ref) async => DoaDataset(
                  status: 'DATA BELUM DIISI',
                  categories: categories,
                  items: const [],
                ),
              ),
            ],
          ),
        );
        await tester.pumpAndSettle();

        expect(
          tester.takeException(),
          isNull,
          reason: '${entry.key} tidak boleh overflow pada skala teks 1.5x',
        );
        await expectLater(
          tester,
          meetsGuideline(labeledTapTargetGuideline),
        );
        await expectLater(
          tester,
          meetsGuideline(androidTapTargetGuideline),
        );

        semanticsHandle.dispose();
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(Duration.zero);
      }
    });
  });

  group('M8 Kesiapan Rilis Android (R8, Signing, Ikon, Splash, Privasi)', () {
    test('konfigurasi R8 minify, resource shrinking, signing key.properties, dan proguard aktif', () {
      final gradle = File('android/app/build.gradle.kts').readAsStringSync();
      expect(gradle, contains('isMinifyEnabled = true'));
      expect(gradle, contains('isShrinkResources = true'));
      expect(gradle, contains('proguard-rules.pro'));
      expect(gradle, contains('key.properties'));
      expect(gradle, contains('minSdk = 23'));

      expect(File('android/app/proguard-rules.pro').existsSync(), isTrue);
      expect(File('android/key.properties.example').existsSync(), isTrue);

      final gitignore = File('.gitignore').readAsStringSync();
      expect(gitignore, contains('android/key.properties'));
      expect(gitignore, contains('*.jks'));
    });

    test('ikon adaptif, mipmap, ikon Play Store 512px, splash screen, dan dokumen rilis tersedia', () {
      for (final path in [
        'assets/icon/nurani_icon_512.png',
        'android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml',
        'android/app/src/main/res/drawable/ic_launcher_background.xml',
        'android/app/src/main/res/drawable/ic_launcher_foreground.xml',
        'android/app/src/main/res/drawable/launch_background.xml',
        'android/app/src/main/res/drawable-night/launch_background.xml',
        'android/app/src/main/res/values-v31/styles.xml',
        'android/app/src/main/res/values-night-v31/styles.xml',
        'docs/privacy.html',
        'docs/REVIEW.md',
        'docs/RELEASE_CHECKLIST.md',
        '.github/workflows/release-apk.yml',
      ]) {
        expect(File(path).existsSync(), isTrue, reason: 'File rilis wajib ada: $path');
      }

      final manifest =
          File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
      expect(manifest, isNot(contains('USE_EXACT_ALARM')));
      expect(manifest, isNot(contains('ACCESS_BACKGROUND_LOCATION')));
      expect(manifest, isNot(contains('AD_ID')));
    });
  });
}
