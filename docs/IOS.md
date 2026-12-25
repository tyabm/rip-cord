# Rip-Cord — iPhone

## Done in the repo

| Item | Location |
|------|----------|
| Flutter iOS runner | `ios/Runner` |
| Home Screen, Lock Screen, Control Center widgets | `ios/RipCordWidget` |
| Shortcuts / Action Button intent | `ios/Runner/RipCordIntents.swift` |
| Deep link | `ripcord://activate` and `ripcord://rate` |
| Expectation reminder | Local `UNUserNotificationCenter` notification |
| Bundle ID (keep in sync with widget) | `com.ripcord.rip_cord` |
| Minimum iOS | 16.0 |

## Build

```bash
flutter pub get
flutter build ios --simulator --debug
flutter build ios --release
```

Simulator install:

```bash
flutter run -d <simulator-id>
```

Device install from Xcode: open `ios/Runner.xcworkspace`, set a Team on **Runner** and **RipCordWidget**, then Run.

## Signing

Debug simulator builds do not need a paid team. A physical iPhone needs:

1. Xcode → Runner target → Signing & Capabilities → Team
2. The same Team on the **RipCordWidget** extension
3. Automatic signing is enough for development

App Store / TestFlight needs a paid Apple Developer account, an archive (`Product → Archive`), and an App Store Connect listing.

## Widgets and Shortcuts

After the first launch:

- Home Screen: Edit → Add Widget → Rip-Cord
- Lock Screen: Customize → add Rip-Cord
- Control Center: Add a Control → Rip-Cord (iOS 18+)
- Shortcuts: Pull Rip-Cord. Assign it to the Action Button or Back Tap if you want a hardware pull

All of those open `ripcord://activate`.

## Platform differences from Android

- iOS cannot start a Clock timer with a duration from another app. Walk hand-off opens Clock on the Timers tab.
- iOS cannot quit the app for you. After Done, Leave now returns Home so you can put the phone down.
- There is no Quick Settings tile or Samsung side-key flow. Control Center, Lock Screen, Shortcuts, and the Action Button are the fast paths.

## App Store checklist (you do this in the browser)

1. Enroll at [developer.apple.com](https://developer.apple.com).
2. Create the app in App Store Connect with bundle ID `com.ripcord.rip_cord`.
3. Host `docs/privacy-policy.html` at a public HTTPS URL.
4. Listing: name **Rip-Cord**, screenshots from an iPhone, 1024×1024 icon, privacy policy URL, no tracking.
5. Category: Lifestyle or Health & Fitness. Do **not** claim medical treatment.
6. Age rating and privacy nutrition labels: data is not collected; it stays on the device.

## Versioning

`pubspec.yaml` `version: x.y.z+build`

- iOS `CFBundleShortVersionString` = `x.y.z`
- iOS `CFBundleVersion` = `build`
