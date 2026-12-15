import 'package:nurani/features/quran/domain/quran_models.dart';

enum JumpValidationError {
  empty,
  invalidNumber,
  outOfRange,
}

class JumpValidationResult {
  const JumpValidationResult._({
    this.ayahNumber,
    this.error,
  });

  const JumpValidationResult.valid(int ayahNumber)
      : this._(ayahNumber: ayahNumber);

  const JumpValidationResult.invalid(JumpValidationError error)
      : this._(error: error);

  final int? ayahNumber;
  final JumpValidationError? error;

  bool get isValid => error == null && ayahNumber != null;
}

/// Memvalidasi nomor ayat tujuan terhadap jumlah ayat surah terpilih (Q-04).
JumpValidationResult validateJumpToAyah({
  required Surah surah,
  required String rawAyahInput,
}) {
  final trimmed = rawAyahInput.trim();
  if (trimmed.isEmpty) {
    return const JumpValidationResult.invalid(JumpValidationError.empty);
  }
  final parsed = int.tryParse(trimmed);
  if (parsed == null) {
    return const JumpValidationResult.invalid(
      JumpValidationError.invalidNumber,
    );
  }
  if (parsed < 1 || parsed > surah.ayahCount) {
    return const JumpValidationResult.invalid(JumpValidationError.outOfRange);
  }
  return JumpValidationResult.valid(parsed);
}
