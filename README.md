# SANDBOX: ENGINEERING — Pixel Sandbox

A fresh Flutter-only Android pixel sandbox. No Godot files or dependencies.

## First playable build
- Pixel-grid falling sand and flowing water
- Solid stone and wood
- Fire that spreads to nearby wood and fades
- Touch/drag painting, eraser, pause and clear
- Dark minimal interface

## Build
```bash
flutter create --platforms=android --org com.orvynlabs .
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

GitHub Actions builds the release APK and uploads it as an artifact.
