import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nurani/app/l10n.dart';
import 'package:nurani/app/router.dart';
import 'package:nurani/app/theme.dart';
import 'package:nurani/features/quran/domain/quran_models.dart';
import 'package:nurani/features/quran/domain/quran_search_query.dart';
import 'package:nurani/features/quran/presentation/quran_providers.dart';

/// Menampilkan hasil pencarian FTS5 (Q-05): jumlah total, maksimal 200 hasil,
/// rujukan surah:ayat, dan potongan teks dengan kata yang disorot.
class QuranSearchResultsView extends ConsumerWidget {
  const QuranSearchResultsView({
    required this.query,
    super.key,
  });

  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final resultsAsync = ref.watch(quranSearchResultsProvider(query));

    return resultsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.loadErrorMessage),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () =>
                    ref.invalidate(quranSearchResultsProvider(query)),
                child: Text(l10n.retryAction),
              ),
            ],
          ),
        ),
      ),
      data: (page) {
        if (page.totalCount == 0 || page.items.isEmpty) {
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 340),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.search_off_outlined,
                      size: 48,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.searchNoResultsTitle,
                      style: theme.textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.searchNoResultsMessage,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final summaryText = page.isTruncated
            ? l10n.searchResultsTruncatedCount(
                page.items.length,
                page.totalCount,
              )
            : l10n.searchResultsCount(page.totalCount);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
              child: Text(
                summaryText,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.separated(
                itemCount: page.items.length,
                separatorBuilder: (_, _) => const Divider(height: 1, indent: 16),
                itemBuilder: (context, index) {
                  final item = page.items[index];
                  return _SearchResultTile(
                    item: item,
                    terms: page.terms,
                    isArabic: page.isArabic,
                    onTap: () => context.push(
                      AppRoutes.surahReader(
                        item.surahId,
                        ayah: item.ayahNumber,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SearchResultTile extends StatelessWidget {
  const _SearchResultTile({
    required this.item,
    required this.terms,
    required this.isArabic,
    required this.onTap,
  });

  final QuranSearchResultItem item;
  final List<String> terms;
  final bool isArabic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accent = context.nuraniAccent;

    final snippetText = isArabic ? item.textArabic : item.textTranslationId;
    final spans = buildHighlightedSnippet(
      text: snippetText,
      terms: terms,
      isArabic: isArabic,
    );

    final baseSnippetStyle = isArabic
        ? TextStyle(
            fontFamily: 'AmiriQuran',
            fontSize: 22,
            height: 1.9,
            color: colorScheme.onSurface,
          )
        : theme.textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurface,
            height: 1.5,
          );

    final highlightStyle = baseSnippetStyle?.copyWith(
      backgroundColor: accent.goldContainer,
      color: accent.onGoldContainer,
      fontWeight: FontWeight.w700,
    );

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: accent.goldContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    child: Text(
                      '${item.surahNameLatin}:${item.ayahNumber}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: accent.onGoldContainer,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: colorScheme.onSurfaceVariant,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Directionality(
              textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
              child: Text.rich(
                TextSpan(
                  style: baseSnippetStyle,
                  children: [
                    for (final span in spans)
                      TextSpan(
                        text: span.text,
                        style: span.isHighlighted ? highlightStyle : null,
                      ),
                  ],
                ),
                textAlign: isArabic ? TextAlign.right : TextAlign.left,
              ),
            ),
            if (isArabic) ...[
              const SizedBox(height: 6),
              Text(
                item.textTranslationId,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
