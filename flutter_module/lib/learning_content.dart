import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'curriculum_pack.dart';
import 'learning_catalog.dart';

typedef LearningText = String Function(String es, String qu);

String courseTitle(LearningCourse course, LearningText t) =>
    t(course.title, switch (course.kind) {
      CourseKind.social => 'Ayllu kawsay',
      CourseKind.communication => 'Rimay',
      CourseKind.english => 'Inglés simi',
      CourseKind.spanishSecond => 'Castellano iskay kaq simi',
      CourseKind.math => 'Yupay',
      CourseKind.science => 'Yachay kamay',
      CourseKind.religion => 'Iñiy yachay',
    });

String competencyTitle(LearningCompetency competency, LearningText t) {
  final labels = <String, (String, String)>{
    'identity': competency.course.kind == CourseKind.religion
        ? ('Mi identidad y mi fe', 'Kayninniywan iñiyniywan')
        : ('Construyo mi identidad', 'Kayninniyta riqsini'),
    'democraticParticipation': (
      'Convivo y participo',
      'Kuska kawsani, yanapani',
    ),
    'history': ('Comprendo nuestra historia', 'Ñawpa kawsayninchikta hamutani'),
    'environment': (
      'Cuido mi espacio y el ambiente',
      'Kawsana pachayta waqaychani',
    ),
    'economicResources': (
      'Uso los recursos con responsabilidad',
      'Kapuqkunata allinta llamk’achini',
    ),
    'oral': ('Me comunico oralmente', 'Rimaspa willakuni'),
    'reading': ('Leo diversos textos', 'Imaymana qillqasqata ñawinchani'),
    'writing': ('Escribo diversos textos', 'Imaymana qillqasqata qillqani'),
    'quantity': (
      'Resuelvo problemas de cantidad',
      'Haykaman chayasqanta yachani',
    ),
    'patterns': (
      'Descubro patrones y cambios',
      'Kutipakuqkunata, tikrakuqkunata riqsini',
    ),
    'geometry': (
      'Exploro formas y ubicaciones',
      'Rikchaykunata, maypi kasqanta riqsini',
    ),
    'data': ('Organizo datos y posibilidades', 'Willakuykunata huñuni'),
    'inquiry': ('Investigo y descubro', 'Tapukuspa yachani'),
    'explanation': (
      'Explico el mundo que me rodea',
      'Muyuriq pachaymanta willani',
    ),
    'technology': ('Diseño soluciones', 'Allichaykunata rurani'),
    'faithExperience': (
      'Vivo mi fe en comunidad',
      'Aylluypi iñiyniywan kawsani',
    ),
  };
  final label = labels[competency.key]!;
  return t(label.$1, label.$2);
}

final _pack = CurriculumPack();
Future<void>? _loading;
Future<void> loadLearningContent() => _loading ??= Future.wait([
  for (final file in CurriculumPack.files) _loadFile(file),
]).then((_) {});

Future<void> _loadFile(String file) async {
  try {
    _pack.add(file, await rootBundle.loadString(file));
  } catch (error) {
    // Keep other courses available if a package is damaged.
    debugPrint('Curriculum $file: $error');
  }
}

bool hasLearningContent(LessonSlot slot) => _pack.lessons.containsKey(slot.id);
LearningLesson? learningLesson(LessonSlot slot, LearningText t) =>
    _pack.lessons[slot.id];
