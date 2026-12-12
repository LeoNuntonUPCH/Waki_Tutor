import 'dart:async';

import 'package:flutter/material.dart';

import 'school.dart';
import 'curriculum.dart';
import 'local_ai.dart';
import 'local_state.dart';
import 'learning_catalog.dart';
import 'learning_content.dart';
import 'learning_route.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadLearningContent();
  runApp(const WasiTutor());
}

const forest = Color(0xFF1B4332);
const surface = Color(0xFF102019);
const mint = Color(0xFF74C69D);
const orange = Color(0xFFF57C00);

typedef LocalText = String Function(String es, String qu);

const _quechuaAreaLabels = <String, String>{
  'Matemática': 'Yupay',
  'Ciencia': 'Yachay kamay',
  'Comunicación': 'Rimay',
  'Personal Social': 'Ayllu kawsay',
  'Todas las áreas': 'Llapan yachaykuna',
};

String areaLabel(String area, LocalText text) =>
    text(area, _quechuaAreaLabels[area] ?? area);

String routeNodeLabel(RouteNode node, LocalText text) {
  if (node.isBonus) {
    return text(node.title, 'Musuq atipay · ${areaLabel(node.area, text)}');
  }
  if (node.isFinal) {
    return text(node.title, '${node.grade}° ñiqipa tukukuy atipaynin');
  }
  return text(
    node.title,
    '${areaLabel(node.area, text)} ${['I', 'II', 'III'][node.index % 3]}',
  );
}

class WasiTutor extends StatefulWidget {
  const WasiTutor({
    super.key,
    this.curriculumBank,
    this.initialSchool,
    this.stateStore,
  });

  final Future<CurriculumBank>? curriculumBank;
  final School? initialSchool;
  final LocalStateStore? stateStore;

  @override
  State<WasiTutor> createState() => _WasiTutorState();
}

class _WasiTutorState extends State<WasiTutor> {
  final navigatorKey = GlobalKey<NavigatorState>();
  int tab = 0;
  int grade = 1;
  String studentName = '';
  String activeProfileId = 'legacy';
  final List<StudentProfile> profiles = [];
  bool quechua = false;
  String? motherTongue;
  bool dark = true;
  bool voiceEnabled = true;
  bool reading = false;
  bool offlinePackage = false;
  bool settings = false;
  bool ready = false;
  late School? selectedSchool = widget.initialSchool;
  final LocalAi localAi = const LocalAi();
  late final LocalStateStore stateStore =
      widget.stateStore ?? const LocalStateStore();
  Future<void> pendingSave = Future.value();
  late final Future<CurriculumBank> curriculum =
      widget.curriculumBank ?? CurriculumBank.load();
  final Map<int, int> completedLessons = {};
  final Map<String, int> earnedStars = {};
  int answered = 0;
  int correctAnswers = 0;
  int streak = 0;
  String? lastStudyDate;
  int bonusWon = 0;
  int quizPoints = 0;
  final List<(String, String)> tutorMessages = [];

  /// Avance a medias por parada: "grado:indice" -> [preguntaActual, aciertos].
  final Map<String, List<int>> lessonProgress = {};

  LearningProgress get learningProgress =>
      profiles
          .where((profile) => profile.id == activeProfileId)
          .firstOrNull
          ?.learningProgress ??
      LearningProgress();

  Map<int, int> get learningCounts => {
    for (final g in [1, 6])
      g:
          GradeCatalog(
                g,
                motherTongue == 'qu'
                    ? HomeLanguage.quechua
                    : HomeLanguage.spanish,
              ).lessons
              .where((slot) => learningProgress.completed.contains(slot.id))
              .length,
  };

  void saveLessonProgress(
    String lessonId,
    int questionIndex,
    int correctCount,
  ) => changeState(() {
    lessonProgress[lessonId] = [questionIndex, correctCount];
  });

  void clearLessonProgress(String lessonId) {
    if (!lessonProgress.containsKey(lessonId)) return;
    changeState(() => lessonProgress.remove(lessonId));
  }

  Future<void> saveLearningAttempt(LearningAttempt attempt) async {
    final owner = activeProfileId;
    final index = profiles.indexWhere((profile) => profile.id == owner);
    if (index < 0) throw StateError('Missing student profile');
    setState(() {
      final profile = profiles[index];
      lessonProgress.remove(attempt.lessonId);
      profiles[index] = StudentProfile.fromJson({
        ...profile.toJson(),
        'learningProgress': (profile.learningProgress ?? LearningProgress())
            .record(attempt)
            .toJson(),
      });
      if (profile.learningProgress?.latest[attempt.lessonId]?.id !=
          attempt.id) {
        recordAnswers(attempt.correct, 10);
      }
    });
    saveState();
    await pendingSave;
  }

  int get totalStars => earnedStars.values.fold(0, (sum, stars) => sum + stars);
  int get totalCompleted =>
      completedLessons.values.fold(0, (sum, count) => sum + count);
  int get accuracy =>
      answered == 0 ? 0 : (100 * correctAnswers / answered).floor();

  void recordAnswers(int correct, int total) {
    if (total <= 0) return;
    answered += total;
    correctAnswers += correct;
    final today = DateTime.now();
    final todayKey =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    final yesterday = today.subtract(const Duration(days: 1));
    final yesterdayKey =
        '${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}';
    if (lastStudyDate != todayKey) {
      streak = lastStudyDate == yesterdayKey ? streak + 1 : 1;
      lastStudyDate = todayKey;
    }
  }

  @override
  void initState() {
    super.initState();
    restoreState();
  }

  Future<void> restoreState() async {
    final minimumLoadingTime = Future<void>.delayed(
      const Duration(milliseconds: 900),
    );
    try {
      final saved = await stateStore.load();
      if (!mounted) return;
      final schools = saved.schoolCode == null || widget.initialSchool != null
          ? const <School>[]
          : await School.loadDemoSchools();
      if (!mounted) return;
      setState(() {
        profiles
          ..clear()
          ..addAll(
            saved.profiles.isEmpty
                ? [
                    StudentProfile(
                      id: 'legacy',
                      name: saved.studentName,
                      schoolCode: saved.schoolCode,
                      grade: saved.grade,
                      completed: saved.completed,
                      earnedStars: saved.earnedStars,
                      answered: saved.answered,
                      correct: saved.correct,
                      streak: saved.streak,
                      lastStudyDate: saved.lastStudyDate,
                      bonusWon: saved.bonusWon,
                      quizPoints: saved.quizPoints,
                      tutorMessages: saved.tutorMessages,
                      lessonProgress: saved.lessonProgress,
                    ),
                  ]
                : saved.profiles,
          );
        activeProfileId = saved.activeProfileId ?? profiles.first.id;
        studentName = saved.studentName;
        selectedSchool =
            widget.initialSchool ??
            schools
                .where((school) => school.code == saved.schoolCode)
                .firstOrNull;
        grade = saved.grade;
        quechua = saved.quechua;
        motherTongue = saved.motherTongue;
        dark = saved.dark;
        voiceEnabled = saved.voiceEnabled;
        completedLessons.addAll(saved.completed);
        earnedStars.addAll(saved.earnedStars);
        answered = saved.answered;
        correctAnswers = saved.correct;
        streak = saved.streak;
        lastStudyDate = saved.lastStudyDate;
        bonusWon = saved.bonusWon;
        quizPoints = saved.quizPoints;
        tutorMessages
          ..clear()
          ..addAll(saved.tutorMessages);
        lessonProgress
          ..clear()
          ..addAll(saved.lessonProgress);
      });
      syncNativeLanguage();
      await curriculum;
    } catch (error) {
      debugPrint('Local state unavailable: $error');
    } finally {
      await minimumLoadingTime;
      if (mounted) setState(() => ready = true);
    }
  }

  void saveState() {
    final previousProfile = profiles
        .where((item) => item.id == activeProfileId)
        .firstOrNull;
    final profile = StudentProfile(
      learningProgress: previousProfile?.learningProgress,
      id: activeProfileId,
      name: studentName,
      schoolCode: selectedSchool?.code,
      grade: grade,
      completed: Map.of(completedLessons),
      earnedStars: Map.of(earnedStars),
      answered: answered,
      correct: correctAnswers,
      streak: streak,
      lastStudyDate: lastStudyDate,
      bonusWon: bonusWon,
      quizPoints: quizPoints,
      tutorMessages: List.of(tutorMessages),
      lessonProgress: {
        for (final entry in lessonProgress.entries)
          entry.key: List.of(entry.value),
      },
    );
    final index = profiles.indexWhere((item) => item.id == activeProfileId);
    if (index < 0) {
      profiles.add(profile);
    } else {
      profiles[index] = profile;
    }
    final snapshot = LocalState(
      studentName: studentName,
      schoolCode: selectedSchool?.code,
      grade: grade,
      quechua: quechua,
      motherTongue: motherTongue,
      dark: dark,
      voiceEnabled: voiceEnabled,
      completed: Map.of(completedLessons),
      earnedStars: Map.of(earnedStars),
      answered: answered,
      correct: correctAnswers,
      streak: streak,
      lastStudyDate: lastStudyDate,
      bonusWon: bonusWon,
      quizPoints: quizPoints,
      tutorMessages: List.of(tutorMessages),
      lessonProgress: {
        for (final entry in lessonProgress.entries)
          entry.key: List.of(entry.value),
      },
      activeProfileId: activeProfileId,
      profiles: List.of(profiles),
    );
    pendingSave = pendingSave
        .catchError((Object _) {})
        .then((_) => stateStore.save(snapshot));
    // Observe background saves; callers awaiting pendingSave still receive failure.
    unawaited(
      pendingSave.catchError(
        (Object error) => debugPrint('Could not save local state: $error'),
      ),
    );
  }

  void changeState(VoidCallback change) {
    final previousLanguage = quechua;
    setState(change);
    saveState();
    if (quechua != previousLanguage) syncNativeLanguage();
  }

  void syncNativeLanguage() {
    localAi
        .setAppLanguage(quechua ? 'qu' : 'es')
        .catchError(
          (Object error) => debugPrint('Could not sync app language: $error'),
        );
  }

