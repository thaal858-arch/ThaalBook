# ThaalBook

A Flutter Windows restaurant daybook app.

## First MVP
- Add bills with bill number, amount, restaurant time, and payment mode.
- Payment modes: Cash, UPI, Card, Bank Transfer, Credit, Others.
- Mark pending bills as settled.
- Cancel a bill before settlement and optionally record a reason.
- Daily closing totals by payment mode. Cancelled bills are excluded from settled sales.
- Local persistence using SharedPreferences.

## Create the Windows runner
This repository contains the Flutter application source. With Flutter installed, from the repository root run:

```bash
flutter create --platforms=windows .
flutter pub get
flutter run -d windows
```

Build a Windows release manually when needed:

```bash
flutter build windows --release
```

No automated build workflow is configured. Development commits go directly to `main`.
