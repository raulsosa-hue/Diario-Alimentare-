import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app_locale.dart';

/// Null means use Italian. Saved diaries use independent canonical values.
class AppLanguagePreferences {
  const AppLanguagePreferences(this.prefs);
  final SharedPreferences prefs;
  static const _key = 'mi_ascolto_app_language';

  Locale? get override => AppLocale.supported.where((locale) => locale.languageCode == prefs.getString(_key)).firstOrNull;

  Future<void> save(Locale? locale) async {
    if (locale == null) {
      await prefs.remove(_key);
    } else {
      await prefs.setString(_key, locale.languageCode);
    }
  }
}
