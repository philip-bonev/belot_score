// Copyright 2026 Philip Bonev
// SPDX-License-Identifier: Apache-2.0

import 'package:flutter/material.dart';
import 'package:belot_score/l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:belot_score/homepage.dart';
import 'package:belot_score/game.dart';
import 'package:belot_score/game_session.dart';
import 'package:belot_score/score.dart';
import 'package:belot_score/gamesbloc.dart';
import 'package:belot_score/settings_bloc.dart';
import 'package:belot_score/error_app.dart';

void main() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();

    await Hive.initFlutter();
    Hive.registerAdapter(ScoreAdapter());
    Hive.registerAdapter(GameAdapter());
    Hive.registerAdapter(GameSessionAdapter());
    final legacyScoreBox = await Hive.openBox<Score>(scoreBoxName);
    final sessionBox = await Hive.openBox<GameSession>(sessionBoxName);
    final settingsBox = await Hive.openBox(settingsBoxName);
    await migrateLegacyScores(legacyScoreBox, sessionBox);

    runApp(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
              create: (context) => GamesBloc(sessionBox: sessionBox)),
          ChangeNotifierProvider(
              create: (context) => SettingsBloc(settingsBox: settingsBox)),
        ],
        child: const MyApp(),
      ),
    );
  } catch (e, stackTrace) {
    // ignore: avoid_print
    print('Error during app initialization: $e');
    // ignore: avoid_print
    print(stackTrace);
    runApp(
      ErrorApp(
        error: e,
        stackTrace: stackTrace,
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsBloc>();
    return MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'),
        Locale('bg'),
      ],
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: settings.themeMode,
      locale: settings.locale,
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      home: const HomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}
