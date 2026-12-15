import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nurani/app/l10n.dart';
import 'package:nurani/app/theme.dart';
import 'package:nurani/features/audio/domain/audio_models.dart';
import 'package:nurani/features/audio/presentation/audio_providers.dart';

String audioErrorMessage(AppLocalizations l10n, AudioPlaybackErrorCode code) {
  return switch (code) {
    AudioPlaybackErrorCode.offlineNotDownloaded =>
      l10n.audioErrorOfflineNotDownloaded,
    AudioPlaybackErrorCode.backendNotConfigured =>
      l10n.audioErrorBackendNotConfigured,
    AudioPlaybackErrorCode.wifiRequiredForDownload =>
      l10n.audioErrorWifiRequired,
    AudioPlaybackErrorCode.playbackFailed => l10n.audioErrorPlaybackFailed,
  };
}

/// Bilah pemutar audio murottal tersemat di bawah layar baca Al-Quran (Q-08).
/// Menampilkan atribusi wajib `"Qari: [nama] · Sumber: [nama sumber]"`, kontrol
/// putar/jeda/sebelumnya/berikutnya, mode ulang hafalan (1/3/5/7× & rentang),
/// dan pesan error ramah bila offline & belum diunduh.
class MurottalPlayerBar extends ConsumerWidget {
  const MurottalPlayerBar({super.key});

  Future<void> _showRepeatSheet(
    BuildContext context,
    WidgetRef ref,
    AudioPlaybackState playback,
  ) async {
    final l10n = context.l10n;
    final total = playback.totalAyahs ?? 7;
    final startCtrl = TextEditingController(
      text: playback.repeatConfig.rangeStartAyah?.toString() ?? '',
    );
    final endCtrl = TextEditingController(
      text: playback.repeatConfig.rangeEndAyah?.toString() ?? '',
    );

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Consumer(
          builder: (context, ref, _) {
            final current = ref.watch(audioPlayerControllerProvider);
            final theme = Theme.of(context);
            return SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  20,
                  4,
                  20,
                  20 + MediaQuery.viewInsetsOf(context).bottom,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.audioRepeatSheetTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      l10n.audioRepeatPerAyahLabel,
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final count
                            in AudioRepeatConfig.allowedAyahRepeatCounts)
                          ChoiceChip(
                            label: Text(l10n.audioRepeatCountChip(count)),
                            selected:
                                current.repeatConfig.ayahRepeatCount == count,
                            onSelected: (_) {
                              ref
                                  .read(audioPlayerControllerProvider.notifier)
                                  .setAyahRepeatCount(count);
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.audioRepeatRangeLabel,
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: startCtrl,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: l10n.audioRepeatStartLabel,
                              hintText: '1',
                              border: const OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: endCtrl,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: l10n.audioRepeatEndLabel,
                              hintText: '$total',
                              border: const OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (current.repeatConfig.hasRange)
                          TextButton(
                            onPressed: () {
                              ref
                                  .read(audioPlayerControllerProvider.notifier)
                                  .setRepeatRange(null, null);
                              Navigator.of(sheetContext).pop();
                            },
                            child: Text(l10n.audioRepeatClearRangeAction),
                          ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: () {
                            final start = int.tryParse(startCtrl.text.trim());
                            final end = int.tryParse(endCtrl.text.trim());
                            if (start != null &&
                                end != null &&
                                start >= 1 &&
                                end >= start &&
                                end <= total) {
                              ref
                                  .read(audioPlayerControllerProvider.notifier)
                                  .setRepeatRange(start, end);
                            }
                            Navigator.of(sheetContext).pop();
                          },
                          child: Text(l10n.audioRepeatApplyAction),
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

    startCtrl.dispose();
    endCtrl.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playback = ref.watch(audioPlayerControllerProvider);
    if (!playback.isVisible) return const SizedBox.shrink();

    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accent = context.nuraniAccent;
    final controller = ref.read(audioPlayerControllerProvider.notifier);

    final surahName = playback.surahName ?? '';
    final ayah = playback.currentAyah ?? 1;
    final total = playback.totalAyahs ?? 1;

    return Material(
      elevation: 6,
      color: colorScheme.surfaceContainerHigh,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              l10n.audioNowPlayingLabel(surahName, ayah, total),
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (playback.isPlayingOfflineFile)
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  color: colorScheme.primaryContainer,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  child: Text(
                                    l10n.audioOfflineModeBadge,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: colorScheme.onPrimaryContainer,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            if (playback.repeatConfig.ayahRepeatCount > 1)
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  color: accent.goldContainer,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  child: Text(
                                    l10n.audioRepeatCountChip(
                                      playback.repeatConfig.ayahRepeatCount,
                                    ),
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: accent.onGoldContainer,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            if (playback.repeatConfig.hasRange)
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  color: accent.goldContainer,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  child: Text(
                                    l10n.audioRepeatRangeActiveBadge(
                                      playback.repeatConfig.rangeStartAyah!,
                                      playback.repeatConfig.rangeEndAyah!,
                                    ),
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: accent.onGoldContainer,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          playback.attributionLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.audioStopTooltip,
                    onPressed: controller.stop,
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              if (playback.status == AudioPlaybackStatus.error &&
                  playback.errorCode != null) ...[
                const SizedBox(height: 6),
                Text(
                  audioErrorMessage(l10n, playback.errorCode!),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.error,
                  ),
                ),
              ],
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    tooltip: l10n.audioRepeatTooltip,
                    onPressed: () => _showRepeatSheet(context, ref, playback),
                    icon: Icon(
                      Icons.repeat,
                      color: (playback.repeatConfig.ayahRepeatCount > 1 ||
                              playback.repeatConfig.hasRange)
                          ? colorScheme.primary
                          : null,
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.audioPrevAyahTooltip,
                    onPressed: ayah > 1 ? controller.playPreviousAyah : null,
                    icon: const Icon(Icons.skip_previous),
                  ),
                  if (playback.status == AudioPlaybackStatus.loading)
                    const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      ),
                    )
                  else
                    IconButton.filled(
                      tooltip: playback.isPlaying
                          ? l10n.audioPauseTooltip
                          : l10n.audioPlayTooltip,
                      onPressed: controller.togglePlayPause,
                      icon: Icon(
                        playback.isPlaying ? Icons.pause : Icons.play_arrow,
                      ),
                    ),
                  IconButton(
                    tooltip: l10n.audioNextAyahTooltip,
                    onPressed: ayah < total ? controller.playNextAyah : null,
                    icon: const Icon(Icons.skip_next),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
