// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'doa_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(doaRepository)
final doaRepositoryProvider = DoaRepositoryProvider._();

final class DoaRepositoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<DoaRepository>,
          DoaRepository,
          FutureOr<DoaRepository>
        >
    with $FutureModifier<DoaRepository>, $FutureProvider<DoaRepository> {
  DoaRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'doaRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$doaRepositoryHash();

  @$internal
  @override
  $FutureProviderElement<DoaRepository> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<DoaRepository> create(Ref ref) {
    return doaRepository(ref);
  }
}

String _$doaRepositoryHash() => r'1e957f736fe53316a5bb8774319a4b0fdadd71dc';

@ProviderFor(doaDataset)
final doaDatasetProvider = DoaDatasetProvider._();

final class DoaDatasetProvider
    extends
        $FunctionalProvider<
          AsyncValue<DoaDataset>,
          DoaDataset,
          FutureOr<DoaDataset>
        >
    with $FutureModifier<DoaDataset>, $FutureProvider<DoaDataset> {
  DoaDatasetProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'doaDatasetProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$doaDatasetHash();

  @$internal
  @override
  $FutureProviderElement<DoaDataset> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<DoaDataset> create(Ref ref) {
    return doaDataset(ref);
  }
}

String _$doaDatasetHash() => r'1d1feb8e1707935a900e5234fe4458af2533f277';

@ProviderFor(favoriteDoaIds)
final favoriteDoaIdsProvider = FavoriteDoaIdsProvider._();

final class FavoriteDoaIdsProvider
    extends
        $FunctionalProvider<
          AsyncValue<Set<String>>,
          Set<String>,
          Stream<Set<String>>
        >
    with $FutureModifier<Set<String>>, $StreamProvider<Set<String>> {
  FavoriteDoaIdsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'favoriteDoaIdsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$favoriteDoaIdsHash();

  @$internal
  @override
  $StreamProviderElement<Set<String>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<Set<String>> create(Ref ref) {
    return favoriteDoaIds(ref);
  }
}

String _$favoriteDoaIdsHash() => r'e4852987d67b8a73dce28ac3f2d1fbc29d81c2e1';
