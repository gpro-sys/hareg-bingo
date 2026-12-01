# Hareg Bingo

A 75-ball cartela bingo player and optional caller built with Flutter, bundled with 20,000 pre-generated 5×5 cartelas.

## Features
- **Synced Cross-Card Marking:** Tapping a number on any active cartela (or via the 1–75 quick mark board) marks or unmarks that number across every selected cartela containing it.
- **Responsive Multi-Card Grid:** Automatically renders 2+ cartelas side-by-side depending on screen width (2 columns on phones, 3–5 columns on tablets/desktops).
- **16 Win Patterns:** Horizontal, vertical, 2×2 squares, 3×2/2×3 rectangles (any / touching FREE / not touching FREE), diagonal, four corners, all lines, and full house.
- **Optional Caller Mode:** Toggleable 75-ball draw engine with uniform sampling without replacement, recent ball strip, and undo support.
- **Persistent Session:** Saves selected cartelas, marks, pattern, sorting rules, font size, marking color, and caller history locally via `shared_preferences`.

## Verification
```bash
flutter analyze
flutter test
```
