# Noor Al-Iman: Flutter app

The mobile app for the Noor Al-Iman Quran memorization center. It talks to the PHP API in
[`api/`](../api). Set up the database and the API first with the steps in the
[main README](../README.md#getting-started).

## Run the app

The API address is set with `API_BASE_URL`. The default is `http://10.0.2.2:8080/api`,
which is how the Android emulator reaches your computer.

| Where | Command |
|---|---|
| Android emulator | `flutter run` |
| Windows | `flutter run -d windows --dart-define=API_BASE_URL=http://localhost:8080/api` |
| Real Android phone | `flutter run --dart-define=API_BASE_URL=http://YOUR_PC_IP:8080/api` |

For a real phone, connect it to the same Wi-Fi as the computer and replace `YOUR_PC_IP` with
the computer's IPv4 address (run `ipconfig` on Windows). Plain `http` only works in debug
builds. Release builds need an `https` address.

## Folder structure

```
lib/
  core/          config, network, router, theme, storage and text constants
  data/          models and repositories (all API calls)
  providers/     state for each feature
  screens/       one folder per feature
  widgets/       shared widgets
test/            unit and provider tests
```

Data moves in one direction: screen, provider, repository, API client. Screens never call
the API directly.

## Checks

```bash
dart format lib test
flutter analyze
flutter test
```
