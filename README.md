# Geo Ghana (sketch demo)

A Flutter sketch of the Geo Ghana driving app, built from the HTML prototype and
wireframes for user testing. **All data is made up. Nothing is live.**

The app opens on the map. Report and Routes open from the buttons at the top
right; Alerts, voice, recording and the side menu are on the left. Dialogs and
action sheets follow the platform: iOS style on iPhone, Material on Android.

## Screenshots

| Map | Where to? | Report | Route discovery |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/1-map.png" width="200" alt="Map with flood alert, report pins and route"> | <img src="docs/screenshots/2-where-to.png" width="200" alt="Where to sheet with quick picks, services and route options"> | <img src="docs/screenshots/3-report.png" width="200" alt="Report a problem grid"> | <img src="docs/screenshots/4-routes.png" width="200" alt="Route discovery with a community route card"> |

| Alerts | Side menu | Dark mode | iOS action sheet |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/5-alerts.png" width="200" alt="Alerts near you"> | <img src="docs/screenshots/6-menu.png" width="200" alt="Frosted side menu"> | <img src="docs/screenshots/7-dark-mode.png" width="200" alt="Map in dark mode"> | <img src="docs/screenshots/8-route-sheet.png" width="200" alt="Community route action sheet on iOS"> |

Screenshots are from the iPhone simulator.

## Run

```sh
flutter pub get
flutter run
```

Optional flags for testing sessions:

```sh
# skip the "demo data" notice
flutter run --dart-define=GG_NO_INTRO=true

# open a page at launch: report, routes, alerts, or whereto (map with the sheet open)
flutter run --dart-define=GG_NO_INTRO=true --dart-define=GG_PAGE=report
```

## Test

```sh
flutter analyze
flutter test
```
