import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nurani/app/l10n.dart';
import 'package:nurani/app/router.dart';
import 'package:nurani/features/quran/domain/quran_models.dart';
import 'package:nurani/features/quran/presentation/quran_providers.dart';
import 'package:nurani/features/quran/presentation/widgets/ayah_number_badge.dart';
import 'package:nurani/features/quran/presentation/widgets/bookmark_list_tab.dart';
import 'package:nurani/features/quran/presentation/widgets/jump_to_ayah_dialog.dart';
import 'package:nurani/features/quran/presentation/widgets/quran_search_results_view.dart';

/// Layar utama tab Al-Quran: kolom cari FTS5 di atas (Q-05),
/// 3 tab Surah (Q-01) / Juz (Q-02) / Bookmark (Q-06),
/// Lompat ke ayat (Q-04), dan akses cepat Terakhir dibaca (Q-07).
class QuranScreen extends ConsumerStatefulWidget {
  const QuranScreen({super.key});

  @override
  ConsumerState<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends ConsumerState<QuranScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;
  String _activeQuery = '';

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      if (_activeQuery.isNotEmpty) {
        setState(() => _activeQuery = '');
      }
      return;
    }
    _searchDebounce = Timer(const Duration(milliseconds: 120), () {
      if (mounted && _activeQuery != trimmed) {
        setState(() => _activeQuery = trimmed);
      }
    });
  }

  void _clearSearch() {
    _searchDebounce?.cancel();
    _searchController.clear();
    if (_activeQuery.isNotEmpty) {
      setState(() => _activeQuery = '');
    }
  }

  Future<void> _openJumpDialog() async {
    final surahs = await ref.read(surahListProvider.future);
    if (!mounted) return;
    final target = await showJumpToAyahDialog(
      context: context,
      surahs: surahs,
    );
    if (!mounted || target == null) return;
    context.push(
      AppRoutes.surahReader(target.surahId, ayah: target.ayahNumber),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final isSearching = _activeQuery.isNotEmpty;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.quranTitle),
          actions: [
            IconButton(
              onPressed: _openJumpDialog,
              icon: const Icon(Icons.format_list_numbered),
              tooltip: l10n.jumpToAyahTooltip,
            ),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: TextField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: l10n.searchQuranHint,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty || isSearching
                      ? IconButton(
                          onPressed: _clearSearch,
                          icon: const Icon(Icons.close),
                          tooltip: l10n.clearSearchTooltip,
                        )
                      : null,
                  filled: true,
                  fillColor: colorScheme.surfaceContainerHighest
                      .withValues(alpha: 0.45),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            if (!isSearching)
              TabBar(
                tabs: [
                  Tab(text: l10n.quranTabSurah),
                  Tab(text: l10n.quranTabJuz),
                  Tab(text: l10n.quranTabBookmark),
                ],
              ),
            Expanded(
              child: isSearching
                  ? QuranSearchResultsView(query: _activeQuery)
                  : const TabBarView(
                      children: [
                        _SurahListTab(),
                        _JuzListTab(),
                        BookmarkListTab(),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SurahListTab extends ConsumerWidget {
  const _SurahListTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final surahsAsync = ref.watch(surahListProvider);
    final lastReadAsync = ref.watch(lastReadPositionProvider);
    final lastRead = lastReadAsync.asData?.value;

    return surahsAsync.when(
      loading: () => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(l10n.loadingDataMessage),
          ],
        ),
      ),
      error: (_, _) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.loadErrorMessage),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => ref.invalidate(surahListProvider),
              child: Text(l10n.retryAction),
            ),
          ],
        ),
      ),
      data: (surahs) {
        final hasLastRead = lastRead != null;
        return ListView.separated(
          itemCount: surahs.length + (hasLastRead ? 1 : 0),
          separatorBuilder: (_, _) => const Divider(height: 1, indent: 72),
          itemBuilder: (context, index) {
            if (hasLastRead && index == 0) {
              return _LastReadBanner(lastRead: lastRead);
            }
            final surah = surahs[index - (hasLastRead ? 1 : 0)];
            return _SurahListItem(
              surah: surah,
              onTap: () => context.push(AppRoutes.surahReader(surah.id)),
            );
          },
        );
      },
    );
  }
}

