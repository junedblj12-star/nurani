import 'package:material_ui/material_ui.dart';
import 'package:nurani/app/l10n.dart';
import 'package:nurani/app/theme.dart';
import 'package:nurani/features/quran/domain/quran_models.dart';

/// Header surah pada layar baca Al-Quran beserta Basmalah (kecuali Al-Fatihah & At-Taubah).
class SurahHeaderCard extends StatelessWidget {
  const SurahHeaderCard({
    required this.surah,
    required this.readingPreferences,
    super.key,
  });

  final Surah surah;
  final ReadingPreferences readingPreferences;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accent = context.nuraniAccent;

    final revelationLabel = surah.revelationType == RevelationType.madaniyah
        ? l10n.revelationMadaniyah
        : l10n.revelationMakkiyah;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: accent.gold.withValues(alpha: 0.4),
              ),
            ),
            child: Column(
              children: [
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: Text(
                    surah.nameArabic,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'AmiriQuran',
                      fontSize: 30,
                      height: 1.8,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  surah.nameLatin,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  surah.displayMeaning,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: accent.goldContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    l10n.surahMetaSummary(revelationLabel, surah.ayahCount),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: accent.onGoldContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (surah.hasBismillahHeader) ...[
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Text(
                  surah.bismillah!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'AmiriQuran',
                    fontSize: readingPreferences.arabicFontSize,
                    height: ReadingPreferences.arabicLineHeight,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
