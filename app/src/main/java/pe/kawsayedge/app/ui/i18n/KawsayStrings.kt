package pe.kawsayedge.app.ui.i18n

import androidx.compose.runtime.staticCompositionLocalOf

/** Idioma de la interfaz. El contenido de las preguntas sigue en español. */
enum class AppLanguage(val code: String, val label: String, val short: String) {
    ES("es", "Español", "ES"),
    QU("qu", "Runasimi (quechua)", "QU");

    companion object {
        fun fromCode(code: String?): AppLanguage = entries.firstOrNull { it.code == code } ?: ES
    }
}

/**
 * Textos de la interfaz en español y en quechua sureño (Cusco-Collao).
 * Para corregir o adaptar una palabra a tu comunidad, cambia solo [QuechuaStrings].
 * Recomendado: que un docente de Educación Intercultural Bilingüe revise estas traducciones.
 */
data class KawsayStrings(
    // Barra inferior
    val tabHome: String,
    val tabRoute: String,
    val tabTutor: String,
    val tabChallenges: String,
    // Barra superior
    val appSubtitle: String,
    val languageTitle: String,
    // Inicio
    val heroGreeting: String,
    val heroText: String,
    val askKawsay: String,
    val challenges: String,
    val chooseSchool: String,
    val yourRoute: (grade: Int) -> String,
    val routeStop: (current: Int, total: Int) -> String,
    val routeDoneShort: String,
    val readingsTitle: String,
    val readingsText: String,
    // Ruta
    val routeTitle: (grade: Int) -> String,
    val routeHint: (current: Int, total: Int) -> String,
    val routeComplete: String,
    val start: String,
    val unit: (n: Int) -> String,
    val finalChallenge: String,
    val lockedMessage: String,
    // Lección
    val check: String,
    val continueText: String,
    val seeResult: String,
    val question: (n: Int, total: Int) -> String,
    val correctTitles: List<String>,
    val wrongTitle: String,
    val correctAnswerIs: String,
    val stopPassed: String,
    val gradePassed: String,
    val almost: String,
    val correctCount: (ok: Int, total: Int) -> String,
    val needCorrect: (n: Int) -> String,
    val keepGoing: String,
    val tryAgain: String,
    val backToRoute: String,
    val hardComingTitle: String,
    val hardComingText: String,
    val hardComingButton: String,
    /** Nombre del nivel: 1 fácil, 2 media, 3 difícil. */
    val difficulty: (level: Int) -> String,
    // Tutor
    val tutorPlaceholder: String,
    val tutorThinking: String,
    val tutorTalking: String,
    val listen: String,
    val mayBeWrong: String,
    val basicModeTitle: String,
    val basicModeText: String,
    val basicModeButton: String,
    // Retos
    val challengesTitle: String,
    val nextChallenge: String,
    val newChallenges: String,
    // Tramos, dificultad y progreso estudiantil
    val unitSubtitle: (tier: Int) -> String,
    val hardAheadBanner: String,
    val hardSectionBanner: String,
    val hardChallengeBanner: String,
    val allDifficulties: String,
    val studentProgressTitle: String,
    val studentGuestName: String,
    val registerStudent: String,
    val editStudent: String,
    val studentNamePlaceholder: String,
    val saveText: String,
    val cancelText: String,
    val accuracyLabel: String,
    val streakDays: (days: Int) -> String,
    val stopsTotal: (done: Int, total: Int) -> String,
    // Tramos por curso y Nuevo Reto fuera de la ruta
    val tramoTitle: (n: Int, area: String) -> String,
    val tramoSubtitle: (grade: Int) -> String,
    val newChallengeTitle: String,
    val newChallengeSubtitle: String,
    val newChallengeNoticeTitle: String,
    val newChallengeNoticeText: String,
    val newChallengePassed: String
)

