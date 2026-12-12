import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasi_tutor_flutter/curriculum.dart';
import 'package:wasi_tutor_flutter/local_state.dart';
import 'package:wasi_tutor_flutter/main.dart';

void main() {
  late CurriculumBank bank;
  setUpAll(() async => bank = await CurriculumBank.load());

  testWidgets('loading screen remains visible on a habitual cold launch', (
    tester,
  ) async {
    final store = MemoryLocalStateStore()
      ..value = const LocalState(motherTongue: 'es', quechua: false);
    await tester.pumpWidget(
      WasiTutor(stateStore: store, curriculumBank: Future.value(bank)),
    );
    expect(find.byType(LoadingPage), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(LoadingPage), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.byType(LoadingPage), findsNothing);
    expect(find.text('Hablo castellano'), findsNothing);
    expect(find.text('WasiTutor'), findsOneWidget);
  });

  testWidgets('quick background return keeps the current Flutter screen', (
    tester,
  ) async {
    final store = MemoryLocalStateStore()
      ..value = const LocalState(motherTongue: 'es', quechua: false);
    await tester.pumpWidget(
      WasiTutor(stateStore: store, curriculumBank: Future.value(bank)),
    );
    await tester.pumpAndSettle();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(find.text('Volviendo a WasiTutor…'), findsNothing);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(LoadingPage), findsNothing);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.byType(LoadingPage), findsNothing);
    expect(find.text('WasiTutor'), findsOneWidget);
  });

  testWidgets('Quechua quick return does not create another loading screen', (
    tester,
  ) async {
    final store = MemoryLocalStateStore()
      ..value = const LocalState(motherTongue: 'qu', quechua: true);
    await tester.pumpWidget(
      WasiTutor(stateStore: store, curriculumBank: Future.value(bank)),
    );
    await tester.pumpAndSettle();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(find.byType(LoadingPage), findsNothing);
    expect(find.text('Volviendo a WasiTutor…'), findsNothing);
    expect(find.text('Tu tutor en casa, sin internet'), findsNothing);
    await tester.pumpAndSettle();
  });

  testWidgets('mother tongue is chosen once for the phone', (tester) async {
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = MemoryLocalStateStore()..value = const LocalState();
    await tester.pumpWidget(
      WasiTutor(stateStore: store, curriculumBank: Future.value(bank)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Hablo castellano'), findsOneWidget);
    expect(find.text('Runasimita rimani'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Runasimita rimani'));
    await tester.pumpAndSettle();
    expect(store.value.motherTongue, 'qu');
    expect(find.text('QU'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.map_outlined).last);
    await tester.pumpAndSettle();
    expect(find.text('Castellano iskay kaq simi'), findsOneWidget);
    await tester.tap(find.text('QU'));
    await tester.pumpAndSettle();
    expect(store.value.motherTongue, 'qu');
    expect(find.text('Castellano como segunda lengua'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      WasiTutor(stateStore: store, curriculumBank: Future.value(bank)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Hablo castellano'), findsNothing);
    expect(store.value.motherTongue, 'qu');
    expect(find.text('ES'), findsOneWidget);
  });

  testWidgets('settings corrects mother tongue without changing app language', (
    tester,
  ) async {
    final store = MemoryLocalStateStore()
      ..value = const LocalState(motherTongue: 'qu', quechua: false);
    await tester.pumpWidget(
      WasiTutor(stateStore: store, curriculumBank: Future.value(bank)),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Ajustes'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await Scrollable.ensureVisible(
      tester.element(find.text('Ajustes')),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ajustes'));
    await tester.pumpAndSettle();
    expect(find.text('Lengua materna de este teléfono'), findsOneWidget);
    await tester.tap(find.text('Castellano'));
    await tester.pumpAndSettle();
    expect(store.value.motherTongue, 'es');
    expect(store.value.quechua, isFalse);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.map_outlined).last);
    await tester.pumpAndSettle();
    expect(find.text('Castellano como segunda lengua'), findsNothing);
  });
}
