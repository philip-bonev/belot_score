import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:belot_score/l10n/app_localizations.dart';
import 'package:belot_score/Score.dart';
import 'package:belot_score/inputpointsdialog.dart';
import 'package:belot_score/gamesbloc.dart';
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
    final gameBloc =
        context.read<GamesBloc>(); // Use read for one-off calls in callbacks
    final bool isUpdating = entryIndex != null &&
        entryIndex >= 0 &&
        entryIndex < gameBloc.scoreHistoryBox.length;

    final initialScore = isUpdating
        ? gameBloc.scoreHistoryBox.getAt(
            entryIndex!)! // Assuming getAt won't be null if index is valid
        : Score(left: 0, right: 0);

    final Score? result = await createInputPointsDialog(
      context,
      initialScore,
    );

    if (result != null) {
      // User pressed OK and dialog returned a score
      _setLoading(true);
      try {
        if (isUpdating) {
          await gameBloc.editScoreEntryAt(entryIndex!, result);
        } else {
          await gameBloc.addScoreEntry(result);
        }
      } catch (e) {
        // Handle error, e.g., show a SnackBar
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error saving score: $e')),
          );
        }
      } finally {
        _setLoading(false);
      }
    }
  }

  void _toggle() {
    if (_isLoading) return; // Don't toggle if an operation is in progress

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
    // _game = context.read<GamesBloc>(); // Can get it here or directly in build/methods

    _animationController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    // No need for ..addListener if using AnimatedBuilder for all relevant FAB parts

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
        heroTag:
            null, // Add unique heroTags if you have multiple FABs on screen not in a Column like this
        tooltip: tooltip,
        onPressed: _isLoading ? null : onPressed, // Disable if loading
        child: _isLoading &&
                translationFactor == 4.0 // Show progress on primary action only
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
                Text("${gameBloc.currentOverallScore.left}"),
                const Text(" - "),
                Text("${gameBloc.currentOverallScore.right}"),
              ],
            ),
          ),
        ),
        body: Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          // scoreHistoryBox.values is a HiveLazyBoxIterable, fine for ListView.builder
          child: ListView.builder(
            itemCount: gameBloc.scoreHistoryBox.length,
            itemBuilder: (BuildContext context, int index) {
              final scoreEntry = gameBloc.scoreHistoryBox.getAt(index);
              if (scoreEntry == null) return const SizedBox.shrink();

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
                    _setLoading(true);
                    try {
                      await gameBloc.deleteScoreEntryAt(itemIndex);
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error deleting score: $e')),
                        );
                      }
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
                _setLoading(true);
                await gameBloc.finishGame();
                _setLoading(false);
                _toggle();
              },
            ),
            // This is the primary FAB
            FloatingActionButton(
              heroTag: "primary_fab",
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
