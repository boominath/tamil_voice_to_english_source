# Tamil Voice to English — Flutter Android app

An online AI-assisted Tamil voice/text to English translator. It supports Tamil speech recognition, four English tones, editable output, copy, and English text-to-speech.

## Architecture

- **Flutter Android app**: captures Tamil speech with the device speech-recognition service and lets users edit the recognized text.
- **FastAPI backend**: receives Tamil text and calls the OpenAI Responses API.
- **Important security rule**: the OpenAI API key belongs ONLY on the backend. Never put it in Flutter/Dart or inside the APK.

## 1. Requirements

Install:
- Flutter stable SDK
- Android Studio (Android SDK + platform tools)
- Python 3.10+
- An OpenAI API key with API billing enabled

Check Flutter:
```bash
flutter doctor
```

## 2. Start the AI backend locally

Open a terminal in `backend`:

```bash
python -m venv .venv
```

Windows:
```powershell
.venv\Scripts\activate
pip install -r requirements.txt
$env:OPENAI_API_KEY="YOUR_REAL_API_KEY"
uvicorn main:app --host 0.0.0.0 --port 8000
```

macOS/Linux:
```bash
source .venv/bin/activate
pip install -r requirements.txt
export OPENAI_API_KEY="YOUR_REAL_API_KEY"
uvicorn main:app --host 0.0.0.0 --port 8000
```

Test in a browser: `http://127.0.0.1:8000/health`

For a physical Android phone, `127.0.0.1` refers to the phone itself, not your PC. Use your PC's LAN IP for testing (for example `http://192.168.1.10:8000`) and ensure both devices are on the same Wi-Fi. For release, deploy the backend to a server with HTTPS.

### Deploy the backend to Render

Push this project to a Git provider, then create or sync a Render Blueprint from the repository root using `render.yaml`. The root `Dockerfile` builds the backend from `backend/`. Set `OPENAI_API_KEY` when prompted in Render; keep it out of the Flutter app and source code. Wait until the service is live, then verify `https://tamil-voice-to-english-source.onrender.com/health` returns `{"status":"ok"}` before using the app.

If the service already exists, add `OPENAI_API_KEY` under **Render Dashboard → Service → Environment**, then save and redeploy. The backend can start without this key so health checks succeed, but `/translate` returns HTTP 503 until the key is configured.

## 3. Create the Flutter platform scaffolding

This source bundle contains the app code and Android manifest. Generate the standard Flutter Gradle wrapper/platform files using Flutter:

```bash
flutter create --platforms=android --org com.example .
```

If Flutter asks to overwrite `lib/main.dart` or `pubspec.yaml`, keep the files from this bundle. If it generated defaults, copy this bundle's `lib/main.dart` and `pubspec.yaml` back into the project, and replace `android/app/src/main/AndroidManifest.xml` with the one from this bundle.

Then:
```bash
flutter pub get
```

## 4. Point the app to your backend

The app is currently configured to use `https://tamil-voice-to-english-source.onrender.com`.
Before installing a new APK, verify that `https://tamil-voice-to-english-source.onrender.com/health`
returns `{"status":"ok"}`. If you deploy the backend elsewhere, update `apiBaseUrl`
in `lib/main.dart` to that service's HTTPS base URL before building.

For local testing with a physical Android phone, use your PC LAN IP and `http://` temporarily. Android may block cleartext HTTP by default; prefer HTTPS even during testing, or configure a debug-only cleartext policy. Never ship production builds using plain HTTP.

## 5. Build and install APK

Connect an Android phone with USB debugging enabled, or start an emulator.

Debug:
```bash
flutter run
```

Release APK:
```bash
flutter build apk --release
```

Output:
`build/app/outputs/flutter-apk/app-release.apk`

Install:
```bash
flutter install
```

For Play Store, build an Android App Bundle:
```bash
flutter build appbundle --release
```

## Features

1. Tamil speech recognition (`ta_IN`) using the device speech service.
2. Manual Tamil text entry/editing.
3. AI translation with grammar and punctuation correction.
4. Tone selection: polite/professional, simple/natural, formal business, friendly/casual.
5. Editable English result.
6. Copy result and listen using English text-to-speech.

## Notes and production checklist

- Speech recognition availability and Tamil language support depend on the Android device and its installed speech services. The app falls back to manual typing if voice recognition is unavailable.
- Internet is required for AI translation. Speech recognition may also use the device provider's network.
- The sample backend has no user authentication or rate limiting. Before public launch, add authentication, per-user quotas, request logging with privacy controls, abuse protection, HTTPS, and a privacy policy.
- Do not commit `.env` files or API keys to Git.
- AI translations can occasionally be wrong. Review important business/legal messages before sending.
# tamil_voice_to_english_source
