/// Utilitas normalisasi teks Arab KHUSUS untuk kueri pencarian FTS5.
///
/// Teks Arab Al-Quran yang ditampilkan ke pengguna tidak pernah dinormalisasi
/// atau diubah; fungsi ini hanya dipakai untuk menyamakan kueri pencarian
/// dengan kolom indeks `ayahs_fts.text_arabic_normalized`.
final RegExp _arabicDiacriticsRe = RegExp(
  r'[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\u0640]',
);
final RegExp _alifVariantsRe = RegExp(r'[\u0622\u0623\u0625\u0671]');
final RegExp _whitespaceRe = RegExp(r'\s+');

String normalizeArabicForSearch(String input) {
  var cleaned = input.replaceAll(_arabicDiacriticsRe, '');
  cleaned = cleaned.replaceAll(_alifVariantsRe, '\u0627'); // -> ا
  cleaned = cleaned.replaceAll('\u0649', '\u064A'); // ى -> ي
  return cleaned.replaceAll(_whitespaceRe, ' ').trim();
}
