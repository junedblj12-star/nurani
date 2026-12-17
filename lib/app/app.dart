import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nurani/app/l10n.dart';
import 'package:nurani/app/router.dart';
import 'package:nurani/app/theme.dart';
import 'package:nurani/app/widgets/launch_motion_overlay.dart';
import 'package:nurani/core/notifications/notification_providers.dart';
import 'package:nurani/features/settings/presentation/theme_mode_provider.dart';

/// Mengaktifkan animasi pembuka (`LaunchMotionOverlay`) di `main.dart` & test khusus.
final enableLaunchMotionProvider = Provider<bool>((ref) => false);

class NuraniApp extends ConsumerStatefulWidget {
  const NuraniApp({super.key});

  @override
  ConsumerState<NuraniApp> createState() => _NuraniAppState();
}

class _NuraniAppState extends ConsumerState<NuraniApp>
    with WidgetsBindingObserver {
  bool _launchMotionDone = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        ref.read(prayerNotificationCoordinatorProvider.notifier).onAppStarted(),
      );
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(
        ref.read(prayerNotificationCoordinatorProvider.notifier).onAppResumed(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeControllerProvider);
    final launchMotionEnabled = ref.watch(enableLaunchMotionProvider);
    ref.watch(prayerNotificationCoordinatorProvider);

    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      theme: NuraniTheme.light(),
      darkTheme: NuraniTheme.dark(),
      themeMode: themeMode,
      locale: const Locale('id'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      builder: (context, child) {
        final content = child ?? const SizedBox.shrink();
        if (!launchMotionEnabled || _launchMotionDone) {
          return content;
        }
        return Stack(
          fit: StackFit.expand,
          children: [
            content,
            LaunchMotionOverlay(
              onCompleted: () {
                if (mounted) {
                  setState(() => _launchMotionDone = true);
                }
              },
            ),
          ],
        );
      },
      routerConfig: router,
    );
  }
}
