/// Model domain murni untuk modul Audio Murottal (Q-08).
/// Tidak memiliki ketergantungan Flutter maupun kredensial rahasia apa pun.
library;

/// Qari bawaan — dapat diganti pemilik proyek lewat satu konstanta ini
/// sebelum rilis (PRD Q-08).
const int kDefaultQariId = 7;

/// URL backend Cloudflare Worker (disetel lewat `--dart-define=NURANI_AUDIO_BACKEND_URL=...`).
/// Tidak pernah menyimpan client secret Quran Foundation.
const String kDefaultAudioBackendUrl = String.fromEnvironment(
  'NURANI_AUDIO_BACKEND_URL',
  defaultValue: '',
);

const String kDefaultAudioSourceName = 'Quran Foundation';

class QariInfo {
  const QariInfo({
    required this.id,
    required this.name,
    required this.style,
  });

  final int id;
  final String name;
  final String style;
}

/// Daftar qari pilihan (minimal 3 qari sesuai PRD; bawaan Mishary Rashid Alafasy).
const List<QariInfo> kSupportedQaris = [
  QariInfo(
    id: 7,
    name: 'Mishary Rashid Alafasy',
    style: 'Murattal',
  ),
  QariInfo(
    id: 2,
    name: 'Abdul Basit Abdus Samad',
    style: 'Murattal',
  ),
  QariInfo(
    id: 6,
    name: 'Mahmoud Khalil Al-Husary',
    style: 'Murattal',
  ),
  QariInfo(
    id: 3,
    name: 'Abdurrahman As-Sudais',
    style: 'Murattal',
  ),
];

QariInfo qariById(int id) {
  return kSupportedQaris.firstWhere(
    (q) => q.id == id,
    orElse: () => kSupportedQaris.first,
  );
}

class AudioPreferences {
  const AudioPreferences({
    this.qariId = kDefaultQariId,
    this.wifiOnlyDownload = true,
  });

  final int qariId;

  /// Opsi "Unduh hanya lewat Wi-Fi" menyala secara bawaan (PRD Q-08).
  final bool wifiOnlyDownload;

  QariInfo get qari => qariById(qariId);

  AudioPreferences copyWith({
    int? qariId,
    bool? wifiOnlyDownload,
  }) {
    return AudioPreferences(
      qariId: qariId ?? this.qariId,
      wifiOnlyDownload: wifiOnlyDownload ?? this.wifiOnlyDownload,
    );
  }

  Map<String, dynamic> toJson() => {
        'qari_id': qariId,
        'wifi_only_download': wifiOnlyDownload,
      };

  factory AudioPreferences.fromJson(Map<String, dynamic> json) {
    return AudioPreferences(
      qariId: (json['qari_id'] as num?)?.toInt() ?? kDefaultQariId,
      wifiOnlyDownload: (json['wifi_only_download'] as bool?) ?? true,
    );
  }
}

class AyahAudioEntry {
  const AyahAudioEntry({
    required this.ayahNumber,
    required this.verseKey,
    required this.url,
  });

  factory AyahAudioEntry.fromJson(Map<String, dynamic> json) {
    return AyahAudioEntry(
      ayahNumber: (json['ayah_number'] as num).toInt(),
      verseKey: (json['verse_key'] as String?) ?? '',
      url: (json['url'] as String?) ?? '',
    );
  }

  final int ayahNumber;
  final String verseKey;
  final String url;

  Map<String, dynamic> toJson() => {
        'ayah_number': ayahNumber,
        'verse_key': verseKey,
        'url': url,
      };
}

class SurahAudioManifest {
  const SurahAudioManifest({
    required this.qariId,
    required this.qariName,
    required this.surahId,
    required this.sourceName,
    required this.ayahs,
  });

