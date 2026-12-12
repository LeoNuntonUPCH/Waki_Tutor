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

/// Only the published sample is playable. Empty catalog slots remain visible.
bool hasLearningContent(LessonSlot slot) =>
    slot.grade == 1 &&
    slot.competency.course.kind == CourseKind.math &&
    slot.competency.key == 'quantity' &&
    slot.number == 2;

LearningLesson? learningLesson(LessonSlot slot, LearningText t) {
  if (!hasLearningContent(slot)) return null;
  const counts = [3, 5, 2, 7, 4, 8, 1, 6, 10, 9];
  return LearningLesson(
    slot: slot,
    title: t('Contamos semillas hasta diez', 'Muhukunata chunkakama yupasun'),
    objective: t(
      'Contar hasta diez objetos sin saltar ni repetir ninguno.',
      'Chunkakama yupay, mana saqispa nitaq kutipaspa.',
    ),
    explanation: t(
      'Señala cada semilla una sola vez y di un número: uno, dos, tres… El último número te dice cuántas semillas hay.',
      'Sapa muhuta huk kutillata rikuchiy, hinaspa yupay: huk, iskay, kimsa… Qhipa yupayqa hayka muhu kasqanta willasunki.',
    ),
    example: t(
      'Ana tiene estas semillas: ● ● ●. Las señala: uno, dos, tres. Tiene 3 semillas.',
      'Anapa muhunkuna: ● ● ●. Rikuchispa yupan: huk, iskay, kimsa. 3 muhuyuqmi.',
    ),
    guidedPractice: t(
      'Prueba con tus dedos: muestra cuatro. Toca cada dedo una vez mientras cuentas. ¿Llegaste a cuatro?',
      'Tawa ruk’anaykita rikuchiy. Sapa ruk’anata huk kutillata llamispa yupay. Tawaman chayarqankichu?',
    ),
    learned: t(
      'Ahora puedo contar un grupo de hasta diez objetos, uno por uno.',
      'Kunanqa chunkakama kaqkunata hukmanta hukmanta yupayta atini.',
    ),
    curricularReference:
        '${LearningCompetency.source}#page=140 — Matemática, cantidad, primer grado: conteo y representación de cantidades. Actividad original de prototipo.',
    questions: [
      for (var i = 0; i < counts.length; i++)
        LearningQuestion(
          id: '${slot.id}.q${i + 1}',
          prompt:
              '${t('¿Cuántas semillas hay?', 'Hayka muhukunataq kachkan?')}\n\n${List.filled(counts[i], '●').join(' ')}',
          options: [
            for (var option = 0; option < 4; option++)
              '${(counts[i] - 1 + option - i % 4 + 10) % 10 + 1}',
          ],
          correctIndex: i % 4,
          explanation: t(
            'Cuenta una vez cada punto. Hay ${counts[i]} semillas.',
            'Sapa chikuta huk kutillata yupay. ${counts[i]} muhukuna kachkan.',
          ),
        ),
    ],
  );
}
