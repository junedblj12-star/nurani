import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nurani/app/l10n.dart';
import 'package:nurani/app/router.dart';
import 'package:nurani/app/theme.dart';
import 'package:nurani/core/utils/indonesian_date_formatter.dart';
import 'package:nurani/features/prayer/domain/prayer_calculator.dart';
import 'package:nurani/features/prayer/presentation/prayer_providers.dart';
import 'package:nurani/features/prayer/presentation/widgets/prayer_labels.dart';
import 'package:nurani/features/quran/domain/quran_models.dart';
import 'package:nurani/features/quran/presentation/quran_providers.dart';
import 'package:nurani/features/ramadhan/domain/ramadhan_models.dart';
import 'package:nurani/features/ramadhan/presentation/ramadhan_providers.dart';

/// Layar Beranda (B-01): kartu sholat berikutnya + hitung mundur per menit,
/// lokasi aktif + tanggal Masehi & Hijriah, kartu Lanjut baca, dan pintasan.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final summary = ref.watch(todayPrayerSummaryProvider);
    final ramadhan = ref.watch(ramadhanStatusSummaryProvider);
    final lastRead = ref.watch(lastReadPositionProvider).asData?.value;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.homeTitle),
        actions: [
          IconButton(
            onPressed: () => context.push(AppRoutes.settings),
            icon: const Icon(Icons.settings_outlined),
            tooltip: l10n.openSettingsTooltip,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _NextPrayerHeroCard(summary: summary),
          const SizedBox(height: 12),
          _RamadhanBannerCard(
            ramadhan: ramadhan,
            tzLabel: summary.location.tzLabel,
          ),
          if (lastRead != null) ...[
            const SizedBox(height: 16),
            _ContinueReadingCard(lastRead: lastRead),
          ],
          const SizedBox(height: 20),
          Text(
            l10n.shortcutsSectionTitle,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          const _HomeShortcutsGrid(),
        ],
      ),
    );
  }
}

class _NextPrayerHeroCard extends StatelessWidget {
  const _NextPrayerHeroCard({required this.summary});

  final TodayPrayerSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accent = context.nuraniAccent;

    final loc = summary.location;
    final next = summary.nextPrayer;
    final gregorian = IndonesianDateFormatter.formatGregorian(summary.wallNow);
    final hijri = IndonesianDateFormatter.formatHijri(
      summary.wallNow,
      dayOffset: summary.settings.hijriDayOffset,
    );

    final nextPrayerName = prayerSlotLabel(l10n, next.slot);
    final nextPrayerTime =
        DailyPrayerSchedule.formatHHmm(next.scheduledWallTime);
    final nextPrayerCountdown = formatPrayerCountdown(l10n, next.remaining);

    return Semantics(
      button: true,
      label: l10n.semanticNextPrayerCard(
        nextPrayerName,
        nextPrayerTime,
        nextPrayerCountdown,
      ),
      child: Card(
        margin: EdgeInsets.zero,
        color: colorScheme.primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => context.go(AppRoutes.prayer),
          child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 16,
                    color: colorScheme.onPrimary.withValues(alpha: 0.9),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      '${loc.name} · ${loc.tzLabel}',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colorScheme.onPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '$gregorian · $hijri',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onPrimary.withValues(alpha: 0.85),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.nextPrayerLabel,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colorScheme.onPrimary.withValues(alpha: 0.85),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          prayerSlotLabel(l10n, next.slot),
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: colorScheme.onPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        DailyPrayerSchedule.formatHHmm(next.scheduledWallTime),
                        style: theme.textTheme.headlineLarge?.copyWith(
                          color: colorScheme.onPrimary,
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 4),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: accent.goldContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          child: Text(
                            formatPrayerCountdown(l10n, next.remaining),
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: accent.onGoldContainer,
                              fontWeight: FontWeight.w700,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
    );
  }
}

/// Kartu pintasan Menu Khusus Ramadhan di Beranda (M5b).
class _RamadhanBannerCard extends StatelessWidget {
  const _RamadhanBannerCard({
    required this.ramadhan,
    required this.tzLabel,
  });

