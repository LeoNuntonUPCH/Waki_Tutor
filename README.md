<p align="center">
  <img src="docs/logo.svg" width="140" alt="Kawsay, la llama tutora" />
</p>

<h1 align="center">WasiTutor</h1>

<p align="center">
  <b>Tu tutor en casa, sin internet · con Kawsay, tu llama tutora.</b><br/>
  App Android para estudiantes de escuelas rurales del Perú · ODS 4: Educación de calidad
</p>

---

## ¿Qué es?

En muchas escuelas rurales del Perú no hay internet. **WasiTutor** lleva un tutor con inteligencia
artificial **dentro del teléfono**: el modelo **Gemma 3** corre localmente con Google AI Edge
(MediaPipe), así que explica, crea ejercicios y resume lecturas **sin conexión**.

La app adapta sus ejemplos a la escuela del estudiante (distrito, región y lengua originaria) y
funciona en **español o quechua**.

No reemplaza al docente: lo acompaña.

## Qué hace cada pestaña

| Pestaña | Qué hace |
|---|---|
| **Inicio** | Perfil del estudiante, panel de avance (1.º–6.º, estrellas, aciertos y racha), elección de escuela, acceso a *Lecturas* y al *Cerebro de Kawsay*. |
| **Ruta** | Camino andino de 1.º a 6.º con 13 paradas por grado (Matemática → Ciencia → Comunicación → Personal Social → Desafío Final) y un *Nuevo reto* de práctica extra. |
| **Tutor** | Preguntas a Kawsay y responde con el modelo local, usando ejemplos de tu comunidad. Puede leer la respuesta en voz alta. |
| **Retos** | Práctica por curso, grado y dificultad, con corrección y explicación. |

Cada niño puede tener su **perfil propio**, con progreso separado, pidiendo únicamente su nombre.

**Sin el modelo la app sigue siendo útil:** la Ruta, los Retos y las Lecturas funcionan con contenido
guardado en el teléfono. La app siempre indica si una respuesta vino de Gemma o del modo básico.

---

# Instalación

Hay dos caminos: **usar la app** (no necesitas programar) o **compilarla** desde el código.

## A. Instalar la app en un teléfono

**Requisitos:** Android 9 (API 28) o superior, y unos 1,2 GB libres si quieres el Tutor con IA.

### Paso 1 · Instalar el APK

1. Copia `WasiTutor.apk` al teléfono (cable USB, Google Drive o WhatsApp como documento).
2. Ábrelo desde la app **Archivos**, en la carpeta *Descargas*.
3. Android pedirá permiso para **instalar apps de origen desconocido**: actívalo para el explorador
   de archivos o el navegador que estés usando.
4. Pulsa **Instalar**.

Ya puedes usar Inicio, Ruta, Retos y Lecturas. El Tutor dirá que está en *modo básico* hasta que
cargues el modelo.

### Paso 2 · Cargar el cerebro de Kawsay (opcional, solo para el Tutor con IA)

El modelo **no viene dentro de la app**: pesa unos 528 MB y tiene su propia licencia.

