import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nurani/app/l10n.dart';
import 'package:nurani/app/theme.dart';
import 'package:nurani/features/doa/domain/doa_models.dart';
import 'package:nurani/features/doa/presentation/doa_providers.dart';
import 'package:nurani/features/quran/domain/quran_models.dart';
import 'package:nurani/features/quran/presentation/quran_providers.dart';
import 'package:nurani/features/settings/presentation/preferences_providers.dart';
import 'package:share_plus/share_plus.dart';

IconData _iconForCategory(String iconKey) {
  return switch (iconKey) {
    'wb_twilight' => Icons.wb_twilight,
    'bedtime' => Icons.bedtime_outlined,
    'restaurant' => Icons.restaurant_outlined,
    'home' => Icons.home_outlined,
    'mosque' => Icons.mosque_outlined,
    'water_drop' => Icons.water_drop_outlined,
    'directions_car' => Icons.directions_car_outlined,
    'schedule' => Icons.schedule_outlined,
    'favorite' => Icons.favorite_outline,
    'family_restroom' => Icons.family_restroom_outlined,
    'healing' => Icons.healing_outlined,
    'park' => Icons.park_outlined,
    'account_balance_wallet' => Icons.account_balance_wallet_outlined,
    'psychology' => Icons.psychology_outlined,
    'volunteer_activism' => Icons.volunteer_activism_outlined,
    'shield' => Icons.shield_outlined,
    'auto_stories' => Icons.auto_stories_outlined,
    'menu_book' => Icons.menu_book_outlined,
    _ => Icons.auto_stories_outlined,
  };
}

/// Layar Doa Harian (D-01) — mencakup 12 kategori (termasuk Ziarah Kubur),
/// pencarian offline judul & arti, tab Favorit, serta salin/bagikan beserta sumber.
class DoaScreen extends ConsumerStatefulWidget {
  const DoaScreen({super.key});

  @override
  ConsumerState<DoaScreen> createState() => _DoaScreenState();
}

class _DoaScreenState extends ConsumerState<DoaScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String? _selectedCategoryId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _toggleFavorite(DoaEntry doa) async {
    final l10n = context.l10n;
    final userRepo = await ref.read(userQuranRepositoryProvider.future);
    final added = await userRepo.toggleFavoriteDoa(doa.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          added
              ? l10n.doaFavoriteAddedSnackbar
              : l10n.doaFavoriteRemovedSnackbar,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final datasetAsync = ref.watch(doaDatasetProvider);
    final favoriteIds = ref.watch(favoriteDoaIdsProvider).value ?? const {};
    final prefs = ref.watch(readingPreferencesControllerProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.doaTitle),
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.doaTabCategories),
              Tab(text: l10n.doaTabFavorites),
            ],
          ),
        ),
        body: datasetAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    err.toString(),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.error,
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.tonal(
                    onPressed: () => ref.invalidate(doaDatasetProvider),
                    child: Text(l10n.retryAction),
                  ),
                ],
              ),
            ),
          ),
          data: (dataset) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: l10n.doaSearchHint,
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              tooltip: l10n.clearSearchTooltip,
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                              icon: const Icon(Icons.close),
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      isDense: true,
                    ),
                    onChanged: (value) => setState(() => _query = value),
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _DoaCategoriesTab(
                        dataset: dataset,
                        query: _query,
                        selectedCategoryId: _selectedCategoryId,
                        favoriteIds: favoriteIds,
                        prefs: prefs,
                        onSelectCategory: (id) =>
                            setState(() => _selectedCategoryId = id),
                        onToggleFavorite: _toggleFavorite,
                      ),
                      _DoaFavoritesTab(
                        dataset: dataset,
                        query: _query,
                        favoriteIds: favoriteIds,
                        prefs: prefs,
                        onToggleFavorite: _toggleFavorite,
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _DoaCategoriesTab extends StatelessWidget {
  const _DoaCategoriesTab({
    required this.dataset,
    required this.query,
    required this.selectedCategoryId,
    required this.favoriteIds,
    required this.prefs,
    required this.onSelectCategory,
    required this.onToggleFavorite,
  });

  final DoaDataset dataset;
  final String query;
  final String? selectedCategoryId;
  final Set<String> favoriteIds;
  final ReadingPreferences prefs;
  final ValueChanged<String?> onSelectCategory;
  final Future<void> Function(DoaEntry doa) onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accent = context.nuraniAccent;

    // Saat user mengetik pencarian, tampilkan hasil lintas kategori.
    if (query.trim().isNotEmpty) {
      final filtered = filterDoaEntries(
        items: dataset.items,
        categoryId: selectedCategoryId,
        query: query,
      );
      if (filtered.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              l10n.doaSearchNoResults,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        );
      }
      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        itemCount: filtered.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final doa = filtered[index];
          return _DoaCard(
            doa: doa,
            isFavorite: favoriteIds.contains(doa.id),
            prefs: prefs,
            onToggleFavorite: () => onToggleFavorite(doa),
          );
        },
      );
    }

    // Jika salah satu kategori dipilih, tampilkan daftar doanya.
    if (selectedCategoryId != null) {
      final category = dataset.categories.firstWhere(
        (c) => c.id == selectedCategoryId,
        orElse: () => DoaCategory(
          id: selectedCategoryId!,
          name: selectedCategoryId!,
          iconKey: 'menu_book',
        ),
      );
      final items = filterDoaEntries(
        items: dataset.items,
        categoryId: selectedCategoryId,
      );

      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Row(
            children: [
              ActionChip(
                avatar: const Icon(Icons.arrow_back, size: 18),
                label: Text(l10n.doaAllCategoriesChip),
                onPressed: () => onSelectCategory(null),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  category.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            _DoaEmptyNoticeCard(
              badgeTitle: l10n.doaEmptyTitle,
              message: l10n.doaCategoryEmptyMessage(category.name),
              accent: accent,
            )
          else
            for (var i = 0; i < items.length; i++) ...[
              _DoaCard(
                doa: items[i],
                isFavorite: favoriteIds.contains(items[i].id),
                prefs: prefs,
                onToggleFavorite: () => onToggleFavorite(items[i]),
              ),
              if (i < items.length - 1) const SizedBox(height: 12),
            ],
        ],
      );
    }

    // Tampilan awal: grid 12 kategori (termasuk Ziarah Kubur).
    final counts = <String, int>{};
    for (final item in dataset.items) {
      counts[item.categoryId] = (counts[item.categoryId] ?? 0) + 1;
    }

    final textScale =
        (MediaQuery.textScalerOf(context).scale(16) / 16).clamp(1.0, 2.0);

    return CustomScrollView(
      slivers: [
        if (dataset.isEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            sliver: SliverToBoxAdapter(
              child: _DoaEmptyNoticeCard(
                badgeTitle: l10n.doaEmptyTitle,
                message: l10n.doaEmptyMessage,
                accent: accent,
              ),
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          sliver: SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              mainAxisExtent: 108 * textScale,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final category = dataset.categories[index];
                final count = counts[category.id] ?? 0;
                final isZiarah = category.id == 'ziarah_kubur';
                return Card(
                  margin: EdgeInsets.zero,
                  color: isZiarah
                      ? accent.goldContainer.withValues(alpha: 0.45)
                      : null,
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => onSelectCategory(category.id),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                _iconForCategory(category.iconKey),
                                size: 22,
                                color: isZiarah
                                    ? accent.gold
                                    : colorScheme.primary,
                              ),
                              const Spacer(),
                              Text(
                                l10n.doaCategoryItemCount(count),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            category.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
              childCount: dataset.categories.length,
            ),
          ),
        ),
      ],
    );
  }
}

