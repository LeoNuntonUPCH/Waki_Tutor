import 'dart:math' as math;
import 'results/result_card.dart';
import 'package:flutter/material.dart';
import 'kawsay_mascot.dart';
import 'learning_catalog.dart';
import 'learning_content.dart';

Color _courseAccent(CourseKind kind) => switch (kind) {
  CourseKind.social => const Color(0xFFEA580C),
  CourseKind.communication => const Color(0xFF7C3AED),
  CourseKind.english => const Color(0xFF0284C7),
  CourseKind.spanishSecond => const Color(0xFF0D9488),
  CourseKind.math => const Color(0xFF2563EB),
  CourseKind.science => const Color(0xFF059669),
  CourseKind.religion => const Color(0xFFDB2777),
};

double _bottomPadding(BuildContext context, {double minimum = 24}) {
  final bottom = MediaQuery.viewPaddingOf(context).bottom;
  return bottom > minimum ? bottom : minimum;
}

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
    this.onSpeak,
    this.onStopSpeech,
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
  final Future<void> Function(String text)? onSpeak;
  final Future<void> Function()? onStopSpeech;

  @override
  Widget build(BuildContext context) {
    final catalog = GradeCatalog(grade, language);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    (LessonSlot, LearningLesson, List<int>)? quickResume;
    for (final slot in catalog.lessons) {
      final saved = lessonProgress[slot.id];
      if (saved != null && saved.length >= 2 && saved[0] > 0 && saved[0] < 10) {
        final lesson = learningLesson(slot, text);
        if (lesson != null) {
          quickResume = (slot, lesson, saved);
          break;
        }
      }
    }
    final totalCompleted = catalog.lessons
        .where((s) => progress.completed.contains(s.id))
        .length;
    final totalCount = catalog.lessons.length;
    return Scrollbar(
      child: ListView(
        cacheExtent: 1200,
        padding: EdgeInsets.fromLTRB(14, 6, 14, _bottomPadding(context)),
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF10251D)
                  : const Color(0xFFEDF6F0),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isDark
                    ? const Color(0xFF1E3F31)
                    : const Color(0xFFD0E6D9),
              ),
            ),
            child: Row(
              children: [
                for (var g = 1; g <= 6; g++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: InkWell(
                        key: ValueKey('grade-$g'),
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => changeGrade(g),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          decoration: BoxDecoration(
                            gradient: grade == g
                                ? const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      Color(0xFF1B4332),
                                      Color(0xFF2D6A4F),
                                    ],
                                  )
                                : null,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: grade == g
                                ? [
                                    BoxShadow(
                                      color: const Color(0xFF1B4332)
                                          .withValues(alpha: 0.25),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '$g°',
                                style: TextStyle(
                                  fontWeight: grade == g
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  fontSize: 15,
                                  color: grade == g
                                      ? Colors.white
                                      : isDark
                                      ? const Color(0xFFD8F3DC)
                                      : const Color(0xFF1B4332),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Icon(
                                (g == 1 || g == 4 || g == 6)
                                    ? Icons.verified_rounded
                                    : Icons.schedule_rounded,
                                size: 12,
                                color: grade == g
                                    ? const Color(0xFFFCD34D)
                                    : (g == 1 || g == 4 || g == 6)
                                    ? (isDark
                                          ? const Color(0xFF74C69D)
                                          : const Color(0xFF16A34A))
                                    : Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant
                                          .withValues(alpha: 0.6),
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
          const SizedBox(height: 8),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                const _AguayoRibbon(),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isDark
                          ? const [Color(0xFF143528), Color(0xFF1B4937)]
                          : const [Color(0xFFF3FAF5), Color(0xFFE6F4EA)],
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              text(
                                'Ruta de $grade.º grado',
                                '$grade.º ñiqipa ñannin',
                              ),
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: isDark
                                    ? Colors.white
                                    : const Color(0xFF1B4332),
                              ),
                            ),
                            const SizedBox(height: 2),
                            if (!catalog.inPreparation) ...[
                              Text(
                                text(
                                  '$totalCompleted de $totalCount clases completadas',
                                  '$totalCompleted / $totalCount yachaykuna tukusqa',
                                ),
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? const Color(0xFFB7E4C7)
                                      : const Color(0xFF2D6A4F),
                                ),
                              ),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: LinearProgressIndicator(
                                  minHeight: 7,
                                  value: totalCount == 0
                                      ? 0
                                      : totalCompleted / totalCount,
                                  color: const Color(0xFFF59E0B),
                                  backgroundColor: isDark
                                      ? Colors.white.withValues(alpha: 0.14)
                                      : const Color(0xFFD0E6D9),
                                ),
                              ),
                            ] else
                              Text(
                                text(
                                  'Pronto con nuevas clases',
                                  'Pisi pachallapi musuq',
                                ),
                                style: TextStyle(
                                  fontSize: 13,
                                  color: isDark
                                      ? const Color(0xFFFCD34D)
                                      : const Color(0xFF9A3412),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      const KawsayLlamaMascot(
                        size: 46,
                        framing: MascotFraming.bust,
                        mood: KawsayMood.talking,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          if (catalog.inPreparation)
            _LessonSectionCard(
              accent: const Color(0xFFD97706),
              title: text('En preparación', 'Wakichispa kachkan'),
              child: Row(
                children: [
                  const KawsayLlamaMascot(
                    size: 64,
                    framing: MascotFraming.bust,
                    mood: KawsayMood.thinking,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      text(
                        'Muy pronto tendrás clases nuevas en este grado.',
                        'Pisi pachallapi kay ñiqipi musuq yachaykuna kanqa.',
                      ),
                    ),
                  ),
                ],
              ),
            )
          else ...[
            if (quickResume != null) ...[
              Builder(
                builder: (context) {
                  final (slot, lesson, saved) = quickResume!;
                  return Card(
                    color: isDark
                        ? const Color(0xFF3B2809)
                        : const Color(0xFFFFFBEB),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: const BorderSide(
                        color: Color(0xFFF59E0B),
                        width: 1.5,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      key: const ValueKey('quick-resume-lesson'),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => _CompetenciesPage(
                            catalog: catalog,
                            course: slot.competency.course,
                            text: text,
                            progress: progress,
                            lessonProgress: lessonProgress,
                            onAttempt: onAttempt,
                            onLessonProgress: onLessonProgress,
                            onClearLessonProgress: onClearLessonProgress,
                            onSpeak: onSpeak,
                            onStopSpeech: onStopSpeech,
                            studentName: studentName,
                            initialSlot: slot,
                          ),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            const KawsayLlamaMascot(
                              size: 56,
                              framing: MascotFraming.bust,
                              mood: KawsayMood.talking,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    text(
                                      'Retomar clase en curso',
                                      'Chawpi yachayta qatiy',
                                    ),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${courseTitle(slot.competency.course, text)} · ${lesson.title}',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    text(
                                      'Pregunta ${saved[0] + 1} de ${lesson.questions.length}',
                                      'Tapukuy ${saved[0] + 1} / ${lesson.questions.length}',
                                    ),
                                    style: const TextStyle(
                                      color: Color(0xFFD97706),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.arrow_forward_rounded),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
            ],
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                text(
                  'Elige un curso. Puedes abrir cualquier clase disponible.',
                  'Huk yachayta akllay. Mayqin wakichisqa yachaytapas kichayta atinki.',
                ),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 13,
                  color: isDark ? Colors.white70 : const Color(0xFF475569),
                ),
              ),
            ),
            for (var row = 0; row < catalog.courses.length; row += 2)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var col = 0; col < 2; col++)
                        if (row + col < catalog.courses.length) ...[
                          if (col == 1) const SizedBox(width: 12),
                          Expanded(
                            child: Builder(
                              builder: (context) {
                                final courseIndex = row + col;
                                final course = catalog.courses[courseIndex];
                                final courseSlots = catalog.lessons
                                    .where(
                                      (s) =>
                                          s.competency.course.kind ==
                                          course.kind,
                                    )
                                    .toList();
                                final doneCount = courseSlots
                                    .where(
                                      (s) => progress.completed.contains(s.id),
                                    )
                                    .length;
                                final inProgressCount = courseSlots.where((s) {
                                  final p = lessonProgress[s.id];
                                  return p != null &&
                                      p.length >= 2 &&
                                      p[0] > 0 &&
                                      p[0] < 10;
                                }).length;
                                final accent = _courseAccent(course.kind);
                                return TweenAnimationBuilder<double>(
                                  tween: Tween(begin: 0, end: 1),
                                  duration: Duration(
                                    milliseconds: 220 + courseIndex * 45,
                                  ),
                                  curve: Curves.easeOutCubic,
                                  builder: (context, value, child) => Opacity(
                                    opacity: value,
                                    child: Transform.translate(
                                      offset: Offset(0, (1 - value) * 14),
                                      child: child,
                                    ),
                                  ),
                                  child: Card(
                                    clipBehavior: Clip.antiAlias,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(22),
                                      side: BorderSide(
                                        color: accent.withValues(
                                          alpha: isDark ? 0.42 : 0.28,
                                        ),
                                        width: 1.4,
                                      ),
                                    ),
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
                                            onClearLessonProgress:
                                                onClearLessonProgress,
                                            onSpeak: onSpeak,
                                            onStopSpeech: onStopSpeech,
                                            studentName: studentName,
                                          ),
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          Container(
                                            height: 5,
                                            color: accent.withValues(
                                              alpha: 0.85,
                                            ),
                                          ),
                                          Expanded(
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.fromLTRB(
                                                    8,
                                                    8,
                                                    8,
                                                    8,
                                                  ),
                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Column(
                                                    children: [
                                                      CourseIllustration(
                                                        kind: course.kind,
                                                        size: 68,
                                                      ),
                                                      const SizedBox(
                                                        height: 6,
                                                      ),
                                                      Text(
                                                        courseTitle(
                                                          course,
                                                          text,
                                                        ),
                                                        textAlign:
                                                            TextAlign.center,
                                                        maxLines: 2,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: const TextStyle(
                                                          fontSize: 15,
                                                          height: 1.15,
                                                          fontWeight:
                                                              FontWeight.w800,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 2),
                                                      Text(
                                                        text(
                                                          '${course.competencyKeys.length} competencias',
                                                          '${course.competencyKeys.length} yachay atiykuna',
                                                        ),
                                                        textAlign:
                                                            TextAlign.center,
                                                        style: Theme.of(
                                                          context,
                                                        ).textTheme.bodySmall,
                                                      ),
                                                    ],
                                                  ),
                                                  Column(
                                                    children: [
                                                      const SizedBox(
                                                        height: 6,
                                                      ),
                                                      ClipRRect(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(6),
                                                        child:
                                                            LinearProgressIndicator(
                                                              minHeight: 7,
                                                              color: accent,
                                                              backgroundColor:
                                                                  accent.withValues(
                                                                    alpha: 0.16,
                                                                  ),
                                                              value:
                                                                  courseSlots
                                                                      .isEmpty
                                                                  ? 0
                                                                  : doneCount /
                                                                        courseSlots
                                                                            .length,
                                                            ),
                                                      ),
                                                      const SizedBox(height: 5),
                                                      Text(
                                                        '$doneCount/${courseSlots.length} ✓',
                                                        style: Theme.of(context)
                                                            .textTheme
                                                            .labelMedium
                                                            ?.copyWith(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w800,
                                                              color: accent,
                                                            ),
                                                      ),
                                                      if (inProgressCount >
                                                          0) ...[
                                                        const SizedBox(
                                                          height: 4,
                                                        ),
                                                        Container(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                                horizontal: 8,
                                                                vertical: 2,
                                                              ),
                                                          decoration:
                                                              BoxDecoration(
                                                                color:
                                                                    const Color(
                                                                      0xFFF59E0B,
                                                                    ).withValues(
                                                                      alpha:
                                                                          0.22,
                                                                    ),
                                                                borderRadius:
                                                                    BorderRadius.circular(
                                                                      10,
                                                                    ),
                                                              ),
                                                          child: Text(
                                                            text(
                                                              '$inProgressCount a medias',
                                                              '$inProgressCount chawpipi',
                                                            ),
                                                            style: const TextStyle(
                                                              fontSize: 11,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
                                                              color: Color(
                                                                0xFFD97706,
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ] else ...[
                          const SizedBox(width: 12),
                          const Expanded(child: SizedBox()),
                        ],
                    ],
                  ),
                ),
              ),
          ],
        ],
      ),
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
    this.onSpeak,
    this.onStopSpeech,
    this.initialSlot,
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
  final Future<void> Function(String text)? onSpeak;
  final Future<void> Function()? onStopSpeech;
  final LessonSlot? initialSlot;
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
    onSpeak: widget.onSpeak,
    onStopSpeech: widget.onStopSpeech,
    studentName: studentName,
    initialSlot: widget.initialSlot,
  );
}

class CourseIllustration extends StatelessWidget {
  const CourseIllustration({super.key, required this.kind, this.size = 90});
  final CourseKind kind;
  final double size;

  @override
  Widget build(BuildContext context) {
    final accent = _courseAccent(kind);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.27),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.24),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.27),
        child: CustomPaint(painter: _CourseArtPainter(kind)),
      ),
    );
  }
}

class _CourseArtPainter extends CustomPainter {
  const _CourseArtPainter(this.kind);
  final CourseKind kind;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final (top, bottom) = switch (kind) {
      CourseKind.social => (const Color(0xFFFFF7ED), const Color(0xFFFED7AA)),
      CourseKind.communication => (
        const Color(0xFFF5F3FF),
        const Color(0xFFDDD6FE),
      ),
      CourseKind.english => (const Color(0xFFE0F2FE), const Color(0xFFBAE6FD)),
      CourseKind.spanishSecond => (
        const Color(0xFFCCFBF1),
        const Color(0xFF99F6E4),
      ),
      CourseKind.science => (const Color(0xFFECFDF5), const Color(0xFFA7F3D0)),
      CourseKind.religion => (const Color(0xFFFDF2F8), const Color(0xFFFBCFE8)),
      CourseKind.math => (const Color(0xFFEFF6FF), const Color(0xFFBFDBFE)),
    };
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [top, bottom],
        ).createShader(Offset.zero & size),
    );

    // Subtle soft ambient highlight at top left
    canvas.drawCircle(
      Offset(w * 0.16, h * 0.14),
      w * 0.34,
      Paint()..color = Colors.white.withValues(alpha: 0.38),
    );

    switch (kind) {
      case CourseKind.math:
        final tiles = [
          (
            '+',
            const Color(0xFFF97316),
            const Color(0xFFC2410C),
            Rect.fromLTWH(w * 0.13, h * 0.13, w * 0.34, h * 0.34),
          ),
          (
            '−',
            const Color(0xFF2563EB),
            const Color(0xFF1D4ED8),
            Rect.fromLTWH(w * 0.53, h * 0.13, w * 0.34, h * 0.34),
          ),
          (
            '×',
            const Color(0xFF9333EA),
            const Color(0xFF7E22CE),
            Rect.fromLTWH(w * 0.13, h * 0.53, w * 0.34, h * 0.34),
          ),
          (
            '÷',
            const Color(0xFF16A34A),
            const Color(0xFF15803D),
            Rect.fromLTWH(w * 0.53, h * 0.53, w * 0.34, h * 0.34),
          ),
        ];
        for (final (symbol, fill, bevel, rect) in tiles) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              rect.translate(0, 3),
              const Radius.circular(9),
            ),
            Paint()..color = bevel,
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, const Radius.circular(9)),
            Paint()..color = fill,
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(
                rect.left + 3,
                rect.top + 2.5,
                rect.width - 6,
                rect.height * 0.22,
              ),
              const Radius.circular(4),
            ),
            Paint()..color = Colors.white.withValues(alpha: 0.28),
          );
          final tp = TextPainter(
            text: TextSpan(
              text: symbol,
              style: TextStyle(
                color: Colors.white,
                fontSize: w * 0.24,
                fontWeight: FontWeight.w900,
                height: 1,
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout();
          tp.paint(
            canvas,
            Offset(
              rect.center.dx - tp.width / 2,
              rect.center.dy - tp.height / 2,
            ),
          );
        }

      case CourseKind.social:
        // Radiant Inti sun
        final sunC = Offset(w * 0.74, h * 0.24);
        canvas.drawCircle(
          sunC,
          14,
          Paint()..color = const Color(0xFFFCD34D).withValues(alpha: 0.45),
        );
        canvas.drawCircle(sunC, 9.5, Paint()..color = const Color(0xFFF59E0B));
        for (var i = 0; i < 8; i++) {
          final a = i * math.pi / 4;
          canvas.drawLine(
            Offset(sunC.dx + 11 * math.cos(a), sunC.dy + 11 * math.sin(a)),
            Offset(sunC.dx + 14.5 * math.cos(a), sunC.dy + 14.5 * math.sin(a)),
            Paint()
              ..color = const Color(0xFFF59E0B)
              ..strokeWidth = 1.8
              ..strokeCap = StrokeCap.round,
          );
        }
        // Back mountain
        final backPeak = Path()
          ..moveTo(w * 0.26, h * 0.78)
          ..lineTo(w * 0.58, h * 0.28)
          ..lineTo(w * 0.92, h * 0.78)
          ..close();
        canvas.drawPath(backPeak, Paint()..color = const Color(0xFF1B5E42));
        final backSnow = Path()
          ..moveTo(w * 0.58, h * 0.28)
          ..lineTo(w * 0.49, h * 0.43)
          ..lineTo(w * 0.67, h * 0.43)
          ..close();
        canvas.drawPath(backSnow, Paint()..color = Colors.white);
        // Front mountain + shadow flank
        final frontPeak = Path()
          ..moveTo(w * 0.04, h * 0.80)
          ..lineTo(w * 0.36, h * 0.24)
          ..lineTo(w * 0.68, h * 0.80)
          ..close();
        canvas.drawPath(frontPeak, Paint()..color = const Color(0xFF2D7A58));
        final frontSnow = Path()
          ..moveTo(w * 0.36, h * 0.24)
          ..lineTo(w * 0.27, h * 0.40)
          ..lineTo(w * 0.36, h * 0.37)
          ..lineTo(w * 0.45, h * 0.40)
          ..close();
        canvas.drawPath(frontSnow, Paint()..color = Colors.white);
        // Andean terraces & Peruvian flag
        for (var i = 0; i < 2; i++) {
          final ty = h * (0.68 + i * 0.11);
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(w * 0.08, ty, w * 0.84, 10),
              const Radius.circular(5),
            ),
            Paint()
              ..color = i == 0
                  ? const Color(0xFFEA580C)
                  : const Color(0xFFC2410C),
          );
        }
        // Small Peruvian banner at right terrace
        canvas.drawLine(
          Offset(w * 0.74, h * 0.49),
          Offset(w * 0.74, h * 0.69),
          Paint()
            ..color = const Color(0xFF78350F)
            ..strokeWidth = 2,
        );
        canvas.drawRect(
          Rect.fromLTWH(w * 0.75, h * 0.49, 5, 11),
          Paint()..color = const Color(0xFFDC2626),
        );
        canvas.drawRect(
          Rect.fromLTWH(w * 0.80, h * 0.49, 5, 11),
          Paint()..color = Colors.white,
        );
        canvas.drawRect(
          Rect.fromLTWH(w * 0.85, h * 0.49, 5, 11),
          Paint()..color = const Color(0xFFDC2626),
        );

      case CourseKind.communication:
        // Book cover shadow & purple binding
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.10, h * 0.26, w * 0.78, h * 0.56),
            const Radius.circular(10),
          ),
          Paint()..color = const Color(0xFF5B21B6),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.13, h * 0.24, w * 0.36, h * 0.52),
            const Radius.circular(6),
          ),
          Paint()..color = Colors.white,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.50, h * 0.24, w * 0.35, h * 0.52),
            const Radius.circular(6),
          ),
          Paint()..color = const Color(0xFFF5F3FF),
        );
        canvas.drawLine(
          Offset(w * 0.495, h * 0.23),
          Offset(w * 0.495, h * 0.78),
          Paint()
            ..color = const Color(0xFF6D28D9)
            ..strokeWidth = 3,
        );
        final textLine = Paint()
          ..color = const Color(0xFFA78BFA)
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round;
        for (final dy in const [0.35, 0.46, 0.57, 0.67]) {
          canvas.drawLine(
            Offset(w * 0.20, h * dy),
            Offset(w * 0.41, h * dy),
            textLine,
          );
          if (dy < 0.65) {
            canvas.drawLine(
              Offset(w * 0.56, h * dy),
              Offset(w * 0.77, h * dy),
              textLine,
            );
          }
        }
        // Bookmark ribbon
        final ribbon = Path()
          ..moveTo(w * 0.64, h * 0.24)
          ..lineTo(w * 0.72, h * 0.24)
          ..lineTo(w * 0.72, h * 0.46)
          ..lineTo(w * 0.68, h * 0.41)
          ..lineTo(w * 0.64, h * 0.46)
          ..close();
        canvas.drawPath(ribbon, Paint()..color = const Color(0xFFEF4444));
        // Tilted golden pencil in foreground
        canvas.save();
        canvas.translate(w * 0.72, h * 0.62);
        canvas.rotate(-0.62);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-18, -5, 32, 10),
            const Radius.circular(3),
          ),
          Paint()..color = const Color(0xFFF59E0B),
        );
        canvas.drawPath(
          Path()
            ..moveTo(-18, -5)
            ..lineTo(-27, 0)
            ..lineTo(-18, 5)
            ..close(),
          Paint()..color = const Color(0xFFFDE68A),
        );
        canvas.drawCircle(
          const Offset(-25.5, 0),
          2.2,
          Paint()..color = const Color(0xFF4C1D95),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(10, -5, 7, 10),
            const Radius.circular(3),
          ),
          Paint()..color = const Color(0xFFFB7185),
        );
        canvas.restore();

      case CourseKind.science:
        // Soft water/soil base ellipse
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(w * 0.50, h * 0.80),
            width: w * 0.72,
            height: 15,
          ),
          Paint()..color = const Color(0xFF10B981).withValues(alpha: 0.24),
        );
        // Laboratory flask on right
        final flask = Path()
          ..moveTo(w * 0.56, h * 0.25)
          ..lineTo(w * 0.68, h * 0.25)
          ..lineTo(w * 0.68, h * 0.42)
          ..lineTo(w * 0.82, h * 0.72)
          ..quadraticBezierTo(w * 0.84, h * 0.79, w * 0.76, h * 0.79)
          ..lineTo(w * 0.48, h * 0.79)
          ..quadraticBezierTo(w * 0.40, h * 0.79, w * 0.42, h * 0.72)
          ..lineTo(w * 0.56, h * 0.42)
          ..close();
        canvas.drawPath(flask, Paint()..color = Colors.white.withValues(alpha: 0.92));
        final liquid = Path()
          ..moveTo(w * 0.48, h * 0.60)
          ..lineTo(w * 0.76, h * 0.60)
          ..lineTo(w * 0.81, h * 0.73)
          ..quadraticBezierTo(w * 0.82, h * 0.78, w * 0.75, h * 0.78)
          ..lineTo(w * 0.49, h * 0.78)
          ..quadraticBezierTo(w * 0.42, h * 0.78, w * 0.43, h * 0.73)
          ..close();
        canvas.drawPath(liquid, Paint()..color = const Color(0xFF0EA5E9));
        canvas.drawPath(
          flask,
          Paint()
            ..color = const Color(0xFF0369A1)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.53, h * 0.22, w * 0.18, 5),
            const Radius.circular(3),
          ),
          Paint()..color = const Color(0xFF0369A1),
        );
        canvas.drawCircle(Offset(w * 0.60, h * 0.69), 3, Paint()..color = Colors.white70);
        canvas.drawCircle(Offset(w * 0.67, h * 0.53), 2.5, Paint()..color = const Color(0xFF38BDF8));
        canvas.drawCircle(Offset(w * 0.62, h * 0.34), 2.2, Paint()..color = const Color(0xFF38BDF8));
        // Living sprout on left
        final stem = Path()
          ..moveTo(w * 0.32, h * 0.78)
          ..quadraticBezierTo(w * 0.28, h * 0.54, w * 0.34, h * 0.36);
        canvas.drawPath(
          stem,
          Paint()
            ..color = const Color(0xFF15803D)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.5
            ..strokeCap = StrokeCap.round,
        );
        canvas.save();
        canvas.translate(w * 0.23, h * 0.48);
        canvas.rotate(-0.45);
        canvas.drawOval(
          const Rect.fromLTWH(-11, -6, 20, 12),
          Paint()..color = const Color(0xFF22C55E),
        );
        canvas.restore();
        canvas.save();
        canvas.translate(w * 0.42, h * 0.39);
        canvas.rotate(0.45);
        canvas.drawOval(
          const Rect.fromLTWH(-9, -6, 20, 12),
          Paint()..color = const Color(0xFF16A34A),
        );
        canvas.restore();
        // Water drop glint
        final drop = Path()
          ..moveTo(w * 0.22, h * 0.20)
          ..quadraticBezierTo(w * 0.29, h * 0.29, w * 0.22, h * 0.32)
          ..quadraticBezierTo(w * 0.15, h * 0.29, w * 0.22, h * 0.20)
          ..close();
        canvas.drawPath(drop, Paint()..color = const Color(0xFF0284C7));

      case CourseKind.english:
      case CourseKind.spanishSecond:
        final isEng = kind == CourseKind.english;
        // Faint globe backdrop
        final globeC = Offset(w * 0.50, h * 0.48);
        canvas.drawCircle(
          globeC,
          w * 0.32,
          Paint()
            ..color = (isEng
                    ? const Color(0xFF38BDF8)
                    : const Color(0xFF14B8A6))
                .withValues(alpha: 0.20),
        );
        canvas.drawCircle(
          globeC,
          w * 0.32,
          Paint()
            ..color = (isEng
                    ? const Color(0xFF0284C7)
                    : const Color(0xFF0F766E))
                .withValues(alpha: 0.35)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
        canvas.drawOval(
          Rect.fromCenter(center: globeC, width: w * 0.30, height: w * 0.64),
          Paint()
            ..color = (isEng
                    ? const Color(0xFF0284C7)
                    : const Color(0xFF0F766E))
                .withValues(alpha: 0.25)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4,
        );
        // Back bubble with tail
        final c1 = isEng ? const Color(0xFF2563EB) : const Color(0xFF0D9488);
        final c2 = isEng ? const Color(0xFFF59E0B) : const Color(0xFFDC2626);
        final b1 = RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.12, h * 0.19, w * 0.52, h * 0.34),
          const Radius.circular(11),
        );
        canvas.drawRRect(b1, Paint()..color = c1);
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.20, h * 0.51)
            ..lineTo(w * 0.14, h * 0.60)
            ..lineTo(w * 0.30, h * 0.51)
            ..close(),
          Paint()..color = c1,
        );
        // Front bubble with tail + drop shadow
        final b2Rect = Rect.fromLTWH(w * 0.36, h * 0.45, w * 0.52, h * 0.34);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            b2Rect.translate(0, 2),
            const Radius.circular(11),
          ),
          Paint()..color = Colors.black.withValues(alpha: 0.14),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(b2Rect, const Radius.circular(11)),
          Paint()..color = c2,
        );
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.72, h * 0.77)
            ..lineTo(w * 0.80, h * 0.86)
            ..lineTo(w * 0.64, h * 0.77)
            ..close(),
          Paint()..color = c2,
        );
        final greetingTp = TextPainter(
          text: TextSpan(
            text: isEng ? 'Hi!' : '¡Hola!',
            style: TextStyle(
              color: Colors.white,
              fontSize: isEng ? w * 0.16 : w * 0.13,
              fontWeight: FontWeight.w900,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        greetingTp.paint(
          canvas,
          Offset(
            w * 0.38 - greetingTp.width / 2,
            h * 0.36 - greetingTp.height / 2,
          ),
        );
        for (final dx in const [0.51, 0.62, 0.73]) {
          canvas.drawCircle(
            Offset(w * dx, h * 0.62),
            3.2,
            Paint()..color = Colors.white,
          );
        }

      case CourseKind.religion:
        // Warm sunrise halo
        final haloC = Offset(w * 0.50, h * 0.36);
        canvas.drawCircle(
          haloC,
          24,
          Paint()..color = const Color(0xFFFDE68A).withValues(alpha: 0.6),
        );
        canvas.drawCircle(haloC, 15, Paint()..color = const Color(0xFFFBBF24));
        for (var i = 0; i < 7; i++) {
          final a = math.pi + (i + 1) * math.pi / 8;
          canvas.drawLine(
            Offset(haloC.dx + 18 * math.cos(a), haloC.dy + 18 * math.sin(a)),
            Offset(haloC.dx + 24 * math.cos(a), haloC.dy + 24 * math.sin(a)),
            Paint()
              ..color = const Color(0xFFF59E0B)
              ..strokeWidth = 2
              ..strokeCap = StrokeCap.round,
          );
        }
        // Gentle olive / kantuta leaves beneath heart
        for (final sign in const [-1.0, 1.0]) {
          canvas.save();
          canvas.translate(w * 0.50 + sign * 15, h * 0.72);
          canvas.rotate(sign * 0.45);
          canvas.drawOval(
            const Rect.fromLTWH(-12, -5, 24, 10),
            Paint()..color = const Color(0xFF16A34A),
          );
          canvas.restore();
        }
        // Layered rose-magenta heart
        final heart = Path()
          ..moveTo(w * 0.50, h * 0.76)
          ..cubicTo(w * 0.16, h * 0.56, w * 0.22, h * 0.28, w * 0.50, h * 0.40)
          ..cubicTo(w * 0.78, h * 0.28, w * 0.84, h * 0.56, w * 0.50, h * 0.76)
          ..close();
        canvas.drawPath(
          heart.shift(const Offset(0, 2)),
          Paint()..color = const Color(0xFF9D174D).withValues(alpha: 0.35),
        );
        canvas.drawPath(heart, Paint()..color = const Color(0xFFDB2777));
        canvas.drawCircle(
          Offset(w * 0.39, h * 0.44),
          4,
          Paint()..color = Colors.white.withValues(alpha: 0.38),
        );
    }
  }

  @override
  bool shouldRepaint(covariant _CourseArtPainter old) => old.kind != kind;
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
    this.onSpeak,
    this.onStopSpeech,
    this.initialSlot,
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
  final Future<void> Function(String text)? onSpeak;
  final Future<void> Function()? onStopSpeech;
  final LessonSlot? initialSlot;
  @override
  State<CourseTrailPage> createState() => _CourseTrailPageState();
}

