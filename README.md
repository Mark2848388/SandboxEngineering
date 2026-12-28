# SANDBOX: ENGINEERING 2.0

Flutter pixel-material sandbox for Android.

## Materials and simulation
- 41 selectable elements across powders, liquids, gases, construction materials, radioactive materials and machinery.
- Falling powders, flowing liquids and rising gases.
- Fire spreads according to fuel type, creates smoke, heats nearby cells, evaporates water and melts ice. Water turns fire-adjacent cells into steam.
- Lava ignites flammable materials and vaporizes water.
- Acid dissolves selected neighboring materials.
- Uranium and radioactive waste are fictional sandbox materials with simplified, non-realistic effects.

## First machinery systems
- Boiler: when heated by fire or lava, emits steam.
- Steam turbine: consumes nearby steam and produces a short mechanical-power signal.
- Internal-combustion engine: consumes nearby fuel gas and oxygen, produces exhaust and mechanical power.
- Generator: detects adjacent powered engines/turbines and lights adjacent wire cells.
- Battery: provides a simple powered state.

Machine behavior is an early prototype; it is not a thermodynamic or engineering-accurate simulator yet. Pipes, fans and more advanced machine interactions are planned for later iterations.

## Build
```bash
flutter create --platforms=android --org com.orvynlabs .
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

GitHub Actions builds the release APK and uploads it as an artifact.
