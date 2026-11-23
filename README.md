# Stockly — Inventario local

Versión académica basada en `stockly_v2`, conservando Flutter, Dart y Material 3.

## Diseños editables en Figma

https://www.figma.com/design/612AG886IjMgxNCPRCzxtj

Pantallas: Inicio, Acceso, Panel general y Productos. El prototipo permite avanzar con Ingresar, Iniciar sesión, Gestionar productos y regresar desde Productos. Los textos, colores y componentes son editables; las pantallas no son capturas pegadas.

## Abrir y ejecutar

1. En Android Studio, seleccionar **Open** y abrir esta carpeta completa (la que contiene `pubspec.yaml`).
2. Ejecutar `flutter pub get`.
3. Iniciar un emulador o conectar un dispositivo Android.
4. Ejecutar `flutter run` o usar Run en Android Studio.

## Flujo para exponer

Inicio → Ingresar → Registrarse con correo y contraseña → Iniciar sesión → Panel general → Gestionar productos. Firebase Authentication debe tener habilitado el proveedor Correo electrónico/Contraseña.

Agregar un producto (por ejemplo Café molido), editarlo, probar búsqueda con `cafe`, cambiar categorías y buscar un nombre inexistente. La barra inferior alterna entre Panel y Productos. El formulario de acceso valida el formato del correo y que la contraseña no esté vacía, y permite mostrarla u ocultarla.

## Alcance de esta entrega

- Interfaz navegable y adaptable a teléfono y tableta, con desplazamiento vertical.
- Inventario real en SQLite: agregar y editar productos, buscar por nombre o categoría, filtrar categorías e indicadores derivados de los registros guardados. El inventario comienza vacío.
- Acceso real con Firebase Authentication: registro, inicio, recuperación de contraseña y cierre de sesión. Firebase administra la sesión; la app no guarda contraseñas.
- Modelo y CRUD SQLite implementados en persona1; formularios e integración en persona2. El listado permite eliminar con confirmación; el panel muestra indicadores reales y alertas que abren el detalle editable. Ventas e historial siguen pendientes y el importe RD$ 0 es ilustrativo.

## Identidad visual y fuentes

Se usa Inter, obtenida del repositorio Google Fonts y distribuida bajo la licencia incluida en `assets/fonts/OFL.txt`. Está empaquetada para que la interfaz no dependa de internet.

Paleta de la diapositiva 9: verde institucional `#0F766E`, verde oscuro `#123C36`, fondo `#FAFCFB` y verde suave `#E9F4EF`. Se añaden un gris verdoso para texto secundario y ámbar para alertas. Se consultaron la presentación, los dos PDF, el backlog y las capturas suministradas.

## Código

- `lib/config/app_config.dart`: identidad y configuración.
- `lib/stockly_app.dart`: tema y rutas.
- `lib/views/`: pantallas y componentes compartidos.
- `lib/models/product.dart`: modelo validado.
- `lib/data/database_helper.dart` y `lib/repositories/product_repository.dart`: SQLite y CRUD temporal/persistente.
- `lib/views/product_form.dart`: formulario compartido de agregar y editar.
- `lib/utils/normalize.dart`: normalización compartida de búsquedas.
- `test/test_repository.dart`: datos de ejemplo exclusivos de pruebas con el modelo `Product`.

## Verificación

`flutter analyze` y `flutter test`. Las pruebas cubren navegación, validación de acceso, búsqueda sin tildes, categorías, estado vacío, límite inclusivo de stock y tres tamaños con texto ampliado. La prueba visual genera capturas en `../evidencias`.

Las capturas provienen del renderizador de pruebas Flutter, no de un emulador. El APK se compila en modo debug para demostración; no es una publicación en tienda.

El proyecto original permanece en `C:\Users\Jose\AndroidStudioProjects\stockly_v2`. Esta es una copia de trabajo independiente.

Actualización del panel: cuadrícula de cuatro tarjetas cuadradas (Productos, Stock bajo, Ventas y Categorías), correspondiente al último diseño de Figma. En pantallas estrechas o con texto ampliado pasa a una columna para conservar la legibilidad.

## Semana 3

Ver [persona1](docs/persona1.md), [persona2](docs/persona2.md), [Jesly](docs/persona3.md) y [Yessica](docs/persona4.md) para responsabilidades, decisiones y pasos de comprobación. El almacenamiento SQLite de esta entrega está dirigido a Android/iOS; no se configuró almacenamiento para web o Windows.

## Semana 4: autenticación y datos locales

La configuración de Firebase en este repositorio corresponde a Android y web. Para ejecutar Android se necesita el proyecto Firebase `stockly-8adff` con el proveedor Correo electrónico/Contraseña habilitado y conexión a Internet. El SDK de Firebase gestiona la sesión y el transporte HTTPS; no hay credenciales privadas en el repositorio.

Cada usuario autenticado abre su propio archivo SQLite local. El archivo anterior `stockly.db` se conserva, pero no se muestra a ninguna cuenta nueva porque no es posible determinar con seguridad a cuál pertenece. El inventario no se sincroniza entre dispositivos y los archivos SQLite no están cifrados por la app; el control de acceso de la interfaz no sustituye la protección física del dispositivo. Para sincronización o acceso entre dispositivos se necesitará un backend con reglas por usuario.

Comprobar en un dispositivo: registrar una cuenta, iniciar sesión, crear un producto, cerrar sesión, iniciar con otra cuenta y verificar que el inventario esté vacío; volver a la primera y confirmar que reaparece. Probar recuperación de contraseña y error de red. La configuración de iOS y escritorio no está incluida.

## Sincronización entre dispositivos (preparada, pendiente de habilitar)

La rama de migración incluye repositorios de Cloud Firestore para productos, categorías, ventas y configuración por UID. Las ventas usan transacciones para impedir sobreventa entre dispositivos; las pantallas escuchan cambios remotos. Las fotos de hasta 800 KB se guardan como documentos separados en Firestore para no depender de Cloud Storage, que en este proyecto exige cambiar el plan Spark. Los archivos SQLite y las fotos locales originales se conservan.

Cloud Firestore ya está creado en el proyecto `stockly-8adff` (base `(default)`, región `nam5`) en el plan Spark, y las reglas por UID de `firestore.rules` están publicadas. La app usa Firestore por defecto; para desarrollar solo con SQLite se puede iniciar con `flutter run --dart-define=STOCKLY_REMOTE_DATA=false`. La primera apertura con una cuenta copia su SQLite local; en otro dispositivo, la misma cuenta consulta los datos remotos. La importación se marca al finalizar y puede reintentarse si falla. Si ya hay datos remotos y también una base local sin importar, la app detiene la importación para evitar sobrescribir datos; no borra ninguno de los dos orígenes.

Antes de distribuir esta versión, comprobar con dos dispositivos y dos cuentas: migración de datos existentes, lectura y cambios cruzados, venta simultánea sin sobreventa, fotos y perfil. Firestore Spark tiene cuotas gratuitas; las imágenes grandes pueden superar el límite por documento y deben reducirse.
