# Plan de mejoras y cambios de WasiTutor

**Estado:** propuesta acordada; todavía no es una descripción de funciones implementadas.  
**Contexto:** hackathon DevFest Lima, tracks *IA para Impacto Social* e *IA Local e Inteligencia Edge*.
**Fase 3 aprobada:** [FASE3_MALLA_RUTA_ACUERDOS.md](FASE3_MALLA_RUTA_ACUERDOS.md) concreta el currículo y la Ruta; [ESTADO_IMPLEMENTACION.md](ESTADO_IMPLEMENTACION.md) registra qué está realmente implementado.

## Acuerdo de desarrollo y comprobación (12/12/2026)

- El agente se encarga del desarrollo completo: revisar el código fuente, implementar y corregir, y realizar análisis y compilación técnica de los cambios.
- La persona propietaria realiza las auditorías visuales y las pruebas **a nivel de usuario** en su celular. El agente avisará cuando haya una versión lista y dará una lista breve de acciones a comprobar; la persona compartirá capturas, archivos o fallos observados.
- No marcar una pantalla o función como validada en el teléfono hasta recibir evidencia de esa comprobación. Registrar por separado lo que pasó análisis/compilación y lo que fue comprobado por la persona usuaria.
- Trabajar por lotes de funciones relacionadas y evitar repetir pruebas técnicas que ya pasaron si el cambio no las afecta.

## Decisiones confirmadas

- WasiTutor será una aplicación **Flutter para Android**. Kotlin se usará únicamente como puente hacia la inferencia local de Google AI Edge.
- La app debe funcionar **sin internet** después de instalarla y transferir el modelo una vez desde la laptop al teléfono por USB. Las actualizaciones por Wi-Fi serán opcionales.
- Se conservarán el diseño, la navegación y las funciones de la app Android actual. El código fuente existente será la referencia funcional principal; Stitch servirá de referencia visual complementaria.
- La fase 3 prioriza **1.º y 6.º de primaria** como grados jugables; 2.º a 5.º se mostrarán «en preparación». El alcance detallado y la distribución aprobada están en [FASE3_MALLA_RUTA_ACUERDOS.md](FASE3_MALLA_RUTA_ACUERDOS.md).
- La Ruta se organiza por **grado → curso → competencia → clase → preguntas**, sin prerrequisitos entre clases. Las clases mostrarán un objetivo de aprendizaje, no una semana.
- El quechua sureño de Cusco debe estar presente en la interfaz, las actividades y el Tutor por texto. Los textos y audios se revisarán con una persona hablante de esa variante.
- La voz en quechua, tanto entrada como salida, es una función objetivo. Se mostrará como operativa en la demo solo después de comprobarla offline en el teléfono real.
- Se compararán **Gemma 3 y Gemma 4 en el teléfono de la demo** antes de elegir el modelo.
- Cada niño tendrá un perfil visible que pida **solo su nombre** y mantenga su progreso separado.

## 1. Aplicación y diseño

Migrar la aplicación principal de Kotlin/Jetpack Compose a Flutter, conservando:

- Identidad visual de WasiTutor y el personaje Kawsay.
- Pantallas de carga, Inicio y contexto escolar, Ruta y lecciones, Tutor IA, Retos, Lecturas o resúmenes, y gestión del paquete offline.
- Navegación, progreso, selección de colegio, cambio de idioma y los controles visuales existentes.

Antes de migrar cada pantalla, elaborar una lista de sus estados, acciones y datos a partir de los archivos fuente Android. La interfaz Flutter deberá cubrir esas funciones, además de seguir los diseños de Stitch cuando aporten detalles que no estén en la app actual.

Kotlin quedará concentrado en un puente Android para importar, cargar y ejecutar el modelo local. La elección de un paquete Flutter mantenido por terceros no sustituirá automáticamente ese puente: el requisito del proyecto es priorizar herramientas de Google en el producto.

## 2. Primera apertura, idiomas y perfiles

En la **primera apertura tras instalar**, presentar dos botones: «Hablo castellano» y su equivalente escrito en quechua sureño para «Hablo quechua». La redacción quechua deberá validarse antes de publicarse.

La elección de lengua materna será **común al teléfono**, se guardará localmente y podrá corregirse desde Ajustes sin repetir la pantalla inicial. Al elegir quechua, se habilitará el área **Castellano como segunda lengua** en la Ruta.

El selector cotidiano **español ↔ quechua** seguirá disponible en la app. Cambiar el idioma visible no modificará la lengua materna configurada ni la malla asignada.

Los perfiles pedirán únicamente el nombre del niño. La app conservará por separado su avance, resultados y actividades, sin pedir datos personales adicionales para crear el perfil.

## 3. Malla curricular y Ruta

