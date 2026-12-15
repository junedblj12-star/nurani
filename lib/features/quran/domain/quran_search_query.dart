import 'package:nurani/features/quran/domain/arabic_search_normalizer.dart';

final RegExp _arabicCharsRe = RegExp(r'[\u0600-\u06FF]');
final RegExp _nonWordSeparatorRe = RegExp(
  r'[^\p{L}\p{N}]+',
  unicode: true,
);
final RegExp _arabicDiacriticCharRe = RegExp(
  r'[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\u0640]',
);

class ParsedQuranSearchQuery {
  const ParsedQuranSearchQuery({
    required this.rawQuery,
    required this.ftsExpression,
    required this.terms,
    required this.isArabic,
  });

  final String rawQuery;
  final String ftsExpression;
  final List<String> terms;
  final bool isArabic;

  bool get isEmpty => ftsExpression.isEmpty || terms.isEmpty;
}

/// Mengubah input pengguna menjadi ekspresi FTS5 yang aman dari karakter khusus
/// (seperti tanda hubung, kutip, titik dua, atau operator OR/NOT).
ParsedQuranSearchQuery parseQuranSearchQuery(String rawInput) {
  final trimmed = rawInput.trim();
  if (trimmed.isEmpty) {
    return const ParsedQuranSearchQuery(
      rawQuery: '',
      ftsExpression: '',
      terms: [],
      isArabic: false,
    );
  }

  final isArabic = _arabicCharsRe.hasMatch(trimmed);
  final prepared = isArabic ? normalizeArabicForSearch(trimmed) : trimmed;

  final tokens = prepared
      .split(_nonWordSeparatorRe)
      .map((t) => t.trim())
      .where((t) => t.isNotEmpty)
      .toList(growable: false);

  if (tokens.isEmpty) {
    return ParsedQuranSearchQuery(
      rawQuery: trimmed,
      ftsExpression: '',
      terms: const [],
      isArabic: isArabic,
    );
  }

  // Setiap token dibungkus tanda kutip ganda dengan akhiran `*` (prefix search)
  // dan digabung AND sehingga aman dari kata kunci FTS5 (AND/OR/NOT/NEAR).
  final columnPrefix = isArabic ? 'text_arabic_normalized:' : '';
  final ftsExpression = tokens
      .map((token) {
        final escaped = token.replaceAll('"', '""');
        return '$columnPrefix"$escaped"*';
      })
      .join(' AND ');

  return ParsedQuranSearchQuery(
    rawQuery: trimmed,
    ftsExpression: ftsExpression,
    terms: tokens,
    isArabic: isArabic,
  );
}

class TextHighlightSpan {
  const TextHighlightSpan({
    required this.text,
    required this.isHighlighted,
  });

  final String text;
  final bool isHighlighted;

  @override
  bool operator ==(Object other) {
    return other is TextHighlightSpan &&
        other.text == text &&
        other.isHighlighted == isHighlighted;
  }

  @override
  int get hashCode => Object.hash(text, isHighlighted);
}

