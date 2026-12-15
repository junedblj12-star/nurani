import 'package:nurani/features/quran/presentation/quran_providers.dart';
import 'package:nurani/features/settings/presentation/preferences_providers.dart';
import 'package:nurani/features/tahlil/data/tahlil_repository.dart';
import 'package:nurani/features/tahlil/data/wakelock_service.dart';
import 'package:nurani/features/tahlil/domain/tahlil_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'tahlil_providers.g.dart';

@Riverpod(keepAlive: true)
WakelockService wakelockService(Ref ref) => const PlatformWakelockService();

@Riverpod(keepAlive: true)
Future<TahlilRepository> tahlilRepository(Ref ref) async {
  final quranRepo = await ref.watch(quranRepositoryProvider.future);
  return TahlilRepository(quranRepository: quranRepo);
}

@Riverpod(keepAlive: true)
Future<TahlilDataset> tahlilDataset(Ref ref) async {
  final repo = await ref.watch(tahlilRepositoryProvider.future);
  return repo.loadDataset();
}

@Riverpod(keepAlive: true)
class TahlilAlmarhumController extends _$TahlilAlmarhumController {
  @override
  String build() {
    final repo = ref.watch(preferencesRepositoryProvider);
    return repo?.loadTahlilAlmarhumName() ?? '';
  }

  Future<void> setName(String name) async {
    final trimmed = name.trim();
    state = trimmed;
    await ref.read(preferencesRepositoryProvider)?.saveTahlilAlmarhumName(trimmed);
  }
}

/// Mengelola Mode Baca Bersama Tahlil (huruf Arab ekstra besar + layar tetap nyala).
@riverpod
class TahlilGroupModeController extends _$TahlilGroupModeController {
  @override
  bool build() {
    final wakelock = ref.watch(wakelockServiceProvider);
    ref.onDispose(() {
      wakelock.setEnabled(false);
    });
    return false;
  }

  Future<void> toggle() => setEnabled(!state);

  Future<void> setEnabled(bool enabled) async {
    state = enabled;
    await ref.read(wakelockServiceProvider).setEnabled(enabled);
  }
}
