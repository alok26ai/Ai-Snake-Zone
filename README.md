# AI Snake Zone

**A Flutter app for snake identification, education, and hospital lookup.**

Scan a snake photo with an on-device TensorFlow Lite model, browse a searchable species encyclopedia, or look up hospitals and their recorded antivenom availability. The app also includes snakebite awareness resources and quizzes.

[Features](#features) · [How the scanner works](#how-the-scanner-works) · [Project structure](#project-structure) · [Android setup](#android-setup)

## Features

| Feature | What you can do |
| --- | --- |
| **Snake Scanner** | Take a photo or select one from your gallery and see up to three predicted labels with scores. |
| **Snake Encyclopedia** | Search species records and browse details such as scientific names, habitats, venom types, and regions in Bangladesh. |
| **Hospital Directory** | Check recorded antivenom availability, 24/7 status, and contact details, then open a hospital in Google Maps. With location access, the app ranks hospitals by antivenom availability and sorts by distance within each group. |
| **Education** | Browse snake awareness, myths and facts, conservation laws, and snakebite first aid. |
| **Quizzes** | Register or sign in with Firebase email/password authentication to access four topic quizzes from the home screen. |

The app configures English (`en`) and Bangla (`bn`) locales through `easy_localization`, with English as the fallback.

## How the scanner works

```mermaid
flowchart LR
    Photo["Camera or gallery"] --> Resize["Resize to 256 × 256 RGB"]
    Resize --> Model["On-device TensorFlow Lite"]
    Model --> Results["Top three labels and scores"]
```

The classifier loads `snakes_model.tflite` from the app bundle and uses `labels.txt` to map output indices to labels. Keep one label per line in the model's output order. [Scanner UI](lib/scanner.dart) · [Classifier](lib/snake_classifier.dart)

## Project structure

```text
.
├── README.md
└── lib/
    ├── main.dart                  # Startup, localization, and routes
    ├── home_page.dart              # Feature navigation
    ├── splash_screen.dart
    ├── scanner.dart                # Camera, gallery, and results
    ├── snake_classifier.dart       # Image preprocessing and inference
    ├── snake_encyclopedia.dart      # Species search and details
    ├── hospital_info.dart          # Location, hospital records, and map links
    ├── awareness.dart
    ├── myth_vs_fact.dart
    ├── conservation_laws.dart
    ├── first_aid.dart
    ├── quiz.dart                   # Quiz menu
    ├── *_quiz.dart                 # Four topic quizzes
    ├── login.dart
    ├── register.dart
    └── firebase_options.dart
```

## Android setup

> **Source-only checkout.** The repository contains the Dart source. To build the app, restore the original `pubspec.yaml`, the `android/` project, and the runtime assets listed below.

### 1. Clone and restore the Flutter project

Install Flutter and the Android toolchain, then check your setup with the following commands.

```bash
git clone https://github.com/alok26ai/Ai-Snake-Zone.git
cd Ai-Snake-Zone
flutter doctor
```

Restore the original manifest and Android project in the checkout. If you only have the Dart source, create a separate Android Flutter project with `flutter create --empty --platforms=android snake_zone`, copy this repository's `lib/` files into it, and add the dependencies below. Use the original dependency versions when available.

| Purpose | Packages |
| --- | --- |
| UI and locales | Flutter SDK, `easy_localization` |
| Photo selection and inference | `image_picker`, `image`, `tflite_flutter` |
| Local SQLite data | `sqflite`, `path_provider` |
| Location and map links | `geolocator`, `latlong2`, `url_launcher` |
| Email/password authentication | `firebase_core`, `firebase_auth` |
| Tile cache initialization | `flutter_map_tile_caching` with the v10 ObjectBox API |

### 2. Restore and register the assets

| Path | Files |
| --- | --- |
| `assets/splash_screen.png` | Splash screen artwork |
| `assets/images/` | `snakezone_title.png`, `snake_top.png`, `snake_bottom.png`, `scanner.png`, `myth.png`, `awareness.png`, `laws.png`, `firstaid.png` |
| `assets/db/` | `snakes.db`, `hospitals.db`, `awareness.db`, `myth_vs_fact.db`, `conservation_laws.db`, `first_aid.db` |
| `assets/ml/` | `snakes_model.tflite`, `labels.txt` |
| `assets/translations/` | `en.json`, `bn.json` |

Merge the asset list below into the existing `flutter` section of `pubspec.yaml`.

```yaml
flutter:
  assets:
    - assets/splash_screen.png
    - assets/images/
    - assets/db/
    - assets/ml/
    - assets/translations/
```

Use SQLite files with the schemas expected by the app. The encyclopedia reads the `snakes` table, the hospital directory reads `hospitals`, and the education screens read either `myths` or `items` from their respective databases.

### 3. Configure Firebase and Android permissions

- Register the Android application ID in your Firebase project and enable the **Email/Password** sign-in provider.
- With the FlutterFire CLI installed, run `flutterfire configure --platforms=android` from the Flutter project root to generate `lib/firebase_options.dart` for that project.
- Ensure the Android manifest declares internet and foreground location permissions. The hospital directory requests location access when opened.

### 4. Run the app

```bash
flutter pub get
flutter devices
flutter run
```

If Flutter lists multiple devices, pass the Android device ID with `flutter run -d <device-id>`. After launch, check the scanner with a gallery photo, open the hospital directory to test location access, and sign in to launch a quiz.