class _LastReadBanner extends StatelessWidget {
  const _LastReadBanner({required this.lastRead});

  final LastReadPosition lastRead;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Card(
        margin: EdgeInsets.zero,
        color: colorScheme.primaryContainer,
        child: ListTile(
          minTileHeight: 60,
          leading: Icon(
            Icons.menu_book,
            color: colorScheme.onPrimaryContainer,
          ),
          title: Text(
            l10n.lastReadLabel,
            style: theme.textTheme.labelMedium?.copyWith(
              color: colorScheme.onPrimaryContainer,
            ),
          ),
          subtitle: Text(
            l10n.continueReadingSubtitle(
              lastRead.surahNameLatin ?? '${lastRead.surahId}',
              lastRead.ayahNumber,
            ),
            style: theme.textTheme.titleMedium?.copyWith(
              color: colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
          trailing: Icon(
            Icons.chevron_right,
            color: colorScheme.onPrimaryContainer,
          ),
          onTap: () => context.push(
            AppRoutes.surahReader(
              lastRead.surahId,
              ayah: lastRead.ayahNumber,
            ),
          ),
        ),
      ),
    );
  }
}

class _SurahListItem extends StatelessWidget {
  const _SurahListItem({
    required this.surah,
    required this.onTap,
  });

  final Surah surah;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final revelation = surah.revelationType == RevelationType.madaniyah
        ? l10n.revelationMadaniyah
        : l10n.revelationMakkiyah;

    return ListTile(
      minTileHeight: 68,
      onTap: onTap,
      leading: AyahNumberBadge(number: surah.id),
      title: Text(
        surah.nameLatin,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        '${surah.displayMeaning} · ${l10n.surahMetaSummary(revelation, surah.ayahCount)}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodySmall?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: Directionality(
        textDirection: TextDirection.rtl,
        child: Text(
          surah.nameArabic,
          style: TextStyle(
            fontFamily: 'AmiriQuran',
            fontSize: 22,
            height: 1.8,
            color: colorScheme.primary,
          ),
        ),
      ),
    );
  }
}

class _JuzListTab extends ConsumerWidget {
  const _JuzListTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final juzsAsync = ref.watch(juzListProvider);

    return juzsAsync.when(
      loading: () => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(l10n.loadingDataMessage),
          ],
        ),
      ),
      error: (_, _) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.loadErrorMessage),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => ref.invalidate(juzListProvider),
              child: Text(l10n.retryAction),
            ),
          ],
        ),
      ),
      data: (juzs) {
        return ListView.separated(
          itemCount: juzs.length,
          separatorBuilder: (_, _) => const Divider(height: 1, indent: 72),
          itemBuilder: (context, index) {
            final juz = juzs[index];
            return _JuzListItem(
              juz: juz,
              onTap: () => context.push(
                AppRoutes.surahReader(
                  juz.startSurahId,
                  ayah: juz.startAyahNumber,
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _JuzListItem extends StatelessWidget {
  const _JuzListItem({
    required this.juz,
    required this.onTap,
  });

  final JuzSummary juz;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListTile(
      minTileHeight: 68,
      onTap: onTap,
      leading: AyahNumberBadge(number: juz.id),
      title: Text(
        l10n.juzLabel(juz.id),
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        l10n.juzStartLabel(juz.startSurahNameLatin, juz.startAyahNumber),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodySmall?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: Directionality(
        textDirection: TextDirection.rtl,
        child: Text(
          juz.startSurahNameArabic,
          style: TextStyle(
            fontFamily: 'AmiriQuran',
            fontSize: 20,
            height: 1.8,
            color: colorScheme.primary,
          ),
        ),
      ),
    );
  }
}
