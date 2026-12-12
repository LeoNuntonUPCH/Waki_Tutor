<p align="center">
  <img src="docs/logo.svg" width="140" alt="Kawsay, la llama tutora" />
</p>

<h1 align="center">WasiTutor</h1>

<p align="center">
  <b>Tu tutor en casa, sin internet · con Kawsay, tu llama tutora.</b><br/>
  App Android para estudiantes de escuelas rurales del Perú · ODS 4: Educación de calidad
</p>

---

> **Migración en curso (fase 1):** `flutter_module/` está integrado en este proyecto original. El APK debug declara `FlutterPreviewActivity` como lanzador Flutter y se instaló y abrió desde el lanzador en Z2462N el 12/12/2026. La actividad Kotlin sigue disponible para comparar diseño y funciones. Tutor y Lecturas usan el puente Kotlin con respaldo local comprobado; la inferencia Gemma real y la equivalencia visual completa siguen pendientes. Ver `ESTADO_IMPLEMENTACION.md` y `TRASPASO_WASITUTOR.md` entregados junto al proyecto.

## ¿Qué es?

En muchas escuelas rurales del Perú no hay internet. **WasiTutor** lleva un tutor con inteligencia artificial
**dentro del teléfono**: el modelo **Gemma** corre localmente con Google AI Edge (MediaPipe), así que
explica, crea ejercicios y resume lecturas sin conexión.

WasiTutor adapta sus ejemplos a la escuela del estudiante (distrito, región y lengua originaria) usando un
conjunto de datos de escuelas rurales basado en Datos Abiertos del MINEDU.

## Funcionalidades

| Pestaña | Qué hace |
|---|---|
| **Inicio** | Registras el nombre del estudiante, ves el panel de avance offline (`1°–6°`, estrellas, precisión y racha), eliges tu escuela rural y abres *Lecturas*. |
| **Ruta** | Camino andino animado de **1° a 6° de primaria** con **13 paradas por grado** organizadas en tramos por curso (**Matemática → Ciencia → Comunicación → Personal Social → Desafío Final**, cada curso de Fácil → Media → Difícil) y un **Nuevo Reto** fuera de la ruta que siempre sube la dificultad respecto a donde llegó el estudiante. |
| **Tutor** | Preguntas a Kawsay y responde en vivo con ejemplos de tu comunidad. Puede leer la respuesta en voz alta. |
| **Retos** | Práctica separada por **curso**, **grado (1°–6°)** y **dificultad (Fácil / Media / Difícil)** con avisos al entrar a preguntas difíciles. |

La interfaz se puede usar en **español o quechua** (botón ES/QU arriba; textos en `ui/i18n/KawsayStrings.kt`).

Si el teléfono no tiene el modelo, la app **sigue funcionando** con lecciones y preguntas guardadas (modo básico).

## Tecnologías

- Kotlin · Jetpack Compose (Material 3) · Navigation type-safe
- Arquitectura limpia (data / domain / ui) + MVVM · Hilt
- Room con búsqueda de texto completo (FTS4) y base de datos precargada
- Google AI Edge – MediaPipe `tasks-genai` con **Gemma 3 1B (INT4)**
- Text-to-Speech nativo de Android (voz sin internet)
- Splash screen de AndroidX + pantalla de carga animada con la llama

## Estructura

