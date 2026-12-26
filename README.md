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

GitHub Actions builds and deploys the browser app to [GitHub Pages](https://codeai2279-tech.github.io/CampusChart/) when changes are pushed to `main` or the MVP branch. Supabase accounts and task sync are enabled only after the repository variables in the setup below are configured. Study calls, music playback, and payments remain demos.

## Supabase setup

The app supports Supabase email/password accounts and private, per-user task sync. Until the app is configured, it remains in demo mode and keeps sample tasks locally.

1. Create a Supabase project and run `supabase/schema.sql` in its SQL editor.
2. In Supabase Authentication settings, enable email/password sign-in and add `https://codeai2279-tech.github.io/CampusChart/` to the allowed site URLs and redirect URLs.
3. In the repository's **Settings → Secrets and variables → Actions → Variables**, add the project URL and its **publishable key** as variables named `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY`. The Pages workflow passes them into the web build. These client values are public; row-level security in `supabase/schema.sql` isolates user data.
4. Run `flutter run --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLIC_KEY` for local development, or push to the MVP branch to rebuild and deploy the site.

Never put a Supabase service-role key in the app or GitHub Actions variables. Apply the SQL schema before signing in; the app reports database errors instead of silently treating them as successful sync.

## Other integrations

- **Study groups:** Live messaging and calls need an authenticated real-time/calling provider, consent and moderation controls, and server-side authorization.
- **Music:** Music cards are discovery-only. Open and play tracks through their authorized providers, respecting each track's license; this app does not download or redistribute music.
- **Subscriptions:** Prices and plans shown in the demo are illustrative. Apple App Store and Google Play billing, purchase verification, and entitlement management need store accounts and a trusted server integration. The demo does not process payments.

## Store release

This repository contains the Flutter app source, not signed store releases. Android and iOS packaging, signing credentials, store listings, privacy disclosures, and review/submission must be configured with the owner's Google Play and Apple developer accounts before publishing.
