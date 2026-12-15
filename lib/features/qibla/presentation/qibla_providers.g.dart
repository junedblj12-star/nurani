// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'qibla_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(compassSource)
final compassSourceProvider = CompassSourceProvider._();

final class CompassSourceProvider
    extends $FunctionalProvider<CompassSource, CompassSource, CompassSource>
    with $Provider<CompassSource> {
  CompassSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'compassSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$compassSourceHash();

  @$internal
  @override
  $ProviderElement<CompassSource> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CompassSource create(Ref ref) {
    return compassSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CompassSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CompassSource>(value),
    );
  }
}

String _$compassSourceHash() => r'f06b364c0dcb4254cf5a3ccb1e3512b0ffde7a1a';

@ProviderFor(qiblaReading)
final qiblaReadingProvider = QiblaReadingProvider._();

final class QiblaReadingProvider
    extends $FunctionalProvider<QiblaReading, QiblaReading, QiblaReading>
    with $Provider<QiblaReading> {
  QiblaReadingProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'qiblaReadingProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$qiblaReadingHash();

  @$internal
  @override
  $ProviderElement<QiblaReading> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  QiblaReading create(Ref ref) {
    return qiblaReading(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(QiblaReading value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<QiblaReading>(value),
    );
  }
}

String _$qiblaReadingHash() => r'c4f10c624812ed2086ee064cc3ec40c7435f55ba';

@ProviderFor(compassSensorStream)
final compassSensorStreamProvider = CompassSensorStreamProvider._();

final class CompassSensorStreamProvider
    extends
        $FunctionalProvider<
          AsyncValue<CompassSensorReading>,
          CompassSensorReading,
          Stream<CompassSensorReading>
        >
    with
        $FutureModifier<CompassSensorReading>,
        $StreamProvider<CompassSensorReading> {
  CompassSensorStreamProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'compassSensorStreamProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$compassSensorStreamHash();

  @$internal
  @override
  $StreamProviderElement<CompassSensorReading> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<CompassSensorReading> create(Ref ref) {
    return compassSensorStream(ref);
  }
}

String _$compassSensorStreamHash() =>
    r'd3b019fd6f5b0cd87eca4a96cf37a33244920d25';
