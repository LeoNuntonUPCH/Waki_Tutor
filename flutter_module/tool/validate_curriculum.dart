import 'dart:io';
import 'package:wasi_tutor_flutter/curriculum_pack.dart';
import 'package:wasi_tutor_flutter/learning_catalog.dart';

void main(List<String> args) {
  if (args.any((a) => !['--complete', '1', '4', '6'].contains(a))) {
    stderr.writeln('Use [1|4|6] [--complete]');
    exitCode = 2;
    return;
  }
  final pack = CurriculumPack();
  for (final grade in [1, 4, 6]) {
    if (args.any((s) => s != '--complete') && !args.contains('$grade')) {
      continue;
    }
    for (final kind in CourseKind.values) {
      final file = CurriculumPack.pathFor(grade, kind.name);
      try {
        pack.add(file, File(file).readAsStringSync());
      } catch (e) {
        stderr.writeln('$file: $e');
        exitCode = 1;
      }
    }
    for (final language in HomeLanguage.values) {
      final catalog = GradeCatalog(grade, language);
      final missing = catalog.lessons
          .where((s) => !pack.lessons.containsKey(s.id))
          .toList();
      final count = catalog.lessons.length - missing.length;
      stdout.writeln(
        'Grade $grade $language: $count/144 lessons, ${count * 10} questions',
      );
      for (final course in catalog.courses) {
        final ids = catalog.lessons.where(
          (s) => s.competency.course.id == course.id,
        );
        stdout.writeln(
          '  ${course.id}: ${ids.where((s) => pack.lessons.containsKey(s.id)).length}/${ids.length}',
        );
      }
      if (missing.isNotEmpty && args.contains('--complete')) {
        stderr.writeln(
          'Missing ${missing.first.id} and ${missing.length - 1} more',
        );
        exitCode = 1;
      }
    }
  }
}
