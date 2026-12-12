import 'dart:convert';
import 'learning_catalog.dart';

class CurriculumPack {
  static String pathFor(int grade, String course) =>
      'assets/curriculum/grade_$grade/$course.json';
  static final files = [
    for (final g in [1, 4, 6])
      for (final c in CourseKind.values) pathFor(g, c.name),
  ];
  static final slots = {
    for (final g in [1, 4, 6])
      for (final lang in HomeLanguage.values)
        for (final slot in GradeCatalog(g, lang).lessons) slot.id: slot,
  };
  final lessons = <String, LearningLesson>{};

  void add(String file, String json) {
    final batch = <String, LearningLesson>{};
    for (final row in jsonDecode(json) as List) {
      final id = row['id'] as String;
      final slot = slots[id];
      if (slot == null ||
          pathFor(slot.grade, slot.competency.course.id) != file ||
          lessons.containsKey(id) ||
          batch.containsKey(id)) {
        throw FormatException('Unknown, misplaced or duplicate lesson $id');
      }
      String field(dynamic v) {
        if (v is! String || v.trim().isEmpty) {
          throw FormatException('Missing text in $id');
        }
        return v.trim();
      }

      final questions = <LearningQuestion>[];
      final prompts = <String>{};
      for (final q in row['questions'] as List) {
        final prompt = field(q['prompt']);
        final options = (q['options'] as List).map(field).toList();
        if (options.length != 4 ||
            options.map((v) => v.toLowerCase()).toSet().length != 4 ||
            !prompts.add(prompt)) {
          throw FormatException('Repeated prompt or invalid options in $id');
        }
        questions.add(
          LearningQuestion(
            id: '$id.q${questions.length + 1}',
            prompt: prompt,
            options: options,
            correctIndex: q['correctIndex'] as int,
            explanation: field(q['explanation']),
          ),
        );
      }
      final reference = field(row['curricularReference']);
      if (!reference.startsWith('${LearningCompetency.source}#page=') ||
          !RegExp(r'#page=[1-9][0-9]*\b').hasMatch(reference)) {
        throw FormatException('Missing MINEDU page in $id');
      }
      batch[id] = LearningLesson(
        slot: slot,
        title: field(row['title']),
        objective: field(row['objective']),
        explanation: field(row['explanation']),
        example: row['example'] as String? ?? '',
        guidedPractice: row['guidedPractice'] as String? ?? '',
        learned: field(row['learned']),
        curricularReference: reference,
        questions: questions,
      );
    }
    lessons.addAll(batch);
  }
}
