import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:nurani/features/quran/data/quran_repository.dart';
import 'package:nurani/features/quran/domain/quran_models.dart';
import 'package:nurani/features/tahlil/domain/tahlil_models.dart';

const String kTahlilAssetPath = 'assets/data/tahlil.json';

/// Memuat bacaan tahlil dari `assets/data/tahlil.json`, memvalidasi kolom
/// wajib `source` & `reviewed_by`, dan mengambil ayat Al-Quran langsung dari `quran.db`.
class TahlilRepository {
  TahlilRepository({
    required this.quranRepository,
    AssetBundle? assetBundle,
  }) : _assetBundle = assetBundle ?? rootBundle;

  final QuranRepository quranRepository;
  final AssetBundle _assetBundle;

  Future<TahlilDataset> loadDataset() async {
    final raw = await _assetBundle.loadString(kTahlilAssetPath);
    return parseAndResolveTahlilJson(
      rawJson: raw,
      quranRepository: quranRepository,
    );
  }
}

Future<TahlilDataset> parseAndResolveTahlilJson({
  required String rawJson,
  required QuranRepository quranRepository,
}) async {
  final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
  final status = (decoded['status'] as String?) ?? 'DATA BELUM DIISI';
  final rawSections = (decoded['sections'] as List<dynamic>?) ?? const [];

  final surahCache = <int, List<Ayah>>{};
  final sections = <TahlilSection>[];
  for (var i = 0; i < rawSections.length; i++) {
    final map = rawSections[i] as Map<String, dynamic>;
    final source = ((map['source'] as String?) ?? '').trim();
    final reviewedBy = ((map['reviewed_by'] as String?) ?? '').trim();
    if (source.isEmpty || reviewedBy.isEmpty) {
      throw FormatException(
        'Bagian tahlil[$i] wajib memiliki kolom source dan reviewed_by.',
      );
    }

    final rawRefs = (map['quran_refs'] as List<dynamic>?) ?? const [];
    final refs = rawRefs
        .map((r) => QuranAyahRangeRef.fromJson(r as Map<String, dynamic>))
        .toList(growable: false);

    final resolvedAyahs = <Ayah>[];
    for (final ref in refs) {
      final surahAyahs = surahCache[ref.surahId] ??=
          await quranRepository.getAyahsBySurah(ref.surahId);
      for (final ayah in surahAyahs) {
        if (ayah.ayahNumber >= ref.startAyah &&
            ayah.ayahNumber <= ref.endAyah) {
          resolvedAyahs.add(ayah);
        }
      }
    }

    sections.add(
      TahlilSection(
        id: (map['id'] as String?) ?? 'tahlil_$i',
        title: (map['title'] as String?) ?? '',
        repeatCount: (map['repeat_count'] as num?)?.toInt() ?? 1,
        arabic: (map['arabic'] as String?) ?? '',
        latin: (map['latin'] as String?) ?? '',
        translationId: (map['translation_id'] as String?) ?? '',
        quranRefs: refs,
        resolvedAyahs: resolvedAyahs,
        source: source,
        reviewedBy: reviewedBy,
      ),
    );
  }

  return TahlilDataset(status: status, sections: sections);
}
