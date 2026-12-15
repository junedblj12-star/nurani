import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nurani/app/l10n.dart';
import 'package:nurani/app/router.dart';
import 'package:nurani/app/theme.dart';
import 'package:nurani/core/location/location_service.dart';
import 'package:nurani/core/notifications/notification_models.dart';
import 'package:nurani/core/notifications/notification_providers.dart';
import 'package:nurani/core/utils/indonesian_date_formatter.dart';
import 'package:nurani/features/prayer/domain/prayer_calculator.dart';
import 'package:nurani/features/prayer/presentation/prayer_providers.dart';
import 'package:nurani/features/prayer/presentation/widgets/location_picker_sheet.dart';
import 'package:nurani/features/prayer/presentation/widgets/prayer_corrections_sheet.dart';
import 'package:nurani/features/prayer/presentation/widgets/prayer_labels.dart';
import 'package:nurani/features/prayer/presentation/widgets/prayer_notification_sheet.dart';
import 'package:permission_handler/permission_handler.dart';

/// Layar Jadwal Sholat (S-01, S-02, S-03, S-06): lokasi GPS/manual offline,
/// 8 waktu harian standar Kemenag RI, sorotan waktu berikutnya, tombol jadwal
/// bulanan, kiblat, dan koreksi manual.
class PrayerScreen extends ConsumerWidget {
  const PrayerScreen({super.key});

