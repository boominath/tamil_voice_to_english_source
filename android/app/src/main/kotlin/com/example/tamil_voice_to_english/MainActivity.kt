package com.example.tamil_voice_to_english

import com.google_mlkit_translation.GoogleMlKitTranslationPlugin
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        if (!flutterEngine.plugins.has(GoogleMlKitTranslationPlugin::class.java)) {
            flutterEngine.plugins.add(GoogleMlKitTranslationPlugin())
        }
    }
}
