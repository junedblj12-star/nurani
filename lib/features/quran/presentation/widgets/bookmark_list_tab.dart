import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nurani/app/l10n.dart';
import 'package:nurani/app/router.dart';
import 'package:nurani/app/theme.dart';
import 'package:nurani/features/quran/domain/quran_models.dart';
import 'package:nurani/features/quran/presentation/quran_providers.dart';

/// Tab Bookmark (Q-06): daftar terbaru dulu, tap membuka ayat,
/// geser untuk hapus dengan opsi batal.
class BookmarkListTab extends ConsumerWidget {
  const BookmarkListTab({super.key});

  Future<void> _deleteWithUndo(
    BuildContext context,
    WidgetRef ref,
    BookmarkDisplayItem item,
  ) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final userRepo = await ref.read(userQuranRepositoryProvider.future);
    await userRepo.removeBookmark(
      surahId: item.surahId,
      ayahNumber: item.ayahNumber,
    );

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            l10n.bookmarkDeletedSnackbar(item.surahNameLatin, item.ayahNumber),
          ),
          action: SnackBarAction(
            label: l10n.undoAction,
            onPressed: () {
              userRepo.addBookmark(
                surahId: item.surahId,
                ayahNumber: item.ayahNumber,
                createdAt: item.createdAt,
              );
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bookmarksAsync = ref.watch(bookmarkDisplayListProvider);

    return bookmarksAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.loadErrorMessage),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => ref.invalidate(bookmarkDisplayListProvider),
              child: Text(l10n.retryAction),
            ),
          ],
        ),
      ),
      data: (bookmarks) {
        if (bookmarks.isEmpty) {
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 340),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.bookmark_border,
                      size: 48,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.bookmarksEmptyTitle,
                      style: theme.textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.bookmarksEmptyMessage,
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

        return ListView.separated(
          itemCount: bookmarks.length,
          separatorBuilder: (_, _) => const Divider(height: 1, indent: 16),
          itemBuilder: (context, index) {
            final item = bookmarks[index];
            return Dismissible(
              key: ValueKey('bookmark_${item.surahId}_${item.ayahNumber}'),
              direction: DismissDirection.endToStart,
              background: Container(
                color: colorScheme.errorContainer,
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.deleteAction,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colorScheme.onErrorContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.delete_outline,
                      color: colorScheme.onErrorContainer,
                    ),
                  ],
                ),
              ),
              onDismissed: (_) => _deleteWithUndo(context, ref, item),
              child: _BookmarkTile(
                item: item,
                onTap: () => context.push(
                  AppRoutes.surahReader(
                    item.surahId,
                    ayah: item.ayahNumber,
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _BookmarkTile extends StatelessWidget {
  const _BookmarkTile({
    required this.item,
    required this.onTap,
  });

  final BookmarkDisplayItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accent = context.nuraniAccent;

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
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: Text(
                    item.surahNameArabic,
                    style: TextStyle(
                      fontFamily: 'AmiriQuran',
                      fontSize: 18,
                      height: 1.6,
                      color: colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Directionality(
              textDirection: TextDirection.rtl,
              child: Text(
                item.textArabic,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontFamily: 'AmiriQuran',
                  fontSize: 22,
                  height: 1.85,
                  color: colorScheme.onSurface,
                ),
              ),
            ),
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
        ),
      ),
    );
  }
}
