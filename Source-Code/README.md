# SkillStreak

SkillStreak is an offline-first Flutter app for tracking skills you choose to
practice. Add and organize your own skills, record session length and notes,
and review your activity and streaks. It does not generate learning plans or
provide lessons.

Skill and practice data is stored locally on the device with
`shared_preferences`; no account or backend is required. The interface uses
Material 3 and supports system light and dark themes.

## Run and verify

Run these commands from this directory:

```powershell
flutter pub get
flutter analyze
flutter test
flutter run
flutter build apk --release
```

