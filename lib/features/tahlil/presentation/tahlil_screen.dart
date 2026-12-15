import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nurani/app/l10n.dart';
import 'package:nurani/app/theme.dart';
import 'package:nurani/features/quran/domain/quran_models.dart';
import 'package:nurani/features/quran/presentation/widgets/ayah_number_badge.dart';
import 'package:nurani/features/settings/presentation/preferences_providers.dart';
import 'package:nurani/features/tahlil/domain/tahlil_models.dart';
import 'package:nurani/features/tahlil/presentation/tahlil_providers.dart';

/// Layar bacaan Tahlil (T-01):
/// - Daftar isi cepat (lompat ke bagian mana saja)
/// - Mode baca bersama (huruf Arab ekstra besar 42pt + layar tetap nyala)
/// - Input nama almarhum/almarhumah opsional (tersimpan lokal saja)
/// - Teks ayat Al-Quran diambil langsung dari `quran.db` melalui `quran_refs`.
class TahlilScreen extends ConsumerStatefulWidget {
  const TahlilScreen({super.key});

  @override
  ConsumerState<TahlilScreen> createState() => _TahlilScreenState();
}

class _TahlilScreenState extends ConsumerState<TahlilScreen> {
  late final TextEditingController _almarhumController;
  final Map<String, GlobalKey> _sectionKeys = {};

  @override
  void initState() {
    super.initState();
    _almarhumController = TextEditingController(
      text: ref.read(tahlilAlmarhumControllerProvider),
    );
  }

  @override
  void dispose() {
    _almarhumController.dispose();
    super.dispose();
  }

  GlobalKey _keyForSection(String id) {
    return _sectionKeys.putIfAbsent(id, GlobalKey.new);
  }

