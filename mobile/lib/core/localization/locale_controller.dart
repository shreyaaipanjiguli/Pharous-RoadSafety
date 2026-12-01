import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleController {
  LocaleController._();

  static const String _storageKey = 'pharos_app_locale';

  static const List<Locale> supportedLocales = [
    Locale('en'),
    Locale('kn'),
    Locale('hi'),
  ];

  static final ValueNotifier<Locale> localeNotifier =
      ValueNotifier<Locale>(const Locale('en'));

  static Locale get currentLocale => localeNotifier.value;

  static Future<void> load() async {
    final preferences = await SharedPreferences.getInstance();
    final savedCode = preferences.getString(_storageKey);

    final savedLocale = supportedLocales.where(
      (locale) => locale.languageCode == savedCode,
    );

    localeNotifier.value =
        savedLocale.isNotEmpty ? savedLocale.first : const Locale('en');
  }

  static Future<void> setLocale(Locale locale) async {
    final isSupported = supportedLocales.any(
      (supported) => supported.languageCode == locale.languageCode,
    );

    if (!isSupported) {
      throw ArgumentError.value(
          locale, 'locale', 'Unsupported Pharos language');
    }

    if (localeNotifier.value.languageCode == locale.languageCode) {
      return;
    }

    // Update immediately; persist the user's choice.
    localeNotifier.value = locale;

    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_storageKey, locale.languageCode);
  }

  static Future<void> setLanguageCode(String languageCode) {
    return setLocale(Locale(languageCode));
  }
}
