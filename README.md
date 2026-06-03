# Home Services

Urban Company–inspired home services booking app built with Flutter, Riverpod, and Firebase.

## Documentation

- [Architecture, Firestore schema, navigation, implementation guide](docs/ARCHITECTURE.md)

## Getting started

```bash
flutter pub get
flutterfire configure   # generates lib/firebase_options.dart
flutter run
```

Enable **Phone** sign-in in Firebase Console. For emulator testing, add test phone numbers.

Deploy Firestore indexes for bookings: `firebase deploy --only firestore:indexes` (see `firestore.indexes.json`).
Ensure Firestore rules allow authenticated users to read/write their own `users` and `bookings` documents.

## Project status

| Step | Feature | Status |
|------|---------|--------|
| 1 | Folder structure + docs | Done |
| 2 | Core (theme, routing, widgets) | Done |
| 3 | Auth (phone + OTP + session) | Done |
| 4 | Home screen | Done |
| 5 | Service listing + details | Done |
| 6 | Booking flow + My Bookings list | Done |
| 7 | User profile tab | Done |

## Folder structure (summary)

```
lib/
├── app/           # MaterialApp.router
├── core/          # Theme, routing, shared widgets, Firebase providers
└── features/      # auth, home, services, booking, profile, shell
    └── [feature]/
        ├── domain/
        ├── data/
        └── presentation/
```
