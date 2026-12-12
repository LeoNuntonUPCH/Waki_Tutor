import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasi_tutor_flutter/main.dart';
import 'package:wasi_tutor_flutter/curriculum.dart';
import 'package:wasi_tutor_flutter/school.dart';
import 'package:wasi_tutor_flutter/local_state.dart';

void main() {
  late CurriculumBank realBank;
  setUpAll(() async => realBank = await CurriculumBank.load());

  test('local curriculum asset loads questions for first grade', () {
    expect(realBank.questionsFor(RouteNode.forGrade(1).first).length, 5);
  });

  testWidgets('home, route, tutor, challenges and reading are reachable', (
    tester,
  ) async {
    await tester.pumpWidget(
      WasiTutor(
        curriculumBank: Future.value(realBank),
        stateStore: MemoryLocalStateStore(),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('WasiTutor'), findsOneWidget);
    expect(find.text('ODS 4 • Sin internet'), findsOneWidget);

    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.map_outlined).last);
    await tester.pumpAndSettle();
    expect(find.text('Ruta de 1.º grado'), findsOneWidget);
    expect(find.text('Personal Social'), findsWidgets);

    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.chat_bubble_outline).last);
    await tester.pumpAndSettle();
    expect(find.textContaining('Tutor Matemática'), findsOneWidget);

    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.emoji_events_outlined).last);
    await tester.pumpAndSettle();
    expect(find.text('Retos'), findsWidgets);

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
    await tester.tap(find.text('Estrellas del Titicaca (Puno)'));
    await tester.pumpAndSettle();
    final readingFields = tester
        .widgetList<TextField>(find.byType(TextField))
        .toList();
    expect(
      readingFields.last.controller!.text,
      contains('balsa de totora en 6 partes'),
    );

    await tester.tap(find.byIcon(Icons.home).last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Paquete offline'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Paquete offline'));
    await tester.pumpAndSettle();
    expect(find.text('Cerebro de WasiTutor'), findsOneWidget);
    expect(find.text('Sin modelo'), findsOneWidget);
  });

  testWidgets('Quechua navigation fits a narrow phone', (tester) async {
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      WasiTutor(
        curriculumBank: Future.value(realBank),
        stateStore: MemoryLocalStateStore(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('ES'));
    await tester.pumpAndSettle();
    expect(find.text('Qallariy'), findsOneWidget);
    expect(tester.takeException(), isNull);

    for (final icon in [
      Icons.map_outlined,
      Icons.chat_bubble_outline,
      Icons.emoji_events_outlined,
      Icons.home_outlined,
    ]) {
      await tester.tap(find.byIcon(icon).last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Pantalla $icon');
    }

    await tester.scrollUntilVisible(
      find.text('Ñawinchaykuna'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await Scrollable.ensureVisible(
      tester.element(find.text('Ñawinchaykuna')),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ñawinchaykuna'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.byIcon(Icons.home).last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Mana internetwan apana'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(find.byType(ListView).first, const Offset(0, -180));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mana internetwan apana'));
    await tester.pumpAndSettle();
    expect(find.text('Mana modeloyuq'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('school examples can be searched and selected offline', (
    tester,
  ) async {
    await tester.pumpWidget(
      WasiTutor(
        stateStore: MemoryLocalStateStore(),
        curriculumBank: Future.value(realBank),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Elegir colegio de ejemplo'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(find.byType(ListView).first, const Offset(0, -180));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Elegir colegio de ejemplo'));
    await tester.pumpAndSettle();
    expect(
      find.text('Colegios de ejemplo incluidos sin internet'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField), 'Ausangate');
    await tester.pumpAndSettle();
    expect(find.text('I.E. 50482 Ausangate'), findsOneWidget);
    await tester.tap(find.text('I.E. 50482 Ausangate'));
    await tester.pumpAndSettle();
    expect(find.text('I.E. 50482 Ausangate'), findsWidgets);
  });

  test('bonus challenges raise difficulty or grade like the native route', () {
    final medium = RouteNode.bonusFor(1, 0);
    expect(medium.tier, 2);
    expect(medium.sourceGrade, isNull);
    final nextGrade = RouteNode.bonusFor(1, 2);
    expect(nextGrade.tier, 3);
    expect(nextGrade.sourceGrade, 2);
    final master = RouteNode.bonusFor(6, 12);
    expect(master.area, 'Todas las áreas');
    expect(master.sourceGrade, 6);
  });

  testWidgets('tutor keeps its local conversation across tabs', (tester) async {
    const channel = MethodChannel('wasitutor/edge');
    final calls = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call.method);
          if (call.method == 'askTutor') {
            return {'text': 'Respuesta local de prueba', 'modelUsed': false};
          }
          if (call.method == 'modelStatus') {
            return {'present': false, 'supported': false};
          }
          return null;
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null),
    );

    const school = School(
      code: '0409821',
      name: 'I.E. 50482 Ausangate',
      ugel: 'UGEL Quispicanchi',
      department: 'Cusco',
      district: 'Ocongate',
      language: 'Quechua Cusco-Collao',
      connectivity: 'Sin internet',
      students: 64,
    );
    await tester.pumpWidget(
      WasiTutor(
        curriculumBank: Future.value(realBank),
        initialSchool: school,
        stateStore: MemoryLocalStateStore(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.chat_bubble_outline).last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '¿Cuánto es 2 + 2?');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();
    expect(calls, contains('askTutor'));
    expect(find.text('Respuesta local de prueba'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilterChip, 'Ciencia'));
    await tester.pumpAndSettle();
    expect(find.text('Pregúntame sobre Ciencia'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.home_outlined).last);
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.chat_bubble_outline).last);
    await tester.pumpAndSettle();
    expect(find.text('Respuesta local de prueba'), findsOneWidget);
    expect(find.text('Pregúntame sobre Ciencia'), findsOneWidget);
    expect(
      tester
          .widget<FilterChip>(find.widgetWithText(FilterChip, 'Ciencia'))
          .selected,
      isTrue,
    );
    await tester.tap(find.byIcon(Icons.delete_sweep_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Respuesta local de prueba'), findsNothing);
    await tester.tap(find.text('Cargar cerebro'));
    await tester.pumpAndSettle();
    expect(find.text('Paquete offline'), findsOneWidget);
  });

  testWidgets('name and route grade survive rebuilding the app', (
    tester,
  ) async {
    final store = MemoryLocalStateStore();
    await tester.pumpWidget(
      WasiTutor(stateStore: store, curriculumBank: Future.value(realBank)),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Nombre'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Nombre'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Ana');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2°').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.volume_up).first);
    await tester.pumpAndSettle();
    expect(store.value.studentName, 'Ana');
    expect(store.value.grade, 2);
    expect(store.value.voiceEnabled, isFalse);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      WasiTutor(stateStore: store, curriculumBank: Future.value(realBank)),
    );
    await tester.pumpAndSettle();
    expect(find.text('2°'), findsWidgets);
    expect(find.text('Ana'), findsOneWidget);
    expect(find.byIcon(Icons.volume_off), findsOneWidget);
  });

  testWidgets('challenges use local questions and filter by difficulty', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final bank = CurriculumBank({
      1: {
        'Matemática': const [
          RouteQuestion(
            area: 'Matemática',
            prompt: 'Suma fácil',
            options: ['1', '2'],
            correctIndex: 1,
            explanation: 'Uno más uno son dos.',
            difficulty: 1,
          ),
          RouteQuestion(
            area: 'Matemática',
            prompt: 'Reto difícil',
            options: ['3', '4'],
            correctIndex: 0,
            explanation: 'La respuesta es tres.',
            difficulty: 3,
          ),
        ],
      },
    });
    final store = MemoryLocalStateStore();
    await tester.pumpWidget(
      WasiTutor(curriculumBank: Future.value(bank), stateStore: store),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.emoji_events_outlined).last);
    await tester.pumpAndSettle();
    expect(find.text('Suma fácil'), findsOneWidget);
    expect(find.text('Pregunta 1 de 2'), findsOneWidget);

    await tester.tap(find.widgetWithText(OutlinedButton, '2'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Uno más uno son dos.'), findsOneWidget);
    expect(find.text('★ 10 pts'), findsOneWidget);
    expect(store.value.answered, 1);
    expect(store.value.correct, 1);
    expect(store.value.quizPoints, 10);
    await tester.tap(find.text('Siguiente pregunta'));
    await tester.pumpAndSettle();
    expect(find.text('Reto difícil'), findsOneWidget);

    await tester.tap(find.text('★ Fácil'));
    await tester.pumpAndSettle();
    expect(find.text('Pregunta 1 de 1'), findsOneWidget);
    expect(find.text('Suma fácil'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.home_outlined).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.emoji_events_outlined).last);
    await tester.pumpAndSettle();
    expect(find.text('Pregunta 1 de 1'), findsOneWidget);
    expect(find.text('Suma fácil'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      WasiTutor(curriculumBank: Future.value(bank), stateStore: store),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.emoji_events_outlined).last);
    await tester.pumpAndSettle();
    expect(find.text('★ 10 pts'), findsOneWidget);
  });

  testWidgets('switching profiles keeps saved activity separate', (
    tester,
  ) async {
    final store = MemoryLocalStateStore()
      ..value = const LocalState(
        studentName: 'Ana',
        motherTongue: 'es',
        completed: {1: 2},
        quizPoints: 20,
        tutorMessages: [('student', 'Mi pregunta')],
      );
    await tester.pumpWidget(
      WasiTutor(curriculumBank: Future.value(realBank), stateStore: store),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ana'), findsOneWidget);
    expect(find.text('0 clases completadas (1.º, 4.º y 6.º)'), findsOneWidget);

    await tester.tap(find.text('Cambiar perfil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Añadir perfil'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Luis');
    await tester.tap(find.text('Crear'));
    await tester.pumpAndSettle();
    expect(find.text('Luis'), findsOneWidget);
    expect(find.text('0 clases completadas (1.º, 4.º y 6.º)'), findsOneWidget);
    expect(store.value.quizPoints, 0);
    expect(store.value.profiles, hasLength(2));

    await tester.tap(find.text('Cambiar perfil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ana').last);
    await tester.pumpAndSettle();
    expect(find.text('0 clases completadas (1.º, 4.º y 6.º)'), findsOneWidget);
    expect(store.value.quizPoints, 20);
    expect(store.value.completed[1], 2);
    expect(store.value.tutorMessages, [('student', 'Mi pregunta')]);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      WasiTutor(curriculumBank: Future.value(realBank), stateStore: store),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ana'), findsOneWidget);
    expect(find.text('0 clases completadas (1.º, 4.º y 6.º)'), findsOneWidget);
    await tester.tap(find.text('Cambiar perfil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Luis').last);
    await tester.pumpAndSettle();
    expect(find.text('0 clases completadas (1.º, 4.º y 6.º)'), findsOneWidget);
    expect(store.value.quizPoints, 0);
  });
}