val SpanishStrings = KawsayStrings(
    tabHome = "Inicio",
    tabRoute = "Ruta",
    tabTutor = "Tutor",
    tabChallenges = "Retos",
    appSubtitle = "Tu tutor en casa",
    languageTitle = "Idioma",
    heroGreeting = "¡Allillanchu!",
    heroText = "Bienvenido a WasiTutor. Soy Kawsay, tu llama tutora: aprendemos juntos sin internet.",
    askKawsay = "Preguntar a Kawsay",
    challenges = "Retos",
    chooseSchool = "Elige tu escuela",
    yourRoute = { g -> "Tu ruta de $g° grado" },
    routeStop = { c, t -> "Parada $c de $t • sigue avanzando" },
    routeDoneShort = "¡Ruta completa! Prueba el siguiente grado.",
    readingsTitle = "Lecturas",
    readingsText = "Kawsay te ayuda a entender un texto",
    routeTitle = { g -> "Ruta de $g° grado" },
    routeHint = { c, t -> "Parada $c de $t · responde bien para avanzar" },
    routeComplete = "¡Completaste todo el grado! 🏆",
    start = "¡EMPIEZA!",
    unit = { n -> "Unidad $n" },
    finalChallenge = "Desafío final",
    lockedMessage = "Primero supera la parada anterior 🔒",
    check = "Comprobar",
    continueText = "Continuar",
    seeResult = "Ver resultado",
    question = { n, t -> "Pregunta $n de $t" },
    correctTitles = listOf("¡Kusa! ¡Muy bien!", "¡Allin! ¡Correcto!", "¡Excelente!"),
    wrongTitle = "¡Casi! Sigue intentando",
    correctAnswerIs = "Respuesta correcta:",
    stopPassed = "¡Parada superada!",
    gradePassed = "¡Completaste el grado!",
    almost = "¡Casi lo logras!",
    correctCount = { ok, t -> "$ok de $t respuestas correctas" },
    needCorrect = { n -> "Necesitas $n correctas para avanzar. ¡Tú puedes!" },
    keepGoing = "Seguir la ruta",
    tryAgain = "Intentar de nuevo",
    backToRoute = "Volver a la ruta",
    hardComingTitle = "¡Se vienen las preguntas difíciles! 💪",
    hardComingText = "Lee con calma, tú puedes",
    hardComingButton = "¡Vamos!",
    difficulty = { d -> when (d) { 1 -> "Fácil"; 2 -> "Media"; else -> "Difícil" } },
    tutorPlaceholder = "Pregunta a Kawsay...",
    tutorThinking = "Kawsay está pensando...",
    tutorTalking = "Kawsay está explicando...",
    listen = "Escuchar",
    mayBeWrong = "Kawsay puede equivocarse. Compruébalo con tu profe.",
    basicModeTitle = "Kawsay está en modo básico",
    basicModeText = "Para responder cualquier pregunta necesita su cerebro (el modelo Gemma) en este celular.",
    basicModeButton = "Cargar cerebro",
    challengesTitle = "Retos",
    nextChallenge = "Siguiente reto",
    newChallenges = "Nuevos retos",
    unitSubtitle = { tier ->
        when (tier) {
            1 -> "Nivel Fácil · Bases del grado"
            2 -> "Nivel Intermedio · Practica más"
            else -> "⚡ Nivel Difícil · ¡Prepárate para el reto!"
        }
    },
    hardAheadBanner = "⚡ ¡Atención! La siguiente parada de este curso es Nivel Difícil. ¡Prepárate!",
    hardSectionBanner = "🔥 Nivel Difícil activo · Lee con calma cada pregunta, ¡tú puedes!",
    hardChallengeBanner = "⚡ ¡Pregunta difícil! Lee despacio y piensa bien tu respuesta 💪",
    allDifficulties = "Todas",
    studentProgressTitle = "Registro y avance del estudiante",
    studentGuestName = "Estudiante sin registrar",
    registerStudent = "Registrar nombre",
    editStudent = "Editar",
    studentNamePlaceholder = "Nombre y apellido del estudiante",
    saveText = "Guardar",
    cancelText = "Cancelar",
    accuracyLabel = "Precisión",
    streakDays = { d -> if (d == 1) "1 día" else "$d días" },
    stopsTotal = { done, total -> "$done / $total paradas (1°–6°)" },
    tramoTitle = { n, area -> "Tramo $n · $area" },
    tramoSubtitle = { g -> "$g° grado · Fácil → Media → Difícil" },
    newChallengeTitle = "Nuevo reto",
    newChallengeSubtitle = "Más difícil ⚡",
    newChallengeNoticeTitle = "⚡ ¡Un nuevo reto más difícil! 🔥",
    newChallengeNoticeText = "Estas preguntas suben el nivel respecto a donde llegaste. ¡Demuestra lo que sabes!",
    newChallengePassed = "¡Superaste el Nuevo Reto! 🔥"
)

