import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:nurani/features/ramadhan/domain/ramadhan_models.dart';

const String kRamadhanDoaAssetPath = 'assets/data/ramadhan_doa.json';

/// Memuat panduan niat & doa Ramadhan dari `assets/data/ramadhan_doa.json`
/// dengan validasi ketat: setiap entri wajib memiliki `source` dan `reviewed_by`.
class RamadhanDoaRepository {
  RamadhanDoaRepository({AssetBundle? assetBundle})
      : _assetBundle = assetBundle ?? rootBundle;

  final AssetBundle _assetBundle;

  Future<RamadhanDoaDataset> loadDataset() async {
    final raw = await _assetBundle.loadString(kRamadhanDoaAssetPath);
    return parseAndValidateRamadhanDoaJson(raw);
  }
}

/// Parser murni (dapat diuji tanpa asset bundle) yang menolak entri tanpa
/// `source` atau `reviewed_by` sesuai aturan akurasi konten keagamaan PRD.
RamadhanDoaDataset parseAndValidateRamadhanDoaJson(String rawJson) {
  final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
  final status = (decoded['status'] as String?) ?? 'DATA BELUM DIISI';
  final rawItems = (decoded['items'] as List<dynamic>?) ?? const [];

  final items = <RamadhanDoaEntry>[];
  for (var i = 0; i < rawItems.length; i++) {
    final map = rawItems[i] as Map<String, dynamic>;
    final source = ((map['source'] as String?) ?? '').trim();
    final reviewedBy = ((map['reviewed_by'] as String?) ?? '').trim();
    if (source.isEmpty || reviewedBy.isEmpty) {
      throw FormatException(
        'Entri ramadhan_doa[$i] wajib memiliki kolom source dan reviewed_by.',
      );
    }
    items.add(
      RamadhanDoaEntry(
        id: (map['id'] as String?) ?? 'ramadhan_$i',
        title: (map['title'] as String?) ?? '',
        arabic: (map['arabic'] as String?) ?? '',
        latin: (map['latin'] as String?) ?? '',
        translationId: (map['translation_id'] as String?) ?? '',
        source: source,
        reviewedBy: reviewedBy,
      ),
    );
  }

  return RamadhanDoaDataset(status: status, items: items);
}
