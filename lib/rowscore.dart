// Copyright 2026 Philip Bonev
// SPDX-License-Identifier: Apache-2.0

import 'package:flutter/material.dart';
import 'package:belot_score/l10n/app_localizations.dart';
import 'package:belot_score/score.dart';

typedef ScoreEditCallback = Future<void> Function(
    BuildContext context, int index);
typedef ScoreDeleteCallback = Future<void> Function(
    BuildContext context, int index);

class RowScore extends StatelessWidget {
  final int index; // This is the list index
  final Score score;
  final ScoreEditCallback onEdit;
  final ScoreDeleteCallback onDelete;

  const RowScore(this.index, this.score, this.onEdit, this.onDelete,
      {super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
      child: ListTile(
        title: Text('${score.left} - ${score.right}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit),
              color: Theme.of(context).colorScheme.primary,
              tooltip: AppLocalizations.of(context)!.rowScoreEdit,
              onPressed: () => onEdit(context, index),
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              color: Theme.of(context).colorScheme.error,
              tooltip: AppLocalizations.of(context)!.rowScoreDelete,
              onPressed: () => onDelete(context, index),
            ),
          ],
        ),
      ),
    );
  }
}
