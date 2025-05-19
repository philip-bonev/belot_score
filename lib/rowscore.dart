import 'package:flutter/material.dart';
import 'package:belot_score/l10n/generated/app_localizations.dart';
import 'package:belot_score/Score.dart';

class RowScore extends StatelessWidget {
  final Function(BuildContext, int) _edit;
  final Function(BuildContext, int) _delete;
  final int _key;
  final Score _score;

  const RowScore(this._key, this._score, this._edit, this._delete, {super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        IconButton(
            icon: const Icon(Icons.edit),
            tooltip: AppLocalizations.of(context)!.rowScoreEdit,
            onPressed: _key > 0
                ? () {
                    _edit(context, _key);
                  }
                : null),
        Text("${_score.left}".padLeft(3)),
        const Text(" - "),
        Text("${_score.right}".padLeft(3)),
        IconButton(
            icon: const Icon(Icons.delete),
            tooltip: AppLocalizations.of(context)!.rowScoreDelete,
            onPressed: _key > 0
                ? () {
                    _delete(context, _key);
                  }
                : null),
      ],
    );
  }
}
