import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasi_tutor_flutter/learning_catalog.dart';
import 'package:wasi_tutor_flutter/results/result_card.dart';

void main() {
  final slot = GradeCatalog(
    1,
    HomeLanguage.quechua,
  ).lessons.firstWhere((s) => s.id.endsWith('.quantity.l02'));
  LearningAttempt attempt(int score) => LearningAttempt(
    id: 'attempt',
    lessonId: slot.id,
    finishedAt: DateTime(2026, 1, 2),
    correct: score,
    explanationCompleted: true,
  );

  test('every ten-question practice level', () {
    expect(List.generate(11, (i) => attempt(i).level), [
      'C',
      'C',
      'C',
      'B',
      'B',
      'B',
      'A',
      'A',
      'A',
      'AD',
      'AD',
    ]);
  });

  testWidgets('Quechua card sends PNG only on explicit request', (
    tester,
  ) async {
    const channel = MethodChannel('wasitutor/edge');
    final messenger = tester.binding.defaultBinaryMessenger;
    final sent = <MethodCall>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      sent.add(call);
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ResultCard(
              attempt: attempt(8),
              slot: slot,
              title: 'Muju',
              studentName: 'Killa',
              text: (es, qu) => qu,
            ),
          ),
        ),
      ),
    );
    expect(find.text('Suti: Killa'), findsOneWidget);
    expect(find.text('Yachana: 2. Muju'), findsOneWidget);
    expect(find.textContaining('02/01/2026'), findsOneWidget);
    expect(find.text('8/10 · A'), findsOneWidget);
    expect(sent, isEmpty);
    await tester.tap(find.text('Rikch’ayta rakiy'));
    for (var i = 0; i < 100 && sent.isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
    final call = sent.single;
    expect(call.method, 'shareResult');
    expect((call.arguments as Uint8List).take(8), [
      137,
      80,
      78,
      71,
      13,
      10,
      26,
      10,
    ]);
  });
}
