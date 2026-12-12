# Fase 3 — Malla curricular, Ruta y clases de WasiTutor

**Estado:** diseño acordado el 12/12/2026; lotes 3.1 y 3.2 comprobados técnicamente; validación de usuario del 3.2 pendiente. Lotes 3.3–3.6 pendientes. La evidencia y continuidad están en [ESTADO_IMPLEMENTACION.md](ESTADO_IMPLEMENTACION.md).  
**Proyecto de código:** `C:\Users\leona\Downloads\WasiTutor-Android-Proyecto\WasiTutor`, rama `developer`. No subir cambios a GitHub por ahora.

## Cómo usar los tres documentos

1. [PLAN_MEJORAS_WASITUTOR.md](PLAN_MEJORAS_WASITUTOR.md) contiene el objetivo general y el orden de fases. Este documento concreta sus decisiones para la **fase 3** y reemplaza las opciones anteriores que discrepen sobre grados, áreas y cantidad de clases.
2. **Este archivo** fija el alcance funcional y curricular acordado antes de programar. Es una especificación, no evidencia de ejecución.
3. [ESTADO_IMPLEMENTACION.md](ESTADO_IMPLEMENTACION.md) registra qué se hizo realmente, con pruebas técnicas y observaciones de la persona propietaria por separado. Consultarlo antes de continuar y actualizarlo después de cada lote; no convertir una intención de este archivo en «implementada» sin comprobarla.

También rige `AGENTS.md` para el contexto técnico del repositorio. Si un documento histórico discrepa con una decisión posterior del usuario, registrar y aplicar la decisión posterior. Conservar Flutter como interfaz y Kotlin como referencia y puente Android; no implementar la inferencia Gemma dentro de esta fase.

## Alcance de la presentación

