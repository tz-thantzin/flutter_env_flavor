# Flutter Environment Flavors

A Flutter app with separate **development**, **staging** and **production** flavors for Android and iOS. Each flavor has its own app name, app ID and API configuration, so all three can be installed on one device.

<img src="docs/flavors.png" alt="The development, staging and production apps installed on one iPhone" width="450" />

- [Flavors](#flavors)
- [Getting started](#getting-started)
- [Run and build](#run-and-build)
- [How it works](#how-it-works)
- [Project structure](#project-structure)
- [Use it in your own app](#use-it-in-your-own-app)
- [Tests](#tests)
- [Troubleshooting](#troubleshooting)

## Flavors

| Flavor | App name | Android app ID and iOS bundle ID | Config file |
| --- | --- | --- | --- |
| `development` | Flutter Dev App | `com.example.flutter_env_flavor.dev` | `assets/configs/development.configs.json` |
| `staging` | Flutter Staging App | `com.example.flutter_env_flavor.staging` | `assets/configs/staging.configs.json` |
| `production` | Flutter App | `com.example.flutter_env_flavor` | `assets/configs/production.configs.json` |

In this demo, all three config files point to the same public API, [JSONPlaceholder](https://jsonplaceholder.typicode.com). Debug builds show the flavor name in the top corner.

## Getting started

You need:

- Flutter 3.47 or later
- Java 17 or later, for Android builds
- Xcode, for iOS builds

```bash
git clone https://github.com/tz-thantzin/flutter_env_flavor.git
cd flutter_env_flavor
flutter pub get
flutter run --flavor development
```

## Run and build

`--flavor` is the only option you need. It selects the native app and the Dart configuration.

| Task | Command |
| --- | --- |
| Run on a device | `flutter run --flavor staging` |
| Build an APK | `flutter build apk --flavor staging` |
| Build for Google Play | `flutter build appbundle --flavor production` |
| Build for the App Store | `flutter build ipa --flavor production` |

In Android Studio, open **Run > Edit Configurations** and enter the flavor in **Build flavor**. In VS Code, add it to `.vscode/launch.json`:

```json
{
  "version": "0.2.0",
  "configurations": [
    {
      "name": "Staging",
      "request": "launch",
      "type": "dart",
      "args": ["--flavor", "staging"]
    }
  ]
}
```

Release builds are signed with the debug key. Add your own signing config in `android/app/build.gradle.kts` before you publish.

## How it works

1. **Native app.** On Android, `--flavor` selects a product flavor from `android/app/flavorizr.gradle.kts`. On iOS, it selects the Xcode scheme with the same name. Both set the app name, app ID and icon.
2. **Dart flavor.** Flutter passes the same value to Dart as `appFlavor`. `main.dart` turns it into a `Flavor`. An unknown name stops the app instead of loading the wrong settings.
3. **Configuration.** `loadEnvironment` reads the flavor's JSON file into a typed `Environment`.
4. **Dependency injection.** `main.dart` passes both values to Riverpod. The rest of the app reads `environmentProvider` and never checks the flavor.

```dart
final flavor = Flavor.fromName(appFlavor);
final environment = await loadEnvironment(flavor);

runApp(
  ProviderScope(
    overrides: [
      flavorProvider.overrideWithValue(flavor),
      environmentProvider.overrideWithValue(environment),
    ],
    child: const App(),
  ),
);
```

Without `--flavor`, the app uses the development configuration.

## Project structure

```text
lib
├── main.dart          Picks the flavor, loads its config and starts the app
├── app.dart           Root widget and theme
├── core
│   ├── config         Flavor, environment and their providers
│   ├── error          Failures the app can explain to the user
│   └── network        API client
├── data               API responses and repository implementation
├── domain             Entities and repository interface
└── presentation       Pages, widgets and view models
```

State is managed with [Riverpod](https://riverpod.dev). Models are generated with [Freezed](https://pub.dev/packages/freezed). After you change a model, run:

```bash
dart run build_runner build
```

## Use it in your own app

### Add a setting

1. Add the key to every file in `assets/configs`.
2. Add the field to `lib/core/config/environment.dart`.
3. Run `dart run build_runner build`.
4. Read it with `ref.watch(environmentProvider)`.

Config files ship inside the app and can be read by anyone who unpacks it. Do not put private keys or passwords in them.

### Add or rename a flavor

1. Edit `flavorizr.yaml`.
2. Commit your work, then run `dart run flutter_flavorizr`. This also generates `lib/main.dart`, `lib/app.dart`, `lib/flavors.dart` and `lib/pages`, and replaces the app icons. Restore or delete the Dart files you do not want.
3. Update the `Flavor` enum in `lib/core/config/flavor.dart`. Each name must match the name in `flavorizr.yaml`.
4. Add a config file named `<flavor>.configs.json` to `assets/configs`.

## Tests

```bash
flutter analyze
flutter test
```

The tests cover the API client, the posts page and the configuration. They also check that every flavor has a valid config file.

## Troubleshooting

| Problem | Solution |
| --- | --- |
| `flutter pub get` fails | Run `flutter upgrade`. The project needs Flutter 3.47 or later. |
| Android builds a flavor but Flutter cannot find the APK | Pass `--flavor`. The project has no build without a flavor. |
| `--flavor dev` or `--flavor prod` fails | Use the full names: `development`, `staging` and `production`. |
| `Product Flavor contains custom resource values, but the feature is disabled` | Set `buildFeatures { resValues = true }` in `android/app/build.gradle.kts`. This project already does. |

## Related

- [Flutter Environment Flavors](https://medium.com/@devthantzin/flutter-environment-flavors-multi-environment-apps-bffa5ac63447): step-by-step Medium post about this setup
- [flutter_fastlane_ci_cd](https://github.com/tz-thantzin/flutter_fastlane_ci_cd): send each flavor to testers with Fastlane and Firebase App Distribution

## Support

If this project helps you, you can [buy me a coffee](https://buymeacoffee.com/devthantziq) to support my work.
