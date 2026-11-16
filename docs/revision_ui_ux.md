# Revisión UI/UX

## Cambios implementados
- Panel: cuatro indicadores compactos, en cuatro columnas desde 640 px útiles; dos columnas en teléfono y una con texto muy ampliado. Se elimina la tarjeta decorativa que desplazaba los datos. Se muestran etiqueta y cifra sin subtítulos redundantes.
- Inventario: nombre, categoría/precio y existencias preceden a las acciones; ver, editar y eliminar se agrupan en una fila de iconos. Cada icono conserva tooltip con nombre del producto, descripción accesible y área táctil Material. Eliminar utiliza el color de error y mantiene confirmación.
- Búsqueda: botón para limpiar. Se diferencia un inventario vacío de una búsqueda sin coincidencias, indicando cómo continuar.
- Navegación: barra inferior también presente en el panel. Anchura útil mayor en tabletas para panel e inventario; acceso y portada conservan lectura estrecha.
- Portada/acceso: menos espacio vacío antes de los campos y de la acción principal, especialmente en pantallas bajas. Correo sin autocorrección y teclado con acción siguiente.

## Revisión del resto del flujo
- Detalle: conserva estado de stock con texto además de color, información agrupada y botón de edición explícito.
- Formularios: conservan etiquetas, validaciones, bloqueo durante guardado, recuperación de errores y mensajes de éxito. No se ocultaron acciones principales tras iconos ambiguos.
- Estado de carga/error: permanece visible y ofrece reintento; no se sustituye un error por un inventario vacío.
- Acceso: sigue identificado como demostración; no se presenta como autenticación real.

## Decisión sobre la cuadrícula
Hay cuatro indicadores, no dieciséis. Se interpreta la petición como cuatro tarjetas en una fila cuando caben; forzar cuatro columnas en 320 px reduce legibilidad. En teléfono se usa 2×2 y con fuente grande se adapta a una columna. Confirmar si el profesor quería otro número de indicadores.

## Límites y siguientes mejoras
El listado monta todas las tarjetas; para inventarios grandes convendrá una lista con construcción bajo demanda. Una segunda etapa puede añadir aviso antes de descartar un formulario modificado. La revisión posterior incorpora el catálogo de categorías y su migración SQLite, descritos abajo.

## Ajustes posteriores a la revisión visual
- Productos: información alineada a la izquierda y acciones en una fila a su derecha.
- Alertas de stock bajo antes de los indicadores, con fondo de advertencia.
- Configuración del panel permite crear y consultar categorías persistentes; también se accede desde los formularios. Se rechazan nombres vacíos y duplicados.
- SQLite pasa de versión 1 a 2: añade categories e importa las categorías existentes sin modificar productos.
- Agregar y editar comparten selector de categoría y cantidad con botones de incremento/decremento y escritura manual.
- Confirmación de eliminación: botones paralelos del mismo ancho, cancelar secundario y eliminar en color de error.
- Verificado: migración de base antigua, reapertura, duplicados, formularios y controles de cantidad; análisis estático y pruebas de interfaz.

- Ajustes finales: encabezado compartido Stockly/configuración, filtros horizontales, precio en línea propia e iconos compactos. Confirmación con advertencia separada y botones sin cortes.
