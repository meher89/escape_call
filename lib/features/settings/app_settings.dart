import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../call_setup/ringtone_option.dart';

abstract final class SettingsKeys {
  static const darkMode = 'dark_mode';
  static const defaultRingtonePath = 'default_ringtone_path';
  static const localeCode = 'locale_code';
}

/// Local app preferences (no account / cloud).
class AppSettings {
  const AppSettings({
    required this.darkMode,
    required this.defaultRingtonePath,
    this.localeCode,
  });

  final bool darkMode;
  final String defaultRingtonePath;

  /// `null` = follow system; otherwise `en` / `fr` / `ar`.
  final String? localeCode;

  ThemeMode get themeMode => darkMode ? ThemeMode.dark : ThemeMode.light;

  Locale? get locale {
    final code = localeCode;
    if (code == null || code.isEmpty) return null;
    return Locale(code);
  }

  AppSettings copyWith({
    bool? darkMode,
    String? defaultRingtonePath,
    String? localeCode,
    bool clearLocale = false,
  }) {
    return AppSettings(
      darkMode: darkMode ?? this.darkMode,
      defaultRingtonePath: defaultRingtonePath ?? this.defaultRingtonePath,
      localeCode: clearLocale ? null : (localeCode ?? this.localeCode),
    );
  }

  static AppSettings fromBox(Box box) {
    final rawLocale = box.get(SettingsKeys.localeCode) as String?;
    return AppSettings(
      darkMode: box.get(SettingsKeys.darkMode, defaultValue: false) as bool,
      defaultRingtonePath: box.get(
        SettingsKeys.defaultRingtonePath,
        defaultValue: RingtoneOption.bundled.first.path,
      ) as String,
      localeCode: (rawLocale == null || rawLocale.isEmpty) ? null : rawLocale,
    );
  }
}

class AppSettingsController extends Notifier<AppSettings> {
  Box get _box => ref.read(settingsBoxProvider);

  @override
  AppSettings build() => AppSettings.fromBox(_box);

  Future<void> setDarkMode(bool enabled) async {
    await _box.put(SettingsKeys.darkMode, enabled);
    state = state.copyWith(darkMode: enabled);
  }

  Future<void> setDefaultRingtonePath(String path) async {
    await _box.put(SettingsKeys.defaultRingtonePath, path);
    state = state.copyWith(defaultRingtonePath: path);
  }

  /// Pass `null` to follow the device language.
  Future<void> setLocaleCode(String? code) async {
    if (code == null || code.isEmpty) {
      await _box.delete(SettingsKeys.localeCode);
      state = state.copyWith(clearLocale: true);
    } else {
      await _box.put(SettingsKeys.localeCode, code);
      state = state.copyWith(localeCode: code);
    }
  }
}

final settingsBoxProvider = Provider<Box>((ref) {
  throw UnimplementedError(
    'settingsBoxProvider must be overridden after Hive.openBox',
  );
});

final appSettingsProvider =
    NotifierProvider<AppSettingsController, AppSettings>(
  AppSettingsController.new,
);
