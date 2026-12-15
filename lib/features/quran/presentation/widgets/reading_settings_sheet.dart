import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nurani/app/l10n.dart';
import 'package:nurani/features/quran/domain/quran_models.dart';
import 'package:nurani/features/settings/presentation/preferences_providers.dart';

/// Kontrol pengaturan ukuran huruf Arab (5 tingkat), terjemahan (5 tingkat),
/// dan sakelar transliterasi Latin yang berlaku langsung tanpa restart.
class ReadingSettingsControls extends ConsumerWidget {
  const ReadingSettingsControls({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final prefs = ref.watch(readingPreferencesControllerProvider);
    final controller = ref.read(readingPreferencesControllerProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.arabicFontSizeLabel,
                style: theme.textTheme.titleSmall,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              l10n.fontLevelLabel(prefs.arabicFontLevel),
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        Slider(
          value: prefs.arabicFontLevel.toDouble(),
          min: ReadingPreferences.minLevel.toDouble(),
          max: ReadingPreferences.maxLevel.toDouble(),
          divisions: ReadingPreferences.maxLevel - ReadingPreferences.minLevel,
          label: '${prefs.arabicFontLevel}',
          onChanged: (value) => controller.setArabicFontLevel(value.round()),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.translationFontSizeLabel,
                style: theme.textTheme.titleSmall,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              l10n.fontLevelLabel(prefs.translationFontLevel),
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        Slider(
          value: prefs.translationFontLevel.toDouble(),
          min: ReadingPreferences.minLevel.toDouble(),
          max: ReadingPreferences.maxLevel.toDouble(),
          divisions: ReadingPreferences.maxLevel - ReadingPreferences.minLevel,
          label: '${prefs.translationFontLevel}',
          onChanged: (value) =>
              controller.setTranslationFontLevel(value.round()),
        ),
        const SizedBox(height: 4),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.showTransliterationLabel),
          subtitle: Text(l10n.showTransliterationHint),
          value: prefs.showTransliteration,
          onChanged: controller.setShowTransliteration,
        ),
      ],
    );
  }
}

Future<void> showReadingSettingsSheet(BuildContext context) {
  final l10n = context.l10n;
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) {
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.readingSettingsTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              const ReadingSettingsControls(),
            ],
          ),
        ),
      );
    },
  );
}
