# NOVRA

NOVRA is a Flutter bodybuilding nutrition and progress tracker.

## Updated workout and progress sections

- Workout attendance: daily Yes/No check-in, current-month calendar, weekly and monthly workout-day counts.
- Simple movement log: push-ups, pull-ups, Bulgarian split squats and plank duration.
- Progress: weight logging and trend, gym attendance days, calorie-target days, protein-goal days and step tracking.
- Missing nutrition or activity records are not counted as failed days.
- Workout logs, attendance, weight and other tracking data are stored locally with SharedPreferences.

## Build

```bash
flutter pub get
flutter run
```

The GitHub Actions workflow in `.github/workflows/build-apk.yml` generates the Android project and builds a release APK.
