# Phase 1: offline map risk test

Question: can the app draw a province map from a file on the phone with no signal?
Pass: roads and water are visible with airplane mode on.

## 1. Make the map file (once)

You need the free `pmtiles` command-line tool from
https://github.com/protomaps/go-pmtiles/releases (pick your system).

Find the newest daily build date at https://maps.protomaps.com/builds, then cut out
Calamba and its surroundings. The result should be tens of MB.

```
pmtiles extract https://build.protomaps.com/YYYYMMDD.pmtiles calamba.pmtiles --bbox=121.05,14.12,121.25,14.30 --maxzoom=14
```

Put the file at `app/assets/packs/calamba.pmtiles`. Keep it under about 50 MB.
Do not commit it (it is large and rebuildable).

## 2. Create the Android project

From the `pamasahe` repo folder:

```
flutter create --org ph.pamasahe --project-name pamasahe --platforms android app
```

Then copy the contents of `phase1-overlay/` over `app/` (it replaces `lib/main.dart`),
and delete `app/test/widget_test.dart`.

```
cd app
flutter pub add maplibre_gl path_provider
```

Open `app/pubspec.yaml` and add the pack folder under the existing `flutter:` section:

```yaml
flutter:
  uses-material-design: true
  assets:
    - assets/packs/
```

## 3. Check and run

```
flutter analyze
flutter test
flutter devices
flutter run
```

`flutter devices` must list your phone (USB debugging on) or an Android emulator.

## 4. Read the result

1. The card says "style loaded" and you see roads and water: switch on airplane mode, then
   close and reopen the app. If it still draws, **phase 1 passes**.
2. Blank map: tap the other option in the card ("file://" or "plain path"). Tell me which
   one works, or paste the lines from `flutter run` that mention `pmtiles` or `style`.
3. "Map pack not found": the file is not at the path in step 1.
