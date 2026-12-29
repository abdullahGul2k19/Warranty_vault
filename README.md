# WarrantyVault

Android app (Flutter) that keeps purchase records, receipt photos and
replacement / warranty deadlines on the device.

**Group:** Warranty Vault
**Members:** Abdullah Gul (B24S0133CS040), Noor Eman (B24S0087CS048), Moaz Hasan (B24S0361CS032)
**Course:** Mobile Application Development, Assignment 3 (Data and Functionality)

## Features
- Add, view, edit and delete purchases (delete asks for confirmation)
- Data stored locally in SQLite and kept after the app is closed and reopened
- Replacement and warranty end dates, days left and status (Active / Ending soon / Expired) calculated automatically
- Receipt or warranty-card photo from camera or gallery, copied into the app folder
- Claim Pack summary with the receipt photo
- Receipt Vault with thumbnails and a full-size zoom viewer
- Search by product or shop, and filter by status
- Dashboard counts
- Settings: ending-soon threshold (saved), Delete all data
- Form validation with messages next to each field
- No remaining dummy data

## Tech stack
Flutter, Dart, sqflite (SQLite), image_picker, path_provider, path.

## Project structure
- `lib/data/` database_helper.dart (SQLite), purchase_store.dart, app_settings.dart, image_service.dart
- `lib/models/` Purchase model and date/status rules
- `lib/screens/` the 7 screens
- `lib/widgets/` shared components
- `lib/navigation/` bottom tabs and stack navigation
- `lib/theme/` colours, spacing and text styles

## Database
Table `purchases`: purchase_id (PK), product_name, shop_name, price, purchase_date,
replacement_days, warranty_months, receipt_image_path, created_at.
Table `settings`: key (PK), value (warning_days). End dates, days left and status are
calculated when needed and are not stored.

## Setup
1. Install Flutter and Android Studio, then run `flutter doctor`.
2. `git clone https://github.com/abdullahGul2k19/Warranty_vault.git`
3. `cd Warranty_vault`
4. `flutter pub get`
5. Start an Android emulator or connect a phone with USB debugging on.
6. `flutter run`

The app targets Android. No internet or account is needed.

## Requirements status
See the table in the Assignment 3 report. Summary: FR01 to FR07 (Must) are Done.