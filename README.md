# CampusChart

CampusChart is a Flutter study companion MVP for university students. The current build is an offline, local-demo experience with adaptive layouts for mobile, tablet, and desktop. It includes a study dashboard, courses and task tracking, progress visualizations, curated open learning resources, study-group and music discovery screens, subscription information, and privacy controls.

## Run locally

Install Flutter 3.50 or newer using the [Flutter SDK guide](https://docs.flutter.dev/get-started/install), then from this directory run:

```sh
flutter pub get
flutter run
```

Runner projects for Android, iOS, Windows, and web are included. Select an available Android emulator/device, iOS simulator/device (macOS with Xcode required), Windows desktop target, or run the web build in a browser. To build the browser version for local preview:

```sh
flutter build web
```

To run the focused widget tests and analyzer:

```sh
flutter test
flutter analyze
```

Enable desktop support for your platform with Flutter's documented setup if it is not already enabled. Windows desktop builds require the Flutter Windows toolchain and Visual Studio C++ desktop workload; iOS builds and signing require macOS and Xcode.

On Windows, plugin-based development also requires Windows Developer Mode or an elevated build terminal for Flutter to create plugin symlinks. Android builds require Android Studio/SDK and accepted Android SDK licenses.

## Web hosting

GitHub Actions builds and deploys the browser app to [GitHub Pages](https://codeai2279-tech.github.io/CampusChart/) when changes are pushed to `main` or the MVP branch. The web app uses demo data only; hosting it does not activate accounts, cloud sync, calls, music playback, or payments.

## Integration status

The included sample content is local demo data; tasks and privacy preferences are not yet persisted. Provider interfaces in `lib/services/integration_ports.dart` are extension points, not live integrations.

- **Supabase:** Configure a project, authentication, row-level security policies, and server-side data access before connecting real accounts. Never put service-role keys in the app.
- **Study groups:** Live messaging and calls need an authenticated real-time/calling provider, consent and moderation controls, and server-side authorization.
- **Music:** Music cards are discovery-only. Open and play tracks through their authorized providers, respecting each track's license; this app does not download or redistribute music.
- **Subscriptions:** Prices and plans shown in the demo are illustrative. Apple App Store and Google Play billing, purchase verification, and entitlement management need store accounts and a trusted server integration. The demo does not process payments.

## Store release

This repository contains the Flutter app source, not signed store releases. Android and iOS packaging, signing credentials, store listings, privacy disclosures, and review/submission must be configured with the owner's Google Play and Apple developer accounts before publishing.
