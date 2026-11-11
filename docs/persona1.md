# Persona 1: productos y almacenamiento

`Product` valida nombre, categoría, precio finito no negativo y cantidades no negativas. El id lo asigna el repositorio al insertar. `stock <= minimum` indica stock bajo.

`ProductRepository` ofrece agregar, listar/buscar, consultar por id, actualizar y eliminar. `InMemoryProductRepository` conserva una lista temporal para el primer encuentro. `SqliteProductRepository` usa el mismo contrato con la tabla `products`, consultas parametrizadas y resultados booleanos para registros inexistentes.

`DatabaseHelper` abre `stockly.db` en el directorio privado de bases de datos de la aplicación usando sqflite. El esquema comienza en versión 1; cambios futuros requieren incrementar la versión y agregar una migración. No se insertan datos de demostración en el inventario real.

Las pantallas de demostración se conectan en persona2. La persistencia está destinada a Android/iOS; el navegador no tiene una implementación SQLite en esta entrega.

## Comprobación

Ejecutar `flutter analyze` y `flutter test`. Las pruebas cubren CRUD en ambas implementaciones, búsqueda sin tildes, datos inválidos y cierre/reapertura de un archivo SQLite real. La conexión FFI se utiliza únicamente en pruebas de escritorio, no en la app Android.

Comprobación manual al integrar la interfaz: agregar un producto, cerrar completamente la app, abrirla otra vez y verificar sus datos. Repetir después de editar y eliminar. Desinstalar la app elimina su base local.
