# SATYA WALL RACE

A simple native Android lane-dodging game built with Kotlin and Jetpack Compose.

## Features
- Three-lane runner gameplay
- Swipe or on-screen controls
- Jump over obstacles
- Collect coins and increase score
- Endless and Levels modes
- Difficulty increases as you progress

## Build
Requires JDK 17 and Gradle 8.9.

```bash
gradle assembleDebug
```

The debug APK is generated at `app/build/outputs/apk/debug/app-debug.apk`.

GitHub Actions builds the APK on every push and uploads it as the `app-apk` artifact.
