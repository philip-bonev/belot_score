import 'package:flutter/material.dart';
import 'package:belot_score/l10n/generated/app_localizations.dart';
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
  late GamesBloc _game;
  late AnimationController _animationController;
  late Animation<double> _buttonAnimatedIcon;
  late Animation<double> _translateButton;
  bool _isExpanded = false;

  void _updateDialog(BuildContext context, int key) {
    final bool update = (key > 0) && _game.getBoxScore().containsKey(key);
    final tmp =
        update ? _game.getBoxScore().getAt(key) : Score(left: 0, right: 0);
    createInputPointsDialog(context, (value) {
      setState(() {
        if (update) {
          _game.edit(key, value);
        } else {
          _game.add(value);
        }
      });
    }, tmp!);
  }

  _toggle() {
    if (_isExpanded) {
      _animationController.reverse();
    } else {
      _animationController.forward();
    }

    _isExpanded = !_isExpanded;
  }

  @override
  void initState() {
    _game = GamesBloc();
    _animationController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600))
      ..addListener(() {
        setState(() {});
      });
    _buttonAnimatedIcon =
        Tween<double>(begin: 0.0, end: 1.0).animate(_animationController);
    _translateButton = Tween<double>(
      begin: 100,
      end: -20,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    super.initState();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          title: Center(
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Text("${_game.score.left}"),
                  const Text(" - "),
                  Text("${_game.score.right}"),
                ]),
          ),
        ),
        body: Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: ListView.builder(
              itemCount: _game.getBoxScore().length,
              itemBuilder: (BuildContext context, int index) {
                return RowScore(
                    index, _game.getBoxScore().getAt(index)!, _updateDialog,
                    (_, key) {
                  setState(() {
                    _game.delete(key);
                  });
                });
              }),
        ),
        floatingActionButton: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Transform(
              transform: Matrix4.translationValues(
                  0.0, _translateButton.value * 4, 0.0),
              child: FloatingActionButton(
                tooltip: AppLocalizations.of(context)!.fabAdd,
                child: const Icon(Icons.playlist_add),
                onPressed: () {
                  _updateDialog(context, 0);
                },
              ),
            ),
            Transform(
              transform: Matrix4.translationValues(
                0,
                _translateButton.value * 3,
                0,
              ),
              child: FloatingActionButton(
                tooltip: AppLocalizations.of(context)!.fabReset,
                onPressed: () {
                  setState(() {
                    _game.reset();
                  });
                },
                child: const Icon(Icons.replay),
              ),
            ),
            Transform(
              transform: Matrix4.translationValues(
                0,
                _translateButton.value * 2,
                0,
              ),
              child: FloatingActionButton(
                tooltip: AppLocalizations.of(context)!.fabFinishGame,
                onPressed: () {
                  setState(() {
                    _game.finishGame();
                  });
                },
                child: const Icon(Icons.done),
              ),
            ),
            // This is the primary FAB
            FloatingActionButton(
              onPressed: _toggle,
              child: AnimatedIcon(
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
