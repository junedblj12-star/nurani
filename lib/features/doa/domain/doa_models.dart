import 'package:nurani/features/quran/domain/quran_models.dart';
import 'package:nurani/features/tahlil/domain/tahlil_models.dart';

class DoaCategory {
  const DoaCategory({
    required this.id,
    required this.name,
    required this.iconKey,
  });

  factory DoaCategory.fromJson(Map<String, dynamic> json) {
    return DoaCategory(
      id: json['id'] as String,
      name: json['name'] as String,
      iconKey: (json['icon'] as String?) ?? 'menu_book',
    );
  }

  final String id;
  final String name;
  final String iconKey;
}

class DoaEntry {
  const DoaEntry({
    required this.id,
    required this.categoryId,
    required this.title,
    required this.arabic,
    required this.latin,
    required this.translationId,
    required this.source,
    required this.reviewedBy,
    this.quranRefs = const [],
    this.resolvedAyahs = const [],
  });

  final String id;
  final String categoryId;
  final String title;
  final String arabic;
  final String latin;
  final String translationId;
  final String source;
  final String reviewedBy;
  final List<QuranAyahRangeRef> quranRefs;
  final List<Ayah> resolvedAyahs;

  String get displayArabic => resolvedAyahs.isNotEmpty
      ? resolvedAyahs.map((a) => a.textArabic).join(' ')
      : arabic;

  String get displayTranslation => resolvedAyahs.isNotEmpty
      ? resolvedAyahs.map((a) => a.textTranslationId).join(' ')
      : translationId;
}

class DoaDataset {
  const DoaDataset({
    required this.status,
    required this.categories,
    required this.items,
  });

  final String status;
  final List<DoaCategory> categories;
  final List<DoaEntry> items;

  bool get isEmpty => items.isEmpty;
}

/// Filter & pencarian offline judul dan arti doa (D-01).
List<DoaEntry> filterDoaEntries({
  required List<DoaEntry> items,
  String? categoryId,
  String query = '',
}) {
  final lower = query.trim().toLowerCase();
  return items.where((item) {
    if (categoryId != null && item.categoryId != categoryId) {
      return false;
    }
    if (lower.isEmpty) return true;
    return item.title.toLowerCase().contains(lower) ||
        item.displayTranslation.toLowerCase().contains(lower) ||
        item.latin.toLowerCase().contains(lower) ||
        item.source.toLowerCase().contains(lower);
  }).toList(growable: false);
}

String formatDoaForCopyOrShare(DoaEntry doa) {
  final buffer = StringBuffer()
    ..writeln(doa.title)
    ..writeln()
    ..writeln(doa.displayArabic);
  if (doa.latin.isNotEmpty) {
    buffer
      ..writeln()
      ..writeln(doa.latin);
  }
  buffer
    ..writeln()
    ..writeln(doa.displayTranslation)
    ..writeln()
    ..write('(Sumber: ${doa.source})');
  return buffer.toString();
}

String formatDoaReportText(DoaEntry doa) {
  return 'Laporan kesalahan teks Doa — ${doa.title} (${doa.id}, ${doa.source})';
}
