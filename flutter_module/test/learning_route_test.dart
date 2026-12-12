import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasi_tutor_flutter/curriculum.dart';
import 'package:wasi_tutor_flutter/learning_catalog.dart';
import 'package:wasi_tutor_flutter/learning_content.dart';
import 'package:wasi_tutor_flutter/learning_route.dart';
import 'package:wasi_tutor_flutter/local_state.dart';
import 'package:wasi_tutor_flutter/main.dart';

String es(String es, String qu) => es;
String qu(String es, String qu) => qu;

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    180,
    scrollable: find.byType(Scrollable).last,
  );
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> openSample(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.map_outlined).last);
  await tester.pumpAndSettle();
  await tap(tester, find.byKey(const ValueKey('course-math')));
  await tap(tester, find.byKey(const ValueKey('competency-quantity')));
  await tap(tester, find.byKey(const ValueKey('lesson-2-quantity')));
}

Future<void> answerRound(WidgetTester tester, int correctCount) async {
  await tap(tester, find.byKey(const ValueKey('start-practice')));
  for (var i = 0; i < 10; i++) {
    final answer = i < correctCount ? i % 4 : (i + 1) % 4;
    await tap(tester, find.byKey(ValueKey('answer-$answer')));
    await tap(tester, find.byKey(const ValueKey('check-answer')));
    await tap(tester, find.byKey(const ValueKey('next-question')));
  }
}