  Future<void> _refreshGps(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final result = await ref
        .read(activeLocationControllerProvider.notifier)
        .refreshFromGps();
    if (!context.mounted) return;

    switch (result.status) {
      case LocationFetchStatus.success:
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              l10n.locationUpdatedSnackbar(result.location?.name ?? ''),
            ),
          ),
        );
      case LocationFetchStatus.permissionDenied:
      case LocationFetchStatus.permissionPermanentlyDenied:
        messenger.showSnackBar(
          SnackBar(
            content: Text(l10n.locationDeniedMessage),
            action: SnackBarAction(
              label: l10n.chooseCityManualAction,
              onPressed: () => showLocationPickerSheet(context),
            ),
          ),
        );
      case LocationFetchStatus.serviceDisabled:
        messenger.showSnackBar(
          SnackBar(
            content: Text(l10n.locationDisabledMessage),
            action: SnackBarAction(
              label: l10n.chooseCityManualAction,
              onPressed: () => showLocationPickerSheet(context),
            ),
          ),
        );
      case LocationFetchStatus.error:
        messenger.showSnackBar(
          SnackBar(
            content: Text(l10n.locationErrorMessage),
            action: SnackBarAction(
              label: l10n.chooseCityManualAction,
              onPressed: () => showLocationPickerSheet(context),
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accent = context.nuraniAccent;

    final locState = ref.watch(activeLocationControllerProvider);
    final summary = ref.watch(todayPrayerSummaryProvider);
    final notifSettings =
        ref.watch(prayerNotificationSettingsControllerProvider);
    final notifPerms = ref.watch(notificationPermissionsControllerProvider);
    final loc = summary.location;
    final today = summary.todaySchedule;
    final next = summary.nextPrayer;

    final gregorianLabel =
        IndonesianDateFormatter.formatGregorian(summary.wallNow);
    final hijriLabel = IndonesianDateFormatter.formatHijri(
      summary.wallNow,
      dayOffset: summary.settings.hijriDayOffset,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.prayerTitle),
        actions: [
          IconButton(
            onPressed: () => showPrayerNotificationSheet(context),
            icon: const Icon(Icons.notifications_outlined),
            tooltip: l10n.prayerReminderTooltip,
          ),
          IconButton(
            onPressed: () => showPrayerCorrectionsSheet(context),
            icon: const Icon(Icons.tune),
            tooltip: l10n.manualCorrectionAction,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          if (!notifPerms.notificationsGranted)
            _InlineAlertBanner(
              title: l10n.notificationDeniedBannerTitle,
              message: l10n.notificationDeniedBannerMessage,
              actionLabel: l10n.openSystemSettingsAction,
              onAction: openAppSettings,
            ),
          if (notifSettings.hasAnyEnabled &&
              notifPerms.notificationsGranted &&
              !notifPerms.exactAlarmsGranted)
            _InlineAlertBanner(
              title: l10n.exactAlarmWarningTitle,
              message: l10n.exactAlarmWarningMessage,
              actionLabel: l10n.allowExactAlarmAction,
              onAction: () => ref
                  .read(notificationPermissionsControllerProvider.notifier)
                  .requestExactAlarms(),
            ),
          if (!locState.hasUserConfigured) ...[
            Card(
              margin: const EdgeInsets.only(bottom: 12),
              color: colorScheme.secondaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.locationRationaleTitle,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSecondaryContainer,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.locationRationaleMessage,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSecondaryContainer,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          onPressed: locState.isUpdating
                              ? null
                              : () => _refreshGps(context, ref),
                          icon: const Icon(Icons.my_location, size: 18),
                          label: Text(l10n.useGpsLocationAction),
                        ),
                        OutlinedButton(
                          onPressed: () => showLocationPickerSheet(context),
                          child: Text(l10n.chooseCityManualAction),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
          Card(
            margin: EdgeInsets.zero,
            color: colorScheme.primaryContainer.withValues(alpha: 0.6),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: accent.gold.withValues(alpha: 0.35)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 20,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${loc.name} · ${loc.tzLabel}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: accent.goldContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          child: Text(
                            loc.isFromGps
                                ? l10n.gpsBadgeLabel
                                : l10n.manualCityBadgeLabel,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: accent.onGoldContainer,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$gregorianLabel · $hijriLabel',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: locState.isUpdating
                            ? null
                            : () => _refreshGps(context, ref),
                        icon: locState.isUpdating
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.my_location, size: 18),
                        label: Text(l10n.updateLocationAction),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => showLocationPickerSheet(context),
                        icon: const Icon(Icons.location_city, size: 18),
                        label: Text(l10n.chooseCityManualAction),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(48, 48),
                  ),
                  onPressed: () => context.push(AppRoutes.monthlyPrayer),
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: Text(l10n.monthlyScheduleAction),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(48, 48),
                  ),
                  onPressed: () => context.push(AppRoutes.qibla),
                  icon: const Icon(Icons.explore_outlined),
                  label: Text(l10n.shortcutQibla),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < PrayerTimeSlot.values.length; i++) ...[
                  if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16),
                  _PrayerTimeRow(
                    slot: PrayerTimeSlot.values[i],
                    timeText: DailyPrayerSchedule.formatHHmm(
                      today.timeFor(PrayerTimeSlot.values[i]),
                    ),
                    tzLabel: loc.tzLabel,
                    isNext: !next.isTomorrow &&
                        next.slot == PrayerTimeSlot.values[i],
                    countdownText: (!next.isTomorrow &&
                            next.slot == PrayerTimeSlot.values[i])
                        ? formatPrayerCountdown(l10n, next.remaining)
                        : null,
                    notificationMode: PrayerTimeSlot.values[i].isObligatory
                        ? notifSettings.modeFor(PrayerTimeSlot.values[i])
                        : null,
                    onBellTap: PrayerTimeSlot.values[i].isObligatory
                        ? () => showPrayerNotificationSheet(
                              context,
                              focusSlot: PrayerTimeSlot.values[i],
                            )
                        : null,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            summary.settings.hasManualPrayerAdjustments
                ? '${l10n.kemenagStandardCaption} · ${l10n.manualAdjustmentActiveNote}'
                : l10n.kemenagStandardCaption,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _InlineAlertBanner extends StatelessWidget {
  const _InlineAlertBanner({
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                color: colorScheme.onErrorContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onErrorContainer,
              ),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton(
                onPressed: onAction,
                child: Text(actionLabel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrayerTimeRow extends StatelessWidget {
  const _PrayerTimeRow({
    required this.slot,
    required this.timeText,
    required this.tzLabel,
    required this.isNext,
    this.countdownText,
    this.notificationMode,
    this.onBellTap,
  });

  final PrayerTimeSlot slot;
  final String timeText;
  final String tzLabel;
  final bool isNext;
  final String? countdownText;
  final PrayerNotificationMode? notificationMode;
  final VoidCallback? onBellTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accent = context.nuraniAccent;
    final slotName = prayerSlotLabel(l10n, slot);

    return Container(
      color: isNext ? colorScheme.primaryContainer.withValues(alpha: 0.7) : null,
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      slotName,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: isNext ? FontWeight.w700 : FontWeight.w500,
                        color: slot.isObligatory
                            ? colorScheme.onSurface
                            : colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (isNext) ...[
                      const SizedBox(width: 8),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: accent.goldContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          child: Text(
                            l10n.nextPrayerBadge,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: accent.onGoldContainer,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (countdownText != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    countdownText!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Text(
            '$timeText $tzLabel',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: isNext ? FontWeight.w700 : FontWeight.w600,
              color: isNext ? colorScheme.primary : colorScheme.onSurface,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (notificationMode != null && onBellTap != null)
            IconButton(
              tooltip: l10n.bellIconTooltip(slotName),
              onPressed: onBellTap,
              icon: Icon(
                notificationModeIcon(notificationMode!),
                color: notificationMode!.isEnabled
                    ? colorScheme.primary
                    : colorScheme.onSurfaceVariant,
              ),
            )
          else
            const SizedBox(width: 12),
        ],
      ),
    );
  }
}
