import 'package:flutter/material.dart';
import '../../constants/constants/constants.dart';
import '../../constants/di/dependency_injection.dart';
import '../storage/local/app_settings_prefs.dart';

LocaleSettings localeSettings = LocaleSettings();

class LocaleSettings {
  final AppSettingsPrefs settingsPrefs;

  LocaleSettings() : settingsPrefs = instance<AppSettingsPrefs>();

  /// All locales the app can load (includes Urdu for partner providers).
  static const Map<String, String> languages = {
    Constants.english: Constants.englishName,
    Constants.arabic: Constants.arabicName,
    Constants.urdu: Constants.urduName,
  };

  /// Tailor / partner: English, Arabic, Urdu.
  static const Map<String, String> tailorLanguages = {
    Constants.english: Constants.englishName,
    Constants.arabic: Constants.arabicName,
    Constants.urdu: Constants.urduName,
  };

  /// Customer / visitor: English, Arabic only — Urdu removed.
  static const Map<String, String> visitorLanguages = {
    Constants.english: Constants.englishName,
    Constants.arabic: Constants.arabicName,
  };

  List<Locale> get locales => languages.keys.map((e) => Locale(e)).toList();

  Locale get defaultLocale => Locale(settingsPrefs.getLocale());
}
