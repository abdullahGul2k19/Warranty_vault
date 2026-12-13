# WarrantyVault - Assignment 2 (UI and Navigation)

Flutter app for tracking purchase receipts and warranty / replacement deadlines.
Group: Abdullah Gul (B24S0133CS040), Noor Eman (B24S0087CS048), Moaz Hasan (B24S0361CS032).

## Run
1. Install Flutter and Android Studio, run `flutter doctor`.
2. `git clone https://github.com/abdullahGul2k19/Warranty_vault.git`
3. `cd Warranty_vault && flutter pub get`
4. Start an emulator (or connect a phone) and run `flutter run`.

No packages beyond Flutter are needed in this assignment. All data is dummy data (`lib/data/dummy_data.dart`).

## Screens built (7 + dialog)
1. Dashboard (start, Home tab)  2. Purchase List (search + filters)  3. Add / Edit Purchase (validation errors, date picker, live end-date preview)
4. Purchase Details  5. Receipt Vault (+ full-size viewer)  6. Claim Pack  7. Settings  - plus the Delete confirmation dialog.

## Structure
- `lib/theme/app_theme.dart` central colours, spacing, text styles, ThemeData
- `lib/widgets/` shared components: AppButton, StatusPill, PurchaseCard, LabeledField, EmptyState, InfoRow/InfoCard, confirm dialog
- `lib/navigation/` bottom tabs (`main_shell.dart`) and stack navigation helpers (`app_nav.dart`)
- `lib/screens/`, `lib/models/`, `lib/data/`
