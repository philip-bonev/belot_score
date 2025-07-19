import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:belot_score/l10n/app_localizations.dart';
import 'package:belot_score/Score.dart';

Future<Score?> createInputPointsDialog(
    BuildContext context, Score initValue) async {
  return showDialog(
    useSafeArea: true,
    context: context,
    builder: (context) {
      int left = initValue.left;
      int right = initValue.right;
      final formKey = GlobalKey<FormState>();
      return AlertDialog(
        title: Text(AppLocalizations.of(context)!.scoreTitle),
        contentPadding: const EdgeInsets.all(1),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)!.scoreLeft),
                autofocus: true,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                initialValue: left.toString(),
                onChanged: (val) {
                  left = int.tryParse(val) ?? 0;
                },
              ),
              TextFormField(
                decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)!.scoreRight),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                initialValue: right.toString(),
                onChanged: (val) {
                  right = int.tryParse(val) ?? 0;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            child: Text(AppLocalizations.of(context)!.buttonOk),
            onPressed: () {
              final newScore = Score(left: left, right: right);
              Navigator.pop(context, newScore);
            },
          ),
          TextButton(
            child: Text(AppLocalizations.of(context)!.buttonCancel),
            onPressed: () {
              Navigator.pop(context, null);
            },
          ),
        ],
      );
    },
  );
}
