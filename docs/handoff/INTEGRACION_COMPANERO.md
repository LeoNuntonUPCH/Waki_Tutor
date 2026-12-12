# Integración del avance del compañero — 12/12/2026

## Alcance y procedencia

Integración selectiva sobre el proyecto local `C:\Users\leona\Downloads\WasiTutor-Android-Proyecto\WasiTutor`, rama `developer`.
Fuente: `LeoNuntonUPCH/Wasi_Tutor`, commit `2a05b874910d1e1aee0f3879b918ca2f9be26774`.
Se leyeron archivos del commit mediante HTTPS; no se ejecutaron pull, push ni cambios de remoto. El origen local sigue apuntando a `LeoNuntonUPCH/Waki_Tutor`.

La versión Flutter del compañero era anterior a nuestros cambios de fase 2 y 3. Se incorporó su ajuste del tutor en el proyecto actual, preservando perfiles, lengua materna, idioma de interfaz, carga nativa y Ruta visual. No se reemplazó el repositorio completo.

## Lotes entregados

1. **Respuesta del tutor:** función del compañero `keepSingleQuestion` y sus tres pruebas. Se aplica al guardado nativo, a la vista Compose de referencia y a la respuesta que recibe Flutter. Conserva una pregunta final y evita cortar una pregunta breve al inicio.
2. **Adaptación a Flutter y perfiles:** identificador de conversación nuevo por instancia del perfil y al pulsar «Nueva conversación». La clave nativa combina conversación, colegio y materia. Una respuesta pendiente de un perfil desmontado no se añade al nuevo perfil. El historial visible guardado permanece; el contexto nativo comienza de nuevo al volver a abrir ese perfil.
   Se registra la procedencia por solicitud, en lugar de asumir que inicializar Gemma significa que generó la respuesta. Tutor muestra «Respuesta básica sin IA» si se utilizó respaldo. Lecturas solo declara generación por el modelo cuando todos los bloques generados aportaron ideas válidas; el glosario puede incluir el respaldo educativo local existente.
   La importación del modelo espera el bloqueo de generación, libera el motor anterior y deja que la siguiente pregunta inicialice el archivo disponible.
3. **Entrega y comprobación:** APK actualizable, instrucciones manuales y registro técnico. La comprobación en teléfono queda a cargo de la persona propietaria.

## Evidencia técnica

- `flutter analyze --no-pub`: sin problemas.
- 28 pruebas Flutter aprobadas: navegación, perfiles y migración, idiomas, catálogo, recorrido de clases, guardado/reintento y aislamiento del tutor. No se ejecutaron capturas automáticas ni auditoría visual del teléfono.
- 33 pruebas Kotlin aprobadas (incluidas cuatro de suspensión): parsers, procedencia, contenido, estado del modelo y fundamentos del tutor.
- La prueba nueva simula el canal Android y comprueba reutilización de conversación, reinicio al borrar y descarte de una respuesta pendiente al cambiar de perfil. No equivale a probar MediaPipe real en el celular.
- La compilación y huella del APK final se registran en `ENTREGA_INTEGRACION.json`.
- Copia previa de los archivos modificados en `devfest/integration_backup/`.

## Cómo comprobarlo en el celular

1. Copia `WasiTutor_integracion_companero_debug.apk` al teléfono, ábrelo desde Archivos e instala como **actualización**. No desinstales ni borres datos. Si Android rechaza la actualización, comparte el mensaje exacto antes de hacer otra acción.
2. Abre WasiTutor. Comprueba que permanecen Ana/Carlos, colegio, idioma y avance. Sal durante 5–10 segundos y vuelve: debe regresar inmediatamente, sin carga. Repite varias salidas breves: no se acumulan. Después deja la app en segundo plano 5 minutos completos y vuelve: debe mostrar brevemente la carga. Si Android cerró el proceso, aparecerá la carga de arranque normal aunque haya pasado menos tiempo.
3. En Ruta, comprueba cuadrícula de cursos, camino por competencias y clases, acceso libre a la clase disponible y su resultado anterior. No deben reaparecer los candados de las 13 paradas antiguas. Las clases sin contenido siguen en preparación.
4. En Tutor, con Ana y un colegio seleccionado, envía una pregunta sencilla. Sin modelo utilizable debe indicar **«Respuesta básica sin IA»**, sin afirmar que respondió Gemma. No elimines un modelo existente para hacer esta comprobación; si ya tienes uno funcional, continúa con el paso siguiente.
5. Con el modelo que usa tu compañero importado y modo avión activado, pregunta «¿Cuánto es 7 más 6?». Comprueba respuesta, etiqueta de procedencia y que no encadene varias preguntas al final. Un archivo presente por sí solo no prueba inferencia real. Si aparece respaldo, anota modelo elegido y captura el mensaje.
6. Con Ana, dile «Para esta conversación mi fruta secreta es mango». Cambia a Carlos con **el mismo colegio y materia** y pregunta «¿Cuál era mi fruta secreta?». No debe recuperar el contexto de Ana. Revisa también que los chats visibles estén separados. Una coincidencia aislada de un modelo no prueba memoria: repite con una frase distinta si hay dudas.
7. En Carlos, pulsa el icono de borrar/nueva conversación y envía otra pregunta. Debe comenzar un contexto nuevo. Puedes cambiar de perfil mientras una respuesta está pendiente: esa respuesta no debe aparecer en el otro perfil.
8. En Lecturas, resume un texto corto. Comprueba el resultado y su indicación de respaldo o generación. Si necesitas cambiar de modelo, impórtalo desde Paquete offline y vuelve a preguntar: la siguiente inferencia debe inicializar el modelo disponible, sin seguir utilizando la instancia anterior.
9. Envíame solo el paso que falló, lo esperado y lo observado, con captura o vídeo si ayuda. Si todo coincide, confirma «integración validada».

## Relación con los otros documentos y siguiente lote

- `ESTADO_IMPLEMENTACION.md`: evidencia del avance y separación entre pruebas técnicas y validación de usuario.
- `PLAN_MEJORAS_WASITUTOR.md`: alcance general; esta integración no cambia los acuerdos.
- `FASE3_MALLA_RUTA_ACUERDOS.md`: conserva el árbol grado → curso → competencia → clase y sus lotes.
- Siguiente desarrollo curricular: **3.3, contenido completo de 1.º**, después 3.4 para 6.º y 3.5 para tarjeta compartible. Esta integración no declara esos lotes implementados ni cierra la fase 3.
- La inferencia real, su velocidad y la calidad de las respuestas requieren la prueba manual del dispositivo. La revisión pedagógica y lingüística continúa pendiente según los acuerdos documentados.


## Ajuste solicitado después de la integración: suspensión

Se elimina la carga de Flutter al reanudar, que reemplazaba temporalmente la pantalla actual. Solo Android decide mostrar la carga de regreso después de 5 minutos continuos en segundo plano, con reloj monotónico que incluye suspensión del teléfono. No se añade una carga al salir ni al alternar pestañas internas. La carga inicial se conserva. El criterio temporal es una regla del producto, no una detección de si Android congeló el proceso.

Las 6 pruebas Flutter afectadas (idiomas, arranque/regreso y sesión del tutor) se repitieron y pasaron; análisis sin problemas. Kotlin: 33 pruebas aprobadas. APK recompilado después de este ajuste; la huella actual está en `ENTREGA_INTEGRACION.json`. Validación en el celular pendiente del usuario.
