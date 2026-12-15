import 'package:material_ui/material_ui.dart';
import 'package:nurani/features/settings/presentation/preferences_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'theme_mode_provider.g.dart';

/// Mengelola pilihan tema aplikasi (terang, gelap, atau ikut sistem).
@Riverpod(keepAlive: true)
class ThemeModeController extends _$ThemeModeController {
  @override
  ThemeMode build() {
    final repo = ref.watch(preferencesRepositoryProvider);
    return repo?.loadThemeMode() ?? ThemeMode.system;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    await ref.read(preferencesRepositoryProvider)?.saveThemeMode(mode);
  }
}
