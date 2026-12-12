import 'dart:convert';
import 'learning_catalog.dart';

import 'package:shared_preferences/shared_preferences.dart';

class StudentProfile {
  const StudentProfile({
    required this.id,
    required this.name,
    this.schoolCode,
    this.grade = 1,
    this.completed = const {},
    this.earnedStars = const {},
    this.answered = 0,
    this.correct = 0,
    this.streak = 0,
    this.lastStudyDate,
    this.bonusWon = 0,
    this.quizPoints = 0,
    this.tutorMessages = const [],
    this.lessonProgress = const {},
    this.learningProgress,
  });

  final String id;
  final String name;
  final String? schoolCode;
  final int grade;
  final Map<int, int> completed;
  final Map<String, int> earnedStars;
  final int answered;
  final int correct;
  final int streak;
  final String? lastStudyDate;
  final int bonusWon;
  final int quizPoints;
  final List<(String, String)> tutorMessages;

  /// Avance dentro de una parada que el estudiante dejo a medias:
  /// clave "grado:indice" (o "grado:bonus") con [preguntaActual, aciertos].
  final Map<String, List<int>> lessonProgress;
  // Additive v2 extension: null means no new-curriculum activity yet.
  final LearningProgress? learningProgress;

  factory StudentProfile.fromJson(Map<String, dynamic> data) => StudentProfile(
    id: data['id'] as String,
    learningProgress: data['learningProgress'] is Map<String, dynamic>
        ? LearningProgress.fromJson(
            data['learningProgress'] as Map<String, dynamic>,
          )
        : null,
    name: data['name'] as String? ?? '',
    schoolCode: data['schoolCode'] as String?,
    grade: (data['grade'] as int? ?? 1).clamp(1, 6),
    completed: {
      for (final entry
          in (data['completed'] as Map<String, dynamic>? ?? {}).entries)
        if (int.tryParse(entry.key) != null)
          int.parse(entry.key): (entry.value as int).clamp(0, 13),
    },
    earnedStars: {
      for (final entry
          in (data['earnedStars'] as Map<String, dynamic>? ?? {}).entries)
        entry.key: (entry.value as int).clamp(0, 3),
    },
    answered: (data['answered'] as int? ?? 0).clamp(0, 1000000),
    correct: (data['correct'] as int? ?? 0).clamp(0, 1000000),
    streak: (data['streak'] as int? ?? 0).clamp(0, 1000000),
    lastStudyDate: data['lastStudyDate'] as String?,
    bonusWon: (data['bonusWon'] as int? ?? 0).clamp(0, 1000000),
    quizPoints: (data['quizPoints'] as int? ?? 0).clamp(0, 1000000),
    tutorMessages: [
      for (final message in data['tutorMessages'] as List<dynamic>? ?? [])
        if (message is Map<String, dynamic>)
          (
            message['role'] as String? ?? 'tutor',
            message['text'] as String? ?? '',
          ),
    ],
    lessonProgress: {
      for (final entry
          in (data['lessonProgress'] as Map<String, dynamic>? ?? {}).entries)
        if (entry.value is List && (entry.value as List).length >= 2)
          entry.key: [
            ((entry.value as List)[0] as num).toInt().clamp(0, 100),
            ((entry.value as List)[1] as num).toInt().clamp(0, 100),
          ],
    },
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    if (learningProgress != null)
      'learningProgress': learningProgress!.toJson(),
    'name': name,
    'schoolCode': schoolCode,
    'grade': grade,
    'completed': {
      for (final entry in completed.entries) '${entry.key}': entry.value,
    },
    'earnedStars': earnedStars,
    'answered': answered,
    'correct': correct,
    'streak': streak,
    'lastStudyDate': lastStudyDate,
    'bonusWon': bonusWon,
    'quizPoints': quizPoints,
    'tutorMessages': [
      for (final message in tutorMessages)
        {'role': message.$1, 'text': message.$2},
    ],
    'lessonProgress': lessonProgress,
  };
}

class LocalState {
  const LocalState({
    this.studentName = '',
    this.schoolCode,
    this.grade = 1,
    this.quechua = false,
    this.motherTongue,
    this.dark = true,
    this.voiceEnabled = true,
    this.completed = const {},
    this.earnedStars = const {},
    this.answered = 0,
    this.correct = 0,
    this.streak = 0,
    this.lastStudyDate,
    this.bonusWon = 0,
    this.quizPoints = 0,
    this.tutorMessages = const [],
    this.lessonProgress = const {},
    this.activeProfileId,
    this.profiles = const [],
  });

