# Traspaso de WasiTutor a otro equipo y agente

**Corte:** 12/12/2026. **Estado:** fase 1 en curso; no declarar la migración terminada. Este archivo resume el estado observado; el detalle cronológico y la evidencia están en [ESTADO_IMPLEMENTACION.md](ESTADO_IMPLEMENTACION.md). Las decisiones de producto están en [PLAN_MEJORAS_WASITUTOR.md](PLAN_MEJORAS_WASITUTOR.md).

## Qué archivos entregar

1. **Código fuente completo:** carpeta `WasiTutor` del proyecto Android original. En la PC de origen está en `C:\Users\leona\Downloads\WasiTutor-Android-Proyecto\WasiTutor`. El módulo Flutter vive **dentro** de esa carpeta en `flutter_module/`; no basta con entregar `devfest/` ni solo el APK.
2. **Contexto:** `PLAN_MEJORAS_WASITUTOR.md`, `ESTADO_IMPLEMENTACION.md` y este archivo. Entregar `AGENTS.md` y `README.md` del proyecto fuente, incluidos en la carpeta anterior.
3. **Evidencia visual útil:** `kotlin_*_phone.png` y `flutter_final_*_phone.png` de `devfest/`, especialmente `kotlin_route_phone.png` y `flutter_final_route_phone.png`. Son capturas de estados distintos y sirven para detectar diferencias, no como prueba de equivalencia exacta.

No transferir cachés de compilación, `local.properties`, claves, credenciales ni archivos de modelo en un repositorio público. Los modelos `.task`/`.litertlm` tienen tamaño y condiciones de distribución propios; transferirlos por un canal autorizado si se consiguen. **Git no está inicializado en la raíz de este proyecto en la PC de origen:** `git rev-parse --show-toplevel` desde `WasiTutor` devolvió `C:/Users/leona`. No ejecutar `git add .` o `git push` desde esa raíz heredada; crear o usar un repositorio cuya raíz sea exclusivamente `WasiTutor` en la otra PC, revisando antes los archivos incluidos.

## Estado por fases

| Fase | Situación al traspaso |
|---|---|
| 0. Inventario Kotlin | Revisado y documentado; Kotlin Compose sigue como referencia de diseño y funciones. |
| 1. Flutter y equivalencia | **En curso.** `flutter_module/` está integrado al host Android original y `FlutterPreviewActivity` es el lanzador del APK debug. Análisis Flutter sin problemas, 13 pruebas aprobadas y `:app:assembleDebug` exitoso. El APK final se instaló y abrió en un Z2462N. Falta cerrar la equivalencia visual y funcional. |
| 2. Perfiles, primera lengua e idiomas | Pendiente como fase. Hay nombre, grado, idioma visible y métricas locales en Flutter, pero no perfiles separados ni primera elección de lengua materna. |
| 3. Currículo | Pendiente. La Ruta actual usa cuatro áreas y 13 paradas por grado. El plan exige esquema de 1.º a 6.º, nueve áreas aplicables y contenido validado de 1.º primero, con paradas por competencia. |
| 4. IA local | Pendiente. Flutter llama al puente Kotlin para Tutor, Lecturas y selección de `.task`, pero **no hay prueba con un modelo Gemma real**. `.litertlm` requiere otro motor. |
| 5. Quechua, voz y entrega | Pendiente. La voz española usa TTS; entrada y salida offline en quechua no están verificadas. |

## Evidencia reciente en el teléfono

El 12/12/2026, `adb install -r` devolvió `Success` y abrir el paquete `pe.kawsayedge.app` desde el lanzador activó `.ui.FlutterPreviewActivity`. Se observaron Inicio, Ruta, una lección local de cinco preguntas, Nuevo reto, Tutor en modo básico, Paquete offline «Sin modelo», Retos con filtros/preguntas y Lecturas con el ejemplo de Quinua cargado. El resumen de esa ronda no se generó porque la app pidió seleccionar colegio. No se probó importación ni inferencia de Gemma real. El teléfono conserva métricas de prueba previas (un acierto y 10 puntos); no interpretarlas como progreso de un estudiante.

**Diferencia visual más clara:** la Ruta Flutter todavía muestra paisaje y mascota más simples que la Ruta Kotlin. El contraste de las demás pantallas requiere cierre por estados comparables. La pantalla Flutter muestra un logo cuadrado pequeño como mascota en el camino; Kotlin usa una llama de cuerpo completo y un paisaje andino más elaborado. La interfaz debe conservar funciones y diseño, no limitarse a que los botones abran.

## Dónde continuar en el código

