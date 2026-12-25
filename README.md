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

## Cloud match storage

The app can save and reopen match data through Supabase.

1. Create a Supabase project and run
   `supabase/migrations/20261225010000_create_scouting_matches.sql` in its SQL
   editor.
2. Add the project URL as the `SUPABASE_URL` GitHub Actions secret and the
   publishable key as `SUPABASE_PUBLISHABLE_KEY`.
3. Push to `main` to rebuild and deploy the web app.

This project uses public access without accounts, as configured by the database
policies. Anyone who can reach the app can list, read, create, update, and
modify match records. Do not store confidential scouting data in this setup.