/// Menghasilkan potongan teks dengan rentang kata yang cocok untuk disorot.
///
/// Mendukung pencarian Latin (tidak peka huruf besar/kecil) maupun Arab
/// (menormalkan harakat & variasi alif sambil tetap menampilkan teks Arab asli).
List<TextHighlightSpan> buildHighlightedSnippet({
  required String text,
  required List<String> terms,
  required bool isArabic,
  int maxLength = 170,
}) {
  if (text.isEmpty || terms.isEmpty) {
    return [TextHighlightSpan(text: _truncate(text, maxLength), isHighlighted: false)];
  }

  final ranges = isArabic
      ? _findArabicMatchRanges(text, terms)
      : _findLatinMatchRanges(text, terms);

  if (ranges.isEmpty) {
    return [TextHighlightSpan(text: _truncate(text, maxLength), isHighlighted: false)];
  }

  // Potong jendela teks di sekitar kecocokan pertama bila ayat terlalu panjang.
  var windowStart = 0;
  var windowEnd = text.length;
  var prefixEllipsis = false;
  var suffixEllipsis = false;

  if (text.length > maxLength) {
    final firstStart = ranges.first.$1;
    windowStart = (firstStart - 45).clamp(0, text.length);
    if (windowStart > 0) {
      // Mundur/maju ke batas spasi terdekat agar kata tidak terpotong di awal.
      final spaceIdx = text.indexOf(' ', windowStart);
      if (spaceIdx != -1 && spaceIdx < firstStart) {
        windowStart = spaceIdx + 1;
      }
      prefixEllipsis = true;
    }
    windowEnd = (windowStart + maxLength).clamp(windowStart, text.length);
    if (windowEnd < text.length) {
      final lastSpace = text.lastIndexOf(' ', windowEnd);
      if (lastSpace > windowStart + 40) {
        windowEnd = lastSpace;
      }
      suffixEllipsis = true;
    }
  }

  final spans = <TextHighlightSpan>[];
  if (prefixEllipsis) {
    spans.add(const TextHighlightSpan(text: '… ', isHighlighted: false));
  }

  var cursor = windowStart;
  for (final (rawStart, rawEnd) in ranges) {
    if (rawEnd <= windowStart) continue;
    if (rawStart >= windowEnd) break;

    final start = rawStart < windowStart ? windowStart : rawStart;
    final end = rawEnd > windowEnd ? windowEnd : rawEnd;

    if (start > cursor) {
      spans.add(
        TextHighlightSpan(
          text: text.substring(cursor, start),
          isHighlighted: false,
        ),
      );
    }
    if (end > start) {
      spans.add(
        TextHighlightSpan(
          text: text.substring(start, end),
          isHighlighted: true,
        ),
      );
    }
    cursor = end;
  }

  if (cursor < windowEnd) {
    spans.add(
      TextHighlightSpan(
        text: text.substring(cursor, windowEnd),
        isHighlighted: false,
      ),
    );
  }
  if (suffixEllipsis) {
    spans.add(const TextHighlightSpan(text: ' …', isHighlighted: false));
  }

  return spans;
}

String _truncate(String text, int maxLength) {
  if (text.length <= maxLength) return text;
  final cut = text.lastIndexOf(' ', maxLength);
  final end = cut > maxLength ~/ 2 ? cut : maxLength;
  return '${text.substring(0, end)} …';
}

List<(int, int)> _findLatinMatchRanges(String text, List<String> terms) {
  final lower = text.toLowerCase();
  final rawRanges = <(int, int)>[];

  for (final term in terms) {
    final needle = term.toLowerCase();
    if (needle.isEmpty) continue;
    var index = 0;
    while (true) {
      final found = lower.indexOf(needle, index);
      if (found == -1) break;
      rawRanges.add((found, found + needle.length));
      index = found + needle.length;
    }
  }
  return _mergeRanges(rawRanges);
}

List<(int, int)> _findArabicMatchRanges(String text, List<String> terms) {
  // Bangun peta indeks dari karakter Arab ternormalisasi -> indeks karakter asli.
  final normBuf = StringBuffer();
  final normToOrigStart = <int>[];

  for (var i = 0; i < text.length; i++) {
    final ch = text[i];
    if (_arabicDiacriticCharRe.hasMatch(ch)) continue;
    var normalized = ch;
    if (ch == '\u0622' || ch == '\u0623' || ch == '\u0625' || ch == '\u0671') {
      normalized = '\u0627';
    } else if (ch == '\u0649') {
      normalized = '\u064A';
    }
    normBuf.write(normalized);
    normToOrigStart.add(i);
  }

  final normStr = normBuf.toString();
  final rawRanges = <(int, int)>[];

  for (final term in terms) {
    final needle = normalizeArabicForSearch(term);
    if (needle.isEmpty) continue;
    var idx = 0;
    while (true) {
      final found = normStr.indexOf(needle, idx);
      if (found == -1) break;
      final origStart = normToOrigStart[found];
      var origEnd = normToOrigStart[found + needle.length - 1] + 1;
      // Sertakan harakat yang menempel tepat setelah huruf terakhir kecocokan.
      while (origEnd < text.length && _arabicDiacriticCharRe.hasMatch(text[origEnd])) {
        origEnd++;
      }
      rawRanges.add((origStart, origEnd));
      idx = found + needle.length;
    }
  }
  return _mergeRanges(rawRanges);
}

List<(int, int)> _mergeRanges(List<(int, int)> ranges) {
  if (ranges.length <= 1) return ranges;
  ranges.sort((a, b) => a.$1.compareTo(b.$1));
  final merged = <(int, int)>[ranges.first];
  for (var i = 1; i < ranges.length; i++) {
    final prev = merged.last;
    final curr = ranges[i];
    if (curr.$1 <= prev.$2) {
      merged[merged.length - 1] = (prev.$1, curr.$2 > prev.$2 ? curr.$2 : prev.$2);
    } else {
      merged.add(curr);
    }
  }
  return merged;
}
