# Livestock Feed Log

An offline-first Flutter app for managing livestock groups, feed types, feed
distribution records, history, and consumption reports.

## Run

```powershell
cd Source-Code
flutter pub get
flutter run -d chrome --web-port=8080
```

For Android, install and configure the Android SDK, then run:

```powershell
flutter run
flutter build apk --release
flutter build appbundle --release
```

The app package ID is `com.livestock.feedlog`. Data is stored locally with
Drift/SQLite and remains on the device.