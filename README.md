# Rack Finder

An offline stock app for a truck spare parts store, built with Flutter.

- Parts catalogue: part number, name, brand, compatible truck models, price
- Several rack/shelf locations per part, each with its own quantity
- Visual rack view: 36 racks with rows A to G, filled where there is stock
- Search by name, part number, truck model or rack code (for example `14B`)
- Stock in and out, with a history of every change to a part
- Backup file with stock and history, and restore from it
- CSV import and export
- English and Hindi, following the phone or picked in the app
- Data stored on the device in SQLite (IndexedDB in the browser)

All data in this repository is made up for demonstration.

## Screenshots

Every screen comes in English and Hindi. The app follows the phone's language,
or you can pick one on the Data screen. The parts shown are made-up demo data.

| Home | Parts | Part | Racks | Data |
| --- | --- | --- | --- | --- |
| <img src="docs/screenshots/en-home.png" width="180"> | <img src="docs/screenshots/en-parts.png" width="180"> | <img src="docs/screenshots/en-part.png" width="180"> | <img src="docs/screenshots/en-racks.png" width="180"> | <img src="docs/screenshots/en-data.png" width="180"> |
| <img src="docs/screenshots/hi-home.png" width="180"> | <img src="docs/screenshots/hi-parts.png" width="180"> | <img src="docs/screenshots/hi-part.png" width="180"> | <img src="docs/screenshots/hi-racks.png" width="180"> | <img src="docs/screenshots/hi-data.png" width="180"> |

Top row: English. Bottom row: Hindi.

## Run

```bash
flutter pub get
flutter run
```

## Test

```bash
flutter test
```

## Download

Install an Android APK (Android 7 or newer) from the
[Releases](https://github.com/dtm-67/rack_finder/releases) page.

## Build

```bash
flutter build apk --release
flutter build web --release --base-href /rack_finder/
```

The web build needs `web/sqlite3.wasm`. It was created with
`dart run sqflite_common_ffi_web:setup`.
