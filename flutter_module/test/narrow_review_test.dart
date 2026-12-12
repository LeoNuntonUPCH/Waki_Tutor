import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasi_tutor_flutter/main.dart';
import 'package:wasi_tutor_flutter/curriculum.dart';
import 'package:wasi_tutor_flutter/local_state.dart';

void main() {
  late CurriculumBank bank;
  setUpAll(() async => bank = await CurriculumBank.load());

  testWidgets('review Quechua home at 360 pixels', (tester) async {
    tester.view.physicalSize = const Size(360, 720);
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
    await tester.tap(find.text('ES'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('narrow_review.png'),
    );
  });
}
