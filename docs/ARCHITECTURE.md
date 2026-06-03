# Home Services — Architecture & Implementation Guide

Urban Company–inspired Flutter app with **Clean Architecture**, **MVVM**, **Riverpod**, and **Firebase**.

---

## Folder Structure

```
lib/
├── main.dart                 # Entry: Firebase init, ProviderScope, runApp
├── app/
│   └── app.dart              # MaterialApp.router, theme, global config
│
├── core/                     # Shared across all features
│   ├── constants/            # App strings, route names, Firestore collection IDs
│   ├── theme/                # Colors, typography, ThemeData
│   ├── utils/                # Validators, formatters, extensions
│   ├── errors/               # Failure types, exception mapping
│   ├── widgets/              # Reusable UI: buttons, loaders, error views
│   ├── routing/              # go_router config, redirects, auth guards
│   └── services/             # Firebase bootstrap, local session storage
│
└── features/                 # One folder per business capability
    ├── auth/
    │   ├── domain/           # Pure Dart: entities, repo contracts, use cases
    │   ├── data/             # Firebase + models + repo implementations
    │   └── presentation/     # MVVM: providers (VM), screens, widgets
    ├── home/
    ├── services/
    ├── booking/
    ├── profile/
    └── shell/                # Main scaffold with bottom navigation
```

### Layer responsibilities

| Layer | Role | Depends on |
|-------|------|------------|
| **domain** | Business rules, entities, abstract repositories | Nothing (pure Dart) |
| **data** | API/Firestore, DTO models, repository impl | domain |
| **presentation** | UI, ViewModels (Riverpod), navigation | domain (+ data via providers) |

### Feature module pattern (example: `booking`)

```
booking/
├── domain/entities/booking_entity.dart
├── domain/repositories/booking_repository.dart
├── data/models/booking_model.dart
├── data/datasources/booking_remote_datasource.dart
├── data/repositories/booking_repository_impl.dart
└── presentation/
    ├── providers/booking_providers.dart
    ├── screens/schedule_screen.dart
    └── widgets/booking_summary_card.dart
```

---

## Firestore Collections Design

```
users/{userId}
├── phoneNumber: string
├── createdAt: timestamp
├── updatedAt: timestamp
└── profile: map | null
    ├── fullName: string
    ├── address: string
    ├── city: string
    ├── pincode: string
    ├── landmark: string | null
    └── isComplete: boolean

categories/{categoryId}
├── name: string
├── iconName: string
├── sortOrder: number
└── isActive: boolean

services/{serviceId}
├── categoryId: string
├── name: string
├── description: string
├── price: number
├── durationMinutes: number
├── rating: number
├── reviewCount: number
├── imageUrl: string
├── benefits: array<string>
├── isFeatured: boolean
└── isActive: boolean

reviews/{reviewId}
├── serviceId: string
├── userId: string
├── userName: string
├── rating: number
├── comment: string
└── createdAt: timestamp

bookings/{bookingId}
├── userId: string
├── serviceId: string
├── serviceName: string
├── categoryId: string
├── scheduledDate: string        # yyyy-MM-dd
├── timeSlot: string             # e.g. "10:00 AM - 12:00 PM"
├── address: string
├── city: string
├── pincode: string
├── estimatedPrice: number
├── status: string               # pending|confirmed|in_progress|completed|cancelled
├── createdAt: timestamp
└── updatedAt: timestamp
```

### Indexes (recommended)

- `services`: `categoryId` + `isActive`
- `bookings`: `userId` + `createdAt` (desc)
- `reviews`: `serviceId` + `createdAt`

---

## Navigation Flow

```mermaid
flowchart TD
    Start([App Launch]) --> AuthCheck{Logged in?}
    AuthCheck -->|No| Login[Phone Login]
    AuthCheck -->|Yes| Shell[Main Shell]
    Login --> OTP[OTP Verification]
    OTP --> Shell
    Shell --> Home[Home Tab]
    Shell --> Bookings[My Bookings Tab]
    Shell --> Profile[Profile Tab]
    Home --> CategoryList[Service Listing]
    CategoryList --> ServiceDetail[Service Details]
    ServiceDetail --> BookNow{Profile complete?}
    BookNow -->|No| CompleteProfile[Complete Profile]
    BookNow -->|Yes| Schedule[Schedule Service]
    CompleteProfile --> Schedule
    Schedule --> Confirm[Booking Confirmation]
    Confirm --> Bookings
```

### Route map

| Path | Screen |
|------|--------|
| `/login` | Phone number entry |
| `/otp` | OTP verification |
| `/` | Home (shell tab) |
| `/category/:id` | Service listing |
| `/service/:id` | Service details |
| `/profile/complete` | Profile form (booking gate) |
| `/booking/schedule` | Date & time slot |
| `/booking/confirm` | Booking summary |
| `/bookings` | My bookings (shell tab) |
| `/profile` | User profile (shell tab) |
| `/profile/edit` | Edit profile |

---

## Screens & Widgets Breakdown

| Screen | Key widgets |
|--------|-------------|
| Phone Login | `PhoneInputField`, `PrimaryButton`, `AppLogo` |
| OTP Verify | `OtpInputField`, `ResendOtpTimer` |
| Home | `SearchBar`, `CategoryGrid`, `FeaturedServicesList`, `RecommendedServicesList` |
| Service Listing | `ServiceListTile`, `CategoryHeader` |
| Service Details | `ServiceHeroImage`, `BenefitsList`, `ReviewsSection`, `BookNowButton` |
| Complete Profile | `ProfileForm`, `AddressField` |
| Schedule | `DatePickerStrip`, `TimeSlotGrid`, `BookingSummaryCard` |
| Confirmation | `BookingDetailsCard`, `ConfirmButton` |
| My Bookings | `BookingCard`, `StatusChip` |
| Profile | `ProfileHeader`, `MenuTile`, `AddressCard` |

---

## Step-by-Step Implementation Order

1. **Core** — theme, constants, shared widgets, routing skeleton  
2. **Auth** — phone login → OTP → session persistence → redirect  
3. **Home** — categories grid, search UI, featured/recommended (mock or Firestore)  
4. **Services** — listing by category, detail screen  
5. **Profile gate** — complete profile only when booking  
6. **Booking** — schedule → confirm → Firestore write  
7. **My Bookings** — list with status filters  
8. **Profile** — view/edit, booking history link  
9. **Firebase seed** — categories & services sample data  
10. **Polish** — loading states, error handling, responsive layout  

---

## Firebase Setup (required before OTP works)

1. Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com).
2. Enable **Phone** authentication.
3. Add Android/iOS/Web apps and download config files.
4. Run: `dart pub global activate flutterfire_cli` then `flutterfire configure`.
5. For Android emulator OTP testing, add test phone numbers in Firebase Console.

---

## State Management (Riverpod)

- `Provider` — repositories, Firebase instances  
- `NotifierProvider` / `AsyncNotifier` — ViewModels with loading/error states  
- `StreamProvider` — auth state, bookings list  
- `ref.listen` — navigation side-effects (e.g. OTP success → home)

---

## MVVM Mapping

| MVVM | Flutter |
|------|---------|
| Model | domain entities + data models |
| View | `screens/` + `widgets/` |
| ViewModel | `presentation/providers/` (Riverpod Notifiers) |

Views observe ViewModels via `ref.watch`; user actions call `ref.read(viewModel.notifier).method()`.
