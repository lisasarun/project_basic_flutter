# Grab Super App (Flutter UI) basic with ui on mobile

A mobile-first Flutter home screen UI inspired by a super app layout, featuring a collapsible search app bar, horizontally scrollable service icons with a progress indicator, quick action cards, a horizontal **Request Now** promo carousel, a 2-column ad card grid, a fixed floating bag button, and a bottom navigation bar that hides/shows on vertical scroll.

## Project Structure

mobile-app-Grab/
├── assets/
│   └── images/
│       ├── cards/
│       │   ├── bay_sach_jrok.png
│       │   ├── loklak.png
│       │   ├── milktea.png
│       │   └── nom_banh_jok.png
│       ├── profile/
│       │   └── profile.PNG
│       └── promos/
│           ├── install_locker.png
│           ├── food_25_off.png
│           ├── ride_50_off.jpg
│           └── free-delivery.jpg
├── lib/
│   └── main.dart
└── pubspec.yaml


## Asset Configuration (`pubspec.yaml`)

Register the image directories under `flutter:` using proper YAML indentation (2 spaces before `assets:`, 4 spaces before each path, and no tabs):

```yaml
flutter:
  uses-material-design: true

  assets:
    - assets/images/cards/
    - assets/images/profile/
    - assets/images/promos/
```

## Running the App

1. Open a terminal and navigate into the `mobile-app-Grab` folder (avoid running commands from an outer parent folder if you have nested projects):
   ```bash
   cd mobile-app-Grab
   ```
2. Fetch dependencies and bundle assets:
   ```bash
   flutter pub get
   ```
3. Run the app (use a full restart rather than Hot Reload after changing `pubspec.yaml` or adding new assets):
   ```bash
   flutter run or flutter run -d chrome
   ```

