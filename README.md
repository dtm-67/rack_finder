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

## Run

```bash
flutter pub get
flutter run
```

## Test

```bash
flutter test
```

## Build

```bash
flutter build apk --release
flutter build web --release --base-href /rack_finder/
```

The web build needs `web/sqlite3.wasm`. It was created with
`dart run sqflite_common_ffi_web:setup`.