val QuechuaStrings = KawsayStrings(
    tabHome = "Qallariy",
    tabRoute = "Ñan",
    tabTutor = "Yachachiq",
    tabChallenges = "Atipay",
    appSubtitle = "Wasipi yachachiqniyki",
    languageTitle = "Simi",
    heroGreeting = "¡Allillanchu!",
    heroText = "Allin hamusqayki WasiTutorman. Ñuqaqa Kawsaymi kani, internet mana kaptinpas kuska yachasun.",
    askKawsay = "Kawsayta tapuy",
    challenges = "Atipay",
    chooseSchool = "Yachaywasiykita akllay",
    yourRoute = { g -> "$g° grado ñanniyki" },
    routeStop = { c, t -> "Samana $c / $t • ñawpaqman puriy" },
    routeDoneShort = "¡Ñanta tukurqanki! Qatiq gradota qallariy.",
    readingsTitle = "Ñawinchay",
    readingsText = "Kawsay huk qillqata hamut'anaykipaq yanapasunki",
    routeTitle = { g -> "$g° grado ñan" },
    routeHint = { c, t -> "Samana $c / $t · allinta kutichiy ñawpaqman purinaykipaq" },
    routeComplete = "¡Llapan gradota tukurqanki! 🏆",
    start = "¡QALLARIY!",
    unit = { n -> "$n kaq t'aqa" },
    finalChallenge = "Tukukuy atipay",
    lockedMessage = "Ñawpaq samanata atipay 🔒",
    check = "Qhawariy",
    continueText = "Qatiy",
    seeResult = "Qhaway",
    question = { n, t -> "Tapuy $n / $t" },
    correctTitles = listOf("¡Allinmi! ¡Kusa!", "¡Sumaq!", "¡Allinpuni!"),
    wrongTitle = "¡Yaqalla! Watiqmanta kallpachakuy",
    correctAnswerIs = "Chiqap kutichiy:",
    stopPassed = "¡Samanata atipanki!",
    gradePassed = "¡Gradota tukurqanki!",
    almost = "¡Yaqalla!",
    correctCount = { ok, t -> "$ok / $t allin kutichiykuna" },
    needCorrect = { n -> "$n allin kutichiykuna munakun. ¡Atiwaqmi!" },
    keepGoing = "Ñanta qatiy",
    tryAgain = "Watiqmanta",
    backToRoute = "Ñanman kutiy",
    hardComingTitle = "¡Sasa tapuykuna hamushan! 💪",
    hardComingText = "Allillamanta ñawinchay, atiwaqmi",
    hardComingButton = "¡Haku!",
    difficulty = { d -> when (d) { 1 -> "Mana sasa"; 2 -> "Chawpi"; else -> "Sasa" } },
    tutorPlaceholder = "Kawsayta tapuy...",
    tutorThinking = "Kawsay yuyaymanashan...",
    tutorTalking = "Kawsay rimashan...",
    listen = "Uyariy",
    mayBeWrong = "Kawsaypas pantanmanmi. Yachachiqniykiwan qhawariy.",
    basicModeTitle = "Kawsay pisi yuyaywanraq kashan",
    basicModeText = "Tapuykunata kutichinanpaq, kay celularpi yuyaynin (Gemma) kanan tiyan.",
    basicModeButton = "Yuyayta churay",
    challengesTitle = "Atipay",
    nextChallenge = "Qatiq atipay",
    newChallenges = "Musuq atipaykuna",
    unitSubtitle = { tier ->
        when (tier) {
            1 -> "Mana sasa · Qallariy yachaykuna"
            2 -> "Chawpi · Astawan yachay"
            else -> "⚡ Sasa · ¡Kallpachakuy, sasa tapuykuna!"
        }
    },
    hardAheadBanner = "⚡ ¡Qhawariy! Qatiq samanaqa Sasa nivelmi kanqa. ¡Kallpachakuy!",
    hardSectionBanner = "🔥 Sasa ñanpi kashanki · Allillamanta ñawinchay, ¡atiwaqmi!",
    hardChallengeBanner = "⚡ ¡Sasa tapuy! Allillamanta ñawinchay hinaspa kutichiy 💪",
    allDifficulties = "Llapan",
    studentProgressTitle = "Yachakuqpa qillqaynin, ñawpaqman puriy",
    studentGuestName = "Mana sutiyuq yachakuq",
    registerStudent = "Sutita churay",
    editStudent = "Tikray",
    studentNamePlaceholder = "Yachakuqpa sutin",
    saveText = "Waqaychay",
    cancelText = "Ama",
    accuracyLabel = "Allin kutichiy",
    streakDays = { d -> "$d p'unchaw" },
    stopsTotal = { done, total -> "$done / $total samanakuna (1°–6°)" },
    tramoTitle = { n, area -> "$n kaq ñan · $area" },
    tramoSubtitle = { g -> "$g° grado · Mana sasa → Chawpi → Sasa" },
    newChallengeTitle = "Musuq atipay",
    newChallengeSubtitle = "Astawan sasa ⚡",
    newChallengeNoticeTitle = "⚡ ¡Astawan sasa musuq atipay! 🔥",
    newChallengeNoticeText = "Kay tapuykunaqa astawan sasam maykama chayasqaykimanta. ¡Atiwaqmi!",
    newChallengePassed = "¡Musuq atipayta atipanki! 🔥"
)

fun stringsFor(language: AppLanguage): KawsayStrings =
    if (language == AppLanguage.QU) QuechuaStrings else SpanishStrings

/** Textos de la interfaz en el idioma elegido. Uso: `val s = LocalStrings.current`. */
val LocalStrings = staticCompositionLocalOf { SpanishStrings }