class _CourseTrailPageState extends State<CourseTrailPage>
    with SingleTickerProviderStateMixin {
  late LearningProgress progress = widget.initialProgress;
  late final Map<String, List<int>> lessonProgress = {
    for (final entry in widget.initialLessonProgress.entries)
      entry.key: List<int>.from(entry.value),
  };
  final controller = ScrollController();
  final anchors = <String, GlobalKey>{};
  String? celebrated;
  AnimationController? _trailMotion;

  bool get _shouldAnimateTrail =>
      !WidgetsBinding.instance.runtimeType.toString().contains('AutomatedTest');

  @override
  void initState() {
    super.initState();
    if (_shouldAnimateTrail) {
      _trailMotion = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 2800),
      )..repeat();
    }
    final initial = widget.initialSlot;
    if (initial != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) openLesson(initial);
      });
    }
  }

  Widget _buildTrailNode(
    BuildContext context,
    LessonSlot slot,
    String keyName,
    LearningText t,
    Color courseAccent,
    String? focusSlotId,
  ) {
    final lesson = learningLesson(slot, t);
    final done = progress.completed.contains(slot.id);
    final last = progress.latest[slot.id];
    final inProgress = lessonProgress[slot.id];
    final hasResume =
        inProgress != null &&
        inProgress.length >= 2 &&
        inProgress[0] > 0 &&
        inProgress[0] < (lesson?.questions.length ?? 10);
    final isFocus = slot.id == focusSlotId;
    final motion = _trailMotion?.value ?? 0.0;
    final pulse = isFocus
        ? 1.0 + 0.11 * (0.5 + 0.5 * math.sin(motion * 2 * math.pi))
        : 1.0;
    final nodeFill = done
        ? const Color(0xFF16864B)
        : hasResume
        ? const Color(0xFFD97706)
        : lesson != null
        ? courseAccent
        : const Color(0xFF64748B);
    final nodeBase = done
        ? const Color(0xFF0E5A31)
        : hasResume
        ? const Color(0xFF92400E)
        : lesson != null
        ? (Color.lerp(courseAccent, Colors.black, 0.34) ??
              const Color(0xFF1E3A8A))
        : const Color(0xFF334155);
    anchors.putIfAbsent(slot.id, () => GlobalKey());
    return Column(
      key: anchors[slot.id],
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isFocus)
          Transform.translate(
            offset: Offset(0, -2.5 * math.sin(motion * 2 * math.pi)),
            child: Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFF59E0B), width: 1.3),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.14),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const KawsayLlamaMascot(
                    size: 24,
                    framing: MascotFraming.bust,
                    mood: KawsayMood.talking,
                    animate: false,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    hasResume
                        ? t('¡Sigue!', '¡Qatiy!')
                        : t('¡Empieza!', '¡Qallariy!'),
                    style: const TextStyle(
                      color: Color(0xFF92400E),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        AnimatedScale(
          scale: celebrated == slot.id ? 1.12 : 1,
          duration: const Duration(milliseconds: 450),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              if (isFocus)
                Transform.scale(
                  scale: pulse,
                  child: Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFFF59E0B).withValues(alpha: 0.65),
                        width: 3,
                      ),
                      color: const Color(0xFFF59E0B).withValues(alpha: 0.16),
                    ),
                  ),
                ),
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: nodeBase, offset: const Offset(0, 5)),
                  ],
                ),
                child: Material(
                  color: nodeFill,
                  shape: CircleBorder(
                    side: BorderSide(
                      color: hasResume && !done
                          ? const Color(0xFFFDE68A)
                          : Colors.white,
                      width: 4.5,
                    ),
                  ),
                  child: InkWell(
                    key: ValueKey('lesson-${slot.number}-$keyName'),
                    customBorder: const CircleBorder(),
                    onTap: lesson == null ? null : () => openLesson(slot),
                    child: SizedBox(
                      width: 76,
                      height: 76,
                      child: Icon(
                        done
                            ? Icons.check_circle
                            : lesson == null
                            ? Icons.schedule
                            : Icons.play_arrow,
                        color: Colors.white,
                        size: 36,
                      ),
                    ),
                  ),
                ),
              ),
              if (last != null)
                Positioned(
                  top: -4,
                  right: -4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: last.level == 'AD'
                          ? const Color(0xFFF59E0B)
                          : last.level == 'C'
                          ? const Color(0xFFDC2626)
                          : const Color(0xFF1B4332),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                    child: Text(
                      last.level,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 11),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: done
                  ? const Color(0xFF16864B)
                  : hasResume
                  ? const Color(0xFFF59E0B)
                  : const Color(0xFF225A45).withValues(alpha: 0.35),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.14),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            '${slot.number}. ${lesson?.title ?? t('En preparación', 'Wakichispa kachkan')}',
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15.5),
          ),
        ),
        if (hasResume)
          Container(
            margin: const EdgeInsets.only(top: 4),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFFD97706),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              t(
                'A medias: pregunta ${inProgress[0] + 1}/10',
                'Chawpipi: ${inProgress[0] + 1}/10 tapukuy',
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        if (last != null)
          Container(
            margin: const EdgeInsets.only(top: 4),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFF1B4332),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              t(
                'Último intento: ${last.correct}/10 · ${last.level}',
                'Qhipa kutichiy: ${last.correct}/10 · ${last.level}',
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
    );
  }

  @override
  void dispose() {
    _trailMotion?.dispose();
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
          onSpeak: widget.onSpeak,
          onStopSpeech: widget.onStopSpeech,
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
    final courseAccent = _courseAccent(widget.course.kind);
    String? focusSlotId;
    for (final slot in slots) {
      final saved = lessonProgress[slot.id];
      if (saved != null && saved.length >= 2 && saved[0] > 0 && saved[0] < 10) {
        focusSlotId = slot.id;
        break;
      }
    }
    focusSlotId ??= slots
        .where(
          (s) =>
              learningLesson(s, t) != null && !progress.completed.contains(s.id),
        )
        .firstOrNull
        ?.id;

    return Scaffold(
      appBar: AppBar(title: Text(courseTitle(widget.course, t))),
      body: Scrollbar(
        controller: controller,
        child: SingleChildScrollView(
          controller: controller,
          padding: EdgeInsets.only(bottom: _bottomPadding(context)),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                    side: BorderSide(
                      color: courseAccent.withValues(alpha: 0.35),
                      width: 1.3,
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(height: 5, color: courseAccent),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CourseIllustration(
                                  kind: widget.course.kind,
                                  size: 86,
                                ),
                                const SizedBox(width: 14),
                                KawsayLlamaMascot(
                                  size: 80,
                                  framing: MascotFraming.bust,
                                  mood: completed > 0 &&
                                          completed == slots.length
                                      ? KawsayMood.celebrating
                                      : KawsayMood.talking,
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            _heading(
                              t('Tu camino de aprendizaje', 'Yachay ñanniyki'),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              t(
                                '$completed de ${slots.length} clases completadas',
                                '$completed / ${slots.length} yachaykuna tukusqa',
                              ),
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: courseAccent,
                              ),
                            ),
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                minHeight: 8,
                                color: courseAccent,
                                backgroundColor:
                                    courseAccent.withValues(alpha: 0.16),
                                value: slots.isEmpty
                                    ? 0
                                    : completed / slots.length,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              t(
                                'Puedes abrir cualquier clase disponible.',
                                'Mayqin wakichisqa yachaytapas kichayta atinki.',
                              ),
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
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
                      _AguayoRibbon(),
                      Container(
                        key: ValueKey('competency-$key'),
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: Theme.of(context).brightness == Brightness.dark
                                ? const [Color(0xFF143D2E), Color(0xFF1D4E3B)]
                                : const [Color(0xFF1B4D3A), Color(0xFF225A45)],
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF59E0B)
                                        .withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: const Color(0xFFFBBF24)
                                          .withValues(alpha: 0.6),
                                    ),
                                  ),
                                  child: Text(
                                    t(
                                      'Tramo ${section + 1}',
                                      '${section + 1} kaq t’aqa',
                                    ),
                                    style: const TextStyle(
                                      color: Colors.amber,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '$count / ${group.length} ✓',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              competencyTitle(group.first.competency, t),
                              style: const TextStyle(
                                fontSize: 21,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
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
                              268.0 + (scale > 1 ? (scale - 1) * 165 : 0);
                          final sectionRatio = group.isEmpty
                              ? 0.0
                              : count / group.length;
                          final isDarkTrail =
                              Theme.of(context).brightness == Brightness.dark;
                          Widget buildPaintedTrail(double phase) => CustomPaint(
                            painter: _TrailPainter(
                              group.length,
                              step,
                              isDarkTrail,
                              widget.course.kind,
                              section,
                              progressRatio: sectionRatio,
                              phase: phase,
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
                                          width: box.maxWidth * .62,
                                          child: _buildTrailNode(
                                            context,
                                            group[i],
                                            key,
                                            t,
                                            courseAccent,
                                            focusSlotId,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                          return _trailMotion == null
                              ? buildPaintedTrail(0)
                              : AnimatedBuilder(
                                  animation: _trailMotion!,
                                  builder: (context, _) =>
                                      buildPaintedTrail(_trailMotion!.value),
                                );
                        },
                      ),
                      if (section + 1 < widget.course.competencyKeys.length)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFF1B4332), Color(0xFF2D6A4F)],
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.hiking_rounded,
                                color: Color(0xFFFCD34D),
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  t(
                                    '↓ El camino continúa en la siguiente competencia',
                                    '↓ Qatiq yachay atiyman ñan qatipan',
                                  ),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  );
                },
              ),
          ],
        ),
      ),
    ),
    );
  }
}

