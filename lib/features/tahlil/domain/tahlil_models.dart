import 'package:nurani/features/quran/domain/quran_models.dart';

/// Rujukan rentang ayat Al-Quran (`surah:start_ayah..end_ayah`) untuk dimuat
/// langsung dari `quran.db`, bukan diketik ulang di JSON.
class QuranAyahRangeRef {
  const QuranAyahRangeRef({
    required this.surahId,
    required this.startAyah,
    required this.endAyah,
  });

  factory QuranAyahRangeRef.fromJson(Map<String, dynamic> json) {
    final surah = (json['surah'] as num).toInt();
    final start = (json['start_ayah'] as num).toInt();
    final end = (json['end_ayah'] as num?)?.toInt() ?? start;
    if (surah < 1 || surah > 114 || start < 1 || end < start) {
      throw FormatException('Rujukan quran_refs tidak valid: $json');
    }
    return QuranAyahRangeRef(
      surahId: surah,
      startAyah: start,
      endAyah: end,
    );
  }

  final int surahId;
  final int startAyah;
  final int endAyah;
}

class TahlilSection {
  const TahlilSection({
    required this.id,
    required this.title,
    required this.arabic,
    required this.latin,
    required this.translationId,
    required this.source,
    required this.reviewedBy,
    this.repeatCount = 1,
    this.quranRefs = const [],
    this.resolvedAyahs = const [],
  });

  final String id;
  final String title;
  final int repeatCount;
  final String arabic;
  final String latin;
  final String translationId;
  final List<QuranAyahRangeRef> quranRefs;
  final List<Ayah> resolvedAyahs;
  final String source;
  final String reviewedBy;

  bool get hasQuranAyahs => resolvedAyahs.isNotEmpty;
}

class TahlilDataset {
  const TahlilDataset({
    required this.status,
    required this.sections,
  });

  final String status;
  final List<TahlilSection> sections;

  bool get isEmpty => sections.isEmpty;
}

/// Menyisipkan nama almarhum/almarhumah (disimpan lokal) ke placeholder `{almarhum}`.
String applyAlmarhumPlaceholder(String text, String almarhumName) {
  final trimmed = almarhumName.trim();
  return text.replaceAll('{almarhum}', trimmed.isEmpty ? '...' : trimmed);
}
