// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(quranDbAssetCopier)
final quranDbAssetCopierProvider = QuranDbAssetCopierProvider._();

final class QuranDbAssetCopierProvider
    extends
        $FunctionalProvider<
          QuranDbAssetCopier,
          QuranDbAssetCopier,
          QuranDbAssetCopier
        >
    with $Provider<QuranDbAssetCopier> {
  QuranDbAssetCopierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'quranDbAssetCopierProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$quranDbAssetCopierHash();

  @$internal
  @override
  $ProviderElement<QuranDbAssetCopier> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  QuranDbAssetCopier create(Ref ref) {
    return quranDbAssetCopier(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(QuranDbAssetCopier value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<QuranDbAssetCopier>(value),
    );
  }
}

String _$quranDbAssetCopierHash() =>
    r'04d4f0cf1a3c37ca65049644e43ecb6c1d640a87';

@ProviderFor(quranDatabase)
final quranDatabaseProvider = QuranDatabaseProvider._();

final class QuranDatabaseProvider
    extends
        $FunctionalProvider<
          AsyncValue<QuranDatabase>,
          QuranDatabase,
          FutureOr<QuranDatabase>
        >
    with $FutureModifier<QuranDatabase>, $FutureProvider<QuranDatabase> {
  QuranDatabaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'quranDatabaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$quranDatabaseHash();

  @$internal
  @override
  $FutureProviderElement<QuranDatabase> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<QuranDatabase> create(Ref ref) {
    return quranDatabase(ref);
  }
}

String _$quranDatabaseHash() => r'3f7093b814bcd3310cfa8c11e4df6723dab14bb0';

@ProviderFor(userDatabase)
final userDatabaseProvider = UserDatabaseProvider._();

final class UserDatabaseProvider
    extends
        $FunctionalProvider<
          AsyncValue<UserDatabase>,
          UserDatabase,
          FutureOr<UserDatabase>
        >
    with $FutureModifier<UserDatabase>, $FutureProvider<UserDatabase> {
  UserDatabaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'userDatabaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$userDatabaseHash();

  @$internal
  @override
  $FutureProviderElement<UserDatabase> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<UserDatabase> create(Ref ref) {
    return userDatabase(ref);
  }
}

String _$userDatabaseHash() => r'7ac04c2772f2b75091cf572d4948b4ad42b6a62a';
