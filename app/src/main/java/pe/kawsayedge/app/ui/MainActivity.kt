package pe.kawsayedge.app.ui

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.Crossfade
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.slideInVertically
import androidx.compose.animation.slideOutVertically
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.systemBarsPadding
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.VolumeOff
import androidx.compose.material.icons.automirrored.filled.VolumeUp
import androidx.compose.material.icons.filled.Check
import androidx.compose.material.icons.filled.DarkMode
import androidx.compose.material.icons.filled.Language
import androidx.compose.material.icons.filled.LightMode
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.core.splashscreen.SplashScreen.Companion.installSplashScreen
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.navigation.NavDestination.Companion.hasRoute
import androidx.navigation.NavDestination.Companion.hierarchy
import androidx.navigation.NavGraph.Companion.findStartDestination
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.currentBackStackEntryAsState
import androidx.navigation.compose.rememberNavController
import dagger.hilt.android.AndroidEntryPoint
import pe.kawsayedge.app.ui.components.KawsayLlamaMascot
import pe.kawsayedge.app.ui.components.KawsayLoadingScreen
import pe.kawsayedge.app.ui.components.KawsayMood
import pe.kawsayedge.app.ui.components.MascotFraming
import pe.kawsayedge.app.ui.i18n.AppLanguage
import pe.kawsayedge.app.ui.i18n.LocalStrings
import pe.kawsayedge.app.ui.i18n.stringsFor
import pe.kawsayedge.app.ui.navigation.ExercisesRoute
import pe.kawsayedge.app.ui.navigation.KawsayBottomBar
import pe.kawsayedge.app.ui.navigation.KawsayTab
import pe.kawsayedge.app.ui.navigation.OnboardingRoute
import pe.kawsayedge.app.ui.navigation.RouteRoute
import pe.kawsayedge.app.ui.navigation.SummaryRoute
import pe.kawsayedge.app.ui.navigation.TutorRoute
import pe.kawsayedge.app.ui.screens.exercises.ExercisesScreen
import pe.kawsayedge.app.ui.screens.onboarding.OnboardingScreen
import pe.kawsayedge.app.ui.screens.route.LessonScreen
import pe.kawsayedge.app.ui.screens.route.RouteScreen
import pe.kawsayedge.app.ui.screens.summary.SummaryScreen
import pe.kawsayedge.app.ui.screens.tutor.TutorScreen
import pe.kawsayedge.app.ui.theme.KawsayTheme
import pe.kawsayedge.app.ui.viewmodel.KawsayViewModel
import pe.kawsayedge.app.ui.viewmodel.LessonState
import pe.kawsayedge.app.ui.viewmodel.RouteViewModel

@AndroidEntryPoint
class MainActivity : ComponentActivity() {

