# Stockly — Diseño e interfaz navegable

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

Inicio → Ingresar → Completar correo y contraseña → Iniciar sesión → Panel general → Gestionar productos.

Probar búsqueda con `cafe` (encuentra Café molido), cambiar categorías y buscar un nombre inexistente. La barra inferior alterna entre Panel y Productos. El formulario de acceso valida el formato del correo y que la contraseña no esté vacía, y permite mostrarla u ocultarla.

## Alcance de esta entrega

- Interfaz navegable y adaptable a teléfono y tableta, con desplazamiento vertical.
- Cuatro productos de ejemplo; indicadores derivados del mismo listado y dos alertas de stock bajo.
- Acceso exclusivamente demostrativo: no autentica usuarios ni guarda credenciales. Los documentos excluyen la autenticación del alcance inicial, mientras la consigna pide el mockup de Login.
- SQLite, CRUD, registro de ventas e historial siguen pendientes; esta entrega corresponde a diseño e interfaz. El importe RD$ 0 es ilustrativo. No se implementan cuentas, pagos ni servicios remotos.

## Identidad visual y fuentes

Se usa Inter, obtenida del repositorio Google Fonts y distribuida bajo la licencia incluida en `assets/fonts/OFL.txt`. Está empaquetada para que la interfaz no dependa de internet.

Paleta de la diapositiva 9: verde institucional `#0F766E`, verde oscuro `#123C36`, fondo `#FAFCFB` y verde suave `#E9F4EF`. Se añaden un gris verdoso para texto secundario y ámbar para alertas. Se consultaron la presentación, los dos PDF, el backlog y las capturas suministradas.

## Código

- `lib/config/app_config.dart`: identidad y configuración.
- `lib/stockly_app.dart`: tema y rutas.
- `lib/views/`: pantallas y componentes compartidos.
- `lib/models/demo_product.dart`: datos de demostración y criterio de stock bajo.
- `lib/controllers/navigation_controller.dart`: controlador conservado del proyecto original.

## Verificación

`flutter analyze` y `flutter test`. Las pruebas cubren navegación, validación de acceso, búsqueda sin tildes, categorías, estado vacío, límite inclusivo de stock y tres tamaños con texto ampliado. La prueba visual genera capturas en `../evidencias`.

Las capturas provienen del renderizador de pruebas Flutter, no de un emulador. El APK se compila en modo debug para demostración; no es una publicación en tienda.

El proyecto original permanece en `C:\Users\Jose\AndroidStudioProjects\stockly_v2`. Esta es una copia de trabajo independiente.

Actualización del panel: cuadrícula de cuatro tarjetas cuadradas (Productos, Stock bajo, Ventas y Categorías), correspondiente al último diseño de Figma. En pantallas estrechas o con texto ampliado pasa a una columna para conservar la legibilidad.
