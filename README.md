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

En muchas escuelas rurales del Perú no hay internet. **WasiTutor** lleva el aprendizaje y un tutor
con inteligencia artificial **dentro del teléfono**: las clases viven en la app y el modelo
**Gemma 3** corre localmente con Google AI Edge (MediaPipe), así que todo funciona **sin conexión**.

La app trabaja en **castellano y en quechua**, y adapta sus ejemplos a la escuela del estudiante
(distrito, región y lengua).

No reemplaza al docente: lo acompaña.

## Qué hace cada pestaña

| Pestaña | Qué hace |
|---|---|
| **Inicio** | Perfil del estudiante, avance con estrellas y racha, elección de escuela, lengua materna, acceso a *Lecturas* y al *Cerebro de Kawsay*. |
| **Ruta** | El camino de aprendizaje: eliges curso y recorres sus tramos clase por clase, con explicación, ejemplo, práctica guiada y 10 preguntas. |
| **Tutor** | Preguntas libres a Kawsay. Responde con el modelo local usando ejemplos de tu comunidad, y puede leerlo en voz alta. |
| **Retos** | Práctica suelta por curso, grado y dificultad, con corrección y explicación. |

Cada niño puede tener su **perfil propio**, con progreso separado, pidiendo solo su nombre.

### El avance no se pierde

Si el estudiante sale a media clase, apaga el teléfono o se queda sin batería, al volver la app le
ofrece **«Continuar donde quedaste»** o **«Empezar de nuevo»**. Se guarda por perfil y por clase, y
no caduca.

### El tutor no inventa números ni datos

Un modelo de 1B es cálido y breve, pero no es confiable en aritmética ni en fechas. Por eso:

- **Las cuentas las calcula la app**, no el modelo. `12 × 8` responde 96, siempre.
- **Si el dato no está en el material verificado**, Kawsay dice que no está seguro y manda a
  preguntar al profe, en vez de inventar un nombre o un año.
- **Las explicaciones y la conversación sí las redacta Gemma**, que es donde aporta.

La app siempre indica de dónde vino la respuesta: de Gemma, calculada por WasiTutor, o del modo
básico sin IA.

---

## El contenido

Las clases están guardadas en el teléfono, en **castellano y en quechua**.

| Grado | Clases | Preguntas |
|---|---|---|
| 1.º | 288 | 2 880 |
| 4.º | 288 | 2 880 |
| 6.º | 288 | 2 880 |

Siete cursos por grado: **Personal Social, Comunicación, Matemática, Ciencia y Tecnología,
Educación Religiosa**, más **Inglés** o **Castellano como segunda lengua** según la lengua materna
elegida (con castellano aparece Inglés; con runasimi, Castellano como segunda lengua).

Cada curso se divide en tramos, uno por competencia del currículo. Cada clase trae título,
objetivo, explicación, ejemplo, práctica guiada, cierre y 10 preguntas con su explicación.

> Los grados 2.º, 3.º y 5.º aparecen como *en preparación*: la estructura existe y las clases están
> pendientes de redacción.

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
# 1. Preparar el módulo Flutter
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
./gradlew :app:testDebugUnitTest                       # pruebas Kotlin

cd flutter_module
dart run tool/validate_curriculum.dart                 # cobertura de clases por grado y lengua
flutter analyze
flutter test                                           # incluye comparaciones visuales
```

`validate_curriculum.dart` recorre el catálogo y reporta cuántas clases encuentra de las 144 que
espera cada lengua en cada grado. Acepta `1`, `4`, `6` para revisar un grado, y `--complete` para
fallar si falta alguna.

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
│   ├── curriculum/ruta_primaria.json     # banco de preguntas de la Ruta clásica
│   ├── datasets/minedu_brecha_rural.db   # escuelas rurales (precargada en Room)
│   ├── diccionario/quechua_es.tsv        # diccionario castellano ↔ quechua sureño
│   ├── biblioteca/fichas.json            # fichas de lectura verificadas
│   └── prompts/                          # instrucciones para Gemma (editables sin tocar código)
└── java/pe/kawsayedge/app/
    ├── data/       # IA local (Gemma), Room, contenido y progreso
    ├── domain/
    │   ├── tutor/MathFacts.kt       # resuelve las operaciones de la pregunta
    │   ├── tutor/DirectAnswers.kt   # respuestas que no pasan por el modelo
    │   └── parser/                  # recorte de respuestas y control de origen
    └── ui/         # puente Flutter, pantallas Compose de referencia, tema y mascota

flutter_module/
├── assets/curriculum/grade_{1,4,6}/*.json    # las clases, un archivo por curso
├── lib/
│   ├── main.dart             # pestañas, perfiles, tutor, retos, lecturas
│   ├── learning_catalog.dart # cursos, competencias e identificadores de clase
│   ├── learning_route.dart   # el camino de aprendizaje y la clase
│   ├── curriculum_pack.dart  # carga y valida los archivos de clases
│   ├── results/              # tarjetas de resultado por perfil y clase
│   └── kawsay_mascot.dart    # la mascota
└── tool/validate_curriculum.dart

docs/handoff/                 # estado de implementación y acuerdos del equipo
```