  Future<void> switchProfile(String id) async {
    if (id == activeProfileId) return;
    final profile = profiles.where((item) => item.id == id).firstOrNull;
    if (profile == null) return;
    saveState();
    final schools = profile.schoolCode == null
        ? const <School>[]
        : await School.loadDemoSchools();
    if (!mounted) return;
    setState(() {
      activeProfileId = id;
      studentName = profile.name;
      selectedSchool = schools
          .where((item) => item.code == profile.schoolCode)
          .firstOrNull;
      grade = profile.grade;
      completedLessons
        ..clear()
        ..addAll(profile.completed);
      earnedStars
        ..clear()
        ..addAll(profile.earnedStars);
      answered = profile.answered;
      correctAnswers = profile.correct;
      streak = profile.streak;
      lastStudyDate = profile.lastStudyDate;
      bonusWon = profile.bonusWon;
      quizPoints = profile.quizPoints;
      tutorMessages
        ..clear()
        ..addAll(profile.tutorMessages);
      lessonProgress
        ..clear()
        ..addAll(profile.lessonProgress);
      tab = 0;
      reading = false;
      offlinePackage = false;
    });
    saveState();
  }

  Future<void> manageProfiles() async {
    final choice = await showModalBottomSheet<String>(
      context: navigatorKey.currentContext!,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(t('Elige tu perfil', 'Sutiykita akllay')),
            ),
            for (final profile in profiles)
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(
                  profile.name.isEmpty
                      ? t('Sin nombre', 'Mana sutiyuq')
                      : profile.name,
                ),
                trailing: profile.id == activeProfileId
                    ? const Icon(Icons.check)
                    : null,
                onTap: () => Navigator.pop(context, profile.id),
              ),
            ListTile(
              leading: const Icon(Icons.person_add_alt_1),
              title: Text(t('Añadir perfil', 'Musuq sutita churay')),
              onTap: () => Navigator.pop(context, '__add__'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || choice == null) return;
    if (choice != '__add__') {
      await switchProfile(choice);
      return;
    }
    var draft = '';
    final name = await showDialog<String>(
      context: navigatorKey.currentContext!,
      builder: (context) => AlertDialog(
        title: Text(t('Nuevo perfil', 'Musuq suti')),
        content: TextField(
          autofocus: true,
          maxLength: 40,
          onChanged: (value) => draft = value,
          decoration: InputDecoration(labelText: t('Nombre', 'Suti')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t('Cancelar', 'Mana')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, draft.trim()),
            child: Text(t('Crear', 'Kamay')),
          ),
        ],
      ),
    );
    if (!mounted || name == null) return;
    if (name.isEmpty ||
        profiles.any((item) => item.name.toLowerCase() == name.toLowerCase())) {
      ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
        SnackBar(
          content: Text(
            t('Escribe un nombre distinto.', 'Huk sutita qillqay.'),
          ),
        ),
      );
      return;
    }
    saveState();
    var id = DateTime.now().microsecondsSinceEpoch.toString();
    while (profiles.any((item) => item.id == id)) {
      id = '${id}_1';
    }
    profiles.add(StudentProfile(id: id, name: name));
    await switchProfile(id);
  }

  void toggleVoice() {
    changeState(() => voiceEnabled = !voiceEnabled);
    if (!voiceEnabled) {
      localAi.stopSpeech().catchError(
        (Object error) => debugPrint('Could not stop speech: $error'),
      );
    }
  }

  void chooseMotherTongue(String language) {
    changeState(() {
      motherTongue = language;
      quechua = language == 'qu';
    });
  }

  String t(String es, String qu) => quechua ? qu : es;

  void pending() => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        t(
          'Esta función se conectará en una fase posterior.',
          'Kay llamkayqa qhipaman tinkisqa kanqa.',
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: forest,
      brightness: dark ? Brightness.dark : Brightness.light,
    );
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'WasiTutor',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme.copyWith(primary: dark ? mint : forest),
        scaffoldBackgroundColor: dark
            ? const Color(0xFF08120E)
            : const Color(0xFFFAF9F6),
        cardTheme: CardThemeData(
          color: dark ? surface : Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
        ),
      ),
      home: !ready
          ? LoadingPage(quechua: quechua)
          : motherTongue == null
          ? MotherTonguePage(onChoose: chooseMotherTongue)
          : Scaffold(
              appBar: AppBar(
                backgroundColor: dark ? surface : forest,
                foregroundColor: Colors.white,
                toolbarHeight: 68,
                leadingWidth: 70,
                leading: const Padding(
                  padding: EdgeInsets.all(9),
                  child: Mascot(),
                ),
                titleSpacing: 0,
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'WasiTutor',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: mint,
                      ),
                    ),
                    Text(
                      selectedSchool?.name ??
                          t('Aprende sin internet', 'Mana internetwan yachay'),
                      style: const TextStyle(fontSize: 11),
                    ),
                  ],
                ),
                actions: [
                  TextButton.icon(
                    onPressed: () => changeState(() => quechua = !quechua),
                    style: TextButton.styleFrom(
                      backgroundColor: const Color(0xFF8B3D12),
                      shape: const StadiumBorder(),
                    ),
                    icon: const Icon(Icons.language, color: Colors.white),
                    label: Text(
                      quechua ? 'QU' : 'ES',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  IconButton(
                    onPressed: toggleVoice,
                    icon: Icon(
                      voiceEnabled ? Icons.volume_up : Icons.volume_off,
                    ),
                    tooltip: t('Voz en español', 'Castellanopi rimay'),
                  ),
                  IconButton(
                    onPressed: () => changeState(() => dark = !dark),
                    icon: Icon(dark ? Icons.light_mode : Icons.dark_mode),
                    tooltip: t('Apariencia', 'Rikchay'),
                  ),
                ],
              ),
              body: SafeArea(
                child: Stack(
                  children: [
                    IndexedStack(
                      key: ValueKey(activeProfileId),
                      index: tab,
                      children: [
                        HomePage(
                          text: t,
                          grade: grade,
                          completed: learningCounts[grade] ?? 0,
                          completedAll: learningCounts.values.fold(
                            0,
                            (sum, count) => sum + count,
                          ),
                          stars: totalStars,
                          accuracy: accuracy,
                          streak: streak,
                          gradeProgress: learningCounts,
                          studentName: studentName,
                          selectedSchool: selectedSchool,
                          selectSchool: () async {
                            final school = await navigatorKey.currentState!
                                .push<School>(
                                  MaterialPageRoute(
                                    builder: (_) => SchoolPickerPage(text: t),
                                  ),
                                );
                            if (school != null && mounted) {
                              changeState(() => selectedSchool = school);
                            }
                          },
                          changeGrade: (g) => changeState(() {
                            grade = g;
                            tab = 1;
                          }),
                          saveName: (name) =>
                              changeState(() => studentName = name),
                          manageProfiles: manageProfiles,
                          openSettings: () => setState(() => settings = true),
                          route: () => setState(() => tab = 1),
                          tutor: () => setState(() => tab = 2),
                          reading: () => setState(() => reading = true),
                          offlinePackage: () =>
                              setState(() => offlinePackage = true),
                          pending: pending,
                        ),
                        LearningRoutePage(
                          text: t,
                          grade: grade,
                          language: motherTongue == 'qu'
                              ? HomeLanguage.quechua
                              : HomeLanguage.spanish,
                          progress: learningProgress,
                          lessonProgress: lessonProgress,
                          studentName: studentName,
                          changeGrade: (g) => changeState(() => grade = g),
                          onAttempt: saveLearningAttempt,
                          onLessonProgress: saveLessonProgress,
                          onClearLessonProgress: clearLessonProgress,
                        ),
                        TutorPage(
                          profileId: activeProfileId,
                          text: t,
                          localAi: localAi,
                          school: selectedSchool,
                          voiceEnabled: voiceEnabled && !quechua,
                          messages: tutorMessages,
                          onMessage: (message) =>
                              changeState(() => tutorMessages.add(message)),
                          onClearChat: () => changeState(tutorMessages.clear),
                          openModelSetup: () =>
                              setState(() => offlinePackage = true),
                        ),
                        ChallengesPage(
                          text: t,
                          initialGrade: grade,
                          schoolName: selectedSchool?.name,
                          points: quizPoints,
                          bank: curriculum,
                          onAnswer: (isCorrect) => changeState(() {
                            recordAnswers(isCorrect ? 1 : 0, 1);
                            if (isCorrect) quizPoints += 10;
                          }),
                        ),
                      ],
                    ),
                    // Scaffold, no ColoredBox: la pagina superpuesta necesita
                    // contexto Material para heredar color de texto y SafeArea.
                    if (reading)
                      Positioned.fill(
                        child: Scaffold(
                          body: SafeArea(
                            child: ReadingPage(
                              text: t,
                              back: () => setState(() => reading = false),
                              localAi: localAi,
                              school: selectedSchool,
                              voiceEnabled: voiceEnabled && !quechua,
                            ),
                          ),
                        ),
                      ),
                    if (offlinePackage)
                      Positioned.fill(
                        child: Scaffold(
                          body: SafeArea(
                            child: OfflinePackagePage(
                              text: t,
                              back: () => setState(() => offlinePackage = false),
                              localAi: localAi,
                            ),
                          ),
                        ),
                      ),
                    if (settings)
                      Positioned.fill(
                        child: SettingsPage(
                          text: t,
                          motherTongue: motherTongue!,
                          quechua: quechua,
                          back: () => setState(() => settings = false),
                          changeMotherTongue: (language) =>
                              changeState(() => motherTongue = language),
                          changeDisplayLanguage: (language) =>
                              changeState(() => quechua = language == 'qu'),
                        ),
                      ),
                  ],
                ),
              ),
              bottomNavigationBar: NavigationBar(
                selectedIndex: tab,
                onDestinationSelected: (index) => setState(() {
                  tab = index;
                  reading = false;
                  offlinePackage = false;
                  settings = false;
                }),
                destinations: [
                  NavigationDestination(
                    icon: const Icon(Icons.home_outlined),
                    selectedIcon: const Icon(Icons.home),
                    label: t('Inicio', 'Qallariy'),
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.map_outlined),
                    selectedIcon: const Icon(Icons.map),
                    label: t('Ruta', 'Ñan'),
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.chat_bubble_outline),
                    selectedIcon: const Icon(Icons.chat_bubble),
                    label: t('Tutor', 'Yachachiq'),
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.emoji_events_outlined),
                    selectedIcon: const Icon(Icons.emoji_events),
                    label: t('Retos', 'Atipay'),
                  ),
                ],
              ),
            ),
    );
  }
}

