import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../call_setup/ringtone_option.dart';

abstract final class SettingsKeys {
  static const darkMode = 'dark_mode';
  static const defaultRingtonePath = 'default_ringtone_path';
}

/// Local app preferences (no account / cloud).
class AppSettings {
  const AppSettings({
    required this.darkMode,
    required this.defaultRingtonePath,
  });

  final bool darkMode;
  final String defaultRingtonePath;

  ThemeMode get themeMode => darkMode ? ThemeMode.dark : ThemeMode.light;

  AppSettings copyWith({
    bool? darkMode,
    String? defaultRingtonePath,
  }) {
    return AppSettings(
      darkMode: darkMode ?? this.darkMode,
      defaultRingtonePath: defaultRingtonePath ?? this.defaultRingtonePath,
    );
  }

  static AppSettings fromBox(Box box) {
    return AppSettings(
      darkMode: box.get(SettingsKeys.darkMode, defaultValue: false) as bool,
      defaultRingtonePath: box.get(
        SettingsKeys.defaultRingtonePath,
        defaultValue: RingtoneOption.bundled.first.path,
      ) as String,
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
