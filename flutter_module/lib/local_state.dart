import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class LocalState {
  const LocalState({
    this.studentName = '',
    this.schoolCode,
    this.grade = 1,
    this.quechua = false,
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
  });

  final String studentName;
  final String? schoolCode;
  final int grade;
  final bool quechua;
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

  factory LocalState.fromJson(Map<String, dynamic> data) => LocalState(
    studentName: data['studentName'] as String? ?? '',
    schoolCode: data['schoolCode'] as String?,
    grade: (data['grade'] as int? ?? 1).clamp(1, 6),
    quechua: data['quechua'] as bool? ?? false,
    dark: data['dark'] as bool? ?? true,
    voiceEnabled: data['voiceEnabled'] as bool? ?? true,
    completed: {
      for (final entry
          in (data['completed'] as Map<String, dynamic>? ?? {}).entries)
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
  );

  Map<String, dynamic> toJson() => {
    'studentName': studentName,
    'schoolCode': schoolCode,
    'grade': grade,
    'quechua': quechua,
    'dark': dark,
    'voiceEnabled': voiceEnabled,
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
  };
}

class LocalStateStore {
  const LocalStateStore();
  static const _key = 'wasitutor.flutter.state.v1';

  Future<LocalState> load() async {
    final raw = await SharedPreferencesAsync().getString(_key);
    if (raw == null) return const LocalState();
    return LocalState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> save(LocalState state) =>
      SharedPreferencesAsync().setString(_key, jsonEncode(state.toJson()));
}

class MemoryLocalStateStore extends LocalStateStore {
  LocalState value = const LocalState();

  @override
  Future<LocalState> load() async => value;

  @override
  Future<void> save(LocalState state) async {
    value = state;
  }
}
