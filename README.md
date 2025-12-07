# concenCy Pomodoro App

An offline-first Flutter Pomodoro timer app using Riverpod for state management and sqflite for local storage.

## Features

- Custom work and break durations
- Predefined presets (25/5, 50/10, 90/15)
- Automatic switching between work and break phases
- Optional focus music (local assets)
- Session history and stats (day/week/month)
- All data stored locally, no internet required

## Architecture

- **State Management**: Riverpod
- **Database**: sqflite
- **UI**: Material 3, Clean Architecture

## Setup

1. Ensure Flutter SDK >=3.0.0 is installed.
2. Run `flutter pub get` to install dependencies.
3. Add audio files to `assets/music/` (e.g., focus.mp3, relax.mp3).
4. Run `flutter run` to start the app.

## File Structure

```text
lib/
├── app.dart
├── main.dart
├── providers.dart
├── common/
│   ├── theme/
│   │   └── app_theme.dart
│   └── widgets/
│       └── rounded_button.dart
├── features/
│   ├── timer/
│   │   ├── data/
│   │   │   ├── database.dart
│   │   │   └── session_dao.dart
│   │   ├── models/
│   │   │   └── session.dart
│   │   ├── repository/
│   │   │   └── session_repository.dart
│   │   ├── viewmodels/
│   │   │   └── timer_viewmodel.dart
│   │   ├── screens/
│   │   │   └── timer_screen.dart
│   │   └── widgets/
│   │       └── timer_controls.dart
│   ├── stats/
│   │   └── screens/
│   │       └── stats_screen.dart
│   └── settings/
│       └── screens/
│           └── settings_screen.dart
└── utils/
    └── timer_helper.dart
```

## Extending the Project

- Add more presets in settings.
- Implement custom music selection.
- Add notifications for session ends.
- Export/import session data.

## Notes

- Audio assets must be added manually to `assets/music/`.
- The app persists timer state minimally; full persistence can be added if needed.