    @OptIn(ExperimentalMaterial3Api::class)
    override fun onCreate(savedInstanceState: Bundle?) {
        // Splash del sistema con el ícono de la llama; luego pasa a KawsayLoadingScreen.
        installSplashScreen()
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        setContent {
            val viewModel: KawsayViewModel = hiltViewModel()
            val uiState by viewModel.uiState.collectAsStateWithLifecycle()
            val routeViewModel: RouteViewModel = hiltViewModel()
            val routeState by routeViewModel.state.collectAsStateWithLifecycle()
            // El grado de la Ruta sigue a la escuela elegida mientras el estudiante no elija uno a mano.
            val schoolLevel = uiState.selectedSchool?.nivelEducativo
            LaunchedEffect(schoolLevel) { routeViewModel.ensureGrade(schoolLevel) }
            val navController = rememberNavController()
            val backStackEntry by navController.currentBackStackEntryAsState()
            val currentDestination = backStackEntry?.destination
            val strings = stringsFor(uiState.language)

            // Navegación unificada y determinista entre pestañas: volver a Inicio siempre funciona
            // sin quedar atrapado en estados guardados de Navigation Compose.
            fun navigateToTab(tab: KawsayTab) {
                if (routeState.lesson != null) routeViewModel.closeLesson()
                if (tab == KawsayTab.HOME) {
                    val returned = navController.popBackStack<OnboardingRoute>(inclusive = false)
                    if (!returned) {
                        navController.navigate(OnboardingRoute) {
                            popUpTo(navController.graph.findStartDestination().id) { inclusive = true }
                            launchSingleTop = true
                        }
                    }
                    return
                }
                if (navController.currentDestination?.hasRoute(SummaryRoute::class) == true) {
                    navController.popBackStack()
                }
                if (navController.currentDestination?.hasRoute(tab.route::class) == true) return
                navController.navigate(tab.route) {
                    popUpTo<OnboardingRoute> {
                        inclusive = false
                        saveState = false
                    }
                    launchSingleTop = true
                    restoreState = false
                }
            }

            KawsayTheme(useOledPowerSave = uiState.useOledPowerSave) {
              CompositionLocalProvider(LocalStrings provides strings) {
              Crossfade(targetState = uiState.isAppReady, label = "arranque") { ready ->
                if (!ready) {
                    KawsayLoadingScreen(message = uiState.loadingMessage)
                } else Box(modifier = Modifier.fillMaxSize()) {
                  Scaffold(
                    topBar = {
                        TopAppBar(
                            colors = TopAppBarDefaults.topAppBarColors(
                                containerColor = MaterialTheme.colorScheme.surface
                            ),
                            title = {
                                Row(
                                    verticalAlignment = Alignment.CenterVertically,
                                    horizontalArrangement = Arrangement.spacedBy(10.dp)
                                ) {
                                    KawsayLlamaMascot(mood = KawsayMood.IDLE, size = 42.dp, framing = MascotFraming.BUST, animate = false)
                                    Column {
                                        Text(
                                            text = "WasiTutor",
                                            style = MaterialTheme.typography.titleLarge,
                                            color = MaterialTheme.colorScheme.primary,
                                            fontWeight = FontWeight.Black
                                        )
                                        Text(
                                            text = uiState.selectedSchool?.nombreIE ?: strings.appSubtitle,
                                            style = MaterialTheme.typography.labelSmall,
                                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                                            maxLines = 1,
                                            overflow = TextOverflow.Ellipsis
                                        )
                                    }
                                }
                            },
                            actions = {
                                Row(
                                    verticalAlignment = Alignment.CenterVertically,
                                    horizontalArrangement = Arrangement.spacedBy(2.dp)
                                ) {
                                    LanguageButton(
                                        current = uiState.language,
                                        title = strings.languageTitle,
                                        onSelect = viewModel::setLanguage
                                    )
                                    IconButton(onClick = viewModel::toggleVoice) {
                                        Icon(
                                            imageVector = if (uiState.isVoiceEnabled) Icons.AutoMirrored.Filled.VolumeUp
                                            else Icons.AutoMirrored.Filled.VolumeOff,
                                            contentDescription = "Voz"
                                        )
                                    }
                                    IconButton(onClick = viewModel::toggleOledPowerSave) {
                                        Icon(
                                            imageVector = if (uiState.useOledPowerSave) Icons.Default.LightMode
                                            else Icons.Default.DarkMode,
                                            contentDescription = "Modo oscuro"
                                        )
                                    }
                                }
                            }
                        )
                    },
                    bottomBar = {
                        KawsayBottomBar(
                            isSelected = { tab ->
                                currentDestination?.hierarchy?.any { it.hasRoute(tab.route::class) } == true ||
                                    // Lecturas se abre desde Inicio: mientras está abierta, Inicio queda marcado.
                                    (tab == KawsayTab.HOME && currentDestination?.hasRoute(SummaryRoute::class) == true)
                            },
                            onSelect = ::navigateToTab
                        )
                    }
                ) { innerPadding ->
                    NavHost(
                        navController = navController,
                        startDestination = OnboardingRoute,
                        modifier = Modifier.padding(innerPadding)
                    ) {
                        composable<OnboardingRoute> {
                            OnboardingScreen(
                                state = uiState,
                                onSearchFts = viewModel::searchSchoolsFts,
                                onSelectDepartment = viewModel::loadSchoolsByDepartment,
                                onSelectSchool = viewModel::selectSchool,
                                onImportModelUri = viewModel::importLocalModel,
                                onContinueToTutor = { navigateToTab(KawsayTab.TUTOR) },
                                onOpenExercises = { navigateToTab(KawsayTab.CHALLENGES) },
                                routeProgress = routeState.gradeProgress,
                                allGradesProgress = routeState.progress,
                                studentSummary = routeState.summary,
                                routeGrade = routeState.grade,
                                onSaveStudentName = routeViewModel::setStudentName,
                                onSelectRouteGrade = { grade ->
                                    routeViewModel.selectGrade(grade)
                                    navigateToTab(KawsayTab.ROUTE)
                                },
                                onOpenRoute = { navigateToTab(KawsayTab.ROUTE) },
                                onOpenReadings = { navController.navigate(SummaryRoute) { launchSingleTop = true } }
                            )
                        }
                        composable<RouteRoute> {
                            RouteScreen(
                                state = routeState,
                                schoolLevel = uiState.selectedSchool?.nivelEducativo,
                                onEnsureGrade = routeViewModel::ensureGrade,
                                onSelectGrade = routeViewModel::selectGrade,
                                onOpenNode = routeViewModel::openNode,
                                onOpenBonusChallenge = routeViewModel::openBonusChallenge,
                                onConsumeMessage = routeViewModel::consumeMessage
                            )
                        }
                        composable<TutorRoute> {
                            TutorScreen(
                                state = uiState,
                                onSelectSubject = viewModel::selectSubject,
                                onSendQuestion = viewModel::sendTutorQuestion,
                                onSpeakText = viewModel::speakText,
                                onClearChat = viewModel::clearChat,
                                onOpenModelSetup = { navigateToTab(KawsayTab.HOME) }
                            )
                        }
                        composable<ExercisesRoute> {
                            // Al salir de Retos, Gemma queda libre para el Tutor.
                            DisposableEffect(Unit) { onDispose { viewModel.cancelExercises() } }
                            ExercisesScreen(
                                state = uiState,
                                onSelectSubject = viewModel::selectSubject,
                                onSelectGrade = viewModel::selectQuizGrade,
                                onSelectDifficulty = viewModel::selectQuizDifficulty,
                                onGenerateExercises = viewModel::loadExercises,
                                onAnswerQuiz = viewModel::answerQuiz,
                                onNextQuiz = viewModel::nextQuiz
                            )
                        }
                        // Lecturas: se abre desde Inicio (no tiene pestaña propia).
                        composable<SummaryRoute> {
                            // Al salir de Lecturas se corta el resumen a medias para que Tutor y Retos respondan.
                            DisposableEffect(Unit) { onDispose { viewModel.cancelSummary() } }
                            SummaryScreen(
                                state = uiState,
                                onBack = { navController.popBackStack() },
                                onSummarize = viewModel::summarizeText,
                                onSpeakSummary = viewModel::speakText
                            )
                        }
                    }
                }
                  // Lección a pantalla completa por encima de la app, como en las apps de idiomas.
                  // Guarda la última lección para que la animación de salida no quede vacía.
                  val lastLesson = remember { arrayOfNulls<LessonState>(1) }
                  routeState.lesson?.let { lastLesson[0] = it }
                  AnimatedVisibility(
                      visible = routeState.lesson != null,
                      enter = slideInVertically { it } + fadeIn(),
                      exit = slideOutVertically { it } + fadeOut()
                  ) {
                      lastLesson[0]?.let { lesson ->
                          Surface(modifier = Modifier.fillMaxSize()) {
                              // La lección cubre toda la pantalla: se respeta la barra de estado y la de gestos.
                              Box(modifier = Modifier.fillMaxSize().systemBarsPadding()) {
                                  LessonScreen(
                                      lesson = lesson,
                                      onSelect = routeViewModel::selectOption,
                                      onCheck = routeViewModel::check,
                                      onNext = routeViewModel::next,
                                      onRetry = routeViewModel::retry,
                                      onClose = routeViewModel::closeLesson
                                  )
                              }
                          }
                      }
                  }
                }
              }
              }
            }
        }
    }
}

