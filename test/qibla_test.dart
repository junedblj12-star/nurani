import 'dart:async';
import 'dart:io';

import 'package:adhan/adhan.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nurani/app/app.dart';
import 'package:nurani/core/db/database_providers.dart';
import 'package:nurani/core/db/quran_database.dart';
import 'package:nurani/core/db/user_database.dart';
import 'package:nurani/core/location/city_repository.dart';
import 'package:nurani/core/notifications/notification_models.dart';
import 'package:nurani/core/notifications/notification_providers.dart';
import 'package:nurani/core/notifications/prayer_notification_service.dart';
import 'package:nurani/features/prayer/presentation/prayer_providers.dart';
import 'package:nurani/features/qibla/data/compass_source.dart';
import 'package:nurani/features/qibla/domain/qibla_calculator.dart';
import 'package:nurani/features/qibla/presentation/qibla_providers.dart';
import 'package:nurani/features/qibla/presentation/widgets/qibla_compass_dial.dart';
import 'package:nurani/features/settings/presentation/preferences_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _StreamCompassSource implements CompassSource {
  _StreamCompassSource(this._stream);
  final Stream<CompassSensorReading> _stream;

  @override
  Stream<CompassSensorReading> watchHeading() => _stream;
}

class _FixedClock extends PrayerClock {
  _FixedClock(this._utc);
  final DateTime _utc;
  @override
  DateTime build() => _utc;
}

class _MemoryBundle extends CachingAssetBundle {
  _MemoryBundle(this._bytes);
  final Uint8List _bytes;
  @override
  Future<ByteData> load(String key) async => ByteData.sublistView(_bytes);
}

class _FakeNotifBackend implements PrayerNotificationBackend {
  @override
  Future<void> initialize() async {}
  @override
  Future<NotificationPermissionSnapshot> checkPermissions() async =>
      NotificationPermissionSnapshot.unknown;
  @override
  Future<bool> requestNotificationsPermission() async => true;
  @override
  Future<bool> requestExactAlarmsPermission() async => true;
  @override
  Future<void> cancelNotification(int id) async {}
  @override
  Future<void> scheduleNotification(
    ScheduledPrayerNotification notification, {
    required bool useExactAlarm,
  }) async {}
}

