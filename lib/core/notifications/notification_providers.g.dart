// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(prayerNotificationBackend)
final prayerNotificationBackendProvider = PrayerNotificationBackendProvider._();

final class PrayerNotificationBackendProvider
    extends
        $FunctionalProvider<
          PrayerNotificationBackend,
          PrayerNotificationBackend,
          PrayerNotificationBackend
        >
    with $Provider<PrayerNotificationBackend> {
  PrayerNotificationBackendProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'prayerNotificationBackendProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$prayerNotificationBackendHash();

  @$internal
  @override
  $ProviderElement<PrayerNotificationBackend> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PrayerNotificationBackend create(Ref ref) {
    return prayerNotificationBackend(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PrayerNotificationBackend value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PrayerNotificationBackend>(value),
    );
  }
}

String _$prayerNotificationBackendHash() =>
    r'39f835b501cf977d6911f42e685293e285dff33e';

@ProviderFor(prayerNotificationService)
final prayerNotificationServiceProvider = PrayerNotificationServiceProvider._();

final class PrayerNotificationServiceProvider
    extends
        $FunctionalProvider<
          PrayerNotificationService,
          PrayerNotificationService,
          PrayerNotificationService
        >
    with $Provider<PrayerNotificationService> {
  PrayerNotificationServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'prayerNotificationServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$prayerNotificationServiceHash();

  @$internal
  @override
  $ProviderElement<PrayerNotificationService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PrayerNotificationService create(Ref ref) {
    return prayerNotificationService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PrayerNotificationService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PrayerNotificationService>(value),
    );
  }
}

String _$prayerNotificationServiceHash() =>
    r'67a1399e8b8f2ec704b3fa3d78422b85776a737d';

@ProviderFor(NotificationPermissionsController)
final notificationPermissionsControllerProvider =
    NotificationPermissionsControllerProvider._();

final class NotificationPermissionsControllerProvider
    extends
        $NotifierProvider<
          NotificationPermissionsController,
          NotificationPermissionSnapshot
        > {
  NotificationPermissionsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationPermissionsControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() =>
      _$notificationPermissionsControllerHash();

  @$internal
  @override
  NotificationPermissionsController create() =>
      NotificationPermissionsController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NotificationPermissionSnapshot value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NotificationPermissionSnapshot>(
        value,
      ),
    );
  }
}

String _$notificationPermissionsControllerHash() =>
    r'008e75c377c3421356c783d290a40a3ec676deab';

abstract class _$NotificationPermissionsController
    extends $Notifier<NotificationPermissionSnapshot> {
  NotificationPermissionSnapshot build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              NotificationPermissionSnapshot,
              NotificationPermissionSnapshot
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                NotificationPermissionSnapshot,
                NotificationPermissionSnapshot
              >,
              NotificationPermissionSnapshot,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(PrayerNotificationSettingsController)
final prayerNotificationSettingsControllerProvider =
    PrayerNotificationSettingsControllerProvider._();

final class PrayerNotificationSettingsControllerProvider
    extends
        $NotifierProvider<
          PrayerNotificationSettingsController,
          PrayerNotificationSettings
        > {
  PrayerNotificationSettingsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'prayerNotificationSettingsControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() =>
      _$prayerNotificationSettingsControllerHash();

  @$internal
  @override
  PrayerNotificationSettingsController create() =>
      PrayerNotificationSettingsController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PrayerNotificationSettings value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PrayerNotificationSettings>(value),
    );
  }
}

String _$prayerNotificationSettingsControllerHash() =>
    r'5e2a16877d06082e010361423901f960030c0fab';

abstract class _$PrayerNotificationSettingsController
    extends $Notifier<PrayerNotificationSettings> {
  PrayerNotificationSettings build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<PrayerNotificationSettings, PrayerNotificationSettings>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                PrayerNotificationSettings,
                PrayerNotificationSettings
              >,
              PrayerNotificationSettings,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Pemantau perubahan lokasi, pengaturan sholat, dan zona waktu perangkat
/// untuk menjadwalkan ulang notifikasi 7 hari ke depan secara otomatis (S-04).

@ProviderFor(PrayerNotificationCoordinator)
final prayerNotificationCoordinatorProvider =
    PrayerNotificationCoordinatorProvider._();

/// Pemantau perubahan lokasi, pengaturan sholat, dan zona waktu perangkat
/// untuk menjadwalkan ulang notifikasi 7 hari ke depan secara otomatis (S-04).
final class PrayerNotificationCoordinatorProvider
    extends $NotifierProvider<PrayerNotificationCoordinator, void> {
  /// Pemantau perubahan lokasi, pengaturan sholat, dan zona waktu perangkat
  /// untuk menjadwalkan ulang notifikasi 7 hari ke depan secara otomatis (S-04).
  PrayerNotificationCoordinatorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'prayerNotificationCoordinatorProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$prayerNotificationCoordinatorHash();

  @$internal
  @override
  PrayerNotificationCoordinator create() => PrayerNotificationCoordinator();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$prayerNotificationCoordinatorHash() =>
    r'b129c828949f5616e8992989c481328ad26c047f';

/// Pemantau perubahan lokasi, pengaturan sholat, dan zona waktu perangkat
/// untuk menjadwalkan ulang notifikasi 7 hari ke depan secara otomatis (S-04).

abstract class _$PrayerNotificationCoordinator extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
