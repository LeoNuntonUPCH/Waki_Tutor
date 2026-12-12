# Estado del equipo · 12/12/2026

## 3.5 · Resultados validados

El usuario confirmó «3.5 validado» para WasiTutor_35_debug.apk de 83e83a8. El [PR #2](https://github.com/LeoNuntonUPCH/Wasi_Tutor/pull/2) parte de prototype y conserva la muestra de semillas, sin cambios en los paquetes. Ver [pruebas y pasos](PRUEBAS_35.md) y [evidencia técnica](ESTADO_IMPLEMENTACION.md).

## Cobertura en ramas separadas

| Lote | Revisión consultada | Por recorrido ES/QU | Siguiente paso |
|---|---|---|---|
| 3.3 · Claude | developer en f4d08c5 | 10/144 clases, 100 preguntas de cantidad | Completar 1.º y presentar el PR de contenido hacia prototype desde feature/primer-grado. |
| 3.4 · Antigravity | feature/sexto-grado en 77d96a7 | 144/144 clases, 1 440 preguntas | Presentar el PR hacia prototype con las pruebas del contrato. |

Se usaron copias aisladas y el validador de la rama de resultados. En 1.º se conservaron las dos variantes de la muestra. En 6.º pasó `dart tool/validate_curriculum.dart 6 --complete`. La cobertura estructural no acredita revisión pedagógica ni lingüística.

Cada responsable comunica cantidades y pruebas en su PR. Solo integración actualiza este documento. 3.6 queda pendiente de ambos grados completos e integrados.