class _AguayoRibbon extends StatelessWidget {
  const _AguayoRibbon();

  @override
  Widget build(BuildContext context) {
    const colors = [
      Color(0xFFDC2626),
      Color(0xFFF59E0B),
      Color(0xFF10B981),
      Color(0xFF2563EB),
      Color(0xFF7C3AED),
      Color(0xFFDC2626),
    ];
    return SizedBox(
      height: 5,
      child: Row(
        children: [
          for (final color in colors)
            Expanded(child: ColoredBox(color: color)),
        ],
      ),
    );
  }
}

class _TrailPainter extends CustomPainter {
  const _TrailPainter(
    this.count,
    this.step,
    this.dark,
    this.kind,
    this.section, {
    this.progressRatio = 0,
    this.phase = 0,
  });
  final int count;
  final double step;
  final bool dark;
  final CourseKind kind;
  final int section;
  final double progressRatio;
  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final topColor = switch (kind) {
      CourseKind.science =>
        dark ? const Color(0xFF123B38) : const Color(0xFFBAE6FD),
      CourseKind.math =>
        dark ? const Color(0xFF18382F) : const Color(0xFFCDEFD5),
      CourseKind.social =>
        dark ? const Color(0xFF1C3A2B) : const Color(0xFFFDE68A),
      _ => dark ? const Color(0xFF153E32) : const Color(0xFFBEECC8),
    };
    final bottomColor = dark ? const Color(0xFF103329) : const Color(0xFF8FD9A8);
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [topColor, bottomColor],
        ).createShader(Offset.zero & size),
    );

    // Subtle distant Andean mountain ridge across the upper part of the section
    _drawMountainRidge(canvas, size, dark);
    _drawDriftingClouds(canvas, size, dark);

    // Alternating Peruvian cultural & natural motifs opposite each trail node
    for (var i = 0; i < count; i++) {
      final y = i * step + step * 0.45;
      final onRight = i.isEven;
      final x = size.width * (onRight ? 0.78 : 0.22);
      final motif = (i + section) % 5;
      switch (motif) {
        case 0:
          _drawAndeanTerraces(canvas, x, y, dark);
        case 1:
          if (kind == CourseKind.math) {
            _drawChacana(canvas, x, y, dark);
          } else if (kind == CourseKind.science) {
            _drawHighlandLake(canvas, x, y, dark);
          } else {
            _drawAndeanHouse(canvas, x, y, dark);
          }
        case 2:
          _drawKantutaAndIchu(canvas, x, y, dark);
        case 3:
          if (kind == CourseKind.math) {
            _drawQuipuKnot(canvas, x, y, dark);
          } else {
            _drawCondorAndPeak(canvas, x, y, dark);
          }
        default:
          _drawIntiSunAndHills(canvas, x, y, dark);
      }
    }

    // Qhapaq Nan / Andean cobblestone road path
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
        ..color = dark ? const Color(0xFF7D6547) : const Color(0xFFB89B72)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 50,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = dark ? const Color(0xFFD6C3A5) : const Color(0xFFF3E5CE)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 36,
    );
    final metrics = path.computeMetrics().toList();
    for (final metric in metrics) {
      final completedLength =
          metric.length * progressRatio.clamp(0.0, 1.0);
      if (completedLength > 1) {
        canvas.drawPath(
          metric.extractPath(0, completedLength),
          Paint()
            ..color = const Color(0xFF16A34A).withValues(alpha: 0.42)
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = 14,
        );
      }
      final dashOffset = phase * 30.0;
      for (double distance = -30.0 + dashOffset;
          distance < metric.length;
          distance += 30) {
        final start = math.max(0.0, distance);
        final end = math.min(metric.length, distance + 12);
        if (end > start) {
          canvas.drawPath(
            metric.extractPath(start, end),
            Paint()
              ..color = Colors.white.withValues(alpha: dark ? 0.72 : 0.92)
              ..style = PaintingStyle.stroke
              ..strokeCap = StrokeCap.round
              ..strokeWidth = 3,
          );
        }
      }
    }
  }

  void _drawDriftingClouds(Canvas canvas, Size size, bool dark) {
    final shift = math.sin(phase * 2 * math.pi) * 14.0;
    final cloudPaint = Paint()
      ..color = Colors.white.withValues(alpha: dark ? 0.08 : 0.42);
    for (final cx in [size.width * 0.22 + shift, size.width * 0.74 - shift]) {
      canvas.drawCircle(Offset(cx, 32), 11, cloudPaint);
      canvas.drawCircle(Offset(cx + 12, 34), 9, cloudPaint);
      canvas.drawCircle(Offset(cx - 11, 35), 8, cloudPaint);
    }
  }

  void _drawMountainRidge(Canvas canvas, Size size, bool dark) {
    final w = size.width;
    final ridge = Path()
      ..moveTo(0, 125)
      ..lineTo(w * 0.14, 62)
      ..lineTo(w * 0.28, 102)
      ..lineTo(w * 0.50, 38)
      ..lineTo(w * 0.72, 96)
      ..lineTo(w * 0.88, 52)
      ..lineTo(w, 108)
      ..lineTo(w, 155)
      ..lineTo(0, 155)
      ..close();
    canvas.drawPath(
      ridge,
      Paint()
        ..color = (dark ? const Color(0xFF205845) : const Color(0xFF479F70))
            .withValues(alpha: 0.34),
    );
    // Snow caps
    final snowColor = Colors.white.withValues(alpha: dark ? 0.22 : 0.65);
    for (final peak in [
      [Offset(w * 0.50, 38), Offset(w * 0.43, 60), Offset(w * 0.57, 58)],
      [Offset(w * 0.88, 52), Offset(w * 0.82, 70), Offset(w * 0.93, 69)],
    ]) {
      final snow = Path()
        ..moveTo(peak[0].dx, peak[0].dy)
        ..lineTo(peak[1].dx, peak[1].dy)
        ..lineTo(peak[2].dx, peak[2].dy)
        ..close();
      canvas.drawPath(snow, Paint()..color = snowColor);
    }
  }

  void _drawAndeanTerraces(Canvas canvas, double cx, double cy, bool dark) {
    final hillColor = dark
        ? const Color(0xFF1F634B).withValues(alpha: 0.65)
        : const Color(0xFF45A86E).withValues(alpha: 0.55);
    final wallColor = dark
        ? const Color(0xFFD6C3A5).withValues(alpha: 0.30)
        : const Color(0xFFA07D56).withValues(alpha: 0.45);
    for (var tier = 0; tier < 3; tier++) {
      final topY = cy - 18 + tier * 14;
      final width = 46.0 + tier * 16;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(cx, topY), width: width, height: 12),
          const Radius.circular(6),
        ),
        Paint()..color = hillColor,
      );
      canvas.drawLine(
        Offset(cx - width * 0.44, topY + 5),
        Offset(cx + width * 0.44, topY + 5),
        Paint()
          ..color = wallColor
          ..strokeWidth = 2,
      );
    }
  }

  void _drawAndeanHouse(Canvas canvas, double cx, double cy, bool dark) {
    // Wall
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy + 8), width: 42, height: 28),
        const Radius.circular(4),
      ),
      Paint()..color = dark ? const Color(0xFFF3E7D3) : const Color(0xFFFFF8EE),
    );
    // Terracotta roof
    final roof = Path()
      ..moveTo(cx - 26, cy - 3)
      ..lineTo(cx, cy - 22)
      ..lineTo(cx + 26, cy - 3)
      ..close();
    canvas.drawPath(roof, Paint()..color = const Color(0xFFDC2626));
    // Wooden door & tiny Peruvian flag ribbon
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - 6, cy + 6, 12, 16),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFF6B3E26),
    );
    // Small roof flag
    canvas.drawLine(
      Offset(cx + 12, cy - 14),
      Offset(cx + 12, cy - 28),
      Paint()
        ..color = Colors.white70
        ..strokeWidth = 1.5,
    );
    canvas.drawRect(
      Rect.fromLTWH(cx + 13, cy - 28, 4, 8),
      Paint()..color = const Color(0xFFDC2626),
    );
    canvas.drawRect(
      Rect.fromLTWH(cx + 17, cy - 28, 4, 8),
      Paint()..color = Colors.white,
    );
    canvas.drawRect(
      Rect.fromLTWH(cx + 21, cy - 28, 4, 8),
      Paint()..color = const Color(0xFFDC2626),
    );
  }

  void _drawKantutaAndIchu(Canvas canvas, double cx, double cy, bool dark) {
    // Golden ichu grass tufts
    final ichuPaint = Paint()
      ..color = const Color(0xFFF59E0B).withValues(alpha: dark ? 0.65 : 0.85)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    for (final dx in const [-16.0, -9.0, 0.0, 9.0, 16.0]) {
      canvas.drawLine(
        Offset(cx, cy + 20),
        Offset(cx + dx, cy - 4 + dx.abs() * 0.4),
        ichuPaint,
      );
    }
    // Peruvian Kantuta bell blossoms (red & yellow)
    for (final offset in const [Offset(-10, -8), Offset(10, -12)]) {
      final bx = cx + offset.dx;
      final by = cy + offset.dy;
      canvas.drawCircle(
        Offset(bx, by),
        5,
        Paint()..color = const Color(0xFFDC2626),
      );
      canvas.drawCircle(
        Offset(bx, by + 4),
        3.5,
        Paint()..color = const Color(0xFFFACC15),
      );
    }
  }

  void _drawChacana(Canvas canvas, double cx, double cy, bool dark) {
    // Andean stepped cross (Chacana)
    final p = Paint()
      ..color = const Color(0xFFF59E0B).withValues(alpha: dark ? 0.55 : 0.72);
    canvas.drawRect(Rect.fromCenter(center: Offset(cx, cy), width: 34, height: 14), p);
    canvas.drawRect(Rect.fromCenter(center: Offset(cx, cy), width: 14, height: 34), p);
    canvas.drawRect(Rect.fromCenter(center: Offset(cx, cy), width: 24, height: 24), p);
    canvas.drawCircle(
      Offset(cx, cy),
      4,
      Paint()..color = dark ? const Color(0xFF103329) : const Color(0xFF8FD9A8),
    );
  }

  void _drawQuipuKnot(Canvas canvas, double cx, double cy, bool dark) {
    final barPaint = Paint()
      ..color = const Color(0xFFD97706).withValues(alpha: dark ? 0.8 : 0.9)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(cx - 22, cy - 16), Offset(cx + 22, cy - 16), barPaint);
    const cordColors = [Color(0xFFDC2626), Color(0xFFFACC15), Color(0xFF2563EB)];
    for (var i = 0; i < 3; i++) {
      final sx = cx - 12 + i * 12.0;
      canvas.drawLine(
        Offset(sx, cy - 16),
        Offset(sx, cy + 12 + (i == 1 ? 6 : 0)),
        Paint()
          ..color = cordColors[i]
          ..strokeWidth = 2.2,
      );
      canvas.drawCircle(
        Offset(sx, cy - 2 + i * 3.0),
        3,
        Paint()..color = cordColors[i],
      );
    }
  }

  void _drawHighlandLake(Canvas canvas, double cx, double cy, bool dark) {
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy + 6), width: 64, height: 24),
      Paint()
        ..color = (dark ? const Color(0xFF0EA5E9) : const Color(0xFF38BDF8))
            .withValues(alpha: dark ? 0.45 : 0.72),
    );
    // Totora reeds
    final reedPaint = Paint()
      ..color = const Color(0xFFEAB308).withValues(alpha: 0.85)
      ..strokeWidth = 2;
    for (final dx in const [-24.0, -19.0, 20.0, 25.0]) {
      canvas.drawLine(
        Offset(cx + dx, cy + 10),
        Offset(cx + dx * 1.1, cy - 8),
        reedPaint,
      );
    }
  }

  void _drawCondorAndPeak(Canvas canvas, double cx, double cy, bool dark) {
    final peak = Path()
      ..moveTo(cx - 28, cy + 20)
      ..lineTo(cx, cy - 14)
      ..lineTo(cx + 28, cy + 20)
      ..close();
    canvas.drawPath(
      peak,
      Paint()
        ..color = (dark ? const Color(0xFF1F634B) : const Color(0xFF34A867))
            .withValues(alpha: 0.55),
    );
    // Condor silhouette
    final bird = Path()
      ..moveTo(cx - 18, cy - 18)
      ..quadraticBezierTo(cx - 9, cy - 26, cx, cy - 18)
      ..quadraticBezierTo(cx + 9, cy - 26, cx + 18, cy - 18);
    canvas.drawPath(
      bird,
      Paint()
        ..color = dark ? const Color(0xFFFDE68A) : const Color(0xFF1E293B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawIntiSunAndHills(Canvas canvas, double cx, double cy, bool dark) {
    canvas.drawCircle(
      Offset(cx, cy - 4),
      13,
      Paint()
        ..color = const Color(0xFFF59E0B).withValues(alpha: dark ? 0.55 : 0.78),
    );
    for (var i = 0; i < 8; i++) {
      final a = (i / 8) * 6.28318;
      canvas.drawLine(
        Offset(cx + 16 * _cos(a), cy - 4 + 16 * _sin(a)),
        Offset(cx + 21 * _cos(a), cy - 4 + 21 * _sin(a)),
        Paint()
          ..color = const Color(0xFFFCD34D).withValues(alpha: dark ? 0.55 : 0.85)
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  double _cos(double a) {
    // Taylor-free short helper using dart:math via import-free approximation isn't needed;
    // import dart:math if desired, or compute exact sin/cos below.
    return _trig(a, cosine: true);
  }

  double _sin(double a) => _trig(a, cosine: false);

  static const _octCos = [1.0, 0.7071, 0.0, -0.7071, -1.0, -0.7071, 0.0, 0.7071];
  static const _octSin = [0.0, 0.7071, 1.0, 0.7071, 0.0, -0.7071, -1.0, -0.7071];
  double _trig(double a, {required bool cosine}) {
    final idx = ((a / 0.785398).round()) % 8;
    return cosine ? _octCos[idx] : _octSin[idx];
  }

  @override
  bool shouldRepaint(covariant _TrailPainter old) =>
      old.count != count ||
      old.step != step ||
      old.dark != dark ||
      old.kind != kind ||
      old.section != section ||
      old.progressRatio != progressRatio ||
      old.phase != phase;
}

class _LessonSectionCard extends StatelessWidget {
  const _LessonSectionCard({
    required this.title,
    required this.child,
    this.accent = const Color(0xFF225A45),
    this.highlighted = false,
  });

  final String title;
  final Widget child;
  final Color accent;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: highlighted
          ? (isDark
                ? accent.withValues(alpha: 0.22)
                : accent.withValues(alpha: 0.08))
          : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: accent.withValues(alpha: highlighted ? 0.55 : 0.22),
          width: 1.2,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : accent,
              ),
            ),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }
}

class _ResultFeedback {
  const _ResultFeedback({
    required this.mood,
    required this.headline,
    required this.message,
    required this.accent,
  });

  final KawsayMood mood;
  final String headline;
  final String message;
  final Color accent;
}

_ResultFeedback _resultFeedbackFor(LearningAttempt attempt, LearningText t) =>
    switch (attempt.level) {
      'AD' => _ResultFeedback(
        mood: KawsayMood.celebrating,
        headline: t('¡Excelente logro!', '¡Ancha allin rurasqayki!'),
        message: t(
          '¡Sobresaliente! Dominaste muy bien esta clase.',
          '¡Ancha allinmi! Kay yachayta allinta hap’irqanki.',
        ),
        accent: const Color(0xFFD97706),
      ),
      'A' => _ResultFeedback(
        mood: KawsayMood.celebrating,
        headline: t('¡Clase lograda!', '¡Yachayta atiparqanki!'),
        message: t(
          '¡Buen trabajo! Sigue practicando lo aprendido.',
          '¡Allin llamk’ay! Yachasqaykita rurallay.',
        ),
        accent: const Color(0xFF16864B),
      ),
      'B' => _ResultFeedback(
        mood: KawsayMood.idle,
        headline: t('¡Vas avanzando!', '¡Ñawpaqman richkanki!'),
        message: t(
          '¡Estás aprendiendo! Repasa el ejemplo y vuelve a intentarlo cuando quieras.',
          '¡Yachachkanki! Hukmanta pisimanta pisimanta ruray.',
        ),
        accent: const Color(0xFFD97706),
      ),
      _ => _ResultFeedback(
        mood: KawsayMood.thinking,
        headline: t('Sigamos paso a paso', 'Pisimanta pisimanta yachasun'),
        message: t(
          'Cada intento te ayuda a aprender. Revisemos juntos la explicación y probemos otra vez.',
          'Sapa kutichiyqa yachachiwanchikmi. Kuska wakmanta rurasun.',
        ),
        accent: const Color(0xFFB45309),
      ),
    };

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
    this.onSpeak,
    this.onStopSpeech,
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
  final Future<void> Function(String text)? onSpeak;
  final Future<void> Function()? onStopSpeech;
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
    widget.onStopSpeech?.call().catchError((Object _) {});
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
        body: Scrollbar(
          controller: scroll,
          child: ListView(
            controller: scroll,
            padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
              _bottomPadding(context, minimum: 24),
            ),
            children: [
              if (result != null) ...[
                Builder(
                  builder: (context) {
                    final fb = _resultFeedbackFor(result!, t);
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: KawsayLlamaMascot(
                            size: 128,
                            framing: MascotFraming.full,
                            mood: fb.mood,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Center(child: _heading(fb.headline)),
                        const SizedBox(height: 8),
                        card(result!),
                        const SizedBox(height: 12),
                        _LessonSectionCard(
                          accent: fb.accent,
                          highlighted: true,
                          title: result!.correct >= 6
                              ? t('¡Sigue así!', '¡Allinmi richkanki!')
                              : t('Consejo de Kawsay', 'Kawsaypa yuyaychaynin'),
                          child: Text(
                            fb.message,
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                _LessonSectionCard(
                  title: t('Lo que aprendimos', 'Yachasqanchik'),
                  child: Text(
                    lesson.learned,
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(t('Volver a las clases', 'Yachaykunaman kutiy')),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  key: const ValueKey('retry-lesson'),
                  onPressed: () {
                    setState(() {
                      result = null;
                      pendingAttempt = null;
                      practicing = true;
                      choosingResume = false;
                      index = 0;
                      correct = 0;
                      selected = null;
                      checked = false;
                      error = null;
                    });
                    top();
                  },
                  child: Text(t('Practicar otra vez', 'Hukmanta ruray')),
                ),
              ] else if (choosingResume) ...[
                const Center(
                  child: KawsayLlamaMascot(
                    size: 108,
                    framing: MascotFraming.full,
                    mood: KawsayMood.idle,
                  ),
                ),
                const SizedBox(height: 12),
                _heading(
                  t(
                    'Dejaste esta clase a medias',
                    'Kay yachayta chawpillapi saqirqanki',
                  ),
                ),
                const SizedBox(height: 8),
                _LessonSectionCard(
                  accent: const Color(0xFFD97706),
                  highlighted: true,
                  title: t('Tu avance guardado', 'Waqaychasqa ñawpaqman riy'),
                  child: Text(
                    t(
                      'Quedaste en la pregunta ${savedIndex + 1} de ${lesson.questions.length} ($savedCorrect aciertos).',
                      '${savedIndex + 1} kaq tapukuypi qhipakurqanki (${lesson.questions.length}manta, $savedCorrect allin).',
                    ),
                    style: const TextStyle(fontSize: 16),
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
                const Center(
                  child: KawsayLlamaMascot(
                    size: 104,
                    framing: MascotFraming.full,
                    mood: KawsayMood.talking,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _heading(t('Hoy aprenderé a…', 'Kunan yachasaq…')),
                    if (widget.onSpeak != null)
                      OutlinedButton.icon(
                        key: const ValueKey('listen-lesson'),
                        onPressed: () => widget.onSpeak!(
                          '${lesson.title}. ${lesson.objective}. ${lesson.explanation}. ${lesson.example}',
                        ),
                        icon: const Icon(Icons.volume_up_outlined, size: 18),
                        label: Text(t('Escuchar', 'Uyariy')),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                _LessonSectionCard(
                  highlighted: true,
                  title: t('Meta de hoy', 'Kunan tarinanchik'),
                  child: Text(
                    lesson.objective,
                    style: const TextStyle(fontSize: 17),
                  ),
                ),
                _LessonSectionCard(
                  title: t('Aprendemos juntos', 'Kuska yachasun'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lesson.explanation,
                        style: const TextStyle(fontSize: 17),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF1B3A2B)
                              : const Color(0xFFECFDF5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          lesson.example,
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                ),
                if (lesson.guidedPractice.isNotEmpty)
                  _LessonSectionCard(
                    accent: const Color(0xFFD97706),
                    title: t('Práctica guiada', 'Kuska rurasun'),
                    child: Text(
                      lesson.guidedPractice,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                _LessonSectionCard(
                  title: t('Idea clave', 'Allin yuyarinapaq'),
                  child: Text(
                    lesson.learned,
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
                FilledButton(
                  key: const ValueKey('start-practice'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  onPressed: () {
                    setState(() => practicing = true);
                    top();
                  },
                  child: Text(
                    t('Ya leí · practicar', 'Ñawincharqani · rurasun'),
                  ),
                ),
                if (widget.previous != null) ...[
                  const SizedBox(height: 16),
                  card(widget.previous!),
                ],
              ] else ...[
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Text(
                      t(
                        'Pregunta ${index + 1} de 10',
                        'Tapukuy ${index + 1} / 10',
                      ),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF16864B).withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        t('$correct aciertos', '$correct allin'),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF16864B),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    minHeight: 8,
                    value: (index + 1) / lesson.questions.length,
                  ),
                ),
                const SizedBox(height: 20),
                _heading(question.prompt),
                if (widget.onSpeak != null) ...[
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton.icon(
                      key: const ValueKey('listen-question'),
                      onPressed: () => widget.onSpeak!(question.prompt),
                      icon: const Icon(Icons.volume_up_outlined, size: 18),
                      label: Text(t('Escuchar pregunta', 'Tapukuyta uyariy')),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                for (var option = 0; option < question.options.length; option++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: OutlinedButton(
                      key: ValueKey('answer-$option'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                        padding: const EdgeInsets.all(16),
                        side: BorderSide(
                          width:
                              selected == option ||
                                  (checked && option == question.correctIndex)
                              ? 2
                              : 1,
                          color: checked && option == question.correctIndex
                              ? const Color(0xFF16864B)
                              : checked && selected == option
                              ? const Color(0xFFD97706)
                              : selected == option
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.outlineVariant,
                        ),
                        backgroundColor:
                            checked && option == question.correctIndex
                            ? const Color(0xFF16864B).withValues(alpha: 0.14)
                            : checked && selected == option
                            ? const Color(0xFFF59E0B).withValues(alpha: 0.14)
                            : selected == option
                            ? Theme.of(context).colorScheme.primaryContainer
                            : null,
                      ),
                      onPressed: checked
                          ? null
                          : () => setState(() => selected = option),
                      child: Text(
                        question.options[option],
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 22),
                      ),
                    ),
                  ),
                if (!checked)
                  FilledButton(
                    key: const ValueKey('check-answer'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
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
                  const SizedBox(height: 8),
                  _LessonSectionCard(
                    accent: selected == question.correctIndex
                        ? const Color(0xFF16864B)
                        : const Color(0xFFD97706),
                    highlighted: true,
                    title: selected == question.correctIndex
                        ? t(
                            index.isEven ? '¡Correcto!' : '¡Muy bien!',
                            index.isEven ? '¡Allinmi!' : '¡Kusa!',
                          )
                        : t('Vamos a aprender juntos', 'Kuska yachasun'),
                    child: Text(
                      question.explanation,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                  if (error != null) _notice(error!),
                  FilledButton(
                    key: const ValueKey('next-question'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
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
