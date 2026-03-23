# MetoSense

MetoSense is a Flutter health monitoring application that combines:

- Firebase Authentication and Firestore user/device data
- MQTT real-time sensor streaming (HiveMQ Cloud over TLS)
- A dashboard for live biometrics visualization
- Multi-platform Flutter targets (Android, iOS, Web, Desktop)


## Demo Video

[![Watch Demo Video](docs/1.jpeg)](docs/meto_video.mp4)

Click the thumbnail to play the demo video.

## Features

- User onboarding flow with welcome, registration, and login screens
- Device-aware account workflow (registration and login tied to `deviceId`)
- Real-time telemetry updates via MQTT topic subscription
- Live readings state management with `provider`
- Light and dark theme support

## Screenshots

![MetoSense Screenshot 2](docs/2.jpeg)
![MetoSense Screenshot 3](docs/3.jpeg)
![MetoSense Screenshot 4](docs/4.jpeg)
![MetoSense Screenshot 5](docs/5.jpeg)


## Tech Stack

- Framework: Flutter
- Language: Dart (SDK `^3.10.4`)
- State Management: `provider`
- Backend/Auth/DB: `firebase_core`, `firebase_auth`, `cloud_firestore`
- Messaging: `mqtt_client` (HiveMQ Cloud)

## Current App Flow

1. `main()` initializes Firebase.
2. If a user is already authenticated, profile data is loaded from Firestore into `RegisterProvider`.
3. App routes user to:
	 - `/welcome` when signed out
	 - `/dashboard` when signed in
4. On dashboard, app connects to MQTT using the logged-in `deviceId` and subscribes to topic:
	 - `metosense/{deviceId}`
5. Incoming MQTT JSON payloads update live reading state:
	 - `heart_rate` -> heart rate
	 - `o2` -> SpO2 and VO2% value source
	 - `co2` -> CO2 / VCO2

## Project Structure

```text
lib/
	main.dart                          # App bootstrap, providers, routes, MQTT connect/disconnect
	auth_service.dart                  # Auth + Firestore domain logic
	theme_data.dart                    # Light/dark app themes
	mqtt/
		hivemq_mqtt_config.dart          # MQTT host/port/topic/user/pass configuration
		hivemq_mqtt_service.dart         # MQTT client lifecycle + payload parsing
	screens/
		welcome_screen/
		register_screen/
			register_provider.dart         # Registration/login/profile state
		dashboards/
			dashboard_screen.dart
			live_sensor_readings.dart      # Real-time sensor model + connection state
	progress_indicators/
assets/
	fonts/
	icons/
	illustrations/
```

## Prerequisites

- Flutter SDK installed and on PATH
- Dart SDK compatible with `^3.10.4`
- Android Studio or VS Code + Flutter/Dart extensions
- Platform toolchains as needed:
	- Android SDK for Android
	- Xcode for iOS/macOS (macOS only)
	- Desktop toolchains for Windows/Linux
- Firebase project configured for this app

## Setup

1. Clone repository.
2. Install dependencies:

```bash
flutter pub get
```

3. Configure Firebase:
	 - Android config file should exist at `android/app/google-services.json`
	 - Ensure Firebase app settings match your package identifiers for each platform
	 - If needed, add iOS `GoogleService-Info.plist` under the Runner project

4. Verify Flutter environment:

```bash
flutter doctor
```

## Run The App

```bash
flutter run
```

Common target examples:

```bash
flutter run -d android
flutter run -d chrome
flutter run -d windows
```

## Build

```bash
flutter build apk
flutter build appbundle
flutter build ios
flutter build web
flutter build windows
```

## Configuration Notes

### 1) MQTT Configuration

Current MQTT settings are defined in `lib/mqtt/hivemq_mqtt_config.dart`:

- `host`
- `port` (TLS, currently `8883`)
- `username`
- `password`
- topic template: `metosense/{deviceId}`

The app resolves the actual topic using the logged-in user's `deviceId`.

### 2) Firebase/Auth/Firestore

The app expects:

- Firebase Auth enabled
- Firestore collection/document structure that maps user + device profile data used by `AuthService` and `RegisterProvider`

If login/registration succeeds but dashboard data is missing, verify Firestore fields:

- `name`
- `email`
- `deviceId`
- `gender`
- `age`
- `height`
- `weight`

## Sensor Payload Contract

Expected MQTT payload is JSON with numeric fields:

```json
{
	"co2": 430,
	"o2": 98,
	"heart_rate": 72
}
```

Parsing behavior in `HiveMqttService`:

- `co2` updates both `co2` and `vco2Ppm`
- `o2` updates `spo2` and `vo2Percent`
- `heart_rate` updates `heartRate`

## Security Recommendations

Important: MQTT credentials are currently in source code. For production, move secrets out of code.

Recommended approaches:

- Use secure backend token exchange for MQTT auth
- Inject environment-specific values at build time (`--dart-define`)
- Restrict MQTT ACLs per device/topic
- Rotate credentials periodically

## Testing

Run tests:

```bash
flutter test
```

Default widget test file exists at `test/widget_test.dart` and can be expanded for:

- Register/login flow tests
- Provider state tests
- MQTT payload parsing tests

## Linting And Analysis

```bash
flutter analyze
```

Lint rules are configured via `analysis_options.yaml` and `flutter_lints`.

## Troubleshooting

- Firebase init fails:
	- Verify `google-services.json` path and Android Gradle plugin integration.
- MQTT does not connect:
	- Check host/port/credentials, network availability, and topic ACL permissions.
- No live data on dashboard:
	- Verify correct `deviceId` is stored and topic resolves to an active publisher.
- Build issues after dependency changes:

```bash
flutter clean
flutter pub get
```

## Version

- App version: `1.0.0+1` (from `pubspec.yaml`)

## License

Add your license information here (for example, MIT, Apache-2.0, or Proprietary).
