import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nurani/app/l10n.dart';
import 'package:nurani/app/theme.dart';
import 'package:nurani/features/prayer/presentation/prayer_providers.dart';
import 'package:nurani/features/prayer/presentation/widgets/location_picker_sheet.dart';
import 'package:nurani/features/qibla/data/compass_source.dart';
import 'package:nurani/features/qibla/domain/qibla_calculator.dart';
import 'package:nurani/features/qibla/presentation/qibla_providers.dart';
import 'package:nurani/features/qibla/presentation/widgets/qibla_compass_dial.dart';

/// Layar Arah Kiblat (S-05): kompas besar dengan penunjuk Utara & Kiblat,
/// sudut derajat dari Utara sejati offline (adhan), indikator akurasi +
/// petunjuk kalibrasi angka 8, serta fallback elegan tanpa crash pada HP
/// tanpa sensor magnetometer.
class QiblaScreen extends ConsumerWidget {
  const QiblaScreen({super.key});

  String _cardinalLabel(AppLocalizations l10n, CardinalDirection dir) {
    return switch (dir) {
      CardinalDirection.north => l10n.cardinalNorth,
      CardinalDirection.northEast => l10n.cardinalNorthEast,
      CardinalDirection.east => l10n.cardinalEast,
      CardinalDirection.southEast => l10n.cardinalSouthEast,
      CardinalDirection.south => l10n.cardinalSouth,
      CardinalDirection.southWest => l10n.cardinalSouthWest,
      CardinalDirection.west => l10n.cardinalWest,
      CardinalDirection.northWest => l10n.cardinalNorthWest,
    };
  }

  String _accuracyLabel(AppLocalizations l10n, CompassAccuracyLevel level) {
    return switch (level) {
      CompassAccuracyLevel.high => l10n.qiblaAccuracyHigh,
      CompassAccuracyLevel.medium => l10n.qiblaAccuracyMedium,
      CompassAccuracyLevel.low => l10n.qiblaAccuracyLow,
      CompassAccuracyLevel.unknown => l10n.qiblaAccuracyUnknown,
    };
  }

  String _formatDistanceKm(double km) {
    final rounded = km.round().toString();
    final buf = StringBuffer();
    for (var i = 0; i < rounded.length; i++) {
      final remaining = rounded.length - i;
      if (i > 0 && remaining % 3 == 0) {
        buf.write('.');
      }
      buf.write(rounded[i]);
    }
    return buf.toString();
  }

  void _showCalibrationDialog(BuildContext context) {
    final l10n = context.l10n;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.qiblaCalibrationTitle),
        content: Text(l10n.qiblaCalibrationHint),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.closeAction),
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
    final accent = context.nuraniAccent;

    final loc = ref.watch(activeLocationControllerProvider).location;
    final qibla = ref.watch(qiblaReadingProvider);
    final sensorAsync = ref.watch(compassSensorStreamProvider);
    final sensor =
        sensorAsync.asData?.value ?? const CompassSensorReading.waiting();

    final bearingText = qibla.bearingDegrees.toStringAsFixed(1);
    final cardinalText = _cardinalLabel(l10n, qibla.cardinalDirection);

    final isLive = sensor.status == CompassSensorStatus.available &&
        sensor.headingDegrees != null;
    final isNoSensor = sensor.status == CompassSensorStatus.noSensor ||
        sensorAsync.hasError;

    final heading = sensor.headingDegrees ?? 0.0;
    final delta = isLive
        ? QiblaCalculator.relativeDeltaDegrees(
            qiblaBearing: qibla.bearingDegrees,
            deviceHeading: heading,
          )
        : 0.0;
    final aligned = isLive &&
        QiblaCalculator.isAligned(
          qiblaBearing: qibla.bearingDegrees,
          deviceHeading: heading,
        );

    final String guidanceText;
    if (isLive) {
      if (aligned) {
        guidanceText = l10n.qiblaAlignedLabel;
      } else if (delta > 0) {
        guidanceText = l10n.qiblaTurnRightLabel(delta.abs().round());
      } else {
        guidanceText = l10n.qiblaTurnLeftLabel(delta.abs().round());
      }
    } else if (isNoSensor) {
      guidanceText = l10n.qiblaNoSensorTitle;
    } else {
      guidanceText = l10n.qiblaWaitingSensorLabel;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.qiblaTitle),
        actions: [
          IconButton(
            onPressed: () => showLocationPickerSheet(context),
            icon: const Icon(Icons.location_on_outlined),
            tooltip: l10n.qiblaChangeLocationTooltip,
          ),
          IconButton(
            onPressed: () => _showCalibrationDialog(context),
            icon: const Icon(Icons.help_outline),
            tooltip: l10n.qiblaCalibrationTooltip,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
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
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 18,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${loc.name} · ${loc.tzLabel}',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.qiblaBearingLabel(bearingText),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.primary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    alignment: WrapAlignment.center,
                    children: [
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
                            cardinalText,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: accent.onGoldContainer,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      Text(
                        l10n.qiblaDistanceLabel(
                          _formatDistanceKm(qibla.distanceToKaabaKm),
                        ),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Semantics(
              image: true,
              label: l10n.semanticQiblaCompass(bearingText, cardinalText),
              child: QiblaCompassDial(
                qiblaBearingDegrees: qibla.bearingDegrees,
                headingDegrees: heading,
                isLiveSensor: isLive,
                isAligned: aligned,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Semantics(
              liveRegion: true,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: aligned
                      ? colorScheme.primary
                      : (isNoSensor
                          ? colorScheme.errorContainer
                          : colorScheme.secondaryContainer),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Text(
                    guidanceText,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: aligned
                          ? colorScheme.onPrimary
                          : (isNoSensor
                              ? colorScheme.onErrorContainer
                              : colorScheme.onSecondaryContainer),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (isNoSensor)
            Card(
              margin: EdgeInsets.zero,
              color: colorScheme.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.sensors_off_outlined,
                          color: colorScheme.onErrorContainer,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.qiblaNoSensorTitle,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: colorScheme.onErrorContainer,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.qiblaNoSensorMessage(bearingText, cardinalText),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onErrorContainer,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          sensor.accuracyLevel == CompassAccuracyLevel.high
                              ? Icons.verified_outlined
                              : Icons.warning_amber_rounded,
                          size: 20,
                          color: sensor.accuracyLevel == CompassAccuracyLevel.high
                              ? colorScheme.primary
                              : accent.gold,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _accuracyLabel(l10n, sensor.accuracyLevel),
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.qiblaCalibrationHint,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
