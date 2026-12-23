# ADR 0001: Technology stack

Status: accepted (reversible until the first screen ships)
Date: 2026-12-01

## Context

Pamasahe is a fare guide and trip tracker for Calabarzon. Hard requirements:
free to build and run, no login, works offline, Android first, iOS-style design.

## Decision

| Concern | Choice | Why |
| --- | --- | --- |
| App | Flutter (Dart) | One codebase, Cupertino widgets fit the design, iOS stays possible later |
| Map | MapLibre + PMTiles | Open source, offline from a local file, no usage caps |
| Local data | SQLite | Offline search and queries, one file per province pack |
| Fare logic | Pure Dart package `packages/fare_engine` | Testable with `dart test`, no Android needed |
| Data | Separate repo `pamasahe-data` | Fares change on a different schedule than code |
| Hosting | GitHub Releases and Pages | Free, no card needed |

## Rules we follow

- Money is whole centavos (`int`). Never `double`.
- The engine takes `asOf` as a parameter. It never reads the clock.
- The engine returns codes, not display text. The UI translates (English and Filipino).
- Every fare rule carries a source link and a last-verified date. Without both, the app shows it as an estimate.
- No analytics, no accounts, no personal data. Fare reports hold amount, mode, route and passenger type only.

## Consequences

- If Flutter turns out wrong, only the UI layer is rewritten. The engine and data are reusable.
- Large provinces may exceed the size that is practical to bundle, so packs are downloaded at runtime. This must be proven in the phase 1 risk test.
