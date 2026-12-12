# AGENTS.md — WasiTutor

**WasiTutor** es un tutor escolar bilingüe, 100 % offline, para primaria rural del Perú. La interfaz está migrando de Kotlin/Jetpack Compose a Flutter **dentro de este mismo proyecto**.
Nombres de código, comentarios y commits: **inglés**. Textos del producto y prompts: **español y quechua**; el quechua requiere revisión humana antes de darse por validado.

## Dirección acordada

- Flutter será la interfaz principal. Kotlin permanecerá solo como puente Android para capacidades nativas, especialmente Google AI Edge / MediaPipe.
- `flutter_module/` es el módulo Flutter integrado al host Android, no una copia del proyecto. El manifest y el APK debug declaran `FlutterPreviewActivity` como lanzador; el 12/12/2026 el APK se instaló y abrió desde el lanzador en Z2462N. `MainActivity` permanece como referencia Compose para comparar funciones y diseño.
- Consultar `ESTADO_IMPLEMENTACION.md` y `TRASPASO_WASITUTOR.md` entregados junto al proyecto para fases y estado comprobado. Una vista de demostración no equivale a una función integrada.
- El producto funciona sin red y sin backend de nube en el prototipo. GitHub y Kaggle están permitidos para desarrollo y entrega; priorizar herramientas de Google para el producto.

## Reglas del proyecto
- Mantener la interfaz Kotlin como referencia funcional y visual durante la migración a Flutter. No introducir WebView para reemplazar la interfaz.
- **Una sola instancia de Gemma**: usar siempre `GemmaInferenceEngine` (singleton). Nunca crear otro `LlmInference`.
- Distinguir siempre una respuesta real de Gemma de cualquier contenido de respaldo. Tutor y Lecturas Flutter llaman al puente Kotlin y se probaron con respaldo local; la inferencia Gemma real sigue sin verificarse.
- Los prompts viven en `app/src/main/assets/prompts/*.txt`, no en el código. Si cambias su formato de respuesta,
  actualiza `domain/parser/GemmaOutputParsers.kt` y `GemmaOutputParsersTest.kt`.
- La UI para estudiantes **no muestra datos técnicos** (tokens, RAM, SHA, nombres de modelos). Lenguaje simple y cálido.
- La mascota es la llama **Kawsay** (`ui/components/KawsayMascotCanvas.kt`, estados IDLE/THINKING/TALKING/CELEBRATING).
- La **Ruta Flutter** usa `learning_catalog.dart`, `learning_content.dart` y `learning_route.dart`: grado → curso → competencia → clase, sin prerrequisitos. El lote 3.2 publica una clase de muestra de 1.º; el contenido completo sigue pendiente. El progreso por perfil vive en `StudentProfile.learningProgress`. No trasladar automáticamente las 13 paradas antiguas a competencias nuevas. `domain/route/StudyRoute.kt`, `RouteProgressStore` y sus candados son la referencia Kotlin histórica, no el comportamiento vigente de Flutter. Ver `docs/handoff/FASE3_MALLA_RUTA_ACUERDOS.md` y `ESTADO_IMPLEMENTACION.md`.
- Los textos de Compose están en `LocalStrings.current` (`ui/i18n/KawsayStrings.kt`). Mantener la misma cobertura bilingüe al llevarlos a Flutter.
- Pestañas: solo Inicio, Ruta, Tutor y Retos. Lecturas se abre desde Inicio.
- Preguntas y respuestas usan los componentes compartidos de `ui/components/QuizComponents.kt`.
- Sin permiso de INTERNET en el manifest: la app es 100% offline.
- No subir modelos (`*.task`, `*.litertlm`), llaves ni `local.properties` (ver `.gitignore`).

## Arquitectura
Estado actual: `data` (Room, MediaPipe, assets) → `domain` (modelos, parsers, Ruta, diccionario, casos de uso) → puente Kotlin en `FlutterPreviewActivity` → `flutter_module/`. Compose permanece como referencia durante la migración. El logo fuente es `docs/logo.svg`; Flutter usa el PNG derivado `flutter_module/assets/kawsay_logo.png`.

## Comandos
- Tests unitarios: `./gradlew testDebugUnitTest`
- Instalar en el teléfono: `./gradlew installDebug`
- Modelo en el teléfono: `adb push gemma3-1b-it-int4.task /data/local/tmp/llm/`
- Desde `flutter_module/`: `flutter analyze` y `flutter test` con Flutter 3.35.7 (`D:/develop/flutter`).
- Para compilar el host en esta máquina: JDK 21 en `C:/Users/leona/.jdks/jbr-21.0.11`, luego `./gradlew :app:assembleDebug`.

## Antes de terminar un cambio
1. El agente implementa el lote, ejecuta análisis y pruebas técnicas pertinentes, y compila el APK Android. Evita repetir comprobaciones no afectadas por el cambio.
2. La persona propietaria realiza las auditorías visuales y pruebas a nivel de usuario en su celular. Avísale cuando haya una versión lista y qué acciones concretas comprobar; revisa las capturas y archivos que facilite.
3. Registra por separado análisis/compilación y comprobaciones de usuario en `ESTADO_IMPLEMENTACION.md`. No cierres la fase 1 hasta recibir evidencia de equivalencia visual y funcional; la inferencia Gemma real pertenece a la fase 4.
