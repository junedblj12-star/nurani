// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'preferences_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Di-override di `main.dart` setelah `SharedPreferences.getInstance()`.
/// Bernilai `null` pada test yang tidak membutuhkan persistensi disk.

@ProviderFor(sharedPreferences)
final sharedPreferencesProvider = SharedPreferencesProvider._();

/// Di-override di `main.dart` setelah `SharedPreferences.getInstance()`.
/// Bernilai `null` pada test yang tidak membutuhkan persistensi disk.

final class SharedPreferencesProvider
    extends
        $FunctionalProvider<
          SharedPreferences?,
          SharedPreferences?,
          SharedPreferences?
        >
    with $Provider<SharedPreferences?> {
  /// Di-override di `main.dart` setelah `SharedPreferences.getInstance()`.
  /// Bernilai `null` pada test yang tidak membutuhkan persistensi disk.
  SharedPreferencesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sharedPreferencesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sharedPreferencesHash();

  @$internal
  @override
  $ProviderElement<SharedPreferences?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SharedPreferences? create(Ref ref) {
    return sharedPreferences(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SharedPreferences? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SharedPreferences?>(value),
    );
  }
}

String _$sharedPreferencesHash() => r'efc8dcb2ecba79b47bc2d0862a052964c20a8faa';

@ProviderFor(preferencesRepository)
final preferencesRepositoryProvider = PreferencesRepositoryProvider._();

final class PreferencesRepositoryProvider
    extends
        $FunctionalProvider<
          PreferencesRepository?,
          PreferencesRepository?,
          PreferencesRepository?
        >
    with $Provider<PreferencesRepository?> {
  PreferencesRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'preferencesRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$preferencesRepositoryHash();

  @$internal
  @override
  $ProviderElement<PreferencesRepository?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PreferencesRepository? create(Ref ref) {
    return preferencesRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PreferencesRepository? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PreferencesRepository?>(value),
    );
  }
}

String _$preferencesRepositoryHash() =>
    r'ff412de5b43b1865e743cf40e4625c55db0edee6';

@ProviderFor(ReadingPreferencesController)
final readingPreferencesControllerProvider =
    ReadingPreferencesControllerProvider._();

final class ReadingPreferencesControllerProvider
    extends
        $NotifierProvider<ReadingPreferencesController, ReadingPreferences> {
  ReadingPreferencesControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'readingPreferencesControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$readingPreferencesControllerHash();

  @$internal
  @override
  ReadingPreferencesController create() => ReadingPreferencesController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReadingPreferences value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReadingPreferences>(value),
    );
  }
}

String _$readingPreferencesControllerHash() =>
    r'df5e3f83c4e661ec1275826d708da243094a845b';

abstract class _$ReadingPreferencesController
    extends $Notifier<ReadingPreferences> {
  ReadingPreferences build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ReadingPreferences, ReadingPreferences>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ReadingPreferences, ReadingPreferences>,
              ReadingPreferences,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
