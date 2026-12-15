import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nurani/app/app_shell.dart';
import 'package:nurani/features/audio/presentation/manage_downloads_screen.dart';
import 'package:nurani/features/doa/presentation/doa_screen.dart';
import 'package:nurani/features/home/presentation/home_screen.dart';
import 'package:nurani/features/onboarding/presentation/onboarding_screen.dart';
import 'package:nurani/features/prayer/presentation/monthly_prayer_screen.dart';
import 'package:nurani/features/prayer/presentation/prayer_screen.dart';
import 'package:nurani/features/qibla/presentation/qibla_screen.dart';
import 'package:nurani/features/quran/presentation/quran_screen.dart';
import 'package:nurani/features/quran/presentation/surah_reader_screen.dart';
import 'package:nurani/features/ramadhan/presentation/ramadhan_screen.dart';
import 'package:nurani/features/settings/presentation/preferences_providers.dart';
import 'package:nurani/features/settings/presentation/privacy_policy_screen.dart';
import 'package:nurani/features/settings/presentation/settings_screen.dart';
import 'package:nurani/features/tahlil/presentation/tahlil_screen.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'router.g.dart';

/// Mengaktifkan rute onboarding pertama kali buka di `main.dart` dan test onboarding.
final enableFirstRunOnboardingProvider = Provider<bool>((ref) => false);

abstract final class AppRoutes {
  static const String onboarding = '/onboarding';
  static const String home = '/home';
  static const String quran = '/quran';
  static const String prayer = '/prayer';
  static const String tahlil = '/tahlil';
  static const String doa = '/doa';
  static const String settings = '/settings';
  static const String privacyPolicy = '/settings/privacy';
  static const String audioDownloads = '/settings/audio-downloads';
  static const String qibla = '/qibla';
  static const String monthlyPrayer = '/prayer/monthly';
  static const String ramadhan = '/ramadhan';
  static const String surahReaderPattern = '/quran/surah/:surahId';

  static String surahReader(int surahId, {int? ayah}) {
    if (ayah != null && ayah > 1) {
      return '/quran/surah/$surahId?ayah=$ayah';
    }
    return '/quran/surah/$surahId';
  }
}

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
  final onboardingEnabled = ref.read(enableFirstRunOnboardingProvider);
  final prefsRepo = ref.read(preferencesRepositoryProvider);
  final showOnboarding =
      onboardingEnabled && !(prefsRepo?.loadOnboardingCompleted() ?? true);

  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: showOnboarding ? AppRoutes.onboarding : AppRoutes.home,
    routes: [
      GoRoute(
        path: AppRoutes.onboarding,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.quran,
                builder: (context, state) => const QuranScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.prayer,
                builder: (context, state) => const PrayerScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.tahlil,
                builder: (context, state) => const TahlilScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.doa,
                builder: (context, state) => const DoaScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.surahReaderPattern,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final surahId =
              int.tryParse(state.pathParameters['surahId'] ?? '') ?? 1;
          final ayah = int.tryParse(state.uri.queryParameters['ayah'] ?? '');
          return SurahReaderScreen(
            surahId: surahId,
            initialAyah: ayah,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.settings,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.privacyPolicy,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const PrivacyPolicyScreen(),
      ),
      GoRoute(
        path: AppRoutes.audioDownloads,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const ManageDownloadsScreen(),
      ),
      GoRoute(
        path: AppRoutes.monthlyPrayer,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const MonthlyPrayerScreen(),
      ),
      GoRoute(
        path: AppRoutes.ramadhan,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const RamadhanScreen(),
      ),
      GoRoute(
        path: AppRoutes.qibla,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const QiblaScreen(),
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
}
