# Live Scouting Match

A Flutter app for recording live football scouting events and preparing match
reports.

## Match scouting features

- Record goals for either team, shots and chances, set pieces, penalties,
  fouls/cards, transitions, and substitutions while the match timer runs.
- Capture chance details in a multi-select tactical form and review them in a
  separate table from the goal log.
- Rate starters and substitutes from 1 to 4, with player strengths and
  weaknesses.
- Share or save the complete Arabic match report as a PDF from the report tab.

## Project structure

- `lib/main.dart` starts the app; `lib/app.dart` configures the app theme and
  root page.
- `lib/pages/scouting_home_page.dart` owns the match state and tab navigation.
  Its focused tab builders and dialogs are in
  `lib/pages/scouting_home_page/`.
- `lib/models/` contains scouting record models.
- `lib/data/` contains formation presets and set-piece zones.
- `lib/theme/` contains shared app colors.
- `lib/widgets/` contains custom pitch and shot-map painters.

## Checks

Run `flutter analyze` and `flutter test` from the project root.
