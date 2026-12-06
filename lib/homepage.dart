// Copyright 2026 Philip Bonev
// SPDX-License-Identifier: Apache-2.0

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:belot_score/l10n/app_localizations.dart';
import 'package:belot_score/game.dart';
import 'package:belot_score/game_session.dart';
import 'package:belot_score/score.dart';
import 'package:belot_score/inputpointsdialog.dart';
import 'package:belot_score/gamesbloc.dart';
import 'package:belot_score/confirmdialog.dart';
import 'package:belot_score/rowscore.dart';
import 'package:belot_score/session_detail_screen.dart';
import 'package:belot_score/session_formatting.dart';
import 'package:belot_score/sessions_screen.dart';
import 'package:belot_score/settings_screen.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _buttonAnimatedIcon;
  late Animation<double> _translateButton;
  bool _isExpanded = false;
  bool _isLoading = false;

  void _setLoading(bool loading) {
    if (mounted) {
      setState(() {
        _isLoading = loading;
      });
    }
  }

  Future<void> _showUpdateDialog(BuildContext context,
      {int? entryIndex}) async {
    final gameBloc = context.read<GamesBloc>();
    final localizations = AppLocalizations.of(context)!;
    // Capture the messenger before any await so it stays valid below.
    final messenger = ScaffoldMessenger.maybeOf(context);
    final index = entryIndex ?? -1;
    final existingEntry =
        (index >= 0 && index < gameBloc.allScores.length)
            ? gameBloc.allScores[index]
            : null;
    final bool isUpdating = existingEntry != null;

    final initialScore = existingEntry ?? Score(left: 0, right: 0);

    final Score? result = await createInputPointsDialog(
      context,
      initialScore,
    );

    if (result == null) {
      return;
    }

    _setLoading(true);
    bool reachedTarget = false;
    try {
      if (isUpdating) {
        reachedTarget = await gameBloc.editScoreEntryAt(index, result);
      } else {
        reachedTarget = await gameBloc.addScoreEntry(result);
      }
    } catch (err) {
      messenger?.showSnackBar(
        SnackBar(
            content: Text(localizations.errorSavingScore + err.toString())),
      );
    } finally {
      _setLoading(false);
    }

    if (!reachedTarget || !mounted) {
      return;
    }

    // A side reached the target score: ask whether the game is over.
    final bool finished = await createConfirmDialog(
      this.context,
      title: localizations.gameFinishedTitle,
      message: localizations.gameFinishedMessage(gameTargetScore),
      confirmLabel: localizations.buttonYes,
      cancelLabel: localizations.buttonNo,
    );
    if (finished) {
      _setLoading(true);
      await gameBloc.finishGame();
      _setLoading(false);
    }
  }

  Future<void> _confirmAndResetGame() async {
    final gameBloc = context.read<GamesBloc>();
    final localizations = AppLocalizations.of(context)!;
    final confirmed = await createConfirmDialog(
      context,
      title: localizations.confirmResetTitle,
      message: localizations.confirmResetMessage,
    );
    if (!confirmed) {
      return;
    }
    _setLoading(true);
    await gameBloc.resetGame();
    _setLoading(false);
    _toggle();
  }

  Future<void> _confirmAndFinishGame() async {
    final gameBloc = context.read<GamesBloc>();
    final localizations = AppLocalizations.of(context)!;
    final confirmed = await createConfirmDialog(
      context,
      title: localizations.confirmFinishTitle,
      message: localizations.confirmFinishMessage,
    );
    if (!confirmed) {
      return;
    }
    _setLoading(true);
    await gameBloc.finishGame();
    _setLoading(false);
    _toggle();
  }

  Future<void> _confirmAndStartNewSession() async {
    final gameBloc = context.read<GamesBloc>();
    final localizations = AppLocalizations.of(context)!;
    final confirmed = await createConfirmDialog(
      context,
      title: localizations.confirmNewSessionTitle,
      message: localizations.confirmNewSessionMessage,
    );
    if (!confirmed) {
      return;
    }
    _setLoading(true);
    await gameBloc.startNewSession();
    _setLoading(false);
    _toggle();
  }

  /// Starts a session without confirmation; only offered when there is
  /// nothing being played yet.
  Future<void> _startNewSession() async {
    final gameBloc = context.read<GamesBloc>();
    _setLoading(true);
    await gameBloc.startNewSession();
    _setLoading(false);
  }

  Future<void> _startNewGame() async {
    final gameBloc = context.read<GamesBloc>();
    _setLoading(true);
    await gameBloc.startNewGame();
    _setLoading(false);
  }

  void _openSessions() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (context) => const SessionsScreen()),
    );
  }

  void _openSettings() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (context) => const SettingsScreen()),
    );
  }

  void _openSessionDetails(int sessionId) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
          builder: (context) => SessionDetailScreen(sessionId: sessionId)),
    );
  }

  void _toggle() {
    if (_isLoading) return;

    if (_isExpanded) {
      _animationController.reverse();
    } else {
      _animationController.forward();
    }
    if (mounted) {
      setState(() {
        _isExpanded = !_isExpanded;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _buttonAnimatedIcon =
        Tween<double>(begin: 0.0, end: 1.0).animate(_animationController);
    _translateButton = Tween<double>(
      begin: 100, // Adjust as needed
      end: -15, // Adjust as needed
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Widget _buildAnimatedFab({
    required double translationFactor,
    required String? tooltip,
    required IconData icon,
    required VoidCallback onPressed,
    bool showLoadingSpinner = false,
  }) {
    return AnimatedBuilder(
      animation: _translateButton,
      builder: (context, child) {
        return Transform(
          transform: Matrix4.translationValues(
            0.0,
            _translateButton.value * translationFactor,
            0.0,
          ),
          child: child,
        );
      },
      child: FloatingActionButton(
        heroTag: null,
        tooltip: tooltip,
        onPressed: _isLoading ? null : onPressed,
        child: _isLoading && showLoadingSpinner
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ))
            : Icon(icon),
      ),
    );
  }

  Widget _buildPlayingTitle(Game game, GameSession session) {
    final total = game.total;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Text('${total.left}'),
            const Text(' - '),
            Text('${total.right}'),
          ],
        ),
        Text(
          '${sessionLabelOf(context, session)} · '
          '${formatDateTime(context, session.createdAt)} · '
          '${session.gamesWonLeft}:${session.gamesWonRight}',
          style: Theme.of(context).textTheme.labelSmall,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildScoreList(GamesBloc gameBloc, AppLocalizations localizations) {
    return ListView.builder(
      itemCount: gameBloc.allScores.length,
      itemBuilder: (BuildContext context, int index) {
        final scoreEntry = gameBloc.allScores[index];

        return RowScore(
          index,
          scoreEntry,
          (ctx, itemIndex) async {
            if (!_isLoading) {
              await _showUpdateDialog(ctx, entryIndex: itemIndex);
            }
          },
          (ctx, itemIndex) async {
            if (!_isLoading) {
              final messenger = ScaffoldMessenger.maybeOf(ctx);
              final confirmed = await createConfirmDialog(
                ctx,
                title: localizations.confirmDeleteTitle,
                message: localizations.confirmDeleteMessage,
              );
              if (!confirmed) {
                return;
              }
              _setLoading(true);
              try {
                await gameBloc.deleteScoreEntryAt(itemIndex);
              } catch (err) {
                messenger?.showSnackBar(
                  SnackBar(
                      content: Text(localizations.errorDeletingScore +
                          err.toString())),
                );
              } finally {
                _setLoading(false);
              }
            }
          },
        );
      },
    );
  }

  Widget _buildSessionSummary(GameSession session) {
    final localizations = AppLocalizations.of(context)!;
    final totalPoints = session.totalPoints;
    return Center(
      child: Card(
        margin: const EdgeInsets.all(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                localizations.sessionSummaryTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                '${sessionLabelOf(context, session)} · '
                '${formatDateTime(context, session.createdAt)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              Text(localizations.gamesCount(session.games.length)),
              Text(localizations.gamesWon(
                  session.gamesWonLeft, session.gamesWonRight)),
              Text(localizations.totalPoints(
                  totalPoints.left, totalPoints.right)),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                icon: const Icon(Icons.play_arrow),
                label: Text(localizations.startNewGame),
                onPressed: _isLoading ? null : _startNewGame,
              ),
              TextButton.icon(
                icon: const Icon(Icons.folder_open),
                label: Text(localizations.viewSession),
                onPressed: () => _openSessionDetails(session.id),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcome() {
    final localizations = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.style, size: 64),
          const SizedBox(height: 16),
          Text(
            localizations.noSessionsYet,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            icon: const Icon(Icons.play_arrow),
            label: Text(localizations.startNewSession),
            onPressed: _isLoading ? null : _startNewSession,
          ),
        ],
      ),
    );
  }

  Widget _buildFabMenu(AppLocalizations localizations, bool isPlaying) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (isPlaying)
          _buildAnimatedFab(
            translationFactor: 6.0,
            tooltip: localizations.fabAdd,
            icon: Icons.playlist_add,
            showLoadingSpinner: true,
            onPressed: () async {
              await _showUpdateDialog(context);
              _toggle();
            },
          ),
        if (isPlaying)
          _buildAnimatedFab(
            translationFactor: 5.0,
            tooltip: localizations.fabReset,
            icon: Icons.replay,
            onPressed: _confirmAndResetGame,
          ),
        if (isPlaying)
          _buildAnimatedFab(
            translationFactor: 4.0,
            tooltip: localizations.fabFinishGame,
            icon: Icons.done,
            onPressed: _confirmAndFinishGame,
          ),
        if (isPlaying)
          _buildAnimatedFab(
            translationFactor: 3.0,
            tooltip: localizations.fabNewSession,
            icon: Icons.fiber_new,
            onPressed: _confirmAndStartNewSession,
          ),
        _buildAnimatedFab(
          translationFactor: 2.0,
          tooltip: localizations.settingsTitle,
          icon: Icons.settings,
          onPressed: () {
            _toggle();
            _openSettings();
          },
        ),
        // This is the primary FAB
        FloatingActionButton(
          heroTag: 'primary_fab',
          onPressed: _toggle,
          child: _isLoading && !_isExpanded
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ))
              : AnimatedIcon(
                  icon: AnimatedIcons.menu_close,
                  progress: _buttonAnimatedIcon,
                ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final gameBloc = context.watch<GamesBloc>();
    final localizations = AppLocalizations.of(context)!;
    final session = gameBloc.currentSession;
    final game = gameBloc.currentGame;

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: game != null
              ? _buildPlayingTitle(game, session!)
              : Text(localizations.appTitle),
          actions: [
            IconButton(
              icon: const Icon(Icons.history),
              tooltip: localizations.sessionsTitle,
              onPressed: _openSessions,
            ),
          ],
        ),
        body: Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: game != null
              ? _buildScoreList(gameBloc, localizations)
              : session != null
                  ? _buildSessionSummary(session)
                  : _buildWelcome(),
        ),
        floatingActionButton: _buildFabMenu(localizations, game != null),
      ),
    );
  }
}
