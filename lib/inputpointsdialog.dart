import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:belot_score/l10n/app_localizations.dart';
import 'package:belot_score/Score.dart';

Future<void> _dialog(
    BuildContext context, Function(Score) func, Score initValue) {
  return showDialog(
    useSafeArea: true,
    context: context,
    builder: (context) {
      int left = initValue.left;
      int right = initValue.right;
      return AlertDialog(
        title: Text(AppLocalizations.of(context)!.scoreTitle),
        contentPadding: const EdgeInsets.all(1),
        content: Form(
          child: Column(
            children: [
              TextFormField(
                decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)!.scoreLeft),
                autofocus: true,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                initialValue: left.toString(),
                onChanged: (val) {
                  final tmp = int.tryParse(val);
                  left = tmp ?? 0;
                },
              ),
              TextFormField(
                decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)!.scoreRight),
                autofocus: true,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                initialValue: right.toString(),
                onChanged: (val) {
                  final tmp = int.tryParse(val);
                  right = tmp ?? 0;
                },
              ),
            ],
          ),
        ),
        actions: [
          MaterialButton(
            child: Text(AppLocalizations.of(context)!.buttonOk),
            onPressed: () {
              func(Score(left: left, right: right));
              Navigator.pop(context, Score(left: left, right: right));
            },
          ),
          MaterialButton(
            child: Text(AppLocalizations.of(context)!.buttonCancel),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ],
      );
    },
  );
}

Future<void> createInputPointsDialog(
    BuildContext context, Function(Score) func, Score initValue) async {
  await _dialog(context, func, initValue);
}
