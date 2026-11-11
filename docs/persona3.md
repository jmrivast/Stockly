# Jesly: listado y eliminación

El listado utiliza ProductListController con el ProductRepository compartido. Se conservan búsqueda sin tildes, filtros dinámicos por categoría, formularios actuales y estados de carga/error con reintento.

Eliminar requiere confirmar. El controlador espera la eliminación persistente antes de retirar el producto del listado; un error conserva los datos visibles. Si desaparece la categoría seleccionada, restablece el filtro. Evita operaciones simultáneas y notificaciones después de dispose.

Las pruebas cubren búsqueda y filtros, eliminación real en el repositorio, error recuperable y cancelación/confirmación desde la interfaz, además de las pruebas SQLite y de formularios existentes.
