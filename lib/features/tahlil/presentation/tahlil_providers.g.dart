// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tahlil_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(wakelockService)
final wakelockServiceProvider = WakelockServiceProvider._();

final class WakelockServiceProvider
    extends
        $FunctionalProvider<WakelockService, WakelockService, WakelockService>
    with $Provider<WakelockService> {
  WakelockServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'wakelockServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$wakelockServiceHash();

  @$internal
  @override
  $ProviderElement<WakelockService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  WakelockService create(Ref ref) {
    return wakelockService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WakelockService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WakelockService>(value),
    );
  }
}

String _$wakelockServiceHash() => r'b5b1a0625f044bf88f8eb8bcd75b5ca64ce383e8';

@ProviderFor(tahlilRepository)
final tahlilRepositoryProvider = TahlilRepositoryProvider._();

final class TahlilRepositoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<TahlilRepository>,
          TahlilRepository,
          FutureOr<TahlilRepository>
        >
    with $FutureModifier<TahlilRepository>, $FutureProvider<TahlilRepository> {
  TahlilRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tahlilRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tahlilRepositoryHash();

  @$internal
  @override
  $FutureProviderElement<TahlilRepository> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<TahlilRepository> create(Ref ref) {
    return tahlilRepository(ref);
  }
}

String _$tahlilRepositoryHash() => r'5ed0be2ae1516361edeba82bd86bd3d895e35152';

@ProviderFor(tahlilDataset)
final tahlilDatasetProvider = TahlilDatasetProvider._();

final class TahlilDatasetProvider
    extends
        $FunctionalProvider<
          AsyncValue<TahlilDataset>,
          TahlilDataset,
          FutureOr<TahlilDataset>
        >
    with $FutureModifier<TahlilDataset>, $FutureProvider<TahlilDataset> {
  TahlilDatasetProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tahlilDatasetProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tahlilDatasetHash();

  @$internal
  @override
  $FutureProviderElement<TahlilDataset> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<TahlilDataset> create(Ref ref) {
    return tahlilDataset(ref);
  }
}

String _$tahlilDatasetHash() => r'b872b1eb967cd8afd7d387335a77101b6cbe0519';

@ProviderFor(TahlilAlmarhumController)
final tahlilAlmarhumControllerProvider = TahlilAlmarhumControllerProvider._();

final class TahlilAlmarhumControllerProvider
    extends $NotifierProvider<TahlilAlmarhumController, String> {
  TahlilAlmarhumControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tahlilAlmarhumControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tahlilAlmarhumControllerHash();

  @$internal
  @override
  TahlilAlmarhumController create() => TahlilAlmarhumController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$tahlilAlmarhumControllerHash() =>
    r'dd7cf2dd8305d4544ac809bdba5c77dd64971bdb';

abstract class _$TahlilAlmarhumController extends $Notifier<String> {
  String build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String, String>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String, String>,
              String,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Mengelola Mode Baca Bersama Tahlil (huruf Arab ekstra besar + layar tetap nyala).

@ProviderFor(TahlilGroupModeController)
final tahlilGroupModeControllerProvider = TahlilGroupModeControllerProvider._();

/// Mengelola Mode Baca Bersama Tahlil (huruf Arab ekstra besar + layar tetap nyala).
final class TahlilGroupModeControllerProvider
    extends $NotifierProvider<TahlilGroupModeController, bool> {
  /// Mengelola Mode Baca Bersama Tahlil (huruf Arab ekstra besar + layar tetap nyala).
  TahlilGroupModeControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tahlilGroupModeControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tahlilGroupModeControllerHash();

  @$internal
  @override
  TahlilGroupModeController create() => TahlilGroupModeController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$tahlilGroupModeControllerHash() =>
    r'd70741aca55e0ba76b1ba9ec86d5e4d2ff233ae5';

/// Mengelola Mode Baca Bersama Tahlil (huruf Arab ekstra besar + layar tetap nyala).

abstract class _$TahlilGroupModeController extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