  final RamadhanStatusSummary ramadhan;
  final String tzLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accent = context.nuraniAccent;

    final subtitle = ramadhan.isCurrentlyRamadhan
        ? l10n.ramadhanHomeActiveDaySubtitle(
            ramadhan.currentRamadhanDay ?? 1,
            DailyPrayerSchedule.formatHHmm(ramadhan.todaySchedule.maghrib),
            tzLabel,
          )
        : l10n.ramadhanHomeCountdownDays(ramadhan.daysUntilRamadhan);

    return Card(
      margin: EdgeInsets.zero,
      color: accent.goldContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: accent.gold.withValues(alpha: 0.5)),
      ),
      child: ListTile(
        minTileHeight: 64,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: colorScheme.primary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.nights_stay_outlined,
            color: colorScheme.onPrimary,
          ),
        ),
        title: Text(
          l10n.ramadhanHomeBannerTitle(ramadhan.targetHijriYear),
          style: theme.textTheme.titleSmall?.copyWith(
            color: accent.onGoldContainer,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: accent.onGoldContainer.withValues(alpha: 0.9),
          ),
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: accent.onGoldContainer,
        ),
        onTap: () => context.push(AppRoutes.ramadhan),
      ),
    );
  }
}

/// Kartu "Lanjut baca" di Beranda (Q-07 / B-01); tersembunyi bila belum pernah baca.
class _ContinueReadingCard extends StatelessWidget {
  const _ContinueReadingCard({required this.lastRead});

  final LastReadPosition lastRead;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accent = context.nuraniAccent;

    return Card(
      margin: EdgeInsets.zero,
      color: colorScheme.primaryContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: accent.gold.withValues(alpha: 0.4)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push(
          AppRoutes.surahReader(
            lastRead.surahId,
            ayah: lastRead.ayahNumber,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: accent.goldContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.menu_book_outlined,
                  color: accent.onGoldContainer,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.continueReadingTitle,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.continueReadingSubtitle(
                        lastRead.surahNameLatin ?? '${lastRead.surahId}',
                        lastRead.ayahNumber,
                      ),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size(48, 48),
                ),
                onPressed: () => context.push(
                  AppRoutes.surahReader(
                    lastRead.surahId,
                    ayah: lastRead.ayahNumber,
                  ),
                ),
                child: Text(l10n.continueReadingAction),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeShortcutsGrid extends StatelessWidget {
  const _HomeShortcutsGrid();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = [
      (
        icon: Icons.menu_book_outlined,
        label: l10n.shortcutQuran,
        onTap: () => context.go(AppRoutes.quran),
      ),
      (
        icon: Icons.schedule_outlined,
        label: l10n.shortcutPrayer,
        onTap: () => context.go(AppRoutes.prayer),
      ),
      (
        icon: Icons.explore_outlined,
        label: l10n.shortcutQibla,
        onTap: () => context.push(AppRoutes.qibla),
      ),
      (
        icon: Icons.auto_stories_outlined,
        label: l10n.shortcutTahlil,
        onTap: () => context.go(AppRoutes.tahlil),
      ),
      (
        icon: Icons.volunteer_activism_outlined,
        label: l10n.shortcutDoa,
        onTap: () => context.go(AppRoutes.doa),
      ),
      (
        icon: Icons.nights_stay_outlined,
        label: l10n.shortcutRamadhan,
        onTap: () => context.push(AppRoutes.ramadhan),
      ),
    ];

    final textScale =
        (MediaQuery.textScalerOf(context).scale(16) / 16).clamp(1.0, 2.0);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        mainAxisExtent: 108 * textScale,
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        return _ShortcutCard(
          icon: item.icon,
          label: item.label,
          onTap: item.onTap,
        );
      },
    );
  }
}

class _ShortcutCard extends StatelessWidget {
  const _ShortcutCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Semantics(
      button: true,
      label: l10n.semanticShortcutCard(label),
      excludeSemantics: true,
      child: Card(
        margin: EdgeInsets.zero,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 28,
                  color: colorScheme.primary,
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
