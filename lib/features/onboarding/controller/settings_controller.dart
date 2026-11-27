import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/l10n/app_localizations.dart';

class Settings {
  const Settings({required this.locale, required this.languageChosen});

  final String locale;
  final bool languageChosen;

  Settings copyWith({String? locale, bool? languageChosen}) => Settings(
        locale: locale ?? this.locale,
        languageChosen: languageChosen ?? this.languageChosen,
      );
}

final settingsProvider = AsyncNotifierProvider<SettingsController, Settings>(SettingsController.new);

class SettingsController extends AsyncNotifier<Settings> {
  static const _localeKey = 'locale';
  static const _chosenKey = 'languageChosen';

  @override
  Future<Settings> build() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_localeKey);
    // A stale/corrupt stored code would make STT/TTS silently fall back to Hindi: re-ask instead.
    final supported = AppLocalizations.supportedLocales.any((l) => l.languageCode == stored);
    return Settings(
      locale: supported ? stored! : 'hi',
      languageChosen: supported && (prefs.getBool(_chosenKey) ?? false),
    );
  }

  Future<void> preview(String locale) async {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(locale: locale));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localeKey, locale);
  }

  Future<void> confirmLanguage(String locale) async {
    state = AsyncData(Settings(locale: locale, languageChosen: true));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localeKey, locale);
    await prefs.setBool(_chosenKey, true);
  }
}
