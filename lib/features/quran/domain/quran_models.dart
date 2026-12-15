// Model domain murni untuk modul Al-Quran (tanpa ketergantungan Flutter).

enum RevelationType {
  makkiyah,
  madaniyah;

  static RevelationType fromRaw(String raw) {
    return raw.toLowerCase() == 'medinan' ? madaniyah : makkiyah;
  }
}

class Surah {
  const Surah({
    required this.id,
    required this.nameArabic,
    required this.nameLatin,
    required this.meaningEn,
    required this.revelationType,
    required this.ayahCount,
    required this.revelationOrder,
    this.meaningId,
    this.bismillah,
  });

  final int id;
  final String nameArabic;
  final String nameLatin;
  final String meaningEn;
  final String? meaningId;
  final RevelationType revelationType;
  final int ayahCount;
  final int revelationOrder;
  final String? bismillah;

  /// Arti nama surah yang ditampilkan (memakai terjemahan Indonesia jika ada,
  /// atau arti dari metadata resmi Tanzil).
  String get displayMeaning => meaningId ?? meaningEn;

  bool get hasBismillahHeader => bismillah != null && bismillah!.isNotEmpty;
}

class Ayah {
  const Ayah({
    required this.id,
    required this.surahId,
    required this.ayahNumber,
    required this.juzNumber,
    required this.pageNumber,
    required this.textArabic,
    required this.textTranslationId,
    this.textTransliteration,
    this.sajdaType,
  });

  final int id;
  final int surahId;
  final int ayahNumber;
  final int juzNumber;
  final int pageNumber;

  /// Teks Arab Uthmani utuh byte-for-byte dari sumber Tanzil.
  final String textArabic;

  /// Terjemahan Bahasa Indonesia utuh dari sumber Kemenag RI (Tanzil).
  final String textTranslationId;

  final String? textTransliteration;
  final String? sajdaType;

  bool get isSajda => sajdaType != null && sajdaType!.isNotEmpty;
}

class JuzSummary {
  const JuzSummary({
    required this.id,
    required this.startSurahId,
    required this.startSurahNameLatin,
    required this.startSurahNameArabic,
    required this.startAyahNumber,
    required this.endSurahId,
    required this.endSurahNameLatin,
    required this.endAyahNumber,
    required this.ayahCount,
  });

  final int id;
  final int startSurahId;
  final String startSurahNameLatin;
  final String startSurahNameArabic;
  final int startAyahNumber;
  final int endSurahId;
  final String endSurahNameLatin;
  final int endAyahNumber;
  final int ayahCount;
}

class LastReadPosition {
  const LastReadPosition({
    required this.surahId,
    required this.ayahNumber,
    required this.updatedAt,
    this.surahNameLatin,
  });

  final int surahId;
  final int ayahNumber;
  final DateTime updatedAt;
  final String? surahNameLatin;
}

class BookmarkRecord {
  const BookmarkRecord({
    required this.surahId,
    required this.ayahNumber,
    required this.createdAt,
  });

  final int surahId;
  final int ayahNumber;
  final DateTime createdAt;
}

class BookmarkDisplayItem {
  const BookmarkDisplayItem({
    required this.surahId,
    required this.ayahNumber,
    required this.surahNameLatin,
    required this.surahNameArabic,
    required this.textArabic,
    required this.textTranslationId,
    required this.createdAt,
  });

  final int surahId;
  final int ayahNumber;
  final String surahNameLatin;
  final String surahNameArabic;
  final String textArabic;
  final String textTranslationId;
  final DateTime createdAt;
}

class QuranSearchResultItem {
  const QuranSearchResultItem({
    required this.ayahId,
    required this.surahId,
    required this.ayahNumber,
    required this.surahNameLatin,
    required this.textArabic,
    required this.textTranslationId,
  });

  final int ayahId;
  final int surahId;
  final int ayahNumber;
  final String surahNameLatin;
  final String textArabic;
  final String textTranslationId;
}

class QuranSearchResultPage {
  const QuranSearchResultPage({
    required this.query,
    required this.terms,
    required this.isArabic,
    required this.totalCount,
    required this.items,
  });

  static const int defaultLimit = 200;

  final String query;
  final List<String> terms;
  final bool isArabic;
  final int totalCount;
  final List<QuranSearchResultItem> items;

  bool get isTruncated => totalCount > items.length;
}

/// Preferensi tampilan baca Al-Quran (5 tingkat huruf Arab & 5 tingkat terjemahan).
class ReadingPreferences {
  const ReadingPreferences({
    this.arabicFontLevel = defaultLevel,
    this.translationFontLevel = defaultLevel,
    this.showTransliteration = true,
  });

  static const int minLevel = 1;
  static const int maxLevel = 5;
  static const int defaultLevel = 3;

  static const List<double> arabicFontSizes = [22, 26, 30, 36, 42];
  static const List<double> translationFontSizes = [13, 14.5, 16, 18, 21];

  /// Tinggi baris teks Arab minimal 1,8x ukuran huruf sesuai PRD.
  static const double arabicLineHeight = 2.0;
  static const double translationLineHeight = 1.55;

  final int arabicFontLevel;
  final int translationFontLevel;
  final bool showTransliteration;

  double get arabicFontSize =>
      arabicFontSizes[(arabicFontLevel.clamp(minLevel, maxLevel)) - 1];

  double get translationFontSize =>
      translationFontSizes[(translationFontLevel.clamp(minLevel, maxLevel)) - 1];

  ReadingPreferences copyWith({
    int? arabicFontLevel,
    int? translationFontLevel,
    bool? showTransliteration,
  }) {
    return ReadingPreferences(
      arabicFontLevel:
          (arabicFontLevel ?? this.arabicFontLevel).clamp(minLevel, maxLevel),
      translationFontLevel:
          (translationFontLevel ?? this.translationFontLevel)
              .clamp(minLevel, maxLevel),
      showTransliteration: showTransliteration ?? this.showTransliteration,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ReadingPreferences &&
        other.arabicFontLevel == arabicFontLevel &&
        other.translationFontLevel == translationFontLevel &&
        other.showTransliteration == showTransliteration;
  }

  @override
  int get hashCode =>
      Object.hash(arabicFontLevel, translationFontLevel, showTransliteration);
}
