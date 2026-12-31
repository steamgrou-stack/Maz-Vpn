# Maz VPN

Flutter WireGuard client source for Android and Windows.

## Import and connect

1. Export a client `.conf` profile for this device from the WireGuard server.
2. Open Maz VPN and choose **استيراد ملف WireGuard (.conf)**.
3. Tap **اتصل** and approve the operating-system VPN prompt.

The app validates the profile and does not save it as an app setting. Import it again after restarting the app. Never commit a client profile or its private key to this repository. On Windows, the bundled plugin stages the profile briefly for the WireGuard service and removes the temporary file immediately after the service starts.

Use a separate peer/profile for each device (Android and Windows); do not run the same client profile on both devices at once.

## Platform requirements

- Flutter 3.22 or later.
- Android: approve the VPN permission prompt the first time you connect.
- Windows: the app requests Administrator permission through `windows/runner/runner.exe.manifest`; this is required to create and control a tunnel. Only run a build you trust.

This repository initially contained only `lib/main.dart`; generate the Android and Windows runner projects with Flutter before building:

```sh
flutter create --platforms=android,windows .
flutter pub get
flutter test
```

Set the Android application ID to `com.steamgroustack.mazvpn` so it matches the identifier passed to the WireGuard plugin.

The WireGuard Flutter plugin is vendored under `third_party/wireguard_flutter` with its MIT license. Its Windows staging code is patched to remove the plaintext temporary profile on both success and failure; its Android flow now waits for the system VPN permission result before attempting to connect.
