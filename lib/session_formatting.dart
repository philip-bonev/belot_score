// Copyright 2026 Philip Bonev
// SPDX-License-Identifier: Apache-2.0

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:belot_score/game_session.dart';
import 'package:belot_score/l10n/app_localizations.dart';

/// Default identity of a session: its number, e.g. "Session 3". A custom name,
/// when set by the user, takes its place.
String sessionLabelOf(BuildContext context, GameSession session) {
  return session.name ??
      AppLocalizations.of(context)!.sessionLabel(session.id);
}

/// Date and time a session or game started, e.g. "Dec 5, 2026, 9:30 PM".
String formatDateTime(BuildContext context, DateTime time) {
  final locale = Localizations.localeOf(context).toString();
  return DateFormat.yMMMd(locale).add_Hm().format(time);
}
