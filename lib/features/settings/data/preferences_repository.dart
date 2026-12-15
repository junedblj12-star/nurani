import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:nurani/core/location/city_model.dart';
import 'package:nurani/core/notifications/notification_models.dart';
import 'package:nurani/features/audio/domain/audio_models.dart';
import 'package:nurani/features/prayer/domain/prayer_calculator.dart';
import 'package:nurani/features/quran/domain/quran_models.dart';
import 'package:nurani/features/ramadhan/domain/ramadhan_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Penyimpanan pengaturan kecil lokal lewat `SharedPreferences`.
class PreferencesRepository {
  PreferencesRepository(this._prefs);

  final SharedPreferences _prefs;

  static const String _keyThemeMode = 'theme_mode';
  static const String _keyArabicFontLevel = 'arabic_font_level';
  static const String _keyTranslationFontLevel = 'translation_font_level';
  static const String _keyShowTransliteration = 'show_transliteration';
  static const String _keySavedLocation = 'saved_location_json';
  static const String _keyLocationPromptSeen = 'location_prompt_seen';
  static const String _keyPrayerSettings = 'prayer_settings_json';
  static const String _keyPrayerNotificationSettings =
      'prayer_notification_settings_json';
  static const String _keyRamadhanReminderSettings =
      'ramadhan_reminder_settings_json';
  static const String _keyTahlilAlmarhumName = 'tahlil_almarhum_name';
  static const String _keyOnboardingCompleted = 'onboarding_completed';
  static const String _keyAudioPreferences = 'audio_preferences_json';

  ThemeMode loadThemeMode() {
    final raw = _prefs.getString(_keyThemeMode);
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await _prefs.setString(_keyThemeMode, value);
  }

  ReadingPreferences loadReadingPreferences() {
    return ReadingPreferences(
      arabicFontLevel:
          _prefs.getInt(_keyArabicFontLevel) ?? ReadingPreferences.defaultLevel,
      translationFontLevel: _prefs.getInt(_keyTranslationFontLevel) ??
          ReadingPreferences.defaultLevel,
      showTransliteration: _prefs.getBool(_keyShowTransliteration) ?? true,
    );
  }

  Future<void> saveReadingPreferences(ReadingPreferences prefs) async {
    await _prefs.setInt(_keyArabicFontLevel, prefs.arabicFontLevel);
    await _prefs.setInt(_keyTranslationFontLevel, prefs.translationFontLevel);
    await _prefs.setBool(_keyShowTransliteration, prefs.showTransliteration);
  }

  SavedLocation? loadSavedLocation() {
    final raw = _prefs.getString(_keySavedLocation);
    if (raw == null || raw.isEmpty) return null;
    try {
      return SavedLocation.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveLocation(SavedLocation location) async {
    await _prefs.setString(_keySavedLocation, jsonEncode(location.toJson()));
    await _prefs.setBool(_keyLocationPromptSeen, true);
  }

  bool loadLocationPromptSeen() {
    return _prefs.getBool(_keyLocationPromptSeen) ?? false;
  }

  Future<void> markLocationPromptSeen() async {
    await _prefs.setBool(_keyLocationPromptSeen, true);
  }

  PrayerCalculationSettings loadPrayerSettings() {
    final raw = _prefs.getString(_keyPrayerSettings);
    if (raw == null || raw.isEmpty) {
      return PrayerCalculationSettings.kemenagDefault;
    }
    try {
      return PrayerCalculationSettings.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } catch (_) {
      return PrayerCalculationSettings.kemenagDefault;
    }
  }

  Future<void> savePrayerSettings(PrayerCalculationSettings settings) async {
    await _prefs.setString(_keyPrayerSettings, jsonEncode(settings.toJson()));
  }

  PrayerNotificationSettings loadPrayerNotificationSettings() {
    final raw = _prefs.getString(_keyPrayerNotificationSettings);
    if (raw == null || raw.isEmpty) {
      return const PrayerNotificationSettings();
    }
    try {
      return PrayerNotificationSettings.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } catch (_) {
      return const PrayerNotificationSettings();
    }
  }

  Future<void> savePrayerNotificationSettings(
    PrayerNotificationSettings settings,
  ) async {
    await _prefs.setString(
      _keyPrayerNotificationSettings,
      jsonEncode(settings.toJson()),
    );
  }

  RamadhanReminderSettings loadRamadhanReminderSettings() {
    final raw = _prefs.getString(_keyRamadhanReminderSettings);
    if (raw == null || raw.isEmpty) {
      return const RamadhanReminderSettings();
    }
    try {
      return RamadhanReminderSettings.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } catch (_) {
      return const RamadhanReminderSettings();
    }
  }

  Future<void> saveRamadhanReminderSettings(
    RamadhanReminderSettings settings,
  ) async {
    await _prefs.setString(
      _keyRamadhanReminderSettings,
      jsonEncode(settings.toJson()),
    );
  }

  String loadTahlilAlmarhumName() {
    return _prefs.getString(_keyTahlilAlmarhumName) ?? '';
  }

  Future<void> saveTahlilAlmarhumName(String name) async {
    await _prefs.setString(_keyTahlilAlmarhumName, name.trim());
  }

  bool loadOnboardingCompleted() {
    return _prefs.getBool(_keyOnboardingCompleted) ?? false;
  }

  Future<void> saveOnboardingCompleted(bool completed) async {
    await _prefs.setBool(_keyOnboardingCompleted, completed);
  }

  AudioPreferences loadAudioPreferences() {
    final raw = _prefs.getString(_keyAudioPreferences);
    if (raw == null || raw.isEmpty) {
      return const AudioPreferences();
    }
    try {
      return AudioPreferences.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } catch (_) {
      return const AudioPreferences();
    }
  }

  Future<void> saveAudioPreferences(AudioPreferences audioPrefs) async {
    await _prefs.setString(
      _keyAudioPreferences,
      jsonEncode(audioPrefs.toJson()),
    );
  }
}
