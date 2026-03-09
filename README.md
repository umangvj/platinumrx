# PlatinumRx

A Flutter-based pharmacy e-commerce app featuring product browsing, search, cart management, and offline-first data access.

---

## Features

- Browse and search products from the FakeStore API
- Add/remove items and manage cart quantities
- Offline support with smart 30-minute cache (Isar local DB)
- Offline banner with last sync time indicator
- Pull-to-refresh for manual data reload
- Shimmer loading states and empty/error states

---

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter (Dart ^3.11.1) |
| State Management | flutter_bloc ^9.1.1 |
| Local Database | Isar ^3.1.0+1 |
| Dependency Injection | GetIt ^8.0.3 |
| Functional Error Handling | dartz ^0.10.1 |
| HTTP Client | http ^1.4.0 |
| Connectivity | connectivity_plus ^6.1.4 |
| Image Caching | cached_network_image ^3.4.1 |
| Fonts | google_fonts ^6.2.1 (Manrope) |
| Testing | mocktail ^1.0.4 |
| API | [FakeStore API](https://fakestoreapi.com) |

---

## Setup Instructions

### Prerequisites

- Flutter SDK (stable channel) — [install guide](https://docs.flutter.dev/get-started/install)
- Dart SDK ^3.11.1 (bundled with Flutter)
- Android Studio / Xcode for emulator, or a physical device
- Git

Verify your environment:
```bash
flutter doctor
```

### Installation

```bash
# Clone the repository
git clone https://github.com/your-org/platinumrx.git
cd platinumrx

# Install dependencies
flutter pub get

# Run code generation (for Isar models)
dart run build_runner build --delete-conflicting-outputs
```

### Run the App

```bash
# Debug mode (default device)
flutter run

# Specific platform
flutter run -d android
flutter run -d ios
```

### Run Tests

```bash
# All tests
flutter test

# With coverage
flutter test --coverage
```

---

## Architecture

PlatinumRx follows **Clean Architecture** with three layers per feature, enforcing a strict unidirectional dependency rule: Presentation → Domain ← Data.

```
lib/
├── core/
│   ├── constants/       # API base URL, cache TTL
│   ├── errors/          # Failure types (ServerFailure, CacheFailure, NetworkFailure)
│   ├── network/         # NetworkInfo abstraction (connectivity check)
│   ├── theme/           # AppTheme (Material 3), AppColors
│   ├── utils/           # Shared utilities (date formatting)
│   └── widgets/         # Shared UI components (shimmer, offline banner, etc.)
│
├── features/
│   ├── products/
│   │   ├── domain/      # Product entity, ProductRepository interface
│   │   ├── data/        # ProductModel, remote + local data sources, repo impl
│   │   └── presentation/# ProductBloc, ProductListScreen, ProductCard
│   │
│   ├── cart/
│   │   ├── domain/      # CartItem entity, CartRepository interface
│   │   ├── data/        # CartItemModel (Isar), local data source, repo impl
│   │   └── presentation/# CartBloc, CartScreen, CartItemTile
│   │
│   └── home/            # Bottom navigation (IndexedStack, 4 tabs)
│
├── injection_container.dart  # GetIt service locator registration
└── main.dart                 # App entry point, MultiBlocProvider setup
```

### Data Flow

```
UI Event
  → BLoC (event handler)
    → Repository (domain interface)
      → Remote DataSource (HTTP) or Local DataSource (Isar)
        → Either<Failure, T> returned up the chain
          → BLoC emits new State
            → UI rebuilds
```

### Offline-First Caching

1. On app launch, BLoC requests products via `ProductRepository`
2. Repository checks `SyncMeta` — if cache age < 30 minutes, returns local Isar data
3. If stale or empty, fetches from FakeStoreAPI, persists to Isar, updates sync timestamp
4. If network fails and cache exists, returns cached data with a `NetworkFailure` flag
5. UI shows `OfflineBanner` when serving stale/cached data

---

## Design Decisions & Trade-offs

| Decision | Rationale | Trade-off |
|---|---|---|
| **BLoC** over Provider / Riverpod | Explicit event→state contract makes logic fully testable without UI; scales well in teams | Significantly more boilerplate per feature vs Riverpod |
| **Isar** over Hive / SQLite | Type-safe schemas via code-gen, faster reads, no manual serialization | Larger native binary (~1.5 MB); requires build_runner step |
| **Offline-first with 30-min TTL** | App is usable on poor/no connectivity; reduces redundant network calls | Data can be up to 30 minutes stale; manual refresh required for real-time accuracy |
| **dartz Either** for error handling | Errors are first-class values — callers are forced to handle both success and failure paths at compile time | Steeper learning curve; unfamiliar to developers without FP background |
| **GetIt** (service locator) over injectable / Riverpod DI | Zero codegen, simple to configure, easy to understand | Less compile-time safety than generated DI; global mutable state can complicate testing if not reset between tests |
| **FakeStore API** | No backend needed; enables full demo with real HTTP calls | Product data is generic retail, not pharmacy-specific; no auth, inventory, or prescription workflows |
| **Clean Architecture layers** | Domain layer has zero Flutter/platform dependencies — business logic is portable and unit-testable in isolation | Higher file count and indirection; can feel over-engineered for a small app |

---

## Testing

Tests live in `test/` and mirror the feature structure:

- **Remote DataSource tests** — mock HTTP client, assert correct parsing and error mapping
- **Repository tests** — mock data sources, assert caching logic and failure propagation
- **BLoC tests** — mock repository, assert correct state sequences for each event

```bash
flutter test
```
