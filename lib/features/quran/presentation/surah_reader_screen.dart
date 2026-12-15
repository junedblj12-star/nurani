import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nurani/app/l10n.dart';
import 'package:nurani/app/router.dart';
import 'package:nurani/features/audio/domain/audio_models.dart';
import 'package:nurani/features/audio/presentation/audio_providers.dart';
import 'package:nurani/features/audio/presentation/widgets/murottal_player_bar.dart';
import 'package:nurani/features/quran/data/user_quran_repository.dart';
import 'package:nurani/features/quran/domain/ayah_share_formatter.dart';
import 'package:nurani/features/quran/domain/quran_models.dart';
import 'package:nurani/features/quran/presentation/quran_providers.dart';
import 'package:nurani/features/quran/presentation/widgets/ayah_tile.dart';
import 'package:nurani/features/quran/presentation/widgets/jump_to_ayah_dialog.dart';
import 'package:nurani/features/quran/presentation/widgets/reading_settings_sheet.dart';
import 'package:nurani/features/quran/presentation/widgets/surah_header_card.dart';
import 'package:nurani/features/settings/presentation/preferences_providers.dart';
import 'package:share_plus/share_plus.dart';

/// Layar baca Al-Quran per ayat (Q-03, Q-04, Q-07).
class SurahReaderScreen extends ConsumerStatefulWidget {
  const SurahReaderScreen({
    required this.surahId,
    this.initialAyah,
    super.key,
  });

  final int surahId;
  final int? initialAyah;

  @override
  ConsumerState<SurahReaderScreen> createState() => _SurahReaderScreenState();
}

class _SurahReaderScreenState extends ConsumerState<SurahReaderScreen> {
  final ScrollController _scrollController = ScrollController();
  final Map<int, GlobalKey> _ayahKeys = {};

  int? _highlightedAyah;
  int _topVisibleAyah = 1;
  int? _lastSavedAyah;
  bool _initialJumpScheduled = false;
  Timer? _highlightTimer;
  Timer? _lastReadDebounceTimer;
  UserQuranRepository? _userRepoCache;

  @override
  void initState() {
    super.initState();
    _topVisibleAyah = widget.initialAyah ?? 1;
    _cacheUserRepository();
  }

  Future<void> _cacheUserRepository() async {
    try {
      _userRepoCache = await ref.read(userQuranRepositoryProvider.future);
    } catch (_) {
      // Diabaikan jika widget sudah di-dispose sebelum future selesai.
    }
  }

