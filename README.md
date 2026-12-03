# SkyWatch Weather App ⛅

A production-quality, clean-architecture Flutter application built for an internship technical task. It fetches and displays real-time weather forecasts and city geocoding using **Open-Meteo**, managed with **Riverpod**, and backed by offline local storage and GPS location services.

---

## 🚀 Features

- **Branded Animated Splash Screen**: Custom widget-based animated logo with smooth page route transitions, pre-loading cached weather data in the background.
- **Dynamic Weather Condition Cards**: Displays temperature, feels-like, humidity, wind speed, pressure, daily high/low, condition status, and custom vector icons mapped from WMO codes.
- **Dynamic Condition Backgrounds**: Animated color gradients that dynamically adapt to current weather conditions (Clear, Rain, Snow, Thunderstorm, Fog, Overcast) and time of day (Day / Night).
- **Auto-Complete City Search**: Live debounced (400ms) geocoding search for finding cities worldwide.
- **GPS Location Detection**: One-tap "Use My Location" functionality with permission handling.
- **Seamless Refresh Experience**: Supports both pull-to-refresh (`RefreshIndicator`) and App Bar refresh button.
- **Non-blocking Refresh & Cache Resilience**: When refreshing fails, previous data remains intact while showing a floating action banner (SnackBar) with a retry action.
- **Offline First Cache**: Offline badge ("Offline, showing data from {time}") displays automatically when opening without connection.

---

## 🛠 Tech Stack

