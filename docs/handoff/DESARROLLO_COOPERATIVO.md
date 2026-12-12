# Trabajo paralelo desde prototype

Parte del mismo commit de prototype después del lote 3.2.1. En un clon limpio, ejecuta git fetch origin y git switch -c NOMBRE origin/prototype. Cada persona crea únicamente su rama y entrega un PR hacia prototype.

| Persona | Rama | Primer entregable |
|---|---|---|
| Claude | feature/primer-grado | 3.3 · grade_1 |
| Antigravity | feature/sexto-grado | 3.4 · grade_6 |
| Codex | feature/resultados-integracion | 3.5 · resultados y compartir |

1. Leer [contrato](CONTRATO_CONTENIDO_CURRICULAR.md), [estado](ESTADO_COOPERATIVO.md) y el PROMPT correspondiente de esta carpeta. Consultar FASE3_MALLA_RUTA_ACUERDOS.md para los criterios de producto.
2. Producir una competencia a la vez. Enviar primero Matemática, luego Comunicación, Ciencia, Personal Social, Religión y los dos cursos alternativos. Cada PR incluye cobertura real, comando ejecutado y pasos para el teléfono. Evitar editar archivos de otro responsable.
3. Para publicar la rama propia usar git push -u origin HEAD. Abrir PR con base prototype. Codex integra y actualiza los documentos comunes. Si cambia el contrato, coordinar antes de editar el cargador.
4. Para 3.6 reunir ambos grados, resultados, acceso contextual a Kawsay todavía inactivo, validación completa, pruebas de perfiles y APK. La persona propietaria valida el teléfono. La inferencia offline y voz corresponden a fases 4 y 5.
