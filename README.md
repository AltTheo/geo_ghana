# Geo Ghana (sketch demo)

A Flutter sketch of the Geo Ghana driving app, built from the HTML prototype and
wireframes for user testing. **All data is made up. Nothing is live.**

Screens: Map (with the "Where to?" sheet), Report, Route discovery, Alerts,
Profile and Settings, plus a side menu.

## Run

```sh
flutter pub get
flutter run
```

Optional flags for testing sessions:

```sh
# skip the "demo data" notice and open on a tab (0 Map, 1 Report, 2 Routes)
flutter run --dart-define=GG_NO_INTRO=true --dart-define=GG_TAB=1
```

## Test

```sh
flutter analyze
flutter test
```