class _DoaFavoritesTab extends StatelessWidget {
  const _DoaFavoritesTab({
    required this.dataset,
    required this.query,
    required this.favoriteIds,
    required this.prefs,
    required this.onToggleFavorite,
  });

  final DoaDataset dataset;
  final String query;
  final Set<String> favoriteIds;
  final ReadingPreferences prefs;
  final Future<void> Function(DoaEntry doa) onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final favoriteItems = filterDoaEntries(
      items: dataset.items
          .where((item) => favoriteIds.contains(item.id))
          .toList(growable: false),
      query: query,
    );

    if (favoriteItems.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.star_border,
                size: 44,
                color: colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 12),
              Text(
                l10n.doaFavoritesEmptyTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                l10n.doaFavoritesEmptyMessage,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: favoriteItems.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final doa = favoriteItems[index];
        return _DoaCard(
          doa: doa,
          isFavorite: true,
          prefs: prefs,
          onToggleFavorite: () => onToggleFavorite(doa),
        );
      },
    );
  }
}

class _DoaCard extends StatelessWidget {
  const _DoaCard({
    required this.doa,
    required this.isFavorite,
    required this.prefs,
    required this.onToggleFavorite,
  });

  final DoaEntry doa;
  final bool isFavorite;
  final ReadingPreferences prefs;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accent = context.nuraniAccent;
    final formatted = formatDoaForCopyOrShare(doa);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    doa.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.doaToggleFavoriteTooltip,
                  onPressed: onToggleFavorite,
                  icon: Icon(
                    isFavorite ? Icons.star : Icons.star_border,
                    color: isFavorite
                        ? accent.gold
                        : colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Directionality(
              textDirection: TextDirection.rtl,
              child: Text(
                doa.displayArabic,
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontFamily: 'AmiriQuran',
                  fontSize: prefs.arabicFontSize,
                  height: ReadingPreferences.arabicLineHeight,
                  color: colorScheme.onSurface,
                ),
              ),
            ),
            if (prefs.showTransliteration && doa.latin.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                doa.latin,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontStyle: FontStyle.italic,
                  color: colorScheme.primary,
                  height: 1.5,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              doa.displayTranslation,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontSize: prefs.translationFontSize,
                height: ReadingPreferences.translationLineHeight,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.doaSourceLabel(doa.source),
              style: theme.textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            Text(
              l10n.doaReviewedByLabel(doa.reviewedBy),
              style: theme.textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  tooltip: l10n.copyAyahAction,
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: formatted));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.doaCopiedSnackbar)),
                    );
                  },
                  icon: const Icon(Icons.copy_outlined),
                ),
                IconButton(
                  tooltip: l10n.shareAyahAction,
                  onPressed: () {
                    SharePlus.instance.share(ShareParams(text: formatted));
                  },
                  icon: const Icon(Icons.share_outlined),
                ),
                IconButton(
                  tooltip: l10n.reportTextIssueAction,
                  onPressed: () {
                    Clipboard.setData(
                      ClipboardData(text: formatDoaReportText(doa)),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.reportCopiedSnackbar)),
                    );
                  },
                  icon: const Icon(Icons.flag_outlined),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DoaEmptyNoticeCard extends StatelessWidget {
  const _DoaEmptyNoticeCard({
    required this.badgeTitle,
    required this.message,
    required this.accent,
  });

  final String badgeTitle;
  final String message;
  final NuraniAccentColors accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: accent.goldContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                child: Text(
                  badgeTitle,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: accent.onGoldContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              message,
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
}
