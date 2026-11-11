# Verificación de requisitos — Semana 3

La revisión se realizó en persona1, actualizada por avance directo al main que contiene los PR de Jesly, Yessica y la limpieza del PR #5. Hacer fetch descarga referencias remotas, pero no incorpora esos cambios a la rama activa.

| Requisito | Implementación y comprobación |
| --- | --- |
| Modelo Product y lista temporal | lib/models/product.dart; InMemoryProductRepository. CRUD temporal probado en product_repository_test.dart. |
| SQLite, tabla products y CRUD persistente | DatabaseHelper y SqliteProductRepository. Se prueban inserción, búsqueda, edición, eliminación y reapertura del archivo. |
| Agregar/editar y validar campos | AddProductScreen, EditProductScreen y ProductForm. Nombre/categoría obligatorios, precio válido, cantidad entera no negativa; SnackBar de éxito y error. |
| Guardar y reflejar cambios en inventario | Formularios comparten ProductRepository con ProductsScreen; el listado se recarga después de guardar. |
| Listado, onChanged y categorías | ProductsScreen y ProductListController. Búsqueda normalizada y filtros dinámicos. |
| Eliminar con confirmación y estado vacío | Diálogo Cancelar/Eliminar; elimina mediante repositorio y actualiza listado; muestra mensaje si no hay resultados. |
| Detalle con nombre, categoría, precio y stock | ProductDetailScreen consulta por id, muestra mínimo/alerta y abre el formulario de edición. |
| Indicadores y stock bajo | DashboardController calcula productos, categorías, unidades y productos con stock <= mínimo; funciona con productos provenientes de memoria o SQLite. |
| Refrescar detalle y panel | El detalle recarga después de editar; panel/listado recargan al volver de las pantallas que permiten modificaciones. |
| Conexión entre todos los módulos | MyApp comparte repositorio: panel → listado → detalle o formularios → repositorio SQLite. |

## Qué se agregó y por qué

Las funciones solicitadas ya estaban implementadas en main. Se incorporaron a persona1 los cambios de los PR #3 y #4 que aún no estaban en esta rama.

Se agregó integration_test/week3_test.dart porque las pruebas existentes comprobaban la interfaz con un repositorio temporal y la base por separado. Faltaba comprobar el flujo completo con sqflite nativo en Android y la conservación de un producto editado al reiniciar el proceso de la app.

La prueba utiliza exclusivamente stockly_week3_audit.db. No modifica stockly.db ni sus registros. La fase write deja el registro para verificar su persistencia. La fase reopen lo verifica y elimina la base de auditoría al terminar.

## Repetir la comprobación en Android

Con un emulador disponible (reemplazar emulator-5554 si tiene otro id):

```powershell
flutter test integration_test/week3_test.dart -d emulator-5554 --dart-define=AUDIT_PHASE=write --no-uninstall
& "$env:LOCALAPPDATA/Android/Sdk/platform-tools/adb.exe" -s emulator-5554 shell am force-stop com.example.stockly_v2
flutter test integration_test/week3_test.dart -d emulator-5554 --dart-define=AUDIT_PHASE=reopen --no-uninstall
```

También puede ejecutarse sin AUDIT_PHASE para correr ambas fases en una sola sesión; ese modo comprueba reapertura de conexión, pero no un reinicio del proceso.

Comprobaciones adicionales: dart analyze; flutter test test; flutter build apk --debug. La prueba Android compila e instala un APK de pruebas; ejecutar flutter run para volver a abrir la app habitual.

Usar siempre `--no-uninstall`: Flutter desinstala la aplicación después de una prueba de integración si se omite esta opción, y eso borra las bases de datos locales. No representa un cierre normal de la app.

## Resultado de la revisión

- Análisis y formato sin incidencias.
- 22 pruebas de unidad/interfaz aprobadas.
- Fase write aprobada en Android 15, emulator-5554: validación, alta, búsqueda sin tildes, categoría, detalle, edición y actualización de panel/listado.
- Se detuvo el proceso con am force-stop y se volvió a ejecutar con --no-uninstall.
- Fase reopen aprobada: se conservaron nombre, precio y stock editados; se verificó cancelación y confirmación de eliminación y el mensaje de inventario vacío.
- Las comprobaciones de GitHub de main también estaban aprobadas al realizar esta revisión.

La primera ejecución se realizó por error sin --no-uninstall: Flutter desinstaló la app del emulador al terminar. Se corrigió el comando y se repitieron ambas fases correctamente. La desinstalación elimina los datos locales que hubiera en ese emulador; el resultado de persistencia corresponde a la repetición corregida con la instalación conservada.
