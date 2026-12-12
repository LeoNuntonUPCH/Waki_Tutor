# 3.5 · Último intento de práctica

## Prueba en el teléfono

1. Instala WasiTutor_35_debug.apk como actualización sin borrar datos. Usa perfiles de prueba y activa el modo avión.
2. Con Ana, abre Ruta → 1.º → Matemática → cantidad → clase 2 (semillas) sin completar la primera. Responde diez preguntas. Comprueba nombre, grado, curso, competencia, clase, fecha local, aciertos y nivel. C corresponde a 0–2, B a 3–5, A a 6–8 y AD a 9–10.
3. Pulsa Compartir imagen. Comprueba que Android muestra el selector y cancela. Vuelve a abrirlo y revisa la imagen en una app compatible sin enviarla. Debe incluir solo la tarjeta. La imagen contiene el nombre del perfil.
4. Vuelve a la clase y busca la tarjeta debajo del botón de práctica. Repite con menos aciertos. Reinicia la app y comprueba que conserva el check y el último intento aunque haya bajado la puntuación.
5. Con Carlos, comprueba que no aparece el resultado de Ana. Completa la misma clase y vuelve a Ana para verificar ambos resultados por separado.
6. Alterna ES/QU en la interfaz. Deben cambiar las etiquetas y mantenerse el recorrido y los datos. Comprueba también la muestra de lengua materna quechua.

## Alcance técnico

La tarjeta reutiliza el último intento del perfil y la clase. Flutter captura solo la tarjeta tras la pulsación. Android usa un PNG único en caché privada, concede lectura temporal de esa URI y abre el selector. Al volver a compartir se eliminan imágenes de más de 24 horas. Android puede liberar la caché antes.

Desde flutter_module ejecutar:

    dart tool/validate_curriculum.dart
    flutter analyze --no-pub
    flutter test --no-pub test/result_card_test.dart test/curriculum_pack_test.dart test/learning_route_test.dart test/learning_catalog_test.dart

Desde la raíz Android ejecutar:

    .\gradlew.bat :app:assembleDebug :app:testDebugUnitTest

El usuario confirmó «3.5 validado» el 12/12/2026 para el APK con la muestra. La revisión lingüística y las pruebas con ambos grados completos siguen pendientes.
