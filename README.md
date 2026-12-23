# Pamasahe

Free, offline-first fare guide and trip tracker for Calabarzon. Android first.
No account, no ads, no tracking.

## Status

| Phase | Gate | State |
| --- | --- | --- |
| 1. Map risk test | Map draws in airplane mode | Next |
| 2. Fare engine | Matches 20 hand-checked fares | Engine and tests written, waiting for real fares |
| 3. Data pipeline | One command rebuilds Laguna | Not started |

## Layout

```
packages/fare_engine/   Pure Dart fare maths (start here)
docs/                   Decisions (ADRs)
```

Fare data lives in the separate `pamasahe-data` repo.

## Run the tests

You need the Dart SDK (free). It comes with Flutter, or install it alone.

```
cd packages/fare_engine
dart pub get
dart test
```

## Contributing a fare

Open `pamasahe-data`, edit `data/fare_rules.json`, and include the source link and the date you checked it. A fare without both shows as an estimate in the app.
"# pamasahe" 
