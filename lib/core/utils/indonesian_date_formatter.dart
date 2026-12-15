import 'package:hijri/hijri_calendar.dart';

/// Utilitas format tanggal Masehi & Hijriah dalam Bahasa Indonesia (pure Dart).
abstract final class IndonesianDateFormatter {
  static const List<String> _dayNames = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Ahad',
  ];

  static const List<String> _gregorianMonths = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static const List<String> _hijriMonths = [
    'Muharram',
    'Safar',
    'Rabiul Awal',
    'Rabiul Akhir',
    'Jumadil Awal',
    'Jumadil Akhir',
    'Rajab',
    "Sya'ban",
    'Ramadhan',
    'Syawal',
    "Dzulqa'dah",
    'Dzulhijjah',
  ];

  static String formatGregorian(DateTime date) {
    final dayName = _dayNames[date.weekday - 1];
    final monthName = _gregorianMonths[date.month - 1];
    return '$dayName, ${date.day} $monthName ${date.year}';
  }

  static String formatMonthYear(int year, int month) {
    return '${_gregorianMonths[month - 1]} $year';
  }

  /// Mengonversi tanggal Masehi ke Hijriah dengan koreksi opsional `-2..+2` hari.
  static String formatHijri(DateTime date, {int dayOffset = 0}) {
    final clamped = dayOffset.clamp(-2, 2);
    final adjusted = DateTime(date.year, date.month, date.day)
        .add(Duration(days: clamped));
    final hijri = HijriCalendar.fromDate(adjusted);
    final monthIdx = (hijri.hMonth - 1).clamp(0, _hijriMonths.length - 1);
    return '${hijri.hDay} ${_hijriMonths[monthIdx]} ${hijri.hYear} H';
  }
}