1. Descarga `gemma3-1b-it-int4.task` desde
   [Hugging Face – litert-community/Gemma3-1B-IT](https://huggingface.co/litert-community/Gemma3-1B-IT).
   Necesitas una cuenta y aceptar los **Términos de uso de Gemma**. Usa Wi-Fi.
2. Abre WasiTutor → **Inicio → Cerebro de Kawsay → Cargar modelo (.task)**.
3. Selecciona el archivo desde *Descargas*. La app lo copia a su almacenamiento interno.
4. Cuando termine, borra el archivo de *Descargas* para recuperar espacio.

Listo: el Tutor ya responde con Gemma, **sin internet**. Puedes comprobarlo activando el modo avión.

> **Alternativa por USB (para instalar en varios teléfonos):**
> ```bash
> adb shell mkdir -p /data/local/tmp/llm
> adb push gemma3-1b-it-int4.task /data/local/tmp/llm/
> ```
> La app detecta el modelo en esa ruta automáticamente.

## B. Compilar desde el código

**Requisitos:** Android Studio (Ladybug o más nuevo), JDK 21 y **Flutter 3.35.7**.

> Flutter 3.36 y posteriores exigen Gradle 9, incompatible con el conjunto de herramientas Android
> de este proyecto (AGP 8.7.3 / Gradle 8.9). Usa 3.35.7 o fija esa versión con `fvm`.

```bash
# 1. Generar el host Android del módulo Flutter (no viene en el repositorio)
cd flutter_module
flutter pub get

# 2. Compilar e instalar
cd ..
./gradlew :app:assembleDebug      # en Windows: .\gradlew.bat
./gradlew :app:installDebug
```

Android Studio: abre la carpeta **`Waki_Tutor`** (no la carpeta que la contiene) y espera el
*Gradle Sync*. `local.properties` se genera solo.

### Pruebas

```bash
./gradlew :app:testDebugUnitTest          # pruebas Kotlin
cd flutter_module && flutter analyze && flutter test   # análisis y pruebas Flutter
```

---

## Tecnologías

- **Flutter** (interfaz) sobre host **Android nativo**, con puente Kotlin para capacidades del sistema
- **Google AI Edge – MediaPipe** `tasks-genai` con **Gemma 3 1B (INT4)**
- Kotlin · Jetpack Compose (referencia visual durante la migración) · Hilt
- **Room** con búsqueda de texto completo (FTS4) y base de datos precargada
- Text-to-Speech nativo de Android (voz sin internet)

**Sin permiso de INTERNET en el manifiesto**: la app no puede conectarse aunque quisiera.

## Estructura

```
app/src/main/
├── assets/
│   ├── curriculum/ruta_primaria.json     # 144 preguntas de la Ruta (1.º–6.º, 4 áreas)
│   ├── datasets/minedu_brecha_rural.db   # escuelas rurales (precargada en Room)
│   ├── diccionario/quechua_es.tsv        # diccionario español ↔ quechua sureño
│   ├── biblioteca/fichas.json            # fichas de lectura
│   └── prompts/                          # instrucciones para Gemma (editables sin tocar código)
└── java/pe/kawsayedge/app/
    ├── data/       # IA local (Gemma), Room, contenido y progreso
    ├── domain/     # modelos, parsers, reglas de la Ruta, diccionario, casos de uso
    └── ui/         # puente Flutter, pantallas Compose de referencia, tema y mascota

flutter_module/lib/                        # interfaz principal (Flutter)
docs/handoff/                              # estado de implementación y plan de mejoras
```

## Personalizar el contenido

- **Instrucciones del Tutor:** `app/src/main/assets/prompts/*.txt`, texto plano.
  Variables: `{{COLEGIO}}`, `{{DISTRITO}}`, `{{DEPARTAMENTO}}`, `{{NIVEL}}`, `{{LENGUA}}`.
  Si cambias el formato de respuesta, actualiza también `domain/parser/GemmaOutputParsers.kt` y sus
  pruebas.
- **Preguntas de la Ruta:** `assets/curriculum/ruta_primaria.json` (`p` pregunta, `o` opciones,
  `r` índice correcto, `e` explicación). `LearningContentTest` valida el archivo.
- **Diccionario quechua:** `assets/diccionario/quechua_es.tsv`.

## Estado del proyecto

- **Comprobado en dispositivo:** instalación, arranque, Ruta con lecciones locales, Retos, Lecturas,
  perfiles con progreso separado, persistencia, y **respuestas reales de Gemma 3 1B en el teléfono**.
- **En curso:** equivalencia visual completa entre la interfaz Flutter y la referencia Compose.
- **Pendiente:** contenido curricular validado por grado y área, revisión del quechua por hablantes
  nativos, y voz en quechua (hoy la lectura en voz alta es en español).

El detalle, con fechas y evidencia, está en [`docs/handoff/ESTADO_IMPLEMENTACION.md`](docs/handoff/ESTADO_IMPLEMENTACION.md).

Los datos de escuelas incluidos son **ocho ejemplos** con la estructura de los Datos Abiertos del
MINEDU (ESCALE); no constituyen un padrón completo.

---

## Licencia

Código bajo licencia [MIT](LICENSE) — ver el archivo `LICENSE` para el texto completo.

El modelo **Gemma** no forma parte de este repositorio y se distribuye por separado bajo los
[Términos de uso de Gemma](https://ai.google.dev/gemma/terms). Si compartes el archivo del modelo,
debes acompañarlo de esos términos.

La tipografía **Nunito** se incluye bajo la [SIL Open Font License](docs/fonts/Nunito-OFL.txt).
