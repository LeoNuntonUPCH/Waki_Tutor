import 'results/result_card.dart';
import 'package:flutter/material.dart';
import 'learning_catalog.dart';
import 'learning_content.dart';

class LearningRoutePage extends StatelessWidget {
  const LearningRoutePage({
    super.key,
    required this.grade,
    required this.language,
    required this.text,
    required this.progress,
    required this.changeGrade,
    required this.onAttempt,
    required this.studentName,
    this.lessonProgress = const {},
    this.onLessonProgress,
    this.onClearLessonProgress,
  });
  final int grade;
  final HomeLanguage language;
  final LearningText text;
  final LearningProgress progress;
  final ValueChanged<int> changeGrade;
  final Future<void> Function(LearningAttempt) onAttempt;
  final String studentName;
  final Map<String, List<int>> lessonProgress;
  final void Function(String lessonId, int questionIndex, int correct)?
      onLessonProgress;
  final void Function(String lessonId)? onClearLessonProgress;

  @override
  Widget build(BuildContext context) {
    final catalog = GradeCatalog(grade, language);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var g = 1; g <= 6; g++)
              ChoiceChip(
                key: ValueKey('grade-$g'),
                label: Text('$g°'),
                selected: grade == g,
                onSelected: (_) => changeGrade(g),
              ),
          ],
        ),
        const SizedBox(height: 16),
        _heading(text('Ruta de $grade.º grado', '$grade.º ñiqipa ñannin')),
        const SizedBox(height: 12),
        if (catalog.inPreparation)
          _notice(text('En preparación', 'Wakichispa kachkan'))
        else ...[
          _notice(
            text(
              'Elige un curso. Puedes abrir cualquier clase disponible.',
              'Huk yachayta akllay. Mayqin wakichisqa yachaytapas kichayta atinki.',
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) => Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final course in catalog.courses)
                  SizedBox(
                    width: (constraints.maxWidth - 12) / 2,
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        key: ValueKey('course-${course.id}'),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => _CompetenciesPage(
                              catalog: catalog,
                              course: course,
                              text: text,
                              progress: progress,
                              lessonProgress: lessonProgress,
                              onAttempt: onAttempt,
                              onLessonProgress: onLessonProgress,
                              onClearLessonProgress: onClearLessonProgress,
                              studentName: studentName,
                            ),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            children: [
                              CourseIllustration(kind: course.kind),
                              const SizedBox(height: 10),
                              Text(
                                courseTitle(course, text),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                text(
                                  '${course.competencyKeys.length} competencias',
                                  '${course.competencyKeys.length} yachay atiykuna',
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

Widget _heading(String text) => Text(
  text,
  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
);
Widget _notice(String text) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 12),
  child: Text(text, style: const TextStyle(fontSize: 17)),
);

class _CompetenciesPage extends StatefulWidget {
  const _CompetenciesPage({
    required this.catalog,
    required this.course,
    required this.text,
    required this.progress,
    required this.onAttempt,
    required this.studentName,
    this.lessonProgress = const {},
    this.onLessonProgress,
    this.onClearLessonProgress,
  });
  final GradeCatalog catalog;
  final LearningCourse course;
  final LearningText text;
  final LearningProgress progress;
  final Future<void> Function(LearningAttempt) onAttempt;
  final String studentName;
  final Map<String, List<int>> lessonProgress;
  final void Function(String lessonId, int questionIndex, int correct)?
      onLessonProgress;
  final void Function(String lessonId)? onClearLessonProgress;
  @override
  State<_CompetenciesPage> createState() => _CompetenciesPageState();
}

class _CompetenciesPageState extends State<_CompetenciesPage> {
  late LearningProgress progress = widget.progress;
  GradeCatalog get catalog => widget.catalog;
  LearningCourse get course => widget.course;
  LearningText get text => widget.text;
  String get studentName => widget.studentName;
  Future<void> onAttempt(LearningAttempt attempt) async {
    await widget.onAttempt(attempt);
    if (mounted) setState(() => progress = progress.record(attempt));
  }

  @override
  Widget build(BuildContext context) => CourseTrailPage(
    catalog: catalog,
    course: course,
    text: text,
    initialProgress: progress,
    initialLessonProgress: widget.lessonProgress,
    onAttempt: onAttempt,
    onLessonProgress: widget.onLessonProgress,
    onClearLessonProgress: widget.onClearLessonProgress,
    studentName: studentName,
  );
}

class CourseIllustration extends StatelessWidget {
  const CourseIllustration({super.key, required this.kind});
  final CourseKind kind;
  @override
  Widget build(BuildContext context) {
    if (kind == CourseKind.math) {
      return SizedBox(
        width: 88,
        height: 88,
        child: Wrap(
          children: [
            for (var i = 0; i < 4; i++)
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: [
                    Colors.orange,
                    Colors.blue,
                    Colors.purple,
                    Colors.green,
                  ][i],
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Text(
                  ['+', '−', '×', '÷'][i],
                  style: const TextStyle(
                    fontSize: 32,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      );
    }
    final (icon, color) = switch (kind) {
      CourseKind.social => (Icons.diversity_3, Colors.orange),
      CourseKind.communication => (Icons.auto_stories, Colors.purple),
      CourseKind.english => (Icons.translate, Colors.blue),
      CourseKind.spanishSecond => (Icons.forum, Colors.teal),
      CourseKind.science => (Icons.science, Colors.green),
      CourseKind.religion => (Icons.volunteer_activism, Colors.pink),
      CourseKind.math => (Icons.calculate, Colors.blue),
    };
    return Container(
      width: 88,
      height: 88,
      decoration: BoxDecoration(
        color: color.withValues(alpha: .2),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Icon(icon, size: 56, color: color),
    );
  }
}

class CourseTrailPage extends StatefulWidget {
  const CourseTrailPage({
    super.key,
    required this.catalog,
    required this.course,
    required this.text,
    required this.initialProgress,
    required this.onAttempt,
    required this.studentName,
    this.initialLessonProgress = const {},
    this.onLessonProgress,
    this.onClearLessonProgress,
  });
  final GradeCatalog catalog;
  final LearningCourse course;
  final LearningText text;
  final LearningProgress initialProgress;
  final Future<void> Function(LearningAttempt) onAttempt;
  final String studentName;
  final Map<String, List<int>> initialLessonProgress;
  final void Function(String lessonId, int questionIndex, int correct)?
      onLessonProgress;
  final void Function(String lessonId)? onClearLessonProgress;
  @override
  State<CourseTrailPage> createState() => _CourseTrailPageState();
}

class _CourseTrailPageState extends State<CourseTrailPage> {
  late LearningProgress progress = widget.initialProgress;
  late final Map<String, List<int>> lessonProgress = {
    for (final entry in widget.initialLessonProgress.entries)
      entry.key: List<int>.from(entry.value),
  };
  final controller = ScrollController();
  final anchors = <String, GlobalKey>{};
  String? celebrated;
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> openLesson(LessonSlot slot) async {
    final lesson = learningLesson(slot, widget.text);
    if (lesson == null) return;
    var finished = false;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LearningLessonPage(
          lesson: lesson,
          slot: slot,
          previous: progress.latest[slot.id],
          text: widget.text,
          studentName: widget.studentName,
          savedProgress: lessonProgress[slot.id],
          onProgress: (questionIndex, correct) {
            widget.onLessonProgress?.call(slot.id, questionIndex, correct);
            if (mounted) {
              setState(() {
                lessonProgress[slot.id] = [questionIndex, correct];
              });
            }
          },
          onClearProgress: () {
            widget.onClearLessonProgress?.call(slot.id);
            if (mounted) {
              setState(() {
                lessonProgress.remove(slot.id);
              });
            }
          },
          onAttempt: (attempt) async {
            await widget.onAttempt(attempt);
            finished = true;
            if (mounted) {
              setState(() {
                progress = progress.record(attempt);
                lessonProgress.remove(slot.id);
              });
            }
          },
        ),
      ),
    );
    if (!mounted) return;
    if (finished) {
      setState(() => celebrated = null);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => celebrated = slot.id);
      });
    }
    final anchor = anchors[slot.id]?.currentContext;
    if (anchor != null && anchor.mounted) {
      await Scrollable.ensureVisible(
        anchor,
        duration: const Duration(milliseconds: 500),
        alignment: .3,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.text;
    final slots = widget.catalog.lessons
        .where((s) => s.competency.course.kind == widget.course.kind)
        .toList();
    final completed = slots
        .where((s) => progress.completed.contains(s.id))
        .length;
    return Scaffold(
      appBar: AppBar(title: Text(courseTitle(widget.course, t))),
      body: SingleChildScrollView(
        controller: controller,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  CourseIllustration(kind: widget.course.kind),
                  const SizedBox(height: 12),
                  _heading(t('Tu camino de aprendizaje', 'Yachay ñanniyki')),
                  _notice(
                    t(
                      '$completed de ${slots.length} clases completadas',
                      '$completed / ${slots.length} yachaykuna tukusqa',
                    ),
                  ),
                  LinearProgressIndicator(value: completed / slots.length),
                  _notice(
                    t(
                      'Puedes abrir cualquier clase disponible.',
                      'Mayqin wakichisqa yachaytapas kichayta atinki.',
                    ),
                  ),
                ],
              ),
            ),
            for (
              var section = 0;
              section < widget.course.competencyKeys.length;
              section++
            )
              Builder(
                builder: (context) {
                  final key = widget.course.competencyKeys[section];
                  final group = slots
                      .where((s) => s.competency.key == key)
                      .toList();
                  final count = group
                      .where((s) => progress.completed.contains(s.id))
                      .length;
                  return Column(
                    children: [
                      Container(
                        key: ValueKey('competency-$key'),
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        color: const Color(0xFF225A45),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t(
                                'Tramo ${section + 1}',
                                '${section + 1} kaq t’aqa',
                              ),
                              style: const TextStyle(
                                color: Colors.amber,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              competencyTitle(group.first.competency, t),
                              style: const TextStyle(
                                fontSize: 21,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '$count / ${group.length} ✓',
                              style: const TextStyle(color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                      LayoutBuilder(
                        builder: (context, box) {
                          final scale = MediaQuery.textScalerOf(
                            context,
                          ).scale(1);
                          final step =
                              235.0 + (scale > 1 ? (scale - 1) * 150 : 0);
                          return CustomPaint(
                            painter: _TrailPainter(
                              group.length,
                              step,
                              Theme.of(context).brightness == Brightness.dark,
                            ),
                            child: SizedBox(
                              width: box.maxWidth,
                              child: Column(
                                children: [
                                  for (var i = 0; i < group.length; i++)
                                    SizedBox(
                                      height: step,
                                      child: Align(
                                        alignment: Alignment(
                                          i.isEven ? -1 : 1,
                                          0,
                                        ),
                                        child: SizedBox(
                                          width: box.maxWidth * .6,
                                          child: Builder(
                                            builder: (context) {
                                              final slot = group[i];
                                              final lesson = learningLesson(
                                                slot,
                                                t,
                                              );
                                              final done = progress.completed
                                                  .contains(slot.id);
                                              final last =
                                                  progress.latest[slot.id];
                                              final inProgress =
                                                  lessonProgress[slot.id];
                                              anchors.putIfAbsent(
                                                slot.id,
                                                () => GlobalKey(),
                                              );
                                              return Column(
                                                key: anchors[slot.id],
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  AnimatedScale(
                                                    scale: celebrated == slot.id
                                                        ? 1.12
                                                        : 1,
                                                    duration: const Duration(
                                                      milliseconds: 450,
                                                    ),
                                                    child: Material(
                                                      color: done
                                                          ? const Color(
                                                              0xFF16864B,
                                                            )
                                                          : lesson != null
                                                          ? const Color(
                                                              0xFF2563EB,
                                                            )
                                                          : const Color(
                                                              0xFF64748B,
                                                            ),
                                                      elevation: 6,
                                                      shape: const CircleBorder(
                                                        side: BorderSide(
                                                          color: Colors.white,
                                                          width: 5,
                                                        ),
                                                      ),
                                                      child: InkWell(
                                                        key: ValueKey(
                                                          'lesson-${slot.number}-$key',
                                                        ),
                                                        customBorder:
                                                            const CircleBorder(),
                                                        onTap: lesson == null
                                                            ? null
                                                            : () => openLesson(
                                                                slot,
                                                              ),
                                                        child: SizedBox(
                                                          width: 76,
                                                          height: 76,
                                                          child: Icon(
                                                            done
                                                                ? Icons
                                                                      .check_circle
                                                                : lesson == null
                                                                ? Icons.schedule
                                                                : Icons
                                                                      .play_arrow,
                                                            color: Colors.white,
                                                            size: 36,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 10),
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 10,
                                                          vertical: 5,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: Theme.of(
                                                        context,
                                                      ).colorScheme.surface,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            16,
                                                          ),
                                                    ),
                                                    child: Text(
                                                      '${slot.number}. ${lesson?.title ?? t('En preparación', 'Wakichispa kachkan')}',
                                                      textAlign:
                                                          TextAlign.center,
                                                      style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontSize: 16,
                                                      ),
                                                    ),
                                                  ),
                                                  if (inProgress != null &&
                                                      inProgress.length >= 2 &&
                                                      inProgress[0] > 0 &&
                                                      inProgress[0] <
                                                          (lesson
                                                                  ?.questions
                                                                  .length ??
                                                              10))
                                                    Text(
                                                      t(
                                                        'A medias: pregunta ${inProgress[0] + 1}/10',
                                                        'Chawpipi: ${inProgress[0] + 1}/10 tapukuy',
                                                      ),
                                                      textAlign:
                                                          TextAlign.center,
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        backgroundColor: Color(
                                                          0xFFD97706,
                                                        ),
                                                      ),
                                                    ),
                                                  if (last != null)
                                                    Text(
                                                      t(
                                                        'Último intento: ${last.correct}/10 · ${last.level}',
                                                        'Qhipa kutichiy: ${last.correct}/10 · ${last.level}',
                                                      ),
                                                      textAlign:
                                                          TextAlign.center,
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        backgroundColor: Color(
                                                          0xFF225A45,
                                                        ),
                                                      ),
                                                    ),
                                                ],
                                              );
                                            },
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      if (section + 1 < widget.course.competencyKeys.length)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          color: const Color(0xFF225A45),
                          child: Text(
                            t(
                              '↓ El camino continúa en la siguiente competencia',
                              '↓ Qatiq yachay atiyman ñan qatipan',
                            ),
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                    ],
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _TrailPainter extends CustomPainter {
  const _TrailPainter(this.count, this.step, this.dark);
  final int count;
  final double step;
  final bool dark;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = dark ? const Color(0xFF164B3C) : const Color(0xFFA4E6B0),
    );
    final path = Path()..moveTo(size.width * .3, 0);
    for (var i = 0; i < count; i++) {
      final x = size.width * (i.isEven ? .3 : .7);
      final previousX = size.width * (i.isEven ? .7 : .3);
      final y = i * step + step / 2 - 30;
      if (i == 0) {
        path.lineTo(x, y);
      } else {
        path.cubicTo(previousX, y - step / 2, x, y - step / 2, x, y);
      }
    }
    path.lineTo(size.width * (count.isOdd ? .3 : .7), size.height);
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFBCA784)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 46,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFEBDDCA)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 34,
    );
    for (final metric in path.computeMetrics()) {
      for (double distance = 0; distance < metric.length; distance += 28) {
        canvas.drawPath(
          metric.extractPath(distance, distance + 12),
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TrailPainter old) =>
      old.count != count || old.step != step || old.dark != dark;
}

class LearningLessonPage extends StatefulWidget {
  const LearningLessonPage({
    super.key,
    required this.lesson,
    required this.slot,
    required this.previous,
    required this.text,
    required this.onAttempt,
    required this.studentName,
    this.savedProgress,
    this.onProgress,
    this.onClearProgress,
  });
  final LearningLesson lesson;
  final LessonSlot slot;
  final LearningAttempt? previous;
  final LearningText text;
  final Future<void> Function(LearningAttempt) onAttempt;
  final String studentName;
  final List<int>? savedProgress;
  final void Function(int questionIndex, int correct)? onProgress;
  final VoidCallback? onClearProgress;
  @override
  State<LearningLessonPage> createState() => _LearningLessonPageState();
}

class _LearningLessonPageState extends State<LearningLessonPage> {
  final scroll = ScrollController();
  bool choosingResume = false, practicing = false, checked = false, saving = false;
  int index = 0, correct = 0;
  int savedIndex = 0, savedCorrect = 0;
  int? selected;
  LearningAttempt? result;
  LearningAttempt? pendingAttempt;
  String? error;

  @override
  void initState() {
    super.initState();
    final saved = widget.savedProgress;
    final total = widget.lesson.questions.length;
    if (saved != null &&
        saved.length >= 2 &&
        saved[0] > 0 &&
        saved[0] < total) {
      savedIndex = saved[0];
      savedCorrect = saved[1].clamp(0, savedIndex);
      choosingResume = true;
    }
  }
  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  void top() {
    if (scroll.hasClients) {
      scroll.jumpTo(0);
    }
  }

  Future<void> finish() async {
    if (saving || result != null) return;
    final now = DateTime.now();
    pendingAttempt ??= LearningAttempt(
      id: '${widget.lesson.id}.${now.microsecondsSinceEpoch}',
      lessonId: widget.lesson.id,
      finishedAt: now,
      correct: correct,
      explanationCompleted: true,
    );
    setState(() {
      saving = true;
      error = null;
    });
    try {
      await widget.onAttempt(pendingAttempt!);
      widget.onClearProgress?.call();
      if (!mounted) return;
      setState(() {
        result = pendingAttempt;
        saving = false;
      });
      top();
    } catch (_) {
      if (mounted) {
        setState(() {
          saving = false;
          error = widget.text(
            'No se pudo guardar. Inténtalo otra vez.',
            'Mana waqaychasqachu. Hukmanta ruray.',
          );
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.text;
    final lesson = widget.lesson;
    final question = lesson.questions[index];
    Widget card(LearningAttempt attempt) => ResultCard(
      attempt: attempt,
      slot: widget.slot,
      title: lesson.title,
      studentName: widget.studentName,
      text: t,
    );
    return PopScope(
      canPop: !saving,
      child: Scaffold(
        appBar: AppBar(title: Text(lesson.title)),
        body: SafeArea(
          child: ListView(
            controller: scroll,
            padding: const EdgeInsets.all(20),
            children: [
              if (result != null) ...[
                const Icon(Icons.check_circle, size: 64),
                _heading(t('¡Clase completada!', '¡Yachayta tukurqanki!')),
                card(result!),
                _notice(
                  t(
                    result!.correct < 6
                        ? '¡Estás aprendiendo! Puedes practicar otra vez, paso a paso.'
                        : '¡Buen trabajo! Sigue practicando lo aprendido.',
                    result!.correct < 6
                        ? '¡Yachachkanki! Hukmanta pisimanta pisimanta ruray.'
                        : '¡Allin llamk’ay! Yachasqaykita rurallay.',
                  ),
                ),
                _notice(lesson.learned),
                FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(t('Volver a las clases', 'Yachaykunaman kutiy')),
                ),
              ] else if (choosingResume) ...[
                Image.asset('assets/kawsay_logo.png', height: 96),
                _heading(
                  t(
                    'Dejaste esta clase a medias',
                    'Kay yachayta chawpillapi saqirqanki',
                  ),
                ),
                _notice(
                  t(
                    'Quedaste en la pregunta ${savedIndex + 1} de ${lesson.questions.length} ($savedCorrect aciertos).',
                    '${savedIndex + 1} kaq tapukuypi qhipakurqanki (${lesson.questions.length}manta, $savedCorrect allin).',
                  ),
                ),
                FilledButton(
                  key: const ValueKey('resume-lesson'),
                  onPressed: () {
                    setState(() {
                      choosingResume = false;
                      practicing = true;
                      index = savedIndex;
                      correct = savedCorrect;
                      selected = null;
                      checked = false;
                    });
                    top();
                  },
                  child: Text(
                    t(
                      'Continuar donde quedaste',
                      'Maypi qhipakusqaykimanta qatiy',
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  key: const ValueKey('restart-lesson'),
                  onPressed: () {
                    widget.onClearProgress?.call();
                    setState(() {
                      choosingResume = false;
                      practicing = false;
                      index = 0;
                      correct = 0;
                      selected = null;
                      checked = false;
                    });
                    top();
                  },
                  child: Text(t('Empezar de nuevo', 'Mosoqmanta qallariy')),
                ),
              ] else if (!practicing) ...[
                Image.asset('assets/kawsay_logo.png', height: 96),
                _heading(t('Hoy aprenderé a…', 'Kunan yachasaq…')),
                _notice(lesson.objective),
                _heading(t('Aprendemos juntos', 'Kuska yachasun')),
                _notice(lesson.explanation),
                _notice(lesson.example),
                if (lesson.guidedPractice.isNotEmpty)
                  _notice(lesson.guidedPractice),
                _notice(lesson.learned),
                FilledButton(
                  key: const ValueKey('start-practice'),
                  onPressed: () {
                    setState(() => practicing = true);
                    top();
                  },
                  child: Text(
                    t('Ya leí · practicar', 'Ñawincharqani · rurasun'),
                  ),
                ),
                if (widget.previous != null) card(widget.previous!),
              ] else ...[
                Text(
                  t('Pregunta ${index + 1} de 10', 'Tapukuy ${index + 1} / 10'),
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(value: (index + 1) / 10),
                const SizedBox(height: 24),
                _heading(question.prompt),
                const SizedBox(height: 16),
                for (var option = 0; option < question.options.length; option++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: OutlinedButton(
                      key: ValueKey('answer-$option'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.all(18),
                        backgroundColor: selected == option
                            ? Theme.of(context).colorScheme.primaryContainer
                            : null,
                      ),
                      onPressed: checked
                          ? null
                          : () => setState(() => selected = option),
                      child: Text(
                        question.options[option],
                        style: const TextStyle(fontSize: 22),
                      ),
                    ),
                  ),
                if (!checked)
                  FilledButton(
                    key: const ValueKey('check-answer'),
                    onPressed: selected == null
                        ? null
                        : () {
                            setState(() {
                              checked = true;
                              if (selected == question.correctIndex) correct++;
                            });
                            if (index + 1 < lesson.questions.length) {
                              widget.onProgress?.call(index + 1, correct);
                            } else {
                              final priorCorrect =
                                  selected == question.correctIndex
                                  ? correct - 1
                                  : correct;
                              widget.onProgress?.call(index, priorCorrect);
                            }
                          },
                    child: Text(t('Comprobar', 'Qhawariy')),
                  ),
                if (checked) ...[
                  _notice(
                    selected == question.correctIndex
                        ? t('¡Correcto!', '¡Allinmi!')
                        : t('Vamos a aprender juntos.', 'Kuska yachasun.'),
                  ),
                  _notice(question.explanation),
                  if (error != null) _notice(error!),
                  FilledButton(
                    key: const ValueKey('next-question'),
                    onPressed: saving
                        ? null
                        : index == lesson.questions.length - 1
                        ? finish
                        : () {
                            setState(() {
                              index++;
                              selected = null;
                              checked = false;
                            });
                            widget.onProgress?.call(index, correct);
                            top();
                          },
                    child: Text(
                      saving
                          ? t('Guardando…', 'Waqaychaspa…')
                          : index == lesson.questions.length - 1
                          ? t('Ver resultado', 'Kutichiyta qhawariy')
                          : t('Siguiente pregunta', 'Qatiq tapukuy'),
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
