# Tamil Voice to English

A Flutter Android app for speaking or typing Tamil and translating it into English. Translation runs on the phone with Google ML Kit; the app does not call the FastAPI backend or require an OpenAI API key.

## What to expect

- Tamil speech recognition (`ta_IN`), editable Tamil input, editable English output, copy, and English text-to-speech.
- On-device Tamil-to-English translation with a neutral style. The former AI tone options are not available with this translation model.
- The Tamil and English translation models are downloaded on the first translation (about 30 MB each) and require Wi-Fi. Once downloaded, translation works without internet.
- Speech recognition is provided by the phone's speech service and may still need internet, depending on the device and its settings.
- Translation is automatic and can be inaccurate; review important messages.

ML Kit's on-device translation is intended for casual translations. See [Google Translate](https://translate.google.com/) and the [ML Kit translation terms](https://developers.google.com/ml-kit/language/translation/translation-terms) for service and attribution details. The app displays Google Translate attribution and the required translation disclaimer.

## Requirements

- Flutter stable SDK
- Android Studio with Android SDK and platform tools
- An Android phone or emulator

Check the setup:

```bash
flutter doctor
```

## Run and build

Fetch dependencies:

```bash
flutter pub get
```

Run on a connected device or emulator:

```bash
flutter run
```

Build a release APK:

```bash
flutter build apk --release
```

APK output:

```text
build/app/outputs/flutter-apk/app-release.apk
```

Install the newly built APK on your phone. Changes to the Render backend alone do not update the Flutter app; this offline translation change requires rebuilding and reinstalling the app.

## Backend

The `backend/` FastAPI service and `render.yaml` remain in the repository for existing deployments, but the Flutter app no longer uses them for translation. You do not need to configure `OPENAI_API_KEY` for the app. Do not put API keys in the Flutter app or APK.