  factory SurahAudioManifest.fromJson(Map<String, dynamic> json) {
    final rawAyahs = (json['ayahs'] as List<dynamic>?) ?? const [];
    final ayahs = rawAyahs
        .map((e) => AyahAudioEntry.fromJson(e as Map<String, dynamic>))
        .toList(growable: false)
      ..sort((a, b) => a.ayahNumber.compareTo(b.ayahNumber));
    final qariId = (json['qari_id'] as num?)?.toInt() ?? kDefaultQariId;
    return SurahAudioManifest(
      qariId: qariId,
      qariName: (json['qari_name'] as String?) ?? qariById(qariId).name,
      surahId: (json['surah_id'] as num).toInt(),
      sourceName: (json['source_name'] as String?) ?? kDefaultAudioSourceName,
      ayahs: ayahs,
    );
  }

  final int qariId;
  final String qariName;
  final int surahId;
  final String sourceName;
  final List<AyahAudioEntry> ayahs;

  AyahAudioEntry? entryForAyah(int ayahNumber) {
    for (final a in ayahs) {
      if (a.ayahNumber == ayahNumber) return a;
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
        'qari_id': qariId,
        'qari_name': qariName,
        'surah_id': surahId,
        'source_name': sourceName,
        'ayahs': ayahs.map((a) => a.toJson()).toList(growable: false),
      };
}

/// Mode ulang untuk hafalan: ulang 1 ayat (1, 3, 5, atau 7 kali) dan/atau
/// ulang rentang ayat (`rangeStartAyah..rangeEndAyah`).
class AudioRepeatConfig {
  const AudioRepeatConfig({
    this.ayahRepeatCount = 1,
    this.rangeStartAyah,
    this.rangeEndAyah,
  });

  static const List<int> allowedAyahRepeatCounts = [1, 3, 5, 7];

  final int ayahRepeatCount;
  final int? rangeStartAyah;
  final int? rangeEndAyah;

  bool get hasRange =>
      rangeStartAyah != null &&
      rangeEndAyah != null &&
      rangeStartAyah! >= 1 &&
      rangeEndAyah! >= rangeStartAyah!;

  AudioRepeatConfig copyWith({
    int? ayahRepeatCount,
    int? rangeStartAyah,
    int? rangeEndAyah,
    bool clearRange = false,
  }) {
    final nextCount = ayahRepeatCount ?? this.ayahRepeatCount;
    return AudioRepeatConfig(
      ayahRepeatCount: allowedAyahRepeatCounts.contains(nextCount)
          ? nextCount
          : this.ayahRepeatCount,
      rangeStartAyah: clearRange ? null : (rangeStartAyah ?? this.rangeStartAyah),
      rangeEndAyah: clearRange ? null : (rangeEndAyah ?? this.rangeEndAyah),
    );
  }
}

class NextPlaybackStep {
  const NextPlaybackStep({
    required this.shouldStop,
    this.nextAyah,
    this.nextRepeatIndex = 1,
  });

  final bool shouldStop;
  final int? nextAyah;
  final int nextRepeatIndex;
}

/// Menghitung langkah putar berikutnya saat sebuah ayat selesai diputar:
/// 1. Jika belum mencapai `ayahRepeatCount`, ulangi ayat yang sama.
/// 2. Jika mode rentang aktif dan berada di `rangeEndAyah`, kembali ke `rangeStartAyah`.
/// 3. Jika belum akhir surah, lanjut ke `currentAyah + 1`.
/// 4. Jika sudah akhir surah, berhenti (`shouldStop = true`).
NextPlaybackStep computeNextPlaybackStep({
  required int currentAyah,
  required int totalAyahs,
  required int currentRepeatIndex,
  required AudioRepeatConfig repeatConfig,
}) {
  if (currentRepeatIndex < repeatConfig.ayahRepeatCount) {
    return NextPlaybackStep(
      shouldStop: false,
      nextAyah: currentAyah,
      nextRepeatIndex: currentRepeatIndex + 1,
    );
  }

  if (repeatConfig.hasRange) {
    final start = repeatConfig.rangeStartAyah!.clamp(1, totalAyahs);
    final end = repeatConfig.rangeEndAyah!.clamp(start, totalAyahs);
    if (currentAyah >= end) {
      return NextPlaybackStep(
        shouldStop: false,
        nextAyah: start,
        nextRepeatIndex: 1,
      );
    }
    return NextPlaybackStep(
      shouldStop: false,
      nextAyah: currentAyah + 1,
      nextRepeatIndex: 1,
    );
  }

  if (currentAyah < totalAyahs) {
    return NextPlaybackStep(
      shouldStop: false,
      nextAyah: currentAyah + 1,
      nextRepeatIndex: 1,
    );
  }

  return const NextPlaybackStep(shouldStop: true);
}

enum AudioPlaybackStatus {
  idle,
  loading,
  playing,
  paused,
  error,
}

enum AudioPlaybackErrorCode {
  offlineNotDownloaded,
  backendNotConfigured,
  wifiRequiredForDownload,
  playbackFailed,
}

class AudioPlaybackState {
  const AudioPlaybackState({
    this.status = AudioPlaybackStatus.idle,
    this.surahId,
    this.surahName,
    this.currentAyah,
    this.totalAyahs,
    this.qari = const QariInfo(
      id: kDefaultQariId,
      name: 'Mishary Rashid Alafasy',
      style: 'Murattal',
    ),
    this.sourceName = kDefaultAudioSourceName,
    this.repeatConfig = const AudioRepeatConfig(),
    this.currentRepeatIndex = 1,
    this.isPlayingOfflineFile = false,
    this.errorCode,
  });

