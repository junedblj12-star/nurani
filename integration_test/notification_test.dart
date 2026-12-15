import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nurani/app/app.dart';
import 'package:nurani/core/db/database_providers.dart';
import 'package:nurani/core/db/quran_database.dart';
import 'package:nurani/core/db/user_database.dart';
import 'package:nurani/core/notifications/notification_models.dart';
import 'package:nurani/core/notifications/notification_providers.dart';
import 'package:nurani/core/notifications/prayer_notification_service.dart';
import 'package:nurani/features/settings/presentation/preferences_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _RecordingNotificationBackend implements PrayerNotificationBackend {
  final List<ScheduledPrayerNotification> scheduled = [];

  @override
  Future<void> initialize() async {}

  @override
  Future<NotificationPermissionSnapshot> checkPermissions() async {
    return const NotificationPermissionSnapshot(
      notificationsGranted: true,
      exactAlarmsGranted: true,
    );
  }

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
  }) async {
    scheduled.add(notification);
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('S-04 integration: tombol Tes notifikasi menjadwalkan pengingat 10 detik',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final quranDb = QuranDatabase.openFile(File('assets/data/quran.db'));
    final userDb = UserDatabase(NativeDatabase.memory());
    final backend = _RecordingNotificationBackend();
    addTearDown(() async {
      await quranDb.close();
      await userDb.close();
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          quranDatabaseProvider.overrideWith((ref) async => quranDb),
          userDatabaseProvider.overrideWith((ref) async => userDb),
          sharedPreferencesProvider.overrideWithValue(prefs),
          prayerNotificationBackendProvider.overrideWithValue(backend),
        ],
        child: const NuraniApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sholat'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Atur pengingat sholat'));
    await tester.pumpAndSettle();

    final testButton = find.text('Tes notifikasi (10 detik)');
    await tester.ensureVisible(testButton);
    await tester.pumpAndSettle();
    await tester.tap(testButton);
    await tester.pumpAndSettle();

    final testScheduled =
        backend.scheduled.where((n) => n.id == kTestNotificationId).toList();
    expect(testScheduled.length, equals(1));
    expect(testScheduled.first.isTest, isTrue);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  });
}
