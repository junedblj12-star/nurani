// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Nurani';

  @override
  String get launchTagline => 'Al-Quran · Sholat · Tahlil · Doa';

  @override
  String get navHome => 'Beranda';

  @override
  String get navQuran => 'Quran';

  @override
  String get navPrayer => 'Sholat';

  @override
  String get navTahlil => 'Tahlil';

  @override
  String get navDoa => 'Doa';

  @override
  String get homeTitle => 'Beranda';

  @override
  String get quranTitle => 'Al-Quran';

  @override
  String get prayerTitle => 'Jadwal Sholat';

  @override
  String get qiblaTitle => 'Arah Kiblat';

  @override
  String get tahlilTitle => 'Tahlil';

  @override
  String get doaTitle => 'Doa Harian';

  @override
  String get settingsTitle => 'Pengaturan';

  @override
  String get openSettingsTooltip => 'Buka Pengaturan';

  @override
  String get homePlaceholderMessage =>
      'Ringkasan hari ini akan hadir pada milestone berikutnya.';

  @override
  String get quranPlaceholderMessage =>
      'Daftar surah, juz, dan layar baca Al-Quran akan dimuat dari data resmi pada milestone berikutnya.';

  @override
  String get prayerPlaceholderMessage =>
      'Jadwal sholat standar Kemenag RI akan hadir pada milestone berikutnya.';

  @override
  String get qiblaPlaceholderMessage =>
      'Kompas arah kiblat akan hadir pada milestone berikutnya.';

  @override
  String get tahlilPlaceholderMessage =>
      'Bacaan tahlil akan dimuat dari file data terverifikasi pada milestone berikutnya.';

  @override
  String get doaPlaceholderMessage =>
      'Kumpulan doa harian akan dimuat dari file data terverifikasi pada milestone berikutnya.';

  @override
  String get settingsPlaceholderMessage =>
      'Pengaturan tambahan akan dilengkapi pada milestone berikutnya.';

  @override
  String get themeSectionTitle => 'Tema tampilan';

  @override
  String get themeSystem => 'Ikut sistem';

  @override
  String get themeLight => 'Terang';

  @override
  String get themeDark => 'Gelap';

  @override
  String get quranTabSurah => 'Surah';

  @override
  String get quranTabJuz => 'Juz';

  @override
  String get revelationMakkiyah => 'Makkiyah';

  @override
  String get revelationMadaniyah => 'Madaniyah';

  @override
  String ayahCountLabel(int count) {
    return '$count ayat';
  }

  @override
  String surahMetaSummary(String revelation, int count) {
    return '$revelation · $count ayat';
  }

  @override
  String juzLabel(int number) {
    return 'Juz $number';
  }

  @override
  String juzStartLabel(String surah, int ayah) {
    return 'Mulai $surah ayat $ayah';
  }

  @override
  String juzRangeLabel(
    String startSurah,
    int startAyah,
    String endSurah,
    int endAyah,
  ) {
    return '$startSurah $startAyah – $endSurah $endAyah';
  }

  @override
  String get fontSettingsTooltip => 'Atur ukuran huruf';

  @override
  String get jumpToAyahTooltip => 'Lompat ke ayat';

  @override
  String get jumpToAyahTitle => 'Lompat ke ayat';

  @override
  String get selectSurahLabel => 'Pilih surah';

  @override
  String get ayahNumberLabel => 'Nomor ayat';

  @override
  String ayahRangeHint(int max) {
    return '1 sampai $max';
  }

  @override
  String get jumpAction => 'Buka';

  @override
  String get cancelAction => 'Batal';

  @override
  String get jumpErrorEmpty => 'Masukkan nomor ayat terlebih dahulu.';

  @override
  String get jumpErrorInvalid => 'Nomor ayat harus berupa angka bulat.';

  @override
  String jumpErrorOutOfRange(int max) {
    return 'Nomor ayat harus antara 1 sampai $max.';
  }

  @override
  String get previousSurahAction => 'Surah sebelumnya';

  @override
  String get nextSurahAction => 'Surah berikutnya';

  @override
  String get sajdaBadge => 'Sajdah';

  @override
  String ayahReferenceLabel(String surah, int ayah) {
    return 'QS. $surah:$ayah';
  }

  @override
  String ayahPageJuzLabel(int juz, int page) {
    return 'Juz $juz · Hal. $page';
  }

  @override
  String get copyAyahAction => 'Salin ayat';

  @override
  String get shareAyahAction => 'Bagikan teks';

  @override
  String get addBookmarkAction => 'Tandai bookmark';

  @override
  String get removeBookmarkAction => 'Hapus bookmark';

  @override
  String get reportTextIssueAction => 'Laporkan kesalahan teks';

  @override
  String get ayahCopiedSnackbar => 'Ayat disalin ke papan klip';

  @override
  String get bookmarkAddedSnackbar => 'Ayat ditandai ke bookmark';

  @override
  String get bookmarkRemovedSnackbar => 'Bookmark ayat dihapus';

  @override
  String get reportCopiedSnackbar =>
      'Rujukan laporan disalin untuk dikirim ke pengembang';

  @override
  String get readingSettingsTitle => 'Tampilan baca';

  @override
  String get arabicFontSizeLabel => 'Ukuran huruf Arab';

  @override
  String get translationFontSizeLabel => 'Ukuran huruf terjemahan';

  @override
  String fontLevelLabel(int level) {
    return 'Tingkat $level dari 5';
  }

  @override
  String get showTransliterationLabel => 'Transliterasi Latin';

  @override
  String get showTransliterationHint =>
      'Tampil otomatis bila data transliterasi tersedia.';

  @override
  String get lastReadLabel => 'Terakhir dibaca';

  @override
  String continueReadingSubtitle(String surah, int ayah) {
    return '$surah · Ayat $ayah';
  }

  @override
  String get loadingDataMessage => 'Memuat data Al-Quran...';

  @override
  String get loadErrorMessage => 'Gagal memuat data Al-Quran.';

  @override
  String get retryAction => 'Coba lagi';

  @override
  String get surahNotFoundMessage => 'Surah tidak ditemukan.';

  @override
  String get quranTabBookmark => 'Bookmark';

  @override
  String get searchQuranHint => 'Cari terjemahan, surah, atau Arab...';

  @override
  String get clearSearchTooltip => 'Hapus pencarian';

  @override
  String searchResultsCount(int total) {
    return '$total hasil ditemukan';
  }

  @override
  String searchResultsTruncatedCount(int shown, int total) {
    return 'Menampilkan $shown dari $total hasil';
  }

  @override
  String get searchNoResultsTitle => 'Tidak ada hasil ditemukan';

  @override
  String get searchNoResultsMessage =>
      'Coba kata lain dari terjemahan Indonesia, nama surah, atau teks Arab tanpa harakat.';

  @override
  String get bookmarksEmptyTitle => 'Belum ada bookmark';

  @override
  String get bookmarksEmptyMessage =>
      'Tekan lama pada ayat saat membaca untuk menandainya agar mudah dibuka lagi.';

  @override
  String get undoAction => 'Batal';

  @override
  String get deleteAction => 'Hapus';

  @override
  String bookmarkDeletedSnackbar(String surah, int ayah) {
    return 'Bookmark $surah:$ayah dihapus';
  }

  @override
  String get continueReadingTitle => 'Lanjut baca';

  @override
  String get continueReadingAction => 'Lanjutkan';

  @override
  String get prayerImsak => 'Imsak';

  @override
  String get prayerSubuh => 'Subuh';

  @override
  String get prayerTerbit => 'Terbit';

  @override
  String get prayerDhuha => 'Dhuha';

  @override
  String get prayerDzuhur => 'Dzuhur';

  @override
  String get prayerAshar => 'Ashar';

  @override
  String get prayerMaghrib => 'Maghrib';

  @override
  String get prayerIsya => 'Isya';

  @override
  String get nextPrayerLabel => 'Sholat berikutnya';

  @override
  String get nextPrayerBadge => 'Berikutnya';

  @override
  String countdownHoursMinutes(int hours, int minutes) {
    return 'Dalam $hours jam $minutes menit';
  }

  @override
  String countdownMinutesOnly(int minutes) {
    return 'Dalam $minutes menit';
  }

  @override
  String get countdownLessThanMinute => 'Kurang dari 1 menit lagi';

  @override
  String get shortcutsSectionTitle => 'Pintasan';

  @override
  String get shortcutQuran => 'Al-Quran';

  @override
  String get shortcutPrayer => 'Jadwal Sholat';

  @override
  String get shortcutQibla => 'Kiblat';

  @override
  String get shortcutTahlil => 'Tahlil';

  @override
  String get shortcutDoa => 'Doa';

  @override
  String get locationRationaleTitle => 'Atur lokasi jadwal sholat';

  @override
  String get locationRationaleMessage =>
      'Lokasi hanya dipakai di perangkat untuk menghitung jadwal sholat dan arah kiblat, tidak dikirim ke mana pun.';

  @override
  String get useGpsLocationAction => 'Gunakan GPS';

  @override
  String get updateLocationAction => 'Perbarui lokasi';

  @override
  String get chooseCityManualAction => 'Pilih kota manual';

  @override
  String get searchCityHint => 'Cari kota atau provinsi...';

  @override
  String locationUpdatedSnackbar(String city) {
    return 'Lokasi diperbarui ke $city';
  }

  @override
  String get locationDeniedMessage =>
      'Izin lokasi tidak diberikan. Anda tetap bisa memilih kota manual secara offline.';

  @override
  String get locationDisabledMessage =>
      'GPS perangkat tidak aktif. Aktifkan GPS atau pilih kota manual.';

  @override
  String get locationErrorMessage =>
      'Gagal membaca lokasi GPS. Silakan pilih kota manual.';

  @override
  String get monthlyScheduleAction => 'Jadwal bulanan';

  @override
  String get monthlyScheduleTitle => 'Jadwal Sholat Bulanan';

  @override
  String get manualCorrectionAction => 'Koreksi manual';

  @override
  String get manualCorrectionTitle => 'Koreksi Jadwal Sholat';

  @override
  String get madhabAsharLabel => 'Madzhab waktu Ashar';

  @override
  String get madhabSyafii => 'Syafi\'i (Bawaan)';

  @override
  String get madhabHanafi => 'Hanafi';

  @override
  String get minuteCorrectionSectionLabel =>
      'Penyesuaian per waktu (-10 s.d. +10 menit)';

  @override
  String minuteOffsetValue(String offset) {
    return '$offset mnt';
  }

  @override
  String get resetKemenagDefaultAction => 'Kembalikan ke bawaan Kemenag';

  @override
  String get kemenagStandardCaption =>
      'Standar Kemenag RI · Subuh -20°, Isya -18° · Ihtiyath +2 mnt';

  @override
  String get manualAdjustmentActiveNote => 'Koreksi manual aktif';

  @override
  String get prayerSettingsSectionTitle => 'Sholat & Kalender';

  @override
  String get activeLocationSettingLabel => 'Lokasi aktif';

  @override
  String get hijriCorrectionLabel => 'Koreksi tanggal Hijriah';

  @override
  String get hijriCorrectionHint =>
      'Geser -2 sampai +2 hari bila berbeda dengan kalender resmi.';

  @override
  String hijriOffsetDays(String offset) {
    return '$offset hari';
  }

  @override
  String get dateColumnLabel => 'Tgl';

  @override
  String get todayAction => 'Hari ini';

  @override
  String get previousMonthTooltip => 'Bulan sebelumnya';

  @override
  String get nextMonthTooltip => 'Bulan berikutnya';

  @override
  String get decreaseMinuteTooltip => 'Kurangi 1 menit';

  @override
  String get increaseMinuteTooltip => 'Tambah 1 menit';

  @override
  String get gpsBadgeLabel => 'GPS';

  @override
  String get manualCityBadgeLabel => 'Manual';

  @override
  String get prayerReminderSettingsTitle => 'Pengingat & Adzan';

  @override
  String get prayerReminderTooltip => 'Atur pengingat sholat';

  @override
  String get notificationModeOff => 'Mati';

  @override
  String get notificationModeSilent => 'Senyap';

  @override
  String get notificationModeDefault => 'Bunyi biasa';

  @override
  String get notificationModeAdzan => 'Suara adzan';

  @override
  String get notificationModeAdzanSubuhNote =>
      'Subuh memakai suara adzan Subuh tersendiri bila tersedia.';

  @override
  String get adzanAudioNotBundledNote =>
      'Rekaman suara adzan belum diisi; sementara memakai bunyi notifikasi bawaan.';

  @override
  String get leadTimeSectionLabel => 'Pengingat sebelum waktu sholat';

  @override
  String get leadTimeOnTime => 'Tepat waktu';

  @override
  String leadTimeMinutesBefore(int minutes) {
    return '$minutes mnt sebelumnya';
  }

  @override
  String get testNotificationAction => 'Tes notifikasi (10 detik)';

  @override
  String get testNotificationScheduledSnackbar =>
      'Tes notifikasi akan berbunyi 10 detik dari sekarang.';

  @override
  String get notificationPermissionRationaleTitle =>
      'Izinkan notifikasi pengingat sholat';

  @override
  String get notificationPermissionRationaleMessage =>
      'Nurani membutuhkan izin notifikasi agar pengingat dan suara adzan dapat berbunyi saat waktu sholat tiba.';

  @override
  String get allowNotificationAction => 'Izinkan notifikasi';

  @override
  String get notificationDeniedBannerTitle => 'Izin notifikasi belum aktif';

  @override
  String get notificationDeniedBannerMessage =>
      'Aktifkan izin notifikasi di pengaturan sistem agar pengingat sholat bisa muncul.';

  @override
  String get openSystemSettingsAction => 'Buka Pengaturan';

  @override
  String get exactAlarmWarningTitle => 'Alarm tepat waktu belum diizinkan';

  @override
  String get exactAlarmWarningMessage =>
      'Notifikasi memakai alarm tidak-tepat dan bisa sedikit terlambat saat HP tidur. Izinkan alarm tepat waktu di pengaturan sistem.';

  @override
  String get allowExactAlarmAction => 'Izinkan alarm tepat waktu';

  @override
  String get batteryOptimizationGuideTitle =>
      'Notifikasi telat di HP Xiaomi/Oppo/Vivo/Samsung?';

  @override
  String get batteryOptimizationGuideBody =>
      'Beberapa HP membatasi alarm saat layar mati. Buka Pengaturan HP → Aplikasi → Nurani → Baterai → pilih \"Tidak dibatasi\" (Unrestricted) dan aktifkan \"Mulai otomatis\" (Auto-start) bila tersedia.';

  @override
  String get batteryOptimizationGuideAction => 'Panduan optimasi baterai';

  @override
  String get closeAction => 'Tutup';

  @override
  String prayerReminderSummaryActive(int minutes) {
    return 'Aktif · $minutes mnt sebelum waktu';
  }

  @override
  String get prayerReminderSummaryOnTime => 'Aktif · tepat waktu';

  @override
  String get prayerReminderSummaryOff => 'Semua pengingat mati';

  @override
  String bellIconTooltip(String prayer) {
    return 'Atur pengingat $prayer';
  }

  @override
  String get ramadhanTitle => 'Ramadhan';

  @override
  String get shortcutRamadhan => 'Ramadhan';

  @override
  String ramadhanHomeBannerTitle(int year) {
    return 'Menu Khusus Ramadhan $year H';
  }

  @override
  String ramadhanHomeCountdownDays(int days) {
    return '$days hari lagi menuju Ramadhan · Imsakiyah & Pengingat';
  }

  @override
  String ramadhanHomeActiveDaySubtitle(int day, String maghrib, String tz) {
    return 'Hari ke-$day Ramadhan · Buka $maghrib $tz';
  }

  @override
  String get ramadhanTabImsakiyah => 'Imsakiyah';

  @override
  String get ramadhanTabReminders => 'Sahur & Buka';

  @override
  String get ramadhanTabGuides => 'Niat & Doa';

  @override
  String get ramadhanCountdownToImsak => 'Menuju Imsak';

  @override
  String get ramadhanCountdownToIftar => 'Menuju Buka Puasa (Maghrib)';

  @override
  String get ramadhanCountdownToTomorrowImsak => 'Menuju Imsak esok hari';

  @override
  String ramadhanDaysRemainingBadge(int days, int year) {
    return '$days hari menuju 1 Ramadhan $year H';
  }

  @override
  String ramadhanActiveDayBadge(int day, int year) {
    return 'Hari ke-$day Ramadhan $year H';
  }

  @override
  String get ramadhanDayColumnLabel => 'Ram.';

  @override
  String get ramadhanDateColumnLabel => 'Tanggal';

  @override
  String get ramadhanIftarColumnLabel => 'Buka';

  @override
  String ramadhanImsakiyahCaption(int year, String city, String tz) {
    return 'Jadwal Imsakiyah 1–30 Ramadhan $year H · $city ($tz) · Standar Kemenag RI';
  }

  @override
  String get sahurReminderTitle => 'Pengingat Sahur';

  @override
  String get sahurReminderSubtitle => 'Bunyikan pengingat sebelum waktu Imsak.';

  @override
  String sahurMinutesBeforeLabel(int minutes) {
    return '$minutes mnt sebelum Imsak';
  }

  @override
  String get iftarReminderTitle => 'Pengingat Berbuka Puasa';

  @override
  String get iftarReminderSubtitle =>
      'Bunyikan pengingat saat atau menjelang Maghrib.';

  @override
  String get iftarOnTimeLabel => 'Tepat waktu Maghrib';

  @override
  String iftarMinutesBeforeLabel(int minutes) {
    return '$minutes mnt sebelum Maghrib';
  }

  @override
  String get ramadhanReminderNote =>
      'Pengingat Sahur & Berbuka dijadwalkan lokal 7 hari ke depan dan otomatis diperbarui saat lokasi atau zona waktu berubah.';

  @override
  String get ramadhanDoaEmptyTitle => 'DATA BELUM DIISI';

  @override
  String get ramadhanDoaEmptyMessage =>
      'Teks niat puasa, doa berbuka, dan doa Ramadhan hanya dimuat dari file assets/data/ramadhan_doa.json yang sudah diperiksa manusia (wajib mencantumkan sumber hadits/kitab dan nama pemeriksa).';

  @override
  String doaSourceLabel(String source) {
    return 'Sumber: $source';
  }

  @override
  String doaReviewedByLabel(String reviewer) {
    return 'Diperiksa oleh: $reviewer';
  }

  @override
  String qiblaBearingLabel(String degrees) {
    return '$degrees° dari Utara sejati';
  }

  @override
  String qiblaDistanceLabel(String km) {
    return 'Jarak ke Ka\'bah ± $km km';
  }

  @override
  String get qiblaAlignedLabel => 'Menghadap arah Kiblat';

  @override
  String qiblaTurnRightLabel(int degrees) {
    return 'Putar $degrees° ke kanan';
  }

  @override
  String qiblaTurnLeftLabel(int degrees) {
    return 'Putar $degrees° ke kiri';
  }

  @override
  String get qiblaWaitingSensorLabel => 'Membaca sensor kompas...';

  @override
  String get qiblaAccuracyHigh => 'Akurasi sensor tinggi';

  @override
  String get qiblaAccuracyMedium => 'Akurasi sensor sedang';

  @override
  String get qiblaAccuracyLow => 'Akurasi sensor rendah — kalibrasi disarankan';

  @override
  String get qiblaAccuracyUnknown => 'Status akurasi belum terbaca';

  @override
  String get qiblaCalibrationTitle => 'Kalibrasi kompas';

  @override
  String get qiblaCalibrationHint =>
      'Gerakkan HP membentuk angka 8 di udara beberapa kali dan jauhkan dari benda logam atau magnet.';

  @override
  String get qiblaCalibrationTooltip => 'Petunjuk kalibrasi kompas';

  @override
  String get qiblaNoSensorTitle => 'Sensor kompas tidak tersedia';

  @override
  String qiblaNoSensorMessage(String degrees, String cardinal) {
    return 'Perangkat ini tidak memiliki sensor magnetometer. Gunakan sudut $degrees° ($cardinal) dari arah Utara sejati sebagai panduan arah kiblat.';
  }

  @override
  String get qiblaChangeLocationTooltip => 'Ubah lokasi';

  @override
  String get cardinalNorth => 'Utara';

  @override
  String get cardinalNorthEast => 'Timur Laut';

  @override
  String get cardinalEast => 'Timur';

  @override
  String get cardinalSouthEast => 'Tenggara';

  @override
  String get cardinalSouth => 'Selatan';

  @override
  String get cardinalSouthWest => 'Barat Daya';

  @override
  String get cardinalWest => 'Barat';

  @override
  String get cardinalNorthWest => 'Barat Laut';

  @override
  String get compassNorthShort => 'U';

  @override
  String get compassEastShort => 'T';

  @override
  String get compassSouthShort => 'S';

  @override
  String get compassWestShort => 'B';

  @override
  String get tahlilTocTooltip => 'Daftar isi tahlil';

  @override
  String get tahlilTocTitle => 'Daftar Isi Tahlil';

  @override
  String get tahlilGroupModeLabel => 'Mode baca bersama';

  @override
  String get tahlilGroupModeActiveHint =>
      'Huruf Arab ekstra besar aktif · layar tetap menyala';

  @override
  String get tahlilAlmarhumLabel => 'Nama almarhum/almarhumah (opsional)';

  @override
  String get tahlilAlmarhumHint =>
      'Contoh: Fulan bin Fulan — hanya disimpan lokal';

  @override
  String tahlilRepeatBadge(int count) {
    return '$count×';
  }

  @override
  String get tahlilEmptyTitle => 'DATA BELUM DIISI';

  @override
  String get tahlilEmptyMessage =>
      'Susunan bacaan tahlil hanya dimuat dari assets/data/tahlil.json yang sudah disusun dan diperiksa manusia (wajib kolom source & reviewed_by). Ayat Al-Quran di dalamnya diambil otomatis dari quran.db.';

  @override
  String get doaTabCategories => 'Kategori';

  @override
  String get doaTabFavorites => 'Favorit';

  @override
  String get doaSearchHint => 'Cari judul atau arti doa...';

  @override
  String get doaAllCategoriesChip => 'Semua kategori';

  @override
  String doaCategoryItemCount(int count) {
    return '$count doa';
  }

  @override
  String get doaEmptyTitle => 'DATA BELUM DIISI';

  @override
  String get doaEmptyMessage =>
      'Teks doa harian (termasuk Doa Ziarah Kubur) hanya dimuat dari assets/data/doa.json yang sudah diperiksa manusia. Entri tanpa source atau reviewed_by ditolak otomatis.';

  @override
  String doaCategoryEmptyMessage(String category) {
    return 'Belum ada entri terverifikasi di kategori $category. Tambahkan lewat assets/data/doa.json dengan kolom source dan reviewed_by.';
  }

  @override
  String get doaFavoritesEmptyTitle => 'Belum ada doa favorit';

  @override
  String get doaFavoritesEmptyMessage =>
      'Tekan ikon bintang pada doa untuk menyimpannya di daftar Favorit.';

  @override
  String get doaSearchNoResults =>
      'Tidak ada doa yang cocok dengan kata kunci tersebut.';

  @override
  String get doaFavoriteAddedSnackbar => 'Doa ditambahkan ke Favorit';

  @override
  String get doaFavoriteRemovedSnackbar => 'Doa dihapus dari Favorit';

  @override
  String get doaCopiedSnackbar => 'Doa beserta sumbernya disalin ke papan klip';

  @override
  String get doaToggleFavoriteTooltip => 'Tandai favorit';

  @override
  String get settingsPreviewTitle => 'Pratinjau ukuran huruf';

  @override
  String get settingsDataSectionTitle => 'Data lokal';

  @override
  String get clearBookmarksTitle => 'Hapus semua bookmark';

  @override
  String get clearBookmarksSubtitle =>
      'Menghapus seluruh tanda ayat Al-Quran di perangkat.';

  @override
  String get clearFavoriteDoasTitle => 'Hapus semua favorit doa';

  @override
  String get clearFavoriteDoasSubtitle =>
      'Menghapus seluruh daftar doa favorit di perangkat.';

  @override
  String get clearAudioDownloadsTitle => 'Hapus semua unduhan audio';

  @override
  String get clearAudioDownloadsSubtitle =>
      'Menghapus seluruh file murottal yang tersimpan offline.';

  @override
  String get confirmClearTitle => 'Konfirmasi hapus data';

  @override
  String get confirmClearBookmarksMessage =>
      'Semua bookmark ayat akan dihapus permanen dari perangkat ini. Lanjutkan?';

  @override
  String get confirmClearFavoriteDoasMessage =>
      'Semua doa favorit akan dihapus dari perangkat ini. Lanjutkan?';

  @override
  String get confirmClearAudioMessage =>
      'Semua file unduhan audio murottal akan dihapus dari perangkat ini. Lanjutkan?';

  @override
  String get bookmarksClearedSnackbar => 'Semua bookmark telah dihapus';

  @override
  String get favoriteDoasClearedSnackbar => 'Semua favorit doa telah dihapus';

  @override
  String get audioDownloadsClearedSnackbar =>
      'Semua unduhan audio telah dihapus';

  @override
  String get settingsAboutSectionTitle => 'Tentang aplikasi';

  @override
  String get aboutVersionLabel => 'Versi aplikasi';

  @override
  String get aboutSourcesTitle => 'Sumber data & lisensi';

  @override
  String get aboutSourceQuran =>
      'Teks Al-Quran: Tanzil Project (tanzil.net) — CC BY 3.0';

  @override
  String get aboutSourceTranslation =>
      'Terjemahan: Kementerian Agama RI (id.indonesian via tanzil.net)';

  @override
  String get aboutSourceFont =>
      'Font Al-Quran: Amiri Quran (SIL Open Font License 1.1)';

  @override
  String get aboutTashihTitle => 'Keterangan tashih LPMQ';

  @override
  String get aboutTashihValue =>
      'Belum bertanda tashih — pengajuan Surat Tanda Tashih LPMQ Kemenag RI disiapkan sebelum rilis publik.';

  @override
  String get aboutContactTitle => 'Kontak pengembang';

  @override
  String get aboutContactValue =>
      'hubungi pengembang melalui halaman rilis aplikasi Nurani';

  @override
  String get aboutPrivacyTitle => 'Kebijakan privasi';

  @override
  String get aboutPrivacySummary =>
      'Tanpa login, tanpa iklan, tanpa pelacak pihak ketiga. Lokasi hanya dipakai di perangkat untuk menghitung jadwal sholat dan arah kiblat, tidak pernah dikirim ke server mana pun.';

  @override
  String get viewFullPrivacyAction => 'Baca selengkapnya';

  @override
  String get onboardingSkipAction => 'Lewati';

  @override
  String get onboardingNextAction => 'Lanjut';

  @override
  String get onboardingStartAction => 'Mulai pakai Nurani';

  @override
  String onboardingStepCounter(int step, int total) {
    return 'Langkah $step dari $total';
  }

  @override
  String get onboardingWelcomeTitle => 'Selamat datang di Nurani';

  @override
  String get onboardingWelcomeBody =>
      'Al-Quran 30 juz, jadwal sholat standar Kemenag RI, arah kiblat, tahlil, dan doa harian — jalan offline, gratis, tanpa iklan, dan tanpa login.';

  @override
  String get onboardingLocationTitle => 'Jadwal sholat akurat di kota Anda';

  @override
  String get onboardingLocationBody =>
      'Lokasi hanya dipakai di perangkat ini untuk menghitung jadwal sholat dan arah kiblat, tidak pernah dikirim ke server mana pun. Anda juga bisa memilih kota manual.';

  @override
  String get onboardingLocationAction => 'Pilih kota sekarang';

  @override
  String get onboardingNotificationTitle => 'Pengingat sholat & adzan';

  @override
  String get onboardingNotificationBody =>
      'Aktifkan pengingat per waktu sholat sesuai kebutuhan Anda. Izin notifikasi hanya diminta ketika Anda mengaktifkannya.';

  @override
  String get onboardingNotificationAction => 'Atur pengingat sekarang';

  @override
  String get privacyPolicyPageTitle => 'Kebijakan Privasi';

  @override
  String get privacyPolicySubtitle =>
      'Komitmen privasi aplikasi Nurani — offline-first tanpa pelacak.';

  @override
  String get privacySectionNoTrackingTitle =>
      'Tanpa akun, tanpa iklan, tanpa pelacak';

  @override
  String get privacySectionNoTrackingBody =>
      'Nurani tidak memerlukan pendaftaran atau login, tidak menampilkan iklan, dan tidak memasang SDK analytics atau pelacak pihak ketiga.';

  @override
  String get privacySectionLocationTitle => 'Penggunaan lokasi';

  @override
  String get privacySectionLocationBody =>
      'Izin lokasi perkiraan (ACCESS_COARSE_LOCATION) hanya dipakai secara lokal di perangkat Anda untuk menghitung jadwal sholat dan sudut arah kiblat. Koordinat tidak pernah dikirim ke server mana pun. Anda selalu dapat memilih kota secara manual.';

  @override
  String get privacySectionLocalDataTitle => 'Penyimpanan data lokal';

  @override
  String get privacySectionLocalDataBody =>
      'Bookmark ayat, posisi terakhir dibaca, favorit doa, nama almarhum tahlil, dan preferensi tampilan disimpan sepenuhnya di penyimpanan lokal perangkat dan dapat dihapus kapan saja melalui Pengaturan > Data lokal.';

  @override
  String get privacySectionPermissionsTitle => 'Izin Android yang digunakan';

  @override
  String get privacySectionPermissionsBody =>
      '• Lokasi perkiraan (opsional): menghitung jadwal sholat dan kiblat secara offline.\n• Notifikasi & alarm terjadwal (opsional): membunyikan pengingat sholat tepat waktu.\n• Jalankan saat boot: menjadwalkan ulang pengingat setelah perangkat dimulai ulang.';

  @override
  String get privacySectionPublicUrlTitle => 'Halaman kebijakan privasi publik';

  @override
  String get privacySectionPublicUrlBody =>
      'Versi halaman web statis tersedia di berkas docs/privacy.html pada repositori rilis GitHub Nurani.';

  @override
  String semanticNextPrayerCard(String prayer, String time, String countdown) {
    return 'Waktu sholat berikutnya $prayer pukul $time, $countdown';
  }

  @override
  String semanticQiblaCompass(String degrees, String cardinal) {
    return 'Kompas kiblat. Sudut kiblat $degrees derajat arah $cardinal dari Utara sejati.';
  }

  @override
  String semanticSurahItem(
    int number,
    String name,
    String revelation,
    int ayahCount,
  ) {
    return 'Surah $number, $name, $revelation, $ayahCount ayat';
  }

  @override
  String semanticAyahItem(String surah, int ayah) {
    return 'Surah $surah ayat $ayah';
  }

  @override
  String semanticShortcutCard(String title) {
    return 'Pintasan $title';
  }

  @override
  String get audioSettingsSectionTitle => 'Audio Murottal';

  @override
  String get audioSelectQariTitle => 'Qari murottal';

  @override
  String get audioWifiOnlyTitle => 'Unduh hanya lewat Wi-Fi';

  @override
  String get audioWifiOnlySubtitle =>
      'Mencegah unduhan surah memakai paket data seluler.';

  @override
  String get audioManageDownloadsTitle => 'Kelola unduhan audio';

  @override
  String get audioManageDownloadsSubtitle =>
      'Lihat ukuran penyimpanan, hapus per surah atau semua.';

  @override
  String get audioDownloadsEmptyTitle => 'Belum ada surah yang diunduh';

  @override
  String get audioDownloadsEmptyMessage =>
      'Buka sebuah surah di Al-Quran lalu tekan ikon unduh agar bisa diputar penuh tanpa internet.';

  @override
  String audioTotalStorageLabel(String size) {
    return 'Total penyimpanan terpakai: $size';
  }

  @override
  String get audioDeleteAllAction => 'Hapus semua';

  @override
  String get audioDeleteSurahTooltip => 'Hapus unduhan surah';

  @override
  String audioSurahDownloadedLabel(int ayahs, String size) {
    return 'Tersimpan offline · $ayahs ayat · $size';
  }

  @override
  String get audioPlayFromAyahAction => 'Putar mulai ayat ini';

  @override
  String get audioPlaySurahTooltip => 'Putar murottal surah';

  @override
  String get audioDownloadSurahTooltip => 'Unduh murottal surah untuk offline';

  @override
  String get audioCancelDownloadTooltip => 'Batalkan unduhan surah';

  @override
  String get audioDownloadedBadge => 'Offline siap';

  @override
  String audioDownloadProgressLabel(int done, int total) {
    return 'Mengunduh $done/$total ayat...';
  }

  @override
  String audioDownloadSuccessSnackbar(String surah) {
    return 'Surah $surah selesai diunduh untuk diputar offline';
  }

  @override
  String get audioDownloadCancelledSnackbar => 'Unduhan audio dibatalkan';

  @override
  String get audioErrorOfflineNotDownloaded =>
      'Tidak ada koneksi internet dan surah ini belum diunduh. Unduh surah saat online untuk memutar offline.';

  @override
  String get audioErrorBackendNotConfigured =>
      'Server audio Quran Foundation belum dikonfigurasi pada build ini. Pasang URL Cloudflare Worker terlebih dahulu.';

  @override
  String get audioErrorWifiRequired =>
      'Unduhan ditahan karena opsi \"Unduh hanya lewat Wi-Fi\" sedang aktif.';

  @override
  String get audioErrorPlaybackFailed =>
      'Gagal memutar audio murottal. Periksa koneksi lalu coba lagi.';

  @override
  String get audioPlayTooltip => 'Putar';

  @override
  String get audioPauseTooltip => 'Jeda';

  @override
  String get audioStopTooltip => 'Hentikan pemutar';

  @override
  String get audioPrevAyahTooltip => 'Ayat sebelumnya';

  @override
  String get audioNextAyahTooltip => 'Ayat berikutnya';

  @override
  String get audioRepeatTooltip => 'Atur ulangan hafalan';

  @override
  String get audioRepeatSheetTitle => 'Mode Ulang Hafalan';

  @override
  String get audioRepeatPerAyahLabel => 'Ulang tiap ayat';

  @override
  String audioRepeatCountChip(int count) {
    return '$count×';
  }

  @override
  String get audioRepeatRangeLabel => 'Ulang rentang ayat (opsional)';

  @override
  String get audioRepeatStartLabel => 'Dari ayat';

  @override
  String get audioRepeatEndLabel => 'Sampai ayat';

  @override
  String get audioRepeatApplyAction => 'Terapkan';

  @override
  String get audioRepeatClearRangeAction => 'Hapus rentang';

  @override
  String audioRepeatRangeActiveBadge(int start, int end) {
    return 'Rentang $start–$end';
  }

  @override
  String get audioOfflineModeBadge => 'Offline';

  @override
  String audioNowPlayingLabel(String surah, int ayah, int total) {
    return '$surah · Ayat $ayah/$total';
  }

  @override
  String aboutSourceAudio(String qari) {
    return 'Audio murottal: Quran Foundation (quran.com) · Qari: $qari';
  }
}