- La meta de la presentación del **12/12/2026, aproximadamente entre 15:00 y 15:30 (Lima)**, es un prototipo jugable de **1.º y 6.º de primaria**. Los grados 2.º a 5.º permanecerán visibles como «en preparación», sin clases jugables ni progreso ficticio. Si queda tiempo, podrán abordarse después de completar 1.º y 6.º.
- La Ruta se organiza como **grado → curso → competencia → clase → preguntas**. Es una ayuda para practicar a lo largo del año escolar, no una copia de la secuencia de clases de un docente concreto. Cada clase se vincula a competencias y desempeños del [Programa Curricular de Educación Primaria del MINEDU](https://www.minedu.gob.pe/curriculo/pdf/programa-nivel-primaria-ebr.pdf).
- No hay prerrequisitos de avance: un alumno puede abrir cualquier clase disponible de su grado y curso, según lo que indique su docente. Cada perfil mantiene su propio progreso, intentos y resultados.
- Se conservan el aspecto, la navegación y las funciones de la app Flutter actual que no contradigan esta estructura.

## Cursos según lengua materna

Cada estudiante ve seis cursos en cada grado activo:

| Curso | Disponibilidad | Competencias del programa | Clases por competencia | Clases por grado |
|---|---|---:|---:|---:|
| Personal Social | Ambos grupos lingüísticos | 5 | 5 | 25 |
| Comunicación | En la lengua materna configurada: castellano o quechua | 3 | 10 | 30 |
| Inglés **o** Castellano como segunda lengua | Inglés si la lengua materna es castellano; Castellano si es quechua | 3 | 5 | 15 |
| Matemática | Ambos grupos | 4 | 10 | 40 |
| Ciencia y Tecnología | Ambos grupos | 3 | 8 | 24 |
| Educación Religiosa | Ambos grupos; curso ordinario de la Ruta | 2 | 5 | 10 |
| **Total por grado y grupo lingüístico** | | **20** | | **144** |

La meta para **1.º y 6.º** es **288 clases** y **2 880 preguntas estáticas** por recorrido lingüístico, distribuidas como arriba. Inglés y Castellano como segunda lengua son recorridos alternativos según la lengua materna; la estructura curricular debe admitir ambos sin confundirlos. **Educación Física y Arte y Cultura no forman parte de WasiTutor en esta versión**, aunque figuren en el programa oficial. El cambio cotidiano ES/QU de la interfaz no altera la lengua materna ni el curso de segunda lengua asignado.

## Contenido y experiencia de una clase

- Cada clase tiene: identificador estable, grado, curso, competencia y referencia curricular, título entendible para niños, objetivo, explicación breve, ejemplo cercano a su entorno cuando corresponda, práctica guiada opcional según el curso, y una frase sobre lo aprendido.
- La práctica de esta versión contiene **10 preguntas fijas por clase** con respuesta y explicación. Se puede variar su **orden** entre intentos. Con solo diez preguntas, no se promete variedad de contenido entre alumnos. La arquitectura debe permitir ampliar el banco más adelante —meta de 50 preguntas por clase y selección de diez— sin rehacer la Ruta.
- Una clase obtiene su **check** al completar la explicación y una ronda de diez preguntas, con independencia del número de aciertos. El número de aciertos se guarda por separado; repetir una clase no borra su check.
- El resultado de **esa ronda de práctica** se presenta junto con los aciertos exactos: **C = 0–2**, **B = 3–5**, **A = 6–8**, **AD = 9–10**. Es una regla del prototipo para diez preguntas, no una calificación oficial de una competencia por parte del MINEDU o la docente. Usar mensajes de apoyo, especialmente para C.
- Tras terminar, ofrecer **Compartir** para enviar una imagen del resultado mediante el menú de compartir de Android a las apps compatibles instaladas. Incluir nombre del perfil, grado, curso, competencia, clase, fecha, aciertos/10 y nivel de práctica. No exigir servidor ni cuenta. Guardar cada intento si cabe en el plazo; como mínimo conservar y compartir el último resultado por clase y perfil.
- Mostrar la entrada «Pregúntale a Kawsay sobre esta clase», claramente no disponible hasta la integración de Gemma de la fase 4. No presentar ayuda básica como respuesta de Gemma.

## Idiomas, autoría y revisión

- Preparar contenido en castellano y quechua según los recorridos acordados, con preferencia por la variante sureña de Cusco. Su redacción en esta fase es **borrador de prototipo**; la revisión pedagógica y por una persona hablante de quechua queda pendiente. Registrar esta condición en la documentación y en el estado del proyecto, **sin colocar avisos de revisión dentro de la experiencia del niño**.
- Escribir preguntas y explicaciones originales. Usar el currículo y materiales del MINEDU como referencia y anotar la competencia/desempeño que inspira cada clase. No incorporar material de editoriales privadas, como Santillana, sin permiso.
- El tamaño del alcance es alto para el plazo. No declarar terminados grados, clases, traducciones, reportes ni pruebas que no estén realmente implementados. Comunicar con precisión cualquier parte que quede pendiente, sin cambiar silenciosamente el alcance aprobado.

## Ejecución y evidencia

1. Antes de editar, revisar el código actual de Ruta, lecciones, Retos, almacenamiento por perfil y traducciones en el proyecto original; preservar el estado de la fase 2.
2. Modelar identificadores estables para grados, cursos, competencias, clases, preguntas e intentos. Migrar el progreso existente con una correspondencia explícita o conservarlo sin pérdida si no hay equivalencia curricular segura.
3. Implementar 1.º y 6.º con la distribución aprobada, acceso libre a clases y grados 2.º–5.º en preparación. Elaborar los borradores originales y sus referencias curriculares, luego conectar práctica, check, nivel y compartir.
4. Ejecutar análisis, pruebas técnicas pertinentes y compilación del APK. Anotar en [ESTADO_IMPLEMENTACION.md](ESTADO_IMPLEMENTACION.md) qué parte pasó y qué parte no, sin confundirlo con prueba de usuario.
5. Entregar el APK y un paso a paso para que la persona propietaria pruebe en su teléfono: un perfil de 1.º, uno de 6.º, ambos recorridos lingüísticos, abrir clases sin prerequisitos, resolver diez preguntas, ver el nivel, compartir, reabrir para comprobar progreso, y verificar «en preparación» en 2.º–5.º. Registrar después su resultado observado, con capturas o video si informa fallos.

## Lotes de avance de la fase 3

Los lotes siguientes organizan el trabajo; no reducen el alcance aprobado. Cada lote tiene estados **pendiente → en desarrollo → comprobado técnicamente → validado por el usuario**, cuando corresponda una prueba visual. Registrar el estado real en `ESTADO_IMPLEMENTACION.md`, junto con archivos modificados, pruebas, APK disponible y siguiente tarea concreta. No repetir lotes terminados al retomar el trabajo.

| Lote | Trabajo y entregable | Criterio para avanzar |
|---|---|---|
| **3.1 — Estructura y conservación de datos** | Modelos e identificadores de curso, competencia, clase, pregunta e intento; catálogo de 1.º y 6.º; reglas por lengua materna; 2.º–5.º en preparación. Preparar la migración del progreso existente sin pérdida. | El catálogo respeta la distribución aprobada y las pruebas técnicas comprueban la selección de cursos y la conservación de datos por perfil. No atribuir el progreso antiguo a competencias nuevas sin equivalencia comprobada. |
| **3.2 — Navegación y clase completa de muestra** | Pantallas grado → curso → competencia → clase, acceso libre sin candados por avance, explicación, objetivo, diez preguntas, check y resultado C/B/A/AD. Usar una clase completa de muestra para comprobar el flujo antes de cargar todo el contenido. | El recorrido funciona de principio a fin y guarda el resultado del perfil correcto. Entregar APK con pasos de prueba del flujo; la muestra no equivale a completar el contenido de 1.º o 6.º. |
| **3.3 — Contenido completo de 1.º** | Completar las clases y diez preguntas por clase según la tabla aprobada, incluidos los recorridos alternativos Inglés/Castellano y Comunicación según lengua materna. Añadir referencias curriculares y borradores de quechua. | Comprobación automática de cobertura, identificadores, diez preguntas por clase, opciones/respuestas válidas y textos requeridos. Registrar cantidades reales por curso y lengua. Entregar APK y recorrido breve para comprobación del usuario. La revisión pedagógica/lingüística sigue pendiente en documentación. |
| **3.4 — Contenido completo de 6.º** | Aplicar la misma cobertura acordada con objetivos, explicaciones y preguntas propios de 6.º, evitando reutilizar el contenido de 1.º como si fuera adecuado para 6.º. | Mismas comprobaciones de integridad que 3.3 y verificación del cambio de grado sin mezcla de avances. Entregar APK y pasos para probar 6.º. |
| **3.5 — Resultados e imagen compartible** | Compartir el último resultado por clase y perfil mediante el menú Android: nombre, grado, curso, competencia, clase, fecha, aciertos y nivel. Añadir historial de intentos si cabe en el plazo autorizado. | La imagen refleja el intento correcto y se abre el menú de compartir. El usuario comprueba la imagen y el destino disponible en su teléfono. El historial completo es opcional; conservar y compartir el último resultado es obligatorio. |
| **3.6 — Integración, entrega y cierre** | Incorporar la entrada contextual a Kawsay deshabilitada hasta fase 4, comprobar el conjunto de 1.º/6.º y las reglas ES/QU, compilar el APK final y preparar el traspaso al compañero que integra la fase 4. | Análisis y pruebas técnicas pertinentes aprobados; APK final disponible; usuario comprueba los recorridos acordados y se corrigen sus fallos. Actualizar el estado con evidencia técnica y aceptación del usuario por separado. Solo entonces cerrar fase 3. |

**Dependencias:** 3.1 precede a 3.2; 3.3 y 3.4 usan el flujo de 3.2. El desarrollo de 3.5 puede adelantarse después de 3.2 si ayuda a aprovechar el tiempo, pero ambos grados siguen siendo obligatorios. 3.6 reúne todos los entregables anteriores. Las comprobaciones visuales son del usuario: no detener el desarrollo independiente mientras llega su respuesta, pero no cerrar una validación pendiente por silencio.

**Al retomar:** leer primero la fila de fase 3 y el último registro de `ESTADO_IMPLEMENTACION.md`; identificar el lote activo y su siguiente tarea. Si aún no hay registro de ejecución, empezar en **3.1**. Al terminar cada sesión dejar una nota concreta de continuidad, por ejemplo: «3.2 comprobado técnicamente; APK entregado, respuesta del usuario pendiente; siguiente tarea: catálogo y contenido de Matemática de 1.º en 3.3». No pasar a 2.º–5.º ni a inferencia Gemma mientras falten los entregables obligatorios de estos lotes.

## Prompt breve de continuidad

> Trabaja en `C:\Users\leona\Downloads\WasiTutor-Android-Proyecto\WasiTutor`, rama `developer`, sin subir cambios. Lee `AGENTS.md`, `docs/handoff/PLAN_MEJORAS_WASITUTOR.md`, `docs/handoff/FASE3_MALLA_RUTA_ACUERDOS.md` y `docs/handoff/ESTADO_IMPLEMENTACION.md`. El archivo de fase 3 fija el alcance aprobado; el estado indica qué está implementado. Conserva Flutter como interfaz y Kotlin como puente. Implementa la fase 3 por lotes, con pruebas técnicas y APK, sin afirmar que el contenido borrador esté validado. La persona propietaria hará las pruebas en el celular; entrégale pasos concretos y registra sus observaciones separadas de los resultados técnicos.



## Ajuste visual de 3.2 aprobado por el usuario (12/12/2026)

Los cursos se presentan en cuadrícula con ilustración por área (Matemática: +, −, ×, ÷ en cuatro cuadrantes). Al abrir un curso se ve un camino continuo y didáctico: las competencias son tramos y las clases son nodos del sendero. Mostrar avance por curso/competencia, checks y transición al regresar de una clase. Mantener acceso libre, sin convertir el camino en prerrequisitos. Sustituye la presentación anterior en listas apiladas; completar este ajuste antes de avanzar al contenido de 3.3 (1.º) y 3.4 (6.º).


## Lote 3.2.1 · 12/12/2026

[Base cooperativa](DESARROLLO_COOPERATIVO.md) preparada con paquetes JSON por grado y curso, muestra ES/QU y validador. Ver [estado del equipo](ESTADO_COOPERATIVO.md). 3.3, 3.4 y 3.5 pueden avanzar en paralelo. Validación manual pendiente.
