// Copyright 2026 Philip Bonev
// SPDX-License-Identifier: Apache-2.0

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:belot_score/l10n/app_localizations.dart';
import 'package:belot_score/score.dart';
import 'package:belot_score/inputpointsdialog.dart';
import 'package:belot_score/gamesbloc.dart';
import 'package:belot_score/confirmdialog.dart';
import 'package:belot_score/rowscore.dart';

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

    if (result != null) {
      _setLoading(true);
      try {
        if (isUpdating) {
          await gameBloc.editScoreEntryAt(index, result);
        } else {
          await gameBloc.addScoreEntry(result);
        }
      } catch (err) {
        messenger?.showSnackBar(
          SnackBar(
              content: Text(localizations.errorSavingScore + err.toString())),
        );
      } finally {
        _setLoading(false);
      }
    }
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
        child: _isLoading && translationFactor == 4.0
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

  @override
  Widget build(BuildContext context) {
    final gameBloc = context.watch<GamesBloc>();
    final localizations = AppLocalizations.of(context)!;

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Text('${gameBloc.currentOverallScore.left}'),
                const Text(' - '),
                Text('${gameBloc.currentOverallScore.right}'),
              ],
            ),
          ),
        ),
        body: Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: ListView.builder(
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
          ),
        ),
        floatingActionButton: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            _buildAnimatedFab(
              translationFactor: 4.0,
              tooltip: localizations.fabAdd,
              icon: Icons.playlist_add,
              onPressed: () async {
                await _showUpdateDialog(context);
                _toggle();
              },
            ),
            _buildAnimatedFab(
              translationFactor: 3.0,
              tooltip: localizations.fabReset,
              icon: Icons.replay,
              onPressed: () async {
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
              },
            ),
            _buildAnimatedFab(
              translationFactor: 2.0,
              tooltip: localizations.fabFinishGame,
              icon: Icons.done,
              onPressed: () async {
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
        ),
      ),
    );
  }
}
