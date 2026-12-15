import 'package:nurani/features/quran/domain/quran_models.dart';
import 'package:nurani/features/settings/data/preferences_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'preferences_providers.g.dart';

/// Di-override di `main.dart` setelah `SharedPreferences.getInstance()`.
/// Bernilai `null` pada test yang tidak membutuhkan persistensi disk.
@Riverpod(keepAlive: true)
SharedPreferences? sharedPreferences(Ref ref) => null;

@Riverpod(keepAlive: true)
PreferencesRepository? preferencesRepository(Ref ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  if (prefs == null) return null;
  return PreferencesRepository(prefs);
}

@Riverpod(keepAlive: true)
class ReadingPreferencesController extends _$ReadingPreferencesController {
  @override
  ReadingPreferences build() {
    final repo = ref.watch(preferencesRepositoryProvider);
    return repo?.loadReadingPreferences() ?? const ReadingPreferences();
  }

  Future<void> setArabicFontLevel(int level) async {
    final next = state.copyWith(arabicFontLevel: level);
    state = next;
    await ref.read(preferencesRepositoryProvider)?.saveReadingPreferences(next);
  }

  Future<void> setTranslationFontLevel(int level) async {
    final next = state.copyWith(translationFontLevel: level);
    state = next;
    await ref.read(preferencesRepositoryProvider)?.saveReadingPreferences(next);
  }

  Future<void> setShowTransliteration(bool value) async {
    final next = state.copyWith(showTransliteration: value);
    state = next;
    await ref.read(preferencesRepositoryProvider)?.saveReadingPreferences(next);
  }
}
