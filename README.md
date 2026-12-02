# TickrIQ (`tickr_iq_final`)

TickrIQ is a Flutter mobile application for stock portfolio tracking, real-time market alerts, and location-aware capital gains tax previews. Built with a Feature-First Clean Architecture and BLoC state management, it combines cloud-synced trade lot tracking with on-device OCR ticker scanning and GPS state tax detection.

## Key Features

* **Lot-Based Portfolio Tracking (`portfolio`):** Stores individual trade lots per ticker (`users/{uid}/holdings/{ticker}/lots/{lotId}`) alongside aggregated position summaries (`users/{uid}/holdings/{ticker}`) to preserve cost basis, share counts, and purchase dates for short-term vs. long-term holding periods.
* **Capital Gains Tax Preview (`tax_preview` & `settings`):** Estimates federal and state capital gains taxes based on filing status (Single / Married Filing Jointly), estimated taxable income, and home state.
* **GPS State Tax Detection:** Uses `geolocator` and OpenStreetMap Nominatim HTTP reverse geocoding (`LocationTaxService`) to detect the user's U.S. state and automatically apply the corresponding capital gains tax rate.
* **On-Device OCR Ticker Scanner (`scanner`):** Uses Google ML Kit (`google_mlkit_text_recognition`) with `camera` and `image_picker` to extract stock tickers and company names from brokerage statements or receipts completely offline.
* **Authentication & Push Alerts (`auth` & `alerts`):** Secures user data with Firebase Authentication, `GoRouter` declarative navigation, and Firebase Cloud Messaging (FCM) alerts.

## Tech Stack & Architecture

* **Framework:** Flutter & Dart (Material Design 3)
* **State Management & Navigation:** `flutter_bloc`, `go_router`
* **Backend & Cloud:** Firebase Auth, Cloud Firestore, Firebase Cloud Messaging
* **Sensors & On-Device ML:** `geolocator`, `http`, `camera`, `image_picker`, `google_mlkit_text_recognition`
* **Data Visualization:** `fl_chart`

### Project Structure

```text
lib/
├── core/
|   |-- router/         # Gorouter    
│   ├── services/       # LocationTaxService (HTTP reverse geocoding) & OCR services
│   └── theme/          # TickrColors and Material 3 theme definitions
└── features/
    ├── alerts/         # FCM notifications and market news briefs
    ├── auth/           # Firebase Auth BLoC and login/signup flows
    ├── portfolio/      # Holding & HoldingLot models, FirestorePortfolioRepository
    ├── scanner/        # Camera & gallery ML Kit ticker recognition
    ├── search/         # Ticker lookup and market data
    ├── settings/       # TaxProfile view, filing status, and GPS state selector
    |── splash/         # Animations
    └── tax_preview/    # StateTaxRates and capital gains estimation engine

## Getting Started

1. Install dependencies
Bash
flutter pub get

2. Configure Firebase & Platform Permissions:

Place google-services.json in android/app/ (and GoogleService-Info.plist in ios/Runner/ if targeting iOS).

Ensure INTERNET, ACCESS_FINE_LOCATION, ACCESS_COARSE_LOCATION, and CAMERA permissions are declared in android/app/src/main/AndroidManifest.xml.

3. Run the application

flutter run

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