/** Botón de idioma (Español / Runasimi) en la barra superior. */
@Composable
private fun LanguageButton(current: AppLanguage, title: String, onSelect: (AppLanguage) -> Unit) {
    var open by rememberSaveable { mutableStateOf(false) }
    Box {
        Surface(
            onClick = { open = true },
            shape = CircleShape,
            color = MaterialTheme.colorScheme.secondaryContainer
        ) {
            Row(
                modifier = Modifier.padding(horizontal = 10.dp, vertical = 6.dp),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(4.dp)
            ) {
                Icon(
                    Icons.Default.Language,
                    contentDescription = title,
                    tint = MaterialTheme.colorScheme.onSecondaryContainer
                )
                Text(
                    current.short,
                    style = MaterialTheme.typography.labelLarge,
                    color = MaterialTheme.colorScheme.onSecondaryContainer
                )
            }
        }
        DropdownMenu(expanded = open, onDismissRequest = { open = false }) {
            AppLanguage.entries.forEach { lang ->
                DropdownMenuItem(
                    text = { Text(lang.label, style = MaterialTheme.typography.titleMedium) },
                    trailingIcon = {
                        if (lang == current) Icon(Icons.Default.Check, contentDescription = null)
                    },
                    onClick = {
                        onSelect(lang)
                        open = false
                    }
                )
            }
        }
    }
}