- `flutter_module/lib/main.dart`: pantallas Flutter y `RoutePage`, `LessonPage`, `_RouteScenery`, Tutor, Retos, Lecturas y Paquete offline.
- `flutter_module/lib/curriculum.dart`: banco de preguntas, nodos, retos extra y filtros.
- `flutter_module/lib/local_state.dart`: preferencias locales actuales.
- `app/src/main/java/pe/kawsayedge/app/ui/FlutterPreviewActivity.kt`: puente Flutter ↔ servicios Kotlin.
- `app/src/main/java/pe/kawsayedge/app/ui/screens/route/RouteScreen.kt` y `ui/components/KawsayMascotCanvas.kt`: referencia visual y funcional de Ruta.
- `app/src/main/AndroidManifest.xml`: lanzador Flutter actual y `MainActivity` Compose conservada para contraste.
- `app/src/main/assets/`: datos, contenidos y prompts offline.

## Entorno y forma de trabajo

Abrir la **raíz Android `WasiTutor`** en Android Studio. En la PC de origen se usó Flutter 3.35.7 y JDK 21; configurar Flutter SDK y Android SDK locales en la otra PC. `settings.gradle.kts` incluye `flutter_module/.android/include_flutter.groovy`, por lo que el módulo Flutter debe mantenerse en su lugar. `local.properties` contiene una ruta propia de cada PC y debe regenerarse. `flutter_module/pubspec.yaml` fija `shared_preferences_android: 2.4.21` porque una versión posterior falló con la configuración Gradle add-to-app de este host; no quitar ese ajuste sin comprobar compatibilidad.

Después de un lote de cambios, desde `flutter_module/` ejecutar `flutter analyze` y `flutter test`; desde la raíz Android ejecutar `./gradlew :app:assembleDebug` (en Windows, `gradlew.bat`). Compilar o probar solo lo afectado por los cambios; evitar repetir pruebas que ya pasaron. En el teléfono, comprobar el APK por el icono, las acciones y la persistencia. Registrar en `ESTADO_IMPLEMENTACION.md` únicamente hechos observados, resultados de pruebas, pendientes y bloqueos.

## Decisiones que no deben perderse

- El producto será Flutter para Android, offline y sin backend de nube. Kotlin queda como puente Android para capacidades nativas, en especial Google AI Edge; Compose se conserva mientras sirva de referencia de migración.
- Herramientas y productos del **producto**: priorizar los de Google. GitHub y Kaggle están permitidos; Claude, GPT o Codex pueden ayudar a desarrollar.
- Conservar navegación, pantallas y funciones actuales. El quechua sureño de Cusco es fundamental en interfaz, actividades y Tutor por texto; validar la lengua con hablantes antes de afirmar calidad. La voz quechua solo se anunciará operativa tras prueba offline real.
- La primera elección «Hablo castellano / Hablo quechua» y los perfiles separados son fases posteriores acordadas. El selector cotidiano ES/QU debe mantenerse independiente de la lengua materna.
- Mantener Educación Religiosa en la malla como figura en el currículo; el contenido elaborado empieza por 1.º. No usar libros privados como Santillana sin permiso.
- No confundir respuesta de respaldo ni preguntas guardadas con inferencia Gemma. Comparar Gemma 3 y 4 en el dispositivo objetivo antes de elegir, y demostrar modo avión con el modelo real.

## Prompt para el nuevo agente

> Trabaja en el proyecto WasiTutor que te entregaré como carpeta fuente completa. Primero lee `AGENTS.md` y `README.md` de la raíz del proyecto, y `PLAN_MEJORAS_WASITUTOR.md`, `ESTADO_IMPLEMENTACION.md` y `TRASPASO_WASITUTOR.md` que adjunto. Usa los archivos de código de esa carpeta como estado real; el historial de `ESTADO_IMPLEMENTACION.md` contiene hallazgos iniciales que fueron corregidos más tarde, así que prioriza las entradas recientes y verifica el código actual. La fase 1 de migración a Flutter **sigue en curso**: el módulo Flutter ya es lanzador y el APK abrió en un teléfono, pero aún faltan equivalencia visual/funcional completa, sobre todo Ruta y mascota. Continúa **en el mismo proyecto**, sin crear otra app ni reemplazar funciones con una maqueta. Conserva Kotlin Compose como referencia y deja Kotlin como puente Android. Revisa los archivos fuente una vez por lote de funciones relacionadas, implementa, y prueba al final de cada lote solo lo afectado. No declares Gemma, quechua de voz ni fases 2–5 como implementados sin prueba real. Usa Android Studio con la raíz Android, configura SDK/JDK locales, evita publicar modelos o secretos y mantén un repositorio Git cuya raíz sea solo el proyecto. Actualiza `ESTADO_IMPLEMENTACION.md` con evidencia comprobada, pendientes y bloqueos. Antes de editar, dime qué lote concreto abordarás y qué archivos revisarás; después avanza sin pedir confirmaciones innecesarias.
