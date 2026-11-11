# Yessica: panel y detalle

DashboardController calcula productos, categorías, unidades y stock bajo a partir de Product. El panel obtiene registros del repositorio SQLite compartido y recarga al volver del listado o del detalle.

ProductDetailScreen consulta por id, muestra precio, existencias, mínimo y alerta. Permite editar con el formulario existente y recarga el registro guardado. Maneja errores de lectura y productos inexistentes. Se puede abrir desde las alertas del panel y desde el listado de Jesly.

Las pruebas comprueban indicadores, mínimo inclusivo, navegación desde panel/listado, edición desde detalle con actualización de alertas y un id inexistente.