- **Framework**: Flutter (Latest Stable), Dart Null Safety, Material 3 Design
- **API**: [Open-Meteo Forecast API](https://open-meteo.com/en/docs) & [Geocoding API](https://open-meteo.com/en/docs/geocoding-api) (Free, no API key required)
- **State Management**: `flutter_riverpod` (`Notifier` & immutable state)
- **Networking**: `dio` with configured timeouts
- **Local Cache**: `shared_preferences` (JSON serialization)
- **GPS Location**: `geolocator` with permission checks
- **Utilities**: `intl` (date/time formatting)

---

## 🏛 Architecture & Data Flow

This app strictly follows **Feature-First Clean Architecture**:

```
lib/
├── app.dart                        # MaterialApp, light & dark theme setup
├── main.dart                       # App entrypoint & ProviderScope overrides
├── core/
│   ├── constants/                  # API endpoints, storage keys, timeouts
│   ├── error/                      # Failure sealed class hierarchy
│   ├── network/                    # Configured Dio HTTP Client
│   ├── theme/                      # App theme & dynamic gradients
│   └── utils/                      # Weather code mapper, debouncer, formatters
└── features/
    ├── splash/
    │   └── presentation/           # SplashScreen widget
    └── weather/
        ├── data/
        │   ├── datasources/        # WeatherRemoteDataSource & WeatherLocalDataSource
        │   ├── models/             # WeatherModel & LocationModel (fromJson/toJson)
        │   └── repositories/       # WeatherRepositoryImpl
        ├── domain/
        │   ├── entities/           # Weather & GeoLocation (Plain Dart)
        │   └── repositories/       # WeatherRepository interface
        └── presentation/
            ├── providers/          # WeatherState & WeatherNotifier (Riverpod)
            ├── screens/            # WeatherScreen
            └── widgets/            # Reusable UI components
```

### Architecture Diagram (Mermaid)

```mermaid
graph TD
    UI[WeatherScreen / Widgets] -->|Reads / Dispatches| Notifier[WeatherNotifier]
    Notifier -->|Mutates| State[WeatherState]
    Notifier -->|Calls| Repo[WeatherRepositoryImpl]
    Repo -->|Remote API| RemoteDS[WeatherRemoteDataSourceImpl]
    Repo -->|Local Storage| LocalDS[WeatherLocalDataSourceImpl]
    Repo -->|Device GPS| Geolocator[Geolocator API]
    RemoteDS -->|HTTP Requests| OpenMeteo[Open-Meteo REST API]
    LocalDS -->|JSON Storage| Prefs[SharedPreferences]
```

---

## 🔄 State Management & Resilience

The app manages state using a single immutable class `WeatherState`:

- `weather`: Nullable `Weather` entity holding current data.
- `isLoading`: Initial full-screen skeleton loading indicator.
- `isRefreshing`: True during background re-fetch (keeps existing UI visible).
- `failure`: Nullable `Failure` subclass for error handling.
- `isFromCache`: Boolean flag denoting whether data was loaded offline.
- `searchResults`: List of `GeoLocation` search results.
- `isSearching`: Debounced auto-complete loading indicator.

### Refresh / Loading / Error State Matrix

| Scenario | `weather` | `isLoading` | `isRefreshing` | `failure` | UI Output |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **First App Launch** | `null` | `true` | `false` | `null` | `LoadingSkeleton` |
| **First Load Failure** | `null` | `false` | `false` | `Failure` | Full-screen `ErrorView` + Retry button |
| **Successful Load** | `Weather` | `false` | `false` | `null` | Main Weather UI |
| **Pull to Refresh** | `Weather` | `false` | `true` | `null` | Main Weather UI + Top Progress Bar |
| **Refresh Failure** | `Weather` | `false` | `false` | `Failure` | **Main Weather UI intact** + Floating SnackBar with Retry |
| **Offline Mode** | `Weather` | `false` | `false` | `null` | Main Weather UI + `OfflineBanner` |

---

## ⚠️ Error Handling Table

Raw exceptions (`DioException`, `SocketException`, `PlatformException`) are intercepted in `WeatherRepositoryImpl` and mapped to user-friendly typed `Failure` objects:

| Failure Type | Trigger Condition | User Message |
| :--- | :--- | :--- |
| `NoInternetFailure` | Network down or `SocketException` | "No internet connection. Please check your network." |
| `TimeoutFailure` | Request connection/receive > 10s | "Request timed out. Please try again." |
| `CityNotFoundFailure` | Empty result from Geocoding API | "No weather data found for '{city}'. Please check the spelling." |
| `RateLimitFailure` | HTTP 429 Too Many Requests | "Too many requests. Please wait a moment and try again." |
| `ServerFailure` | HTTP 5xx responses | "Server error occurred ({statusCode})." |
| `LocationPermissionFailure` | GPS permission denied | "Location permission was denied." |
| `LocationServiceFailure` | Location services turned off | "Location services are disabled on your device." |
| `UnknownFailure` | Unexpected errors | "An unexpected error occurred. Please try again." |

---

## 💡 Assumptions Made

1. **Default City**: If no cached data exists and GPS is not invoked on initial launch, the app defaults to London.
2. **Timezone Handling**: Open-Meteo's `timezone=auto` parameter is used to correctly adjust timestamps to the target location's local timezone.
3. **No Code Generation**: Pure Riverpod `Notifier` classes and manual JSON factory methods are used to avoid heavy build runner code generation dependencies.

---

## 🎁 Bonus Features Implemented

- ✅ **GPS Location Fetching**: GPS location detection using `geolocator` with comprehensive permission checks.
- ✅ **Offline Cache & Badge**: Saved weather state in `SharedPreferences` with timestamp and offline warning banner.
- ✅ **Debounced Search**: 400ms debounced input search preventing API rate overload.

---

## 📸 Screenshots

| Splash Screen | Weather Screen | City Search |
| :---: | :---: | :---: |
| ![Splash Screen](./assets/screenshots/splash_screen.png) | ![Weather Screen](./assets/screenshots/weather_screen.png) | ![City Search](./assets/screenshots/city_search.png) |

---

## ⚙️ How to Run Locally

### Prerequisites

- Flutter SDK (>=3.0.0)
- Android Studio / VS Code with Flutter extension
- Connected Android/iOS Device or Emulator

### Steps

1. **Clone the repository**:
   ```bash
   git clone https://github.com/your-username/weather_app.git
   cd weather_app
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Run unit tests**:
   ```bash
   flutter test
   ```

4. **Launch application**:
   ```bash
   flutter run
   ```

---

## 🔮 Future Improvements

- 7-day extended forecast carousel with interactive charts.
- Hourly temperature trend graphs using `fl_chart`.
- Multi-city favorite list persisted in SQLite / Drift database.
