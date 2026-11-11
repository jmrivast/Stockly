# Persona 2: agregar y editar productos

Depende del modelo y repositorio de persona1. Integrar primero ese PR en main; después cambiar la base de este PR de persona1 a main e integrarlo.

`AddProductScreen` y `EditProductScreen` reutilizan `ProductForm` para mantener una sola implementación de validaciones, controles y guardado. Reciben el repositorio por constructor, lo que permite pruebas sin base de datos ni plugins. La app utiliza una instancia SQLite compartida.

Nombre y categoría son obligatorios después de quitar espacios. Precio acepta punto o coma decimal, debe ser finito y no negativo. Cantidad debe ser un entero no negativo dentro del rango SQLite. Editar conserva id y mínimo de stock. Durante el guardado se bloquean nuevos envíos y la salida del formulario para evitar operaciones duplicadas.

Al guardar correctamente, el formulario devuelve true al inventario, que recarga el repositorio, limpia los filtros y muestra un SnackBar de éxito. Si falla, conserva los datos y muestra un SnackBar de error para poder reintentar. El panel recarga sus indicadores al regresar del inventario. Las categorías se derivan de los productos existentes.

## Comprobar

1. Ingresar con un correo válido y una contraseña no vacía (acceso demostrativo).
2. En Gestionar productos, pulsar Agregar producto. Intentar guardar vacío y con precio/cantidad inválidos.
3. Guardar Café, categoría Alimentos, precio 12,50 y cantidad 3. Comprobar el mensaje y el registro en inventario.
4. Pulsar Editar Café, modificar sus datos y guardar. Debe actualizarse la misma fila.
5. Volver al panel para comprobar cantidades/categorías. Cerrar la app completamente y reabrir: el producto editado debe conservarse.

Ejecutar `flutter analyze`, `flutter test` y `flutter build apk --debug`. Las pruebas cubren agregar/editar y refrescar inventario, validaciones y errores recuperables, además de las pruebas SQLite de persona1 y la navegación existente. La reapertura se comprueba automáticamente sobre un archivo SQLite real; el recorrido de cierre/reinicio de la app en teléfono queda como comprobación manual.
