/// Deletion confirmations (single card and wipe-everything).
library;

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/bingo_card.dart';

/// "Delete Card?" confirmation for one cartela.
Future<bool> showConfirmDeleteCard(BuildContext context, BingoCard card) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (BuildContext context) => AlertDialog(
      title: Text(l10n.deleteCardTitle),
      content: Text(l10n.deleteCardBody(card.cartelaNo)),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.delete),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

/// "Delete All?" confirmation; uses the original app's exact copy.
Future<bool> showConfirmDeleteAll(BuildContext context) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (BuildContext context) => AlertDialog(
      title: Text(l10n.deleteAllTitle),
      content: Text(l10n.deleteAllBody),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.deleteAll),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

/// Confirmation before clearing all marked cells and starting fresh.
Future<bool> showConfirmResetGame(BuildContext context) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (BuildContext context) => AlertDialog(
      title: Text(l10n.resetGameTitle),
      content: Text(l10n.resetGameBody),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.resetGameAction),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

/// Confirmation before clearing all marked cells and called balls.
Future<bool> showConfirmNewRound(BuildContext context) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (BuildContext context) => AlertDialog(
      title: Text(l10n.newRoundTitle),
      content: Text(l10n.newRoundBody),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.resetMarks),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
