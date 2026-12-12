import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:wasi_tutor_flutter/main.dart';
import 'package:wasi_tutor_flutter/curriculum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:wasi_tutor_flutter/learning_catalog.dart';
import 'package:wasi_tutor_flutter/local_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late CurriculumBank bank;
  setUpAll(() async => bank = await CurriculumBank.load());
  testWidgets('an existing screen save retains new curriculum progress', (
    tester,
  ) async {
    final progress = LearningProgress().record(
      LearningAttempt(
        id: 'a1',
        lessonId: 'lesson',
        finishedAt: DateTime(2026),
        correct: 8,
        explanationCompleted: true,
      ),
    );
    final store = MemoryLocalStateStore()
      ..value = LocalState.fromJson(
        LocalState(
          motherTongue: 'qu',
          profiles: [
            StudentProfile(id: 'ana', name: 'Ana', learningProgress: progress),
          ],
          activeProfileId: 'ana',
        ).toJson(),
      );
    await tester.pumpWidget(
      WasiTutor(stateStore: store, curriculumBank: Future.value(bank)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.volume_up).first);
    await tester.pumpAndSettle();
    expect(store.value.voiceEnabled, isFalse);
    expect(
      store.value.profiles.single.learningProgress!.latest['lesson']!.correct,
      8,
    );
    expect(
      store.value.learningCatalog!.courses.map((c) => c.kind),
      contains(CourseKind.spanishSecond),
    );
  });
  test(
    'both active grades have six courses, twenty competencies and 144 slots per language',
    () {
      final allIds = <String>{};
      for (final grade in [1, 4, 6]) {
        for (final language in HomeLanguage.values) {
          final catalog = GradeCatalog(grade, language);
          expect(catalog.courses.length, 6);
          expect(catalog.lessons.length, 144);
          expect(
            catalog.lessons.map((l) => l.competency.id).toSet().length,
            20,
          );
          expect(catalog.lessons.map((l) => l.id).toSet().length, 144);
          expect(
            catalog.courses.map(
              (c) => catalog.lessons
                  .where((l) => l.competency.course.id == c.id)
                  .length,
            ),
            [25, 30, 15, 40, 24, 10],
          );
          for (final slot in catalog.lessons) {
            expect(allIds.add(slot.id), isTrue);
          }
          expect(
            catalog.lessons.map((l) => l.id),
            GradeCatalog(grade, language).lessons.map((l) => l.id),
          );
        }
      }
    },
  );
  test(
    'home language selects second language without taking display language',
    () {
      final es = GradeCatalog(1, HomeLanguage.spanish);
      final qu = GradeCatalog(1, HomeLanguage.quechua);
      expect(es.courses.map((c) => c.kind), contains(CourseKind.english));
      expect(
        es.courses.map((c) => c.kind),
        isNot(contains(CourseKind.spanishSecond)),
      );
      expect(qu.courses.map((c) => c.kind), contains(CourseKind.spanishSecond));
      expect(
        qu.courses.map((c) => c.kind),
        isNot(contains(CourseKind.english)),
      );
      expect(
        qu.lessons
            .where((l) => l.competency.course.kind == CourseKind.communication)
            .every((l) => l.contentLanguage == 'qu'),
        isTrue,
      );
      for (final grade in [2, 3, 5]) {
        expect(GradeCatalog(grade, HomeLanguage.spanish).inPreparation, isTrue);
        expect(GradeCatalog(grade, HomeLanguage.quechua).lessons, isEmpty);
      }
      expect(GradeCatalog(4, HomeLanguage.spanish).inPreparation, isFalse);
      expect(GradeCatalog(4, HomeLanguage.quechua).lessons.length, 144);
    },
  );
  test('practice thresholds, permanent checks and latest attempt', () {
    var progress = LearningProgress();
    const levels = ['C', 'C', 'C', 'B', 'B', 'B', 'A', 'A', 'A', 'AD', 'AD'];
    for (var correct = 0; correct <= 10; correct++) {
      final attempt = LearningAttempt(
        id: 'a$correct',
        lessonId: 'lesson',
        finishedAt: DateTime(2026, 12, 12, correct),
        correct: correct,
        explanationCompleted: correct == 0,
      );
      expect(attempt.level, levels[correct]);
      progress = progress.record(attempt);
      expect(progress.completed, contains('lesson'));
    }
    expect(progress.latest['lesson']!.id, 'a10');
    expect(
      () => LearningAttempt(
        id: 'bad',
        lessonId: 'lesson',
        finishedAt: DateTime.now(),
        correct: 11,
        explanationCompleted: true,
      ),
      throwsArgumentError,
    );
  });
  test(
    'v2 upgrade preserves both profiles and legacy data without mapping new checks',
    () async {
      final original = jsonEncode(
        LocalState(
          activeProfileId: 'ana',
          motherTongue: 'qu',
          profiles: [
            const StudentProfile(
              id: 'ana',
              name: 'Ana',
              grade: 2,
              completed: {1: 3},
              earnedStars: {'1:0': 3},
              tutorMessages: [('student', 'Hola')],
            ),
            const StudentProfile(id: 'carlos', name: 'Carlos', quizPoints: 20),
          ],
        ).toJson(),
      );
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.withData({
            'wasitutor.flutter.state.v2': original,
          });
      const store = LocalStateStore();
      final loaded = await store.load();
      expect(loaded.profiles.every((p) => p.learningProgress == null), isTrue);
      await store.save(loaded);
      expect(
        jsonDecode(
          (await SharedPreferencesAsync().getString(
            'wasitutor.flutter.state.v2',
          ))!,
        ),
        jsonDecode(original),
      );
      final progress = LearningProgress().record(
        LearningAttempt(
          id: 'a1',
          lessonId: 'g1.math.es.quantity.l01',
          finishedAt: DateTime(2026, 12, 12),
          correct: 9,
          explanationCompleted: true,
        ),
      );
      final updatedAna = StudentProfile.fromJson({
        ...loaded.profiles.first.toJson(),
        'learningProgress': progress.toJson(),
      });
      await store.save(
        LocalState(
          activeProfileId: 'ana',
          motherTongue: 'qu',
          profiles: [updatedAna, loaded.profiles.last],
        ),
      );
      final reopened = await store.load();
      expect(reopened.profiles.first.completed, {1: 3});
      expect(
        reopened.profiles.first.learningProgress!.latest.values.single.level,
        'AD',
      );
      expect(reopened.profiles.last.learningProgress, isNull);
      expect(reopened.profiles.last.quizPoints, 20);
      expect(reopened.profiles.first.tutorMessages.single.$2, 'Hola');
    },
  );
}
