import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('id')];

  /// Nama aplikasi utama.
  ///
  /// In id, this message translates to:
  /// **'Nurani'**
  String get appTitle;

  /// Subjudul singkat pada animasi pembuka aplikasi.
  ///
  /// In id, this message translates to:
  /// **'Al-Quran · Sholat · Tahlil · Doa'**
  String get launchTagline;

  /// Label tab navigasi bawah untuk Beranda.
  ///
  /// In id, this message translates to:
  /// **'Beranda'**
  String get navHome;

  /// Label tab navigasi bawah untuk Al-Quran.
  ///
  /// In id, this message translates to:
  /// **'Quran'**
  String get navQuran;

  /// Label tab navigasi bawah untuk Jadwal Sholat.
  ///
  /// In id, this message translates to:
  /// **'Sholat'**
  String get navPrayer;

  /// Label tab navigasi bawah untuk Tahlil.
  ///
  /// In id, this message translates to:
  /// **'Tahlil'**
  String get navTahlil;

  /// Label tab navigasi bawah untuk Doa.
  ///
  /// In id, this message translates to:
  /// **'Doa'**
  String get navDoa;

  /// No description provided for @homeTitle.
  ///
  /// In id, this message translates to:
  /// **'Beranda'**
  String get homeTitle;

  /// No description provided for @quranTitle.
  ///
  /// In id, this message translates to:
  /// **'Al-Quran'**
  String get quranTitle;

  /// No description provided for @prayerTitle.
  ///
  /// In id, this message translates to:
  /// **'Jadwal Sholat'**
  String get prayerTitle;

  /// No description provided for @qiblaTitle.
  ///
  /// In id, this message translates to:
  /// **'Arah Kiblat'**
  String get qiblaTitle;

  /// No description provided for @tahlilTitle.
  ///
  /// In id, this message translates to:
  /// **'Tahlil'**
  String get tahlilTitle;

  /// No description provided for @doaTitle.
  ///
  /// In id, this message translates to:
  /// **'Doa Harian'**
  String get doaTitle;

  /// No description provided for @settingsTitle.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan'**
  String get settingsTitle;

  /// No description provided for @openSettingsTooltip.
  ///
  /// In id, this message translates to:
  /// **'Buka Pengaturan'**
  String get openSettingsTooltip;

  /// No description provided for @homePlaceholderMessage.
  ///
  /// In id, this message translates to:
  /// **'Ringkasan hari ini akan hadir pada milestone berikutnya.'**
  String get homePlaceholderMessage;

  /// No description provided for @quranPlaceholderMessage.
  ///
  /// In id, this message translates to:
  /// **'Daftar surah, juz, dan layar baca Al-Quran akan dimuat dari data resmi pada milestone berikutnya.'**
  String get quranPlaceholderMessage;

  /// No description provided for @prayerPlaceholderMessage.
  ///
  /// In id, this message translates to:
  /// **'Jadwal sholat standar Kemenag RI akan hadir pada milestone berikutnya.'**
  String get prayerPlaceholderMessage;

  /// No description provided for @qiblaPlaceholderMessage.
  ///
  /// In id, this message translates to:
  /// **'Kompas arah kiblat akan hadir pada milestone berikutnya.'**
  String get qiblaPlaceholderMessage;

  /// No description provided for @tahlilPlaceholderMessage.
  ///
  /// In id, this message translates to:
  /// **'Bacaan tahlil akan dimuat dari file data terverifikasi pada milestone berikutnya.'**
  String get tahlilPlaceholderMessage;

  /// No description provided for @doaPlaceholderMessage.
  ///
  /// In id, this message translates to:
  /// **'Kumpulan doa harian akan dimuat dari file data terverifikasi pada milestone berikutnya.'**
  String get doaPlaceholderMessage;

  /// No description provided for @settingsPlaceholderMessage.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan tambahan akan dilengkapi pada milestone berikutnya.'**
  String get settingsPlaceholderMessage;

  /// No description provided for @themeSectionTitle.
  ///
  /// In id, this message translates to:
  /// **'Tema tampilan'**
  String get themeSectionTitle;

  /// No description provided for @themeSystem.
  ///
  /// In id, this message translates to:
  /// **'Ikut sistem'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In id, this message translates to:
  /// **'Terang'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In id, this message translates to:
  /// **'Gelap'**
  String get themeDark;

  /// No description provided for @quranTabSurah.
  ///
  /// In id, this message translates to:
  /// **'Surah'**
  String get quranTabSurah;

  /// No description provided for @quranTabJuz.
  ///
  /// In id, this message translates to:
  /// **'Juz'**
  String get quranTabJuz;

  /// No description provided for @revelationMakkiyah.
  ///
  /// In id, this message translates to:
  /// **'Makkiyah'**
  String get revelationMakkiyah;

  /// No description provided for @revelationMadaniyah.
  ///
  /// In id, this message translates to:
  /// **'Madaniyah'**
  String get revelationMadaniyah;

  /// No description provided for @ayahCountLabel.
  ///
  /// In id, this message translates to:
  /// **'{count} ayat'**
  String ayahCountLabel(int count);

  /// No description provided for @surahMetaSummary.
  ///
  /// In id, this message translates to:
  /// **'{revelation} · {count} ayat'**
  String surahMetaSummary(String revelation, int count);

  /// No description provided for @juzLabel.
  ///
  /// In id, this message translates to:
  /// **'Juz {number}'**
  String juzLabel(int number);

  /// No description provided for @juzStartLabel.
  ///
  /// In id, this message translates to:
  /// **'Mulai {surah} ayat {ayah}'**
  String juzStartLabel(String surah, int ayah);

  /// No description provided for @juzRangeLabel.
  ///
  /// In id, this message translates to:
  /// **'{startSurah} {startAyah} – {endSurah} {endAyah}'**
  String juzRangeLabel(
    String startSurah,
    int startAyah,
    String endSurah,
    int endAyah,
  );

  /// No description provided for @fontSettingsTooltip.
  ///
  /// In id, this message translates to:
  /// **'Atur ukuran huruf'**
  String get fontSettingsTooltip;

  /// No description provided for @jumpToAyahTooltip.
  ///
  /// In id, this message translates to:
  /// **'Lompat ke ayat'**
  String get jumpToAyahTooltip;

  /// No description provided for @jumpToAyahTitle.
  ///
  /// In id, this message translates to:
  /// **'Lompat ke ayat'**
  String get jumpToAyahTitle;

  /// No description provided for @selectSurahLabel.
  ///
  /// In id, this message translates to:
  /// **'Pilih surah'**
  String get selectSurahLabel;

  /// No description provided for @ayahNumberLabel.
  ///
  /// In id, this message translates to:
  /// **'Nomor ayat'**
  String get ayahNumberLabel;

  /// No description provided for @ayahRangeHint.
  ///
  /// In id, this message translates to:
  /// **'1 sampai {max}'**
  String ayahRangeHint(int max);

  /// No description provided for @jumpAction.
  ///
  /// In id, this message translates to:
  /// **'Buka'**
  String get jumpAction;

  /// No description provided for @cancelAction.
  ///
  /// In id, this message translates to:
  /// **'Batal'**
  String get cancelAction;

  /// No description provided for @jumpErrorEmpty.
  ///
  /// In id, this message translates to:
  /// **'Masukkan nomor ayat terlebih dahulu.'**
  String get jumpErrorEmpty;

  /// No description provided for @jumpErrorInvalid.
  ///
  /// In id, this message translates to:
  /// **'Nomor ayat harus berupa angka bulat.'**
  String get jumpErrorInvalid;

  /// No description provided for @jumpErrorOutOfRange.
  ///
  /// In id, this message translates to:
  /// **'Nomor ayat harus antara 1 sampai {max}.'**
  String jumpErrorOutOfRange(int max);

  /// No description provided for @previousSurahAction.
  ///
  /// In id, this message translates to:
  /// **'Surah sebelumnya'**
  String get previousSurahAction;

  /// No description provided for @nextSurahAction.
  ///
  /// In id, this message translates to:
  /// **'Surah berikutnya'**
  String get nextSurahAction;

  /// No description provided for @sajdaBadge.
  ///
  /// In id, this message translates to:
  /// **'Sajdah'**
  String get sajdaBadge;

  /// No description provided for @ayahReferenceLabel.
  ///
  /// In id, this message translates to:
  /// **'QS. {surah}:{ayah}'**
  String ayahReferenceLabel(String surah, int ayah);

  /// No description provided for @ayahPageJuzLabel.
  ///
  /// In id, this message translates to:
  /// **'Juz {juz} · Hal. {page}'**
  String ayahPageJuzLabel(int juz, int page);

  /// No description provided for @copyAyahAction.
  ///
  /// In id, this message translates to:
  /// **'Salin ayat'**
  String get copyAyahAction;

  /// No description provided for @shareAyahAction.
  ///
  /// In id, this message translates to:
  /// **'Bagikan teks'**
  String get shareAyahAction;

  /// No description provided for @addBookmarkAction.
  ///
  /// In id, this message translates to:
  /// **'Tandai bookmark'**
  String get addBookmarkAction;

  /// No description provided for @removeBookmarkAction.
  ///
  /// In id, this message translates to:
  /// **'Hapus bookmark'**
  String get removeBookmarkAction;

  /// No description provided for @reportTextIssueAction.
  ///
  /// In id, this message translates to:
  /// **'Laporkan kesalahan teks'**
  String get reportTextIssueAction;

  /// No description provided for @ayahCopiedSnackbar.
  ///
  /// In id, this message translates to:
  /// **'Ayat disalin ke papan klip'**
  String get ayahCopiedSnackbar;

  /// No description provided for @bookmarkAddedSnackbar.
  ///
  /// In id, this message translates to:
  /// **'Ayat ditandai ke bookmark'**
  String get bookmarkAddedSnackbar;

  /// No description provided for @bookmarkRemovedSnackbar.
  ///
  /// In id, this message translates to:
  /// **'Bookmark ayat dihapus'**
  String get bookmarkRemovedSnackbar;

  /// No description provided for @reportCopiedSnackbar.
  ///
  /// In id, this message translates to:
  /// **'Rujukan laporan disalin untuk dikirim ke pengembang'**
  String get reportCopiedSnackbar;

  /// No description provided for @readingSettingsTitle.
  ///
  /// In id, this message translates to:
  /// **'Tampilan baca'**
  String get readingSettingsTitle;

  /// No description provided for @arabicFontSizeLabel.
  ///
  /// In id, this message translates to:
  /// **'Ukuran huruf Arab'**
  String get arabicFontSizeLabel;

  /// No description provided for @translationFontSizeLabel.
  ///
  /// In id, this message translates to:
  /// **'Ukuran huruf terjemahan'**
  String get translationFontSizeLabel;

  /// No description provided for @fontLevelLabel.
  ///
  /// In id, this message translates to:
  /// **'Tingkat {level} dari 5'**
  String fontLevelLabel(int level);

  /// No description provided for @showTransliterationLabel.
  ///
  /// In id, this message translates to:
  /// **'Transliterasi Latin'**
  String get showTransliterationLabel;

  /// No description provided for @showTransliterationHint.
  ///
  /// In id, this message translates to:
  /// **'Tampil otomatis bila data transliterasi tersedia.'**
  String get showTransliterationHint;

  /// No description provided for @lastReadLabel.
  ///
  /// In id, this message translates to:
  /// **'Terakhir dibaca'**
  String get lastReadLabel;

  /// No description provided for @continueReadingSubtitle.
  ///
  /// In id, this message translates to:
  /// **'{surah} · Ayat {ayah}'**
  String continueReadingSubtitle(String surah, int ayah);

  /// No description provided for @loadingDataMessage.
  ///
  /// In id, this message translates to:
  /// **'Memuat data Al-Quran...'**
  String get loadingDataMessage;

  /// No description provided for @loadErrorMessage.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat data Al-Quran.'**
  String get loadErrorMessage;

  /// No description provided for @retryAction.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
  String get retryAction;

  /// No description provided for @surahNotFoundMessage.
  ///
  /// In id, this message translates to:
  /// **'Surah tidak ditemukan.'**
  String get surahNotFoundMessage;

  /// No description provided for @quranTabBookmark.
  ///
  /// In id, this message translates to:
  /// **'Bookmark'**
  String get quranTabBookmark;

  /// No description provided for @searchQuranHint.
  ///
  /// In id, this message translates to:
  /// **'Cari terjemahan, surah, atau Arab...'**
  String get searchQuranHint;

  /// No description provided for @clearSearchTooltip.
  ///
  /// In id, this message translates to:
  /// **'Hapus pencarian'**
  String get clearSearchTooltip;

  /// No description provided for @searchResultsCount.
  ///
  /// In id, this message translates to:
  /// **'{total} hasil ditemukan'**
  String searchResultsCount(int total);

  /// No description provided for @searchResultsTruncatedCount.
  ///
  /// In id, this message translates to:
  /// **'Menampilkan {shown} dari {total} hasil'**
  String searchResultsTruncatedCount(int shown, int total);

  /// No description provided for @searchNoResultsTitle.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada hasil ditemukan'**
  String get searchNoResultsTitle;

  /// No description provided for @searchNoResultsMessage.
  ///
  /// In id, this message translates to:
  /// **'Coba kata lain dari terjemahan Indonesia, nama surah, atau teks Arab tanpa harakat.'**
  String get searchNoResultsMessage;

  /// No description provided for @bookmarksEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada bookmark'**
  String get bookmarksEmptyTitle;

  /// No description provided for @bookmarksEmptyMessage.
  ///
  /// In id, this message translates to:
  /// **'Tekan lama pada ayat saat membaca untuk menandainya agar mudah dibuka lagi.'**
  String get bookmarksEmptyMessage;

  /// No description provided for @undoAction.
  ///
  /// In id, this message translates to:
  /// **'Batal'**
  String get undoAction;

  /// No description provided for @deleteAction.
  ///
  /// In id, this message translates to:
  /// **'Hapus'**
  String get deleteAction;

  /// No description provided for @bookmarkDeletedSnackbar.
  ///
  /// In id, this message translates to:
  /// **'Bookmark {surah}:{ayah} dihapus'**
  String bookmarkDeletedSnackbar(String surah, int ayah);

  /// No description provided for @continueReadingTitle.
  ///
  /// In id, this message translates to:
  /// **'Lanjut baca'**
  String get continueReadingTitle;

  /// No description provided for @continueReadingAction.
  ///
  /// In id, this message translates to:
  /// **'Lanjutkan'**
  String get continueReadingAction;

  /// No description provided for @prayerImsak.
  ///
  /// In id, this message translates to:
  /// **'Imsak'**
  String get prayerImsak;

  /// No description provided for @prayerSubuh.
  ///
  /// In id, this message translates to:
  /// **'Subuh'**
  String get prayerSubuh;

  /// No description provided for @prayerTerbit.
  ///
  /// In id, this message translates to:
  /// **'Terbit'**
  String get prayerTerbit;

  /// No description provided for @prayerDhuha.
  ///
  /// In id, this message translates to:
  /// **'Dhuha'**
  String get prayerDhuha;

  /// No description provided for @prayerDzuhur.
  ///
  /// In id, this message translates to:
  /// **'Dzuhur'**
  String get prayerDzuhur;

  /// No description provided for @prayerAshar.
  ///
  /// In id, this message translates to:
  /// **'Ashar'**
  String get prayerAshar;

  /// No description provided for @prayerMaghrib.
  ///
  /// In id, this message translates to:
  /// **'Maghrib'**
  String get prayerMaghrib;

  /// No description provided for @prayerIsya.
  ///
  /// In id, this message translates to:
  /// **'Isya'**
  String get prayerIsya;

  /// No description provided for @nextPrayerLabel.
  ///
  /// In id, this message translates to:
  /// **'Sholat berikutnya'**
  String get nextPrayerLabel;

  /// No description provided for @nextPrayerBadge.
  ///
  /// In id, this message translates to:
  /// **'Berikutnya'**
  String get nextPrayerBadge;

  /// No description provided for @countdownHoursMinutes.
  ///
  /// In id, this message translates to:
  /// **'Dalam {hours} jam {minutes} menit'**
  String countdownHoursMinutes(int hours, int minutes);

  /// No description provided for @countdownMinutesOnly.
  ///
  /// In id, this message translates to:
  /// **'Dalam {minutes} menit'**
  String countdownMinutesOnly(int minutes);

  /// No description provided for @countdownLessThanMinute.
  ///
  /// In id, this message translates to:
  /// **'Kurang dari 1 menit lagi'**
  String get countdownLessThanMinute;

  /// No description provided for @shortcutsSectionTitle.
  ///
  /// In id, this message translates to:
  /// **'Pintasan'**
  String get shortcutsSectionTitle;

  /// No description provided for @shortcutQuran.
  ///
  /// In id, this message translates to:
  /// **'Al-Quran'**
  String get shortcutQuran;

  /// No description provided for @shortcutPrayer.
  ///
  /// In id, this message translates to:
  /// **'Jadwal Sholat'**
  String get shortcutPrayer;

  /// No description provided for @shortcutQibla.
  ///
  /// In id, this message translates to:
  /// **'Kiblat'**
  String get shortcutQibla;

  /// No description provided for @shortcutTahlil.
  ///
  /// In id, this message translates to:
  /// **'Tahlil'**
  String get shortcutTahlil;

  /// No description provided for @shortcutDoa.
  ///
  /// In id, this message translates to:
  /// **'Doa'**
  String get shortcutDoa;

  /// No description provided for @locationRationaleTitle.
  ///
  /// In id, this message translates to:
  /// **'Atur lokasi jadwal sholat'**
  String get locationRationaleTitle;

  /// No description provided for @locationRationaleMessage.
  ///
  /// In id, this message translates to:
  /// **'Lokasi hanya dipakai di perangkat untuk menghitung jadwal sholat dan arah kiblat, tidak dikirim ke mana pun.'**
  String get locationRationaleMessage;

  /// No description provided for @useGpsLocationAction.
  ///
  /// In id, this message translates to:
  /// **'Gunakan GPS'**
  String get useGpsLocationAction;

  /// No description provided for @updateLocationAction.
  ///
  /// In id, this message translates to:
  /// **'Perbarui lokasi'**
  String get updateLocationAction;

  /// No description provided for @chooseCityManualAction.
  ///
  /// In id, this message translates to:
  /// **'Pilih kota manual'**
  String get chooseCityManualAction;

  /// No description provided for @searchCityHint.
  ///
  /// In id, this message translates to:
  /// **'Cari kota atau provinsi...'**
  String get searchCityHint;

  /// No description provided for @locationUpdatedSnackbar.
  ///
  /// In id, this message translates to:
  /// **'Lokasi diperbarui ke {city}'**
  String locationUpdatedSnackbar(String city);

  /// No description provided for @locationDeniedMessage.
  ///
  /// In id, this message translates to:
  /// **'Izin lokasi tidak diberikan. Anda tetap bisa memilih kota manual secara offline.'**
  String get locationDeniedMessage;

  /// No description provided for @locationDisabledMessage.
  ///
  /// In id, this message translates to:
  /// **'GPS perangkat tidak aktif. Aktifkan GPS atau pilih kota manual.'**
  String get locationDisabledMessage;

  /// No description provided for @locationErrorMessage.
  ///
  /// In id, this message translates to:
  /// **'Gagal membaca lokasi GPS. Silakan pilih kota manual.'**
  String get locationErrorMessage;

  /// No description provided for @monthlyScheduleAction.
  ///
  /// In id, this message translates to:
  /// **'Jadwal bulanan'**
  String get monthlyScheduleAction;

  /// No description provided for @monthlyScheduleTitle.
  ///
  /// In id, this message translates to:
  /// **'Jadwal Sholat Bulanan'**
  String get monthlyScheduleTitle;

  /// No description provided for @manualCorrectionAction.
  ///
  /// In id, this message translates to:
  /// **'Koreksi manual'**
  String get manualCorrectionAction;

  /// No description provided for @manualCorrectionTitle.
  ///
  /// In id, this message translates to:
  /// **'Koreksi Jadwal Sholat'**
  String get manualCorrectionTitle;

  /// No description provided for @madhabAsharLabel.
  ///
  /// In id, this message translates to:
  /// **'Madzhab waktu Ashar'**
  String get madhabAsharLabel;

  /// No description provided for @madhabSyafii.
  ///
  /// In id, this message translates to:
  /// **'Syafi\'i (Bawaan)'**
  String get madhabSyafii;

  /// No description provided for @madhabHanafi.
  ///
  /// In id, this message translates to:
  /// **'Hanafi'**
  String get madhabHanafi;

  /// No description provided for @minuteCorrectionSectionLabel.
  ///
  /// In id, this message translates to:
  /// **'Penyesuaian per waktu (-10 s.d. +10 menit)'**
  String get minuteCorrectionSectionLabel;

  /// No description provided for @minuteOffsetValue.
  ///
  /// In id, this message translates to:
  /// **'{offset} mnt'**
  String minuteOffsetValue(String offset);

  /// No description provided for @resetKemenagDefaultAction.
  ///
  /// In id, this message translates to:
  /// **'Kembalikan ke bawaan Kemenag'**
  String get resetKemenagDefaultAction;

  /// No description provided for @kemenagStandardCaption.
  ///
  /// In id, this message translates to:
  /// **'Standar Kemenag RI · Subuh -20°, Isya -18° · Ihtiyath +2 mnt'**
  String get kemenagStandardCaption;

  /// No description provided for @manualAdjustmentActiveNote.
  ///
  /// In id, this message translates to:
  /// **'Koreksi manual aktif'**
  String get manualAdjustmentActiveNote;

  /// No description provided for @prayerSettingsSectionTitle.
  ///
  /// In id, this message translates to:
  /// **'Sholat & Kalender'**
  String get prayerSettingsSectionTitle;

  /// No description provided for @activeLocationSettingLabel.
  ///
  /// In id, this message translates to:
  /// **'Lokasi aktif'**
  String get activeLocationSettingLabel;

  /// No description provided for @hijriCorrectionLabel.
  ///
  /// In id, this message translates to:
  /// **'Koreksi tanggal Hijriah'**
  String get hijriCorrectionLabel;

  /// No description provided for @hijriCorrectionHint.
  ///
  /// In id, this message translates to:
  /// **'Geser -2 sampai +2 hari bila berbeda dengan kalender resmi.'**
  String get hijriCorrectionHint;

  /// No description provided for @hijriOffsetDays.
  ///
  /// In id, this message translates to:
  /// **'{offset} hari'**
  String hijriOffsetDays(String offset);

  /// No description provided for @dateColumnLabel.
  ///
  /// In id, this message translates to:
  /// **'Tgl'**
  String get dateColumnLabel;

  /// No description provided for @todayAction.
  ///
  /// In id, this message translates to:
  /// **'Hari ini'**
  String get todayAction;

  /// No description provided for @previousMonthTooltip.
  ///
  /// In id, this message translates to:
  /// **'Bulan sebelumnya'**
  String get previousMonthTooltip;

  /// No description provided for @nextMonthTooltip.
  ///
  /// In id, this message translates to:
  /// **'Bulan berikutnya'**
  String get nextMonthTooltip;

  /// No description provided for @decreaseMinuteTooltip.
  ///
  /// In id, this message translates to:
  /// **'Kurangi 1 menit'**
  String get decreaseMinuteTooltip;

  /// No description provided for @increaseMinuteTooltip.
  ///
  /// In id, this message translates to:
  /// **'Tambah 1 menit'**
  String get increaseMinuteTooltip;

  /// No description provided for @gpsBadgeLabel.
  ///
  /// In id, this message translates to:
  /// **'GPS'**
  String get gpsBadgeLabel;

  /// No description provided for @manualCityBadgeLabel.
  ///
  /// In id, this message translates to:
  /// **'Manual'**
  String get manualCityBadgeLabel;

  /// No description provided for @prayerReminderSettingsTitle.
  ///
  /// In id, this message translates to:
  /// **'Pengingat & Adzan'**
  String get prayerReminderSettingsTitle;

  /// No description provided for @prayerReminderTooltip.
  ///
  /// In id, this message translates to:
  /// **'Atur pengingat sholat'**
  String get prayerReminderTooltip;

  /// No description provided for @notificationModeOff.
  ///
  /// In id, this message translates to:
  /// **'Mati'**
  String get notificationModeOff;

  /// No description provided for @notificationModeSilent.
  ///
  /// In id, this message translates to:
  /// **'Senyap'**
  String get notificationModeSilent;

  /// No description provided for @notificationModeDefault.
  ///
  /// In id, this message translates to:
  /// **'Bunyi biasa'**
  String get notificationModeDefault;

  /// No description provided for @notificationModeAdzan.
  ///
  /// In id, this message translates to:
  /// **'Suara adzan'**
  String get notificationModeAdzan;

  /// No description provided for @notificationModeAdzanSubuhNote.
  ///
  /// In id, this message translates to:
  /// **'Subuh memakai suara adzan Subuh tersendiri bila tersedia.'**
  String get notificationModeAdzanSubuhNote;

  /// No description provided for @adzanAudioNotBundledNote.
  ///
  /// In id, this message translates to:
  /// **'Rekaman suara adzan belum diisi; sementara memakai bunyi notifikasi bawaan.'**
  String get adzanAudioNotBundledNote;

  /// No description provided for @leadTimeSectionLabel.
  ///
  /// In id, this message translates to:
  /// **'Pengingat sebelum waktu sholat'**
  String get leadTimeSectionLabel;

  /// No description provided for @leadTimeOnTime.
  ///
  /// In id, this message translates to:
  /// **'Tepat waktu'**
  String get leadTimeOnTime;

  /// No description provided for @leadTimeMinutesBefore.
  ///
  /// In id, this message translates to:
  /// **'{minutes} mnt sebelumnya'**
  String leadTimeMinutesBefore(int minutes);

  /// No description provided for @testNotificationAction.
  ///
  /// In id, this message translates to:
  /// **'Tes notifikasi (10 detik)'**
  String get testNotificationAction;

  /// No description provided for @testNotificationScheduledSnackbar.
  ///
  /// In id, this message translates to:
  /// **'Tes notifikasi akan berbunyi 10 detik dari sekarang.'**
  String get testNotificationScheduledSnackbar;

  /// No description provided for @notificationPermissionRationaleTitle.
  ///
  /// In id, this message translates to:
  /// **'Izinkan notifikasi pengingat sholat'**
  String get notificationPermissionRationaleTitle;

  /// No description provided for @notificationPermissionRationaleMessage.
  ///
  /// In id, this message translates to:
  /// **'Nurani membutuhkan izin notifikasi agar pengingat dan suara adzan dapat berbunyi saat waktu sholat tiba.'**
  String get notificationPermissionRationaleMessage;

  /// No description provided for @allowNotificationAction.
  ///
  /// In id, this message translates to:
  /// **'Izinkan notifikasi'**
  String get allowNotificationAction;

  /// No description provided for @notificationDeniedBannerTitle.
  ///
  /// In id, this message translates to:
  /// **'Izin notifikasi belum aktif'**
  String get notificationDeniedBannerTitle;

  /// No description provided for @notificationDeniedBannerMessage.
  ///
  /// In id, this message translates to:
  /// **'Aktifkan izin notifikasi di pengaturan sistem agar pengingat sholat bisa muncul.'**
  String get notificationDeniedBannerMessage;

  /// No description provided for @openSystemSettingsAction.
  ///
  /// In id, this message translates to:
  /// **'Buka Pengaturan'**
  String get openSystemSettingsAction;

  /// No description provided for @exactAlarmWarningTitle.
  ///
  /// In id, this message translates to:
  /// **'Alarm tepat waktu belum diizinkan'**
  String get exactAlarmWarningTitle;

  /// No description provided for @exactAlarmWarningMessage.
  ///
  /// In id, this message translates to:
  /// **'Notifikasi memakai alarm tidak-tepat dan bisa sedikit terlambat saat HP tidur. Izinkan alarm tepat waktu di pengaturan sistem.'**
  String get exactAlarmWarningMessage;

  /// No description provided for @allowExactAlarmAction.
  ///
  /// In id, this message translates to:
  /// **'Izinkan alarm tepat waktu'**
  String get allowExactAlarmAction;

  /// No description provided for @batteryOptimizationGuideTitle.
  ///
  /// In id, this message translates to:
  /// **'Notifikasi telat di HP Xiaomi/Oppo/Vivo/Samsung?'**
  String get batteryOptimizationGuideTitle;

  /// No description provided for @batteryOptimizationGuideBody.
  ///
  /// In id, this message translates to:
  /// **'Beberapa HP membatasi alarm saat layar mati. Buka Pengaturan HP → Aplikasi → Nurani → Baterai → pilih \"Tidak dibatasi\" (Unrestricted) dan aktifkan \"Mulai otomatis\" (Auto-start) bila tersedia.'**
  String get batteryOptimizationGuideBody;

  /// No description provided for @batteryOptimizationGuideAction.
  ///
  /// In id, this message translates to:
  /// **'Panduan optimasi baterai'**
  String get batteryOptimizationGuideAction;

  /// No description provided for @closeAction.
  ///
  /// In id, this message translates to:
  /// **'Tutup'**
  String get closeAction;

  /// No description provided for @prayerReminderSummaryActive.
  ///
  /// In id, this message translates to:
  /// **'Aktif · {minutes} mnt sebelum waktu'**
  String prayerReminderSummaryActive(int minutes);

  /// No description provided for @prayerReminderSummaryOnTime.
  ///
  /// In id, this message translates to:
  /// **'Aktif · tepat waktu'**
  String get prayerReminderSummaryOnTime;

  /// No description provided for @prayerReminderSummaryOff.
  ///
  /// In id, this message translates to:
  /// **'Semua pengingat mati'**
  String get prayerReminderSummaryOff;

  /// No description provided for @bellIconTooltip.
  ///
  /// In id, this message translates to:
  /// **'Atur pengingat {prayer}'**
  String bellIconTooltip(String prayer);

  /// No description provided for @ramadhanTitle.
  ///
  /// In id, this message translates to:
  /// **'Ramadhan'**
  String get ramadhanTitle;

  /// No description provided for @shortcutRamadhan.
  ///
  /// In id, this message translates to:
  /// **'Ramadhan'**
  String get shortcutRamadhan;

  /// No description provided for @ramadhanHomeBannerTitle.
  ///
  /// In id, this message translates to:
  /// **'Menu Khusus Ramadhan {year} H'**
  String ramadhanHomeBannerTitle(int year);

  /// No description provided for @ramadhanHomeCountdownDays.
  ///
  /// In id, this message translates to:
  /// **'{days} hari lagi menuju Ramadhan · Imsakiyah & Pengingat'**
  String ramadhanHomeCountdownDays(int days);

  /// No description provided for @ramadhanHomeActiveDaySubtitle.
  ///
  /// In id, this message translates to:
  /// **'Hari ke-{day} Ramadhan · Buka {maghrib} {tz}'**
  String ramadhanHomeActiveDaySubtitle(int day, String maghrib, String tz);

  /// No description provided for @ramadhanTabImsakiyah.
  ///
  /// In id, this message translates to:
  /// **'Imsakiyah'**
  String get ramadhanTabImsakiyah;

  /// No description provided for @ramadhanTabReminders.
  ///
  /// In id, this message translates to:
  /// **'Sahur & Buka'**
  String get ramadhanTabReminders;

  /// No description provided for @ramadhanTabGuides.
  ///
  /// In id, this message translates to:
  /// **'Niat & Doa'**
  String get ramadhanTabGuides;

  /// No description provided for @ramadhanCountdownToImsak.
  ///
  /// In id, this message translates to:
  /// **'Menuju Imsak'**
  String get ramadhanCountdownToImsak;

  /// No description provided for @ramadhanCountdownToIftar.
  ///
  /// In id, this message translates to:
  /// **'Menuju Buka Puasa (Maghrib)'**
  String get ramadhanCountdownToIftar;

  /// No description provided for @ramadhanCountdownToTomorrowImsak.
  ///
  /// In id, this message translates to:
  /// **'Menuju Imsak esok hari'**
  String get ramadhanCountdownToTomorrowImsak;

  /// No description provided for @ramadhanDaysRemainingBadge.
  ///
  /// In id, this message translates to:
  /// **'{days} hari menuju 1 Ramadhan {year} H'**
  String ramadhanDaysRemainingBadge(int days, int year);

  /// No description provided for @ramadhanActiveDayBadge.
  ///
  /// In id, this message translates to:
  /// **'Hari ke-{day} Ramadhan {year} H'**
  String ramadhanActiveDayBadge(int day, int year);

  /// No description provided for @ramadhanDayColumnLabel.
  ///
  /// In id, this message translates to:
  /// **'Ram.'**
  String get ramadhanDayColumnLabel;

  /// No description provided for @ramadhanDateColumnLabel.
  ///
  /// In id, this message translates to:
  /// **'Tanggal'**
  String get ramadhanDateColumnLabel;

  /// No description provided for @ramadhanIftarColumnLabel.
  ///
  /// In id, this message translates to:
  /// **'Buka'**
  String get ramadhanIftarColumnLabel;

  /// No description provided for @ramadhanImsakiyahCaption.
  ///
  /// In id, this message translates to:
  /// **'Jadwal Imsakiyah 1–30 Ramadhan {year} H · {city} ({tz}) · Standar Kemenag RI'**
  String ramadhanImsakiyahCaption(int year, String city, String tz);

  /// No description provided for @sahurReminderTitle.
  ///
  /// In id, this message translates to:
  /// **'Pengingat Sahur'**
  String get sahurReminderTitle;

  /// No description provided for @sahurReminderSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Bunyikan pengingat sebelum waktu Imsak.'**
  String get sahurReminderSubtitle;

  /// No description provided for @sahurMinutesBeforeLabel.
  ///
  /// In id, this message translates to:
  /// **'{minutes} mnt sebelum Imsak'**
  String sahurMinutesBeforeLabel(int minutes);

  /// No description provided for @iftarReminderTitle.
  ///
  /// In id, this message translates to:
  /// **'Pengingat Berbuka Puasa'**
  String get iftarReminderTitle;

  /// No description provided for @iftarReminderSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Bunyikan pengingat saat atau menjelang Maghrib.'**
  String get iftarReminderSubtitle;

  /// No description provided for @iftarOnTimeLabel.
  ///
  /// In id, this message translates to:
  /// **'Tepat waktu Maghrib'**
  String get iftarOnTimeLabel;

  /// No description provided for @iftarMinutesBeforeLabel.
  ///
  /// In id, this message translates to:
  /// **'{minutes} mnt sebelum Maghrib'**
  String iftarMinutesBeforeLabel(int minutes);

  /// No description provided for @ramadhanReminderNote.
  ///
  /// In id, this message translates to:
  /// **'Pengingat Sahur & Berbuka dijadwalkan lokal 7 hari ke depan dan otomatis diperbarui saat lokasi atau zona waktu berubah.'**
  String get ramadhanReminderNote;

  /// No description provided for @ramadhanDoaEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'DATA BELUM DIISI'**
  String get ramadhanDoaEmptyTitle;

  /// No description provided for @ramadhanDoaEmptyMessage.
  ///
  /// In id, this message translates to:
  /// **'Teks niat puasa, doa berbuka, dan doa Ramadhan hanya dimuat dari file assets/data/ramadhan_doa.json yang sudah diperiksa manusia (wajib mencantumkan sumber hadits/kitab dan nama pemeriksa).'**
  String get ramadhanDoaEmptyMessage;

  /// No description provided for @doaSourceLabel.
  ///
  /// In id, this message translates to:
  /// **'Sumber: {source}'**
  String doaSourceLabel(String source);

  /// No description provided for @doaReviewedByLabel.
  ///
  /// In id, this message translates to:
  /// **'Diperiksa oleh: {reviewer}'**
  String doaReviewedByLabel(String reviewer);

  /// No description provided for @qiblaBearingLabel.
  ///
  /// In id, this message translates to:
  /// **'{degrees}° dari Utara sejati'**
  String qiblaBearingLabel(String degrees);

  /// No description provided for @qiblaDistanceLabel.
  ///
  /// In id, this message translates to:
  /// **'Jarak ke Ka\'bah ± {km} km'**
  String qiblaDistanceLabel(String km);

  /// No description provided for @qiblaAlignedLabel.
  ///
  /// In id, this message translates to:
  /// **'Menghadap arah Kiblat'**
  String get qiblaAlignedLabel;

  /// No description provided for @qiblaTurnRightLabel.
  ///
  /// In id, this message translates to:
  /// **'Putar {degrees}° ke kanan'**
  String qiblaTurnRightLabel(int degrees);

  /// No description provided for @qiblaTurnLeftLabel.
  ///
  /// In id, this message translates to:
  /// **'Putar {degrees}° ke kiri'**
  String qiblaTurnLeftLabel(int degrees);

  /// No description provided for @qiblaWaitingSensorLabel.
  ///
  /// In id, this message translates to:
  /// **'Membaca sensor kompas...'**
  String get qiblaWaitingSensorLabel;

  /// No description provided for @qiblaAccuracyHigh.
  ///
  /// In id, this message translates to:
  /// **'Akurasi sensor tinggi'**
  String get qiblaAccuracyHigh;

  /// No description provided for @qiblaAccuracyMedium.
  ///
  /// In id, this message translates to:
  /// **'Akurasi sensor sedang'**
  String get qiblaAccuracyMedium;

  /// No description provided for @qiblaAccuracyLow.
  ///
  /// In id, this message translates to:
  /// **'Akurasi sensor rendah — kalibrasi disarankan'**
  String get qiblaAccuracyLow;

  /// No description provided for @qiblaAccuracyUnknown.
  ///
  /// In id, this message translates to:
  /// **'Status akurasi belum terbaca'**
  String get qiblaAccuracyUnknown;

  /// No description provided for @qiblaCalibrationTitle.
  ///
  /// In id, this message translates to:
  /// **'Kalibrasi kompas'**
  String get qiblaCalibrationTitle;

  /// No description provided for @qiblaCalibrationHint.
  ///
  /// In id, this message translates to:
  /// **'Gerakkan HP membentuk angka 8 di udara beberapa kali dan jauhkan dari benda logam atau magnet.'**
  String get qiblaCalibrationHint;

  /// No description provided for @qiblaCalibrationTooltip.
  ///
  /// In id, this message translates to:
  /// **'Petunjuk kalibrasi kompas'**
  String get qiblaCalibrationTooltip;

  /// No description provided for @qiblaNoSensorTitle.
  ///
  /// In id, this message translates to:
  /// **'Sensor kompas tidak tersedia'**
  String get qiblaNoSensorTitle;

  /// No description provided for @qiblaNoSensorMessage.
  ///
  /// In id, this message translates to:
  /// **'Perangkat ini tidak memiliki sensor magnetometer. Gunakan sudut {degrees}° ({cardinal}) dari arah Utara sejati sebagai panduan arah kiblat.'**
  String qiblaNoSensorMessage(String degrees, String cardinal);

  /// No description provided for @qiblaChangeLocationTooltip.
  ///
  /// In id, this message translates to:
  /// **'Ubah lokasi'**
  String get qiblaChangeLocationTooltip;

  /// No description provided for @cardinalNorth.
  ///
  /// In id, this message translates to:
  /// **'Utara'**
  String get cardinalNorth;

  /// No description provided for @cardinalNorthEast.
  ///
  /// In id, this message translates to:
  /// **'Timur Laut'**
  String get cardinalNorthEast;

  /// No description provided for @cardinalEast.
  ///
  /// In id, this message translates to:
  /// **'Timur'**
  String get cardinalEast;

  /// No description provided for @cardinalSouthEast.
  ///
  /// In id, this message translates to:
  /// **'Tenggara'**
  String get cardinalSouthEast;

  /// No description provided for @cardinalSouth.
  ///
  /// In id, this message translates to:
  /// **'Selatan'**
  String get cardinalSouth;

  /// No description provided for @cardinalSouthWest.
  ///
  /// In id, this message translates to:
  /// **'Barat Daya'**
  String get cardinalSouthWest;

  /// No description provided for @cardinalWest.
  ///
  /// In id, this message translates to:
  /// **'Barat'**
  String get cardinalWest;

  /// No description provided for @cardinalNorthWest.
  ///
  /// In id, this message translates to:
  /// **'Barat Laut'**
  String get cardinalNorthWest;

  /// No description provided for @compassNorthShort.
  ///
  /// In id, this message translates to:
  /// **'U'**
  String get compassNorthShort;

  /// No description provided for @compassEastShort.
  ///
  /// In id, this message translates to:
  /// **'T'**
  String get compassEastShort;

  /// No description provided for @compassSouthShort.
  ///
  /// In id, this message translates to:
  /// **'S'**
  String get compassSouthShort;

  /// No description provided for @compassWestShort.
  ///
  /// In id, this message translates to:
  /// **'B'**
  String get compassWestShort;

  /// No description provided for @tahlilTocTooltip.
  ///
  /// In id, this message translates to:
  /// **'Daftar isi tahlil'**
  String get tahlilTocTooltip;

  /// No description provided for @tahlilTocTitle.
  ///
  /// In id, this message translates to:
  /// **'Daftar Isi Tahlil'**
  String get tahlilTocTitle;

  /// No description provided for @tahlilGroupModeLabel.
  ///
  /// In id, this message translates to:
  /// **'Mode baca bersama'**
  String get tahlilGroupModeLabel;

  /// No description provided for @tahlilGroupModeActiveHint.
  ///
  /// In id, this message translates to:
  /// **'Huruf Arab ekstra besar aktif · layar tetap menyala'**
  String get tahlilGroupModeActiveHint;

  /// No description provided for @tahlilAlmarhumLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama almarhum/almarhumah (opsional)'**
  String get tahlilAlmarhumLabel;

  /// No description provided for @tahlilAlmarhumHint.
  ///
  /// In id, this message translates to:
  /// **'Contoh: Fulan bin Fulan — hanya disimpan lokal'**
  String get tahlilAlmarhumHint;

  /// No description provided for @tahlilRepeatBadge.
  ///
  /// In id, this message translates to:
  /// **'{count}×'**
  String tahlilRepeatBadge(int count);

  /// No description provided for @tahlilEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'DATA BELUM DIISI'**
  String get tahlilEmptyTitle;

  /// No description provided for @tahlilEmptyMessage.
  ///
  /// In id, this message translates to:
  /// **'Susunan bacaan tahlil hanya dimuat dari assets/data/tahlil.json yang sudah disusun dan diperiksa manusia (wajib kolom source & reviewed_by). Ayat Al-Quran di dalamnya diambil otomatis dari quran.db.'**
  String get tahlilEmptyMessage;

  /// No description provided for @doaTabCategories.
  ///
  /// In id, this message translates to:
  /// **'Kategori'**
  String get doaTabCategories;

  /// No description provided for @doaTabFavorites.
  ///
  /// In id, this message translates to:
  /// **'Favorit'**
  String get doaTabFavorites;

  /// No description provided for @doaSearchHint.
  ///
  /// In id, this message translates to:
  /// **'Cari judul atau arti doa...'**
  String get doaSearchHint;

  /// No description provided for @doaAllCategoriesChip.
  ///
  /// In id, this message translates to:
  /// **'Semua kategori'**
  String get doaAllCategoriesChip;

  /// No description provided for @doaCategoryItemCount.
  ///
  /// In id, this message translates to:
  /// **'{count} doa'**
  String doaCategoryItemCount(int count);

  /// No description provided for @doaEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'DATA BELUM DIISI'**
  String get doaEmptyTitle;

  /// No description provided for @doaEmptyMessage.
  ///
  /// In id, this message translates to:
  /// **'Teks doa harian (termasuk Doa Ziarah Kubur) hanya dimuat dari assets/data/doa.json yang sudah diperiksa manusia. Entri tanpa source atau reviewed_by ditolak otomatis.'**
  String get doaEmptyMessage;

  /// No description provided for @doaCategoryEmptyMessage.
  ///
  /// In id, this message translates to:
  /// **'Belum ada entri terverifikasi di kategori {category}. Tambahkan lewat assets/data/doa.json dengan kolom source dan reviewed_by.'**
  String doaCategoryEmptyMessage(String category);

  /// No description provided for @doaFavoritesEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada doa favorit'**
  String get doaFavoritesEmptyTitle;

  /// No description provided for @doaFavoritesEmptyMessage.
  ///
  /// In id, this message translates to:
  /// **'Tekan ikon bintang pada doa untuk menyimpannya di daftar Favorit.'**
  String get doaFavoritesEmptyMessage;

  /// No description provided for @doaSearchNoResults.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada doa yang cocok dengan kata kunci tersebut.'**
  String get doaSearchNoResults;

  /// No description provided for @doaFavoriteAddedSnackbar.
  ///
  /// In id, this message translates to:
  /// **'Doa ditambahkan ke Favorit'**
  String get doaFavoriteAddedSnackbar;

  /// No description provided for @doaFavoriteRemovedSnackbar.
  ///
  /// In id, this message translates to:
  /// **'Doa dihapus dari Favorit'**
  String get doaFavoriteRemovedSnackbar;

  /// No description provided for @doaCopiedSnackbar.
  ///
  /// In id, this message translates to:
  /// **'Doa beserta sumbernya disalin ke papan klip'**
  String get doaCopiedSnackbar;

  /// No description provided for @doaToggleFavoriteTooltip.
  ///
  /// In id, this message translates to:
  /// **'Tandai favorit'**
  String get doaToggleFavoriteTooltip;

  /// No description provided for @settingsPreviewTitle.
  ///
  /// In id, this message translates to:
  /// **'Pratinjau ukuran huruf'**
  String get settingsPreviewTitle;

  /// No description provided for @settingsDataSectionTitle.
  ///
  /// In id, this message translates to:
  /// **'Data lokal'**
  String get settingsDataSectionTitle;

  /// No description provided for @clearBookmarksTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus semua bookmark'**
  String get clearBookmarksTitle;

  /// No description provided for @clearBookmarksSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Menghapus seluruh tanda ayat Al-Quran di perangkat.'**
  String get clearBookmarksSubtitle;

  /// No description provided for @clearFavoriteDoasTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus semua favorit doa'**
  String get clearFavoriteDoasTitle;

  /// No description provided for @clearFavoriteDoasSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Menghapus seluruh daftar doa favorit di perangkat.'**
  String get clearFavoriteDoasSubtitle;

  /// No description provided for @clearAudioDownloadsTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus semua unduhan audio'**
  String get clearAudioDownloadsTitle;

  /// No description provided for @clearAudioDownloadsSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Menghapus seluruh file murottal yang tersimpan offline.'**
  String get clearAudioDownloadsSubtitle;

  /// No description provided for @confirmClearTitle.
  ///
  /// In id, this message translates to:
  /// **'Konfirmasi hapus data'**
  String get confirmClearTitle;

  /// No description provided for @confirmClearBookmarksMessage.
  ///
  /// In id, this message translates to:
  /// **'Semua bookmark ayat akan dihapus permanen dari perangkat ini. Lanjutkan?'**
  String get confirmClearBookmarksMessage;

  /// No description provided for @confirmClearFavoriteDoasMessage.
  ///
  /// In id, this message translates to:
  /// **'Semua doa favorit akan dihapus dari perangkat ini. Lanjutkan?'**
  String get confirmClearFavoriteDoasMessage;

  /// No description provided for @confirmClearAudioMessage.
  ///
  /// In id, this message translates to:
  /// **'Semua file unduhan audio murottal akan dihapus dari perangkat ini. Lanjutkan?'**
  String get confirmClearAudioMessage;

  /// No description provided for @bookmarksClearedSnackbar.
  ///
  /// In id, this message translates to:
  /// **'Semua bookmark telah dihapus'**
  String get bookmarksClearedSnackbar;

  /// No description provided for @favoriteDoasClearedSnackbar.
  ///
  /// In id, this message translates to:
  /// **'Semua favorit doa telah dihapus'**
  String get favoriteDoasClearedSnackbar;

  /// No description provided for @audioDownloadsClearedSnackbar.
  ///
  /// In id, this message translates to:
  /// **'Semua unduhan audio telah dihapus'**
  String get audioDownloadsClearedSnackbar;

  /// No description provided for @settingsAboutSectionTitle.
  ///
  /// In id, this message translates to:
  /// **'Tentang aplikasi'**
  String get settingsAboutSectionTitle;

  /// No description provided for @aboutVersionLabel.
  ///
  /// In id, this message translates to:
  /// **'Versi aplikasi'**
  String get aboutVersionLabel;

  /// No description provided for @aboutSourcesTitle.
  ///
  /// In id, this message translates to:
  /// **'Sumber data & lisensi'**
  String get aboutSourcesTitle;

  /// No description provided for @aboutSourceQuran.
  ///
  /// In id, this message translates to:
  /// **'Teks Al-Quran: Tanzil Project (tanzil.net) — CC BY 3.0'**
  String get aboutSourceQuran;

  /// No description provided for @aboutSourceTranslation.
  ///
  /// In id, this message translates to:
  /// **'Terjemahan: Kementerian Agama RI (id.indonesian via tanzil.net)'**
  String get aboutSourceTranslation;

  /// No description provided for @aboutSourceFont.
  ///
  /// In id, this message translates to:
  /// **'Font Al-Quran: Amiri Quran (SIL Open Font License 1.1)'**
  String get aboutSourceFont;

  /// No description provided for @aboutTashihTitle.
  ///
  /// In id, this message translates to:
  /// **'Keterangan tashih LPMQ'**
  String get aboutTashihTitle;

  /// No description provided for @aboutTashihValue.
  ///
  /// In id, this message translates to:
  /// **'Belum bertanda tashih — pengajuan Surat Tanda Tashih LPMQ Kemenag RI disiapkan sebelum rilis publik.'**
  String get aboutTashihValue;

  /// No description provided for @aboutContactTitle.
  ///
  /// In id, this message translates to:
  /// **'Kontak pengembang'**
  String get aboutContactTitle;

  /// No description provided for @aboutContactValue.
  ///
  /// In id, this message translates to:
  /// **'hubungi pengembang melalui halaman rilis aplikasi Nurani'**
  String get aboutContactValue;

  /// No description provided for @aboutPrivacyTitle.
  ///
  /// In id, this message translates to:
  /// **'Kebijakan privasi'**
  String get aboutPrivacyTitle;

  /// No description provided for @aboutPrivacySummary.
  ///
  /// In id, this message translates to:
  /// **'Tanpa login, tanpa iklan, tanpa pelacak pihak ketiga. Lokasi hanya dipakai di perangkat untuk menghitung jadwal sholat dan arah kiblat, tidak pernah dikirim ke server mana pun.'**
  String get aboutPrivacySummary;

  /// No description provided for @viewFullPrivacyAction.
  ///
  /// In id, this message translates to:
  /// **'Baca selengkapnya'**
  String get viewFullPrivacyAction;

  /// No description provided for @onboardingSkipAction.
  ///
  /// In id, this message translates to:
  /// **'Lewati'**
  String get onboardingSkipAction;

  /// No description provided for @onboardingNextAction.
  ///
  /// In id, this message translates to:
  /// **'Lanjut'**
  String get onboardingNextAction;

  /// No description provided for @onboardingStartAction.
  ///
  /// In id, this message translates to:
  /// **'Mulai pakai Nurani'**
  String get onboardingStartAction;

  /// No description provided for @onboardingStepCounter.
  ///
  /// In id, this message translates to:
  /// **'Langkah {step} dari {total}'**
  String onboardingStepCounter(int step, int total);

  /// No description provided for @onboardingWelcomeTitle.
  ///
  /// In id, this message translates to:
  /// **'Selamat datang di Nurani'**
  String get onboardingWelcomeTitle;

  /// No description provided for @onboardingWelcomeBody.
  ///
  /// In id, this message translates to:
  /// **'Al-Quran 30 juz, jadwal sholat standar Kemenag RI, arah kiblat, tahlil, dan doa harian — jalan offline, gratis, tanpa iklan, dan tanpa login.'**
  String get onboardingWelcomeBody;

  /// No description provided for @onboardingLocationTitle.
  ///
  /// In id, this message translates to:
  /// **'Jadwal sholat akurat di kota Anda'**
  String get onboardingLocationTitle;

  /// No description provided for @onboardingLocationBody.
  ///
  /// In id, this message translates to:
  /// **'Lokasi hanya dipakai di perangkat ini untuk menghitung jadwal sholat dan arah kiblat, tidak pernah dikirim ke server mana pun. Anda juga bisa memilih kota manual.'**
  String get onboardingLocationBody;

  /// No description provided for @onboardingLocationAction.
  ///
  /// In id, this message translates to:
  /// **'Pilih kota sekarang'**
  String get onboardingLocationAction;

  /// No description provided for @onboardingNotificationTitle.
  ///
  /// In id, this message translates to:
  /// **'Pengingat sholat & adzan'**
  String get onboardingNotificationTitle;

  /// No description provided for @onboardingNotificationBody.
  ///
  /// In id, this message translates to:
  /// **'Aktifkan pengingat per waktu sholat sesuai kebutuhan Anda. Izin notifikasi hanya diminta ketika Anda mengaktifkannya.'**
  String get onboardingNotificationBody;

  /// No description provided for @onboardingNotificationAction.
  ///
  /// In id, this message translates to:
  /// **'Atur pengingat sekarang'**
  String get onboardingNotificationAction;

  /// No description provided for @privacyPolicyPageTitle.
  ///
  /// In id, this message translates to:
  /// **'Kebijakan Privasi'**
  String get privacyPolicyPageTitle;

  /// No description provided for @privacyPolicySubtitle.
  ///
  /// In id, this message translates to:
  /// **'Komitmen privasi aplikasi Nurani — offline-first tanpa pelacak.'**
  String get privacyPolicySubtitle;

  /// No description provided for @privacySectionNoTrackingTitle.
  ///
  /// In id, this message translates to:
  /// **'Tanpa akun, tanpa iklan, tanpa pelacak'**
  String get privacySectionNoTrackingTitle;

  /// No description provided for @privacySectionNoTrackingBody.
  ///
  /// In id, this message translates to:
  /// **'Nurani tidak memerlukan pendaftaran atau login, tidak menampilkan iklan, dan tidak memasang SDK analytics atau pelacak pihak ketiga.'**
  String get privacySectionNoTrackingBody;

  /// No description provided for @privacySectionLocationTitle.
  ///
  /// In id, this message translates to:
  /// **'Penggunaan lokasi'**
  String get privacySectionLocationTitle;

  /// No description provided for @privacySectionLocationBody.
  ///
  /// In id, this message translates to:
  /// **'Izin lokasi perkiraan (ACCESS_COARSE_LOCATION) hanya dipakai secara lokal di perangkat Anda untuk menghitung jadwal sholat dan sudut arah kiblat. Koordinat tidak pernah dikirim ke server mana pun. Anda selalu dapat memilih kota secara manual.'**
  String get privacySectionLocationBody;

  /// No description provided for @privacySectionLocalDataTitle.
  ///
  /// In id, this message translates to:
  /// **'Penyimpanan data lokal'**
  String get privacySectionLocalDataTitle;

  /// No description provided for @privacySectionLocalDataBody.
  ///
  /// In id, this message translates to:
  /// **'Bookmark ayat, posisi terakhir dibaca, favorit doa, nama almarhum tahlil, dan preferensi tampilan disimpan sepenuhnya di penyimpanan lokal perangkat dan dapat dihapus kapan saja melalui Pengaturan > Data lokal.'**
  String get privacySectionLocalDataBody;

  /// No description provided for @privacySectionPermissionsTitle.
  ///
  /// In id, this message translates to:
  /// **'Izin Android yang digunakan'**
  String get privacySectionPermissionsTitle;

  /// No description provided for @privacySectionPermissionsBody.
  ///
  /// In id, this message translates to:
  /// **'• Lokasi perkiraan (opsional): menghitung jadwal sholat dan kiblat secara offline.\n• Notifikasi & alarm terjadwal (opsional): membunyikan pengingat sholat tepat waktu.\n• Jalankan saat boot: menjadwalkan ulang pengingat setelah perangkat dimulai ulang.'**
  String get privacySectionPermissionsBody;

  /// No description provided for @privacySectionPublicUrlTitle.
  ///
  /// In id, this message translates to:
  /// **'Halaman kebijakan privasi publik'**
  String get privacySectionPublicUrlTitle;

  /// No description provided for @privacySectionPublicUrlBody.
  ///
  /// In id, this message translates to:
  /// **'Versi halaman web statis tersedia di berkas docs/privacy.html pada repositori rilis GitHub Nurani.'**
  String get privacySectionPublicUrlBody;

  /// No description provided for @semanticNextPrayerCard.
  ///
  /// In id, this message translates to:
  /// **'Waktu sholat berikutnya {prayer} pukul {time}, {countdown}'**
  String semanticNextPrayerCard(String prayer, String time, String countdown);

  /// No description provided for @semanticQiblaCompass.
  ///
  /// In id, this message translates to:
  /// **'Kompas kiblat. Sudut kiblat {degrees} derajat arah {cardinal} dari Utara sejati.'**
  String semanticQiblaCompass(String degrees, String cardinal);

  /// No description provided for @semanticSurahItem.
  ///
  /// In id, this message translates to:
  /// **'Surah {number}, {name}, {revelation}, {ayahCount} ayat'**
  String semanticSurahItem(
    int number,
    String name,
    String revelation,
    int ayahCount,
  );

  /// No description provided for @semanticAyahItem.
  ///
  /// In id, this message translates to:
  /// **'Surah {surah} ayat {ayah}'**
  String semanticAyahItem(String surah, int ayah);

  /// No description provided for @semanticShortcutCard.
  ///
  /// In id, this message translates to:
  /// **'Pintasan {title}'**
  String semanticShortcutCard(String title);

  /// No description provided for @audioSettingsSectionTitle.
  ///
  /// In id, this message translates to:
  /// **'Audio Murottal'**
  String get audioSettingsSectionTitle;

  /// No description provided for @audioSelectQariTitle.
  ///
  /// In id, this message translates to:
  /// **'Qari murottal'**
  String get audioSelectQariTitle;

  /// No description provided for @audioWifiOnlyTitle.
  ///
  /// In id, this message translates to:
  /// **'Unduh hanya lewat Wi-Fi'**
  String get audioWifiOnlyTitle;

  /// No description provided for @audioWifiOnlySubtitle.
  ///
  /// In id, this message translates to:
  /// **'Mencegah unduhan surah memakai paket data seluler.'**
  String get audioWifiOnlySubtitle;

  /// No description provided for @audioManageDownloadsTitle.
  ///
  /// In id, this message translates to:
  /// **'Kelola unduhan audio'**
  String get audioManageDownloadsTitle;

  /// No description provided for @audioManageDownloadsSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Lihat ukuran penyimpanan, hapus per surah atau semua.'**
  String get audioManageDownloadsSubtitle;

  /// No description provided for @audioDownloadsEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada surah yang diunduh'**
  String get audioDownloadsEmptyTitle;

  /// No description provided for @audioDownloadsEmptyMessage.
  ///
  /// In id, this message translates to:
  /// **'Buka sebuah surah di Al-Quran lalu tekan ikon unduh agar bisa diputar penuh tanpa internet.'**
  String get audioDownloadsEmptyMessage;

  /// No description provided for @audioTotalStorageLabel.
  ///
  /// In id, this message translates to:
  /// **'Total penyimpanan terpakai: {size}'**
  String audioTotalStorageLabel(String size);

  /// No description provided for @audioDeleteAllAction.
  ///
  /// In id, this message translates to:
  /// **'Hapus semua'**
  String get audioDeleteAllAction;

  /// No description provided for @audioDeleteSurahTooltip.
  ///
  /// In id, this message translates to:
  /// **'Hapus unduhan surah'**
  String get audioDeleteSurahTooltip;

  /// No description provided for @audioSurahDownloadedLabel.
  ///
  /// In id, this message translates to:
  /// **'Tersimpan offline · {ayahs} ayat · {size}'**
  String audioSurahDownloadedLabel(int ayahs, String size);

  /// No description provided for @audioPlayFromAyahAction.
  ///
  /// In id, this message translates to:
  /// **'Putar mulai ayat ini'**
  String get audioPlayFromAyahAction;

  /// No description provided for @audioPlaySurahTooltip.
  ///
  /// In id, this message translates to:
  /// **'Putar murottal surah'**
  String get audioPlaySurahTooltip;

  /// No description provided for @audioDownloadSurahTooltip.
  ///
  /// In id, this message translates to:
  /// **'Unduh murottal surah untuk offline'**
  String get audioDownloadSurahTooltip;

  /// No description provided for @audioCancelDownloadTooltip.
  ///
  /// In id, this message translates to:
  /// **'Batalkan unduhan surah'**
  String get audioCancelDownloadTooltip;

  /// No description provided for @audioDownloadedBadge.
  ///
  /// In id, this message translates to:
  /// **'Offline siap'**
  String get audioDownloadedBadge;

  /// No description provided for @audioDownloadProgressLabel.
  ///
  /// In id, this message translates to:
  /// **'Mengunduh {done}/{total} ayat...'**
  String audioDownloadProgressLabel(int done, int total);

  /// No description provided for @audioDownloadSuccessSnackbar.
  ///
  /// In id, this message translates to:
  /// **'Surah {surah} selesai diunduh untuk diputar offline'**
  String audioDownloadSuccessSnackbar(String surah);

  /// No description provided for @audioDownloadCancelledSnackbar.
  ///
  /// In id, this message translates to:
  /// **'Unduhan audio dibatalkan'**
  String get audioDownloadCancelledSnackbar;

  /// No description provided for @audioErrorOfflineNotDownloaded.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada koneksi internet dan surah ini belum diunduh. Unduh surah saat online untuk memutar offline.'**
  String get audioErrorOfflineNotDownloaded;

  /// No description provided for @audioErrorBackendNotConfigured.
  ///
  /// In id, this message translates to:
  /// **'Server audio Quran Foundation belum dikonfigurasi pada build ini. Pasang URL Cloudflare Worker terlebih dahulu.'**
  String get audioErrorBackendNotConfigured;

  /// No description provided for @audioErrorWifiRequired.
  ///
  /// In id, this message translates to:
  /// **'Unduhan ditahan karena opsi \"Unduh hanya lewat Wi-Fi\" sedang aktif.'**
  String get audioErrorWifiRequired;

  /// No description provided for @audioErrorPlaybackFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memutar audio murottal. Periksa koneksi lalu coba lagi.'**
  String get audioErrorPlaybackFailed;

  /// No description provided for @audioPlayTooltip.
  ///
  /// In id, this message translates to:
  /// **'Putar'**
  String get audioPlayTooltip;

  /// No description provided for @audioPauseTooltip.
  ///
  /// In id, this message translates to:
  /// **'Jeda'**
  String get audioPauseTooltip;

  /// No description provided for @audioStopTooltip.
  ///
  /// In id, this message translates to:
  /// **'Hentikan pemutar'**
  String get audioStopTooltip;

  /// No description provided for @audioPrevAyahTooltip.
  ///
  /// In id, this message translates to:
  /// **'Ayat sebelumnya'**
  String get audioPrevAyahTooltip;

  /// No description provided for @audioNextAyahTooltip.
  ///
  /// In id, this message translates to:
  /// **'Ayat berikutnya'**
  String get audioNextAyahTooltip;

  /// No description provided for @audioRepeatTooltip.
  ///
  /// In id, this message translates to:
  /// **'Atur ulangan hafalan'**
  String get audioRepeatTooltip;

  /// No description provided for @audioRepeatSheetTitle.
  ///
  /// In id, this message translates to:
  /// **'Mode Ulang Hafalan'**
  String get audioRepeatSheetTitle;

  /// No description provided for @audioRepeatPerAyahLabel.
  ///
  /// In id, this message translates to:
  /// **'Ulang tiap ayat'**
  String get audioRepeatPerAyahLabel;

  /// No description provided for @audioRepeatCountChip.
  ///
  /// In id, this message translates to:
  /// **'{count}×'**
  String audioRepeatCountChip(int count);

  /// No description provided for @audioRepeatRangeLabel.
  ///
  /// In id, this message translates to:
  /// **'Ulang rentang ayat (opsional)'**
  String get audioRepeatRangeLabel;

  /// No description provided for @audioRepeatStartLabel.
  ///
  /// In id, this message translates to:
  /// **'Dari ayat'**
  String get audioRepeatStartLabel;

  /// No description provided for @audioRepeatEndLabel.
  ///
  /// In id, this message translates to:
  /// **'Sampai ayat'**
  String get audioRepeatEndLabel;

  /// No description provided for @audioRepeatApplyAction.
  ///
  /// In id, this message translates to:
  /// **'Terapkan'**
  String get audioRepeatApplyAction;

  /// No description provided for @audioRepeatClearRangeAction.
  ///
  /// In id, this message translates to:
  /// **'Hapus rentang'**
  String get audioRepeatClearRangeAction;

  /// No description provided for @audioRepeatRangeActiveBadge.
  ///
  /// In id, this message translates to:
  /// **'Rentang {start}–{end}'**
  String audioRepeatRangeActiveBadge(int start, int end);

  /// No description provided for @audioOfflineModeBadge.
  ///
  /// In id, this message translates to:
  /// **'Offline'**
  String get audioOfflineModeBadge;

  /// No description provided for @audioNowPlayingLabel.
  ///
  /// In id, this message translates to:
  /// **'{surah} · Ayat {ayah}/{total}'**
  String audioNowPlayingLabel(String surah, int ayah, int total);

  /// No description provided for @aboutSourceAudio.
  ///
  /// In id, this message translates to:
  /// **'Audio murottal: Quran Foundation (quran.com) · Qari: {qari}'**
  String aboutSourceAudio(String qari);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
