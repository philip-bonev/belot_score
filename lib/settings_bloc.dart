// Copyright 2026 Philip Bonev
// SPDX-License-Identifier: Apache-2.0

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Box holding the user's app preferences.
const String settingsBoxName = 'settingsBox';

const String _themeModeKey = 'themeMode';
const String _localeKey = 'locale';

/// Theme and language choices of the user, persisted in a Hive box.
class SettingsBloc with ChangeNotifier {
  SettingsBloc({Box? settingsBox}) {
    _settingsBox = settingsBox ?? Hive.box(settingsBoxName);
  }

  late Box _settingsBox;

  /// How the app picks its colors; [ThemeMode.system] follows the device.
  ThemeMode get themeMode {
    final storedName = _settingsBox.get(_themeModeKey) as String?;
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == storedName,
      orElse: () => ThemeMode.system,
    );
  }

  /// The language to use; null follows the device language.
  Locale? get locale {
    final storedCode = _settingsBox.get(_localeKey) as String?;
    return storedCode == null ? null : Locale(storedCode);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _settingsBox.put(_themeModeKey, mode.name);
    notifyListeners();
  }

  /// Pass null to follow the device language again.
  Future<void> setLocale(Locale? newLocale) async {
    if (newLocale == null) {
      await _settingsBox.delete(_localeKey);
    } else {
      await _settingsBox.put(_localeKey, newLocale.languageCode);
    }
    notifyListeners();
  }
}
