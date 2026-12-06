// Copyright 2026 Philip Bonev
// SPDX-License-Identifier: Apache-2.0

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:belot_score/game_session.dart';
import 'package:belot_score/gamesbloc.dart';
import 'package:belot_score/confirmdialog.dart';
import 'package:belot_score/l10n/app_localizations.dart';
import 'package:belot_score/session_detail_screen.dart';
import 'package:belot_score/session_formatting.dart';

/// History of every played session: open one to view it, delete one or start a
/// new session. Also the place to reset all stored data.
class SessionsScreen extends StatelessWidget {
  const SessionsScreen({super.key});

  Future<void> _startNewSession(BuildContext context) async {
    final gameBloc = context.read<GamesBloc>();
    final localizations = AppLocalizations.of(context)!;
    // Capture these before any await so they stay valid below.
    final messenger = ScaffoldMessenger.maybeOf(context);
    final navigator = Navigator.of(context);
    // Only a game in progress can be lost, so only then does it need asking.
    if (gameBloc.currentGame != null) {
      final confirmed = await createConfirmDialog(
        context,
        title: localizations.confirmNewSessionTitle,
        message: localizations.confirmNewSessionMessage,
      );
      if (!confirmed) {
        return;
      }
    }
    try {
      await gameBloc.startNewSession();
      // Back to the home screen, which now shows the fresh session.
      navigator.pop();
    } catch (err) {
      messenger?.showSnackBar(
        SnackBar(
            content:
                Text(localizations.errorSavingSession + err.toString())),
      );
    }
  }

  Future<void> _deleteSession(BuildContext context, GameSession session) async {
    final gameBloc = context.read<GamesBloc>();
    final localizations = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final confirmed = await createConfirmDialog(
      context,
      title: localizations.confirmDeleteSessionTitle,
      message: localizations.confirmDeleteSessionMessage,
    );
    if (!confirmed) {
      return;
    }
    try {
      await gameBloc.deleteSession(session.id);
    } catch (err) {
      messenger?.showSnackBar(
        SnackBar(
            content:
                Text(localizations.errorDeletingSession + err.toString())),
      );
    }
  }

  Future<void> _resetAllData(BuildContext context) async {
    final gameBloc = context.read<GamesBloc>();
    final localizations = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final confirmed = await createConfirmDialog(
      context,
      title: localizations.confirmResetAllTitle,
      message: localizations.confirmResetAllMessage,
    );
    if (!confirmed) {
      return;
    }
    try {
      await gameBloc.resetAllData();
    } catch (err) {
      messenger?.showSnackBar(
        SnackBar(
            content:
                Text(localizations.errorDeletingSession + err.toString())),
      );
    }
  }

  String _subtitleOf(BuildContext context, GameSession session) {
    final localizations = AppLocalizations.of(context)!;
    final details = '${formatDateTime(context, session.createdAt)} · '
        '${localizations.gamesCount(session.games.length)} · '
        '${session.gamesWonLeft}:${session.gamesWonRight}';
    if (session.name != null) {
      return '${localizations.sessionLabel(session.id)} · $details';
    }
    return details;
  }

  @override
  Widget build(BuildContext context) {
    final gameBloc = context.watch<GamesBloc>();
    final localizations = AppLocalizations.of(context)!;
    final sessions = gameBloc.allSessions.reversed.toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.sessionsTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: localizations.fabNewSession,
            onPressed: () => _startNewSession(context),
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            tooltip: localizations.resetAllData,
            onPressed: () => _resetAllData(context),
          ),
        ],
      ),
      body: sessions.isEmpty
          ? Center(child: Text(localizations.noSessionsYet))
          : ListView.builder(
              itemCount: sessions.length,
              itemBuilder: (BuildContext context, int index) {
                final session = sessions[index];
                return Card(
                  margin:
                      const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                  child: ListTile(
                    leading: const Icon(Icons.event_note),
                    title: Text(sessionLabelOf(context, session)),
                    subtitle: Text(_subtitleOf(context, session)),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      color: Theme.of(context).colorScheme.error,
                      tooltip: localizations.deleteSessionTooltip,
                      onPressed: () => _deleteSession(context, session),
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (context) =>
                              SessionDetailScreen(sessionId: session.id),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}
