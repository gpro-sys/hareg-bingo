# Plan: Toggle a tapped number across all active cards

## Goal
When a user taps a number cell on one card, toggle that same number on **every active card containing it** (client-style play). "Active cards" = all cards the user has added to play with (`_cards` in home_screen.dart). Example: 4 cards chosen to play with, all containing number 3 → tap cell 3 on card 1 → all 4 cards' cell 3 toggles together.

## Current behavior
- `_toggleMark(card, index)` in `lib/screens/home_screen.dart:314` toggles only the single cell index on the single tapped card.
- Cross-card toggle exists as `_toggleNumberAcrossAllCards(value)` (home_screen.dart:326) but only via letter header bottom sheets, not cell taps.
- Win check after a tap only rechecks the one card (`_recheckWin(card)`).

## Affected boundary
- `lib/screens/home_screen.dart` only — no model, widget, storage, or test changes required.

## Design decision (resolved)
Cross-card toggle is the default for every cell tap (matches the client-app model). No per-card selection UI needed — `_cards` already is the set of cards chosen to play with.

### Changes to `_toggleMark(card, index)`
1. Read `value = card.numbers[index]` (FREE cell untappable already via widget `onTap: isFree ? null`).
2. Determine if `value` is marked on any card via `_isNumberMarkedOnAnyCard(value)`.
3. If marked anywhere → remove that value's cell index from every card's marks; else → add it to every card that contains the value.
4. Recompute wins for all cards whose marks changed (`_recomputeAllWins()`), not just the tapped card.
5. Save state once (`_saveAppState()`).
6. Show a single snack bar indicating how many cards toggled (reuse `_showCallerSnack`; optional).

## Edge cases
- Same value marked on some cards but not others: "marked anywhere → unmark everywhere" mirrors existing `_toggleNumberAcrossAllCards` semantics.
- Announced-win tracking (`_announcedWinCartelas`) must be cleared/recomputed across all affected cards so win announcements fire correctly.
- Same value appears once per card (valid cards have 24 unique numbers; no dedup needed per card).

## Rollback
Revert `_toggleMark` to single-card behavior; no data migration needed since marks are stored per cartela number.

## Validation
1. `flutter analyze` — no new issues.
2. `flutter test` — existing tests still pass.
3. Manual scenario: 4 active cards all containing number 3 → tap cell 3 on card 1 → all 4 cards' cell 3 toggles to marked state together; win check runs on all 4.
