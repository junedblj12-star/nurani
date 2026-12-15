import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nurani/app/l10n.dart';
import 'package:nurani/core/utils/indonesian_date_formatter.dart';
import 'package:nurani/features/prayer/domain/prayer_calculator.dart';
import 'package:nurani/features/prayer/presentation/prayer_providers.dart';

/// Layar Jadwal Sholat Bulanan (S-03): tabel tanggal × waktu sholat,
/// geser bulan sebelumnya/berikutnya, dan sorotan tanggal hari ini.
class MonthlyPrayerScreen extends ConsumerStatefulWidget {
  const MonthlyPrayerScreen({super.key});

  @override
  ConsumerState<MonthlyPrayerScreen> createState() =>
      _MonthlyPrayerScreenState();
}

class _MonthlyPrayerScreenState extends ConsumerState<MonthlyPrayerScreen> {
  late int _year;
  late int _month;

  @override
  void initState() {
    super.initState();
    final summary = ref.read(todayPrayerSummaryProvider);
    _year = summary.wallNow.year;
    _month = summary.wallNow.month;
  }

  void _shiftMonth(int delta) {
    final target = DateTime.utc(_year, _month + delta, 1);
    setState(() {
      _year = target.year;
      _month = target.month;
    });
  }

  void _goToToday() {
    final summary = ref.read(todayPrayerSummaryProvider);
    setState(() {
      _year = summary.wallNow.year;
      _month = summary.wallNow.month;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final summary = ref.watch(todayPrayerSummaryProvider);
    final loc = summary.location;
    final todayWall = summary.wallNow;

    final days = KemenagPrayerCalculator.calculateMonth(
      latitude: loc.latitude,
      longitude: loc.longitude,
      year: _year,
      month: _month,
      utcOffsetHours: loc.utcOffsetHours,
      settings: summary.settings,
    );

    final isCurrentMonth =
        _year == todayWall.year && _month == todayWall.month;

    const tabularStyle = TextStyle(
      fontFeatures: [FontFeature.tabularFigures()],
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.monthlyScheduleTitle),
        actions: [
          if (!isCurrentMonth)
            TextButton(
              onPressed: _goToToday,
              child: Text(l10n.todayAction),
            ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Row(
              children: [
                IconButton(
                  tooltip: l10n.previousMonthTooltip,
                  onPressed: () => _shiftMonth(-1),
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        IndonesianDateFormatter.formatMonthYear(_year, _month),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${loc.name} · ${loc.tzLabel}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: l10n.nextMonthTooltip,
                  onPressed: () => _shiftMonth(1),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: SingleChildScrollView(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: DataTable(
                  columnSpacing: 18,
                  horizontalMargin: 12,
                  headingRowHeight: 44,
                  dataRowMinHeight: 44,
                  dataRowMaxHeight: 48,
                  columns: [
                    DataColumn(label: Text(l10n.dateColumnLabel)),
                    DataColumn(label: Text(l10n.prayerImsak)),
                    DataColumn(label: Text(l10n.prayerSubuh)),
                    DataColumn(label: Text(l10n.prayerTerbit)),
                    DataColumn(label: Text(l10n.prayerDhuha)),
                    DataColumn(label: Text(l10n.prayerDzuhur)),
                    DataColumn(label: Text(l10n.prayerAshar)),
                    DataColumn(label: Text(l10n.prayerMaghrib)),
                    DataColumn(label: Text(l10n.prayerIsya)),
                  ],
                  rows: [
                    for (final day in days)
                      DataRow(
                        color: WidgetStatePropertyAll(
                          isCurrentMonth && day.day == todayWall.day
                              ? colorScheme.primaryContainer
                              : null,
                        ),
                        cells: [
                          DataCell(
                            Text(
                              '${day.day}',
                              style: tabularStyle.copyWith(
                                fontWeight:
                                    isCurrentMonth && day.day == todayWall.day
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              DailyPrayerSchedule.formatHHmm(day.imsak),
                              style: tabularStyle,
                            ),
                          ),
                          DataCell(
                            Text(
                              DailyPrayerSchedule.formatHHmm(day.subuh),
                              style: tabularStyle,
                            ),
                          ),
                          DataCell(
                            Text(
                              DailyPrayerSchedule.formatHHmm(day.terbit),
                              style: tabularStyle,
                            ),
                          ),
                          DataCell(
                            Text(
                              DailyPrayerSchedule.formatHHmm(day.dhuha),
                              style: tabularStyle,
                            ),
                          ),
                          DataCell(
                            Text(
                              DailyPrayerSchedule.formatHHmm(day.dzuhur),
                              style: tabularStyle,
                            ),
                          ),
                          DataCell(
                            Text(
                              DailyPrayerSchedule.formatHHmm(day.ashar),
                              style: tabularStyle,
                            ),
                          ),
                          DataCell(
                            Text(
                              DailyPrayerSchedule.formatHHmm(day.maghrib),
                              style: tabularStyle,
                            ),
                          ),
                          DataCell(
                            Text(
                              DailyPrayerSchedule.formatHHmm(day.isya),
                              style: tabularStyle,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
