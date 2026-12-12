# M02 + M03 — Consolidación funcional del piloto persistente

Fecha: 2026-12-11. Estado: propuesta de incremento construida; calidad y aceptación en dispositivo pendientes.

## Descubrimiento

M03.02 demostró en Android el catálogo publicado de Aura beh (Pomoná, San Claudio, sus medios y ficha cultural). Paquete 35791cb9-3460-469c-8cae-e63e6b0d302c, versión 1, 433462 bytes, SHA-256 b54d257a53589a53913aa99b393c564888903ae5295527909e2a439988955cb5. La primera transferencia dejó 676 bytes en Android; el script QA corregido verificó longitud y SHA-256 de ambos archivos en destino. Las capturas confirman presentación de los datos; no prueban reapertura persistente ni descarga directa desde la aplicación. El punto de entrada QA usa una base temporal. `main.dart` aún iniciaba una pantalla vacía. El transporte de paquetes exige HTTPS, no HTTP local.

## Diseño

- Composición pública en `lib/app/app.dart`; `main.dart` resuelve el directorio privado de soporte y el alcance piloto, no contiene consultas SQL ni UI de negocio.
- Dependencia propuesta: `path_provider: 2.1.6` (plugin de Flutter para obtener directorios del sistema). Evita rutas Android codificadas y el directorio de caché. No cambia Flutter, Dart, Drift ni SQLite. Se debe resolver y registrar el lockfile localmente; no se incluye uno inventado.
- Un almacén `catalog-v1/` con `catalog.sqlite` y objetos multimedia del instalador. Se reutilizan `CatalogExplorationCoordinator`, `LocalCatalogReload`, `LocalCatalogMediaLocator`, `CatalogUpdateFlow` y los contratos remotos existentes. No se toca el esquema ni los verificadores de integridad. El arranque lee la versión activa sin consultar red. El cierre espera las operaciones de exploración y publicación y cierra la base, nunca elimina el almacén.
- Alcance explícito del piloto: sistema 03a083d9-aadc-594d-9153-484d0c52e109, slug tren-maya, tramo 49b17231-4601-577b-9d27-94b4fee7b02b. La identidad del alcance es independiente de metadatos de un paquete. Configurable mediante LUUM_SYSTEM_ID, LUUM_SYSTEM_SLUG y LUUM_SECTION_ID; no hay selector multi-paquete nuevo.
- La semilla QA solo se admite desde `main.dart` en debug mediante LUUM_QA_IMPORT_NAME (nombre de carpeta privada existente, no ruta arbitraria), solo si no existe catálogo activo. Reutiliza el instalador estricto; no sustituye un activo ni reduce máximos históricos. No se admite en release. No se borra la semilla ni se requiere para reabrir el activo.
- Red opcional mediante AURA_BEH_BASE_URL con HTTPS. No hay peticiones en el arranque. La configuración pública permite consulta e instalación inicial/actualización explícita desde los paneles existentes sin autenticación ni datos privados ficticios. Se conservan las verificaciones de publicación antes/después de descarga y la activación atómica. El límite piloto de ZIP es 64 MiB y por imagen 16 MiB/16 Mi píxeles; no son políticas de producción aprobadas.
- Sin rediseño de Inicio, fichas, mapa, estilos, navegación ni componentes de identidad. Se conserva el rótulo de integración durante el piloto. Se expone una composición provisional de Configuración con los paneles existentes y controles de retorno/tema; pendiente de revisión del owner. Cuenta, favoritos, itinerarios y motor cartográfico no se declaran terminados ni se activan servicios simulados en la app principal.

## Construcción

Archivos: lib/main.dart, lib/app/app.dart, modelo de alcance y servicio de publicación offline, controlador/panel de oferta, composición de exploración y ajustes públicos; pubspec.yaml; test/app_test.dart y prueba de primera instalación. Se conservan las herramientas QA y todos los cambios de trabajo anteriores.

## Calidad

Evidencia de elaboración: revisión estática del código original, inspección de fixture de instalación y comprobación del parche sobre el ZIP exacto. No se ejecutó Flutter, Dart, compilación nativa ni pruebas en Android en el entorno de elaboración. El ZIP fuente no incluye assets ni proyectos de plataforma. No se modificaron Aura beh, PostgreSQL, las reglas HTTP/HTTPS ni el paquete publicado.

Pruebas propuestas: arranque vacío sin datos inventados; instalación debug y reapertura con SQLite/medios persistentes tras retirar semilla; rechazo de ZIP dañado; rechazo de HTTP para transporte; panel público sin sesión; primera instalación desde oferta explícita. Ejecutar `flutter pub get`, `flutter analyze`, `flutter test` y prueba real en Android antes de cerrar el incremento.

## Registro y operaciones

En Android debug, reutilizar el directorio ya transferido: `flutter run -d UK8PXGDQUCHI7T7X --dart-define=LUUM_LOCAL_FONTS=true --dart-define=LUUM_QA_IMPORT_NAME=qa-real-lb9gtdhj`. Verificar Inicio, búsqueda, filtros, ficha y Configuración > Comprobar contenido. Detener Flutter con q, activar modo avión, cerrar el proceso y arrancar de nuevo sin LUUM_QA_IMPORT_NAME: `flutter run -d UK8PXGDQUCHI7T7X --dart-define=LUUM_LOCAL_FONTS=true`. No desinstalar ni borrar datos de la aplicación. Ambas fichas e imágenes deben conservarse.

Bloqueador de operación remota: se requiere un endpoint HTTPS de Aura beh accesible desde el teléfono con certificado confiable; el HTTP loopback actual solo sirve para el diagnóstico y la herramienta QA en PC. No se abre un puerto, cambia TLS, desactiva certificados ni inventa una URL. Validar la descarga directa y actualizaciones reales cuando se configure ese transporte. Falta aprobar los ajustes visuales y atribuciones, verificar los controles de recuperación operativos y registrar evidencia en Git. M02/M03 siguen en curso. No hay autorización de distribución externa del catálogo piloto.

## Validación operativa - 2026-12-11

- flutter analyze: sin incidencias.
- flutter test: 631/631 pruebas aprobadas.
- Arranque desde main.dart: aprobado.
- Persistencia SQLite en Android: aprobada.
- Reapertura sin semilla QA: aprobada.
- Funcionamiento en modo avion: aprobado.
- Evidencia operativa confirmada por el Product Owner.
- Pendiente: descarga directa HTTPS y registro Git.
