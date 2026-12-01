import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _localeKey = 'app_locale';

/// Locale persistence (Arabic/English/System) backed by SharedPreferences.
/// Hand-written Notifier equivalent of the RoidNet settings template
/// (@riverpod codegen is impractical on the local 2GB build box; the public
/// API — localeStateProvider / .notifier — is identical).
class LocaleState extends Notifier<Locale?> {
  @override
  Locale? build() {
    _load();
    return null;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_localeKey);
    state = code == null ? null : Locale(code);
  }

  Future<void> setLocale(Locale? locale) async {
    final prefs = await SharedPreferences.getInstance();
    if (locale == null) {
      await prefs.remove(_localeKey);
      state = null;
    } else {
      await prefs.setString(_localeKey, locale.languageCode);
      state = locale;
    }
  }
}

final localeStateProvider = NotifierProvider<LocaleState, Locale?>(
  LocaleState.new,
);
