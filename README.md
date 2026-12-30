# Rack Finder

An offline stock app for a truck spare parts store, built with Flutter.

- Parts catalogue: part number, name, brand, compatible truck models, price
- Several rack/shelf locations per part, each with its own quantity
- Visual rack view, filled where there is stock
- Adjustable rack layout: 1 to 99 racks, with rows from A up to L
- Search by name, part number, truck model or rack code (for example `14B`)
- Stock in and out, with a history of every change to a part
- Backup file with stock, history and rack layout, and restore from it
- CSV import and export
- English and Hindi, following the phone or picked in the app
- Data stored on the device in SQLite (IndexedDB in the browser)

All data in this repository is made up for demonstration.

## Rack layout

The app starts with 36 racks and rows A to G. To match your shop, open
**Racks**, tap **Rack layout**, then set the number of racks and the last row.
Every rack has the same rows.

- A layout cannot be made smaller while parts are listed in the places it would
  remove, even with a quantity of 0. The app shows which places to clear first.
- CSV rows with a rack outside the layout are skipped and reported.
- Backup files include the layout. Backups from older versions still restore,
  but versions before 1.4.0 cannot open backups made by 1.4.0 or later.

## Screenshots

Every screen comes in English and Hindi. The app follows the phone's language,
or you can pick one on the Data screen. The parts shown are made-up demo data.

| Home | Parts | Part | Racks | Rack layout | Data |
| --- | --- | --- | --- | --- | --- |
| <img src="docs/screenshots/en-home.png" width="180"> | <img src="docs/screenshots/en-parts.png" width="180"> | <img src="docs/screenshots/en-part.png" width="180"> | <img src="docs/screenshots/en-racks.png" width="180"> | <img src="docs/screenshots/en-layout.png" width="180"> | <img src="docs/screenshots/en-data.png" width="180"> |
| <img src="docs/screenshots/hi-home.png" width="180"> | <img src="docs/screenshots/hi-parts.png" width="180"> | <img src="docs/screenshots/hi-part.png" width="180"> | <img src="docs/screenshots/hi-racks.png" width="180"> | <img src="docs/screenshots/hi-layout.png" width="180"> | <img src="docs/screenshots/hi-data.png" width="180"> |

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

The APK is signed with the debug key, like every release here, so it installs
over an older one.

For Google Play, run `tool/make_upload_key.sh` once, then
`flutter build appbundle --release`. Listing text and images are in
[store](store/listing.md).

The web build needs `web/sqlite3.wasm`. It was created with
`dart run sqflite_common_ffi_web:setup`.

## Privacy

See the [privacy policy](docs/privacy-policy.md).
