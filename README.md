# SkillStreak

SkillStreak is a Flutter app for tracking skills you choose to practice. Add
your own skills, record session length and optional notes, and review your
practice history and current and best streaks.

Skill data is stored locally on the device with SharedPreferences. There is no
account, backend, generated learning plan, or built-in creative-skill
instruction. The app uses a responsive Material 3 interface with light and
dark themes.

## Run

Install the Flutter SDK and, for Android builds, the Android SDK and a supported
JDK. From `Source-Code/`, run:

```powershell
flutter pub get
flutter run
```

## Verify and build

```powershell
cd Source-Code
flutter analyze
flutter test
flutter build apk --release
```

The release APK is generated at
`Source-Code/build/app/outputs/flutter-apk/app-release.apk` and copied to
`apk/skillstreak-1.0.0.apk`. Release builds currently use Flutter's debug
signing configuration; configure a production keystore before store publishing.