  void _scrollToSection(String id) {
    final key = _sectionKeys[id];
    final targetContext = key?.currentContext;
    if (targetContext != null) {
      Scrollable.ensureVisible(
        targetContext,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _showTocSheet(
    BuildContext context,
    TahlilDataset dataset,
  ) async {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.72,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                  child: Text(
                    l10n.tahlilTocTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (dataset.isEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    child: Text(
                      l10n.tahlilEmptyMessage,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: dataset.sections.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final section = dataset.sections[index];
                        return ListTile(
                          leading: AyahNumberBadge(
                            number: index + 1,
                            size: 32,
                          ),
                          title: Text(section.title),
                          trailing: section.repeatCount > 1
                              ? Text(
                                  l10n.tahlilRepeatBadge(section.repeatCount),
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: theme.colorScheme.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                )
                              : null,
                          onTap: () {
                            Navigator.of(sheetContext).pop();
                            _scrollToSection(section.id);
                          },
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accent = context.nuraniAccent;
    final datasetAsync = ref.watch(tahlilDatasetProvider);
    final groupMode = ref.watch(tahlilGroupModeControllerProvider);
    final almarhumName = ref.watch(tahlilAlmarhumControllerProvider);
    final prefs = ref.watch(readingPreferencesControllerProvider);

    final arabicFontSize = groupMode
        ? ReadingPreferences.arabicFontSizes.last
        : prefs.arabicFontSize;
    final translationFontSize = groupMode
        ? ReadingPreferences.translationFontSizes.last
        : prefs.translationFontSize;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tahlilTitle),
        actions: [
          IconButton(
            tooltip: l10n.tahlilGroupModeLabel,
            onPressed: () {
              ref.read(tahlilGroupModeControllerProvider.notifier).toggle();
            },
            icon: Icon(
              groupMode ? Icons.groups : Icons.groups_outlined,
              color: groupMode ? colorScheme.primary : null,
            ),
          ),
          IconButton(
            tooltip: l10n.tahlilTocTooltip,
            onPressed: datasetAsync.whenOrNull(
              data: (dataset) => () => _showTocSheet(context, dataset),
            ),
            icon: const Icon(Icons.toc),
          ),
        ],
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
                  onPressed: () => ref.invalidate(tahlilDatasetProvider),
                  child: Text(l10n.retryAction),
                ),
              ],
            ),
          ),
        ),
        data: (dataset) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (groupMode) ...[
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.wb_sunny_outlined,
                            size: 20,
                            color: colorScheme.onPrimaryContainer,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l10n.tahlilGroupModeActiveHint,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: colorScheme.onPrimaryContainer,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: SwitchListTile(
                                contentPadding: EdgeInsets.zero,
                                dense: true,
                                title: Text(
                                  l10n.tahlilGroupModeLabel,
                                  style: theme.textTheme.titleSmall,
                                ),
                                value: groupMode,
                                onChanged: (value) {
                                  ref
                                      .read(
                                        tahlilGroupModeControllerProvider
                                            .notifier,
                                      )
                                      .setEnabled(value);
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _almarhumController,
                          textInputAction: TextInputAction.done,
                          decoration: InputDecoration(
                            labelText: l10n.tahlilAlmarhumLabel,
                            hintText: l10n.tahlilAlmarhumHint,
                            prefixIcon: const Icon(Icons.person_outline),
                            suffixIcon: almarhumName.isNotEmpty
                                ? IconButton(
                                    tooltip: l10n.clearSearchTooltip,
                                    onPressed: () {
                                      _almarhumController.clear();
                                      ref
                                          .read(
                                            tahlilAlmarhumControllerProvider
                                                .notifier,
                                          )
                                          .setName('');
                                    },
                                    icon: const Icon(Icons.close),
                                  )
                                : null,
                            border: const OutlineInputBorder(),
                          ),
                          onChanged: (value) {
                            ref
                                .read(tahlilAlmarhumControllerProvider.notifier)
                                .setName(value);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (dataset.isEmpty)
                  _DataEmptyCard(
                    badgeTitle: l10n.tahlilEmptyTitle,
                    message: l10n.tahlilEmptyMessage,
                    accent: accent,
                  )
                else
                  for (var i = 0; i < dataset.sections.length; i++) ...[
                    _TahlilSectionCard(
                      key: _keyForSection(dataset.sections[i].id),
                      orderNumber: i + 1,
                      section: dataset.sections[i],
                      almarhumName: almarhumName,
                      arabicFontSize: arabicFontSize,
                      translationFontSize: translationFontSize,
                      showTransliteration: prefs.showTransliteration,
                    ),
                    if (i < dataset.sections.length - 1)
                      const SizedBox(height: 12),
                  ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _TahlilSectionCard extends StatelessWidget {
  const _TahlilSectionCard({
    required this.orderNumber,
    required this.section,
    required this.almarhumName,
    required this.arabicFontSize,
    required this.translationFontSize,
    required this.showTransliteration,
    super.key,
  });

  final int orderNumber;
  final TahlilSection section;
  final String almarhumName;
  final double arabicFontSize;
  final double translationFontSize;
  final bool showTransliteration;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accent = context.nuraniAccent;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                AyahNumberBadge(number: orderNumber, size: 32),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    section.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (section.repeatCount > 1)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: accent.goldContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      child: Text(
                        l10n.tahlilRepeatBadge(section.repeatCount),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: accent.onGoldContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            if (section.hasQuranAyahs) ...[
              for (var i = 0; i < section.resolvedAyahs.length; i++) ...[
                _ResolvedQuranAyahBlock(
                  ayah: section.resolvedAyahs[i],
                  arabicFontSize: arabicFontSize,
                  translationFontSize: translationFontSize,
                ),
                if (i < section.resolvedAyahs.length - 1)
                  const Divider(height: 20),
              ],
            ] else ...[
              if (section.arabic.isNotEmpty)
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: Text(
                    applyAlmarhumPlaceholder(section.arabic, almarhumName),
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontFamily: 'AmiriQuran',
                      fontSize: arabicFontSize,
                      height: ReadingPreferences.arabicLineHeight,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
              if (showTransliteration && section.latin.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  applyAlmarhumPlaceholder(section.latin, almarhumName),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontStyle: FontStyle.italic,
                    color: colorScheme.primary,
                    height: 1.5,
                  ),
                ),
              ],
              if (section.translationId.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  applyAlmarhumPlaceholder(
                    section.translationId,
                    almarhumName,
                  ),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: translationFontSize,
                    height: ReadingPreferences.translationLineHeight,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
            const SizedBox(height: 12),
            Text(
              l10n.doaSourceLabel(section.source),
              style: theme.textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            Text(
              l10n.doaReviewedByLabel(section.reviewedBy),
              style: theme.textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResolvedQuranAyahBlock extends StatelessWidget {
  const _ResolvedQuranAyahBlock({
    required this.ayah,
    required this.arabicFontSize,
    required this.translationFontSize,
  });

  final Ayah ayah;
  final double arabicFontSize;
  final double translationFontSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Directionality(
          textDirection: TextDirection.rtl,
          child: Text(
            ayah.textArabic,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontFamily: 'AmiriQuran',
              fontSize: arabicFontSize,
              height: ReadingPreferences.arabicLineHeight,
              color: colorScheme.onSurface,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '(${ayah.ayahNumber}) ${ayah.textTranslationId}',
          style: theme.textTheme.bodyMedium?.copyWith(
            fontSize: translationFontSize,
            height: ReadingPreferences.translationLineHeight,
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _DataEmptyCard extends StatelessWidget {
  const _DataEmptyCard({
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
        padding: const EdgeInsets.all(20),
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
            const SizedBox(height: 12),
            Text(
              message,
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
}