Tomar como marco el [Currículo Nacional de la Educación Básica](https://www.minedu.gob.pe/curriculo/pdf/curriculo-nacional-de-la-educacion-basica.pdf#page=163) y el [Programa Curricular de Educación Primaria](https://www.minedu.gob.pe/curriculo/pdf/programa-nivel-primaria-ebr.pdf). La decisión vigente para esta fase está detallada en [FASE3_MALLA_RUTA_ACUERDOS.md](FASE3_MALLA_RUTA_ACUERDOS.md):

- Grados jugables: **1.º y 6.º**. Grados 2.º–5.º: visibles como «en preparación».
- Seis cursos por estudiante: Personal Social; Comunicación en su lengua materna; **Inglés si la lengua materna es castellano o Castellano como segunda lengua si es quechua**; Matemática; Ciencia y Tecnología; Educación Religiosa. Esta última se trata como curso ordinario. **Educación Física y Arte y Cultura quedan fuera de WasiTutor en esta versión**, aunque figuren en el programa oficial.
- Ruta por grado → curso → competencia → clase → preguntas. Cada clase disponible puede abrirse libremente, según lo que el docente esté trabajando. Se proyectan **5–10 clases por competencia**, con la distribución aprobada en el documento de fase 3.
- Cada clase de este prototipo tendrá **10 preguntas estáticas**; se podrá variar su orden. La ampliación futura del banco es de 50 por clase. El check indica que se completó la clase y una ronda, mientras los aciertos y el nivel de práctica se registran por separado.
- El nivel orientativo de la ronda se calcula como C: 0–2, B: 3–5, A: 6–8, AD: 9–10 aciertos. Se puede compartir una imagen del resultado desde Android. Este cálculo no es una calificación oficial de la competencia.
- El acceso contextual a Kawsay desde una clase se mostrará como pendiente de la integración de la fase 4.

El contenido de esta fase es un **borrador de prototipo**, pendiente de revisión pedagógica y lingüística. Esta condición se documentará aquí y en el estado de implementación, sin mostrar avisos de revisión a los niños. Los ejercicios serán originales. Los materiales del MINEDU servirán de referencia pedagógica y se verificará la licencia antes de redistribuir cualquier texto, imagen o actividad. Los libros de editoriales privadas, como Santillana, no se incorporarán sin permiso de uso.

## 4. Tutor IA y modelo local

El proyecto Android actual utiliza MediaPipe con Gemma 3 y archivos `.task`. Para probar Gemma 4, Google documenta LiteRT-LM con archivos `.litertlm`; esto exige adaptar el puente Kotlin y el empaquetado del modelo. [Gemma 4 en LiteRT-LM](https://developers.google.com/edge/litert-lm/models/gemma-4) · [Guía de Android](https://developers.google.com/edge/litert-lm/android).

Comparar ambos modelos en **el teléfono objetivo** con las mismas preguntas de 1.º en español y quechua. Registrar:

- Compatibilidad y arranque del motor.
- Espacio ocupado y memoria utilizada.
- Tiempo hasta la primera respuesta y fluidez.
- Exactitud educativa, seguridad de las respuestas y calidad del quechua.

Elegir el modelo según esas pruebas, no por ser la versión más reciente. Gemma 4 E2B ocupa aproximadamente 2,58 GB según Google; las cifras de rendimiento publicadas para otros teléfonos no sustituyen la prueba en el dispositivo de la demo.

La instalación acordada es **app + archivo de modelo transferido una vez por USB**. Tras eso, la app debe abrir, cargar el modelo, responder y guardar el progreso en modo avión. Diferenciar explícitamente una respuesta generada por Gemma de una actividad curricular guardada o una respuesta de respaldo; estas últimas no prueban inferencia local.

Los prompts del Tutor se definirán y evaluarán primero en Google AI Studio, incluidos ejemplos en quechua, antes de integrarlos al código. No se contempla un backend en la nube ni ajuste fino del modelo para este prototipo.

## 5. Quechua y voz

Revisar con una persona hablante de quechua sureño de Cusco la interfaz, los contenidos, las instrucciones al modelo y una muestra de respuestas generadas. Documentar correcciones y variantes usadas.

La aplicación Android actual tiene lectura mediante Android Text-to-Speech, pero usa una voz en español; no equivale a voz quechua validada ni a entrada por micrófono. Investigar y probar por separado:

1. **Entrada:** reconocimiento de voz en quechua sin conexión.
2. **Salida:** lectura inteligible en quechua sin conexión.
3. **Uso educativo:** comprensión de niños y revisión por hablantes de la variante elegida.

Si alguna prueba falla, conservar la función como objetivo de desarrollo y comunicar su estado real. La interfaz y el Tutor por texto en quechua siguen siendo requisitos fundamentales.

## 6. Datos locales y estado real del repositorio

La app actual contiene una base con **ocho escuelas de ejemplo**. Sustituirla por datos escolares verificables del MINEDU o identificar claramente los registros de demostración. Mantener el almacenamiento de escuelas, perfiles, malla y progreso en el dispositivo.

El código Android existente implementa cuatro áreas y una Ruta fija de trece paradas por grado. También usa Gemma 3 mediante MediaPipe y presenta respuestas de respaldo cuando falta el modelo. Esas funciones son punto de partida para la migración, **no evidencia de que la nueva arquitectura o Gemma 4 estén terminados**.

## 7. Orden de trabajo

1. Inventariar pantallas, estados y funciones del código Android; preparar la correspondencia con Flutter.
2. Crear la app Flutter y reproducir diseño, navegación, perfiles, idiomas y almacenamiento local.
3. Implementar el alcance de [fase 3](FASE3_MALLA_RUTA_ACUERDOS.md): Ruta y contenido de prototipo para 1.º y 6.º, con 2.º–5.º en preparación y el curso de segunda lengua según la lengua materna.
4. Integrar el puente Kotlin y comparar Gemma 3 con Gemma 4 en el teléfono real.
5. Validar textos, respuestas y voz en quechua sureño.
6. Probar el flujo completo en **modo avión**: abrir la app, seleccionar perfil, cambiar idioma, avanzar en la Ruta, resolver un reto, consultar al Tutor y conservar el progreso.
7. Actualizar `AGENTS.md` y `README.md` para reflejar el stack Flutter, la malla por competencias, la instalación por USB, las fuentes y las funciones efectivamente verificadas. Preparar la evidencia y el repositorio para la entrega del hackathon.

## 8. Criterios para afirmar que la demo está lista

- Diseño y funciones acordadas disponibles en la app Flutter sin pérdida de navegación esencial.
- El contenido de 1.º y 6.º que se presente como jugable está vinculado a competencias del MINEDU; su revisión pedagógica y lingüística pendiente se declara en la documentación del prototipo.
- Un modelo Gemma real responde localmente en el teléfono, con evidencia de prueba en modo avión.
- Se puede crear más de un perfil por nombre y el progreso no se mezcla.
- El cambio cotidiano español ↔ quechua funciona y no altera la lengua materna configurada.
- El estado de la voz quechua se comunica según las pruebas reales, sin simular reconocimiento o síntesis.
- El README permite reproducir la instalación de la app y la transferencia del modelo.

## Riesgos principales

| Riesgo | Respuesta propuesta |
|---|---|
| Gemma 4 no cabe o funciona lentamente en el teléfono objetivo | Medirlo en el dispositivo y conservar Gemma 3 como candidato si ofrece una demo más fiable. |
| Migrar a Flutter puede perder funciones de la app nativa | Usar inventario y lista de equivalencia por pantalla antes de dar la migración por terminada. |
| El alcance de 1.º y 6.º comprende cientos de clases de prototipo | Seguir la distribución aprobada en el documento de fase 3; registrar con precisión qué se implementó y probó antes de la presentación. |
| Quechua y voz pueden contener errores lingüísticos | Revisar textos y audios con hablantes; anunciar la voz solo tras pruebas offline. |
| Materiales educativos pueden tener restricciones de reutilización | Elaborar actividades originales y verificar la licencia de cualquier material incorporado. |

## Referencias del proyecto

- [AGENTS.md](AGENTS.md): objetivo, stack y alcance inicial.
- Código Android actual: `C:\Users\leona\Downloads\WasiTutor-Android-Proyecto\WasiTutor`.
- [Currículo Nacional de la Educación Básica](https://www.minedu.gob.pe/curriculo/pdf/curriculo-nacional-de-la-educacion-basica.pdf).
- [Programa Curricular de Educación Primaria](https://www.minedu.gob.pe/curriculo/pdf/programa-nivel-primaria-ebr.pdf).
- [LiteRT-LM en Android](https://developers.google.com/edge/litert-lm/android).

## Integración técnica del compañero (12/12/2026)

Se preservan los acuerdos de fase 2 y 3. La integración selectiva del tutor y su adaptación a perfiles se registra en [INTEGRACION_COMPANERO.md](INTEGRACION_COMPANERO.md). El código y APK están listos para la comprobación manual descrita allí. El contenido completo de los grados y la tarjeta compartible continúan en sus lotes 3.3–3.5; no se dan por terminados con esta integración.

### Ajuste de regreso por suspensión (12/12/2026)

Por indicación del usuario, el regreso tras 5–10 segundos ya no muestra carga. Se quitó la carga duplicada de Flutter y Android solo muestra la pantalla de regreso tras 5 minutos continuos en segundo plano. Se mantiene el arranque inicial. Se repitieron 6 pruebas Flutter afectadas; análisis limpio, 33 pruebas Kotlin aprobadas y APK recompilado. Guía y huella actualizadas en `INTEGRACION_COMPANERO.md` y `ENTREGA_INTEGRACION.json`. Pendiente validación manual: regreso a los 10 segundos, tras 5 minutos y conservación de pantalla/perfil.


## Lote 3.2.1 · 12/12/2026

[Base cooperativa](DESARROLLO_COOPERATIVO.md) preparada con paquetes JSON por grado y curso, muestra ES/QU y validador. Ver [estado del equipo](ESTADO_COOPERATIVO.md). 3.3, 3.4 y 3.5 pueden avanzar en paralelo. Validación manual pendiente.
