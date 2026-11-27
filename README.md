# masrofy

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Firebase setup

Download this app's `google-services.json` from the Firebase console and place
it at `android/app/google-services.json`. The file is intentionally ignored by
Git; each developer and build environment must provision its own copy.

For Google sign-in, provide the Firebase project's Web OAuth client ID at
runtime:

```powershell
flutter run --dart-define=GOOGLE_SERVER_CLIENT_ID=YOUR_WEB_OAUTH_CLIENT_ID
```

Use the same `--dart-define` when building the app. The OAuth client ID is
public app configuration, not a secret; a Dart define keeps environment values
out of source files but does not hide them from the built application. Never
pass private credentials or secrets through this define.
