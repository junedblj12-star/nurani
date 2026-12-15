import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nurani/app/l10n.dart';
import 'package:nurani/app/router.dart';
import 'package:nurani/app/theme.dart';
import 'package:nurani/features/prayer/presentation/widgets/location_picker_sheet.dart';
import 'package:nurani/features/prayer/presentation/widgets/prayer_notification_sheet.dart';
import 'package:nurani/features/settings/presentation/preferences_providers.dart';

/// 3 layar singkat saat pertama kali membuka Nurani (PRD Prinsip UX):
/// 1. Selamat datang (offline-first, tanpa iklan, tanpa login)
/// 2. Lokasi (penjelasan privasi + opsi pilih kota manual)
/// 3. Notifikasi (penjelasan izin on-demand + opsi atur pengingat)
/// Masing-masing layar dapat dilewati kapan saja.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;

  static const int _totalSteps = 3;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finishOnboarding() async {
    await ref
        .read(preferencesRepositoryProvider)
        ?.saveOnboardingCompleted(true);
    if (!mounted) return;
    context.go(AppRoutes.home);
  }

  void _nextStep() {
    if (_pageIndex < _totalSteps - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finishOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accent = context.nuraniAccent;

    final steps = [
      _OnboardingStepData(
        icon: Icons.menu_book_outlined,
        title: l10n.onboardingWelcomeTitle,
        body: l10n.onboardingWelcomeBody,
        iconBg: colorScheme.primaryContainer,
        iconColor: colorScheme.onPrimaryContainer,
      ),
      _OnboardingStepData(
        icon: Icons.location_on_outlined,
        title: l10n.onboardingLocationTitle,
        body: l10n.onboardingLocationBody,
        iconBg: accent.goldContainer,
        iconColor: accent.onGoldContainer,
        optionalActionLabel: l10n.onboardingLocationAction,
        onOptionalAction: () => showLocationPickerSheet(context),
      ),
      _OnboardingStepData(
        icon: Icons.notifications_active_outlined,
        title: l10n.onboardingNotificationTitle,
        body: l10n.onboardingNotificationBody,
        iconBg: colorScheme.secondaryContainer,
        iconColor: colorScheme.onSecondaryContainer,
        optionalActionLabel: l10n.onboardingNotificationAction,
        onOptionalAction: () => showPrayerNotificationSheet(context),
      ),
    ];

    final isLast = _pageIndex == _totalSteps - 1;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Semantics(
          liveRegion: true,
          child: Text(
            l10n.onboardingStepCounter(_pageIndex + 1, _totalSteps),
            style: theme.textTheme.labelLarge?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _finishOnboarding,
            child: Text(l10n.onboardingSkipAction),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: steps.length,
                onPageChanged: (index) => setState(() => _pageIndex = index),
                itemBuilder: (context, index) {
                  final step = steps[index];
                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 24),
                        ExcludeSemantics(
                          child: Container(
                            width: 96,
                            height: 96,
                            decoration: BoxDecoration(
                              color: step.iconBg,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              step.icon,
                              size: 46,
                              color: step.iconColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        Text(
                          step.title,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          step.body,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            height: 1.55,
                          ),
                        ),
                        if (step.optionalActionLabel != null &&
                            step.onOptionalAction != null) ...[
                          const SizedBox(height: 24),
                          OutlinedButton(
                            onPressed: step.onOptionalAction,
                            child: Text(step.optionalActionLabel!),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ExcludeSemantics(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < _totalSteps; i++) ...[
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: i == _pageIndex ? 24 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: i == _pageIndex
                                  ? colorScheme.primary
                                  : colorScheme.outlineVariant,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                          if (i < _totalSteps - 1) const SizedBox(width: 8),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _nextStep,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                    child: Text(
                      isLast
                          ? l10n.onboardingStartAction
                          : l10n.onboardingNextAction,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingStepData {
  const _OnboardingStepData({
    required this.icon,
    required this.title,
    required this.body,
    required this.iconBg,
    required this.iconColor,
    this.optionalActionLabel,
    this.onOptionalAction,
  });

  final IconData icon;
  final String title;
  final String body;
  final Color iconBg;
  final Color iconColor;
  final String? optionalActionLabel;
  final VoidCallback? onOptionalAction;
}
