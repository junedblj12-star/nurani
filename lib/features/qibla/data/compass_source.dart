import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:nurani/features/qibla/domain/qibla_calculator.dart';

enum CompassSensorStatus {
  waiting,
  available,
  noSensor,
}

class CompassSensorReading {
  const CompassSensorReading({
    required this.status,
    this.headingDegrees,
    this.accuracyDegrees,
  });

  const CompassSensorReading.waiting() : this(status: CompassSensorStatus.waiting);

  const CompassSensorReading.noSensor()
      : this(status: CompassSensorStatus.noSensor);

  factory CompassSensorReading.available({
    required double headingDegrees,
    double? accuracyDegrees,
  }) {
    return CompassSensorReading(
      status: CompassSensorStatus.available,
      headingDegrees: QiblaCalculator.normalizeDegrees(headingDegrees),
      accuracyDegrees: accuracyDegrees,
    );
  }

  final CompassSensorStatus status;
  final double? headingDegrees;
  final double? accuracyDegrees;

  CompassAccuracyLevel get accuracyLevel =>
      QiblaCalculator.classifyAccuracy(accuracyDegrees);
}

/// Kontrak sumber sensor kompas agar mudah diuji (termasuk simulasi HP tanpa magnetometer).
abstract class CompassSource {
  Stream<CompassSensorReading> watchHeading();
}

/// Implementasi nyata memakai `flutter_compass` dengan fallback aman tanpa crash
/// bila perangkat tidak memiliki sensor magnetometer.
class FlutterCompassSource implements CompassSource {
  const FlutterCompassSource({
    this.detectionTimeout = const Duration(seconds: 3),
  });

  final Duration detectionTimeout;

  @override
  Stream<CompassSensorReading> watchHeading() {
    late final StreamController<CompassSensorReading> controller;
    StreamSubscription<CompassEvent>? sub;
    Timer? timeoutTimer;
    var receivedValidEvent = false;

    void emitNoSensor() {
      if (!controller.isClosed) {
        controller.add(const CompassSensorReading.noSensor());
      }
    }

    controller = StreamController<CompassSensorReading>(
      onListen: () {
        controller.add(const CompassSensorReading.waiting());
        final rawStream = FlutterCompass.events;
        if (rawStream == null) {
          emitNoSensor();
          return;
        }

        timeoutTimer = Timer(detectionTimeout, () {
          if (!receivedValidEvent) {
            emitNoSensor();
          }
        });

        try {
          sub = rawStream.listen(
            (event) {
              final heading = event.heading;
              if (heading == null || heading.isNaN) {
                if (!receivedValidEvent) {
                  emitNoSensor();
                }
                return;
              }
              receivedValidEvent = true;
              timeoutTimer?.cancel();
              if (!controller.isClosed) {
                controller.add(
                  CompassSensorReading.available(
                    headingDegrees: heading,
                    accuracyDegrees: event.accuracy,
                  ),
                );
              }
            },
            onError: (Object error) {
              timeoutTimer?.cancel();
              emitNoSensor();
            },
            onDone: () {
              timeoutTimer?.cancel();
              if (!receivedValidEvent) {
                emitNoSensor();
              }
            },
          );
        } on MissingPluginException {
          timeoutTimer?.cancel();
          emitNoSensor();
        } on PlatformException {
          timeoutTimer?.cancel();
          emitNoSensor();
        } catch (_) {
          timeoutTimer?.cancel();
          emitNoSensor();
        }
      },
      onCancel: () async {
        timeoutTimer?.cancel();
        await sub?.cancel();
      },
    );

    return controller.stream;
  }
}
