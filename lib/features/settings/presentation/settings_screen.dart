import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nurani/app/l10n.dart';
import 'package:nurani/app/router.dart';
import 'package:nurani/core/notifications/notification_providers.dart';
import 'package:nurani/features/audio/presentation/audio_providers.dart';
import 'package:nurani/features/prayer/domain/prayer_calculator.dart';
import 'package:nurani/features/prayer/presentation/prayer_providers.dart';
import 'package:nurani/features/prayer/presentation/widgets/location_picker_sheet.dart';
import 'package:nurani/features/prayer/presentation/widgets/prayer_corrections_sheet.dart';
import 'package:nurani/features/prayer/presentation/widgets/prayer_labels.dart';
import 'package:nurani/features/prayer/presentation/widgets/prayer_notification_sheet.dart';
import 'package:nurani/features/quran/domain/quran_models.dart';
import 'package:nurani/features/quran/presentation/quran_providers.dart';
import 'package:nurani/features/quran/presentation/widgets/reading_settings_sheet.dart';
import 'package:nurani/features/settings/presentation/about_providers.dart';
import 'package:nurani/features/settings/presentation/preferences_providers.dart';
import 'package:nurani/features/settings/presentation/theme_mode_provider.dart';

/// Layar Pengaturan lengkap (P-01..P-04):
/// - P-01 Tampilan: tema, slider ukuran huruf Arab & terjemahan + pratinjau langsung
/// - P-02 Sholat: lokasi, pengingat & adzan, koreksi manual, offset Hijriah
/// - P-03 Data: hapus semua bookmark, hapus semua favorit doa, hapus semua unduhan audio
/// - P-04 Tentang: versi, sumber data & lisensi, status tashih LPMQ, kontak, privasi.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<bool> _confirmClear(
    BuildContext context, {
    required String message,
  }) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.confirmClearTitle),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.deleteAction),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final themeMode = ref.watch(themeModeControllerProvider);
    final locState = ref.watch(activeLocationControllerProvider);
    final prayerSettings = ref.watch(prayerSettingsControllerProvider);
    final notifSettings =
        ref.watch(prayerNotificationSettingsControllerProvider);
    final prayerController = ref.read(prayerSettingsControllerProvider.notifier);
    final audioPrefs = ref.watch(audioPreferencesControllerProvider);
    final versionAsync = ref.watch(appVersionLabelProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settingsTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          // P-01: Tampilan
          Text(
            l10n.themeSectionTitle,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          SegmentedButton<ThemeMode>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment<ThemeMode>(
                value: ThemeMode.system,
                label: Text(
                  l10n.themeSystem,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                icon: const Icon(Icons.brightness_auto_outlined),
              ),
              ButtonSegment<ThemeMode>(
                value: ThemeMode.light,
                label: Text(
                  l10n.themeLight,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                icon: const Icon(Icons.light_mode_outlined),
              ),
              ButtonSegment<ThemeMode>(
                value: ThemeMode.dark,
                label: Text(
                  l10n.themeDark,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                icon: const Icon(Icons.dark_mode_outlined),
              ),
            ],
            selected: {themeMode},
            onSelectionChanged: (selection) {
              ref
                  .read(themeModeControllerProvider.notifier)
                  .setThemeMode(selection.first);
            },
          ),
          const Divider(height: 32),
          Text(
            l10n.readingSettingsTitle,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          const ReadingSettingsControls(),
          const SizedBox(height: 12),
          const _LiveReadingPreviewCard(),
          const Divider(height: 32),

          // P-02: Sholat
          Text(
            l10n.prayerSettingsSectionTitle,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.location_on_outlined),
            title: Text(l10n.activeLocationSettingLabel),
            subtitle: Text(
              '${locState.location.name} · ${locState.location.tzLabel}',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showLocationPickerSheet(context),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.notifications_outlined),
            title: Text(l10n.prayerReminderSettingsTitle),
            subtitle: Text(
              !notifSettings.hasAnyEnabled
                  ? l10n.prayerReminderSummaryOff
                  : (notifSettings.leadMinutes == 0
                      ? l10n.prayerReminderSummaryOnTime
                      : l10n.prayerReminderSummaryActive(
                          notifSettings.leadMinutes,
                        )),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showPrayerNotificationSheet(context),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.tune),
            title: Text(l10n.manualCorrectionTitle),
            subtitle: Text(
              prayerSettings.hasManualPrayerAdjustments
                  ? l10n.manualAdjustmentActiveNote
                  : l10n.kemenagStandardCaption,
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showPrayerCorrectionsSheet(context),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.hijriCorrectionLabel,
                      style: theme.textTheme.titleSmall,
                    ),
                    Text(
                      l10n.hijriCorrectionHint,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: l10n.decreaseMinuteTooltip,
                onPressed: prayerSettings.hijriDayOffset >
                        PrayerCalculationSettings.minHijriOffset
                    ? () => prayerController
                        .setHijriDayOffset(prayerSettings.hijriDayOffset - 1)
                    : null,
                icon: const Icon(Icons.remove_circle_outline),
              ),
              SizedBox(
                width: 60,
                child: Text(
                  l10n.hijriOffsetDays(
                    formatSignedOffset(prayerSettings.hijriDayOffset),
                  ),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.increaseMinuteTooltip,
                onPressed: prayerSettings.hijriDayOffset <
                        PrayerCalculationSettings.maxHijriOffset
                    ? () => prayerController
                        .setHijriDayOffset(prayerSettings.hijriDayOffset + 1)
                    : null,
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),
          const Divider(height: 32),

          // Q-08: Audio Murottal
          Text(
            l10n.audioSettingsSectionTitle,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.record_voice_over_outlined),
            title: Text(l10n.audioSelectQariTitle),
            subtitle: Text(audioPrefs.qari.name),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(AppRoutes.audioDownloads),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.audioWifiOnlyTitle),
            subtitle: Text(l10n.audioWifiOnlySubtitle),
            value: audioPrefs.wifiOnlyDownload,
            onChanged: (value) {
              ref
                  .read(audioPreferencesControllerProvider.notifier)
                  .setWifiOnlyDownload(value);
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.download_for_offline_outlined),
            title: Text(l10n.audioManageDownloadsTitle),
            subtitle: Text(l10n.audioManageDownloadsSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(AppRoutes.audioDownloads),
          ),
          const Divider(height: 32),

          // P-03: Data lokal
          Text(
            l10n.settingsDataSectionTitle,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.bookmark_remove_outlined, color: colorScheme.error),
            title: Text(l10n.clearBookmarksTitle),
            subtitle: Text(l10n.clearBookmarksSubtitle),
            onTap: () async {
              final ok = await _confirmClear(
                context,
                message: l10n.confirmClearBookmarksMessage,
              );
              if (!ok) return;
              final userRepo =
                  await ref.read(userQuranRepositoryProvider.future);
              await userRepo.clearAllBookmarks();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.bookmarksClearedSnackbar)),
              );
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.star_outline, color: colorScheme.error),
            title: Text(l10n.clearFavoriteDoasTitle),
            subtitle: Text(l10n.clearFavoriteDoasSubtitle),
            onTap: () async {
              final ok = await _confirmClear(
                context,
                message: l10n.confirmClearFavoriteDoasMessage,
              );
              if (!ok) return;
              final userRepo =
                  await ref.read(userQuranRepositoryProvider.future);
              await userRepo.clearAllFavoriteDoas();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.favoriteDoasClearedSnackbar)),
              );
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.delete_sweep_outlined, color: colorScheme.error),
            title: Text(l10n.clearAudioDownloadsTitle),
            subtitle: Text(l10n.clearAudioDownloadsSubtitle),
            onTap: () async {
              final ok = await _confirmClear(
                context,
                message: l10n.confirmClearAudioMessage,
              );
              if (!ok) return;
              await ref.read(audioStorageCleanerProvider).clearDownloadedAudio();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.audioDownloadsClearedSnackbar)),
              );
            },
          ),
          const Divider(height: 32),

          // P-04: Tentang aplikasi
          Text(
            l10n.settingsAboutSectionTitle,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.info_outline),
            title: Text(l10n.aboutVersionLabel),
            subtitle: Text(versionAsync.value ?? '1.0.0 (1)'),
          ),
          const SizedBox(height: 4),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.aboutSourcesTitle,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '• ${l10n.aboutSourceQuran}',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '• ${l10n.aboutSourceTranslation}',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '• ${l10n.aboutSourceFont}',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '• ${l10n.aboutSourceAudio(audioPrefs.qari.name)}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.verified_outlined),
            title: Text(l10n.aboutTashihTitle),
            subtitle: Text(l10n.aboutTashihValue),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.mail_outline),
            title: Text(l10n.aboutContactTitle),
            subtitle: Text(l10n.aboutContactValue),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.privacy_tip_outlined),
            title: Text(l10n.aboutPrivacyTitle),
            subtitle: Text(l10n.aboutPrivacySummary),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(AppRoutes.privacyPolicy),
          ),
        ],
      ),
    );
  }
}

/// Kartu pratinjau ukuran huruf Arab & terjemahan secara langsung (P-01).
/// Mengambil Al-Fatihah ayat 1 langsung dari `quran.db` (tidak pernah diketik manual).
class _LiveReadingPreviewCard extends ConsumerWidget {
  const _LiveReadingPreviewCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final prefs = ref.watch(readingPreferencesControllerProvider);
    final fatihahAsync = ref.watch(surahDetailProvider(1));

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.settingsPreviewTitle,
              style: theme.textTheme.labelMedium?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            fatihahAsync.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (_, _) => const SizedBox.shrink(),
              data: (detail) {
                if (detail == null || detail.ayahs.isEmpty) {
                  return const SizedBox.shrink();
                }
                final sample = detail.ayahs.first;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Directionality(
                      textDirection: TextDirection.rtl,
                      child: Text(
                        sample.textArabic,
                        key: const ValueKey('settings-preview-arabic'),
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontFamily: 'AmiriQuran',
                          fontSize: prefs.arabicFontSize,
                          height: ReadingPreferences.arabicLineHeight,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      sample.textTranslationId,
                      key: const ValueKey('settings-preview-translation'),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: prefs.translationFontSize,
                        height: ReadingPreferences.translationLineHeight,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
