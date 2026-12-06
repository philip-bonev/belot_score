// Copyright 2026 Philip Bonev
// SPDX-License-Identifier: Apache-2.0

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:belot_score/l10n/app_localizations.dart';
import 'package:belot_score/score.dart';

Future<Score?> createInputPointsDialog(
    BuildContext context, Score initValue) async {
  return showDialog(
    useSafeArea: true,
    context: context,
    builder: (context) {
      int left = initValue.left;
      int right = initValue.right;
      final formKey = GlobalKey<FormState>();
      final loc = AppLocalizations.of(context)!;
      return AlertDialog(
        title: Text(loc.scoreTitle),
        contentPadding: const EdgeInsets.all(1),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                decoration: InputDecoration(
                    labelText: loc.scoreLeft),
                autofocus: true,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                initialValue: left.toString(),
                validator: (val) {
                  if (val == null || val.isEmpty) {
                    return loc.validationRequired;
                  }
                  if (int.tryParse(val) == null) {
                    return loc.validationInvalidNumber;
                  }
                  return null;
                },
                onChanged: (val) {
                  left = int.tryParse(val) ?? 0;
                },
              ),
              TextFormField(
                decoration: InputDecoration(
                    labelText: loc.scoreRight),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                initialValue: right.toString(),
                validator: (val) {
                  if (val == null || val.isEmpty) {
                    return loc.validationRequired;
                  }
                  if (int.tryParse(val) == null) {
                    return loc.validationInvalidNumber;
                  }
                  return null;
                },
                onChanged: (val) {
                  right = int.tryParse(val) ?? 0;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            child: Text(loc.buttonOk),
            onPressed: () {
              if (formKey.currentState!.validate()) {
                final newScore = Score(left: left, right: right);
                Navigator.pop(context, newScore);
              }
            },
          ),
          TextButton(
            child: Text(loc.buttonCancel),
            onPressed: () {
              Navigator.pop(context, null);
            },
          ),
        ],
      );
    },
  );
}
