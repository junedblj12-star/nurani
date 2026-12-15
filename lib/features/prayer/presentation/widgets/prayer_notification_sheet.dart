import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nurani/app/l10n.dart';
import 'package:nurani/core/notifications/notification_models.dart';
import 'package:nurani/core/notifications/notification_providers.dart';
import 'package:nurani/features/prayer/domain/prayer_calculator.dart';
import 'package:nurani/features/prayer/presentation/widgets/prayer_labels.dart';
import 'package:permission_handler/permission_handler.dart';

IconData notificationModeIcon(PrayerNotificationMode mode) => switch (mode) {
      PrayerNotificationMode.off => Icons.notifications_off_outlined,
      PrayerNotificationMode.silent => Icons.notifications_none,
      PrayerNotificationMode.defaultSound => Icons.notifications_active_outlined,
      PrayerNotificationMode.adzan => Icons.volume_up_outlined,
    };

String notificationModeLabel(
  AppLocalizations l10n,
  PrayerNotificationMode mode,
) =>
    switch (mode) {
      PrayerNotificationMode.off => l10n.notificationModeOff,
      PrayerNotificationMode.silent => l10n.notificationModeSilent,
      PrayerNotificationMode.defaultSound => l10n.notificationModeDefault,
      PrayerNotificationMode.adzan => l10n.notificationModeAdzan,
    };

/// Lembar pengaturan S-04: mode per waktu sholat, pengingat 0/5/10/15 menit,
/// tombol Tes notifikasi 10 detik, dan panduan optimasi baterai.
Future<void> showPrayerNotificationSheet(
  BuildContext context, {
  PrayerTimeSlot? focusSlot,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => _PrayerNotificationSheet(focusSlot: focusSlot),
  );
}

class _PrayerNotificationSheet extends ConsumerWidget {
  const _PrayerNotificationSheet({this.focusSlot});

  final PrayerTimeSlot? focusSlot;

  Future<bool> _ensureNotificationPermission(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final perms =
        await ref.read(notificationPermissionsControllerProvider.notifier).refresh();
    if (perms.notificationsGranted) return true;
    if (!context.mounted) return false;

    final l10n = context.l10n;
    final proceed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.notificationPermissionRationaleTitle),
        content: Text(l10n.notificationPermissionRationaleMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.allowNotificationAction),
          ),
        ],
      ),
    );

    if (proceed != true) return false;
    final updated = await ref
        .read(notificationPermissionsControllerProvider.notifier)
        .requestNotifications();
    return updated.notificationsGranted;
  }

  Future<void> _onModeSelected(
    BuildContext context,
    WidgetRef ref,
    PrayerTimeSlot slot,
    PrayerNotificationMode mode,
  ) async {
    if (mode.isEnabled) {
      await _ensureNotificationPermission(context, ref);
    }
    await ref
        .read(prayerNotificationSettingsControllerProvider.notifier)
        .setSlotMode(slot, mode);
  }

  Future<void> _sendTestNotification(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    await _ensureNotificationPermission(context, ref);
    await ref
        .read(prayerNotificationSettingsControllerProvider.notifier)
        .sendTestNotification10Seconds();
    if (!context.mounted) return;
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.testNotificationScheduledSnackbar)),
    );
  }

  void _showBatteryGuideDialog(BuildContext context) {
    final l10n = context.l10n;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.batteryOptimizationGuideTitle),
        content: Text(l10n.batteryOptimizationGuideBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.closeAction),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              openAppSettings();
            },
            child: Text(l10n.openSystemSettingsAction),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final settings = ref.watch(prayerNotificationSettingsControllerProvider);
    final perms = ref.watch(notificationPermissionsControllerProvider);
    final controller =
        ref.read(prayerNotificationSettingsControllerProvider.notifier);

    return SafeArea(
      child: FractionallySizedBox(
        heightFactor: 0.88,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.prayerReminderSettingsTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              if (!perms.notificationsGranted)
                _PermissionWarningBox(
                  title: l10n.notificationDeniedBannerTitle,
                  message: l10n.notificationDeniedBannerMessage,
                  actionLabel: l10n.openSystemSettingsAction,
                  onAction: openAppSettings,
                ),
              if (settings.hasAnyEnabled &&
                  perms.notificationsGranted &&
                  !perms.exactAlarmsGranted)
                _PermissionWarningBox(
                  title: l10n.exactAlarmWarningTitle,
                  message: l10n.exactAlarmWarningMessage,
                  actionLabel: l10n.allowExactAlarmAction,
                  onAction: () => ref
                      .read(notificationPermissionsControllerProvider.notifier)
                      .requestExactAlarms(),
                ),
              Text(
                l10n.leadTimeSectionLabel,
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final minutes in kSupportedLeadMinutes)
                    ChoiceChip(
                      label: Text(
                        minutes == 0
                            ? l10n.leadTimeOnTime
                            : l10n.leadTimeMinutesBefore(minutes),
                      ),
                      selected: settings.leadMinutes == minutes,
                      onSelected: (_) => controller.setLeadMinutes(minutes),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              for (final slot in PrayerNotificationSettings.obligatorySlots) ...[
                _SlotNotificationCard(
                  slot: slot,
                  selectedMode: settings.modeFor(slot),
                  isFocused: focusSlot == slot,
                  onSelectMode: (mode) =>
                      _onModeSelected(context, ref, slot, mode),
                ),
                const SizedBox(height: 10),
              ],
              Text(
                l10n.notificationModeAdzanSubuhNote,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              if (!PrayerNotificationChannels.hasBundledAdzanRawAudio) ...[
                const SizedBox(height: 4),
                Text(
                  l10n.adzanAudioNotBundledNote,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size(48, 48),
                ),
                onPressed: () => _sendTestNotification(context, ref),
                icon: const Icon(Icons.notifications_active_outlined),
                label: Text(l10n.testNotificationAction),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(48, 48),
                ),
                onPressed: () => _showBatteryGuideDialog(context),
                icon: const Icon(Icons.battery_alert_outlined),
                label: Text(l10n.batteryOptimizationGuideAction),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SlotNotificationCard extends StatelessWidget {
  const _SlotNotificationCard({
    required this.slot,
    required this.selectedMode,
    required this.isFocused,
    required this.onSelectMode,
  });

  final PrayerTimeSlot slot;
  final PrayerNotificationMode selectedMode;
  final bool isFocused;
  final ValueChanged<PrayerNotificationMode> onSelectMode;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      color: isFocused
          ? colorScheme.primaryContainer.withValues(alpha: 0.45)
          : null,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  notificationModeIcon(selectedMode),
                  size: 20,
                  color: selectedMode.isEnabled
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Text(
                  prayerSlotLabel(l10n, slot),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final mode in PrayerNotificationMode.values)
                  ChoiceChip(
                    label: Text(notificationModeLabel(l10n, mode)),
                    selected: selectedMode == mode,
                    onSelected: (_) => onSelectMode(mode),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PermissionWarningBox extends StatelessWidget {
  const _PermissionWarningBox({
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

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(14),
      ),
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
    );
  }
}