  final AudioPlaybackStatus status;
  final int? surahId;
  final String? surahName;
  final int? currentAyah;
  final int? totalAyahs;
  final QariInfo qari;
  final String sourceName;
  final AudioRepeatConfig repeatConfig;
  final int currentRepeatIndex;
  final bool isPlayingOfflineFile;
  final AudioPlaybackErrorCode? errorCode;

  bool get isVisible => status != AudioPlaybackStatus.idle && surahId != null;
  bool get isPlaying => status == AudioPlaybackStatus.playing;

  /// Atribusi wajib sesuai PRD: `"Qari: [nama] · Sumber: [nama sumber]"`.
  String get attributionLabel => 'Qari: ${qari.name} · Sumber: $sourceName';

  AudioPlaybackState copyWith({
    AudioPlaybackStatus? status,
    int? surahId,
    String? surahName,
    int? currentAyah,
    int? totalAyahs,
    QariInfo? qari,
    String? sourceName,
    AudioRepeatConfig? repeatConfig,
    int? currentRepeatIndex,
    bool? isPlayingOfflineFile,
    AudioPlaybackErrorCode? errorCode,
    bool clearError = false,
  }) {
    return AudioPlaybackState(
      status: status ?? this.status,
      surahId: surahId ?? this.surahId,
      surahName: surahName ?? this.surahName,
      currentAyah: currentAyah ?? this.currentAyah,
      totalAyahs: totalAyahs ?? this.totalAyahs,
      qari: qari ?? this.qari,
      sourceName: sourceName ?? this.sourceName,
      repeatConfig: repeatConfig ?? this.repeatConfig,
      currentRepeatIndex: currentRepeatIndex ?? this.currentRepeatIndex,
      isPlayingOfflineFile: isPlayingOfflineFile ?? this.isPlayingOfflineFile,
      errorCode: clearError ? null : (errorCode ?? this.errorCode),
    );
  }
}

class SurahDownloadProgress {
  const SurahDownloadProgress({
    required this.qariId,
    required this.surahId,
    required this.completedAyahs,
    required this.totalAyahs,
  });

  final int qariId;
  final int surahId;
  final int completedAyahs;
  final int totalAyahs;

  double get fraction =>
      totalAyahs <= 0 ? 0 : (completedAyahs / totalAyahs).clamp(0.0, 1.0);
}

class DownloadedSurahInfo {
  const DownloadedSurahInfo({
    required this.qariId,
    required this.surahId,
    required this.ayahCount,
    required this.totalBytes,
  });

  final int qariId;
  final int surahId;
  final int ayahCount;
  final int totalBytes;
}

String formatAudioByteSize(int bytes) {
  if (bytes < 1024) return '$bytes B';
  final kb = bytes / 1024;
  if (kb < 1024) return '${kb.toStringAsFixed(1)} KB';
  final mb = kb / 1024;
  return '${mb.toStringAsFixed(1)} MB';
}
