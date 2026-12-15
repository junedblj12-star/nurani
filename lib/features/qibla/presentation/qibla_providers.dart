import 'package:nurani/features/prayer/presentation/prayer_providers.dart';
import 'package:nurani/features/qibla/data/compass_source.dart';
import 'package:nurani/features/qibla/domain/qibla_calculator.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'qibla_providers.g.dart';

@Riverpod(keepAlive: true)
CompassSource compassSource(Ref ref) => const FlutterCompassSource();

@riverpod
QiblaReading qiblaReading(Ref ref) {
  final location = ref.watch(activeLocationControllerProvider).location;
  return QiblaCalculator.calculate(
    latitude: location.latitude,
    longitude: location.longitude,
  );
}

@riverpod
Stream<CompassSensorReading> compassSensorStream(Ref ref) {
  return ref.watch(compassSourceProvider).watchHeading();
}
