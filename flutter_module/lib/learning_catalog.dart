/// Phase 3 curriculum structure. Slots are not published lessons.
enum HomeLanguage { spanish, quechua }

enum CourseKind {
  social,
  communication,
  english,
  spanishSecond,
  math,
  science,
  religion,
}

class LearningCourse {
  const LearningCourse(
    this.kind,
    this.title,
    this.competencyKeys,
    this.lessonsPerCompetency,
  );
  final CourseKind kind;
  final String title;
  final List<String> competencyKeys;
  final int lessonsPerCompetency;
  String get id => kind.name;
}

class LearningCompetency {
  const LearningCompetency(this.id, this.course, this.key);
  final String id;
  final LearningCourse course;
  final String key;
  static const source =
      'https://www.minedu.gob.pe/curriculo/pdf/programa-nivel-primaria-ebr.pdf';
}

class LessonSlot {
  const LessonSlot(
    this.id,
    this.grade,
    this.competency,
    this.number,
    this.contentLanguage,
  );
  final String id;
  final int grade;
  final LearningCompetency competency;
  final int number;
  final String contentLanguage;
}

class GradeCatalog {
  GradeCatalog(this.grade, this.language) {
    if (grade < 1 || grade > 6) throw ArgumentError.value(grade, 'grade');
  }
  final int grade;
  final HomeLanguage language;
  bool get inPreparation => grade != 1 && grade != 4 && grade != 6;
  List<LearningCourse> get courses => inPreparation
      ? const []
      : [
          social,
          communication,
          language == HomeLanguage.spanish ? english : spanishSecond,
          math,
          science,
          religion,
        ];

  List<LessonSlot> get lessons => [
    for (final course in courses)
      for (final key in course.competencyKeys)
        for (var number = 1; number <= course.lessonsPerCompetency; number++)
          _slot(course, key, number),
  ];

  LessonSlot _slot(LearningCourse course, String key, int number) {
    final contentLanguage = course.kind == CourseKind.english
        ? 'en'
        : course.kind == CourseKind.spanishSecond
        ? 'es'
        : language == HomeLanguage.quechua
        ? 'qu'
        : 'es';
    // Language variants deliberately have separate results and stable IDs.
    final competencyId = 'g$grade.${course.id}.$contentLanguage.$key';
    return LessonSlot(
      '$competencyId.l${number.toString().padLeft(2, '0')}',
      grade,
      LearningCompetency(competencyId, course, key),
      number,
      contentLanguage,
    );
  }

  static const social = LearningCourse(CourseKind.social, 'Personal Social', [
    'identity',
    'democraticParticipation',
    'history',
    'environment',
    'economicResources',
  ], 5);
  static const communication = LearningCourse(
    CourseKind.communication,
    'Comunicación',
    ['oral', 'reading', 'writing'],
    10,
  );
  static const english = LearningCourse(CourseKind.english, 'Inglés', [
    'oral',
    'reading',
    'writing',
  ], 5);
  static const spanishSecond = LearningCourse(
    CourseKind.spanishSecond,
    'Castellano como segunda lengua',
    ['oral', 'reading', 'writing'],
    5,
  );
  static const math = LearningCourse(CourseKind.math, 'Matemática', [
    'quantity',
    'patterns',
    'geometry',
    'data',
  ], 10);
  static const science = LearningCourse(
    CourseKind.science,
    'Ciencia y Tecnología',
    ['inquiry', 'explanation', 'technology'],
    8,
  );
  static const religion = LearningCourse(
    CourseKind.religion,
    'Educación Religiosa',
    ['identity', 'faithExperience'],
    5,
  );
}

class LearningQuestion {
  LearningQuestion({
    required this.id,
    required this.prompt,
    required List<String> options,
    required this.correctIndex,
    required this.explanation,
  }) : options = List.unmodifiable(options) {
    if (id.isEmpty ||
        prompt.isEmpty ||
        explanation.isEmpty ||
        options.length < 2 ||
        options.any((option) => option.isEmpty) ||
        correctIndex < 0 ||
        correctIndex >= options.length) {
      throw ArgumentError('Invalid question');
    }
  }
  final String id, prompt, explanation;
  final List<String> options;
  final int correctIndex;
}

class LearningLesson {
  LearningLesson({
    required this.slot,
    required this.title,
    required this.objective,
    required this.explanation,
    required this.learned,
    required this.curricularReference,
    this.example = '',
    this.guidedPractice = '',
    required List<LearningQuestion> questions,
  }) : questions = List.unmodifiable(questions) {
    if ([
          title,
          objective,
          explanation,
          learned,
          curricularReference,
        ].any((text) => text.trim().isEmpty) ||
        questions.length != 10 ||
        questions.map((q) => q.id).toSet().length != 10) {
      throw ArgumentError(
        'A published prototype lesson requires content and ten unique questions',
      );
    }
  }
  final LessonSlot slot;
  final String title,
      objective,
      explanation,
      example,
      guidedPractice,
      learned,
      curricularReference;
  final List<LearningQuestion> questions;
  String get id => slot.id;
}

class LearningAttempt {
  LearningAttempt({
    required this.id,
    required this.lessonId,
    required this.finishedAt,
    required this.correct,
    required this.explanationCompleted,
  }) {
    if (id.isEmpty || lessonId.isEmpty || correct < 0 || correct > 10) {
      throw ArgumentError('Invalid completed ten-question attempt');
    }
  }
  final String id, lessonId;
  final DateTime finishedAt;
  final int correct;
  final bool explanationCompleted;
  String get level => correct >= 9
      ? 'AD'
      : correct >= 6
      ? 'A'
      : correct >= 3
      ? 'B'
      : 'C';
  Map<String, dynamic> toJson() => {
    'id': id,
    'lessonId': lessonId,
    'finishedAt': finishedAt.toIso8601String(),
    'correct': correct,
    'explanationCompleted': explanationCompleted,
  };
  factory LearningAttempt.fromJson(Map<String, dynamic> data) =>
      LearningAttempt(
        id: data['id'] as String,
        lessonId: data['lessonId'] as String,
        finishedAt: DateTime.parse(data['finishedAt'] as String),
        correct: data['correct'] as int,
        explanationCompleted: data['explanationCompleted'] as bool,
      );
}

/// Separate from the legacy thirteen-stop route; owned by one student profile.
class LearningProgress {
  LearningProgress({
    Set<String> completed = const {},
    Map<String, LearningAttempt> latest = const {},
  }) : completed = Set.unmodifiable(completed),
       latest = Map.unmodifiable(latest);
  final Set<String> completed;
  final Map<String, LearningAttempt> latest;
  LearningProgress record(LearningAttempt attempt) {
    final previous = latest[attempt.lessonId];
    return LearningProgress(
      completed: {
        ...completed,
        if (attempt.explanationCompleted) attempt.lessonId,
      },
      latest: {
        ...latest,
        if (previous == null ||
            !previous.finishedAt.isAfter(attempt.finishedAt))
          attempt.lessonId: attempt,
      },
    );
  }

  Map<String, dynamic> toJson() => {
    'completed': completed.toList(),
    'latest': {
      for (final entry in latest.entries) entry.key: entry.value.toJson(),
    },
  };
  factory LearningProgress.fromJson(Map<String, dynamic> data) =>
      LearningProgress(
        completed: ((data['completed'] as List?) ?? []).cast<String>().toSet(),
        latest: {
          for (final entry
              in (data['latest'] as Map<String, dynamic>? ?? {}).entries)
            entry.key: LearningAttempt.fromJson(
              entry.value as Map<String, dynamic>,
            ),
        },
      );
}