void main() {
  final citiesBytes = File('assets/data/cities.json').readAsBytesSync();

  group('M6 Domain — Sudut kiblat Jakarta & Jayapura cocok dengan adhan', () {
    test('sudut kiblat Jakarta dan Jayapura identik dengan Qibla di adhan', () {
      // Jakarta (-6.2088, 106.8456)
      final adhanJakarta = Qibla(Coordinates(-6.2088, 106.8456)).direction;
      final calcJakarta = QiblaCalculator.calculate(
        latitude: -6.2088,
        longitude: 106.8456,
      );
      expect(calcJakarta.bearingDegrees, closeTo(adhanJakarta, 0.001));
      expect(calcJakarta.bearingDegrees, inInclusiveRange(294.0, 296.0));
      expect(calcJakarta.cardinalDirection, equals(CardinalDirection.northWest));
      expect(calcJakarta.distanceToKaabaKm, inInclusiveRange(7800, 8050));

      // Jayapura (-2.5916, 140.6690)
      final adhanJayapura = Qibla(Coordinates(-2.5916, 140.6690)).direction;
      final calcJayapura = QiblaCalculator.calculate(
        latitude: -2.5916,
        longitude: 140.6690,
      );
      expect(calcJayapura.bearingDegrees, closeTo(adhanJayapura, 0.001));
      expect(calcJayapura.bearingDegrees, inInclusiveRange(290.5, 293.0));
      expect(calcJayapura.cardinalDirection, equals(CardinalDirection.west));
      expect(calcJayapura.distanceToKaabaKm, inInclusiveRange(11200, 11700));
    });

    test('selisih sudut terpendek, toleransi sejajar ±3°, dan klasifikasi akurasi',
        () {
      expect(
        QiblaCalculator.relativeDeltaDegrees(
          qiblaBearing: 295.0,
          deviceHeading: 280.0,
        ),
        closeTo(15.0, 0.001),
      );
      expect(
        QiblaCalculator.relativeDeltaDegrees(
          qiblaBearing: 10.0,
          deviceHeading: 350.0,
        ),
        closeTo(20.0, 0.001),
      );
      expect(
        QiblaCalculator.relativeDeltaDegrees(
          qiblaBearing: 350.0,
          deviceHeading: 10.0,
        ),
        closeTo(-20.0, 0.001),
      );

      expect(
        QiblaCalculator.isAligned(qiblaBearing: 295.1, deviceHeading: 293.0),
        isTrue,
      );
      expect(
        QiblaCalculator.isAligned(qiblaBearing: 295.1, deviceHeading: 285.0),
        isFalse,
      );

      expect(QiblaCalculator.classifyAccuracy(10), equals(CompassAccuracyLevel.high));
      expect(
        QiblaCalculator.classifyAccuracy(25),
        equals(CompassAccuracyLevel.medium),
      );
      expect(QiblaCalculator.classifyAccuracy(45), equals(CompassAccuracyLevel.low));
      expect(
        QiblaCalculator.classifyAccuracy(null),
        equals(CompassAccuracyLevel.unknown),
      );
    });
  });

  group('M6 Widget — Kompas live, akurasi/kalibrasi, & fallback HP tanpa magnetometer',
      () {
    late QuranDatabase quranDb;
    late UserDatabase userDb;
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({'location_prompt_seen': true});
      prefs = await SharedPreferences.getInstance();
      quranDb = QuranDatabase.openFile(File('assets/data/quran.db'));
      userDb = UserDatabase(NativeDatabase.memory());
    });

    tearDown(() async {
      await quranDb.close();
      await userDb.close();
    });

    Widget buildApp(CompassSource compassSource) {
      return ProviderScope(
        overrides: [
          quranDatabaseProvider.overrideWith((ref) async => quranDb),
          userDatabaseProvider.overrideWith((ref) async => userDb),
          sharedPreferencesProvider.overrideWithValue(prefs),
          cityRepositoryProvider.overrideWithValue(
            CityRepository(assetBundle: _MemoryBundle(citiesBytes)),
          ),
          prayerClockProvider.overrideWith(
            () => _FixedClock(DateTime.utc(2026, 12, 14, 9, 0)),
          ),
          prayerNotificationBackendProvider.overrideWithValue(
            _FakeNotifBackend(),
          ),
          compassSourceProvider.overrideWithValue(compassSource),
        ],
        child: const NuraniApp(),
      );
    }

    Future<void> disposeTree(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    }

    testWidgets(
      'S-05 mode kompas live menampilkan sudut derajat, arah putar, status sejajar, akurasi, dan petunjuk kalibrasi angka 8',
      (tester) async {
        final controller = StreamController<CompassSensorReading>();
        addTearDown(controller.close);

        await tester.pumpWidget(buildApp(_StreamCompassSource(controller.stream)));
        await tester.pumpAndSettle();

        // Buka Kiblat dari pintasan Beranda
        await tester.tap(find.text('Kiblat'));
        await tester.pumpAndSettle();

        expect(find.byType(QiblaCompassDial), findsOneWidget);
        expect(
          find.textContaining(
            '${Qibla(Coordinates(-6.2088, 106.8456)).direction.toStringAsFixed(1)}° dari Utara sejati',
          ),
          findsOneWidget,
        );
        expect(find.text('Barat Laut'), findsOneWidget);

        // Kirim bacaan kompas (heading 280°, akurasi rendah 45°) -> putar ke kanan + saran kalibrasi
        controller.add(
          CompassSensorReading.available(
            headingDegrees: 280.0,
            accuracyDegrees: 45.0,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Putar 15° ke kanan'), findsOneWidget);
        expect(
          find.text('Akurasi sensor rendah — kalibrasi disarankan'),
          findsOneWidget,
        );
        expect(find.textContaining('angka 8'), findsOneWidget);

        // Arahkan tepat ke Kiblat (295.1°, akurasi tinggi 10°)
        controller.add(
          CompassSensorReading.available(
            headingDegrees: 295.1,
            accuracyDegrees: 10.0,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Menghadap arah Kiblat'), findsOneWidget);
        expect(find.text('Akurasi sensor tinggi'), findsOneWidget);

        await disposeTree(tester);
      },
    );

    testWidgets(
      'S-05 HP tanpa sensor magnetometer menampilkan sudut derajat & penjelasan tanpa crash',
      (tester) async {
        final noSensorSource = _StreamCompassSource(
          Stream.value(const CompassSensorReading.noSensor()),
        );

        await tester.pumpWidget(buildApp(noSensorSource));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Kiblat'));
        await tester.pumpAndSettle();

        expect(find.byType(QiblaCompassDial), findsOneWidget);
        expect(
          find.textContaining(
            '${Qibla(Coordinates(-6.2088, 106.8456)).direction.toStringAsFixed(1)}° dari Utara sejati',
          ),
          findsOneWidget,
        );
        expect(find.text('Sensor kompas tidak tersedia'), findsWidgets);
        expect(
          find.textContaining('tidak memiliki sensor magnetometer'),
          findsOneWidget,
        );

        await disposeTree(tester);
      },
    );
  });
}
