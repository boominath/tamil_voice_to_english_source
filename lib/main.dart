import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:http/http.dart' as http;
import 'package:speech_to_text/speech_to_text.dart' as stt;

void main() => runApp(const TamilVoiceApp());

class TamilVoiceApp extends StatelessWidget {
  const TamilVoiceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tamil Voice to English',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6750A4),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F6FC),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Change this to your deployed HTTPS backend URL before building release APK.
  static const String apiBaseUrl =
      'https://tamil-voice-to-english-source.onrender.com';

  final _speech = stt.SpeechToText();
  final _tts = FlutterTts();
  final _tamilController = TextEditingController();
  final _englishController = TextEditingController();

  bool _speechReady = false;
  bool _listening = false;
  bool _translating = false;
  String _status = 'Tap the microphone and speak in Tamil.';
  String _tone = 'Polite & professional';

  @override
  void initState() {
    super.initState();
    _initSpeech();
    _tts.setLanguage('en-US');
    _tts.setSpeechRate(0.48);
  }

  Future<void> _initSpeech() async {
    try {
      final available = await _speech.initialize(
        onStatus: (status) {
          if (!mounted) return;
          setState(() {
            _listening = status == 'listening';
            if (!_listening && _status == 'Listening…') {
              _status = 'Voice capture finished. You can translate now.';
            }
          });
        },
        onError: (error) {
          if (!mounted) return;
          setState(() {
            _listening = false;
            _status = 'Voice input error: ${error.errorMsg}';
          });
        },
      );
      if (!mounted) return;
      setState(() {
        _speechReady = available;
        if (!available) {
          _status =
              'Speech recognition is unavailable. Please check your device language and microphone settings.';
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _status = 'Could not initialize speech recognition: $e');
    }
  }

  Future<void> _startListening() async {
    if (!_speechReady) {
      await _initSpeech();
      if (!_speechReady) return;
    }
    await _speech.listen(
      listenOptions: stt.SpeechListenOptions(
        localeId: 'ta_IN',
        listenFor: const Duration(minutes: 2),
        pauseFor: const Duration(seconds: 5),
      ),
      onResult: (result) {
        _tamilController.text = result.recognizedWords;
        _tamilController.selection = TextSelection.fromPosition(
          TextPosition(offset: _tamilController.text.length),
        );
        if (mounted) {
          setState(() {});
        }
      },
    );
    if (mounted) setState(() => _status = 'Listening… Speak clearly in Tamil.');
  }

  Future<void> _stopListening() async {
    await _speech.stop();
    if (mounted) {
      setState(() {
        _listening = false;
        _status = 'Voice capture finished. You can translate now.';
      });
    }
  }

  Future<void> _translate() async {
    final tamil = _tamilController.text.trim();
    if (tamil.isEmpty) {
      _showMessage('Please speak or type something in Tamil first.');
      return;
    }
    setState(() {
      _translating = true;
      _status = 'Creating natural, grammatically correct English…';
    });
    try {
      final response = await http
          .post(
            Uri.parse('$apiBaseUrl/translate'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'text': tamil, 'tone': _tone}),
          )
          .timeout(const Duration(seconds: 60));

      if (response.statusCode != 200) {
        var message =
            'Translation service returned HTTP ${response.statusCode}. Check that the backend is running.';
        try {
          final error = jsonDecode(response.body);
          if (error is Map<String, dynamic> && error['detail'] != null) {
            message = error['detail'].toString();
          }
        } on FormatException {
          // Non-JSON responses use the HTTP status message above.
        }
        throw Exception(message);
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException(
            'Translation service returned an invalid response.');
      }
      final data = decoded;
      final translated = (data['translation'] ?? '').toString().trim();
      if (translated.isEmpty) {
        throw Exception('The AI returned an empty translation.');
      }
      _englishController.text = translated;
      setState(() => _status = 'Translation completed.');
    } catch (e) {
      setState(() => _status = 'Could not translate. Please try again.');
      _showMessage(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _translating = false);
    }
  }

  Future<void> _speakEnglish() async {
    final text = _englishController.text.trim();
    if (text.isNotEmpty) await _tts.speak(text);
  }

  Future<void> _copyEnglish() async {
    final text = _englishController.text.trim();
    if (text.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: text));
    _showMessage('English text copied.');
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  void dispose() {
    _speech.stop();
    _tts.stop();
    _tamilController.dispose();
    _englishController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tamil Voice to English',
            style: TextStyle(fontWeight: FontWeight.w700)),
        centerTitle: false,
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF6750A4), Color(0xFF9277D5)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.record_voice_over_rounded,
                      color: Colors.white, size: 34),
                  SizedBox(height: 14),
                  Text('Speak naturally in Tamil',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold)),
                  SizedBox(height: 6),
                  Text(
                      'Get clear, polite and grammatically correct English in seconds.',
                      style: TextStyle(color: Colors.white70, height: 1.4)),
                ],
              ),
            ),
            const SizedBox(height: 22),
            _sectionTitle('1. Tamil input', 'Speak or type'),
            const SizedBox(height: 10),
            TextField(
              controller: _tamilController,
              minLines: 4,
              maxLines: 7,
              textInputAction: TextInputAction.newline,
              decoration: const InputDecoration(
                hintText:
                    'உங்கள் தமிழை இங்கே பேசவும் அல்லது தட்டச்சு செய்யவும்…',
                alignLabelWithHint: true,
                contentPadding: EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _listening ? _stopListening : _startListening,
                    icon: Icon(
                        _listening ? Icons.stop_circle_outlined : Icons.mic),
                    label: Text(_listening ? 'Stop recording' : 'Speak Tamil'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton.filledTonal(
                  tooltip: 'Clear Tamil text',
                  onPressed: () => setState(() => _tamilController.clear()),
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(_status,
                style: TextStyle(color: Colors.grey.shade700, fontSize: 12)),
            const SizedBox(height: 20),
            _sectionTitle('2. English style', 'Choose your tone'),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: _tone,
              decoration: const InputDecoration(
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 14, vertical: 4)),
              items: const [
                DropdownMenuItem(
                    value: 'Polite & professional',
                    child: Text('Polite & professional')),
                DropdownMenuItem(
                    value: 'Simple & natural', child: Text('Simple & natural')),
                DropdownMenuItem(
                    value: 'Formal business English',
                    child: Text('Formal business English')),
                DropdownMenuItem(
                    value: 'Friendly & casual',
                    child: Text('Friendly & casual')),
              ],
              onChanged: (value) => setState(() => _tone = value ?? _tone),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: _translating ? null : _translate,
              icon: _translating
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.auto_awesome),
              label: Text(
                  _translating ? 'Translating…' : 'Convert to correct English'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: const Color(0xFF29213F),
              ),
            ),
            const SizedBox(height: 22),
            _sectionTitle('3. English result', 'Ready to use'),
            const SizedBox(height: 10),
            TextField(
              controller: _englishController,
              minLines: 4,
              maxLines: 8,
              readOnly: false,
              decoration: const InputDecoration(
                hintText:
                    'Your corrected English translation will appear here…',
                alignLabelWithHint: true,
                contentPadding: EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _copyEnglish,
                    icon: const Icon(Icons.copy),
                    label: const Text('Copy'),
                    style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _speakEnglish,
                    icon: const Icon(Icons.volume_up),
                    label: const Text('Listen'),
                    style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Center(
              child: Text(
                  'Your voice text is sent securely to your configured AI backend for translation.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 11)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, String subtitle) => Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const Spacer(),
          Text(subtitle,
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
        ],
      );
}
