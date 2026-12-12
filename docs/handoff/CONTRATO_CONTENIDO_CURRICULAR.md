# Contrato de clases v1

Desde flutter_module, usar assets/curriculum/grade_1 o grade_6. Cada archivo es una lista JSON UTF-8. Una lista vacía deja el curso en preparación. Consultar grade_1/math.json como ejemplo. Conservar la clase de semillas, sus dos variantes y el orden de sus preguntas.

| Archivo | Claves de competencia | Clases por clave | Idiomas |
|---|---|---:|---|
| math.json | quantity, patterns, geometry, data | 10 | es, qu |
| social.json | identity, democraticParticipation, history, environment, economicResources | 5 | es, qu |
| science.json | inquiry, explanation, technology | 8 | es, qu |
| communication.json | oral, reading, writing | 10 | es, qu |
| religion.json | identity, faithExperience | 5 | es, qu |
| english.json | oral, reading, writing | 5 | en |
| spanishSecond.json | oral, reading, writing | 5 | es |

- id estable con formato g{grado}.{archivo sin extensión}.{idioma}.{clave}.l{número de dos cifras desde 01}. Ejemplos g1.math.qu.quantity.l02 y g6.english.en.oral.l01. La lengua materna selecciona el contenido. ES habilita Inglés y QU habilita Castellano. Cambiar la interfaz mantiene la ruta.
- title, objective, explanation y learned son textos originales breves. example y guidedPractice son opcionales. curricularReference comienza con https://www.minedu.gob.pe/curriculo/pdf/programa-nivel-primaria-ebr.pdf#page= seguido de página real, competencia y desempeño. Verificar fuente y grado antes de escribir.
- questions contiene diez objetos ordenados. Cada uno tiene prompt único, options con cuatro textos distintos, correctIndex entero desde 0 hasta 3 y explanation. El cargador deriva .q1 hasta .q10. No cambiar IDs publicados. Evitar preguntas de relleno. La ayuda de segunda lengua usa ejemplos del idioma objetivo.
- Meta de cada grado por recorrido 144 clases y 1440 preguntas. Ambos recorridos juntos requieren 288 registros por grado. La muestra inicial cuenta como una clase por recorrido.

## Comprobación desde flutter_module

Usar flutter pub get al preparar el entorno. Ejecutar dart tool/validate_curriculum.dart 1 o sustituir 1 por 6 para revisar el avance parcial. Agregar --complete para exigir el grado completo. Sin número revisa ambos grados. Ejecutar flutter test test/curriculum_pack_test.dart test/learning_route_test.dart antes de entregar. El validador comprueba estructura y cobertura. La exactitud pedagógica, la página citada y la redacción quechua requieren revisión humana. Si falla un archivo se descarta ese curso en ejecución y se informa del error en los registros.