class Mascot extends StatelessWidget {
  const Mascot({super.key, this.size = 52});
  final double size;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(size / 3),
    child: Image.asset(
      'assets/kawsay_logo.png',
      width: size,
      height: size,
      fit: BoxFit.cover,
      semanticLabel: 'Kawsay',
    ),
  );
}

class LoadingPage extends StatelessWidget {
  const LoadingPage({super.key, this.resuming = false, this.quechua = false});

  final bool resuming;
  final bool quechua;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1B4332), Color(0xFF2D6A4F), Color(0xFF40916C)],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Mascot(size: 168),
          const SizedBox(height: 24),
          const Text(
            'WasiTutor',
            style: TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (!quechua && resuming)
            const Text(
              'Tu tutor en casa, sin internet',
              style: TextStyle(color: Color(0xFFD8F3DC), fontSize: 16),
            ),
          const SizedBox(height: 36),
          const CircularProgressIndicator(color: Color(0xFFF59E0B)),
          const SizedBox(height: 16),
          if (!quechua && resuming)
            Text(
              resuming
                  ? 'Volviendo a WasiTutor…'
                  : 'Preparando tus datos locales…',
              style: const TextStyle(color: Colors.white),
            ),
        ],
      ),
    ),
  );
}

class MotherTonguePage extends StatelessWidget {
  const MotherTonguePage({super.key, required this.onChoose});

  final ValueChanged<String> onChoose;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Mascot(size: 112),
              const SizedBox(height: 20),
              Text(
                '¿Qué idioma hablas en casa?',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 4),
              const Text(
                'Wasiykipi ima simitataq rimanki?',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => onChoose('es'),
                  child: const Text('Hablo castellano'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.tonal(
                  onPressed: () => onChoose('qu'),
                  child: const Text('Runasimita rimani'),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    required this.text,
    required this.motherTongue,
    required this.quechua,
    required this.back,
    required this.changeMotherTongue,
    required this.changeDisplayLanguage,
  });

  final LocalText text;
  final String motherTongue;
  final bool quechua;
  final VoidCallback back;
  final ValueChanged<String> changeMotherTongue;
  final ValueChanged<String> changeDisplayLanguage;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).scaffoldBackgroundColor,
    child: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ListTile(
          leading: const Icon(Icons.arrow_back),
          title: Text(text('Ajustes', 'Allichaykuna')),
          onTap: back,
        ),
        const SizedBox(height: 8),
        Text(
          text(
            'Lengua materna de este teléfono',
            'Kay telefonopa ñawpaq simin',
          ),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        ListTile(
          title: const Text('Castellano'),
          trailing: motherTongue == 'es' ? const Icon(Icons.check) : null,
          onTap: () => changeMotherTongue('es'),
        ),
        ListTile(
          title: const Text('Runasimi'),
          trailing: motherTongue == 'qu' ? const Icon(Icons.check) : null,
          onTap: () => changeMotherTongue('qu'),
        ),
        const SizedBox(height: 16),
        Text(
          text('Idioma de la aplicación', 'Aplicacionpa simin'),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        ListTile(
          title: const Text('Español'),
          trailing: !quechua ? const Icon(Icons.check) : null,
          onTap: () => changeDisplayLanguage('es'),
        ),
        ListTile(
          title: const Text('Quechua'),
          trailing: quechua ? const Icon(Icons.check) : null,
          onTap: () => changeDisplayLanguage('qu'),
        ),
        const SizedBox(height: 12),
        Text(
          text(
            'Cambiar el idioma de la app no cambia la lengua materna.',
            'Aplicacionpa siminta tikrayqa ñawpaq simita mana tikranchu.',
          ),
        ),
      ],
    ),
  );
}

class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.color, this.onTap});
  final Widget child;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
    color: color,
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    ),
  );
}

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.text,
    required this.grade,
    required this.completed,
    required this.completedAll,
    required this.stars,
    required this.accuracy,
    required this.streak,
    required this.gradeProgress,
    required this.studentName,
    required this.selectedSchool,
    required this.selectSchool,
    required this.changeGrade,
    required this.saveName,
    required this.manageProfiles,
    required this.openSettings,
    required this.route,
    required this.tutor,
    required this.reading,
    required this.offlinePackage,
    required this.pending,
  });
  final LocalText text;
  final int grade;
  final int completed;
  final int completedAll, stars, accuracy, streak;
  final Map<int, int> gradeProgress;
  final String studentName;
  final School? selectedSchool;
  final VoidCallback selectSchool;
  final ValueChanged<int> changeGrade;
  final ValueChanged<String> saveName;
  final VoidCallback manageProfiles;
  final VoidCallback openSettings;
  final VoidCallback route, tutor, reading, offlinePackage, pending;

  Future<void> editName(BuildContext context) async {
    var draft = studentName;
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(text('Mi avance', 'Ñawpaqman puriyniy')),
        content: TextFormField(
          initialValue: studentName,
          onChanged: (value) => draft = value,
          autofocus: true,
          maxLength: 40,
          decoration: InputDecoration(labelText: text('Nombre', 'Suti')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(text('Cancelar', 'Mana')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, draft.trim()),
            child: Text(text('Guardar', 'Waqaychay')),
          ),
        ],
      ),
    );
    if (name != null) saveName(name);
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
    children: [
      Panel(
        child: Row(
          children: [
            const Mascot(size: 88),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF8B3D12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      text('ODS 4 • Sin internet', 'ODS 4 • Mana internetwan'),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '¡Allillanchu!',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: mint,
                      fontWeight: FontWeight.bold,
                      fontSize: 26,
                      height: 1,
                    ),
                  ),
                  Text(
                    text(
                      'Bienvenido a WasiTutor. Soy Kawsay, tu llama tutora: aprendamos juntos sin internet.',
                      'Allin hamusqayki WasiTutorman. Nuqaqa Kawsaymi kani, internet mana kaptinpas kuska yachasun.',
                    ),
                    style: const TextStyle(fontSize: 14, height: 1.2),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 10),
      Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: route,
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFF59E0B), Color(0xFFEA580C)],
              ),
            ),
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 24,
                  backgroundColor: Color(0x44FFFFFF),
                  child: Icon(Icons.map, size: 28, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        text(
                          'Tu ruta de $grade.º grado',
                          '$grade.º ñiqi ñanniyki',
                        ),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        text(
                          grade == 1 || grade == 6
                              ? '$completed clases completadas'
                              : 'En preparación',
                          grade == 1 || grade == 6
                              ? '$completed yachaykuna tukusqa'
                              : 'Wakichispa kachkan',
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: completed / 144,
                        color: Colors.white,
                        backgroundColor: Color(0x55FFFFFF),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    const Icon(Icons.star, color: Color(0xFFFEF3C7)),
                    Text('$stars', style: const TextStyle(color: Colors.white)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      const SizedBox(height: 10),
      Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: forest,
                  child: Icon(Icons.person, color: mint),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        studentName.isEmpty
                            ? text('Sin nombre', 'Mana sutiyuq')
                            : studentName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        text(
                          '$completedAll clases completadas (1.º y 6.º)',
                          '$completedAll yachaykuna tukusqa (1.º, 6.º)',
                        ),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => editName(context),
                  icon: const Icon(Icons.edit, size: 16),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 38),
                    padding: const EdgeInsets.symmetric(horizontal: 7),
                    visualDensity: VisualDensity.compact,
                  ),
                  label: Text(
                    text('Nombre', 'Sutita churay'),
                    style: const TextStyle(fontSize: 11),
                    maxLines: 1,
                  ),
                ),
              ],
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: manageProfiles,
                icon: const Icon(Icons.people_outline, size: 18),
                label: Text(text('Cambiar perfil', 'Sutita tikray')),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Expanded(
                  child: _Stat(
                    Icons.star,
                    '$stars',
                    text('Estrellas', 'Chaskakuna'),
                    const Color(0xFFFFF3C4),
                    const Color(0xFF8B3D12),
                  ),
                ),
                Expanded(
                  child: _Stat(
                    Icons.task_alt,
                    '$accuracy%',
                    text('Aciertos', 'Allin kutichiy'),
                    const Color(0xFFD9FBE8),
                    const Color(0xFF166534),
                  ),
                ),
                Expanded(
                  child: _Stat(
                    Icons.local_fire_department,
                    '$streak',
                    text('Racha', 'P’unchawkuna'),
                    const Color(0xFFFFE9D5),
                    const Color(0xFF9A3412),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: List.generate(6, (index) {
                final selected = grade == index + 1;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: InkWell(
                      onTap: () => changeGrade(index + 1),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        decoration: BoxDecoration(
                          color: selected ? forest : surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: selected ? mint : Colors.transparent,
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '${index + 1}°',
                              style: const TextStyle(color: Colors.white),
                            ),
                            Text(
                              index == 0 || index == 5
                                  ? '${gradeProgress[index + 1] ?? 0} ✓'
                                  : '…',
                              style: const TextStyle(
                                fontSize: 10,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Card(
        color: const Color(0xFFEDE9FE),
        child: ListTile(
          onTap: reading,
          leading: const CircleAvatar(
            backgroundColor: Color(0xFF7C3AED),
            child: Icon(Icons.menu_book, color: Colors.white),
          ),
          title: Text(
            text('Lecturas', 'Ñawinchaykuna'),
            style: const TextStyle(
              color: Color(0xFF4C1D95),
              fontWeight: FontWeight.bold,
            ),
          ),
          subtitle: Text(
            text(
              'Kawsay te ayuda a entender un texto',
              'Kawsayqa qillqasqata hamutayta yanapasunki',
            ),
            style: const TextStyle(color: Color(0xFF5B21B6)),
          ),
          trailing: const Icon(Icons.chevron_right, color: Color(0xFF7C3AED)),
        ),
      ),
      const SizedBox(height: 12),
      Text(
        text('¿Qué quieres hacer?', 'Imatataq ruwayta munanki?'),
        style: Theme.of(context).textTheme.titleLarge,
      ),
      _Link(
        Icons.chat_bubble,
        text('Hablar con Kawsay', 'Kawsaywan rimay'),
        tutor,
      ),
      _Link(
        Icons.school_outlined,
        selectedSchool == null
            ? text('Elegir colegio de ejemplo', 'Rikuchiy yachay wasita akllay')
            : text(
                'Colegio de ejemplo: ${selectedSchool!.name}',
                'Rikuchiy yachay wasi: ${selectedSchool!.name}',
              ),
        selectSchool,
      ),
      _Link(
        Icons.download_done,
        text('Paquete offline', 'Mana internetwan apana'),
        offlinePackage,
      ),
      _Link(
        Icons.settings_outlined,
        text('Ajustes', 'Allichaykuna'),
        openSettings,
      ),
    ],
  );
}

class _Stat extends StatelessWidget {
  const _Stat(
    this.icon,
    this.value,
    this.label,
    this.background,
    this.foreground,
  );
  final IconData icon;
  final String value, label;
  final Color background, foreground;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(horizontal: 3),
    padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 3),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      children: [
        Icon(icon, color: foreground, size: 18),
        Text(
          value,
          style: TextStyle(color: foreground, fontWeight: FontWeight.bold),
        ),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 10, color: foreground),
        ),
      ],
    ),
  );
}

