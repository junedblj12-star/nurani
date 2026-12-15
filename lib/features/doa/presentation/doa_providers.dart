import 'package:nurani/features/doa/data/doa_repository.dart';
import 'package:nurani/features/doa/domain/doa_models.dart';
import 'package:nurani/features/quran/presentation/quran_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'doa_providers.g.dart';

@Riverpod(keepAlive: true)
Future<DoaRepository> doaRepository(Ref ref) async {
  final quranRepo = await ref.watch(quranRepositoryProvider.future);
  return DoaRepository(quranRepository: quranRepo);
}

@Riverpod(keepAlive: true)
Future<DoaDataset> doaDataset(Ref ref) async {
  final repo = await ref.watch(doaRepositoryProvider.future);
  return repo.loadDataset();
}

@riverpod
Stream<Set<String>> favoriteDoaIds(Ref ref) async* {
  final userRepo = await ref.watch(userQuranRepositoryProvider.future);
  yield* userRepo.watchFavoriteDoaIds();
}