```
app/src/main/
├── assets/
│   ├── datasets/minedu_brecha_rural.db   # escuelas rurales (precargada en Room)
│   └── prompts/                          # instrucciones para Gemma (editables sin tocar código)
│       ├── tutor_pedagogico_es.txt
│       ├── ejercicios_es.txt
│       └── resumen_es.txt
│   ├── curriculum/ruta_primaria.json     # 144 preguntas de la Ruta (1° a 6°, 4 áreas)
│   └── diccionario/quechua_es.tsv        # diccionario español ↔ quechua sureño
├── java/pe/kawsayedge/app/
│   ├── core/          # DI (Hilt) y voz (TTS)
│   ├── data/
│   │   ├── ai/        # GemmaInferenceEngine (una sola instancia), ModelStorageManager
│   │   ├── learning/  # contenido de la Ruta y diccionario (assets) y progreso guardado
│   │   ├── local/     # Room: entidades, DAOs, base de datos
│   │   └── repository/
│   ├── domain/
│   │   ├── model/     # modelos de dominio
│   │   ├── parser/    # convierte la salida de Gemma en preguntas y resúmenes (con tests)
│   │   ├── route/     # reglas de la Ruta: paradas, preguntas, aprobar y estrellas (con tests)
│   │   ├── translator/# búsqueda en el diccionario quechua (con tests)
│   │   └── usecase/   # Tutor, Retos, Lecturas, Escuelas
│   └── ui/            # pantallas Compose, componentes, tema, ViewModel, mascota animada
└── res/               # ícono adaptable de la llama, tema y splash
```

## Cómo ejecutarlo

1. Abre la carpeta del proyecto en **Android Studio** (Ladybug o más nuevo) y espera el *Gradle Sync*.
2. Conecta un teléfono Android 9+ (API 28) con depuración USB y pulsa **Run**.
3. *(Recomendado)* Copia el modelo Gemma al teléfono. El modelo **no viene en el repositorio**
   (pesa ~550 MB y tiene su propia licencia). Descárgalo de
   [Hugging Face – litert-community/Gemma3-1B-IT](https://huggingface.co/litert-community/Gemma3-1B-IT)
   (`gemma3-1b-it-int4.task`) aceptando los términos de uso de Gemma, y luego:

   ```powershell
   adb shell mkdir -p /data/local/tmp/llm
   adb push gemma3-1b-it-int4.task /data/local/tmp/llm/
   ```

   También puedes cargarlo desde la app: **Inicio → Cerebro de Kawsay → Cargar modelo (.task)**.

### Tests

```bash
./gradlew testDebugUnitTest
```

> El proyecto no incluye todavía `gradlew` / `gradle-wrapper.jar`. Android Studio funciona igual.
> Para generarlos, con Gradle instalado: `gradle wrapper --gradle-version 8.9`.

## Personalizar a Kawsay

Las instrucciones que recibe Gemma están en `app/src/main/assets/prompts/`. Puedes cambiarlas sin tocar
código. Variables disponibles: `{{COLEGIO}}`, `{{DISTRITO}}`, `{{DEPARTAMENTO}}`, `{{NIVEL}}`, `{{LENGUA}}`
(y en Retos `{{MATERIA}}`, `{{CANTIDAD}}`; en Lecturas `{{TITULO}}`, `{{TEXTO}}`).
Si cambias el formato de respuesta, actualiza también `domain/parser/GemmaOutputParsers.kt` y sus tests.

## Contenido educativo

- **Ruta**: edita `assets/curriculum/ruta_primaria.json`. Cada grado tiene 6 preguntas por área
  (`p` pregunta, `o` opciones, `r` índice de la correcta, `e` explicación). `LearningContentTest` valida el archivo.
- **Diccionario**: edita `assets/diccionario/quechua_es.tsv` (columnas `es`, `qu`, `categoria`).
  Usa quechua sureño (Cusco-Collao); conviene que un docente bilingüe lo revise para cada comunidad.
- **Interfaz en quechua**: edita `ui/i18n/KawsayStrings.kt` (`QuechuaStrings`). Conviene que un docente EIB la revise.

## Datos

`minedu_brecha_rural.db` contiene por ahora **8 escuelas de ejemplo** con la estructura de los Datos Abiertos
del MINEDU (ESCALE). Para usar datos reales, reemplaza el archivo manteniendo el mismo esquema.

## Licencia

Código bajo licencia [MIT](LICENSE). El modelo Gemma se distribuye aparte bajo los
[Términos de uso de Gemma](https://ai.google.dev/gemma/terms).