class _Link extends StatelessWidget {
  const _Link(this.icon, this.label, this.action);
  final IconData icon;
  final String label;
  final VoidCallback action;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: Icon(icon),
      title: Text(label),
      trailing: const Icon(Icons.chevron_right),
      onTap: action,
    ),
  );
}

const areas = [
  ('Matemática', 'Yupay'),
  ('Comunicación', 'Rimay'),
  ('Ciencia y Tecnología', 'Yachay kamay'),
  ('Personal Social', 'Ayllu kawsay'),
  ('Arte y Cultura', 'Kawsaypa rikchaynin'),
  ('Educación Física', 'Kurku kuyuy'),
  ('Inglés', 'Inglés simi'),
  ('Educación Religiosa', 'Iñiy yachay'),
  ('Castellano como segunda lengua', 'Castellano iskay kaq simi'),
];

class RoutePage extends StatefulWidget {
  const RoutePage({
    super.key,
    required this.text,
    required this.showSpanishSecondLanguage,
    required this.grade,
    required this.completed,
    required this.stars,
    required this.changeGrade,
    required this.openNode,
    required this.openBonus,
  });
  final LocalText text;
  final bool showSpanishSecondLanguage;
  final int grade;
  final int completed;
  final int stars;
  final ValueChanged<int> changeGrade;
  final ValueChanged<RouteNode> openNode;
  final VoidCallback openBonus;

  @override
  State<RoutePage> createState() => _RoutePageState();
}

class _RoutePageState extends State<RoutePage> {
  final ScrollController pathScroll = ScrollController();

  LocalText get text => widget.text;
  int get grade => widget.grade;
  int get completed => widget.completed;
  int get stars => widget.stars;
  ValueChanged<int> get changeGrade => widget.changeGrade;
  ValueChanged<RouteNode> get openNode => widget.openNode;
  VoidCallback get openBonus => widget.openBonus;

