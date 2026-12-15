import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nurani/app/l10n.dart';
import 'package:nurani/features/audio/domain/audio_models.dart';
import 'package:nurani/features/audio/presentation/audio_providers.dart';
import 'package:nurani/features/quran/presentation/quran_providers.dart';

/// Layar Kelola Unduhan Audio Murottal (Q-08):
/// - Pilih qari aktif (minimal 3 qari; bawaan Mishary Rashid Alafasy)
/// - Sakelar "Unduh hanya lewat Wi-Fi" (nyala bawaan)
/// - Daftar surah terunduh per qari, total ukuran, hapus per surah atau semua.
class ManageDownloadsScreen extends ConsumerWidget {
  const ManageDownloadsScreen({super.key});

  Future<bool> _confirmDeleteAll(BuildContext context) async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.confirmClearTitle),
        content: Text(l10n.confirmClearAudioMessage),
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
    return ok ?? false;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final audioPrefs = ref.watch(audioPreferencesControllerProvider);
    final downloadsAsync = ref.watch(downloadedSurahsProvider);
    final surahs = ref.watch(surahListProvider).value ?? const [];
    final surahNames = {for (final s in surahs) s.id: s.nameLatin};

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.audioManageDownloadsTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          Text(
            l10n.audioSelectQariTitle,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < kSupportedQaris.length; i++) ...[
                  ListTile(
                    leading: Icon(
                      audioPrefs.qariId == kSupportedQaris[i].id
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      color: audioPrefs.qariId == kSupportedQaris[i].id
                          ? colorScheme.primary
                          : colorScheme.onSurfaceVariant,
                    ),
                    title: Text(kSupportedQaris[i].name),
                    subtitle: Text(kSupportedQaris[i].style),
                    onTap: () {
                      ref
                          .read(audioPreferencesControllerProvider.notifier)
                          .setQariId(kSupportedQaris[i].id);
                    },
                  ),
                  if (i < kSupportedQaris.length - 1) const Divider(height: 1),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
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
          const Divider(height: 28),
          downloadsAsync.when(
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(),
              ),
            ),
            error: (err, _) => Text(
              err.toString(),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.error,
              ),
            ),
            data: (items) {
              final totalBytes = items.fold<int>(
                0,
                (sum, item) => sum + item.totalBytes,
              );

              if (items.isEmpty) {
                return Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Icon(
                          Icons.download_for_offline_outlined,
                          size: 40,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          l10n.audioDownloadsEmptyTitle,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l10n.audioDownloadsEmptyMessage,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              }

              // Kelompokkan per Qari
              final grouped = <int, List<DownloadedSurahInfo>>{};
              for (final item in items) {
                grouped.putIfAbsent(item.qariId, () => []).add(item);
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.audioTotalStorageLabel(
                            formatAudioByteSize(totalBytes),
                          ),
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () async {
                          final ok = await _confirmDeleteAll(context);
                          if (!ok) return;
                          await ref
                              .read(audioDownloadControllerProvider.notifier)
                              .deleteAll();
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(l10n.audioDownloadsClearedSnackbar),
                            ),
                          );
                        },
                        icon: Icon(
                          Icons.delete_outline,
                          color: colorScheme.error,
                        ),
                        label: Text(
                          l10n.audioDeleteAllAction,
                          style: TextStyle(color: colorScheme.error),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  for (final entry in grouped.entries) ...[
                    Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 6),
                      child: Text(
                        qariById(entry.key).name,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Card(
                      margin: EdgeInsets.zero,
                      child: Column(
                        children: [
                          for (var i = 0; i < entry.value.length; i++) ...[
                            ListTile(
                              title: Text(
                                '${entry.value[i].surahId}. ${surahNames[entry.value[i].surahId] ?? 'Surah ${entry.value[i].surahId}'}',
                              ),
                              subtitle: Text(
                                l10n.audioSurahDownloadedLabel(
                                  entry.value[i].ayahCount,
                                  formatAudioByteSize(
                                    entry.value[i].totalBytes,
                                  ),
                                ),
                              ),
                              trailing: IconButton(
                                tooltip: l10n.audioDeleteSurahTooltip,
                                onPressed: () async {
                                  await ref
                                      .read(
                                        audioDownloadControllerProvider
                                            .notifier,
                                      )
                                      .deleteSurah(
                                        qariId: entry.value[i].qariId,
                                        surahId: entry.value[i].surahId,
                                      );
                                },
                                icon: Icon(
                                  Icons.delete_outline,
                                  color: colorScheme.error,
                                ),
                              ),
                            ),
                            if (i < entry.value.length - 1)
                              const Divider(height: 1),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
