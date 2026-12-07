# Keramik Dinoyo Mobile

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Project structure

The app uses **MVVM with repositories**, organized by feature:

```text
lib/
  config/              Environment-based API URLs
  app/                 App setup, providers, and app-wide navigation
  core/                Shared networking, secure storage, and utilities
  features/
    auth/
      data/              Auth repository and service
      screens/
      viewmodels/
    catalog/
      data/               Product/studio data and repository
      screens/
      viewmodels/
    home/                 Screens and ViewModels
    profile/              Screens and ViewModels
    workshops/
      data/               Workshop models and repository
      screens/
      viewmodels/
      widgets/             Widgets only used by workshops
  shared/
    theme/                 App-wide colors and typography
    widgets/               Widgets reused by multiple features
```

Each feature owns the screens and ViewModels that present it. A ViewModel
coordinates presentation state and reads data through a feature repository;
screens focus on rendering that state. `app/app.dart` wires shared
repositories and ViewModels using Provider.

The three main roles are easy to find: `screens/` display UI, `viewmodels/`
hold screen state and actions, and `data/` provides models and repositories.
`BackToHomeButton` is a reusable visual component, not another MVVM layer.
The workshop feature has a few extra colors in the same `AppColors` palette
because its original design uses slightly different shades.

Authentication and catalog data use the Express API in
`../keramik-dinoyo-be-express`. Workshop listings also use that API. The
backend has no workshop booking or profile update endpoint. Product reviews
are supported by the backend but require a product ID; the current workshop
review screen does not collect one.

## Backend API

The app reads its API configuration only through `ApiConfig`. `API_ENV` selects
`dev` or `prod`; `prod` is the default for debug, profile, and release builds.
For local development, explicitly set `API_ENV=dev`. The development API
defaults to
`http://127.0.0.1:5050/api` on iOS and
`http://10.0.2.2:5050/api` on Android. Set `API_DEV_BASE_URL` to override this
for a physical device. Production requires the deployed backend's HTTPS URL in
`API_PROD_BASE_URL`. Every base URL must end exactly in `/api`. No backend
`.env`, database credentials, or JWT secrets belong in the mobile project.

Start the Express API from its own project directory:

```sh
cd ../keramik-dinoyo-be-express
npm run dev
```

Run Flutter from the mobile project directory:

```sh
# iOS Simulator using the production API by default
flutter run -d ios

# iOS Simulator with a local development backend
flutter run -d ios --dart-define=API_ENV=dev

# Android Emulator using the production API by default
flutter run -d android

# Android Emulator with a local development backend
flutter run -d android --dart-define=API_ENV=dev

# Physical device: use the laptop's Wi-Fi/LAN address
flutter run --dart-define=API_ENV=dev --dart-define=API_DEV_BASE_URL=http://192.168.1.10:5050/api

# Release APK for Android (uses the configured production API by default)
flutter build apk --release

# Override the production URL only when deploying a different backend
flutter run --dart-define=API_ENV=prod --dart-define=API_PROD_BASE_URL=https://backend-domain.example/api
```

Replace `192.168.1.10` with the laptop address (on macOS, `ipconfig getifaddr en0`
is a common way to check it). The phone and laptop must use the same
network, and the firewall must allow port 5050. Android debug builds allow
HTTP cleartext traffic; iOS allows local networking. Use HTTPS for a deployed
backend.

## Google Maps

The Android app displays an interactive Google Map around Dinoyo. Enable
**Maps SDK for Android** and billing in Google Cloud, then restrict the API key
to this Android app (`com.example.keramik_dinoyo_mobile`) and its signing
certificate SHA-1 (debug for development, release for publishing). Restrict the
key to the Maps SDK for Android. Keep the key out of source control. Add it to
the ignored `android/local.properties` file:

```properties
MAPS_API_KEY=your_restricted_key
```

Alternatively, provide `MAPS_API_KEY` as an environment variable when
building. The map is centered on the Dinoyo area; the route button opens Google
Maps with the studio address.

Authentication calls `POST /api/register`, `POST /api/login`, `GET /api/me`,
and `POST /api/logout` using Bearer JWT tokens. The app stores the token in
secure storage. Catalog screens call `GET /api/products`,
`GET /api/products/:id`, `GET /api/categories`, and `GET /api/shops`. Product
pagination is returned in the top-level `pagination` object. Workshop listing
uses `GET /api/workshops`. Transactions and product reviews have backend
endpoints but are not connected to mobile purchase/review flows yet. Profile
editing, workshop booking, and the Dinoyo tour have no matching backend
endpoint. Admin-only CRUD, dashboard, audit, AI analysis, and upload signature
routes are not exposed as customer app actions.
