# Hometown Workforce app

The smartphone app of [Hometown Workforce](https://myhomet.com), for Android and iPhone: the pro's calendar, jobs,
customers, estimates and invoices, texts with customers, mileage and receipts, and the social feed. It works offline and
syncs when it can.

Source available under the Functional Source License (FSL-1.1-MIT); each version becomes MIT two years after release.
The terms are in [LICENSE](LICENSE).

The app talks to the Hometown web app. Its open edition is in
[jasonv-tech/hometown](https://github.com/jasonv-tech/hometown); run that first, or point the app at
myhomet.com.

## Build it

You need Flutter 3.41.6 (the version is pinned in `app/.fvmrc`) and, for iPhone builds, a Mac with Xcode.

```sh
cd app
flutter pub get
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
```

Run it against your own server:

```sh
# Android emulator, with the web app running on your machine at port 8000:
flutter run --dart-define=FLAVOR=dev
# Any other address:
flutter run --dart-define=FLAVOR=dev --dart-define=API_BASE_URL=https://your-server.example
```

A build with no `FLAVOR` talks to myhomet.com.

## What needs your own keys

The app builds and runs without any of these; each feature stays off until it has them.

| Feature | What to add |
| --- | --- |
| Push notifications | Your Firebase project's `app/android/app/google-services.json` and `app/ios/Runner/GoogleService-Info.plist` |
| In-app purchases | `--dart-define=REVENUECAT_ANDROID_KEY=…` and `REVENUECAT_IOS_KEY=…` |
| Sign in with Google | Your OAuth client IDs (see `app/lib/core/config/app_config.dart`) |
| Store builds | Your own signing keys and app IDs; the ones in this repository are Hometown's and stay with Hometown |

## Tests

```sh
cd app
flutter analyze
flutter test
```

## More

- [Contributing](CONTRIBUTING.md)
- [Security](SECURITY.md)
- [Trademarks](TRADEMARKS.md)
- Guides for developers: [developers.wfskills.com/docs/source-code](https://developers.wfskills.com/docs/source-code)