  // Active-profile mirrors support the existing screen and test interfaces.
  final String studentName;
  final String? schoolCode;
  final int grade;
  final bool quechua;
  final String? motherTongue;
  final bool dark;
  final bool voiceEnabled;
  final Map<int, int> completed;
  final Map<String, int> earnedStars;
  final int answered;
  final int correct;
  final int streak;
  final String? lastStudyDate;
  final int bonusWon;
  final int quizPoints;
  final List<(String, String)> tutorMessages;
  final Map<String, List<int>> lessonProgress;
  final String? activeProfileId;
  final List<StudentProfile> profiles;

  GradeCatalog? get learningCatalog => switch (motherTongue) {
    'es' => GradeCatalog(grade, HomeLanguage.spanish),
    'qu' => GradeCatalog(grade, HomeLanguage.quechua),
    _ => null,
  };

  factory LocalState.fromJson(Map<String, dynamic> data) {
    if (data['profiles'] case final List<dynamic> rawProfiles) {
      final profiles = [
        for (final item in rawProfiles)
          if (item is Map<String, dynamic>) StudentProfile.fromJson(item),
      ];
      if (profiles.isNotEmpty) {
        final requested = data['activeProfileId'] as String?;
        final active =
            profiles.where((profile) => profile.id == requested).firstOrNull ??
            profiles.first;
        return LocalState(
          studentName: active.name,
          schoolCode: active.schoolCode,
          grade: active.grade,
          quechua: data['quechua'] as bool? ?? false,
          motherTongue: data['motherTongue'] as String?,
          dark: data['dark'] as bool? ?? true,
          voiceEnabled: data['voiceEnabled'] as bool? ?? true,
          completed: active.completed,
          earnedStars: active.earnedStars,
          answered: active.answered,
          correct: active.correct,
          streak: active.streak,
          lastStudyDate: active.lastStudyDate,
          bonusWon: active.bonusWon,
          quizPoints: active.quizPoints,
          tutorMessages: active.tutorMessages,
          lessonProgress: active.lessonProgress,
          activeProfileId: active.id,
          profiles: profiles,
        );
      }
    }
    final legacy = StudentProfile.fromJson({
      ...data,
      'id': 'legacy',
      'name': data['studentName'] as String? ?? '',
    });
    return LocalState(
      studentName: legacy.name,
      schoolCode: legacy.schoolCode,
      grade: legacy.grade,
      quechua: data['quechua'] as bool? ?? false,
      motherTongue: data['motherTongue'] as String?,
      dark: data['dark'] as bool? ?? true,
      voiceEnabled: data['voiceEnabled'] as bool? ?? true,
      completed: legacy.completed,
      earnedStars: legacy.earnedStars,
      answered: legacy.answered,
      correct: legacy.correct,
      streak: legacy.streak,
      lastStudyDate: legacy.lastStudyDate,
      bonusWon: legacy.bonusWon,
      quizPoints: legacy.quizPoints,
      lessonProgress: legacy.lessonProgress,
      activeProfileId: legacy.id,
      profiles: [legacy],
    );
  }

  Map<String, dynamic> toJson() => {
    'version': 2,
    'activeProfileId': activeProfileId,
    'profiles': [for (final profile in profiles) profile.toJson()],
    'quechua': quechua,
    'motherTongue': motherTongue,
    'dark': dark,
    'voiceEnabled': voiceEnabled,
  };
}

class LocalStateStore {
  const LocalStateStore();
  static const _legacyKey = 'wasitutor.flutter.state.v1';
  static const _key = 'wasitutor.flutter.state.v2';

  Future<LocalState> load() async {
    final preferences = SharedPreferencesAsync();
    final current = await preferences.getString(_key);
    if (current != null) {
      return LocalState.fromJson(jsonDecode(current) as Map<String, dynamic>);
    }
    final legacy = await preferences.getString(_legacyKey);
    if (legacy == null) return const LocalState();
    final migrated = LocalState.fromJson(
      jsonDecode(legacy) as Map<String, dynamic>,
    );
    await save(migrated);
    return migrated;
  }

  Future<void> save(LocalState state) =>
      SharedPreferencesAsync().setString(_key, jsonEncode(state.toJson()));
}

class MemoryLocalStateStore extends LocalStateStore {
  LocalState value = const LocalState(motherTongue: 'es');

  @override
  Future<LocalState> load() async => value;

  @override
  Future<void> save(LocalState state) async {
    value = state;
  }
}
