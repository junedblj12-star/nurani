import 'package:material_ui/material_ui.dart';
import 'package:nurani/app/l10n.dart';
import 'package:nurani/app/theme.dart';
import 'package:nurani/features/quran/domain/quran_models.dart';
import 'package:nurani/features/quran/presentation/widgets/ayah_number_badge.dart';

/// Kartu satu ayat Al-Quran dengan teks Arab Uthmani RTL, nomor berbingkai,
/// transliterasi opsional, terjemahan Indonesia, dan sorotan lompat ayat.
class AyahTile extends StatelessWidget {
  const AyahTile({
    required this.ayah,
    required this.readingPreferences,
    this.isBookmarked = false,
    this.isHighlighted = false,
    this.onLongPress,
    super.key,
  });

  final Ayah ayah;
  final ReadingPreferences readingPreferences;
  final bool isBookmarked;
  final bool isHighlighted;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accent = context.nuraniAccent;

    final showTransliteration = readingPreferences.showTransliteration &&
        ayah.textTransliteration != null &&
        ayah.textTransliteration!.isNotEmpty;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      color: isHighlighted
          ? accent.goldContainer.withValues(alpha: 0.65)
          : Colors.transparent,
      child: InkWell(
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  AyahNumberBadge(number: ayah.ayahNumber, size: 34),
                  const SizedBox(width: 10),
                  Text(
                    l10n.ayahPageJuzLabel(ayah.juzNumber, ayah.pageNumber),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (ayah.isSajda) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: accent.goldContainer,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        l10n.sajdaBadge,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: accent.onGoldContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                  const Spacer(),
                  if (isBookmarked)
                    Icon(
                      Icons.bookmark,
                      size: 20,
                      color: colorScheme.primary,
                      semanticLabel: l10n.addBookmarkAction,
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Directionality(
                textDirection: TextDirection.rtl,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Text(
                    ayah.textArabic,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontFamily: 'AmiriQuran',
                      fontSize: readingPreferences.arabicFontSize,
                      height: ReadingPreferences.arabicLineHeight,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
              ),
              if (showTransliteration) ...[
                const SizedBox(height: 10),
                Text(
                  ayah.textTransliteration!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontStyle: FontStyle.italic,
                    color: colorScheme.primary,
                    height: 1.5,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Text(
                ayah.textTranslationId,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: readingPreferences.translationFontSize,
                  height: ReadingPreferences.translationLineHeight,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
