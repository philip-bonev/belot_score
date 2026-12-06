// Copyright 2026 Philip Bonev
// SPDX-License-Identifier: Apache-2.0

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:belot_score/l10n/app_localizations.dart';
import 'package:belot_score/settings_bloc.dart';

/// Lets the user choose the theme and the language of the app; both can also
/// follow the device settings.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Widget _buildChoice({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return ListTile(
      title: Text(label),
      trailing: selected ? const Icon(Icons.check) : null,
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsBloc>();
    final localizations = AppLocalizations.of(context)!;
    final sectionStyle = Theme.of(context).textTheme.titleMedium;

    return Scaffold(
      appBar: AppBar(title: Text(localizations.settingsTitle)),
      body: ListView(
        children: [
          ListTile(title: Text(localizations.settingsTheme, style: sectionStyle)),
          _buildChoice(
            label: localizations.settingsThemeAuto,
            selected: settings.themeMode == ThemeMode.system,
            onTap: () => settings.setThemeMode(ThemeMode.system),
          ),
          _buildChoice(
            label: localizations.settingsThemeDark,
            selected: settings.themeMode == ThemeMode.dark,
            onTap: () => settings.setThemeMode(ThemeMode.dark),
          ),
          _buildChoice(
            label: localizations.settingsThemeLight,
            selected: settings.themeMode == ThemeMode.light,
            onTap: () => settings.setThemeMode(ThemeMode.light),
          ),
          const Divider(),
          ListTile(
              title:
                  Text(localizations.settingsLanguage, style: sectionStyle)),
          _buildChoice(
            label: localizations.settingsLanguageAuto,
            selected: settings.locale == null,
            onTap: () => settings.setLocale(null),
          ),
          _buildChoice(
            label: localizations.settingsLanguageEnglish,
            selected: settings.locale?.languageCode == 'en',
            onTap: () => settings.setLocale(const Locale('en')),
          ),
          _buildChoice(
            label: localizations.settingsLanguageBulgarian,
            selected: settings.locale?.languageCode == 'bg',
            onTap: () => settings.setLocale(const Locale('bg')),
          ),
        ],
      ),
    );
  }
}