  void focusCurrent({required bool animate}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !pathScroll.hasClients) return;
      final desired = (42.0 + completed.clamp(0, 12) * 112 - 200).clamp(
        0.0,
        pathScroll.position.maxScrollExtent,
      );
      if (animate) {
        pathScroll.animateTo(
          desired,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOut,
        );
      } else {
        pathScroll.jumpTo(desired);
      }
    });
  }

  @override
  void initState() {
    super.initState();
    focusCurrent(animate: false);
  }

  @override
  void didUpdateWidget(covariant RoutePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.grade != grade || oldWidget.completed != completed) {
      focusCurrent(animate: true);
    }
  }

  @override
  void dispose() {
    pathScroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(28),
          ),
        ),
        child: Column(
          children: [
            Row(
              children: List.generate(6, (index) {
                final colors = [
                  const Color(0xFF16A34A),
                  const Color(0xFF2563EB),
                  const Color(0xFFEA580C),
                  const Color(0xFF7C3AED),
                  const Color(0xFFDB2777),
                  const Color(0xFF0891B2),
                ];
                final selected = grade == index + 1;
                return Expanded(
                  child: Center(
                    child: InkWell(
                      onTap: () => changeGrade(index + 1),
                      borderRadius: BorderRadius.circular(30),
                      child: CircleAvatar(
                        radius: selected ? 25 : 22,
                        backgroundColor: selected
                            ? colors[index]
                            : colors[index].withValues(alpha: .18),
                        child: Text(
                          '${index + 1}°',
                          style: TextStyle(
                            color: selected ? Colors.white : colors[index],
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                text('Ruta de $grade.º grado', '$grade.º ñiqipa ñannin'),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: const Color(0xFF16A34A),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: Text(
                    text(
                      'Parada ${completed.clamp(0, 12) + 1} de 13 · responde bien para avanzar',
                      '13manta ${completed.clamp(0, 12) + 1} ñawpaqman',
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                FilledButton.tonalIcon(
                  onPressed: openBonus,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFFFEDD5),
                    foregroundColor: const Color(0xFF9A3412),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: const Size(0, 34),
                    visualDensity: VisualDensity.compact,
                  ),
                  icon: const Icon(Icons.local_fire_department, size: 17),
                  label: Text(
                    text('Nuevo reto', 'Musuq atipay'),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 7,
                    ),
                    child: Text(
                      '★ $stars',
                      style: const TextStyle(
                        color: Color(0xFF92400E),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: (completed / 13).clamp(.04, 1.0),
                minHeight: 12,
                color: const Color(0xFFFBBF24),
                backgroundColor: const Color(0xFF183327),
              ),
            ),
            if (widget.showSpanishSecondLanguage) ...[
              const SizedBox(height: 8),
              Card(
                color: const Color(0xFFEDE9FE),
                child: ListTile(
                  dense: true,
                  leading: const Icon(
                    Icons.translate,
                    color: Color(0xFF6D28D9),
                  ),
                  title: Text(
                    text(
                      'Castellano como segunda lengua',
                      'Castellano iskay kaq simi',
                    ),
                    style: const TextStyle(color: Color(0xFF4C1D95)),
                  ),
                  subtitle: Text(
                    text(
                      'Activada · actividades en preparación',
                      'Kichasqa · llamkaykuna wakichisqa',
                    ),
                    style: const TextStyle(color: Color(0xFF5B21B6)),
                  ),
                ),
              ),
            ],
            if (completed < 12 && (completed % 3) == 2) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEDD5),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  text(
                    '⚡ ¡Atención! La siguiente parada es difícil. ¡Prepárate!',
                    '⚡ Hamuq samanaqa sasam. Wakichikuy!',
                  ),
                  style: const TextStyle(color: Color(0xFF9A3412)),
                ),
              ),
            ],
          ],
        ),
      ),
      Expanded(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            controller: pathScroll,
            child: SizedBox(
              width: constraints.maxWidth,
              height: 1530,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(painter: _RouteScenery(completed)),
                  ),
                  for (final start in [0, 3, 6, 9, 12])
                    Positioned(
                      top: start == 0 ? 3 : 42.0 + start * 112 - 36,
                      left: start.isEven ? 10 : null,
                      right: start.isOdd ? 10 : null,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: start == 12
                              ? const Color(0xFFF59E0B)
                              : const Color(0xFF2563EB),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          child: Text(
                            start == 12
                                ? text('🏆 Desafío final', '🏆 Tukuy atipay')
                                : text(
                                    'Tramo ${start ~/ 3 + 1} · ${RouteNode.forGrade(grade)[start].area}',
                                    '${start ~/ 3 + 1} kaq t’aqa · ${areaLabel(RouteNode.forGrade(grade)[start].area, text)}',
                                  ),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 42.0 + completed.clamp(0, 11) * 112 + 128,
                    left: completed.clamp(0, 11).isEven ? 14 : null,
                    right: completed.clamp(0, 11).isOdd ? 14 : null,
                    child: InkWell(
                      onTap: openBonus,
                      borderRadius: BorderRadius.circular(40),
                      child: Column(
                        children: [
                          const CircleAvatar(
                            radius: 27,
                            backgroundColor: Color(0xFFEA580C),
                            child: Icon(
                              Icons.local_fire_department,
                              color: Colors.white,
                              size: 31,
                            ),
                          ),
                          Text(
                            text('Nuevo reto', 'Musuq atipay'),
                            style: const TextStyle(
                              color: Color(0xFF9A3412),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 42.0 + completed.clamp(0, 12) * 112 + 68,
                    left: completed.isOdd ? 12 : null,
                    right: completed.isEven ? 12 : null,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        child: Text(
                          completed == 0
                              ? text('¡EMPIEZA!', '¡QALLARIY!')
                              : text('¡CONTINÚA!', '¡PURIRIY!'),
                          style: const TextStyle(
                            color: Color(0xFF2563EB),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 2000),
                    curve: Curves.easeInOut,
                    top: 100.0 + completed.clamp(0, 12) * 112,
                    left: completed.isEven
                        ? constraints.maxWidth * .51
                        : constraints.maxWidth * .28,
                    child: const SizedBox(
                      width: 76,
                      height: 88,
                      child: CustomPaint(painter: _WalkingKawsayPainter()),
                    ),
                  ),
                  ...List.generate(13, (index) {
                    final right = index.isOdd;
                    final node = RouteNode.forGrade(grade)[index];
                    final unlocked = index <= completed;
                    return Positioned(
                      top: 42.0 + index * 112,
                      left: right ? null : constraints.maxWidth * .10,
                      right: right ? constraints.maxWidth * .10 : null,
                      child: SizedBox(
                        width: constraints.maxWidth * .38,
                        child: InkWell(
                          onTap: unlocked ? () => openNode(node) : null,
                          borderRadius: BorderRadius.circular(48),
                          child: Column(
                            children: [
                              Container(
                                width: 88,
                                height: 88,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: !unlocked
                                      ? const Color(0xFF94A3B8)
                                      : index == completed
                                      ? const Color(0xFF2563EB)
                                      : const Color(0xFF16A34A),
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 4,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x55000000),
                                      blurRadius: 7,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  !unlocked
                                      ? Icons.lock_outline
                                      : index < completed
                                      ? Icons.check
                                      : node.isFinal
                                      ? Icons.emoji_events
                                      : Icons.play_arrow,
                                  color: Colors.white,
                                  size: 38,
                                ),
                              ),
                              const SizedBox(height: 5),
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  color: const Color(0xDDFFFFFF),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 3,
                                  ),
                                  child: Text(
                                    node.isFinal
                                        ? text('Desafío final', 'Tukuy atipay')
                                        : routeNodeLabel(node, text),
                                    maxLines: node.isFinal ? 2 : 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: unlocked
                                          ? const Color(0xFF1D4ED8)
                                          : const Color(0xFF475569),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

class LessonResult {
  const LessonResult({
    required this.passed,
    required this.correct,
    required this.total,
    required this.stars,
  });
  final bool passed;
  final int correct, total, stars;
}

class LessonPage extends StatefulWidget {
  const LessonPage({
    super.key,
    required this.text,
    required this.node,
    required this.bank,
  });

  final LocalText text;
  final RouteNode node;
  final Future<CurriculumBank> bank;

  @override
  State<LessonPage> createState() => _LessonPageState();
}

class _LessonPageState extends State<LessonPage> {
  int current = 0;
  int? selected;
  bool revealed = false;
  bool finished = false;
  int correct = 0;

  void reset() => setState(() {
    current = 0;
    selected = null;
    revealed = false;
    finished = false;
    correct = 0;
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(routeNodeLabel(widget.node, widget.text))),
    body: FutureBuilder<CurriculumBank>(
      future: widget.bank,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text(
              widget.text(
                'No se pudo abrir el banco local.',
                'Tapukuykuna mana kichakunchu.',
              ),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final questions = snapshot.data!.questionsFor(widget.node);
        if (questions.isEmpty) {
          return Center(
            child: Text(
              widget.text(
                'Aún no hay preguntas para esta parada.',
                'Kaypi manaraq tapukuykuna kanchu.',
              ),
            ),
          );
        }
        final required = (questions.length - (widget.node.isFinal ? 2 : 1))
            .clamp(1, questions.length);
        final passed = correct >= required;
        final result = LessonResult(
          passed: passed,
          correct: correct,
          total: questions.length,
          stars: !passed
              ? 0
              : correct == questions.length
              ? 3
              : correct == questions.length - 1
              ? 2
              : 1,
        );
        if (finished) {
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Icon(Icons.emoji_events, size: 72, color: orange),
              const SizedBox(height: 12),
              Text(
                passed
                    ? widget.text('¡Parada superada!', '¡Kayta atiparqanki!')
                    : widget.text('Inténtalo otra vez', 'Wakmanta ruray'),
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                widget.text(
                  '$correct de ${questions.length} respuestas correctas',
                  '$correct / ${questions.length} allin kutichiykuna',
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: passed
                    ? () => Navigator.pop(context, result)
                    : reset,
                child: Text(
                  passed
                      ? widget.text('Volver a la Ruta', 'Ñanman kutiy')
                      : widget.text('Reintentar', 'Wakmanta ruray'),
                ),
              ),
              if (!passed)
                TextButton(
                  onPressed: () => Navigator.pop(context, result),
                  child: Text(widget.text('Volver a la Ruta', 'Ñanman kutiy')),
                ),
            ],
          );
        }
        final question = questions[current];
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              widget.text(
                'Pregunta ${current + 1} de ${questions.length}',
                'Tapukuy ${current + 1} / ${questions.length}',
              ),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: current / questions.length),
            const SizedBox(height: 20),
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    areaLabel(question.area, widget.text),
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    question.prompt,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            ),
            if (widget.text('', 'qu') == 'qu')
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text(
                  'Kay tapukuyqa castellano simillapi kachkan; quechuaman tikrayqa manaraq chiqaqchasqachu.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            const SizedBox(height: 16),
            for (var index = 0; index < question.options.length; index++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: OutlinedButton(
                  onPressed: revealed
                      ? null
                      : () => setState(() => selected = index),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: revealed && index == question.correctIndex
                        ? const Color(0xFF166534)
                        : selected == index
                        ? forest
                        : null,
                    foregroundColor:
                        selected == index ||
                            (revealed && index == question.correctIndex)
                        ? Colors.white
                        : null,
                    minimumSize: const Size.fromHeight(52),
                  ),
                  child: Text(question.options[index]),
                ),
              ),
            if (revealed) ...[
              const SizedBox(height: 8),
              Panel(
                child: Text(
                  '${selected == question.correctIndex ? widget.text('¡Correcto!', '¡Allinmi!') : widget.text('Respuesta correcta:', 'Allin kutichiy:')} ${question.options[question.correctIndex]}\n${question.explanation}',
                ),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: selected == null
                  ? null
                  : () => setState(() {
                      if (!revealed) {
                        if (selected == question.correctIndex) correct++;
                        revealed = true;
                      } else if (current + 1 == questions.length) {
                        finished = true;
                      } else {
                        current++;
                        selected = null;
                        revealed = false;
                      }
                    }),
              child: Text(
                revealed
                    ? current + 1 == questions.length
                          ? widget.text('Ver resultado', 'Rurasqata qhaway')
                          : widget.text('Continuar', 'Ñawpaqman')
                    : widget.text('Comprobar', 'Chiqaqchay'),
              ),
            ),
          ],
        );
      },
    ),
  );
}

class _WalkingKawsayPainter extends CustomPainter {
  const _WalkingKawsayPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    final outline = Paint()
      ..color = const Color(0xFF4A2E1B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeJoin = StrokeJoin.round;
    final wool = Paint()..color = const Color(0xFFFFF7E8);
    final cream = Paint()..color = const Color(0xFFFFFDF8);
    final red = Paint()..color = const Color(0xFFDC2626);
    final amber = Paint()..color = const Color(0xFFF59E0B);

    canvas.drawOval(
      const Rect.fromLTWH(15, 91, 75, 7),
      Paint()..color = const Color(0x441E293B),
    );
    for (final x in [30.0, 47.0, 66.0, 80.0]) {
      final leg = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, 73, 10, 19),
        const Radius.circular(4),
      );
      canvas.drawRRect(leg, wool);
      canvas.drawRRect(leg, outline);
    }
    final tail = Path()
      ..moveTo(80, 51)
      ..quadraticBezierTo(96, 43, 91, 64)
      ..quadraticBezierTo(88, 69, 83, 64)
      ..close();
    canvas.drawPath(tail, wool);
    canvas.drawPath(tail, outline);
    final body = RRect.fromRectAndRadius(
      const Rect.fromLTWH(25, 50, 65, 32),
      const Radius.circular(15),
    );
    canvas.drawRRect(body, wool);
    canvas.drawRRect(body, outline);
    final neck = RRect.fromRectAndRadius(
      const Rect.fromLTWH(18, 24, 20, 51),
      const Radius.circular(9),
    );
    canvas.drawRRect(neck, wool);
    canvas.drawRRect(neck, outline);
    final blanket = RRect.fromRectAndRadius(
      const Rect.fromLTWH(53, 52, 25, 20),
      const Radius.circular(3),
    );
    canvas.drawRRect(blanket, red);
    canvas.drawRRect(blanket, outline);
    for (final y in [57.0, 64.0, 69.0]) {
      canvas.drawLine(
        Offset(55, y),
        Offset(77, y),
        Paint()
          ..color = const Color(0xFFFBBF24)
          ..strokeWidth = 2,
      );
    }
    final earLeft = Path()
      ..moveTo(15, 21)
      ..quadraticBezierTo(9, 1, 21, 8)
      ..lineTo(27, 22)
      ..close();
    final earRight = Path()
      ..moveTo(30, 21)
      ..quadraticBezierTo(37, 1, 42, 10)
      ..lineTo(39, 27)
      ..close();
    for (final ear in [earLeft, earRight]) {
      canvas.drawPath(ear, wool);
      canvas.drawPath(ear, outline);
    }
    canvas.drawOval(const Rect.fromLTWH(10, 19, 37, 34), wool);
    canvas.drawOval(const Rect.fromLTWH(10, 19, 37, 34), outline);
    canvas.drawOval(const Rect.fromLTWH(9, 38, 34, 20), cream);
    canvas.drawOval(const Rect.fromLTWH(9, 38, 34, 20), outline);
    canvas.drawCircle(
      const Offset(20, 37),
      2,
      Paint()..color = const Color(0xFF1E1108),
    );
    canvas.drawCircle(
      const Offset(35, 37),
      2,
      Paint()..color = const Color(0xFF1E1108),
    );
    canvas.drawOval(
      const Rect.fromLTWH(25, 45, 6, 4),
      Paint()..color = const Color(0xFF9F4D3A),
    );
    final hat = Path()
      ..moveTo(10, 28)
      ..quadraticBezierTo(11, 10, 28, 10)
      ..quadraticBezierTo(44, 10, 45, 28)
      ..close();
    canvas.drawPath(hat, red);
    canvas.drawPath(hat, outline);
    canvas.drawLine(
      const Offset(10, 28),
      const Offset(45, 28),
      Paint()
        ..color = const Color(0xFFFBBF24)
        ..strokeWidth = 4,
    );
    canvas.drawCircle(const Offset(28, 10), 4, amber);
    canvas.drawArc(
      const Rect.fromLTWH(16, 47, 18, 10),
      0,
      3.14,
      false,
      Paint()
        ..color = const Color(0xFF9F4D3A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    canvas.drawLine(
      const Offset(20, 55),
      const Offset(38, 55),
      Paint()
        ..color = amber.color
        ..strokeWidth = 6,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _WalkingKawsayPainter oldDelegate) => false;
}

class _RouteScenery extends CustomPainter {
  const _RouteScenery(this.completed);
  final int completed;

  @override
  void paint(Canvas canvas, Size size) {
    final background = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFBAE6FD), Color(0xFFE0F2FE), Color(0xFFDCFCE7)],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, background);
    final mountains = Path()
      ..moveTo(0, 170)
      ..lineTo(size.width * .13, 88)
      ..lineTo(size.width * .24, 155)
      ..lineTo(size.width * .42, 65)
      ..lineTo(size.width * .62, 170)
      ..lineTo(size.width * .83, 105)
      ..lineTo(size.width, 178)
      ..close();
    canvas.drawPath(mountains, Paint()..color = const Color(0xFFB7EFE8));
    final snow = Path()
      ..moveTo(size.width * .34, 105)
      ..lineTo(size.width * .42, 65)
      ..lineTo(size.width * .50, 108)
      ..lineTo(size.width * .45, 99)
      ..lineTo(size.width * .41, 108)
      ..lineTo(size.width * .38, 97)
      ..close();
    canvas.drawPath(snow, Paint()..color = const Color(0xFFF8FAFC));
    final hills = Path()
      ..moveTo(0, 150)
      ..quadraticBezierTo(size.width * .3, 70, size.width * .55, 180)
      ..quadraticBezierTo(size.width * .8, 110, size.width, 170)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(hills, Paint()..color = const Color(0xFF86EFAC));
    for (var i = 0; i < 13; i++) {
      final y = 235.0 + i * 112;
      final x = i.isEven ? size.width * .93 : size.width * .07;
      canvas.drawRect(
        Rect.fromCenter(center: Offset(x, y + 12), width: 6, height: 27),
        Paint()..color = const Color(0xFF8B5E3C),
      );
      final crown = Path()
        ..moveTo(x, y - 15)
        ..lineTo(x - 17, y + 10)
        ..lineTo(x + 17, y + 10)
        ..close();
      canvas.drawPath(crown, Paint()..color = const Color(0xFF16A34A));
    }
    canvas.drawCircle(
      Offset(size.width - 55, 65),
      28,
      Paint()..color = const Color(0xFFFBBF24),
    );
    final road = Path()..moveTo(size.width * .28, 80);
    for (var i = 0; i < 13; i++) {
      final x = i.isEven ? size.width * .72 : size.width * .28;
      road.quadraticBezierTo(
        i.isEven ? size.width * .1 : size.width * .9,
        140.0 + i * 112,
        x,
        175.0 + i * 112,
      );
    }
    canvas.drawPath(
      road,
      Paint()
        ..color = const Color(0xFFD6C3A3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 37
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      road,
      Paint()
        ..color = const Color(0xFFE9DCC6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 29
        ..strokeCap = StrokeCap.round,
    );
    for (final metric in road.computeMetrics()) {
      for (var distance = 0.0; distance < metric.length; distance += 22) {
        canvas.drawPath(
          metric.extractPath(distance, (distance + 8).clamp(0, metric.length)),
          Paint()
            ..color = const Color(0xCCFFFFFF)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5
            ..strokeCap = StrokeCap.round,
        );
      }
    }
    final current = completed.clamp(0, 11);
    final left = current.isEven;
    canvas.drawLine(
      Offset(size.width * (left ? .29 : .71), 86.0 + current * 112),
      Offset(left ? 41 : size.width - 41, 199.0 + current * 112),
      Paint()
        ..color = const Color(0xFFEA580C)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _RouteScenery oldDelegate) =>
      oldDelegate.completed != completed;
}

class TutorPage extends StatefulWidget {
  const TutorPage({
    super.key,
    required this.text,
    required this.localAi,
    required this.messages,
    required this.onMessage,
    required this.onClearChat,
    this.profileId = 'default',
    required this.openModelSetup,
    required this.voiceEnabled,
    this.school,
  });
  final LocalText text;
  final LocalAi localAi;
  final School? school;
  final List<(String, String)> messages;
  final ValueChanged<(String, String)> onMessage;
  final VoidCallback onClearChat;
  final String profileId;
  final VoidCallback openModelSetup;
  final bool voiceEnabled;

  @override
  State<TutorPage> createState() => _TutorPageState();
}

class _TutorPageState extends State<TutorPage> {
  final input = TextEditingController();
  final messagesScroll = ScrollController();
  String subject = 'Matemática';
  static int nextConversation = 0;
  late String conversationId;

  void startConversation() {
    conversationId =
        '${widget.profileId}:${DateTime.now().microsecondsSinceEpoch}:${nextConversation++}';
  }

  bool working = false;
  String? error;
  bool? modelUsed;
  /// La respuesta la calculo la app (cuenta exacta o dato sin respaldo), no el modelo.
  bool exactAnswer = false;
  Map<String, dynamic>? modelStatus;

  Future<void> refreshModelStatus() async {
    try {
      final status = await widget.localAi.modelStatus();
      if (mounted) setState(() => modelStatus = status);
    } catch (error) {
      debugPrint('Could not check local model: $error');
    }
  }

  void scrollToLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !messagesScroll.hasClients) return;
      messagesScroll.animateTo(
        messagesScroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void initState() {
    super.initState();
    startConversation();
    refreshModelStatus();
    if (widget.messages.isNotEmpty) scrollToLatest();
  }

  Future<void> send() async {
    final question = input.text.trim();
    if (question.isEmpty || working) return;
    final school = widget.school;
    if (school == null) {
      setState(
        () => error = widget.text(
          'Selecciona tu colegio en Inicio.',
          'Qallariypi yachaywasiykita akllay.',
        ),
      );
      return;
    }
    setState(() {
      input.clear();
      working = true;
      error = null;
    });
    widget.onMessage(('student', question));
    scrollToLatest();
    try {
      final reply = await widget.localAi.askTutor(
        school: school,
        subject: subject,
        question: question,
        conversationId: conversationId,
      );
      if (!mounted) return;
      setState(() {
        modelUsed = reply['modelUsed'] == true;
        exactAnswer = reply['exact'] == true;
      });
      widget.onMessage(('tutor', reply['text'] as String? ?? ''));
      scrollToLatest();
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => working = false);
    }
  }

  @override
  void dispose() {
    input.dispose();
    messagesScroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Panel(
        child: Row(
          children: [
            const Mascot(size: 76),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.text(
                      'Tutor $subject • ${widget.school?.district ?? 'Rural'}',
                      'Yachachiq ${areaLabel(subject, widget.text)} • ${widget.school?.district ?? 'Ayllu'}',
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(
                      context,
                    ).textTheme.titleMedium?.copyWith(color: mint),
                  ),
                  Text(
                    widget.text(
                      'Pregúntame sobre $subject',
                      '${areaLabel(subject, widget.text)} yachaymanta tapukuway',
                    ),
                  ),
                ],
              ),
            ),
            if (widget.messages.isNotEmpty)
              IconButton(
                tooltip: widget.text('Nueva conversación', 'Musuq rimanakuy'),
                onPressed: working
                    ? null
                    : () {
                        widget.onClearChat();
                        startConversation();
                        setState(() {
                          modelUsed = null;
                          exactAnswer = false;
                          error = null;
                        });
                      },
                icon: const Icon(Icons.delete_sweep_outlined),
              ),
          ],
        ),
      ),
      Card(
        color: const Color(0xFFFFF7ED),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              const Icon(Icons.info_outline, color: Color(0xFFEA580C)),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      modelStatus?['present'] == true &&
                              modelStatus?['supported'] == true
                          ? widget.text(
                              'Gemma en el teléfono',
                              'Gemma telefonopi kachkan',
                            )
                          : widget.text(
                              'Kawsay está en modo básico',
                              'Gemma mana kachkan',
                            ),
                      style: const TextStyle(
                        color: Color(0xFF9A3412),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      widget.text(
                        exactAnswer
                            ? 'Respuesta calculada por WasiTutor, sin IA.'
                            : modelUsed == true
                            ? 'Esta respuesta vino de Gemma local.'
                            : modelUsed == false
                            ? 'Respuesta básica sin IA.'
                            : modelStatus?['present'] == true &&
                                  modelStatus?['supported'] == true
                            ? 'El modelo se comprobará al enviar una pregunta.'
                            : 'Carga Gemma para respuestas de IA.',
                        exactAnswer
                            ? 'Kay kutichiytaqa WasiTutormi yuparqa.'
                            : modelUsed == true
                            ? 'Kay kutichiyqa kaypi Gemmamanta hamun.'
                            : modelUsed == false
                            ? 'Kay kutichiyqa mana Gemmawan ruwasqachu.'
                            : modelStatus?['present'] == true &&
                                  modelStatus?['supported'] == true
                            ? 'Tapukuyta apachispa modelo qhawasqa kanqa.'
                            : 'AI kutichiykunapaq Gemmata apamuy.',
                      ),
                      style: const TextStyle(
                        color: Color(0xFF7C2D12),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: widget.openModelSetup,
                child: Text(
                  widget.text('Cargar cerebro', 'Gemma apamuy'),
                  style: const TextStyle(
                    color: Color(0xFFEA580C),
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      SizedBox(
        height: 50,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          children:
              const [
                ('Matemática', 'Yupay'),
                ('Ciencia', 'Yachay kamay'),
                ('Comunicación', 'Rimay'),
                ('Personal Social', 'Ayllu kawsay'),
              ].map((area) {
                return Padding(
                  padding: const EdgeInsets.only(right: 7),
                  child: FilterChip(
                    label: Text(widget.text(area.$1, area.$2)),
                    selected: subject == area.$1,
                    onSelected: (_) => setState(() => subject = area.$1),
                  ),
                );
              }).toList(),
        ),
      ),
      Expanded(
        child: ListView(
          controller: messagesScroll,
          padding: const EdgeInsets.all(12),
          children: [
            if (widget.messages.isEmpty)
              Card(
                color: Theme.of(context).colorScheme.secondaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.text(
                          '¡Allillanchu! Soy Kawsay',
                          '¡Allillanchu! Kawsaymi kani',
                        ),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.text(
                          'Pregúntame sobre $subject. Adapto los ejemplos a ${widget.school?.name ?? 'tu colegio'} sin internet.',
                          '${areaLabel(subject, widget.text)} yachaymanta tapukuway.',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ...widget.messages.map(
              (message) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        message.$1 == 'student'
                            ? widget.text('Tú', 'Qam')
                            : 'Kawsay',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(message.$2),
                      if (message.$1 == 'tutor' && widget.voiceEnabled)
                        IconButton(
                          tooltip: widget.text(
                            'Escuchar en español',
                            'Castellanopi uyarikuy',
                          ),
                          onPressed: () => widget.localAi.speak(message.$2),
                          icon: const Icon(Icons.volume_up),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            if (working) const Center(child: CircularProgressIndicator()),
            if (error != null)
              Text(
                error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      ),
      if (widget.text('', 'qu') != 'qu')
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children:
                [
                      'Área de una chacra de 12m × 8m',
                      '¿Cómo funcionan los paneles solares?',
                      'Explícamelo en Quechua',
                    ]
                    .map(
                      (prompt) => Padding(
                        padding: const EdgeInsets.only(right: 7),
                        child: ActionChip(
                          label: Text(prompt),
                          onPressed: () => input.text = prompt,
                        ),
                      ),
                    )
                    .toList(),
          ),
        ),
      Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: input,
                decoration: InputDecoration(
                  hintText: widget.text(
                    'Escribe tu pregunta',
                    'Tapukuyniykita qillqay',
                  ),
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: working ? null : send,
              icon: const Icon(Icons.send),
            ),
          ],
        ),
      ),
    ],
  );
}

class _PracticeChip extends StatelessWidget {
  const _PracticeChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final Widget label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) => FilterChip(
    label: label,
    selected: selected,
    onSelected: (_) => onSelected(),
    showCheckmark: false,
    selectedColor: const Color(0xFF8B3D12),
    backgroundColor: Colors.transparent,
    side: BorderSide(
      color: selected ? const Color(0xFF8B3D12) : forest,
      width: 1.2,
    ),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    labelStyle: TextStyle(
      color: selected ? const Color(0xFFFFF3C4) : mint,
      fontWeight: FontWeight.w600,
    ),
  );
}

class ChallengesPage extends StatefulWidget {
  const ChallengesPage({
    super.key,
    required this.text,
    required this.initialGrade,
    required this.bank,
    required this.onAnswer,
    required this.points,
    this.schoolName,
  });
  final LocalText text;
  final int initialGrade;
  final Future<CurriculumBank> bank;
  final ValueChanged<bool> onAnswer;
  final int points;
  final String? schoolName;

  @override
  State<ChallengesPage> createState() => _ChallengesPageState();
}

class _ChallengesPageState extends State<ChallengesPage> {
  String subject = routeAreas.first;
  late int practiceGrade = widget.initialGrade;
  int? difficulty;
  int current = 0;
  int? selected;
  int round = 0;
  final List<bool> outcomes = [];

  void resetQuestions() => setState(() {
    current = 0;
    selected = null;
    round++;
    outcomes.clear();
  });

  void selectSubject(String value) => setState(() {
    subject = value;
    current = 0;
    selected = null;
    round = 0;
    outcomes.clear();
  });

  void selectGrade(int value) => setState(() {
    practiceGrade = value;
    current = 0;
    selected = null;
    round = 0;
    outcomes.clear();
  });

  void selectDifficulty(int? value) => setState(() {
    difficulty = value;
    current = 0;
    selected = null;
    round = 0;
    outcomes.clear();
  });

  @override
  Widget build(BuildContext context) => FutureBuilder<CurriculumBank>(
    future: widget.bank,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Center(
          child: Text(
            widget.text(
              'No se pudo abrir el banco local.',
              'Tapukuykuna mana kichakunchu.',
            ),
          ),
        );
      }
      if (!snapshot.hasData) {
        return const Center(child: CircularProgressIndicator());
      }
      final questions = snapshot.data!.practiceQuestions(
        grade: practiceGrade,
        area: subject,
        difficulty: difficulty,
        round: round,
      );
      // Al agotar la seleccion ya no se vuelve a la primera pregunta en
      // silencio: se muestra el resumen de la practica.
      final allAnswered = questions.isNotEmpty && current >= questions.length;
      final question = questions.isEmpty || allAnswered
          ? null
          : questions[current];
      final labels = [
        widget.text('Todas', 'Llapan'),
        widget.text('Fácil', 'Mana sasa'),
        widget.text('Media', 'Chawpi'),
        widget.text('Difícil', 'Sasa'),
      ];
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.text('Retos', 'Atipaykuna'),
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(color: mint, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      widget.schoolName ??
                          widget.text(
                            'Practica sin internet',
                            'Mana internetwan yachay',
                          ),
                    ),
                  ],
                ),
              ),
              Chip(
                backgroundColor: const Color(0xFF8B3D12),
                side: BorderSide.none,
                label: Text(
                  widget.text(
                    '★ ${widget.points} pts',
                    '★ ${widget.points} yupaykuna',
                  ),
                  style: const TextStyle(
                    color: Color(0xFFFFD166),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final area in routeAreas)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _PracticeChip(
                      label: Text(areaLabel(area, widget.text)),
                      selected: subject == area,
                      onSelected: () => selectSubject(area),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (var grade = 1; grade <= 6; grade++)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _PracticeChip(
                      label: Text('$grade° ${widget.text('grado', 'ñiqi')}'),
                      selected: practiceGrade == grade,
                      onSelected: () => selectGrade(grade),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (var tier = 0; tier < labels.length; tier++)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _PracticeChip(
                      label: Text(
                        tier == 0
                            ? labels[tier]
                            : '${List.filled(tier, '★').join()} ${labels[tier]}',
                      ),
                      selected: difficulty == (tier == 0 ? null : tier),
                      onSelected: () =>
                          selectDifficulty(tier == 0 ? null : tier),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (questions.isEmpty)
            Panel(
              child: Text(
                widget.text(
                  'Aún no hay preguntas para esta selección.',
                  'Kaypi manaraq tapukuykuna kanchu.',
                ),
              ),
            )
          else if (question == null)
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.verified, color: mint, size: 30),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          widget.text(
                            '¡Terminaste esta práctica!',
                            '¡Kay yachayta tukurqanki!',
                          ),
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(color: mint),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.text(
                      'Respondiste ${outcomes.length} preguntas de ${areaLabel(subject, widget.text)} en $practiceGrade° grado y acertaste ${outcomes.where((hit) => hit).length}.',
                      '${outcomes.length} tapukuykunata kutichirqanki, ${outcomes.where((hit) => hit).length} allinmi.',
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: resetQuestions,
                    child: Text(
                      widget.text(
                        'Repasar estas preguntas',
                        'Wakmanta yachay',
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.text(
                      'O elige otro curso, grado o dificultad arriba para seguir practicando.',
                      'Huk yachayta, ñiqita utaq sasa kayninta akllaspa yachachkay.',
                    ),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            )
          else ...[
            if (question.difficulty >= 3 && selected == null)
              Card(
                color: const Color(0xFFFFEDD5),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.local_fire_department,
                        color: Color(0xFFEA580C),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          widget.text(
                            '¡Reto difícil! Tómate tu tiempo.',
                            '¡Sasa atipay! Allinta yuyay.',
                          ),
                          style: const TextStyle(
                            color: Color(0xFF9A3412),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.text(
                      'Pregunta ${current + 1} de ${questions.length}',
                      'Tapukuy ${current + 1} / ${questions.length}',
                    ),
                    style: Theme.of(
                      context,
                    ).textTheme.titleMedium?.copyWith(color: mint),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      for (var step = 0; step < questions.length; step++)
                        Expanded(
                          child: Container(
                            height: questions.length > 8 ? 7 : 9,
                            margin: EdgeInsets.only(
                              right: questions.length > 8 ? 2 : 5,
                            ),
                            decoration: BoxDecoration(
                              color: step < outcomes.length
                                  ? outcomes[step]
                                        ? const Color(0xFF16A34A)
                                        : const Color(0xFF9A3412)
                                  : step == current
                                  ? mint
                                  : const Color(0xFF183327),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 8,
                    children: [
                      Chip(
                        backgroundColor: const Color(0xFF132B40),
                        side: BorderSide.none,
                        label: Text(
                          areaLabel(question.area, widget.text),
                          style: const TextStyle(color: Color(0xFF3B82F6)),
                        ),
                      ),
                      Chip(
                        backgroundColor: const Color(0xFF0E3320),
                        side: BorderSide.none,
                        label: Text(
                          '★ ${labels[question.difficulty.clamp(1, 3)]}',
                          style: const TextStyle(color: Color(0xFF22C55E)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    question.prompt,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  if (widget.text('', 'qu') == 'qu') ...[
                    const SizedBox(height: 8),
                    Text(
                      'Kay tapukuyqa castellano simillapi kachkan; quechuaman tikrayqa manaraq chiqaqchasqachu.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                  const SizedBox(height: 16),
                  for (var index = 0; index < question.options.length; index++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: OutlinedButton(
                        onPressed: selected == null
                            ? () => setState(() {
                                selected = index;
                                outcomes.add(index == question.correctIndex);
                                widget.onAnswer(index == question.correctIndex);
                              })
                            : null,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(62),
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          side: const BorderSide(
                            color: Color(0xFF276749),
                            width: 1.5,
                          ),
                          backgroundColor: selected == null
                              ? null
                              : index == question.correctIndex
                              ? const Color(0xFF166534)
                              : selected == index
                              ? const Color(0xFF9A3412)
                              : null,
                          foregroundColor:
                              selected != null &&
                                  (selected == index ||
                                      index == question.correctIndex)
                              ? Colors.white
                              : null,
                          disabledForegroundColor:
                              selected != null &&
                                  (selected == index ||
                                      index == question.correctIndex)
                              ? Colors.white
                              : null,
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundColor: const Color(0xFF183327),
                              child: Text(
                                String.fromCharCode(65 + index),
                                style: const TextStyle(color: mint),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                question.options[index],
                                textAlign: TextAlign.left,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (selected != null) ...[
                    Panel(
                      child: Text(
                        '${selected == question.correctIndex ? widget.text('¡Correcto!', '¡Allinmi!') : widget.text('Respuesta correcta:', 'Allin kutichiy:')} ${question.options[question.correctIndex]}\n${question.explanation}',
                      ),
                    ),
                    const SizedBox(height: 10),
                    FilledButton(
                      onPressed: () => setState(() {
                        current++;
                        selected = null;
                      }),
                      child: Text(
                        current + 1 == questions.length
                            ? widget.text('Ver resultado', 'Tukusqata rikuy')
                            : widget.text(
                                'Siguiente pregunta',
                                'Hamuq tapukuy',
                              ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      );
    },
  );
}

class SchoolPickerPage extends StatefulWidget {
  const SchoolPickerPage({super.key, required this.text});

  final LocalText text;

  @override
  State<SchoolPickerPage> createState() => _SchoolPickerPageState();
}

class _SchoolPickerPageState extends State<SchoolPickerPage> {
  late final Future<List<School>> schools = School.loadDemoSchools();
  String query = '';
  String? department;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.text('Elegir colegio', 'Yachay wasita akllay')),
    ),
    body: FutureBuilder<List<School>>(
      future: schools,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text(
              widget.text(
                'No se pudo abrir la lista local de colegios.',
                'Yachay wasikunapa sutinkunata mana kichayta atikunchu.',
              ),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final all = snapshot.data!;
        final departments = all.map((s) => s.department).toSet().toList()
          ..sort();
        final term = query.trim().toLowerCase();
        final filtered = all.where((school) {
          if (department != null && school.department != department) {
            return false;
          }
          if (term.isEmpty) return true;
          return [
            school.name,
            school.ugel,
            school.department,
            school.district,
            school.language,
          ].any((value) => value.toLowerCase().contains(term));
        }).toList();
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              widget.text(
                'Colegios de ejemplo incluidos sin internet',
                'Mana internetwan kachkaq rikuchiy yachay wasikuna',
              ),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            TextField(
              onChanged: (value) => setState(() => query = value),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                labelText: widget.text(
                  'Buscar colegio, UGEL, distrito o lengua',
                  'Yachay wasita, UGELta, llaqtata utaq simita maskay',
                ),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  FilterChip(
                    label: Text(widget.text('Todos', 'Llapallan')),
                    selected: department == null,
                    onSelected: (_) => setState(() => department = null),
                  ),
                  for (final name in departments) ...[
                    const SizedBox(width: 6),
                    FilterChip(
                      label: Text(name),
                      selected: department == name,
                      onSelected: (_) => setState(() => department = name),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            if (filtered.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  widget.text('No hay resultados.', 'Mana tarisqachu.'),
                ),
              ),
            for (final school in filtered)
              Card(
                child: ListTile(
                  title: Text(school.name),
                  subtitle: Text(
                    '${school.district} • ${school.ugel} • ${school.students} ${widget.text('alumnos', 'yachaqkuna')}\n${school.language} • ${school.connectivity}',
                  ),
                  isThreeLine: true,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.pop(context, school),
                ),
              ),
          ],
        );
      },
    ),
  );
}

class OfflinePackagePage extends StatefulWidget {
  const OfflinePackagePage({
    super.key,
    required this.text,
    required this.back,
    required this.localAi,
  });

  final LocalText text;
  final VoidCallback back;
  final LocalAi localAi;

  @override
  State<OfflinePackagePage> createState() => _OfflinePackagePageState();
}

class _OfflinePackagePageState extends State<OfflinePackagePage> {
  late Future<Map<String, dynamic>> status = widget.localAi.modelStatus();
  String? error;

  Future<void> import() async {
    try {
      final selected = await widget.localAi.importModel();
      if (mounted && selected != null) {
        setState(() {
          status = widget.localAi.modelStatus();
          error = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Map<String, dynamic>>(
    future: status,
    builder: (context, snapshot) {
      final model = snapshot.data;
      final present = model?['present'] == true;
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          Row(
            children: [
              IconButton(
                onPressed: widget.back,
                icon: const Icon(Icons.arrow_back),
                tooltip: widget.text('Volver', 'Kutiy'),
              ),
              Expanded(
                child: Text(
                  widget.text('Paquete offline', 'Mana internetwan apana'),
                  style: Theme.of(context).textTheme.headlineSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.smart_toy_outlined, color: mint),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        widget.text(
                          'Cerebro de WasiTutor',
                          'WasiTutorpa yuyaynin',
                        ),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    Chip(
                      label: Text(
                        present
                            ? widget.text('Modelo cargado', 'Modelo kachkan')
                            : widget.text('Sin modelo', 'Mana modeloyuq'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  present
                      ? '${model?['name']} · ${((model?['bytes'] as int? ?? 0) / 1048576).toStringAsFixed(1)} MB'
                      : widget.text(
                          'Selecciona un archivo .task guardado en el teléfono para usar Gemma sin internet.',
                          'Telefonopi .task modelo akllay mana internetwan llamkananpaq.',
                        ),
                ),
                if (present && model?['supported'] != true)
                  const Text(
                    'Este archivo requiere un motor diferente; Gemma no puede ejecutarlo aquí.',
                  ),
                if (error != null)
                  Text(
                    error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: import,
                  icon: const Icon(Icons.upload_file),
                  label: Text(
                    widget.text(
                      'Cargar modelo (.task)',
                      'Modelo (.task) apamuy',
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.text('Contenido disponible', 'Kachkaq yachaykuna'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  widget.text(
                    'Las pantallas y ejemplos de la vista previa están incluidos en la app.',
                    'Qhawariypa pantallankuna, hinallataq rikuchiykunapas kay apppi kachkan.',
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    },
  );
}

class ReadingPage extends StatefulWidget {
  const ReadingPage({
    super.key,
    required this.text,
    required this.back,
    required this.localAi,
    required this.voiceEnabled,
    this.school,
  });
  final LocalText text;
  final VoidCallback back;
  final LocalAi localAi;
  final bool voiceEnabled;
  final School? school;

  @override
  State<ReadingPage> createState() => _ReadingPageState();
}

class _ReadingPageState extends State<ReadingPage> {
  Map<String, dynamic>? summary;
  bool working = false;
  String? error;
  final title = TextEditingController(
    text: 'El viaje de Kawsay y la semilla dorada',
  );
  final reading = TextEditingController(
    text:
        'En lo alto de Ausangate, la pequeña llama Kawsay encontró una semilla de quinua que brillaba con la luz del Inti. '
        'Junto a los estudiantes de la comunidad midieron un surco de 4 metros de largo por 2 metros de ancho para sembrarla con agua limpia. '
        'Al calcular los 8 metros cuadrados exactos del biohuerto escolar, comprendieron que el Ayni y las matemáticas fortalecen la cosecha.',
  );

  Future<void> summarize() async {
    if (working) return;
    final school = widget.school;
    if (school == null) {
      setState(
        () => error = widget.text(
          'Selecciona tu colegio en Inicio.',
          'Qallariypi yachaywasiykita akllay.',
        ),
      );
      return;
    }
    if (reading.text.trim().isEmpty) {
      setState(
        () => error = widget.text(
          'Escribe una lectura.',
          'Ñawinchana qillqata qillqay.',
        ),
      );
      return;
    }
    setState(() {
      working = true;
      error = null;
    });
    try {
      final result = await widget.localAi.summarizeReading(
        school: school,
        title: title.text,
        text: reading.text,
      );
      if (mounted) setState(() => summary = result);
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => working = false);
    }
  }

  @override
  void dispose() {
    title.dispose();
    reading.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      Row(
        children: [
          IconButton(
            onPressed: widget.back,
            icon: const Icon(Icons.arrow_back),
          ),
          Expanded(
            child: Text(
              widget.text('Lecturas', 'Ñawinchaykuna'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
        ],
      ),
      Text(
        widget.text(
          'Pega un texto del cole y Kawsay te cuenta las ideas principales y explica las palabras difíciles.',
          'Kawsay yanapasunki yachayta hamutaypi.',
        ),
      ),
      const SizedBox(height: 12),
      Wrap(
        spacing: 8,
        children: [
          ActionChip(
            label: const Text('Semilla de Quinua (Cusco)'),
            onPressed: () => setState(() {
              title.text = 'El viaje de Kawsay y la semilla dorada';
              reading.text =
                  'En lo alto de Ausangate, la pequeña llama Kawsay encontró una semilla de quinua que brillaba con la luz del Inti. '
                  'Junto a los estudiantes de la comunidad midieron un surco de 4 metros de largo por 2 metros de ancho para sembrarla con agua limpia. '
                  'Al calcular los 8 metros cuadrados exactos del biohuerto escolar, comprendieron que el Ayni y las matemáticas fortalecen la cosecha.';
            }),
          ),
          ActionChip(
            label: const Text('Estrellas del Titicaca (Puno)'),
            onPressed: () => setState(() {
              title.text = 'Las estrellas sobre el Lago Titicaca';
              reading.text =
                  'A orillas del lago navegable más alto del mundo, Elena observaba cómo brillaban las estrellas sobre los totorales mientras repasaba fracciones. '
                  'Con ayuda de Kawsay dividió una balsa de totora en 6 partes iguales para calcular cuánto peso podía transportar con seguridad hasta la isla.';
            }),
          ),
        ],
      ),
      const SizedBox(height: 12),
      TextField(
        controller: title,
        decoration: InputDecoration(
          labelText: widget.text('Título de la lectura', 'Ñawinchaypa sutin'),
          border: const OutlineInputBorder(),
        ),
      ),
      const SizedBox(height: 12),
      TextField(
        controller: reading,
        minLines: 5,
        maxLines: 9,
        decoration: InputDecoration(
          labelText: widget.text(
            'Texto escolar para resumir',
            'Ñawinchana qillqa',
          ),
          border: const OutlineInputBorder(),
        ),
      ),
      const SizedBox(height: 12),
      FilledButton.icon(
        onPressed: working ? null : summarize,
        icon: const Icon(Icons.auto_stories),
        label: Text(widget.text('Resumir con Kawsay', 'Kawsaywan pisiyachiy')),
      ),
      const SizedBox(height: 12),
      if (working) const Center(child: CircularProgressIndicator()),
      if (error != null)
        Text(
          error!,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      if (summary != null)
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      summary!['title'] as String? ?? '',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  if (widget.voiceEnabled)
                    TextButton.icon(
                      onPressed: () => widget.localAi.speak(
                        '${summary!['title']}. ${summary!['bullets']}',
                      ),
                      icon: const Icon(Icons.volume_up),
                      label: Text(widget.text('Oír', 'Uyariy')),
                    ),
                ],
              ),
              Text(summary!['bullets'] as String? ?? ''),
              const SizedBox(height: 8),
              Card(
                color: Theme.of(context).colorScheme.secondaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    '${widget.text('Palabras nuevas', 'Musuq simikuna')}\n${summary!['glossary'] as String? ?? ''}',
                  ),
                ),
              ),
              Text(
                summary!['modelUsed'] == true
                    ? 'Gemma local'
                    : 'Resumen básico sin Gemma',
              ),
            ],
          ),
        ),
    ],
  );
}
