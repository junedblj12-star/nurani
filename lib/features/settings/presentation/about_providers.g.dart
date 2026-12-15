// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'about_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(audioStorageCleaner)
final audioStorageCleanerProvider = AudioStorageCleanerProvider._();

final class AudioStorageCleanerProvider
    extends
        $FunctionalProvider<
          AudioStorageCleaner,
          AudioStorageCleaner,
          AudioStorageCleaner
        >
    with $Provider<AudioStorageCleaner> {
  AudioStorageCleanerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'audioStorageCleanerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$audioStorageCleanerHash();

  @$internal
  @override
  $ProviderElement<AudioStorageCleaner> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AudioStorageCleaner create(Ref ref) {
    return audioStorageCleaner(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AudioStorageCleaner value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AudioStorageCleaner>(value),
    );
  }
}

String _$audioStorageCleanerHash() =>
    r'7c83948064df1d1582778edc9e3893551e476e74';

@ProviderFor(appVersionLabel)
final appVersionLabelProvider = AppVersionLabelProvider._();

final class AppVersionLabelProvider
    extends $FunctionalProvider<AsyncValue<String>, String, FutureOr<String>>
    with $FutureModifier<String>, $FutureProvider<String> {
  AppVersionLabelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appVersionLabelProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appVersionLabelHash();

  @$internal
  @override
  $FutureProviderElement<String> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String> create(Ref ref) {
    return appVersionLabel(ref);
  }
}

String _$appVersionLabelHash() => r'879596720c3e609fcb3e605165f57e630708b48c';
