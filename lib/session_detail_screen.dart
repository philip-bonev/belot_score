// Copyright 2026 Philip Bonev
// SPDX-License-Identifier: Apache-2.0

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:belot_score/game.dart';
import 'package:belot_score/game_session.dart';
import 'package:belot_score/gamesbloc.dart';
import 'package:belot_score/confirmdialog.dart';
import 'package:belot_score/l10n/app_localizations.dart';
import 'package:belot_score/session_formatting.dart';

/// Shows one session: its totals and every played game with its scores.
/// The session can be renamed, deleted, or continued with a new game.
class SessionDetailScreen extends StatelessWidget {
  const SessionDetailScreen({required this.sessionId, super.key});

  final int sessionId;

  Future<String?> _showRenameDialog(
      BuildContext context, String? currentName) {
    final localizations = AppLocalizations.of(context)!;
    final controller = TextEditingController(text: currentName ?? '');
    return showDialog<String>(
      useSafeArea: true,
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(localizations.renameSessionTitle),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(
                labelText: localizations.renameSessionLabel),
          ),
          actions: [
            TextButton(
              child: Text(localizations.buttonOk),
              onPressed: () {
                Navigator.pop(context, controller.text);
              },
            ),
            TextButton(
              child: Text(localizations.buttonCancel),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _renameSession(BuildContext context, GameSession session) async {
    final gameBloc = context.read<GamesBloc>();
    final localizations = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final newName = await _showRenameDialog(context, session.name);
    if (newName == null) {
      return;
    }
    try {
      await gameBloc.renameSession(session.id, newName);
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
    final navigator = Navigator.of(context);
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
      navigator.pop();
    } catch (err) {
      messenger?.showSnackBar(
        SnackBar(
            content:
                Text(localizations.errorDeletingSession + err.toString())),
      );
    }
  }

  Future<void> _startNewGame(BuildContext context) async {
    final gameBloc = context.read<GamesBloc>();
    await gameBloc.startNewGame();
  }

  Widget _buildGameCard(
      BuildContext context, Game game, int indexInSession) {
    final localizations = AppLocalizations.of(context)!;
    final total = game.total;
    final startedAt = formatDateTime(context, game.startedAt);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
      child: ExpansionTile(
        title: Text(
            '${localizations.gameLabel(indexInSession + 1)}  ${total.left} : ${total.right}'),
        subtitle: Text(game.isFinished
            ? startedAt
            : '$startedAt · ${localizations.gameInProgress}'),
        children: [
          for (final entry in game.entries)
            ListTile(
              dense: true,
              title: Text('${entry.left} - ${entry.right}'),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gameBloc = context.watch<GamesBloc>();
    final localizations = AppLocalizations.of(context)!;
    final session = gameBloc.sessionById(sessionId);

    if (session == null) {
      return Scaffold(
        appBar: AppBar(title: Text(localizations.sessionsTitle)),
        body: Center(child: Text(localizations.sessionNotFound)),
      );
    }

    final totalPoints = session.totalPoints;
    final canStartNewGame = gameBloc.currentSession?.id == session.id &&
        session.currentGame == null;

    return Scaffold(
      appBar: AppBar(
        title: Text(sessionLabelOf(context, session)),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: localizations.renameSessionTitle,
            onPressed: () => _renameSession(context, session),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            tooltip: localizations.deleteSessionTooltip,
            onPressed: () => _deleteSession(context, session),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(8),
        children: [
          Card(
            margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(formatDateTime(context, session.createdAt)),
                  Text(localizations.gamesCount(session.games.length)),
                  Text(localizations.gamesWon(
                      session.gamesWonLeft, session.gamesWonRight)),
                  Text(localizations.totalPoints(
                      totalPoints.left, totalPoints.right)),
                ],
              ),
            ),
          ),
          for (var index = 0; index < session.games.length; index++)
            _buildGameCard(context, session.games[index], index),
          if (canStartNewGame)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: ElevatedButton.icon(
                icon: const Icon(Icons.play_arrow),
                label: Text(localizations.startNewGame),
                onPressed: () => _startNewGame(context),
              ),
            ),
        ],
      ),
    );
  }
}
