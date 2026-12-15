import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:nurani/features/doa/domain/doa_models.dart';
import 'package:nurani/features/quran/data/quran_repository.dart';
import 'package:nurani/features/quran/domain/quran_models.dart';
import 'package:nurani/features/tahlil/domain/tahlil_models.dart';

const String kDoaAssetPath = 'assets/data/doa.json';

/// Memuat daftar doa berkategori (termasuk Ziarah Kubur) dari `assets/data/doa.json`
/// dengan validasi ketat: setiap entri wajib memiliki `source` dan `reviewed_by`.
class DoaRepository {
  DoaRepository({
    required this.quranRepository,
    AssetBundle? assetBundle,
  }) : _assetBundle = assetBundle ?? rootBundle;

  final QuranRepository quranRepository;
  final AssetBundle _assetBundle;

  Future<DoaDataset> loadDataset() async {
    final raw = await _assetBundle.loadString(kDoaAssetPath);
    return parseAndResolveDoaJson(
      rawJson: raw,
      quranRepository: quranRepository,
    );
  }
}

Future<DoaDataset> parseAndResolveDoaJson({
  required String rawJson,
  required QuranRepository quranRepository,
}) async {
  final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
  final status = (decoded['status'] as String?) ?? 'DATA BELUM DIISI';
  final rawCategories = (decoded['categories'] as List<dynamic>?) ?? const [];
  final rawItems = (decoded['items'] as List<dynamic>?) ?? const [];

  final categories = rawCategories
      .map((c) => DoaCategory.fromJson(c as Map<String, dynamic>))
      .toList(growable: false);

  final surahCache = <int, List<Ayah>>{};
  final items = <DoaEntry>[];
  for (var i = 0; i < rawItems.length; i++) {
    final map = rawItems[i] as Map<String, dynamic>;
    final source = ((map['source'] as String?) ?? '').trim();
    final reviewedBy = ((map['reviewed_by'] as String?) ?? '').trim();
    if (source.isEmpty || reviewedBy.isEmpty) {
      throw FormatException(
        'Entri doa[$i] wajib memiliki kolom source dan reviewed_by.',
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

    items.add(
      DoaEntry(
        id: (map['id'] as String?) ?? 'doa_$i',
        categoryId: (map['category_id'] as String?) ?? 'quran',
        title: (map['title'] as String?) ?? '',
        arabic: (map['arabic'] as String?) ?? '',
        latin: (map['latin'] as String?) ?? '',
        translationId: (map['translation_id'] as String?) ?? '',
        source: source,
        reviewedBy: reviewedBy,
        quranRefs: refs,
        resolvedAyahs: resolvedAyahs,
      ),
    );
  }

  return DoaDataset(status: status, categories: categories, items: items);
}