  @override
  void didUpdateWidget(covariant SurahReaderScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.surahId != widget.surahId) {
      _flushLastRead(oldWidget.surahId, _topVisibleAyah);
      _ayahKeys.clear();
      _highlightedAyah = null;
      _topVisibleAyah = widget.initialAyah ?? 1;
      _lastSavedAyah = null;
      _initialJumpScheduled = false;
      _highlightTimer?.cancel();
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
    } else if (oldWidget.initialAyah != widget.initialAyah &&
        widget.initialAyah != null) {
      _initialJumpScheduled = false;
    }
  }

  @override
  void dispose() {
    _highlightTimer?.cancel();
    _lastReadDebounceTimer?.cancel();
    _flushLastRead(widget.surahId, _topVisibleAyah);
    _scrollController.dispose();
    super.dispose();
  }

  GlobalKey _keyForAyah(int ayahNumber) {
    return _ayahKeys.putIfAbsent(ayahNumber, GlobalKey.new);
  }

  void _flushLastRead(int surahId, int ayahNumber) {
    final repo = _userRepoCache;
    if (repo == null || ayahNumber < 1 || _lastSavedAyah == ayahNumber) {
      return;
    }
    _lastSavedAyah = ayahNumber;
    unawaited(
      repo
          .saveLastRead(surahId: surahId, ayahNumber: ayahNumber)
          .catchError((_) {}),
    );
  }

  void _scheduleLastReadSave() {
    _lastReadDebounceTimer?.cancel();
    _lastReadDebounceTimer = Timer(const Duration(seconds: 1), () {
      if (!mounted) return;
      final visible = _detectTopVisibleAyah();
      if (visible != null) {
        _topVisibleAyah = visible;
      }
      _flushLastRead(widget.surahId, _topVisibleAyah);
    });
  }

  int? _detectTopVisibleAyah() {
    final topThreshold = MediaQuery.paddingOf(context).top + kToolbarHeight;
    int? bestAyah;
    double? bestDy;

    for (final entry in _ayahKeys.entries) {
      final ctx = entry.value.currentContext;
      if (ctx == null) continue;
      final renderObj = ctx.findRenderObject();
      if (renderObj is! RenderBox || !renderObj.hasSize) continue;
      final dy = renderObj.localToGlobal(Offset.zero).dy;
      final bottom = dy + renderObj.size.height;
      if (bottom > topThreshold + 8) {
        if (bestDy == null || dy < bestDy) {
          bestDy = dy;
          bestAyah = entry.key;
        }
      }
    }
    return bestAyah;
  }

  void _jumpToAyah(
    int targetAyah,
    int totalAyahs, {
    bool highlight = true,
  }) {
    if (targetAyah < 1 || targetAyah > totalAyahs) return;
    _topVisibleAyah = targetAyah;

    if (highlight) {
      _highlightTimer?.cancel();
      setState(() => _highlightedAyah = targetAyah);
      _highlightTimer = Timer(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() => _highlightedAyah = null);
        }
      });
    }

    _scrollToAyahStep(targetAyah, totalAyahs, attemptsRemaining: 8);
  }

  void _scrollToAyahStep(
    int targetAyah,
    int totalAyahs, {
    required int attemptsRemaining,
  }) {
    if (!mounted || !_scrollController.hasClients) return;

    final targetCtx = _ayahKeys[targetAyah]?.currentContext;
    if (targetCtx != null) {
      Scrollable.ensureVisible(
        targetCtx,
        alignment: 0.08,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
      _scheduleLastReadSave();
      return;
    }

    if (attemptsRemaining <= 0) return;

    final position = _scrollController.position;
    final mountedAyahs = _ayahKeys.entries
        .where((e) => e.value.currentContext != null)
        .map((e) => e.key)
        .toList()
      ..sort();

    double nextOffset;
    if (mountedAyahs.isEmpty || position.maxScrollExtent <= 0) {
      // Estimasi kasar posisi ayat untuk membuka viewport di sekitar target.
      nextOffset = (targetAyah - 1) * 210.0;
    } else if (targetAyah > mountedAyahs.last) {
      final remainingRatio =
          (targetAyah - mountedAyahs.last) / (totalAyahs - mountedAyahs.last + 1);
      final delta = (position.maxScrollExtent - position.pixels) *
          remainingRatio.clamp(0.18, 0.85);
      nextOffset = position.pixels + (delta < 280 ? 280 : delta);
    } else {
      final delta = position.pixels * 0.4;
      nextOffset = position.pixels - (delta < 280 ? 280 : delta);
    }

    final clamped = nextOffset.clamp(0.0, position.maxScrollExtent);
    if ((clamped - position.pixels).abs() < 1) return;
    _scrollController.jumpTo(clamped);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToAyahStep(
        targetAyah,
        totalAyahs,
        attemptsRemaining: attemptsRemaining - 1,
      );
    });
  }

  Future<void> _openJumpDialog(Surah currentSurah) async {
    final surahs = await ref.read(surahListProvider.future);
    if (!mounted) return;

    final target = await showJumpToAyahDialog(
      context: context,
      surahs: surahs,
      initialSurahId: currentSurah.id,
    );
    if (!mounted || target == null) return;

    if (target.surahId == currentSurah.id) {
      _jumpToAyah(target.ayahNumber, currentSurah.ayahCount);
    } else {
      context.pushReplacement(
        AppRoutes.surahReader(target.surahId, ayah: target.ayahNumber),
      );
    }
  }

  Future<void> _showAyahActions({
    required Surah surah,
    required Ayah ayah,
    required bool isBookmarked,
  }) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text(
                  l10n.ayahReferenceLabel(surah.nameLatin, ayah.ayahNumber),
                  style: Theme.of(sheetContext).textTheme.titleMedium,
                ),
              ),
              ListTile(
                leading: const Icon(Icons.play_circle_outline),
                title: Text(l10n.audioPlayFromAyahAction),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  ref.read(audioPlayerControllerProvider.notifier).playSurahAyah(
                        surahId: surah.id,
                        surahName: surah.nameLatin,
                        ayahNumber: ayah.ayahNumber,
                        totalAyahs: surah.ayahCount,
                      );
                },
              ),
              ListTile(
                leading: const Icon(Icons.copy_outlined),
                title: Text(l10n.copyAyahAction),
                onTap: () async {
                  final text = formatAyahForCopyOrShare(
                    surah: surah,
                    ayah: ayah,
                  );
                  await Clipboard.setData(ClipboardData(text: text));
                  if (sheetContext.mounted) Navigator.of(sheetContext).pop();
                  messenger.showSnackBar(
                    SnackBar(content: Text(l10n.ayahCopiedSnackbar)),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.share_outlined),
                title: Text(l10n.shareAyahAction),
                onTap: () async {
                  final text = formatAyahForCopyOrShare(
                    surah: surah,
                    ayah: ayah,
                  );
                  if (sheetContext.mounted) Navigator.of(sheetContext).pop();
                  await SharePlus.instance.share(ShareParams(text: text));
                },
              ),
              ListTile(
                leading: Icon(
                  isBookmarked ? Icons.bookmark_remove : Icons.bookmark_add_outlined,
                ),
                title: Text(
                  isBookmarked
                      ? l10n.removeBookmarkAction
                      : l10n.addBookmarkAction,
                ),
                onTap: () async {
                  final repo =
                      await ref.read(userQuranRepositoryProvider.future);
                  final added = await repo.toggleBookmark(
                    surahId: surah.id,
                    ayahNumber: ayah.ayahNumber,
                  );
                  if (sheetContext.mounted) Navigator.of(sheetContext).pop();
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(
                        added
                            ? l10n.bookmarkAddedSnackbar
                            : l10n.bookmarkRemovedSnackbar,
                      ),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.flag_outlined),
                title: Text(l10n.reportTextIssueAction),
                onTap: () async {
                  final report = formatAyahReportText(
                    surah: surah,
                    ayah: ayah,
                  );
                  await Clipboard.setData(ClipboardData(text: report));
                  if (sheetContext.mounted) Navigator.of(sheetContext).pop();
                  messenger.showSnackBar(
                    SnackBar(content: Text(l10n.reportCopiedSnackbar)),
                  );
                },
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
    final detailAsync = ref.watch(surahDetailProvider(widget.surahId));
    final readingPrefs = ref.watch(readingPreferencesControllerProvider);
    final bookmarksAsync = ref.watch(surahBookmarksProvider(widget.surahId));
    final bookmarkedAyahs = bookmarksAsync.asData?.value ?? const <int>{};
    final playback = ref.watch(audioPlayerControllerProvider);
    final audioPrefs = ref.watch(audioPreferencesControllerProvider);
    final downloadsMap = ref.watch(audioDownloadControllerProvider);
    final downloadedList = ref.watch(downloadedSurahsProvider).value ?? const [];
    final downloadKey =
        AudioDownloadController.keyFor(audioPrefs.qariId, widget.surahId);
    final activeDownload = downloadsMap[downloadKey];
    final isSurahDownloaded = downloadedList.any(
      (d) => d.qariId == audioPrefs.qariId && d.surahId == widget.surahId,
    );

    ref.listen<AudioPlaybackState>(audioPlayerControllerProvider, (prev, next) {
      if (next.surahId == widget.surahId &&
          next.currentAyah != null &&
          next.currentAyah != prev?.currentAyah &&
          next.isVisible) {
        final total = next.totalAyahs ?? 1;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _scrollToAyahStep(next.currentAyah!, total, attemptsRemaining: 12);
          }
        });
      }
    });

    return detailAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: Text(l10n.quranTitle)),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(l10n.loadingDataMessage),
            ],
          ),
        ),
      ),
      error: (_, _) => Scaffold(
        appBar: AppBar(title: Text(l10n.quranTitle)),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.loadErrorMessage),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () =>
                    ref.invalidate(surahDetailProvider(widget.surahId)),
                child: Text(l10n.retryAction),
              ),
            ],
          ),
        ),
      ),
      data: (detail) {
        if (detail == null) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.quranTitle)),
            body: Center(child: Text(l10n.surahNotFoundMessage)),
          );
        }

        final surah = detail.surah;
        final ayahs = detail.ayahs;

        if (!_initialJumpScheduled &&
            widget.initialAyah != null &&
            widget.initialAyah! > 1) {
          _initialJumpScheduled = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              _jumpToAyah(widget.initialAyah!, surah.ayahCount);
            }
          });
        }

        return PopScope(
          onPopInvokedWithResult: (_, _) {
            _flushLastRead(widget.surahId, _topVisibleAyah);
          },
          child: Scaffold(
          appBar: AppBar(
            title: Text(surah.nameLatin),
            actions: [
              IconButton(
                onPressed: () {
                  if (playback.surahId == surah.id && playback.isVisible) {
                    ref
                        .read(audioPlayerControllerProvider.notifier)
                        .togglePlayPause();
                  } else {
                    ref
                        .read(audioPlayerControllerProvider.notifier)
                        .playSurahAyah(
                          surahId: surah.id,
                          surahName: surah.nameLatin,
                          ayahNumber: _topVisibleAyah.clamp(1, surah.ayahCount),
                          totalAyahs: surah.ayahCount,
                        );
                  }
                },
                icon: Icon(
                  (playback.surahId == surah.id && playback.isPlaying)
                      ? Icons.pause_circle_outline
                      : Icons.play_circle_outline,
                ),
                tooltip: l10n.audioPlaySurahTooltip,
              ),
              IconButton(
                onPressed: () async {
                  final dlCtrl =
                      ref.read(audioDownloadControllerProvider.notifier);
                  if (activeDownload != null) {
                    dlCtrl.cancelDownload(
                      qariId: audioPrefs.qariId,
                      surahId: surah.id,
                    );
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(l10n.audioDownloadCancelledSnackbar),
                      ),
                    );
                    return;
                  }
                  final err = await dlCtrl.downloadSurah(
                    qariId: audioPrefs.qariId,
                    surahId: surah.id,
                  );
                  if (!context.mounted) return;
                  if (err != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(audioErrorMessage(l10n, err))),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          l10n.audioDownloadSuccessSnackbar(surah.nameLatin),
                        ),
                      ),
                    );
                  }
                },
                icon: Icon(
                  activeDownload != null
                      ? Icons.cancel_outlined
                      : (isSurahDownloaded
                          ? Icons.download_done
                          : Icons.download_for_offline_outlined),
                ),
                tooltip: activeDownload != null
                    ? l10n.audioCancelDownloadTooltip
                    : l10n.audioDownloadSurahTooltip,
              ),
              IconButton(
                onPressed: () => _openJumpDialog(surah),
                icon: const Icon(Icons.format_list_numbered),
                tooltip: l10n.jumpToAyahTooltip,
              ),
              IconButton(
                onPressed: () => showReadingSettingsSheet(context),
                icon: const Icon(Icons.text_fields),
                tooltip: l10n.fontSettingsTooltip,
              ),
            ],
            bottom: activeDownload != null
                ? PreferredSize(
                    preferredSize: const Size.fromHeight(38),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l10n.audioDownloadProgressLabel(
                              activeDownload.completedAyahs,
                              activeDownload.totalAyahs,
                            ),
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                          const SizedBox(height: 4),
                          LinearProgressIndicator(
                            value: activeDownload.fraction,
                          ),
                        ],
                      ),
                    ),
                  )
                : null,
          ),
          bottomNavigationBar: const MurottalPlayerBar(),
          body: NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification is ScrollUpdateNotification ||
                  notification is ScrollEndNotification) {
                _scheduleLastReadSave();
              }
              return false;
            },
            child: ListView.builder(
              controller: _scrollController,
              itemCount: ayahs.length + 2,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return SurahHeaderCard(
                    surah: surah,
                    readingPreferences: readingPrefs,
                  );
                }

                if (index == ayahs.length + 1) {
                  return _SurahFooterNavigation(
                    surahId: surah.id,
                    onOpenSurah: (nextId) {
                      context.pushReplacement(AppRoutes.surahReader(nextId));
                    },
                  );
                }

                final ayah = ayahs[index - 1];
                final isBookmarked = bookmarkedAyahs.contains(ayah.ayahNumber);
                final isPlayingThisAyah = playback.isVisible &&
                    playback.surahId == surah.id &&
                    playback.currentAyah == ayah.ayahNumber;

                return KeyedSubtree(
                  key: _keyForAyah(ayah.ayahNumber),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AyahTile(
                        ayah: ayah,
                        readingPreferences: readingPrefs,
                        isBookmarked: isBookmarked,
                        isHighlighted:
                            _highlightedAyah == ayah.ayahNumber || isPlayingThisAyah,
                        onLongPress: () => _showAyahActions(
                          surah: surah,
                          ayah: ayah,
                          isBookmarked: isBookmarked,
                        ),
                      ),
                      const Divider(height: 1, indent: 20, endIndent: 20),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      );
      },
    );
  }
}

class _SurahFooterNavigation extends StatelessWidget {
  const _SurahFooterNavigation({
    required this.surahId,
    required this.onOpenSurah,
  });

  final int surahId;
  final ValueChanged<int> onOpenSurah;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
      child: Row(
        children: [
          if (surahId > 1)
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(48, 48),
                ),
                onPressed: () => onOpenSurah(surahId - 1),
                icon: const Icon(Icons.arrow_back),
                label: Text(l10n.previousSurahAction),
              ),
            ),
          if (surahId > 1 && surahId < 114) const SizedBox(width: 12),
          if (surahId < 114)
            Expanded(
              child: FilledButton.tonalIcon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size(48, 48),
                ),
                onPressed: () => onOpenSurah(surahId + 1),
                icon: const Icon(Icons.arrow_forward),
                label: Text(l10n.nextSurahAction),
              ),
            ),
        ],
      ),
    );
  }
}
