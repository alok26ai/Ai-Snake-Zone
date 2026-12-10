# AI Snake Zone

AI Snake Zone is a Flutter app for snake identification and education. It combines an on-device photo classifier with a snake encyclopedia, a hospital directory, and quizzes.

## Features

- **Snake Scanner** — Take a photo or select one from the gallery. A TensorFlow Lite model returns up to five predicted labels with scores.
- **Snake encyclopedia** — Browse species records from a bundled SQLite database.
- **Hospital directory** — View hospital details, antivenom availability, and opening hours. With location access, the directory can sort hospitals by distance and open their locations in Google Maps.
- **Education and quizzes** — Read about snake awareness, myths vs. facts, conservation laws, and snakebite first aid. The home screen opens Firebase email/password sign-in before the quizzes and provides a registration screen.
- **Localization** — The app configures English and Bangla locales, with English as the fallback.

## Repository contents

This repository contains the Dart source in `lib/`. The original upload includes neither the Flutter package manifest nor the platform project files or runtime assets. Restore those files before building or running the app.

| Source | Role |
| --- | --- |
| [`lib/main.dart`](lib/main.dart) | App startup, localization, and navigation |
| [`lib/home_page.dart`](lib/home_page.dart) | Home screen and feature entry points |
| [`lib/scanner.dart`](lib/scanner.dart), [`lib/snake_classifier.dart`](lib/snake_classifier.dart) | Photo selection and TensorFlow Lite inference |
| [`lib/snake_encyclopedia.dart`](lib/snake_encyclopedia.dart), [`lib/hospital_info.dart`](lib/hospital_info.dart) | Species records and location-aware hospital directory |
| [`lib/quiz.dart`](lib/quiz.dart), [`lib/login.dart`](lib/login.dart), [`lib/register.dart`](lib/register.dart) | Quiz navigation and Firebase Authentication |

## Run on Android

1. Clone the repository.

   ```bash
   git clone https://github.com/alok26ai/Ai-Snake-Zone.git
   cd Ai-Snake-Zone
   ```

2. Install Flutter and the Android toolchain, then run `flutter doctor`. Restore the original `pubspec.yaml` and `android/` directory. If those files are unavailable, generate an empty Android Flutter project in a separate directory and copy this repository’s `lib/` into it. Use the dependencies listed below and keep the original versions when available.
3. Restore the assets listed below and register them under `flutter.assets` in `pubspec.yaml`.
4. Register the Android application with Firebase, enable the **Email/Password** sign-in provider, and run `flutterfire configure` for the Firebase project and Android application ID you intend to use. This generates the matching `lib/firebase_options.dart`.
5. Configure Android internet access for Firebase and foreground location access for the hospital directory. For camera and photo selection, follow the platform setup for `image_picker`.
6. From the directory containing `pubspec.yaml`, run the app on a connected Android device or emulator.

   ```bash
   flutter pub get
   flutter devices
   flutter run -d <device-id>
   ```

### Dependencies used by the source

| Area | Packages |
| --- | --- |
| App and localization | Flutter SDK, `easy_localization` |
| Firebase | `firebase_core`, `firebase_auth` |
| Scanner | `image_picker`, `image`, `tflite_flutter` |
| Local data | `path_provider`, `sqflite` |
| Location and links | `geolocator`, `latlong2`, `url_launcher` |
| Tile caching initialization | `flutter_map_tile_caching` (the startup code uses the v10 ObjectBox API) |

### Required assets

| Path | Contents |
| --- | --- |
| `assets/splash_screen.png` | Splash screen image |
| `assets/images/` | `snakezone_title.png`, `snake_top.png`, `snake_bottom.png`, `scanner.png`, `myth.png`, `awareness.png`, `laws.png`, `firstaid.png` |
| `assets/db/` | `snakes.db`, `hospitals.db`, `myth_vs_fact.db`, `awareness.db`, `conservation_laws.db`, `first_aid.db` |
| `assets/ml/` | `snakes_model.tflite` and `labels.txt` |
| `assets/translations/` | `en.json` and `bn.json` |

The SQLite files must match the table and column names used by the source. The scanner expects the original model’s 256 × 256 RGB input and one label per output class in model order.
