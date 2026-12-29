# LifeOS

A personalized, offline-first native Android (**Flutter**) personal productivity and life management operating system consolidating **Tasks**, **Habits**, **Keep-inspired Notes**, **Calendar & Schedules**, **Smart Reminders**, and **visual analytics** into one connected ecosystem.

## Architecture

See [docs/architecture_blueprint.md](docs/architecture_blueprint.md) for the full unified domain model, system architecture, Google API sync strategy, and phased roadmap.

- **Default Theme**: Deep graphite dark (`#0E1116` / `#151A22`) with a warm porcelain light-mode toggle.
- **Zero-Dependency Visuals**: Custom-painted Radar, Trend Line (7d/30d/90d), Bar, Donut, Progress Ring, and 12-week Contribution Heatmap charts.
- **Offline-First & Sync-Ready**: Atomic local JSON persistence on Android via a Kotlin `MethodChannel` (`dev.lifeos/storage`), durable `sync_outbox` queue, pluggable `CloudSyncAdapter` (ready for Firebase Auth + Cloud Firestore), and Google Keep Takeout JSON importer.

## Verification

```bash
flutter analyze
flutter test
flutter build apk --release
```

Output APK path: `build/app/outputs/flutter-apk/app-release.apk`
