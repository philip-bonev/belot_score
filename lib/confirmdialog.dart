// Copyright 2026 Philip Bonev
// SPDX-License-Identifier: Apache-2.0

import 'package:flutter/material.dart';
import 'package:belot_score/l10n/app_localizations.dart';

/// Shows a yes/no confirmation dialog.
/// Returns true if the user confirmed the action, false otherwise.
///
/// [confirmLabel] and [cancelLabel] override the default OK/Cancel labels.
Future<bool> createConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String? confirmLabel,
  String? cancelLabel,
}) async {
  final loc = AppLocalizations.of(context)!;
  final bool? result = await showDialog<bool>(
    useSafeArea: true,
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            child: Text(confirmLabel ?? loc.buttonOk),
            onPressed: () {
              Navigator.pop(context, true);
            },
          ),
          TextButton(
            child: Text(cancelLabel ?? loc.buttonCancel),
            onPressed: () {
              Navigator.pop(context, false);
            },
          ),
        ],
      );
    },
  );
  return result ?? false;
}