## Personalizar el contenido

### Las clases

Están en `flutter_module/assets/curriculum/grade_<grado>/<curso>.json`, una lista de objetos:

```json
{
  "title": "Contamos hasta cinco",
  "objective": "Contar hasta cinco objetos tocando cada uno una sola vez.",
  "explanation": "Toca cada cosa mientras dices un número…",
  "example": "Hay tres papas: ● ● ●…",
  "guidedPractice": "Levanta dos dedos y cuéntalos en voz alta…",
  "learned": "Ahora puedo contar hasta cinco objetos.",
  "id": "g1.math.es.quantity.l01",
  "curricularReference": "https://…#page=140 — Matemática, resuelve problemas de cantidad…",
  "questions": [
    { "prompt": "¿Cuántas papas hay?", "options": ["1", "2", "3", "4"], "correctIndex": 1,
      "explanation": "Tocas dos veces: uno, dos." }
  ]
}
```

El identificador manda: `g<grado>.<curso>.<lengua>.<competencia>.l<NN>`. La lengua es `es` o `qu`
según la lengua materna, salvo Inglés (`en`) y Castellano como segunda lengua (`es`), que existen
en una sola variante.

`curriculum_pack.dart` rechaza el archivo **completo** si una clase falla, así que cuida esto:

- 10 preguntas por clase, con enunciados distintos dentro de la clase.
- 4 opciones distintas, comparadas **sin distinguir mayúsculas**.
- `correctIndex` entre 0 y 3, y ningún texto vacío.
- `curricularReference` debe empezar con la URL del programa curricular del MINEDU seguida de
  `#page=<número>`.

Después de editar, corre `dart run tool/validate_curriculum.dart`.

### El tutor

- **Instrucciones:** `app/src/main/assets/prompts/*.txt`, texto plano. Variables: `{{COLEGIO}}`,
  `{{DISTRITO}}`, `{{DEPARTAMENTO}}`, `{{NIVEL}}`, `{{LENGUA}}`.
- **Operaciones que reconoce:** `domain/tutor/MathFacts.kt` (`×`, `x`, `*`, `por`, `+`, `menos`,
  `entre`…).
- **Cuándo no responde el modelo:** `domain/tutor/DirectAnswers.kt`, con sus pruebas en
  `DirectAnswersTest`.
- **Fichas verificadas:** `assets/biblioteca/fichas.json`.
- **Diccionario quechua:** `assets/diccionario/quechua_es.tsv`.

## Estado del proyecto

**Comprobado en dispositivo:** instalación, arranque, camino de aprendizaje con las clases locales,
Retos, Lecturas, perfiles con progreso separado, continuar una clase a medias, y **respuestas reales
de Gemma 3 1B en el teléfono**.

**Pendiente:**

- **Revisión del quechua** por docentes EIB hablantes nativos: las clases en quechua son borradores.
- **Verificar las páginas del Programa Curricular** citadas: hoy se cita la página de inicio de cada
  área, no la de cada competencia.
- Clases de 2.º, 3.º y 5.º grado.
- Voz en quechua: hoy la lectura en voz alta usa la voz del sistema en castellano.

El detalle, con fechas y evidencia, está en
[`docs/handoff/ESTADO_IMPLEMENTACION.md`](docs/handoff/ESTADO_IMPLEMENTACION.md).

Los datos de escuelas incluidos son **ocho ejemplos** con la estructura de los Datos Abiertos del
MINEDU (ESCALE); no constituyen un padrón completo.

---

## Licencia

Código bajo licencia [MIT](LICENSE) — ver el archivo `LICENSE` para el texto completo.

El modelo **Gemma** no forma parte de este repositorio y se distribuye por separado bajo los
[Términos de uso de Gemma](https://ai.google.dev/gemma/terms). Si compartes el archivo del modelo,
debes acompañarlo de esos términos.

La tipografía **Nunito** se incluye bajo la [SIL Open Font License](docs/fonts/Nunito-OFL.txt).
