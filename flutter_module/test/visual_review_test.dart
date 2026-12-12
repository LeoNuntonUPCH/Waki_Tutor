import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasi_tutor_flutter/main.dart';
import 'package:wasi_tutor_flutter/curriculum.dart';
import 'package:wasi_tutor_flutter/local_state.dart';

void main() {
  late CurriculumBank bank;
  setUpAll(() async => bank = await CurriculumBank.load());

  testWidgets('render main Flutter screens for phase one review', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      WasiTutor(
        curriculumBank: Future.value(bank),
        stateStore: MemoryLocalStateStore(),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('home_review.png'),
    );

    await tester.tap(find.byIcon(Icons.map_outlined).last);
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('route_review.png'),
    );

    await tester.tap(find.byIcon(Icons.chat_bubble_outline).last);
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('tutor_review.png'),
    );

    await tester.tap(find.byIcon(Icons.emoji_events_outlined).last);
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('challenges_review.png'),
    );

    await tester.tap(find.byIcon(Icons.home_outlined).last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Lecturas'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(find.byType(ListView).first, const Offset(0, -180));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lecturas'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Pega un texto del cole'), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('reading_review.png'),
    );
  });
}
