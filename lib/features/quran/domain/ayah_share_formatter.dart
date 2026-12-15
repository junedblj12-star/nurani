import 'package:nurani/features/quran/domain/quran_models.dart';

/// Memformat teks salin & bagikan ayat Al-Quran.
///
/// Teks Arab dan terjemahan disisipkan persis byte-for-byte dari data sumber
/// tanpa modifikasi karakter apa pun.
String formatAyahForCopyOrShare({
  required Surah surah,
  required Ayah ayah,
}) {
  return '${ayah.textArabic}\n\n${ayah.textTranslationId}\n\n(QS. ${surah.nameLatin}:${ayah.ayahNumber})';
}

/// Rujukan singkat untuk laporan kesalahan teks tanpa data pribadi pengguna.
String formatAyahReportText({
  required Surah surah,
  required Ayah ayah,
}) {
  return 'Laporan kesalahan teks Al-Quran — QS. ${surah.nameLatin} (${surah.id}):${ayah.ayahNumber}';
}
