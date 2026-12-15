import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nurani/app/l10n.dart';
import 'package:nurani/features/prayer/domain/prayer_calculator.dart';
import 'package:nurani/features/prayer/presentation/prayer_providers.dart';
import 'package:nurani/features/prayer/presentation/widgets/prayer_labels.dart';

/// Lembar koreksi manual jadwal sholat (S-06): -10..+10 menit per waktu,
/// madzhab Ashar Syafi'i/Hanafi, dan tombol kembalikan ke bawaan Kemenag.
Future<void> showPrayerCorrectionsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => const _PrayerCorrectionsSheet(),
  );
}

class _PrayerCorrectionsSheet extends ConsumerWidget {
  const _PrayerCorrectionsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final settings = ref.watch(prayerSettingsControllerProvider);
    final controller = ref.read(prayerSettingsControllerProvider.notifier);

    final editableSlots = <(PrayerTimeSlot, int)>[
      (PrayerTimeSlot.subuh, settings.subuhOffset),
      (PrayerTimeSlot.terbit, settings.terbitOffset),
      (PrayerTimeSlot.dzuhur, settings.dzuhurOffset),
      (PrayerTimeSlot.ashar, settings.asharOffset),
      (PrayerTimeSlot.maghrib, settings.maghribOffset),
      (PrayerTimeSlot.isya, settings.isyaOffset),
    ];

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.manualCorrectionTitle,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.madhabAsharLabel,
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            SegmentedButton<AsrMadhabOption>(
              segments: [
                ButtonSegment<AsrMadhabOption>(
                  value: AsrMadhabOption.syafii,
                  label: Text(l10n.madhabSyafii),
                ),
                ButtonSegment<AsrMadhabOption>(
                  value: AsrMadhabOption.hanafi,
                  label: Text(l10n.madhabHanafi),
                ),
              ],
              selected: {settings.madhab},
              onSelectionChanged: (selection) {
                controller.setMadhab(selection.first);
              },
            ),
            const SizedBox(height: 18),
            Text(
              l10n.minuteCorrectionSectionLabel,
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            for (final (slot, offset) in editableSlots)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        prayerSlotLabel(l10n, slot),
                        style: theme.textTheme.bodyLarge,
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.decreaseMinuteTooltip,
                      onPressed: offset > PrayerCalculationSettings.minMinuteOffset
                          ? () => controller.setSlotOffset(slot, offset - 1)
                          : null,
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    SizedBox(
                      width: 68,
                      child: Text(
                        l10n.minuteOffsetValue(formatSignedOffset(offset)),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.increaseMinuteTooltip,
                      onPressed: offset < PrayerCalculationSettings.maxMinuteOffset
                          ? () => controller.setSlotOffset(slot, offset + 1)
                          : null,
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(48, 48),
              ),
              onPressed: settings.hasManualPrayerAdjustments
                  ? controller.resetToKemenagDefault
                  : null,
              icon: const Icon(Icons.restart_alt),
              label: Text(l10n.resetKemenagDefaultAction),
            ),
          ],
        ),
      ),
    );
  }
}
