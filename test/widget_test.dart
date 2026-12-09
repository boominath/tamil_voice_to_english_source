// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamil_voice_to_english/main.dart';

void main() {
  testWidgets('Tamil voice translator displays its main screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TamilVoiceApp());

    expect(find.text('Tamil Voice to English'), findsOneWidget);
    expect(find.text('Speak naturally in Tamil'), findsOneWidget);
    expect(find.text('Translate with Google'), findsOneWidget);
  });

  testWidgets('explains that offline translation requires Android', (
    WidgetTester tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    await tester.pumpWidget(const TamilVoiceApp());
    await tester.tap(find.text('Translate with Google'));
    await tester.pump();

    expect(
      find.text('Offline translation is available only in the Android app.'),
      findsOneWidget,
    );
  });
}