void main() {
  late CurriculumBank bank;
  setUpAll(() async {
    bank = await CurriculumBank.load();
    await loadLearningContent();
  });

  test('sample has ten correct unique questions and both language drafts', () {
    for (final language in HomeLanguage.values) {
      final slots = GradeCatalog(1, language).lessons
          .where((s) => s.id.endsWith('.quantity.l02') && hasLearningContent(s))
          .toList();
      expect(slots.length, 1);
      final lesson = learningLesson(
        slots.single,
        language == HomeLanguage.quechua ? qu : es,
      )!;
      expect(lesson.questions.length, 10);
      for (final question in lesson.questions) {
        final dots = '●'.allMatches(question.prompt).length;
        expect(question.options[question.correctIndex], '$dots');
        expect(question.options.toSet().length, 4);
      }
    }
  });

  testWidgets(
    'free access, ten answers, saved check and last result survive reopening per profile',
    (tester) async {
      final store = MemoryLocalStateStore()
        ..value = LocalState.fromJson(
          const LocalState(
            motherTongue: 'es',
            activeProfileId: 'ana',
            profiles: [
              StudentProfile(id: 'ana', name: 'Ana', completed: {1: 3}),
              StudentProfile(id: 'carlos', name: 'Carlos'),
            ],
          ).toJson(),
        );
      Future<void> launch() async {
        await tester.pumpWidget(
          WasiTutor(stateStore: store, curriculumBank: Future.value(bank)),
        );
        await tester.pumpAndSettle();
      }

      await launch();
      await openSample(tester);
      expect(find.text('Hoy aprenderé a…'), findsOneWidget);
      expect(store.value.profiles.first.learningProgress, isNull);
      await answerRound(tester, 9);
      expect(find.text('9/10 · AD'), findsOneWidget);
      expect(find.text('Nombre: Ana'), findsOneWidget);
      final saved = store.value.profiles.first.learningProgress!;
      expect(saved.completed, hasLength(1));
      expect(saved.latest.values.single.correct, 9);
      expect(store.value.profiles.first.completed, {1: 3});
      expect(store.value.profiles.last.learningProgress, isNull);
      await tap(tester, find.text('Volver a las clases'));
      expect(find.text('Último intento: 9/10 · AD'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tap(tester, find.byKey(const ValueKey('course-math')));
      expect(find.text('Último intento: 9/10 · AD'), findsOneWidget);
      expect(
        find.text('↓ El camino continúa en la siguiente competencia'),
        findsNWidgets(3),
      );
      await tap(tester, find.byKey(const ValueKey('lesson-2-quantity')));
      await tester.scrollUntilVisible(
        find.text('Compartir imagen'),
        180,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('9/10 · AD'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const ValueKey('start-practice')));
      await tester.pumpAndSettle();
      await answerRound(tester, 0);
      expect(find.text('0/10 · C'), findsOneWidget);
      expect(
        store.value.profiles.first.learningProgress!.completed,
        hasLength(1),
      );
      expect(store.value.answered, 20);
      await tester.pumpWidget(const SizedBox());
      // Exercise the same JSON boundary as persistent storage before restarting.
      store.value = LocalState.fromJson(store.value.toJson());
      await launch();
      await openSample(tester);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Último intento: 0/10 · C'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      store.value = LocalState.fromJson({
        ...store.value.toJson(),
        'activeProfileId': 'carlos',
      });
      await launch();
      await openSample(tester);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.textContaining('Último intento'), findsNothing);
      await tap(tester, find.byKey(const ValueKey('lesson-2-quantity')));
      await answerRound(tester, 5);
      expect(find.text('Nombre: Carlos'), findsOneWidget);
      expect(find.text('5/10 · B'), findsOneWidget);
      expect(
        store
            .value
            .profiles
            .first
            .learningProgress!
            .latest
            .values
            .single
            .correct,
        0,
      );
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Último intento: 5/10 · B'), findsOneWidget);
    },
  );

  testWidgets('leaving an unfinished lesson creates no result', (tester) async {
    final store = MemoryLocalStateStore();
    await tester.pumpWidget(
      WasiTutor(stateStore: store, curriculumBank: Future.value(bank)),
    );
    await tester.pumpAndSettle();
    await openSample(tester);
    await tap(tester, find.byKey(const ValueKey('start-practice')));
    await tap(tester, find.byKey(const ValueKey('answer-0')));
    await tap(tester, find.byKey(const ValueKey('check-answer')));
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(
      store.value.profiles.every((p) => p.learningProgress == null),
      isTrue,
    );
  });

  testWidgets(
    'grades in preparation and bilingual course navigation fit a narrow screen',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final store = MemoryLocalStateStore()
        ..value = const LocalState(motherTongue: 'qu', quechua: true);
      await tester.pumpWidget(
        WasiTutor(stateStore: store, curriculumBank: Future.value(bank)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.map_outlined).last);
      await tester.pumpAndSettle();
      for (final grade in [2, 3, 5]) {
        await tap(tester, find.byKey(ValueKey('grade-$grade')));
        expect(find.text('Wakichispa kachkan'), findsOneWidget);
        expect(find.byKey(const ValueKey('course-math')), findsNothing);
      }
      await tap(tester, find.byKey(const ValueKey('grade-4')));
      expect(find.byKey(const ValueKey('course-math')), findsOneWidget);
      await tap(tester, find.byKey(const ValueKey('grade-6')));
      await tap(tester, find.byKey(const ValueKey('course-math')));
      await tap(tester, find.byKey(const ValueKey('competency-quantity')));
      expect(find.byIcon(Icons.play_circle_fill), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView).last, const Offset(0, 800));
      await tester.pumpAndSettle();
      await tap(tester, find.byKey(const ValueKey('grade-1')));
      await tap(tester, find.byKey(const ValueKey('course-math')));
      await tap(tester, find.byKey(const ValueKey('competency-quantity')));
      await tap(tester, find.byKey(const ValueKey('lesson-2-quantity')));
      expect(find.text('Kunan yachasaq…'), findsOneWidget);
      await answerRound(tester, 6);
      expect(find.text('6/10 · A'), findsOneWidget);
      expect(find.text('Suti: Mana sutiyuq'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'failed saving can retry the same attempt without duplicate completion',
    (tester) async {
      final slot = GradeCatalog(
        1,
        HomeLanguage.spanish,
      ).lessons.firstWhere((s) => s.id.endsWith('.quantity.l02'));
      final attempts = <LearningAttempt>[];
      await tester.pumpWidget(
        MaterialApp(
          home: LearningLessonPage(
            slot: slot,
            previous: null,
            lesson: learningLesson(slot, es)!,
            text: es,
            studentName: 'Ana',
            onAttempt: (attempt) async {
              attempts.add(attempt);
              if (attempts.length == 1) throw StateError('disk unavailable');
            },
          ),
        ),
      );
      await answerRound(tester, 4);
      expect(
        find.text('No se pudo guardar. Inténtalo otra vez.'),
        findsOneWidget,
      );
      await tap(tester, find.byKey(const ValueKey('next-question')));
      expect(find.text('4/10 · B'), findsOneWidget);
      expect(attempts[0].id, attempts[1].id);
    },
  );

  testWidgets(
    'saves mid-lesson progress per profile without expiration, offers resume or restart across reopen, and clears on finish',
    (tester) async {
      final store = MemoryLocalStateStore()
        ..value = LocalState.fromJson(
          const LocalState(
            motherTongue: 'es',
            activeProfileId: 'ana',
            profiles: [
              StudentProfile(id: 'ana', name: 'Ana'),
              StudentProfile(id: 'carlos', name: 'Carlos'),
            ],
          ).toJson(),
        );
      Future<void> launch() async {
        await tester.pumpWidget(
          WasiTutor(stateStore: store, curriculumBank: Future.value(bank)),
        );
        await tester.pumpAndSettle();
      }

      await launch();
      await openSample(tester);
      await tap(tester, find.byKey(const ValueKey('start-practice')));
      for (var i = 0; i < 2; i++) {
        await tap(tester, find.byKey(ValueKey('answer-${i % 4}')));
        await tap(tester, find.byKey(const ValueKey('check-answer')));
        await tap(tester, find.byKey(const ValueKey('next-question')));
      }
      expect(find.text('Pregunta 3 de 10'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      store.value = LocalState.fromJson(store.value.toJson());
      final ana = store.value.profiles.firstWhere((p) => p.id == 'ana');
      final carlos = store.value.profiles.firstWhere((p) => p.id == 'carlos');
      expect(ana.lessonProgress['g1.math.es.quantity.l02'], [2, 2]);
      expect(carlos.lessonProgress, isEmpty);

      store.value = LocalState.fromJson({
        ...store.value.toJson(),
        'activeProfileId': 'carlos',
      });
      await launch();
      await openSample(tester);
      expect(find.text('Hoy aprenderé a…'), findsOneWidget);
      expect(find.text('Continuar donde quedaste'), findsNothing);
      await tap(tester, find.byKey(const ValueKey('start-practice')));
      await tap(tester, find.byKey(const ValueKey('answer-0')));
      await tap(tester, find.byKey(const ValueKey('check-answer')));

      await tester.pumpWidget(const SizedBox());
      store.value = LocalState.fromJson({
        ...store.value.toJson(),
        'activeProfileId': 'ana',
      });
      await launch();
      await openSample(tester);
      expect(find.text('Continuar donde quedaste'), findsOneWidget);
      expect(find.text('Empezar de nuevo'), findsOneWidget);
      await tap(tester, find.byKey(const ValueKey('resume-lesson')));
      expect(find.text('Pregunta 3 de 10'), findsOneWidget);

      for (var i = 2; i < 10; i++) {
        await tap(tester, find.byKey(ValueKey('answer-${i % 4}')));
        await tap(tester, find.byKey(const ValueKey('check-answer')));
        await tap(tester, find.byKey(const ValueKey('next-question')));
      }
      expect(find.text('10/10 · AD'), findsOneWidget);
      final anaAfter = store.value.profiles.firstWhere((p) => p.id == 'ana');
      final carlosAfter = store.value.profiles.firstWhere(
        (p) => p.id == 'carlos',
      );
      expect(anaAfter.lessonProgress, isEmpty);
      expect(anaAfter.learningProgress!.completed, hasLength(1));
      expect(carlosAfter.lessonProgress['g1.math.es.quantity.l02'], [1, 1]);

      await tester.pumpWidget(const SizedBox());
      store.value = LocalState.fromJson({
        ...store.value.toJson(),
        'activeProfileId': 'carlos',
      });
      await launch();
      await openSample(tester);
      expect(find.text('Continuar donde quedaste'), findsOneWidget);
      expect(find.text('Empezar de nuevo'), findsOneWidget);
      await tap(tester, find.byKey(const ValueKey('restart-lesson')));
      expect(find.text('Hoy aprenderé a…'), findsOneWidget);
      expect(
        store.value.profiles.firstWhere((p) => p.id == 'carlos').lessonProgress,
        isEmpty,
      );
    },
  );

  testWidgets(
    'displays distinct warm Kawsay feedback for AD and C levels and quick resume card on route',
    (tester) async {
      final slot = GradeCatalog(
        1,
        HomeLanguage.spanish,
      ).lessons.firstWhere((s) => s.id.endsWith('.quantity.l02'));
      final store = MemoryLocalStateStore()
        ..value = LocalState.fromJson(
          LocalState(
            motherTongue: 'es',
            activeProfileId: 'ana',
            profiles: [
              StudentProfile(
                id: 'ana',
                name: 'Ana',
                lessonProgress: {
                  slot.id: const [3, 2],
                },
              ),
            ],
          ).toJson(),
        );
      await tester.pumpWidget(
        WasiTutor(stateStore: store, curriculumBank: Future.value(bank)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.map_outlined).last);
      await tester.pumpAndSettle();

      expect(find.text('Retomar clase en curso'), findsOneWidget);
      await tap(tester, find.byKey(const ValueKey('quick-resume-lesson')));
      expect(find.text('Continuar donde quedaste'), findsOneWidget);
      await tap(tester, find.byKey(const ValueKey('resume-lesson')));
      expect(find.text('Pregunta 4 de 10'), findsOneWidget);

      // Finish answering remaining 7 questions wrongly (2/10 -> level C)
      for (var i = 3; i < 10; i++) {
        await tap(tester, find.byKey(ValueKey('answer-${(i + 1) % 4}')));
        await tap(tester, find.byKey(const ValueKey('check-answer')));
        await tap(tester, find.byKey(const ValueKey('next-question')));
      }
      expect(find.text('2/10 · C'), findsOneWidget);
      expect(find.text('Sigamos paso a paso'), findsOneWidget);
      expect(find.text('Consejo de Kawsay'), findsOneWidget);

      await tap(tester, find.byKey(const ValueKey('retry-lesson')));
      expect(find.text('Pregunta 1 de 10'), findsOneWidget);
      for (var i = 0; i < 10; i++) {
        await tap(tester, find.byKey(ValueKey('answer-${i % 4}')));
        await tap(tester, find.byKey(const ValueKey('check-answer')));
        await tap(tester, find.byKey(const ValueKey('next-question')));
      }
      expect(find.text('10/10 · AD'), findsOneWidget);
      expect(find.text('¡Excelente logro!'), findsOneWidget);
    },
  );
}
