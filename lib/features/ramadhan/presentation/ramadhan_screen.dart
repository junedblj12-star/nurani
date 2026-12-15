import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nurani/app/l10n.dart';
import 'package:nurani/app/theme.dart';
import 'package:nurani/core/notifications/notification_providers.dart';
import 'package:nurani/features/prayer/domain/prayer_calculator.dart';
import 'package:nurani/features/prayer/presentation/prayer_providers.dart';
import 'package:nurani/features/prayer/presentation/widgets/prayer_labels.dart';
import 'package:nurani/features/ramadhan/domain/ramadhan_models.dart';
import 'package:nurani/features/ramadhan/presentation/ramadhan_providers.dart';
import 'package:share_plus/share_plus.dart';

const List<String> _shortMonthsId = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

/// Layar Menu Khusus Ramadhan (M5b):
/// - Kartu hitung mundur Imsak / Buka Puasa (Maghrib) & hari Ramadhan
/// - Tab 1: Jadwal Imsakiyah 30 hari standar Kemenag RI
/// - Tab 2: Pengingat Sahur & Berbuka (terhubung ke sistem notifikasi M5)
/// - Tab 3: Panduan Niat & Doa Ramadhan (dari file data terverifikasi)
class RamadhanScreen extends ConsumerWidget {
  const RamadhanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final summary = ref.watch(todayPrayerSummaryProvider);
    final ramadhan = ref.watch(ramadhanStatusSummaryProvider);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.ramadhanTitle),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: _RamadhanHeroCard(
                ramadhan: ramadhan,
                locationName: summary.location.name,
                tzLabel: summary.location.tzLabel,
              ),
            ),
            TabBar(
              tabs: [
                Tab(text: l10n.ramadhanTabImsakiyah),
                Tab(text: l10n.ramadhanTabReminders),
                Tab(text: l10n.ramadhanTabGuides),
              ],
            ),
            const Expanded(
              child: TabBarView(
                children: [
                  _ImsakiyahTab(),
                  _RamadhanRemindersTab(),
                  _RamadhanGuidesTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RamadhanHeroCard extends StatelessWidget {
  const _RamadhanHeroCard({
    required this.ramadhan,
    required this.locationName,
    required this.tzLabel,
  });

  final RamadhanStatusSummary ramadhan;
  final String locationName;
  final String tzLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accent = context.nuraniAccent;

    final statusBadge = ramadhan.isCurrentlyRamadhan
        ? l10n.ramadhanActiveDayBadge(
            ramadhan.currentRamadhanDay ?? 1,
            ramadhan.targetHijriYear,
          )
        : l10n.ramadhanDaysRemainingBadge(
            ramadhan.daysUntilRamadhan,
            ramadhan.targetHijriYear,
          );

    final phaseLabel = switch (ramadhan.phase) {
      RamadhanFastingPhase.beforeImsak => l10n.ramadhanCountdownToImsak,
      RamadhanFastingPhase.fastingUntilMaghrib => l10n.ramadhanCountdownToIftar,
      RamadhanFastingPhase.afterMaghrib =>
        l10n.ramadhanCountdownToTomorrowImsak,
    };

    return Card(
      margin: EdgeInsets.zero,
      color: colorScheme.primary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: accent.goldContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    child: Text(
                      statusBadge,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: accent.onGoldContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  '$locationName · $tzLabel',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onPrimary.withValues(alpha: 0.9),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        phaseLabel,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colorScheme.onPrimary.withValues(alpha: 0.85),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        formatPrayerCountdown(
                          l10n,
                          ramadhan.nextMilestoneRemaining,
                        ),
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: colorScheme.onPrimary,
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  DailyPrayerSchedule.formatHHmm(ramadhan.nextMilestoneTime),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: colorScheme.onPrimary,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: colorScheme.onPrimary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _MiniTimeCell(
                    label: l10n.prayerImsak,
                    value: DailyPrayerSchedule.formatHHmm(
                      ramadhan.todaySchedule.imsak,
                    ),
                  ),
                  _MiniTimeCell(
                    label: l10n.prayerSubuh,
                    value: DailyPrayerSchedule.formatHHmm(
                      ramadhan.todaySchedule.subuh,
                    ),
                  ),
                  _MiniTimeCell(
                    label: l10n.ramadhanIftarColumnLabel,
                    value: DailyPrayerSchedule.formatHHmm(
                      ramadhan.todaySchedule.maghrib,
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

class _MiniTimeCell extends StatelessWidget {
  const _MiniTimeCell({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onPrimary = theme.colorScheme.onPrimary;

    return Column(
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: onPrimary.withValues(alpha: 0.85),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            color: onPrimary,
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _ImsakiyahTab extends ConsumerWidget {
  const _ImsakiyahTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final summary = ref.watch(todayPrayerSummaryProvider);
    final ramadhan = ref.watch(ramadhanStatusSummaryProvider);
    final entries = ref.watch(ramadhanImsakiyah30DaysProvider);

    const tabularStyle = TextStyle(
      fontFeatures: [FontFeature.tabularFigures()],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: Text(
            l10n.ramadhanImsakiyahCaption(
              ramadhan.targetHijriYear,
              summary.location.name,
              summary.location.tzLabel,
            ),
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: SingleChildScrollView(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: DataTable(
                columnSpacing: 16,
                horizontalMargin: 12,
                headingRowHeight: 42,
                dataRowMinHeight: 42,
                dataRowMaxHeight: 46,
                columns: [
                  DataColumn(label: Text(l10n.ramadhanDayColumnLabel)),
                  DataColumn(label: Text(l10n.ramadhanDateColumnLabel)),
                  DataColumn(label: Text(l10n.prayerImsak)),
                  DataColumn(label: Text(l10n.prayerSubuh)),
                  DataColumn(label: Text(l10n.prayerDzuhur)),
                  DataColumn(label: Text(l10n.prayerAshar)),
                  DataColumn(label: Text(l10n.ramadhanIftarColumnLabel)),
                  DataColumn(label: Text(l10n.prayerIsya)),
                ],
                rows: [
                  for (final entry in entries)
                    DataRow(
                      color: WidgetStatePropertyAll(
                        entry.isToday ? colorScheme.primaryContainer : null,
                      ),
                      cells: [
                        DataCell(
                          Text(
                            '${entry.ramadhanDay}',
                            style: tabularStyle.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        DataCell(
                          Text(
                            '${entry.gregorianDate.day} ${_shortMonthsId[entry.gregorianDate.month - 1]}',
                            style: tabularStyle,
                          ),
                        ),
                        DataCell(
                          Text(
                            DailyPrayerSchedule.formatHHmm(
                              entry.schedule.imsak,
                            ),
                            style: tabularStyle.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        DataCell(
                          Text(
                            DailyPrayerSchedule.formatHHmm(
                              entry.schedule.subuh,
                            ),
                            style: tabularStyle,
                          ),
                        ),
                        DataCell(
                          Text(
                            DailyPrayerSchedule.formatHHmm(
                              entry.schedule.dzuhur,
                            ),
                            style: tabularStyle,
                          ),
                        ),
                        DataCell(
                          Text(
                            DailyPrayerSchedule.formatHHmm(
                              entry.schedule.ashar,
                            ),
                            style: tabularStyle,
                          ),
                        ),
                        DataCell(
                          Text(
                            DailyPrayerSchedule.formatHHmm(
                              entry.schedule.maghrib,
                            ),
                            style: tabularStyle.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colorScheme.primary,
                            ),
                          ),
                        ),
                        DataCell(
                          Text(
                            DailyPrayerSchedule.formatHHmm(
                              entry.schedule.isya,
                            ),
                            style: tabularStyle,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RamadhanRemindersTab extends ConsumerWidget {
  const _RamadhanRemindersTab();

  Future<void> _ensurePermissionIfEnabling(
    BuildContext context,
    WidgetRef ref,
    bool enable,
  ) async {
    if (!enable) return;
    final perms = await ref
        .read(notificationPermissionsControllerProvider.notifier)
        .refresh();
    if (perms.notificationsGranted || !context.mounted) return;
    await ref
        .read(notificationPermissionsControllerProvider.notifier)
        .requestNotifications();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final settings = ref.watch(ramadhanReminderSettingsControllerProvider);
    final controller =
        ref.read(ramadhanReminderSettingsControllerProvider.notifier);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    l10n.sahurReminderTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(l10n.sahurReminderSubtitle),
                  value: settings.sahurEnabled,
                  onChanged: (value) async {
                    await _ensurePermissionIfEnabling(context, ref, value);
                    await controller.setSahurEnabled(value);
                  },
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final minutes in kSupportedSahurLeadMinutes)
                      ChoiceChip(
                        label: Text(l10n.sahurMinutesBeforeLabel(minutes)),
                        selected: settings.sahurMinutesBeforeImsak == minutes,
                        onSelected: (_) =>
                            controller.setSahurMinutesBeforeImsak(minutes),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    l10n.iftarReminderTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(l10n.iftarReminderSubtitle),
                  value: settings.iftarEnabled,
                  onChanged: (value) async {
                    await _ensurePermissionIfEnabling(context, ref, value);
                    await controller.setIftarEnabled(value);
                  },
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final minutes in kSupportedIftarLeadMinutes)
                      ChoiceChip(
                        label: Text(
                          minutes == 0
                              ? l10n.iftarOnTimeLabel
                              : l10n.iftarMinutesBeforeLabel(minutes),
                        ),
                        selected:
                            settings.iftarMinutesBeforeMaghrib == minutes,
                        onSelected: (_) =>
                            controller.setIftarMinutesBeforeMaghrib(minutes),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.tonalIcon(
          style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
          onPressed: () async {
            final messenger = ScaffoldMessenger.of(context);
            await ref
                .read(prayerNotificationSettingsControllerProvider.notifier)
                .sendTestNotification10Seconds();
            if (!context.mounted) return;
            messenger.showSnackBar(
              SnackBar(content: Text(l10n.testNotificationScheduledSnackbar)),
            );
          },
          icon: const Icon(Icons.notifications_active_outlined),
          label: Text(l10n.testNotificationAction),
        ),
        const SizedBox(height: 12),
        Text(
          l10n.ramadhanReminderNote,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _RamadhanGuidesTab extends ConsumerWidget {
  const _RamadhanGuidesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accent = context.nuraniAccent;
    final datasetAsync = ref.watch(ramadhanDoaDatasetProvider);

    return datasetAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(l10n.loadErrorMessage),
        ),
      ),
      data: (dataset) {
        if (dataset.isEmpty) {
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: accent.goldContainer,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            child: Text(
                              l10n.ramadhanDoaEmptyTitle,
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: accent.onGoldContainer,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.ramadhanDoaEmptyMessage,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: dataset.items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final item = dataset.items[index];
            final formatted =
                '${item.title}\n\n${item.arabic}\n\n${item.translationId}\n\n(${item.source})';
            return Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      item.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Directionality(
                      textDirection: TextDirection.rtl,
                      child: Text(
                        item.arabic,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontFamily: 'AmiriQuran',
                          fontSize: 28,
                          height: 2.0,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                    if (item.latin.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        item.latin,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontStyle: FontStyle.italic,
                          color: colorScheme.primary,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Text(
                      item.translationId,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.doaSourceLabel(item.source),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      l10n.doaReviewedByLabel(item.reviewedBy),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          tooltip: l10n.copyAyahAction,
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: formatted));
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(l10n.ayahCopiedSnackbar)),
                            );
                          },
                          icon: const Icon(Icons.copy_outlined),
                        ),
                        IconButton(
                          tooltip: l10n.shareAyahAction,
                          onPressed: () =>
                              SharePlus.instance.share(ShareParams(text: formatted)),
                          icon: const Icon(Icons.share_outlined),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
