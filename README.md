# Tamil Voice to English

A Flutter Android app for speaking or typing Tamil and translating it into English online. The app sends text to the FastAPI backend hosted on Render, which calls Microsoft Azure Translator. The Azure key stays on the server and is never placed in the APK.

## Free Azure Translator setup

Azure Translator's **F0** tier includes up to 2 million characters of standard translation per month. Tamil is supported. Azure says text translation requests are processed without being persisted; text is still sent to Microsoft to perform the translation, so do not submit information you do not want processed by a third party.

1. In the Azure portal, create a **Translator** resource and select the **F0 (Free)** pricing tier.
2. Copy the resource's **Key** and **Region** from its Keys and Endpoint page.
3. In Render, open the `tamil-voice-to-english-source` service and go to **Environment**. Set:
   - `AZURE_TRANSLATOR_KEY` to the resource key.
   - `AZURE_TRANSLATOR_REGION` to the resource region (for example, the region shown in Azure).
4. Save the variables and redeploy the Render service. Check that `/health` returns `{"status":"ok"}`.

Do not put the Azure key in Flutter code, Git, or the APK. The app cannot translate online until the Azure resource is created and both Render variables are set.

## Requirements

- Flutter stable SDK
- Android Studio with Android SDK and platform tools
- An Android phone or emulator

Check Flutter:

```bash
flutter doctor
```

## Run and build

Fetch dependencies:

```bash
flutter pub get
```

Run on an Android device:

```bash
flutter devices
flutter run -d <android-device-id>
```

Build a release APK:

```bash
flutter build apk --release
```

APK output:

```text
build/app/outputs/flutter-apk/app-release.apk
```

Install the newly built APK on your phone. This version uses the online Render backend; deploying the backend does not update an already-installed APK, and rebuilding the APK does not configure the Azure key.

## Data and limitations

- Internet is required for translation. Tamil text is sent to Render and then Microsoft Translator.
- Speech recognition is provided by the phone's speech service and may also use internet.
- The F0 free tier has a monthly character quota; check [Azure Translator pricing](https://azure.microsoft.com/en-us/pricing/details/translator/) and [service limits](https://learn.microsoft.com/en-us/azure/ai-services/translator/service-limits).
- See Microsoft's [Translator data privacy information](https://learn.microsoft.com/en-us/azure/ai-services/translator/data-privacy-security).
- Translation may be inaccurate; review important messages.
